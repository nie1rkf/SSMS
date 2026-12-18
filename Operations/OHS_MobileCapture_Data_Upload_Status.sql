DECLARE @PARM_OHS			VARCHAR(20)
DECLARE @PARM_ShowErrors	INT
--SET @PARM_OHS = '102020'
--SET @PARM_ShowErrors = 4
-- FDI Upload Errors - 1
-- Missing Uploads - 2
-- Missing DataPack - 3
-- Avg Upload Days - 4

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_DATE	DATETIME

SET @PARM_START	= DATEADD(DAY, -120, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_STOP	= DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_DATE = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SELECT @PARM_START, @PARM_STOP

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ORG2_NAME				VARCHAR(30)
	, ORG9_NAME				VARCHAR(30)
	, WO_CSC				VARCHAR(65)
	, WO_Status				VARCHAR(20)
	, WO_Service_Type		VARCHAR(20)
	, WO_TEST_DATE			DATETIME
	, WO_OHS_ID				VARCHAR(20)
	, WO_RSE_OHS_NAME		VARCHAR(30)	
	, WO_UNIT				VARCHAR(20)		
	, WO_No					VARCHAR(20)
	, WO_TEST_CATEGORY		VARCHAR(50)	
	, DP_Tests				INT
	, Lapse_Days			INT
	, Service_Days			INT
	, Data_In_DataPipe		INT
	, Received_DCP			INT		
	, Upload_Total_Errors	INT
	, Avg_Upload_Days		INT
)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT LEFT(C.[Company Name], 20) AS ORG2_NAME
			, LEFT(C.Name, 20)					AS ORG9_NAME
			, CASE	WHEN CHARINDEX('.', WOH.[Account Administrator]) > 0 
					THEN LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) 
					ELSE WOH.[Account Administrator] END AS WO_CSC
			, S.WO_Status						AS WO_Status
			, WOH.service_type					AS WO_Service_Type
			, S.Service_Date					AS WO_TEST_DATE
			, RSE.OHS_ID						AS WO_OHS_ID
			, LTRIM(RTRIM(RSE.RES_OHS_NAME))	AS WO_RSE_OHS_NAME
			, CASE WHEN WOH.NUT_program = 1 AND U.UNIT IS NULL THEN 'NUT' ELSE U.UNIT END AS WO_UNIT
			, WOH.No_							AS WO_No
			, WOL.TEST_CATEGORY					AS WO_TEST_CATEGORY
			, COALESCE(B.EMP_CT, 0) AS DP_Tests
			, DATEDIFF(DAY, S.Service_Date, @PARM_STOP) + 1 AS Lapse_Days
			, CASE WHEN DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) > 0 THEN 1 ELSE 0 END AS Service_Days
			, CASE WHEN COALESCE(B.EMP_CT, 0) > 0 THEN 1 ELSE 0 END AS Data_In_DataPipe
			, CASE WHEN B.Date_Received_DCP IS NOT NULL THEN 1 ELSE 0 END AS Received_DCP
			, COALESCE(FDI.Upload_Total_Errors, 0) AS Upload_Total_Errors
			, CASE WHEN DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date, B.Date_Created, @PARM_DATE)) < 0 THEN 0 ELSE DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date, B.Date_Created, @PARM_DATE)) END AS Avg_Upload_Days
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
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'PANEL'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'TEST'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT')
				) A
			) WOL ON WOL.WO_No = WOH.No_
		INNER JOIN 
			(	
				SELECT	DISTINCT [Work Order No_]	AS WO_No
						, No_						AS OHS_ID
						, Description	 			AS RES_OHS_NAME
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 1
					AND Purpose = 'SHIFT'
					AND No_ <> ''
			) RSE ON RSE.WO_No = WOL.WO_No
		LEFT OUTER JOIN 
			(	
				SELECT	DISTINCT [Work Order No_]	AS WO_No
						, No_						AS UNIT
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
				WHERE TYPE = 2
					AND PURPOSE = 'SHIFT'
					AND No_ <> ''
			) U ON U.WO_No = WOL.WO_No
		LEFT OUTER JOIN
			(
				SELECT	I.WorkOrder AS WO_No
						, F.FDI_TEST_CATEGORY
						, MAX(CONVERT(DATETIME, CONVERT(DATE, I.TestingDate))) AS Upload_Test_Date
						, SUM(F.Total_Errors) AS Upload_Total_Errors
				FROM DataPipe_PROD.dbo.EXM_FDI_Import I
					INNER JOIN
						(
							-- CVisit
							SELECT	ImportId
									, 'CVISIT' AS FDI_TEST_CATEGORY
									, COUNT(Employee_ID) AS Total_Errors
							FROM DataPipe_PROD.dbo.EXM_FDI_CVisit
							WHERE ImportStatus = 'Exception'
							GROUP BY ImportId

							-- Hearing
							UNION ALL
							SELECT	ImportId
									, 'HEARING'	AS FDI_TEST_CATEGORY
									, COUNT(Employee_ID) AS Total_Errors
							FROM DataPipe_PROD.dbo.EXM_FDI_Hearing
							WHERE ImportStatus = 'Exception'
							GROUP BY ImportId

							-- RespFit
							UNION ALL
							SELECT	ImportId
									, 'RESPFIT' AS FDI_TEST_CATEGORY
									, COUNT(Employee_ID) AS Total_Errors
							FROM DataPipe_PROD.dbo.EXM_FDI_RespFit 
							WHERE ImportStatus = 'Exception'
							GROUP BY ImportId

							UNION ALL
							SELECT	ImportId
									, 'RESPFIT' AS FDI_TEST_CATEGORY
									, COUNT(Employee_ID) AS Total_Errors
							FROM DataPipe_PROD.dbo.EXM_FDI_Qualfit
							WHERE ImportStatus = 'Exception'
							GROUP BY ImportId

							-- Spiro
							UNION ALL
							SELECT	ImportId
									, 'SPIROMETRY' AS FDI_TEST_CATEGORY
									, COUNT(Employee_ID) AS Total_Errors
							FROM DataPipe_PROD.dbo.EXM_FDI_Spiro 
							WHERE COALESCE(Calibration, '') <> 'True'
								AND ImportStatus = 'Exception'
							GROUP BY ImportId

							-- Vision
							UNION ALL
							SELECT	ImportId
									, 'VISION' AS FDI_TEST_CATEGORY
									, COUNT(Employee_ID) AS Total_Errors
							FROM DataPipe_PROD.dbo.EXM_FDI_Vision
							WHERE ImportStatus = 'Exception'
							GROUP BY ImportId
					) F ON F.ImportId = I.ImportId
				GROUP BY I.WorkOrder
						, F.FDI_TEST_CATEGORY
			) FDI ON FDI.WO_No = WOL.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
				AND FDI.FDI_TEST_CATEGORY = WOL.TEST_CATEGORY
		LEFT OUTER JOIN  -- See if tests are in DataPipe
			(
 				SELECT	COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, 'CVISIT' AS DP_TEST_CATEGORY
						, MAX(CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) AS Date_Created
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
				FROM DataPipe_PROD.dbo.CVISIT X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.VISIT_DATE BETWEEN @PARM_START AND @PARM_STOP
				GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)

				UNION ALL
 				SELECT	COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, 'HEARING' AS DP_TEST_CATEGORY
						, MAX(CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) AS Date_Created
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
				FROM DataPipe_PROD.dbo.HEARING X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
				GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)

				UNION ALL
 				SELECT	COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, 'RESPFIT'AS DP_TEST_CATEGORY
						, MAX(CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) AS Date_Created
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
				FROM DataPipe_PROD.dbo.RESPFIT X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.START_DATE BETWEEN @PARM_START AND @PARM_STOP
				GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)

				UNION ALL
 				SELECT	COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
						, 'SPIROMETRY' AS DP_TEST_CATEGORY
						, MAX(CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) AS Date_Created
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
				FROM DataPipe_PROD.dbo.SPIROMETRY X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
				GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
			) B ON B.WO_No = WOL.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
				AND B.DP_TEST_CATEGORY = WOL.TEST_CATEGORY
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'CLOSED')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY')
		AND (RSE.OHS_ID = @PARM_OHS OR @PARM_OHS IS NULL)
		AND ((FDI.Upload_Total_Errors > 0 AND @PARM_ShowErrors = 1)	-- FDI Upload Errors
			OR (COALESCE(B.EMP_CT, 0) = 0 AND @PARM_ShowErrors = 2)	-- Missing Uploads
			OR (COALESCE(B.EMP_CT, 0) > 0 AND B.Date_Received_DCP IS NULL AND @PARM_ShowErrors = 3) -- Missing DataPack
			OR (CASE WHEN DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date,B.Date_Created, @PARM_DATE)) < 0 THEN 0 ELSE DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date, B.Date_Created, @PARM_DATE)) END > 0 AND @PARM_ShowErrors = 4) -- Avg Upload Days
			OR ((FDI.Upload_Total_Errors > 0 OR COALESCE(B.EMP_CT, 0) = 0 OR (COALESCE(B.EMP_CT, 0) > 0 AND B.Date_Received_DCP IS NULL)
				OR CASE WHEN DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date,B.Date_Created, @PARM_DATE)) < 0 THEN 0 ELSE DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date, B.Date_Created, @PARM_DATE)) END > 0) AND @PARM_ShowErrors IS NULL))

	--SELECT * FROM #TBL_FINAL WHERE WO_No = '520641'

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
		, SUM(DP_Tests)		AS DP_Tests
		, Lapse_Days	AS Lapse_Days
		, AVG(Service_Days)	AS Service_Days
		, SUM(CASE WHEN Data_In_DataPipe = 0 THEN 1 ELSE 0 END)	AS Missing_Upload	
		, SUM(CASE WHEN Received_DCP = 0 THEN 1 ELSE 0 END) AS Missing_DataPack
		, SUM(Upload_Total_Errors)	AS Upload_Total_Errors
		, sum(Avg_Upload_Days) AS Avg_Upload_Days

FROM
(
	SELECT	ORG2_NAME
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
						FOR XML PATH('')),1,1,''
					) AS WO_TEST_CATEGORY
			, DP_Tests
			, Lapse_Days
			, Service_Days
			, Data_In_DataPipe			
			, Received_DCP
			, Upload_Total_Errors
			, Avg_Upload_Days
	FROM #TBL_FINAL T
) X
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
		, Lapse_Days
ORDER BY WO_RSE_OHS_NAME
		, WO_TEST_DATE