
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SERVICE		VARCHAR(20)

SET @PARM_START			= '3/1/2017'
SET @PARM_STOP			= '3/31/2017'
SET @PARM_SERVICE		= 'AUDIO'

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	MonthNo						INT
	, Month_Name				VARCHAR(20)
	, Company_No				VARCHAR(12)
	, Company_Name				VARCHAR(50)
	, Customer_No				VARCHAR(20)
	, Customer_Name				VARCHAR(30)
	, Service_Start				DATETIME
	, Service_End				DATETIME
	, WO_Status					VARCHAR(100)
	, Service_Type				VARCHAR(20)
	, DAYS						DEC(10,1)
	, WO_No						VARCHAR(20)
	, Reason_Code				VARCHAR(10)
	--, Rescheduled_WO			VARCHAR(20)
	--, Rescheduled_Service_Date	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_WO_CAN') IS NOT NULL
	DROP TABLE #TBL_WO_CAN

CREATE TABLE #TBL_WO_CAN
(
	WOH_Can_WO_No				VARCHAR(20)
	, Rescheduled_WO			VARCHAR(20)
	, Rescheduled_Service_Date	DATETIME
)

INSERT INTO #TBL_FINAL
	SELECT	MONTH(WO.Service_Date) AS MonthNo
			, DATENAME(MONTH, WO.Service_Date) AS Month_Name
			, WO.Company_No
			, WO.Company_Name
			, WO.Customer_No
			, WO.Customer_Name
			, WO.Service_Start
			, WO.Service_End
			, WO.WO_Status
			, WO.Service_Type
			, CASE WHEN SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) > 0 THEN SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO.WO_no)) ELSE 0 END AS DAYS
			, WO.WO_No
			, WO.Reason_Code
	FROM
	(
		SELECT	S.Service_Date						AS Service_Date
				, C.[Company No_]					AS Company_No
				, C.[Company Name]					AS Company_Name
				, WOH.[Customer No_]				AS Customer_No
				, C.Name							AS Customer_Name
				, NULLIF(WOH.[Service Start Date], '17530101')	AS Service_Start
				, NULLIF(WOH.[Service End Date], '17530101')	AS Service_End
				, CASE	WHEN S.WO_Status IN ('LOST')				THEN 'LOST'
						WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
						WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
						WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
																	ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS WO_Status
				, CASE	WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY = 'HEARING' THEN 'AUDIO' -- AUDIO Only
						WHEN WOH.service_type = 'AUDIO' AND T1.TEST_CATEGORY  = 'RESPFIT' THEN 'RESPFIT' -- RESPFIT Only
						WHEN WOH.service_type = 'DATASVCS'	THEN 'DATASVCS'
						WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 'MMP'		
						WHEN WOH.service_type = 'NESS'		THEN 'NESS'	
						WHEN WOH.service_type = 'OTHER'		THEN 'OTHER'
						WHEN WOH.service_type = 'PROSVCS'	THEN 'PROSVCS' END AS Service_Type
				, WOH.No_ AS WO_No
				, WOH.[Reason Code] AS Reason_Code
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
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
			INNER JOIN dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_]
			INNER JOIN
				(
					SELECT 	SUBSTRING(S.Parameters, CHARINDEX('PARM_CLIENTID', S.Parameters) + 27, 6) AS ORG2_ID
					FROM [ReportServer$ALPHA].dbo.Subscriptions S
						INNER JOIN [ReportServer$ALPHA].dbo.Catalog CAT on CAT.ItemID = S.Report_OID
					WHERE CAT.name = 'AA_Corporate_Summary'
				) R ON R.ORG2_ID = C.[Company No_] COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.[Reason Code] <> 'VARIANCE'
	) WO 
	WHERE WO.WO_Status IN ('LOST', 'CANCELLED')
		AND WO.Service_Type IN ('AUDIO', 'RESPFIT')
	GROUP BY MONTH(WO.Service_Date)
			, DATENAME(MONTH, WO.Service_Date)
			, WO.Company_No
			, WO.Company_Name
			, WO.Customer_No
			, WO.Customer_Name
			, WO.Service_Start
			, WO.Service_End
			, WO_Status
			, WO.Service_Type
			, WO.WO_No
			, WO.Reason_Code

