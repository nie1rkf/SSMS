DECLARE @PARM_WEEKOF	DATETIME
SET @PARM_WEEKOF = '6/19/2016'
--SET @PARM_WEEKOF = '5/29/2016'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= @PARM_WEEKOF
SET @PARM_STOP	= DATEADD(DAY, 6, @PARM_WEEKOF)

IF OBJECT_ID('tempdb..#TBL_OHS') IS NOT NULL
    DROP TABLE #TBL_OHS

CREATE TABLE #TBL_OHS
(
	OHS_ID		VARCHAR(20)
	, OHS_NAME	VARCHAR(30)
)
INSERT INTO #TBL_OHS
	VALUES
--		 ('101044', 'Andre, Alfedo')
	--	, ('101189', 'Brown, Daniel')
	--	, ('100813', 'Butler, Tadd A.')
		('101167', 'Douglas, Cody')
		, ('101169', 'Estrada, Mario')
		, ('101022', 'Gardner, Justin M.')
		, ('101071', 'Giles, Stephen E.')
	--	, ('100041', 'Georgiopoulos, Nick')
		, ('100060', 'Holmes, Brian')
		, ('100903', 'LaDue, Shane')
		, ('100438', 'Leavitt, Richard')
		, ('100456', 'Lemire, Chris')
		, ('101051', 'Lovan, Medgar A.')
		, ('100928', 'Lovetinsky, Ty')
		, ('100864', 'Lukaszewski, Joseph')
	--	, ('100089', 'Malelega, Etuale (Pino)')
		, ('101203', 'McCants, Lisa')
		, ('100977', 'Metsinger, Nathan C.')
		, ('100940', 'Perazzo, Montgomery')
		, ('100731', 'Quintero, Javier')
	--	, ('100686', 'Rill, David J.')
		, ('100132', 'Rivera, Jose')
		, ('100929', 'Robinson, Dionte')
		, ('100382', 'Salcido, Jose')
		, ('101168', 'Smith, Thomas P.')
	--	, ('100863', 'Todd, Fred')
		, ('100471', 'Tomassini, Carlos J.')
		, ('100169', 'Troiano, Mary')
		, ('100168', 'Troiano, Michael J')
	--	, ('101058', 'Tyler, Jessica Y.')
		, ('100890', 'Uhde, Karl')
		, ('101131', 'Waters, Paris')
		--, ('999999', '')

IF OBJECT_ID('tempdb..#TBL_WO') IS NOT NULL
    DROP TABLE #TBL_WO

CREATE TABLE #TBL_WO
(
	WO_Company_Name			VARCHAR(30)
	, WO_Customer_Name		VARCHAR(30)
	, WO_No					VARCHAR(20)
	, WO_TEST_DATE			DATETIME
	, WO_TEST_CATEGORY		VARCHAR(50)	
	, WO_OHS_ID				VARCHAR(20)
	, WO_RSE_OHS_NAME		VARCHAR(30)	
	, WO_EMP_OHS_NAME		VARCHAR(30)	
)

IF OBJECT_ID('tempdb..#TBL_EXMFDI') IS NOT NULL
    DROP TABLE #TBL_EXMFDI

CREATE TABLE #TBL_EXMFDI
(

	WO_No						VARCHAR(20)
	, FDI_TEST_CATEGORY			VARCHAR(50)	
	, FDI_Tech					VARCHAR(40)
	, FDI_Tech_TestingDate		DATETIME
	, Upload_Test_Date			DATETIME
	, FDI_Tech_Participants		INT
	, Upload_Total_Participants	INT
	, Upload_Total_Tests		INT
	, Upload_Total_Errors		INT
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	WO_Company_Name				VARCHAR(30)
	, WO_Customer_Name			VARCHAR(30)
	, WO_No						VARCHAR(20)
	, WO_TEST_DATE				DATETIME
	, FDI_Tech_TestingDate		DATETIME
	, Upload_Test_Date			DATETIME
	, TEST_CATEGORY				VARCHAR(50)	
	, WO_OHS_ID					VARCHAR(20)
	, WO_RSE_OHS_NAME			VARCHAR(30)	
	, EMP_OHS_NAME				VARCHAR(30)
	, OHS_NAME_LIST				VARCHAR(8000)
	, FDI_Tech					VARCHAR(40)
	, FDI_Tech_Participants		INT
	, Upload_Total_Participants	INT
	, Upload_Total_Tests		INT
	, Upload_Total_Errors		INT
	, Upload_Wrong_Date			INT
)

