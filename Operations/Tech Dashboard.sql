DECLARE @PARM_YR	INT
DECLARE @PARM_QTR	INT
DECLARE @PARM_OHS	VARCHAR(25)

SET @PARM_YR = 2021
SET @PARM_QTR = 1
SET @PARM_OHS	= '100555'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT MIN(AccountingPeriodStartDate) FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_YR AND AccountingPeriodQuarter = @PARM_QTR)
SET @PARM_STOP	= (SELECT MAX(AccountingPeriodStopDate) FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_YR AND AccountingPeriodQuarter = @PARM_QTR)

--select @PARM_START, @PARM_STOP
--======================================================================================================================================
-- EXAM_OHS_Demo
--======================================================================================================================================
SELECT	R.No_						AS RSE_No
		, R.Name					AS RSE_Name
		, R.[Resource Group No_]	AS Resource_Group
		, R.Address					AS RSE_Address
		, R.City					AS RSE_City
		, R.County					AS RSE_State
		, R.[Post Code]				AS RSE_PostCode
		, R.[rank]					AS [Rank]
		, CASE WHEN R.Blocked = 0 THEN 'Yes' ELSE 'No' END AS Active
		, CONVERT(VARCHAR(10), COALESCE(NULLIF(R.[Employment Date], '17530101'), NULLIF(E.[Employment Date], '17530101')), 101) AS Employment_Date
		, COALESCE(NULLIF(CONVERT(VARCHAR(10), CASE WHEN COALESCE(R.Blocked, E.Blocked) = 1 THEN COALESCE(NULLIF(E.[Termination Date], '17530101'), E.[Last Date Modified], R.[Last Date Modified]) END, 101), ''), 'N/A')	 AS Termination_Date
		, COALESCE(SUP.[Last Name] + ', ' + SUP.[First Name], 'Not Assigned') AS Supervisor
		, RM.type					AS Region_Type
		, RM.name					AS Region_Name
		, RR1.Techs_Region_Count	AS Techs_Region_Count
		, E.Picture					AS RSE_Picture
FROM EXM_NAVISION.dbo.Examinetics$Resource R
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Employee E
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
			ON E.No_ = R.No_
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR
			INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
																AND RM.date_start <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
																AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
																AND	 RR.type = 'PERSON'
			INNER JOIN 
				(
					SELECT	region_no AS Region_No
							, COUNT(*) AS Techs_Region_Count
					FROM EXM_NAVISION.dbo.Examinetics$region_rule
					WHERE type = 'PERSON'
					GROUP BY region_no
				) RR1 ON RR1.Region_No = RR.region_no
		ON RR.target = R.No_
