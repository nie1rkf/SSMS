
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(8000)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SERVICE		VARCHAR(20)
DECLARE @PARM_ALL_WOC		VARCHAR(20)
DECLARE @PARM_IsScheduled	INT

SET @PARM_CLIENTID		= '102457'
-- SET @PARM_CLIENTID		= '230081'
--SET @PARM_FACILITYID	= '230081'
SET @PARM_START			= '1/1/2017'
SET @PARM_STOP			= '12/31/2017'
SET @PARM_SERVICE		= 'AUDIO'
SET @PARM_ALL_WOC		= 'ALL'
SET @PARM_IsScheduled	= 0


IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	MON						VARCHAR(20)
	, Set_Code				VARCHAR(30)
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, Cust_Sort				INT
	, Cust_No				VARCHAR(20)
	, Customer				VARCHAR(30)
	, City					VARCHAR(30)
	, State					VARCHAR(10)
	, WO_No					VARCHAR(20)
	, WOH_Prev				VARCHAR(20)
	, Service_Start			DATETIME
	, Service_End			DATETIME
	, Previous_Service_Date	DATETIME
	, WO_Status				VARCHAR(100)
	, Service_Type			VARCHAR(20)
	, Description			VARCHAR(200)
	, Service_Date			DATETIME
	--, RPR_revenue			DEC(10,2)
	, DAYS					DEC(10,1)
	, Reason_Code			VARCHAR(10)
	, SiteContact			VARCHAR(30)
	, Safety_Manager		VARCHAR(30)
	, ReportContact			VARCHAR(30)
)

IF OBJECT_ID('tempdb..#TBL_WO_CAN') IS NOT NULL
	DROP TABLE #TBL_WO_CAN

