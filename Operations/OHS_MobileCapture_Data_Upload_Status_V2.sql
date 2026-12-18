DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= DATEADD(DAY, -120, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_STOP	= DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WO_Company_Name				VARCHAR(30)
	, WO_Customer_Name			VARCHAR(30)
	, WO_CSC					VARCHAR(65)
	, WO_Status					VARCHAR(20)
	, Service_Days				INT
	, WO_Service_Type			VARCHAR(20)
	, WO_TEST_DATE				DATETIME
	, WO_OHS_ID					VARCHAR(20)
	, WO_RSE_OHS_NAME			VARCHAR(30)	
	, WO_UNIT					VARCHAR(20)
	, WO_No						VARCHAR(20)
	, WO_TEST_CATEGORY			VARCHAR(50)	
	, BATCH_ID					VARCHAR(20)
	, BATCH_TEST_CATEGORY		VARCHAR(50)
	, Date_Received_DCP			DATETIME
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ORG2_NAME					VARCHAR(30)
	, ORG9_NAME					VARCHAR(30)
	, WO_CSC					VARCHAR(65)
	, WO_Status					VARCHAR(20)
	, Service_Days				INT
	, WO_Service_Type			VARCHAR(20)
	, WO_TEST_DATE				DATETIME
	, WO_OHS_ID					VARCHAR(20)
	, WO_RSE_OHS_NAME			VARCHAR(30)	
	, WO_UNIT					VARCHAR(20)		
	, WO_No						VARCHAR(20)
	, WO_TEST_CATEGORY			VARCHAR(50)	
	, BATCH_ID					VARCHAR(20)
	, BATCH_TEST_CATEGORY		VARCHAR(50)
	, Data_In_DataPipe			INT
	, DP_TEST_CATEGORY			VARCHAR(50)
	, Date_Received_DCP			DATETIME		
	, DP_Tests					INT
	, Lapse_Days				INT
)

	INSERT INTO #TBL_TEMP
		SELECT	DISTINCT C.[Company Name]			AS WO_Company_Name
				, C.Name							AS WO_Customer_Name
				, CASE	WHEN CHARINDEX('.', WOH.[Account Administrator]) > 0 
						THEN LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) 
						ELSE WOH.[Account Administrator] END AS WO_CSC
				, S.WO_Status						AS WO_Status
				, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) AS Service_Days
				, WOH.service_type					AS WO_Service_Type
				, S.Service_Date					AS WO_TEST_DATE
				--, RSE.RSE_DATE						AS WO_TEST_DATE
				, RSE.OHS_ID						AS WO_OHS_ID
				, RSE.RES_OHS_NAME					AS WO_RSE_OHS_NAME
				, CASE WHEN WOH.NUT_program = 1 AND U.UNIT IS NULL THEN 'NUT' ELSE U.UNIT END AS WO_UNIT
				, WOH.No_							AS WO_No
				, WOL.TEST_CATEGORY					AS WO_TEST_CATEGORY
				, B.BATCH_ID
				, B.BATCH_TEST_CATEGORY
				, B.Date_Received_DCP
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	DISTINCT W.[Work Order No_]	AS WO_No
							, T.dp_table		AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  W.[No_ Scheduled] > 0 --AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('PANEL')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_]	AS WO_No
							, T.dp_table		AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0 -- AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('TEST')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN 
				(	
					SELECT	DISTINCT [Work Order No_]	AS WO_No
							, No_						AS OHS_ID
							, Description	 			AS RES_OHS_NAME
							--, [Date]					AS RSE_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
					WHERE TYPE = 1
						AND PURPOSE = 'SHIFT'
				) RSE ON RSE.WO_No = WOL.WO_No
			LEFT OUTER JOIN 
				(	
					SELECT	DISTINCT [Work Order No_]	AS WO_No
							, No_						AS UNIT
							--, [Date] 					AS RSE_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
					WHERE TYPE = 2
						AND PURPOSE = 'SHIFT'
				) U ON U.WO_No = WOL.WO_No
			LEFT OUTER JOIN 
				(
					SELECT	WO_No
							, BATCH_ID
							, Date_Received_DCP
							, BATCH_TEST_CATEGORY
					FROM
					(
						SELECT	WO_No
								, BATCH_ID
								, Date_Received_DCP
								, CASE	WHEN COALESCE(Clinic_Visit_Tests_Keyed, 0)	+ COALESCE(Clinic_Visit_Tests_Imported, 0) > 0	THEN 'CVISIT' END AS BATCH_TEST_CATEGORY
						FROM DataPipe_PROD.dbo.BATCH 
						WHERE COALESCE(Clinic_Visit_Tests_Keyed, 0)	+ COALESCE(Clinic_Visit_Tests_Imported, 0) > 0

						UNION ALL
						SELECT	WO_No
								, BATCH_ID
								, Date_Received_DCP
								, CASE	WHEN COALESCE(Hearing_Tests_Keyed, 0) + COALESCE(Hearing_Tests_Imported, 0) > 0 THEN 'HEARING' END AS BATCH_TEST_CATEGORY
						FROM DataPipe_PROD.dbo.BATCH 
						WHERE COALESCE(Hearing_Tests_Keyed, 0) + COALESCE(Hearing_Tests_Imported, 0) > 0

						UNION ALL
						SELECT	WO_No
								, BATCH_ID
								, Date_Received_DCP
								, CASE WHEN COALESCE(RespFit_Tests_Keyed, 0) + COALESCE(RespFit_Tests_Imported, 0) > 0 THEN 'RESPFIT' END AS BATCH_TEST_CATEGORY
						FROM DataPipe_PROD.dbo.BATCH 
						WHERE COALESCE(RespFit_Tests_Keyed, 0) + COALESCE(RespFit_Tests_Imported, 0) > 0

						UNION ALL
						SELECT	WO_No
								, BATCH_ID
								, Date_Received_DCP
								, CASE WHEN COALESCE(Spirometry_Tests_Keyed, 0)	+ COALESCE(Spirometry_Tests_Imported, 0) > 0 THEN 'SPIROMETRY' END AS BATCH_TEST_CATEGORY
						FROM DataPipe_PROD.dbo.BATCH
						WHERE COALESCE(Spirometry_Tests_Keyed, 0)	+ COALESCE(Spirometry_Tests_Imported, 0) > 0
	
						UNION ALL
						SELECT	WO_No
								, BATCH_ID
								, Date_Received_DCP
								, CASE WHEN COALESCE(Vision_Tests_Keyed, 0) + COALESCE(Vision_Tests_Imported, 0) > 0 THEN 'VISION' END AS BATCH_TEST_CATEGORY
						FROM DataPipe_PROD.dbo.BATCH 
						WHERE COALESCE(Vision_Tests_Keyed, 0) + COALESCE(Vision_Tests_Imported, 0) > 0
					) B1
				) B ON B.WO_No = WOL.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
					AND B.BATCH_TEST_CATEGORY = WOL.TEST_CATEGORY
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
			--AND WOH.No_ = '504095'