INSERT INTO #TBL_WO
	SELECT	DISTINCT C.[Company Name]			AS WO_Company_Name
			, C.Name							AS WO_Customer_Name
			, WOH.No_							AS WO_No
			, RSE.RSE_DATE						AS WO_TEST_DATE
			, WOL.TEST_CATEGORY					AS WO_TEST_CATEGORY
			, RSE.OHS_ID						AS WO_OHS_ID
			, RSE.RES_OHS_NAME					AS WO_RSE_OHS_NAME
			, RSE.EMP_OHS_NAME					AS WO_EMP_OHS_NAME
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, CASE	WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QNFT' THEN 'RESPFIT QNFT' 
									WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
									ELSE T.dp_table END AS TEST_CATEGORY
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE  (W.[No_ Scheduled] > 0 /* AND W.[No_ Serviced] = 0 */ AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('PANEL')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, CASE	WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QNFT' THEN 'RESPFIT QNFT' 
									WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
									ELSE T.dp_table END AS TEST_CATEGORY
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 /* AND W.[No_ Serviced] = 0 */ AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('TEST')
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')								
				) A
			) WOL ON WOL.WO_No = WOH.No_
		INNER JOIN 
			(	
				SELECT	R1.WO_no				AS WO_No
						, R1.Res_no				AS OHS_ID
						, R.Name				AS RES_OHS_NAME
						, E.[First Name] + ' ' + E.[Last Name]	AS EMP_OHS_NAME
						, CASE WHEN R1.Overnight = -1 AND R1.start_actual = '1900-01-01 00:00:00.000' THEN DATEADD(DAY, 1, R1.[Date]) ELSE R1.[Date] END AS RSE_DATE
				FROM EXAM_PROD.dbo.uv_SQL_RSE_SplitShifts R1
					INNER JOIN EXAM_PROD.dbo.[Examinetics$Resource] R 
						LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Employee] E ON E.No_ = R.No_
									ON R.No_ = R1.Res_no
										AND R.Blocked = 0
										AND R.placeholder = 0
				WHERE R1.Date BETWEEN @PARM_START AND @PARM_STOP
					AND R1.Date < CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					AND R1.TYPE = 1
					AND R1.PURPOSE = 'SHIFT'
					AND R1.Res_no IN (SELECT OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS FROM #TBL_OHS)
			) RSE ON RSE.WO_No = WOL.WO_No
	WHERE S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.service_type IN ('AUDIO', 'MMP')

--SELECT * FROM #TBL_wo WHERE WO_No = '370309'