CREATE TABLE #TBL_WO_CAN
(
	WOH_Can_WO_No		VARCHAR(20)
	, WOH_NEXT_WO_No	VARCHAR(20)
	, NEXT_Service_Date	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_SERVICED') IS NOT NULL
    DROP TABLE #TBL_SERVICED

CREATE TABLE #TBL_SERVICED
(
	WO_No			VARCHAR(20)
	, Service_No	INT
)

------------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#TBL_ORG9') IS NOT NULL
    DROP TABLE #TBL_ORG9

CREATE TABLE #TBL_ORG9
(
	ORGX_ID		VARCHAR(12)
	, ORGX_NAME	VARCHAR(50)
	, ORG9_ID	VARCHAR(12)
	, ORG9_NAME	VARCHAR(50)
)

	;WITH CTE
	AS
	(
		SELECT	T.ORGX_ID
				, T.ORGX_NAME
				, O.ORG_ID
				, O.ORG_NAME
		FROM DataPipe_PROD.dbo.EXM_ORGINFO O
			INNER JOIN 
				(
					SELECT	DISTINCT ORG_ID	AS ORGX_ID
							, ORG_NAME AS ORGX_NAME
					FROM DataPipe_PROD.dbo.EXM_ORGINFO
					WHERE ORG_ID IN (@PARM_FACILITYID)
						AND INACTIVE = 0
				)  T ON T.ORGX_ID = O.NAVISION_PARENT_ORG_ID
		WHERE O.INACTIVE = 0
					
		UNION ALL
		SELECT	C.ORGX_ID
				, C.ORGX_NAME
				, O.ORG_ID
				, O.ORG_NAME
		FROM CTE C
			INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O ON O.NAVISION_PARENT_ORG_ID = C.ORG_ID
										AND O.INACTIVE = 0
	)

INSERT INTO #TBL_ORG9
	SELECT	DISTINCT ORGX_ID
			, ORGX_NAME
			, ORG_ID
			, ORG_NAME
	FROM CTE

	UNION
	SELECT	DISTINCT ORG_ID AS ORGX_ID
			, ORG_NAME AS ORGX_NAME
			, ORG_ID
			, ORG_NAME
	FROM DataPipe_PROD.dbo.EXM_ORGINFO
	WHERE ORG_ID IN (@PARM_FACILITYID)
		AND INACTIVE = 0

-- SELECT * FROM #TBL_ORG9 ORDER BY ORG9_NAME

IF @PARM_ALL_WOC = 'ALL'
BEGIN
	INSERT INTO #TBL_FINAL
		SELECT	DATENAME(MONTH, WO.Service_Date) AS MON
				, WO.Set_Code
				, WO.ORG2_ID
				, WO.ORG2_NAME
				, WO.ORG9_ID
				, WO.Cust_Sort
				, WO.Cust_No
				, WO.Customer
				, WO.City
				, WO.State
				, WO.WO_No
				, WO.WOH_Prev
				, WO.Service_Start
				, WO.Service_End
				, WO.Previous_Service_Date
				, WO.WO_Status
				, WO.Service_Type
				, WO.Description
				, WO.Service_Date
				--, CASE WHEN WO.WO_Status NOT IN ('CANCELLED','LOST','NOT SCHEDULED') THEN SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(WO.WO_no, 'OPEN', NULL, 'NON')) ELSE 0 END AS RPR_revenue
				, CASE WHEN SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) > 0 THEN SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) ELSE 0 END AS DAYS
				, WO.Reason_Code
				, SiteContact
				, Safety_Manager
				, ReportContact
		FROM
		(
			SELECT	S.Service_Date						AS Service_Date
					, CUST.[Set_Code]					AS Set_Code
					, C.[Company No_]					AS ORG2_ID
					, C.[Company Name]					AS ORG2_NAME
					, WOH.[Customer No_]				AS ORG9_ID
					, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN 1 ELSE 2 END AS Cust_Sort
					, CASE WHEN WOH.[Customer No_] = WOC.[Customer No_] THEN WOC.[Customer No_] ELSE '*' + WOC.[Customer No_] END AS Cust_No
					, CUST.Name							AS Customer
					, WOH.[Service City]				AS City
					, WOH.[Service State]				AS State
					, WOH.No_							AS WO_No
					, WOH_Prev.PREV_WO_No				AS WOH_Prev
					, NULLIF(WOH.[Service Start Date], '17530101')	AS Service_Start
					, NULLIF(WOH.[Service End Date], '17530101')	AS Service_End
					, WOH_Prev.Previous_Service_Date	AS Previous_Service_Date
					, CASE	WHEN S.WO_Status IN ('LOST')				THEN COALESCE(NULLIF(WOH.[Reason Code], 0), 'LOST')
							WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
							WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
							WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
																		ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS WO_Status
					, CASE	WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY = 'HEARING' THEN 'AUDIO' -- AUDIO Only
							WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY  = 'RESPFIT' THEN 'RESPFIT' -- RESPFIT Only
							WHEN WOH.service_type = 'DATASVCS'	THEN 'DATASVCS'
							WHEN WOH.service_type = 'MMP'		THEN 'MMP'		
							WHEN WOH.service_type = 'NESS'		THEN 'NESS'	
							WHEN WOH.service_type = 'OTHER'		THEN 'OTHER'
							WHEN WOH.service_type = 'PROSVCS'	THEN 'PROSVCS' END AS Service_Type
					, WOL.Description
					, CASE WHEN S.WO_Status IN ('LOST', 'CANCELLED') THEN WOH.[Reason Code] ELSE '' END AS Reason_Code
					, CON.[Name] AS SiteContact
					, HR.Name	AS Safety_Manager
					, REPT.Name AS ReportContact
			FROM dbo.[Examinetics$Work Order Header] WOH
				--INNER JOIN
				--	(
				--		SELECT DISTINCT ORG9_ID
				--		FROM #TBL_ORG9
				--	) O ON O.ORG9_ID = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																		AND WOL.Type IN ('PANEL', 'TEST')
				INNER JOIN
					(
						SELECT	DISTINCT WO_No
								, TEST_CATEGORY
						FROM
						(
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM dbo.[Examinetics$Work Order Line] W
								INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
								INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
								INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE TYPE IN ('PANEL')
								AND (T.dp_table = 'HEARING' OR T.dp_table = 'RESPFIT')

							UNION ALL
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM dbo.[Examinetics$Work Order Line] W
								INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
							WHERE TYPE IN ('TEST')
								AND (T.dp_table = 'HEARING' OR T.dp_table = 'RESPFIT')
						) A
					) T1 ON T1.WO_No = WOH.No_
				INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
				INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOC.[Customer No_]
				LEFT OUTER JOIN
					(
						SELECT	WOH1.[Customer No_]			AS Customer_No
								, WOH1.No_					AS PREV_WO_No
								, WOH1.[Service End Date]	AS Previous_Service_Date
						FROM dbo.[Examinetics$Work Order Header] WOH1
							INNER JOIN
								(
									SELECT	[Customer No_] AS Customer_No
											, MAX([Service Start Date]) AS MAX_Service_Start_Date
									FROM dbo.[Examinetics$Work Order Header] WOH1
										INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
									WHERE S1.WO_Status = 'CLOSED'
										AND WOH1.[Service Start Date] < @PARM_START
										AND WOH1.variance <> 'MAKEUP'
										AND WOH1.service_type IN ('AUDIO', 'MMP')
									GROUP BY [Customer No_]
								) M ON M.Customer_No = WOH1.[Customer No_]
									AND M.MAX_Service_Start_Date = WOH1.[Service Start Date]
					) WOH_Prev ON WOH_Prev.Customer_No = WOH.[Customer No_]		
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
				LEFT OUTER JOIN dbo.Examinetics$Contact REPT ON REPT.No_ = CUST.[Report-To Contact No_]
				LEFT OUTER JOIN dbo.[Examinetics$Additional Contacts] AC ON AC.customer_no = CUST.No_
																				AND AC.type = 'HR/SAFETY MANAGER'
				LEFT OUTER JOIN dbo.Examinetics$Contact HR ON HR.No_ = AC.contact_no
			WHERE  C.[Company No_] = @PARM_CLIENTID
				AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND WOH.[Reason Code] <> 'VARIANCE'
				AND WOH.Service_Type IN (@PARM_SERVICE)
				--AND S.WO_Status <> 'CANCELLED'
		) WO 
		GROUP BY WO.Set_Code
				, WO.ORG2_ID
				, WO.ORG2_NAME
				, WO.ORG9_ID
				, WO.Cust_Sort
				, WO.Cust_No
				, WO.Customer
				, WO.City
				, WO.State
				, WO.WO_No
				, WO.WOH_Prev
				, WO.Service_Start
				, WO.Service_End
				, WO.Previous_Service_Date
				, WO_Status
				, WO.Description
				, WO.Service_Type
				, WO.Service_Date
				, WO.WO_No
				, WO.Reason_Code
				, WO.SiteContact
				, WO.SAFETY_MANAGER
				, ReportContact