--SELECT * FROM #TBL_TEMP

INSERT INTO #TBL_FINAL
	SELECT LEFT(A.WO_Company_Name, 20) AS ORG2_NAME
			, LEFT(A.WO_Customer_Name, 20) AS ORG9_NAME
			, A.WO_CSC
			, A.WO_Status
			, A.Service_Days
			, A.WO_Service_Type
			, A.WO_TEST_DATE
			, A.WO_OHS_ID
			, A.WO_RSE_OHS_NAME
			, A.WO_UNIT
			, A.WO_No
			, A.WO_TEST_CATEGORY
			, A.BATCH_ID
			, A.BATCH_TEST_CATEGORY
			, CASE WHEN X.WO_No IS NOT NULL THEN 1 ELSE 0 END AS Data_In_DataPipe
			, X.TEST_CATEGORY AS DP_TEST_CATEGORY
			, A.Date_Received_DCP
			, COALESCE(X.EMP_CT, 0) AS DP_Tests
			, DATEDIFF(DAY, A.WO_TEST_DATE, @PARM_STOP) + 1 AS Lapse_Days	
	FROM #TBL_TEMP A
		LEFT OUTER JOIN  -- See if tests are in DataPipe
			(
 				SELECT	'HEARING' AS TEST_CATEGORY
						, B.WO_No	AS WO_No
						, X.BATCH_ID
						, COUNT(X.EMPLOYEE_ID) AS EMP_CT
				FROM dbo.HEARING X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					INNER JOIN (SELECT DISTINCT BATCH_ID FROM #TBL_TEMP) T ON T.BATCH_ID = B.BATCH_ID
				GROUP BY  B.WO_No
						, X.BATCH_ID

				UNION ALL
 				SELECT	'RESPFIT' AS TEST_CATEGORY
						, B.WO_No	AS WO_No
						, X.BATCH_ID
						, COUNT(X.EMPLOYEE_ID) AS EMP_CT
				FROM dbo.RESPFIT X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					INNER JOIN (SELECT DISTINCT BATCH_ID FROM #TBL_TEMP) T ON T.BATCH_ID = B.BATCH_ID
				GROUP BY  B.WO_No
						, X.BATCH_ID

				UNION ALL
 				SELECT	'CVISIT' AS TEST_CATEGORY
						, B.WO_No	AS WO_No
						, X.BATCH_ID
						, COUNT(X.EMPLOYEE_ID) AS EMP_CT
				FROM dbo.CVISIT X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					INNER JOIN (SELECT DISTINCT BATCH_ID FROM #TBL_TEMP) T ON T.BATCH_ID = B.BATCH_ID
				GROUP BY  B.WO_No
						, X.BATCH_ID

				UNION ALL
 				SELECT	'SPIROMETRY' AS TEST_CATEGORY
						, B.WO_No	AS WO_No
						, X.BATCH_ID
						, COUNT(X.EMPLOYEE_ID) AS EMP_CT
				FROM dbo.SPIROMETRY X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					INNER JOIN (SELECT DISTINCT BATCH_ID FROM #TBL_TEMP) T ON T.BATCH_ID = B.BATCH_ID
				GROUP BY  B.WO_No
						, X.BATCH_ID

				UNION ALL
 				SELECT	'VISION' AS TEST_CATEGORY
						, B.WO_No	AS WO_No
						, X.BATCH_ID
						, COUNT(X.EMPLOYEE_ID) AS EMP_CT
				FROM dbo.VISION X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					INNER JOIN (SELECT DISTINCT BATCH_ID FROM #TBL_TEMP) T ON T.BATCH_ID = B.BATCH_ID
				GROUP BY  B.WO_No
						, X.BATCH_ID
			) X ON X.WO_No = A.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
				AND X.BATCH_ID = A.BATCH_ID
				AND X.TEST_CATEGORY = A.BATCH_TEST_CATEGORY
	WHERE NOT(A.Date_Received_DCP IS NOT NULL AND CASE WHEN X.WO_No IS NOT NULL THEN 1 ELSE 0 END = 1)

--SELECT * FROM #TBL_FINAL

SELECT	ORG2_NAME
		, ORG9_NAME
		, WO_CSC
		, WO_Status
		, WO_Service_Type					
		, WO_TEST_DATE
		, WO_RSE_OHS_NAME
		, WO_UNIT
		, WO_No
		, WO_TEST_CATEGORY
		, SUM(DP_Tests) AS DP_Tests
		--, DP_TEST_CATEGORY
		, Lapse_Days
		, Service_Days
		, Data_In_DataPipe			
		, Date_Received_DCP
FROM
(
	SELECT	DISTINCT ORG2_NAME
			, ORG9_NAME
			, WO_CSC
			, WO_Status
			, WO_Service_Type					
			, WO_TEST_DATE
			, STUFF((	SELECT	DISTINCT ';' + WO_RSE_OHS_NAME
						FROM #TBL_FINAL 
						WHERE WO_No = T.WO_No 
						FOR XML PATH('')),1,1,''
					) AS WO_RSE_OHS_NAME
			, STUFF((	SELECT	DISTINCT ';' + WO_UNIT
						FROM #TBL_FINAL 
						WHERE WO_No = T.WO_No 
						FOR XML PATH('')),1,1,''
					) AS WO_UNIT
			, WO_No
			, STUFF((	SELECT	DISTINCT ';' + WO_TEST_CATEGORY
						FROM #TBL_FINAL 
						WHERE WO_No = T.WO_No
							AND BATCH_TEST_CATEGORY IS NOT NULL
						FOR XML PATH('')),1,1,''
					) AS WO_TEST_CATEGORY
			--, BATCH_ID
			--, BATCH_TEST_CATEGORY
			, DP_Tests					
			--, DP_TEST_CATEGORY
			, Lapse_Days
			, Service_Days
			, Data_In_DataPipe			
			, Date_Received_DCP
	FROM #TBL_FINAL T
	WHERE DP_Tests > 0 
		AND Date_Received_DCP IS NULL

	UNION ALL
	SELECT	DISTINCT ORG2_NAME
			, ORG9_NAME
			, WO_CSC
			, WO_Status
			, WO_Service_Type					
			, WO_TEST_DATE
			, STUFF((	SELECT	DISTINCT ';' + WO_RSE_OHS_NAME
						FROM #TBL_FINAL 
						WHERE WO_No = T.WO_No 
						FOR XML PATH('')),1,1,''
					) AS WO_RSE_OHS_NAME
			, STUFF((	SELECT	DISTINCT ';' + WO_UNIT
						FROM #TBL_FINAL 
						WHERE WO_No = T.WO_No 
						FOR XML PATH('')),1,1,''
					) AS WO_UNIT
			, WO_No
			--, WO_TEST_CATEGORY
			, STUFF((	SELECT	DISTINCT ';' + WO_TEST_CATEGORY
						FROM #TBL_FINAL 
						WHERE WO_No = T.WO_No
							AND BATCH_TEST_CATEGORY IS NULL
						FOR XML PATH('')),1,1,''
					) AS WO_TEST_CATEGORY
			--, BATCH_ID
			--, BATCH_TEST_CATEGORY
			, DP_Tests					
			--, DP_TEST_CATEGORY
			, Lapse_Days
			, Service_Days
			, Data_In_DataPipe			
			, Date_Received_DCP
	FROM #TBL_FINAL T
	WHERE DP_Tests = 0
) X
--where Date_Received_DCP IS not NULL
GROUP BY ORG2_NAME
		, ORG9_NAME
		, WO_CSC
		, WO_Status
		, WO_Service_Type					
		, WO_TEST_DATE
		, WO_RSE_OHS_NAME
		, WO_UNIT
		, WO_No
		, WO_TEST_CATEGORY
		--, DP_TEST_CATEGORY
		, Lapse_Days
		, Service_Days
		, Data_In_DataPipe			
		, Date_Received_DCP
ORDER BY WO_CSC
	, WO_RSE_OHS_NAME
	, WO_TEST_DATE