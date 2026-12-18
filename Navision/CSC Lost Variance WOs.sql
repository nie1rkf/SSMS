
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_RUNDATE	VARCHAR(20)
DECLARE @PARM_SERVICES	VARCHAR(20)
DECLARE @PARM_CSC		VARCHAR(65)

SET @PARM_START		= '5/10/2026'
SET @PARM_STOP		= '5/17/2026'
SET @PARM_RUNDATE	= 'SERVICED'
SET @PARM_SERVICES	= 'AUDIO'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No				VARCHAR(20)
	, CSC				VARCHAR(65)
	, Service_Type		VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, Service_Date		DATETIME
	, Lost_Date			DATETIME
	, Lost_Revenue		DEC(10,2)
	, OHS_Days			DEC(10,1)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.No_					AS WO_No
			, WOH.[Account Administrator] AS CSC
			, WOH.service_type		AS Service_Type
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.[Service Start Date]	AS Service_Date
			, WOH.date_lost			AS Lost_Date
			, COALESCE(R.Total_Revenue, 0)	AS Lost_Revenue
			, COALESCE(D.WOL_OHS_Days, 0)	AS OHS_Days
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.uv_WO_Revenue R ON R.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.uv_WOL_OHS_Unit_Days D ON D.WO_No = WOH.No_
	WHERE ((NULLIF(WOH.[date_lost], '1/1/1753') BETWEEN @PARM_START AND @PARM_STOP AND @PARM_RUNDATE = 'LOST')
			OR (WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP AND @PARM_RUNDATE = 'SERVICED'))
			AND WOH.Lost = 1 
			AND WOH.[Reason Code] = 'VARIANCE'
			--AND WOH.service_type IN (@PARM_SERVICES)
			--AND WOH.[Account Administrator] IN (@PARM_CSC)

SELECT	T.WO_No			
		, T.CSC			
		, T.Service_Type	
		, T.Customer_No	
		, T.Customer_Name	
		, T.Service_Date	
		, T.Lost_Date		
		, T.Lost_Revenue	
		, T.OHS_Days
		, PRIOR_WO.Prior_WO
		, NEXT_WO.Next_WO
		, COM.Comment_Type
		, COM.Role
		, COM.Creator
		, COM.Comment_Date	
		, COM.Comment		
FROM #TBL_TEMP T
	LEFT OUTER JOIN
		(
			SELECT	Customer_No
					, Prior_WO 
						+ CHAR(10) + CONVERT(VARCHAR(10), Service_Date, 101)
						+ CHAR(10) + WO_Status AS Prior_WO
			FROM
			(
				SELECT	T.Customer_No
						, WOH.No_ AS Prior_WO
						, WOH.[Service Start Date] AS Service_Date
						, S.WO_Status
						, ROW_NUMBER() OVER (PARTITION BY T.Customer_No ORDER BY WOH.[Service Start Date] DESC) AS ROW_NO
				FROM #TBL_TEMP T
					INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						ON WOH.[Customer No_] = T.Customer_No COLLATE Latin1_General_100_CI_AS
							AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO')
				WHERE T.Service_Date > WOH.[Service Start Date] 
			) X
			WHERE ROW_NO = 1
		) PRIOR_WO ON PRIOR_WO.Customer_No = T.Customer_No
	LEFT OUTER JOIN
		(
			SELECT	Customer_No
					, Next_WO
						+ CHAR(10) + CONVERT(VARCHAR(10), Service_Date, 101)
						+ CHAR(10) + WO_Status AS Next_WO
			FROM
			(
				SELECT	T.Customer_No
						, WOH.No_ AS Next_WO
						, WOH.[Service Start Date] AS Service_Date
						, S.WO_Status
						, ROW_NUMBER() OVER (PARTITION BY T.Customer_No ORDER BY WOH.[Service Start Date]) AS ROW_NO
				FROM #TBL_TEMP T
					INNER JOIN dbo.[Examinetics$Work Order Header] WOH
							INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						ON WOH.[Customer No_] = T.Customer_No COLLATE Latin1_General_100_CI_AS
							AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO')
				WHERE T.Service_Date < WOH.[Service Start Date] 
			) X
			WHERE ROW_NO = 1
		) NEXT_WO ON NEXT_WO.Customer_No = T.Customer_No

	LEFT OUTER JOIN
		(
			SELECT	T1.Customer_No
					, T1.WO_No
					, 'Customer' AS Comment_Type
					, CL.Role
					, NULLIF(CL.Date, '1/1/1753') AS Comment_Date
					, REPLACE(CL.Creator,'TPA\', '') AS Creator
					, CL.Comment AS Comment
			FROM #TBL_TEMP T1
				INNER JOIN dbo.[Examinetics$Comment Line] CL ON CL.No_ = T1.Customer_No COLLATE Latin1_General_100_CI_AS
								AND CL.Role IN ('CRM')
								AND NULLIF(CL.Date, '1/1/1753')  BETWEEN @PARM_START AND @PARM_STOP
			UNION ALL
			SELECT	T1.Customer_No
					, T1.WO_No
					, 'WO' AS Comment_Type
					, WOC.Code AS Role
					, NULLIF(WOC.Date, '1/1/1753') AS Comment_Date
					, REPLACE(WOC.Creator,'TPA\', '') AS Creator
					, WOC.Comment AS Comment
			FROM #TBL_TEMP T1
				INNER JOIN dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = T1.WO_No COLLATE Latin1_General_100_CI_AS
												AND WOC.Code IN ('CRM')
												AND NULLIF(WOC.Date, '1/1/1753')  BETWEEN @PARM_START AND @PARM_STOP
		) COM ON COM.Customer_No = T.Customer_No
			AND COM.WO_No = T.WO_No
ORDER BY CASE WHEN @PARM_RUNDATE = 'SERVICED' THEN T.Service_Date ELSE T.Lost_Date END