END
ELSE
BEGIN
	INSERT INTO #TBL_FINAL
		SELECT	DATENAME(MONTH, WO.Service_Date) AS MON
				, WO.Set_Code
				, WO.ORG2_ID
				, WO.ORG2_NAME
				, WO.ORG9_ID
				, WO.Cust_Sort
				, WO.Cust_No
				, WO.Customer
				, WO.City
				, WO.State
				, WO.WO_No
				, WO.WOH_Prev
				, WO.Service_Start
				, WO.Service_End
				, WO.Previous_Service_Date
				, WO.WO_Status
				, WO.Service_Type
				, WO.Description
				, WO.Service_Date
				--, CASE WHEN WO.WO_Status NOT IN ('CANCELLED','LOST','NOT SCHEDULED') THEN SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(WO.WO_no, 'OPEN', NULL, 'NON')) ELSE 0 END AS RPR_revenue
				, CASE WHEN SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) > 0 THEN SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) ELSE 0 END AS DAYS
				, WO.Reason_Code
				, WO.SiteContact
				, WO.Safety_Manager
				, WO.ReportContact
		FROM
		(
			SELECT	S.Service_Date						AS Service_Date
					, CUST.[Set_Code]					AS Set_Code
					, C.[Company No_]					AS ORG2_ID
					, C.[Company Name]					AS ORG2_NAME
					, WOH.[Customer No_]				AS ORG9_ID
					, 1									AS Cust_Sort
					, WOH.[Customer No_]				AS Cust_No
					, WOH.[Customer Name]				AS Customer
					, WOH.[Service City]				AS City
					, WOH.[Service State]				AS State
					, WOH.No_							AS WO_No
					, WOH_Prev.PREV_WO_No				AS WOH_Prev
					, NULLIF(WOH.[Service Start Date], '17530101')	AS Service_Start
					, NULLIF(WOH.[Service End Date], '17530101')	AS Service_End
					, WOH_Prev.Previous_Service_Date	AS Previous_Service_Date
					, CASE	WHEN S.WO_Status IN ('LOST')				THEN COALESCE(NULLIF(WOH.[Reason Code], 0), 'LOST')
							WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
							WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
							WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
																		ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS WO_Status
					, CASE	WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY = 'HEARING' THEN 'AUDIO' -- AUDIO Only
							WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY  = 'RESPFIT' THEN 'RESPFIT' -- RESPFIT Only
							WHEN WOH.service_type = 'DATASVCS'	THEN 'DATASVCS'
							WHEN WOH.service_type = 'MMP'		THEN 'MMP'		
							WHEN WOH.service_type = 'NESS'		THEN 'NESS'	
							WHEN WOH.service_type = 'OTHER'		THEN 'OTHER'
							WHEN WOH.service_type = 'PROSVCS'	THEN 'PROSVCS' END AS Service_Type
					, WOL.Description
					, CASE WHEN S.WO_Status IN ('LOST', 'CANCELLED') THEN WOH.[Reason Code] ELSE '' END AS Reason_Code
					, CON.[Name] AS SiteContact
					, HR.Name AS Safety_Manager
					, REPT.Name AS ReportContact
			FROM dbo.[Examinetics$Work Order Header] WOH
				--INNER JOIN
				--	(
				--		SELECT DISTINCT ORG9_ID
				--		FROM #TBL_ORG9
				--	) O ON O.ORG9_ID = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																		AND WOL.Type IN ('PANEL', 'TEST')
				LEFT OUTER JOIN
					(
						SELECT	DISTINCT WO_No
								, TEST_CATEGORY
						FROM
						(
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM dbo.[Examinetics$Work Order Line] W
								INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
								INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
								INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
							WHERE TYPE IN ('PANEL')
								AND (T.dp_table = 'HEARING' OR T.dp_table = 'RESPFIT')

							UNION ALL
							SELECT	W.[Work Order No_] AS WO_No
									, T.dp_table AS TEST_CATEGORY
							FROM dbo.[Examinetics$Work Order Line] W
								INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
							WHERE TYPE IN ('TEST')
								AND (T.dp_table = 'HEARING' OR T.dp_table = 'RESPFIT')
						) A
					) T1 ON T1.WO_No = WOH.No_
				INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = WOH.[Customer No_]
				LEFT OUTER JOIN
					(
						SELECT	WOH1.[Customer No_]			AS Customer_No
								, WOH1.No_					AS PREV_WO_No
								, WOH1.[Service End Date]	AS Previous_Service_Date
						FROM dbo.[Examinetics$Work Order Header] WOH1
							INNER JOIN
								(
									SELECT	[Customer No_] AS Customer_No
											, MAX([Service Start Date]) AS MAX_Service_Start_Date
									FROM dbo.[Examinetics$Work Order Header] WOH1
										INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
									WHERE S1.WO_Status = 'CLOSED'
										AND WOH1.[Service Start Date] < @PARM_START
										AND WOH1.variance <> 'MAKEUP'
										AND WOH1.service_type IN ('AUDIO', 'MMP')
									GROUP BY [Customer No_]
								) M ON M.Customer_No = WOH1.[Customer No_]
									AND M.MAX_Service_Start_Date = WOH1.[Service Start Date]
					) WOH_Prev ON WOH_Prev.Customer_No = WOH.[Customer No_]
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
				LEFT OUTER JOIN dbo.Examinetics$Contact REPT ON REPT.No_ = CUST.[Report-To Contact No_]
				LEFT OUTER JOIN dbo.[Examinetics$Additional Contacts] AC ON AC.customer_no = CUST.No_
																				AND AC.type = 'HR/SAFETY MANAGER'
				LEFT OUTER JOIN dbo.Examinetics$Contact HR ON HR.No_ = AC.contact_no
			WHERE  C.[Company No_] = @PARM_CLIENTID
				AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND WOH.[Reason Code] <> 'VARIANCE'
				AND WOH.Service_Type IN (@PARM_SERVICE)
		) WO 
		GROUP BY WO.Set_Code
				, WO.ORG2_ID
				, WO.ORG2_NAME
				, WO.ORG9_ID
				, WO.Cust_Sort
				, WO.Cust_No
				, WO.Customer
				, WO.City
				, WO.State
				, WO.WO_No
				, WO.WOH_Prev
				, WO.Service_Start
				, WO.Service_End
				, WO.Previous_Service_Date
				, WO_Status
				, WO.Description
				, WO.Service_Type
				, WO.Service_Date
				, WO.Reason_Code
				, WO.SiteContact
				, WO.Safety_Manager
				, WO.ReportContact