INSERT INTO #TBL_EXMFDI
	SELECT	WO_No						
			, FDI_TEST_CATEGORY			
			, FDI_Tech					
			, FDI_Tech_TestingDate		
			, Upload_Test_Date			
			, FDI_Tech_Participants		
			, Upload_Total_Participants	
			, Upload_Total_Tests		
			, Upload_Total_Errors		
	FROM
	(
		-- Hearing
		SELECT	I.WorkOrder					AS WO_No
				, 'HEARING'					AS FDI_TEST_CATEGORY
				, I.Tech					AS FDI_Tech
				, I.TestingDate				AS FDI_Tech_TestingDate
				, S.Test_Date				AS Upload_Test_Date
				, I.ParticipantCount		AS FDI_Tech_Participants
				, SUM(S.Total_Participants) AS Upload_Total_Participants
				, SUM(S.Total_Tests)		AS Upload_Total_Tests
				, SUM(S.Total_Errors)		AS Upload_Total_Errors
		FROM dbo.EXM_FDI_Import I
			INNER JOIN 
				(
					SELECT	ImportId
							, CONVERT(DATETIME, CONVERT(DATE, Test_Date)) AS Test_Date
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(CASE WHEN ImportStatus = 'PROCESSED' THEN Employee_ID END) AS Total_Tests
							, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
					FROM dbo.EXM_FDI_Hearing
					WHERE ImportStatus NOT IN ('Warning')
					GROUP BY ImportId
							, CONVERT(DATETIME, CONVERT(DATE, Test_Date))
				) S ON S.ImportId = I.ImportId
		GROUP BY I.WorkOrder
				, S.Test_Date
				, I.Tech
				, I.TestingDate
				, I.ParticipantCount

		-- RespFit
		UNION ALL
		SELECT	I.WorkOrder					AS WO_No
				, 'RESPFIT QNFT'			AS FDI_TEST_CATEGORY
				, I.Tech					AS FDI_Tech
				, I.TestingDate				AS FDI_Tech_TestingDate
				, S.Test_Date				AS Upload_Test_Date
				, I.ParticipantCount		AS FDI_Tech_Participants
				, SUM(S.Total_Participants) AS Upload_Total_Participants
				, SUM(S.Total_Tests)		AS Upload_Total_Tests
				, SUM(S.Total_Errors)		AS Upload_Total_Errors
		FROM dbo.EXM_FDI_Import i
			INNER JOIN 
				(
					SELECT	ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(CASE WHEN ImportStatus = 'PROCESSED' THEN Employee_ID END) AS Total_Tests
							, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
					FROM dbo.EXM_FDI_RespFit 
					WHERE ImportStatus NOT IN ('Warning', 'Duplicate')
					GROUP BY ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate))
				) S ON S.ImportId = I.ImportId
		GROUP BY I.WorkOrder
				, S.Test_Date
				, I.Tech
				, I.TestingDate
				, I.ParticipantCount

		UNION ALL
		SELECT	I.WorkOrder					AS WO_No
				, 'RESPFIT QLFT'			AS FDI_TEST_CATEGORY
				, I.Tech					AS FDI_Tech
				, I.TestingDate				AS FDI_Tech_TestingDate
				, S.Test_Date				AS Upload_Test_Date
				, I.ParticipantCount		AS FDI_Tech_Participants
				, SUM(S.Total_Participants) AS Upload_Total_Participants
				, SUM(S.Total_Tests)		AS Upload_Total_Tests
				, SUM(S.Total_Errors)		AS Upload_Total_Errors
		FROM dbo.EXM_FDI_Import i
			INNER JOIN 
				(
					SELECT	ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(CASE WHEN ImportStatus = 'PROCESSED' THEN Employee_ID END) AS Total_Tests
							, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
					FROM dbo.EXM_FDI_Qualfit
					GROUP BY ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate))
				) S ON S.ImportId = I.ImportId
		GROUP BY I.WorkOrder
				, S.Test_Date
				, I.Tech
				, I.TestingDate
				, I.ParticipantCount

		-- Vision
		UNION ALL
		SELECT	I.WorkOrder					AS WO_No
				, 'VISION'					AS FDI_TEST_CATEGORY
				, I.Tech					AS FDI_Tech
				, I.TestingDate				AS FDI_Tech_TestingDate
				, S.Test_Date				AS Upload_Test_Date
				, I.ParticipantCount		AS FDI_Tech_Participants
				, SUM(S.Total_Participants) AS Upload_Total_Participants
				, SUM(S.Total_Tests)		AS Upload_Total_Tests
				, SUM(S.Total_Errors)		AS Upload_Total_Errors
		FROM dbo.EXM_FDI_Import i
			INNER JOIN 
				(
					SELECT	ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(CASE WHEN ImportStatus = 'PROCESSED' THEN Employee_ID END) AS Total_Tests
							, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
					FROM dbo.EXM_FDI_Vision
					WHERE ImportStatus NOT IN ('DUPLICATE')
					GROUP BY ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate))
				) S ON S.ImportId = I.ImportId
		GROUP BY I.WorkOrder
				, S.Test_Date
				, I.Tech
				, I.TestingDate
				, I.ParticipantCount

		-- CVisit
		UNION ALL
		SELECT	I.WorkOrder					AS WO_No
				, 'CVISIT'					AS FDI_TEST_CATEGORY
				, I.Tech					AS FDI_Tech
				, I.TestingDate				AS FDI_Tech_TestingDate
				, S.Test_Date				AS Upload_Test_Date
				, I.ParticipantCount		AS FDI_Tech_Participants
				, SUM(S.Total_Participants) AS Upload_Total_Participants
				, SUM(S.Total_Tests)		AS Upload_Total_Tests
				, SUM(S.Total_Errors)		AS Upload_Total_Errors
		FROM dbo.EXM_FDI_Import i
			INNER JOIN 
				(
					SELECT	ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(CASE WHEN ImportStatus = 'PROCESSED' THEN Employee_ID END) AS Total_Tests
							, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
					FROM dbo.EXM_FDI_CVisit
					WHERE ImportStatus NOT IN ('DUPLICATE')
					GROUP BY ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate))
				) S ON S.ImportId = I.ImportId
		GROUP BY I.WorkOrder
				, S.Test_Date
				, I.Tech
				, I.TestingDate
				, I.ParticipantCount

		-- Spiro
		UNION ALL
		SELECT	I.WorkOrder					AS WO_No
				, 'SPIROMETRY'				AS FDI_TEST_CATEGORY
				, I.Tech					AS FDI_Tech
				, I.TestingDate				AS FDI_Tech_TestingDate
				, S.Test_Date				AS Upload_Test_Date
				, I.ParticipantCount		AS FDI_Tech_Participants
				, SUM(S.Total_Participants) AS Upload_Total_Participants
				, SUM(S.Total_Tests)		AS Upload_Total_Tests
				, SUM(S.Total_Errors)		AS Upload_Total_Errors
		FROM dbo.EXM_FDI_Import I
			INNER JOIN 
				(
					SELECT	ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(CASE WHEN ImportStatus = 'PROCESSED' THEN Employee_ID END) AS Total_Tests
							, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
					FROM dbo.EXM_FDI_Spiro 
					WHERE COALESCE(Calibration, '') <> 'True'
						AND ImportStatus NOT IN ('DUPLICATE')
					GROUP BY ImportId
							, CONVERT(DATETIME, CONVERT(DATE, TestDate))
				) S ON S.ImportId = I.ImportId
		GROUP BY I.WorkOrder
				, S.Test_Date
				, I.Tech
				, I.TestingDate
				, I.ParticipantCount
	) X
	WHERE X.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WO)