WHERE R.No_ = @PARM_OHS
/*
--======================================================================================================================================
--EXAM_OHS_Hours
--======================================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CHART'))
DROP TABLE #TBL_CHART;

CREATE TABLE #TBL_CHART
(
	Res_No	VARCHAR(25)
	, WeekOf	DATETIME
	, Total_Hrs	DEC(10,2)

)

INSERT INTO #TBL_CHART
	SELECT	Res_No
			, WeekOf
			, [Tot Prod Hrs] AS Total_Hrs
	FROM MIS_Reports.dbo.NAV_Tech_Timecard_Summary
	WHERE Res_No = @PARM_OHS
		AND WeekOf BETWEEN @PARM_START AND @PARM_STOP
	ORDER BY WeekOf	

SELECT	T.Res_No
		, T.WeekOf 
		, T.Total_Hrs
		, ((C.Slope * ROW_NUMBER() OVER (ORDER BY T.WeekOf)) + C.Intercept) AS Trend_Hrs			
FROM #TBL_CHART T
	CROSS JOIN
		(
			SELECT	SLOPE
					, (SumY - (SLOPE * SumX)) / SampleSize	AS Intercept
			FROM
			(
				SELECT (SampleSize * SumXY - SumX * SumY) / (SampleSize * SumXX - POWER(SumX,2)) AS Slope
						, SampleSize
						, SumX
						, SumY
				FROM
				(
					SELECT	COUNT(*)				AS SampleSize
							, SUM(ROWNO)			AS SumX
							, SUM(Trend_Hrs)		AS SumY
							, SUM(ROWNO * ROWNO)	AS SumXX
							, SUM(Trend_Hrs * Trend_Hrs)	AS SumYY
							, SUM(ROWNO * Trend_Hrs)	AS SumXY
					FROM
					(
						SELECT	ROW_NUMBER() OVER (ORDER BY WeekOf) AS ROWNO
								, WeekOf
								, Total_Hrs AS Trend_Hrs
						FROM #TBL_CHART
					) X
				) S
			) I
		) C
ORDER BY T.WeekOf

--======================================================================================================================================
--EXAM_OHS_Locations
--======================================================================================================================================
SELECT	D.AccountingPeriodName AS Period_Name
		, DENSE_RANK() OVER (ORDER BY D.AccountingPeriodNumber) AS Group_No
		, D.WeekOf
		, CASE WHEN RSE.WO_no = 'NON-WO TIME' THEN '' ELSE LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) END AS CSC
		, CASE WHEN RSE.WO_no = 'NON-WO TIME' THEN CASE WHEN RSE.Purpose = 'MAINTENANCE' THEN 'MAINT' WHEN RSE.Purpose = 'TRAINING' THEN 'TRAIN' ELSE RSE.Purpose END ELSE RSE.WO_no END AS WO_No
		, CASE WHEN RSE.WO_no = 'NON-WO TIME' THEN CASE WHEN RSE.Purpose = 'MAINTENANCE' THEN 'MAINT' WHEN RSE.Purpose = 'TRAINING' THEN 'TRAIN' ELSE RSE.Purpose END ELSE WOH.[Service City] + ', ' + WOH.[Service State] END AS Location
		, SUM(RSE.duration_actual) - SUM(RSE.break_time) AS Hrs
FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts RSE
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.WO_no
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = RSE.Date
	WHERE RSE.Res_no = @PARM_OHS
		AND Date BETWEEN @PARM_START AND @PARM_STOP
		--AND RSE.WO_no <> 'NON-WO TIME'
GROUP BY D.AccountingPeriodName
		, D.AccountingPeriodNumber
		, D.WeekOf
		, CASE WHEN RSE.WO_no = 'NON-WO TIME' THEN '' ELSE LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) END
		, CASE WHEN RSE.WO_no = 'NON-WO TIME' THEN CASE WHEN RSE.Purpose = 'MAINTENANCE' THEN 'MAINT' WHEN RSE.Purpose = 'TRAINING' THEN 'TRAIN' ELSE RSE.Purpose END ELSE RSE.WO_no END
		, CASE WHEN RSE.WO_no = 'NON-WO TIME' THEN CASE WHEN RSE.Purpose = 'MAINTENANCE' THEN 'MAINT' WHEN RSE.Purpose = 'TRAINING' THEN 'TRAIN' ELSE RSE.Purpose END ELSE WOH.[Service City] + ', ' + WOH.[Service State] END
ORDER BY D.WeekOf
*/
--======================================================================================================================================
--EXAM_QuailityOfWork
--======================================================================================================================================
DECLARE @PARM_DATE	DATETIME
SET @PARM_DATE = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

IF OBJECT_ID('tempdb..#TBL_MISSING_UPLOADS_DP') IS NOT NULL
	DROP TABLE #TBL_MISSING_UPLOADS_DP

CREATE TABLE #TBL_MISSING_UPLOADS_DP
(
	OHS_ID				VARCHAR(20)
	, Period_Name		VARCHAR(35)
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
	OHS_ID			VARCHAR(25)
	, Period_Name	VARCHAR(35)
	, OHS_Days		DEC(10,1)
	, OHS_Util		DEC(10,3)
)