END

--SELECT * FROM #TBL_FINAL WHERE WO_No = '385311'

INSERT INTO #TBL_WO_CAN
	SELECT	DISTINCT T.WO_No AS WOH_Can_WO_No
			, WOH_Can.WO_No AS WOH_NEXT_WO_No
			, WOH_Can.NEXT_Service_Date AS NEXT_Service_Date
	FROM #TBL_FINAL T
		INNER JOIN
			(
				SELECT	WOH.No_ AS WO_No
						, WOH.[Customer No_] AS Customer_No
						, WOH.[Service Start Date] AS NEXT_Service_Date
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE S.WO_Status NOT IN ('CANCELLED', 'LOST')
			) WOH_Can ON WOH_Can.Customer_No = T.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE T.WO_Status = 'CANCELLED'
		AND WOH_Can.NEXT_Service_Date BETWEEN DATEADD(DAY, 1, T.Service_Start) AND DATEADD(DAY, 90, T.Service_Start)

--SELECT * FROM #TBL_FINAL WHERE WO_Status = 'CANCELLED'
--SELECT * FROM #TBL_WO_CAN WHERE WOH_Can_WO_No IN ('385313', '417758')

INSERT INTO #TBL_SERVICED
	SELECT	T.WO_No
			, SUM(W.Service_No) AS Service_No
	FROM 
	(
		SELECT	DISTINCT WO_No
		FROM #TBL_FINAL
	) T
		INNER JOIN
			(
				SELECT	W.[Work Order No_] AS WO_No
						, W.[No_ Serviced] AS Service_No
				FROM dbo.[Examinetics$Work Order Line] W
					INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE TYPE IN ('PANEL')
					AND T.dp_table = 'HEARING'

				UNION ALL
				SELECT	W.[Work Order No_] AS WO_No
						, W.[No_ Serviced] AS Service_No
				FROM dbo.[Examinetics$Work Order Line] W
					INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE TYPE IN ('TEST')
					AND T.dp_table = 'HEARING'
			) W ON W.WO_No = T.WO_no COLLATE SQL_Latin1_General_CP1_CI_AS
	GROUP BY T.WO_No

