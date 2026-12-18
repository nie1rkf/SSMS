DECLARE @PARM_PERIOD	VARCHAR(30)
SET @PARM_PERIOD	= 'Period 3 2021'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_DATE	DATETIME

SET @PARM_START = (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT DISTINCT CASE WHEN AccountingPeriodStopDate <= CONVERT(DATETIME, CONVERT(DATE, DATEADD(WEEK, -2, DATEADD(DAY, 7 - DATEPART(WEEKDAY,GETDATE()), GETDATE()))))
										THEN AccountingPeriodStopDate 
										ELSE CONVERT(DATETIME, CONVERT(DATE, DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY,GETDATE()), GETDATE())))) END
					FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)

SET @PARM_DATE = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

--SELECT @PARM_START, @PARM_STOP, @PARM_WEEKS

IF OBJECT_ID('tempdb..#TBL_OHS') IS NOT NULL
	DROP TABLE #TBL_OHS

CREATE TABLE #TBL_OHS
(
	SUP_ID		VARCHAR(25)
	, SUP_NAME	VARCHAR(30)
	, OHS_ID	VARCHAR(25)
	, OHS_NAME	VARCHAR(30)
	, RES_Group	VARCHAR(20)
	, RES_Rank	INT
)

IF OBJECT_ID('tempdb..#TBL_MISSING_UPLOADS_DP') IS NOT NULL
	DROP TABLE #TBL_MISSING_UPLOADS_DP

CREATE TABLE #TBL_MISSING_UPLOADS_DP
(
	OHS_ID				VARCHAR(20)
	, WO_CT				INT
	, Missing_Upload	INT
	, Missing_DataPack	INT
	, Upload_Errors		INT
	, Avg_Upload_Days	INT
)

IF OBJECT_ID('tempdb..#TBL_OHS_UTIL') IS NOT NULL
	DROP TABLE #TBL_OHS_UTIL

CREATE TABLE #TBL_OHS_UTIL
(
	OHS_ID		VARCHAR(25)
	, Prod_Days	INT
	, OHS_Days	DEC(10,1)
	, OHS_Util	DEC(10,3)
)

IF OBJECT_ID('tempdb..#TBL_TC') IS NOT NULL
	DROP TABLE #TBL_TC

CREATE TABLE #TBL_TC
(
	OHS_ID		VARCHAR(25)
	, TC_Work	DEC(10,2)
	, TC_PTO	DEC(10,2)
)

--============================================================================================================================================
-- Get ACTIVE Techs from dbo.Examinetics$Resource
--============================================================================================================================================
INSERT INTO #TBL_OHS
	SELECT	COALESCE(SUP.No_, '999999') AS SUP_ID
			, COALESCE(SUP.[Last Name] + ', ' + SUP.[First Name], 'Not Assigned') AS SUP_NAME
			, R.No_						AS OHS_ID
			, R.Name					AS OHS_NAME
			, R.[Resource Group No_]	AS RES_Group
			, R.[rank]					AS RES_Rank
	FROM dbo.Examinetics$Resource R
		LEFT OUTER JOIN dbo.Examinetics$Employee E
		LEFT OUTER JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
				ON E.No_ = R.No_
	WHERE R.Blocked = 0
		AND R.placeholder = 0
		AND R.[Resource Group No_] NOT IN ('OHS_NURSE', 'OHS_EXTRA', 'MMP_XRAY_TEMP', 'MMP_NURSE_TEMP', 'MMP_TEMP', 'OHS_TEMP', 'MMCM', 'RELO DRIVER')
		--AND CHARINDEX('Nurse', R.Name) = 0
		AND CHARINDEX('COVID', [Resource Group No_]) = 0

--	SELECT * FROM #TBL_OHS ORDER BY OHS_NAME