--============================================================================================================================================
-- Get #TBL_MISSING_UPLOADS
--============================================================================================================================================
--INSERT INTO #TBL_MISSING_UPLOADS_DP
--	SELECT	OHS_ID
--			, Period_Name
--			, COUNT(DISTINCT WO_No) AS WO_CT
--			, SUM(Missing_Upload) AS Missing_Upload
--			, SUM(Missing_DataPack) AS Missing_DataPack
--			, SUM(Upload_Total_Errors) AS Upload_Errors
--			, SUM(CASE WHEN Avg_Upload_Days > 1 THEN 1 ELSE 0 END) AS Avg_Upload_Days
--	FROM
--	(
SELECT	DISTINCT RSE.OHS_ID
		, D.AccountingPeriodNumber AS Period_No
		, D.AccountingPeriodName AS Period_Name
		, WOH.No_ AS WO_No
		, WOH.[Customer Name] AS Customer_Name
		, CASE	WHEN CHARINDEX('.', WOH.[Account Administrator]) > 0 
				THEN LEFT(WOH.[Account Administrator], CHARINDEX('.', WOH.[Account Administrator]) - 1) 
				ELSE WOH.[Account Administrator] END AS CSC
		, S.Service_Date
		, CASE WHEN WOH.NUT_program = 1 AND U.UNIT IS NULL THEN 'NUT' ELSE U.UNIT END AS WO_UNIT
		, WOL.TEST_CATEGORY
		, COALESCE(B.EMP_CT, 0) as DP_Tests
		, CASE WHEN COALESCE(B.EMP_CT, 0) = 0 THEN 1 ELSE 0 END AS Missing_Upload
		, CASE WHEN B.Date_Received_DCP IS NULL THEN 1 ELSE 0 END AS Missing_DataPack
		, COALESCE(FDI.Upload_Total_Errors, 0) AS Upload_Total_Errors
		, CASE WHEN DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date, B.Date_Created, @PARM_DATE)) < 0 THEN 0 ELSE DATEDIFF(DAY, S.Service_Date, COALESCE(FDI.Upload_Test_Date, B.Date_Created, @PARM_DATE)) END AS Avg_Upload_Days
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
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
	AND RSE.OHS_ID = @PARM_OHS
	--) S
	--GROUP BY OHS_ID
	--		, Period_Name

--SELECT * FROM #TBL_MISSING_UPLOADS_DP where OHS_ID = '101497'
/*
--============================================================================================================================================
-- Get #TBL_OHS_UTIL
--============================================================================================================================================
INSERT INTO #TBL_OHS_UTIL
	SELECT	@PARM_OHS AS OHS_ID
			, D.AccountingPeriodName AS Period_Name
			, CONVERT(DEC(10,1), SUM(COALESCE(RSE.Total_Days, 0))) AS OHS_Days
			, CONVERT(DEC(10,3), ROUND((SUM(COALESCE(RSE.Total_Days, 0)) * 1) / SUM(D.ProductionDays), 2)) AS OHS_Util
	FROM MIS_Reports.dbo.Tableau_DimDate D
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_FactOHSDays RSE ON RSE.RSE_No = @PARM_OHS
														AND RSE.DTE = D.FullDate
														AND RSE.Purpose = 'SHIFT'
		WHERE D.FullDate BETWEEN @PARM_START AND @PARM_STOP
			AND D.ProductionDays = 1
	GROUP BY D.AccountingPeriodName

	 --SELECT * FROM #TBL_OHS_UTIL where ohs_id = '101254'

SELECT	COALESCE(DP.OHS_ID, UTIL.OHS_ID)	AS OHS_ID
		, COALESCE(DP.Period_Name, UTIL.Period_Name) AS Period_Name
		, COALESCE(DP.Missing_Upload, 0)	AS Missing_Upload
		, COALESCE(DP.Missing_Datapack, 0)	AS Missing_Datapack
		, COALESCE(DP.Upload_Errors, 0)		AS Upload_Errors
		, COALESCE(DP.Avg_Upload_Days, 0)	AS Avg_Upload_Days
		, COALESCE(UTIL.OHS_Days, 0)		AS OHS_Days
		, COALESCE(UTIL.OHS_Util, 0)		AS OHS_Util
FROM #TBL_MISSING_UPLOADS_DP DP
	FULL OUTER JOIN #TBL_OHS_UTIL UTIL ON UTIL.OHS_ID = DP.OHS_ID
									AND UTIL.Period_Name = DP.Period_Name
*/