--SELECT * FROM #TBL_EXMFDI WHERE WO_No = '370309'

INSERT INTO #TBL_FINAL
	SELECT	T.WO_Company_Name
			, T.WO_Customer_Name
			, COALESCE(I.WO_No, T.WO_No) AS WO_No
			, T.WO_TEST_DATE
			, I.FDI_Tech_TestingDate
			, I.Upload_Test_Date
			, COALESCE(I.FDI_TEST_CATEGORY, T.WO_TEST_CATEGORY) AS TEST_CATEGORY
			, T.WO_OHS_ID
			, T.WO_RSE_OHS_NAME
			, COALESCE(T.WO_EMP_OHS_NAME, I.FDI_Tech) AS EMP_OHS_NAME
			, STUFF(
					(	SELECT DISTINCT CHAR(10) + COALESCE(WO_EMP_OHS_NAME, WO_RSE_OHS_NAME, I.FDI_Tech)
						FROM #TBL_WO
						WHERE WO_No = COALESCE(T.WO_No, I.WO_No)
						FOR XML PATH('')),1,1,''
					) AS OHS_NAME_LIST
			, CASE WHEN COALESCE(T.WO_EMP_OHS_NAME, T.WO_RSE_OHS_NAME) <> I.FDI_Tech THEN '(' + I.FDI_Tech + ')' END AS FDI_Tech
			, COALESCE(I.FDI_Tech_Participants, 0)				AS FDI_Tech_Participants
			, COALESCE(I.Upload_Total_Participants, 0)			AS Upload_Total_Participants
			, COALESCE(I.Upload_Total_Tests, 0)					AS Upload_Total_Tests		
			, COALESCE(I.Upload_Total_Errors, 0)				AS Upload_Total_Errors
			, CASE WHEN T.WO_OHS_ID IS NULL THEN 1 ELSE 0 END	AS Upload_Wrong_Date
	FROM #TBL_WO T
		FULL OUTER JOIN #TBL_EXMFDI I ON I.WO_No = T.WO_No
									AND I.Upload_Test_Date = T.WO_TEST_DATE
									AND I.FDI_TEST_CATEGORY = T.WO_TEST_CATEGORY

--SELECT * FROM #TBL_FINAL WHERE WO_No = '370309'

UPDATE T
SET T.WO_Company_Name		= C.WO_Company_Name		
	, T.WO_Customer_Name	= C.WO_Customer_Name	
	, T.WO_OHS_ID			= C.WO_OHS_ID			
	, T.WO_RSE_OHS_NAME		= C.WO_RSE_OHS_NAME	
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	DISTINCT A.WO_No
					, A.WO_Company_Name
					, A.WO_Customer_Name
					, A.WO_OHS_ID
					, A.WO_RSE_OHS_NAME
			FROM #TBL_FINAL A
				INNER JOIN 
					(
						SELECT	WO_No
								, MAX(WO_TEST_DATE) AS MAX_TEST_DATE
						FROM #TBL_FINAL
						WHERE WO_OHS_ID IS NOT NULL
						GROUP BY WO_No
					) B ON B.WO_No = A.WO_No
						AND B.MAX_TEST_DATE = A.WO_TEST_DATE
		) C ON C.WO_No = T.WO_No
WHERE T.WO_OHS_ID IS NULL

SELECT	DISTINCT WO_Company_Name				
		, WO_Customer_Name			
		, WO_No						
		, COALESCE(Upload_Test_Date, WO_TEST_DATE) AS TEST_DATE
		, FDI_Tech_TestingDate		
		, TEST_CATEGORY				
		--, WO_OHS_ID					
		--, WO_RSE_OHS_NAME			
		--, EMP_OHS_NAME				
		, OHS_NAME_LIST				
		, FDI_Tech					
		, FDI_Tech_Participants		
		, Upload_Total_Participants	
		, Upload_Total_Tests		
		, Upload_Total_Errors		
		, Upload_Wrong_Date			
FROM #TBL_FINAL
ORDER BY WO_Company_Name
		, WO_Customer_Name
		, WO_No
		, COALESCE(Upload_Test_Date, WO_TEST_DATE)
		, TEST_CATEGORY