--============================================================================================================================================
-- Get #TBL_MISSING_UPLOADS
--============================================================================================================================================
INSERT INTO #TBL_MISSING_UPLOADS_DP
	SELECT	OHS_ID
			, COUNT(DISTINCT WO_No) AS WO_CT
			, SUM(Missing_Upload) AS Missing_Upload
			, SUM(Missing_DataPack) AS Missing_DataPack
			, SUM(Upload_Total_Errors) AS Upload_Errors
			, SUM(CASE WHEN Avg_Upload_Days > 1 THEN 1 ELSE 0 END) AS Avg_Upload_Days
	FROM
	(
		SELECT	DISTINCT RSE.OHS_ID
				, DATEADD (DAY, - DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) AS WeekOf
				, WOH.No_ AS WO_No
				, S.Service_Date
				, WOL.TEST_CATEGORY
				, COALESCE(B.EMP_CT, 0) as DP_Tests
				, CASE WHEN COALESCE(B.EMP_CT, 0) = 0 THEN 1 ELSE 0 END AS Missing_Upload
				, CASE WHEN B.Date_Received_DCP IS NULL THEN 1 ELSE 0 END AS Missing_DataPack
				, COALESCE(FDI.Upload_Total_Errors, 0) AS Upload_Total_Errors
				--, FDI.Upload_Test_Date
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
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
					WHERE Type = 1
						AND Purpose = 'SHIFT'
						AND No_ <> ''
				) RSE ON RSE.WO_No = WOH.No_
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
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_CVisit
								WHERE ImportStatus NOT IN ('DUPLICATE')
								GROUP BY ImportId

								-- Hearing
								UNION ALL
								SELECT	ImportId
										, 'HEARING'	AS FDI_TEST_CATEGORY
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_Hearing
								WHERE ImportStatus NOT IN ('Warning', 'Complete_Not_Imported')
								GROUP BY ImportId

								-- RespFit
								UNION ALL
								SELECT	ImportId
										, 'RESPFIT' AS FDI_TEST_CATEGORY
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_RespFit 
								WHERE ImportStatus NOT IN ('Warning', 'Duplicate')
								GROUP BY ImportId

								UNION ALL
								SELECT	ImportId
										, 'RESPFIT' AS FDI_TEST_CATEGORY
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_Qualfit
								GROUP BY ImportId

								-- Spiro
								UNION ALL
								SELECT	ImportId
										, 'SPIROMETRY' AS FDI_TEST_CATEGORY
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_Spiro 
								WHERE COALESCE(Calibration, '') <> 'True'
									AND ImportStatus NOT IN ('DUPLICATE', 'DELETE')
								GROUP BY ImportId
						) F ON F.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, F.FDI_TEST_CATEGORY
				) FDI ON FDI.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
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
				) B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
					AND B.DP_TEST_CATEGORY = WOL.TEST_CATEGORY
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
			--AND RSE.OHS_ID = '101325'		--AND WOH.No_ = '548919'
	) S
	GROUP BY OHS_ID

--SELECT * FROM #TBL_MISSING_UPLOADS_DP where OHS_ID = '101497'

--============================================================================================================================================
-- Get #TBL_OHS_UTIL
--============================================================================================================================================
INSERT INTO #TBL_OHS_UTIL
	SELECT	X.OHS_ID
			, SUM(X.Prod_Days) AS Prod_Days
			, CONVERT(DEC(10,1), SUM(COALESCE(RSE.Total_Days, 0))) AS OHS_Days
			, CONVERT(DEC(10,3), ROUND((SUM(COALESCE(RSE.Total_Days, 0)) * 1) / SUM(X.Prod_Days), 2)) AS OHS_Util
	FROM
	(
		SELECT	OHS.OHS_ID
				, D.FullDate
				, D.Prod_Days
		FROM #TBL_OHS OHS
			CROSS JOIN
				(
					SELECT FullDate
							, CONVERT(INT, ProductionDays) AS Prod_Days
					FROM MIS_Reports.dbo.Tableau_DimDate
					WHERE FullDate BETWEEN @PARM_START AND @PARM_STOP
				) D
	) X
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_FactOHSDays RSE ON RSE.RSE_No = X.OHS_ID
														AND RSE.DTE = X.FullDate
														AND RSE.Purpose = 'SHIFT'
	GROUP BY X.OHS_ID

	 --SELECT * FROM #TBL_OHS_UTIL where ohs_id = '101254'
--============================================================================================================================================
-- Get #TBL_TC
--============================================================================================================================================
INSERT INTO #TBL_TC
	SELECT	X.OHS_ID
			, CONVERT(DEC(10,2), ROUND(AVG(TC.ST + TC.OT + TC.DT), 2)) AS TC_Work
			, SUM(TC.Final_PTO + TC.Rotation + TC.Holiday + TC.Jury + TC.Bereave) AS TC_PTO
	FROM
	(
		SELECT	OHS.OHS_ID
				, D.WeekOf
		FROM #TBL_OHS OHS
			CROSS JOIN
				(
					SELECT WeekOf
					FROM MIS_Reports.dbo.Tableau_DimDate
					WHERE WeekOf BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY WeekOf
				) D
	) X
		INNER JOIN MIS_Reports.dbo.NAV_Tech_Timecard_Summary TC ON TC.Res_No = X.OHS_ID
																AND TC.WeekOf = X.WeekOf
GROUP BY OHS_ID
--SELECT * FROM #TBL_TC


SELECT	OHS.SUP_ID
		, OHS.SUP_NAME
		, OHS.OHS_ID
		, OHS.OHS_NAME
		, OHS.RES_Group
		, OHS.RES_Rank
		, @PARM_START AS Period_Start
		, @PARM_STOP AS Period_Stop
		, DP.WO_CT			
		, DP.Missing_Upload
		, DP.Missing_DataPack
		, DP.Upload_Errors
		, DP.Avg_Upload_Days
		, UTIL.OHS_Days
		, UTIL.OHS_Util
		, UTIL.Prod_Days
		, TC.TC_Work
		, TC.TC_PTO	
FROM #TBL_OHS OHS
	LEFT OUTER JOIN #TBL_MISSING_UPLOADS_DP DP ON DP.OHS_ID = OHS.OHS_ID
	LEFT OUTER JOIN #TBL_OHS_UTIL UTIL ON UTIL.OHS_ID = OHS.OHS_ID
	LEFT OUTER JOIN #TBL_TC TC ON TC.OHS_ID = OHS.OHS_ID
ORDER BY OHS.SUP_NAME
		, OHS.OHS_NAME