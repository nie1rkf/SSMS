DECLARE @PARM_WEEKOF	DATETIME
SET @PARM_WEEKOF = '9/1/2015'
--SET @PARM_WEEKOF = '5/29/2016'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/1/2016'
SET @PARM_STOP	= DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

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
		('100012', 'Burton, Lewis ')
	--	, ('100813', 'Butler, Tadd A.')
		, ('101167', 'Douglas, Cody')
		, ('101169', 'Estrada, Mario')
		, ('101022', 'Gardner, Justin M.')
		, ('101071', 'Giles, Stephen E.')
	--	, ('100041', 'Georgiopoulos, Nick')
		, ('100043', 'Gomez, Raul')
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
		, ('100141', 'Routh, David')
		, ('100382', 'Salcido, Jose')
		, ('101168', 'Smith, Thomas P.')
		, ('100157', 'Studenic, Andrew')
	--	, ('100863', 'Todd, Fred')
		, ('100471', 'Tomassini, Carlos J.')
		, ('100169', 'Troiano, Mary')
		, ('100168', 'Troiano, Michael J')
	--	, ('101058', 'Tyler, Jessica Y.')
		, ('100890', 'Uhde, Karl')
		, ('101131', 'Waters, Paris')
		--, ('999999', '')

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	WO_Company_Name				VARCHAR(30)
	, WO_Customer_Name			VARCHAR(30)
	, WO_CSC					VARCHAR(65)
	, WO_No						VARCHAR(20)
	, WO_Status					VARCHAR(20)
	, WO_Service_Type			VARCHAR(20)
	, WO_TEST_DATE				DATETIME
	, WO_TEST_CATEGORY			VARCHAR(50)	
	, WO_OHS_ID					VARCHAR(20)
	, WO_RSE_OHS_NAME			VARCHAR(30)	
	, WO_EMP_OHS_NAME			VARCHAR(30)
	, WO_UNIT					VARCHAR(20)		
	, PHASE_NO					INT
	, FDI_TEST_CATEGORY			VARCHAR(50)			
	, FDI_Tech					VARCHAR(40)
	, FDI_Tech_TestingDate		DATETIME
	, Upload_Test_Date			DATETIME
	, FDI_Tech_Participants		INT
	, Upload_Total_Participants	INT
	, Upload_Total_Tests		INT
	, Upload_Total_Errors		INT
	, Data_In_DataPipe			INT
	, DP_Tests					INT
	, Lapse_Days				INT
)