SELECT	DISTINCT 
		-- 103145 = ConAgra; 111225 = SWA
		CASE WHEN X.ORG2_ID = '103145' THEN X.ORG2_NAME ELSE CONVERT(VARCHAR(10), X.Service_Date, 101) END AS SORT1 
		, CASE WHEN X.ORG2_ID IN ('103145', '111225') THEN X.Customer ELSE CONVERT(VARCHAR(10), X.Service_Date, 101) END AS SORT2
		, CASE WHEN X.ORG2_ID = '103145' THEN X.ORG2_ID ELSE X.MON END AS GROUPBY
		, X.MON				
		, X.Set_Code
		, X.ORG2_ID
		, X.ORG2_NAME
		, X.ORG9_ID	
		, X.Cust_Sort		
		, X.Cust_No
		, X.Customer		
		, X.City			
		, X.State
		, X.WOH_Can_WO_No
		, X.WO_No			
		, X.WOH_Prev			
		, X.Service_Start	
		, CASE WHEN X.WO_Status = 'MAKEUP NOT SCHEDULED' THEN NULL ELSE X.Service_End END AS Service_End
		, X.Previous_Service_Date
		, X.WO_Status		
		, LTRIM(RTRIM(X.Service_Type)) AS Service_Type
		, LTRIM(RTRIM(X.Description)) AS Description
		, X.Service_Date	
		, X.DAYS
		, CASE WHEN LTRIM(RTRIM(X.Service_Type)) = 'AUDIO' AND X.WO_Status = 'TESTING COMPLETED' THEN NULLIF(S.Service_No, 0) END AS No_Serviced
		, X.Reason_Code
		, X.SiteContact
		, X.Safety_Manager
		, X.ReportContact
FROM
(
	SELECT	DISTINCT T.MON				
			, T.Set_Code
			, T.ORG2_ID
			, T.ORG2_NAME
			, T.ORG9_ID	
			, T.Cust_Sort		
			, T.Cust_No
			, T.Customer		
			, T.City			
			, T.State
			, C.WOH_Can_WO_No
			, T.WO_no			
			, T.WOH_Prev			
			, T.Service_Start	
			, T.Service_End	
			, T.Previous_Service_Date
			, T.WO_Status		
			, STUFF(
				(	SELECT DISTINCT ', ' + Service_Type
					FROM #TBL_FINAL 
					WHERE WO_no = T.WO_no 
					FOR XML PATH('')),1,1,''
				) AS Service_Type
			, STUFF(
				(	SELECT DISTINCT ', ' + Description
					FROM #TBL_FINAL 
					WHERE WO_no = T.WO_no 
					FOR XML PATH('')),1,1,''
				) AS Description
			, T.Service_Date	
			, T.DAYS
			, T.Reason_Code	
			, CASE WHEN @PARM_IsScheduled = 0 AND ORG2_ID = '100813' THEN  T.ReportContact ELSE T.SiteContact END AS SiteContact
			, T.Safety_Manager
			, T.ReportContact
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_WO_CAN C ON C.WOH_Can_WO_No = T.WO_No
	WHERE C.WOH_Can_WO_No IS NULL
) X
	LEFT OUTER JOIN #TBL_SERVICED S ON S.WO_No = X.WO_no
ORDER BY SORT1
		, SORT2
		, X.Service_Start
		, X.WO_no
		, X.Cust_Sort
		, X.Cust_No