--SELECT * FROM #TBL_FINAL WHERE Customer_No = '245840'

INSERT INTO #TBL_WO_CAN
	SELECT	DISTINCT T.WO_No AS WOH_Can_WO_No
			, WOH_Can.Rescheduled_WO
			, WOH_Can.Rescheduled_Service_Date
	FROM #TBL_FINAL T
		INNER JOIN
			(
				SELECT	WOH.[Customer No_]		AS Customer_No
						, WOH.No_				AS Rescheduled_WO
						, [Service Start Date]	AS Rescheduled_Service_Date
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE S.WO_Status NOT IN ('CANCELLED', 'LOST')

			) WOH_Can ON WOH_Can.Customer_No = T.Customer_No COLLATE SQL_Latin1_General_CP1_CI_AS
				AND WOH_Can.Rescheduled_Service_Date > T.Service_Start
	WHERE T.WO_Status = 'CANCELLED'
		 --DATEADD(DAY, 1, T.Service_Start) AND DATEADD(DAY, 90, T.Service_Start)

--select * from #TBL_WO_CAN WHERE WOH_Can_WO_No = '392186'

SELECT	A.MonthNo			
		, A.Month_Name			
		, A.Company_No	
		, A.Company_Name	
		, A.Customer_No	
		, A.Customer_Name	
		, A.Service_Start	
		, A.Service_End	
		, A.WO_Status		
		, A.Service_Type	
		, A.DAYS			
		, A.WO_No
		, COALESCE(NULLIF(A.Reason_Code, 0), COALESCE(C.Customer_Comment, 0) + COALESCE(W.WO_Comment, 0)) + COALESCE(' - Rescheduled WO ' + B.Rescheduled_WO, 0) AS Comments
		, B.Rescheduled_WO
		, B.Rescheduled_Service_Date
FROM #TBL_FINAL A
	LEFT OUTER JOIN
		(
			SELECT	Y.WOH_Can_WO_No
					, Y.Rescheduled_WO
					, Y.Rescheduled_Service_Date
			FROM #TBL_WO_CAN Y
				INNER JOIN
					(
						SELECT WOH_Can_WO_No
								, MIN(Rescheduled_Service_Date) AS MIN_Rescheduled_Service_Date
						FROM #TBL_WO_CAN
						GROUP BY WOH_Can_WO_No
					) Z ON Z.WOH_Can_WO_No = Y.WOH_Can_WO_No
						AND Z.MIN_Rescheduled_Service_Date = Y.Rescheduled_Service_Date
		) B ON B.WOH_Can_WO_No = A.WO_No
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT T.Customer_No
					, STUFF(
							(	SELECT LTRIM(RTRIM(CHAR(10) + CONVERT(VARCHAR(10), Date, 101) + ' - ' + REPLACE(Comment, '&', 0)))
								FROM dbo.[Examinetics$Comment Line]
								WHERE No_ = T.Customer_No COLLATE SQL_Latin1_General_CP1_CI_AS
									AND Role IN ('CRM', 'ALL')
									AND Date BETWEEN DATEADD(MONTH, -1, GETDATE()) AND GETDATE()
								ORDER BY Date
								FOR XML PATH('')),1,1,''
							) AS Customer_Comment
			FROM #TBL_FINAL T
			WHERE T.WO_Status = 'NOT SCHEDULED'
		) C ON C.Customer_No = A.Customer_No
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT T.Customer_No
					, STUFF(
							(	SELECT LTRIM(RTRIM(CHAR(10) + CONVERT(VARCHAR(10), Date, 101) + ' - ' + REPLACE(Comment, '&', 0)))
								FROM dbo.[Examinetics$Work Order Comment]
								WHERE [Document No_] = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
									AND Code IN ('CRM', 'ALL')
									AND Date BETWEEN DATEADD(MONTH, -1, GETDATE()) AND GETDATE()
								ORDER BY Date
								FOR XML PATH('')),1,1,''
							) AS WO_Comment
			FROM #TBL_FINAL T
			WHERE T.WO_Status = 'NOT SCHEDULED'
		) W ON W.Customer_No = A.Customer_No
ORDER BY A.WO_Status
		, A.Company_Name
		, A.Customer_No
		, A.WO_No