INSERT INTO #TBL_FINAL
	SELECT	A.WO_Company_Name
			, A.WO_Customer_Name
			, A.WO_CSC
			, A.WO_No
			, A.WO_Status
			, A.WO_Service_Type
			, A.WO_TEST_DATE
			, A.WO_TEST_CATEGORY
			, A.WO_OHS_ID
			, A.WO_RSE_OHS_NAME
			, A.WO_EMP_OHS_NAME
			, A.WO_UNIT
			, A.PHASE_NO
			, FDI.FDI_TEST_CATEGORY			
			, FDI.FDI_Tech					
			, FDI.FDI_Tech_TestingDate		
			, FDI.Upload_Test_Date			
			, FDI.FDI_Tech_Participants		
			, FDI.Upload_Total_Participants	
			, FDI.Upload_Total_Tests		
			, FDI.Upload_Total_Errors		
			, CASE WHEN X.WO_No IS NOT NULL THEN 1 ELSE 0 END AS Data_In_DataPipe
			, COALESCE(X.EMP_CT, 0) AS DP_Tests
			, DATEDIFF(d, A.WO_TEST_DATE, @PARM_STOP) + 1 AS Lapse_Days
	FROM
	(
		SELECT	DISTINCT C.[Company Name]			AS WO_Company_Name
				, C.Name							AS WO_Customer_Name
				, WOH.[Account Administrator]		AS WO_CSC
				, WOH.No_							AS WO_No
				, S.WO_Status						AS WO_Status
				, WOH.service_type					AS WO_Service_Type
				, RSE.RSE_DATE						AS WO_TEST_DATE
				, WOL.TEST_CATEGORY					AS WO_TEST_CATEGORY
				, RSE.OHS_ID						AS WO_OHS_ID
				, RSE.RES_OHS_NAME					AS WO_RSE_OHS_NAME
				, RSE.EMP_OHS_NAME					AS WO_EMP_OHS_NAME
				, CASE WHEN WOH.NUT_program = 1 AND U.UNIT IS NULL THEN 'NUT' ELSE U.UNIT END AS WO_UNIT
				
				, CASE -- Original OHS Missing Data Upload that was in place (Merle's Report) -- Phase 1
						WHEN RSE.RSE_DATE BETWEEN @PARM_START AND @PARM_STOP
							AND WOL.TEST_CATEGORY IN ('HEARING', 'RESPFIT QNFT')
							AND C.[Company No_] NOT IN ('110390', '100882', '112676', '112690') THEN 1

					-- BNSF MobileCapture Missing Data Upload	-- Phase 2
					WHEN RSE.RSE_DATE BETWEEN @PARM_START AND @PARM_STOP
						AND WOL.TEST_CATEGORY IN ('CVISIT', 'SPIROMETRY', 'VISION')
						AND C.[Company No_] = '102457' THEN 2

					-- OHS's that are testing MobileCapture before deployment	-- Phase 3
					WHEN RSE.RSE_DATE BETWEEN '6/26/2016' AND @PARM_STOP
						AND RSE.OHS_ID IN (SELECT OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS FROM #TBL_OHS) THEN 3

					-- MobileCapture going live for all OHS's	-- Phase 4
					WHEN RSE.RSE_DATE BETWEEN '7/31/2016' AND @PARM_STOP THEN 4 END AS PHASE_NO

		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	DISTINCT WO_No
							, TEST_CATEGORY
					FROM
					(
						SELECT	W.[Work Order No_] AS WO_No
								, CASE	WHEN T.dp_table = 'RESPFIT'	
											AND T.abbrev = 'QNFT'
											AND W.[Work Order No_] IN (	SELECT [Document No_] 
																		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
																		WHERE Code = 'SSER' 
																			AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%')) THEN 'RESPFIT QNFT' 
										WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
										ELSE T.dp_table END AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE  (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
							AND W.TYPE IN ('PANEL')
							AND (T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION')
								OR (T.dp_table = 'RESPFIT' AND T.abbrev = 'QLFT')
								OR (T.dp_table = 'RESPFIT' 
									AND T.abbrev = 'QNFT'
									AND W.[Work Order No_] IN (	SELECT [Document No_] 
																FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
																WHERE Code = 'SSER' 
																	AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
								, CASE	WHEN T.dp_table = 'RESPFIT'	
											AND T.abbrev = 'QNFT'
											AND W.[Work Order No_] IN (	SELECT [Document No_] 
																		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
																		WHERE Code = 'SSER' 
																			AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%')) THEN 'RESPFIT QNFT' 
										WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
										ELSE T.dp_table END AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
							AND W.TYPE IN ('TEST')
							AND (T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION')
								OR (T.dp_table = 'RESPFIT' AND T.abbrev = 'QLFT')
								OR (T.dp_table = 'RESPFIT' 
									AND T.abbrev = 'QNFT'
									AND W.[Work Order No_] IN (	SELECT [Document No_] 
																FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
																WHERE Code = 'SSER' 
																	AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
					) A
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN 
				(	
					SELECT	R1.[Work Order No_]		AS WO_No
							, R1.No_				AS OHS_ID
							, R.Name			 	AS RES_OHS_NAME
							, COALESCE(NULLIF(E.[First Name], '') + ' ', '') + E.[Last Name]	AS EMP_OHS_NAME
							--, CASE WHEN R1.Overnight = -1 AND R1.start_actual = '1900-01-01 00:00:00.000' THEN DATEADD(DAY, 1, R1.[Date]) ELSE R1.[Date] END AS RSE_DATE
							, R1.[Date] AS RSE_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R1 --EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts R1
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R 
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Employee] E ON E.No_ = R.No_
										ON R.No_ = R1.No_
											AND R.Blocked = 0
											AND R.placeholder = 0
					WHERE R1.TYPE = 1
						AND R1.PURPOSE = 'SHIFT'
				) RSE ON RSE.WO_No = WOL.WO_No
			LEFT OUTER JOIN 
				(	
					SELECT	DISTINCT R1.[Work Order No_]	AS WO_No
							, R1.No_						AS UNIT
							, R1.[Date] 					AS RSE_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R1 --EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts R1
					WHERE R1.TYPE = 2
						AND R1.PURPOSE = 'SHIFT'
				) U ON U.WO_No = WOL.WO_No
					
		WHERE (	-- Original OHS Missing Data Upload that was in place (Merle's Report)
				(RSE.RSE_DATE BETWEEN @PARM_START AND @PARM_STOP
					AND WOL.TEST_CATEGORY IN ('HEARING', 'RESPFIT QNFT')
					AND C.[Company No_] NOT IN ('110390', '100882', '112676', '112690'))  /*CSX TRANSPORTATION INC, OLD NISOURCE - DO NOT USE, COLUMBIA PIPELINE GROUP, NISOURCE*/

					-- BNSF MobileCapture Missing Data Upload
					OR (RSE.RSE_DATE BETWEEN @PARM_START AND @PARM_STOP
						AND WOL.TEST_CATEGORY IN ('CVISIT', 'SPIROMETRY', 'VISION')
						AND C.[Company No_] = '102457')

					-- OHS's that are testing MobileCapture before deployment
					OR (RSE.RSE_DATE BETWEEN '6/26/2016' AND @PARM_STOP
						AND RSE.OHS_ID IN (SELECT OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS FROM #TBL_OHS))

					-- MobileCapture going live for all OHS's
					OR RSE.RSE_DATE BETWEEN '7/31/2016' AND @PARM_STOP
				)
			AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
			AND WOH.service_type IN ('AUDIO', 'MMP')
	) A
		LEFT OUTER JOIN
			(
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
								WHERE ImportStatus NOT IN ('Warning', 'Complete_Not_Imported')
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
									AND ImportStatus NOT IN ('DUPLICATE', 'DELETE')
								GROUP BY ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate))
							) S ON S.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, S.Test_Date
							, I.Tech
							, I.TestingDate
							, I.ParticipantCount
				) T
			) FDI ON FDI.WO_No = A.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
				AND FDI.Upload_Test_Date = A.WO_TEST_DATE
				AND FDI.FDI_TEST_CATEGORY = A.WO_TEST_CATEGORY

			LEFT OUTER JOIN  -- See if tests are in DataPipe
				(
 					SELECT	'HEARING' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM dbo.HEARING X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.TEST_DATE

					UNION ALL
 					SELECT	CASE WHEN X.TEST_TYPE = 'QNFT' THEN 'RESPFIT QNFT' 
								WHEN X.TEST_TYPE LIKE 'QLFT%' THEN 'RESPFIT QLFT' END AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.START_DATE AS TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM dbo.RESPFIT X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.START_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.START_DATE
							, X.TEST_TYPE

					UNION ALL
 					SELECT	'CVISIT' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.VISIT_DATE AS TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM dbo.CVISIT X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.VISIT_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.VISIT_DATE

					UNION ALL
 					SELECT	'SPIROMETRY' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM dbo.SPIROMETRY X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.TEST_DATE

					UNION ALL
 					SELECT	'VISION' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM dbo.VISION X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.TEST_DATE
				) X ON X.WO_No = A.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
					AND X.TEST_DATE = A.WO_TEST_DATE
					AND X.TEST_CATEGORY = A.WO_TEST_CATEGORY
	WHERE (FDI.Upload_Total_Participants <> X.EMP_CT
		OR FDI.FDI_Tech_Participants <> FDI.Upload_Total_Participants
		OR FDI.FDI_Tech_Participants IS NULL
		OR COALESCE(X.EMP_CT, 0) = 0)

SELECT	DISTINCT WO_No
		, LEFT(WO_Company_Name, 20) AS ORG2_NAME
		, LEFT(WO_Customer_Name, 20) AS ORG9_NAME
		, WO_CSC
		, WO_Status
		, WO_Service_Type					
		, WO_TEST_DATE				
		, WO_TEST_CATEGORY			
		, WO_OHS_ID					
		, WO_RSE_OHS_NAME			
		, WO_EMP_OHS_NAME			
		, STUFF(
				(	SELECT	DISTINCT CHAR(10) + WO_UNIT
					FROM #TBL_FINAL 
					WHERE WO_No = T.WO_No 
					FOR XML PATH('')),1,1,''
				) AS WO_UNIT
		, PHASE_NO					
		, FDI_TEST_CATEGORY			
		, FDI_Tech					
		, FDI_Tech_TestingDate		
		, Upload_Test_Date			
		, FDI_Tech_Participants		
		, Upload_Total_Participants	
		, Upload_Total_Tests		
		, Upload_Total_Errors		
		, Data_In_DataPipe			
		, DP_Tests					
		, Lapse_Days
FROM #TBL_FINAL T
where wo_no = '400083'
ORDER BY WO_RSE_OHS_NAME
		, WO_No
		, WO_TEST_DATE
		, WO_TEST_CATEGORY
