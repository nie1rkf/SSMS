DECLARE @PARM_WEEKOF	DATETIME
SET @PARM_WEEKOF = '6/24/2018'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (	SELECT	period_start
					FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
					WHERE period_no = 1
						AND CONVERT(INT, RIGHT(period_name, 4)) = YEAR(GETDATE()))
--SET @PARM_STOP = DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
SET @PARM_STOP	= DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_WEEKOF) + 1, @PARM_WEEKOF))

SELECT @PARM_START, @PARM_STOP
/*
IF OBJECT_ID('tempdb..#TBL_OHS') IS NOT NULL
	DROP TABLE #TBL_OHS

CREATE TABLE #TBL_OHS
(
	SUP_ID			VARCHAR(25)
	, SUP_NAME		VARCHAR(30)
	, OHS_ID		VARCHAR(25)
	, OHS_NAME		VARCHAR(30)
)

IF OBJECT_ID('tempdb..#TBL_MISSING_DATAPACKS') IS NOT NULL
    DROP TABLE #TBL_MISSING_DATAPACKS

CREATE TABLE #TBL_MISSING_DATAPACKS
(
	OHS_ID	VARCHAR(25)
	, DP1	INT
	, DP2	INT
	, DP3	INT
)	

--============================================================================================================================================
-- Get ACTIVE Techs from dbo.Examinetics$Resource
--============================================================================================================================================
INSERT INTO #TBL_OHS
	SELECT	COALESCE(SUP.No_, '999999') AS SUP_ID
			, COALESCE(SUP.[Last Name] + ', ' + SUP.[First Name], 'Not Assigned') AS SUP_NAME
			, R.No_						AS OHS_ID
			, R.Name					AS OHS_NAME
	FROM dbo.Examinetics$Resource R
		LEFT OUTER JOIN dbo.Examinetics$Employee E
		LEFT OUTER JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
				ON E.No_ = R.No_
	WHERE R.Blocked = 0
		AND R.placeholder = 0
		AND R.[Resource Group No_] NOT IN ('OHS_NURSE', 'OHS_EXTRA')



--	SELECT * FROM #TBL_OHS ORDER BY OHS_NAME

--============================================================================================================================================
-- Get #TBL_MISSING_DATAPACKS
--============================================================================================================================================
INSERT INTO #TBL_MISSING_DATAPACKS
	SELECT	OHS_ID
			, SUM(DP1) AS DP1
			, SUM(DP2) AS DP2
			, SUM(DP3) AS DP3
	FROM
	(
		SELECT	DISTINCT RSE.OHS_ID
				, DATEADD (D, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) AS WeekOf
				, WOH.No_ AS WO_No
				, CASE	WHEN DATEADD (D, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) < DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
						THEN 1 ELSE 0 END AS DP1
				, CASE	WHEN DATEADD (D, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) = DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
						THEN 1 ELSE 0 END AS DP2
				, CASE WHEN DATEADD (D, -1 * DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) = DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP)))
						THEN 1 ELSE 0 END AS DP3
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, SUM(dcp_override) AS DCP_Override
					FROM dbo.[Examinetics$Work Order Line]
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT DISTINCT A.[Work Order No_] AS WO_No
							, A.No_ AS OHS_ID
					FROM dbo.[Examinetics$Resource Schedule Entry]  A
					WHERE A.TYPE = 1
						AND A.No_ <> ''
				) RSE ON RSE.WO_No = WOH.No_
			LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN ('AUDIO', 'MMP')
			AND WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')
			AND (B.BATCH_ID IS NULL OR B.Date_Received_DCP IS NULL)
			AND WOL.DCP_Override = 0
	) T
	GROUP BY OHS_ID

--============================================================================================================================================
-- Get #TBL_MISSING_UPLOADS
--============================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_MISSING_UPLOADS') IS NOT NULL
	DROP TABLE #TBL_MISSING_UPLOADS

CREATE TABLE #TBL_MISSING_UPLOADS
(
	OHS_ID			VARCHAR(20)
	, WO_CT1		INT
	, UPLOAD_ERRS1	INT
	, AVG_DAYS1		INT
	, WO_CT2		INT
	, UPLOAD_ERRS2	INT
	, AVG_DAYS2		INT
	, WO_CT3		INT
	, UPLOAD_ERRS3	INT
	, AVG_DAYS3		INT
)
*/
--INSERT INTO #TBL_MISSING_UPLOADS
	--SELECT	A.OHS_ID
	--		, SUM(CASE	WHEN A.WeekOf < DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
	--				THEN 1 ELSE 0 END) AS WO_CT1
	--		, SUM(CASE	WHEN A.WeekOf < DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
	--				THEN COALESCE(FDI.Upload_Total_Errors, 0) ELSE 0 END) AS UPLOAD_ERRS1
	--		, AVG(CASE	WHEN A.WeekOf < DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
	--				THEN DATEDIFF(DAY, A.TEST_DATE, COALESCE(FDI.Upload_Test_Date, DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))) ELSE 0 END) AS AVG_DAYS1

	--		, SUM(CASE	WHEN A.WeekOf = DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
	--				THEN 1 ELSE 0 END) AS WO_CT2
	--		, SUM(CASE	WHEN A.WeekOf = DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
	--				THEN COALESCE(FDI.Upload_Total_Errors, 0) ELSE 0 END) AS UPLOAD_ERRS2
	--		, AVG(CASE	WHEN A.WeekOf = DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))))
	--				THEN DATEDIFF(DAY, A.TEST_DATE, COALESCE(FDI.Upload_Test_Date, DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))) ELSE 0 END) AS AVG_DAYS2

	--		, SUM(CASE WHEN A.WeekOf = DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP)))
	--				THEN 1 ELSE 0 END) AS WO_CT3
	--		, SUM(CASE WHEN A.WeekOf = DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP)))
	--				THEN COALESCE(FDI.Upload_Total_Errors, 0) ELSE 0 END) AS UPLOAD_ERRS3
	--		, AVG(CASE WHEN A.WeekOf = DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))), CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP)))
	--				THEN DATEDIFF(DAY, A.TEST_DATE, COALESCE(FDI.Upload_Test_Date, DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))) ELSE 0 END) AS AVG_DAYS3
	SELECT *
	FROM
	(
		SELECT	DISTINCT RSE.OHS_ID		AS OHS_ID
				, WOH.No_				AS WO_No
				, DATEADD (D, -1 * DATEPART(WEEKDAY, RSE.RSE_DATE) + 1, RSE.RSE_DATE) AS WeekOf
				, RSE.RSE_DATE			AS TEST_DATE
				, WOL.TEST_CATEGORY		AS TEST_CATEGORY
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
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
																		FROM dbo.[Examinetics$Work Order Comment] 
																		WHERE Code = 'SSER' 
																			AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%')) THEN 'RESPFIT QNFT' 
										WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
										ELSE T.dp_table END AS TEST_CATEGORY
						FROM dbo.[Examinetics$Work Order Line] W
							INNER JOIN dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE  (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0) 
							AND W.TYPE IN ('PANEL')
							AND (T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION')
								OR (T.dp_table = 'RESPFIT' AND T.abbrev = 'QLFT')
								OR (T.dp_table = 'RESPFIT' 
									AND T.abbrev = 'QNFT'
									AND W.[Work Order No_] IN (	SELECT [Document No_] 
																FROM dbo.[Examinetics$Work Order Comment] 
																WHERE Code = 'SSER' 
																	AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
								, CASE	WHEN T.dp_table = 'RESPFIT'	
											AND T.abbrev = 'QNFT'
											AND W.[Work Order No_] IN (	SELECT [Document No_] 
																		FROM dbo.[Examinetics$Work Order Comment] 
																		WHERE Code = 'SSER' 
																			AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%')) THEN 'RESPFIT QNFT' 
										WHEN T.dp_table = 'RESPFIT'	AND T.abbrev = 'QLFT' THEN 'RESPFIT QLFT' 
										ELSE T.dp_table END AS TEST_CATEGORY
						FROM dbo.[Examinetics$Work Order Line] W
							INNER JOIN dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0) -- AND W.[Billing Option] = 'BILLABLE')
							AND W.TYPE IN ('TEST')
							AND (T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION')
								OR (T.dp_table = 'RESPFIT' AND T.abbrev = 'QLFT')
								OR (T.dp_table = 'RESPFIT' 
									AND T.abbrev = 'QNFT'
									AND W.[Work Order No_] IN (	SELECT [Document No_] 
																FROM dbo.[Examinetics$Work Order Comment] 
																WHERE Code = 'SSER' 
																	AND (Comment LIKE '%PORTCOUNT%' OR Comment LIKE '%PORTA%' OR Comment LIKE '%PCT%'))))
					) A
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN 
				(	
					SELECT	R1.[Work Order No_]		AS WO_No
							, R1.No_				AS OHS_ID
							, R1.[Date] AS RSE_DATE
					FROM dbo.[Examinetics$Resource Schedule Entry] R1
					WHERE R1.TYPE = 1
						AND R1.PURPOSE = 'SHIFT'
						AND R1.No_ <> ''
				) RSE ON RSE.WO_No = WOL.WO_No
		WHERE RSE.RSE_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
			AND WOH.service_type IN ('AUDIO', 'MMP')
			AND RSE.OHS_ID = '100041'
	) A
		LEFT OUTER JOIN
			(
				SELECT	WO_No						
						, FDI_TEST_CATEGORY			
						, Upload_Test_Date			
						, Upload_Total_Errors		
				FROM
				(
					-- Hearing
					SELECT	I.WorkOrder					AS WO_No
							, 'HEARING'					AS FDI_TEST_CATEGORY
							, S.Test_Date				AS Upload_Test_Date
							, SUM(S.Total_Errors)		AS Upload_Total_Errors
					FROM DataPipe_PROD.dbo.EXM_FDI_Import I
						INNER JOIN 
							(
								SELECT	ImportId
										, CONVERT(DATETIME, CONVERT(DATE, Test_Date)) AS Test_Date
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_Hearing
								WHERE ImportStatus NOT IN ('Warning', 'Complete_Not_Imported')
								GROUP BY ImportId
										, CONVERT(DATETIME, CONVERT(DATE, Test_Date))
							) S ON S.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, S.Test_Date

					-- RespFit
					UNION ALL
					SELECT	I.WorkOrder					AS WO_No
							, 'RESPFIT QNFT'			AS FDI_TEST_CATEGORY
							, S.Test_Date				AS Upload_Test_Date
							, SUM(S.Total_Errors)		AS Upload_Total_Errors
					FROM DataPipe_PROD.dbo.EXM_FDI_Import i
						INNER JOIN 
							(
								SELECT	ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_RespFit 
								WHERE ImportStatus NOT IN ('Warning', 'Duplicate')
								GROUP BY ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate))
							) S ON S.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, S.Test_Date

					UNION ALL
					SELECT	I.WorkOrder					AS WO_No
							, 'RESPFIT QLFT'			AS FDI_TEST_CATEGORY
							, S.Test_Date				AS Upload_Test_Date
							, SUM(S.Total_Errors)		AS Upload_Total_Errors
					FROM DataPipe_PROD.dbo.EXM_FDI_Import i
						INNER JOIN 
							(
								SELECT	ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_Qualfit
								GROUP BY ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate))
							) S ON S.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, S.Test_Date

					-- Vision
					UNION ALL
					SELECT	I.WorkOrder					AS WO_No
							, 'VISION'					AS FDI_TEST_CATEGORY
							, S.Test_Date				AS Upload_Test_Date
							, SUM(S.Total_Errors)		AS Upload_Total_Errors
					FROM DataPipe_PROD.dbo.EXM_FDI_Import i
						INNER JOIN 
							(
								SELECT	ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_Vision
								WHERE ImportStatus NOT IN ('DUPLICATE')
								GROUP BY ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate))
							) S ON S.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, S.Test_Date

					-- CVisit
					UNION ALL
					SELECT	I.WorkOrder					AS WO_No
							, 'CVISIT'					AS FDI_TEST_CATEGORY
							, S.Test_Date				AS Upload_Test_Date
							, SUM(S.Total_Errors)		AS Upload_Total_Errors
					FROM DataPipe_PROD.dbo.EXM_FDI_Import i
						INNER JOIN 
							(
								SELECT	ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_CVisit
								WHERE ImportStatus NOT IN ('DUPLICATE')
								GROUP BY ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate))
							) S ON S.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, S.Test_Date

					-- Spiro
					UNION ALL
					SELECT	I.WorkOrder					AS WO_No
							, 'SPIROMETRY'				AS FDI_TEST_CATEGORY
							, S.Test_Date				AS Upload_Test_Date
							, SUM(S.Total_Errors)		AS Upload_Total_Errors
					FROM DataPipe_PROD.dbo.EXM_FDI_Import I
						INNER JOIN 
							(
								SELECT	ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS Test_Date
										, COUNT(CASE WHEN ImportStatus <> 'PROCESSED' OR ImportStatus IS NULL THEN Employee_ID END) AS Total_Errors
								FROM DataPipe_PROD.dbo.EXM_FDI_Spiro 
								WHERE COALESCE(Calibration, '') <> 'True'
									AND ImportStatus NOT IN ('DUPLICATE', 'DELETE')
								GROUP BY ImportId
										, CONVERT(DATETIME, CONVERT(DATE, TestDate))
							) S ON S.ImportId = I.ImportId
					GROUP BY I.WorkOrder
							, S.Test_Date
				) T
			) FDI ON FDI.WO_No = A.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
				AND FDI.Upload_Test_Date = A.TEST_DATE
				AND FDI.FDI_TEST_CATEGORY = A.TEST_CATEGORY

			LEFT OUTER JOIN  -- See if tests are in DataPipe
				(
 					SELECT	'HEARING' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM DataPipe_PROD.dbo.HEARING X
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
					FROM DataPipe_PROD.dbo.RESPFIT X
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
					FROM DataPipe_PROD.dbo.CVISIT X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.VISIT_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.VISIT_DATE

					UNION ALL
 					SELECT	'SPIROMETRY' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM DataPipe_PROD.dbo.SPIROMETRY X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.TEST_DATE

					UNION ALL
 					SELECT	'VISION' AS TEST_CATEGORY
							, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
							, X.TEST_DATE
							, COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
					FROM DataPipe_PROD.dbo.VISION X
						INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY  COALESCE(B.WO_No, 'B' + X.BATCH_ID)
							, X.TEST_DATE
				) X ON X.WO_No = A.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
					AND X.TEST_DATE = A.TEST_DATE
					AND X.TEST_CATEGORY = A.TEST_CATEGORY
	WHERE (Upload_Total_Errors > 0
		OR COALESCE(X.EMP_CT, 0) = 0)
	--GROUP BY A.OHS_ID
	ORDER BY A.OHS_ID

-- SELECT * FROM #TBL_MISSING_UPLOADS WHERE OHS_ID = '100041'
/*
IF OBJECT_ID('tempdb..#TBL_OHS_UTIL') IS NOT NULL
	DROP TABLE #TBL_OHS_UTIL

CREATE TABLE #TBL_OHS_UTIL
(
	OHS_ID		VARCHAR(20)
	, CAP_DAY	DEC(10,1)
	, OHS_Day	DEC(10,1)
	, OHS_Util	DEC(10,3)
)

INSERT INTO #TBL_OHS_UTIL
	SELECT	X.OHS_ID
			, CONVERT(DEC(10,1), SUM(X.CAP_DAY)) AS CAP_DAY
			, CONVERT(DEC(10,1), SUM(COALESCE(N.OHS_Day, 0))) AS OHS_Day
			, CONVERT(DEC(10,3), ROUND((SUM(COALESCE(N.OHS_Day, 0)) * 1) / SUM(X.CAP_DAY), 2)) AS OHS_Util
	FROM
	(
		SELECT	OHS.OHS_ID
				, D.DTE
				, D.CAP_DAY
		FROM #TBL_OHS OHS
			CROSS JOIN
				(
					SELECT	DTE
							, CASE WHEN (DATEPART(WEEKDAY, DTE) IN (2,3,4,5,6)) THEN 1 ELSE 0 END - CASE WHEN holiday IS NULL THEN 0 ELSE 1 END AS CAP_DAY
					FROM	
					(
						SELECT	DATEADD(DAY, Date_Index -1, DATEADD(DAY, -6, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP)))) AS DTE
						FROM MIS_Reports.dbo.Date_Index A
					) D
						LEFT OUTER JOIN
							(
								SELECT	holiday
								FROM EXM_NAVISION.dbo.Examinetics$EXM_Holidays
							) H ON DATEPART(YEAR, H.holiday) = DATEPART(YEAR, D.DTE)
								AND DATEPART(MONTH, H.holiday) = DATEPART(MONTH, D.DTE)
								AND DATEPART(DAY, H.holiday) = DATEPART(DAY, D.DTE) 
					WHERE DTE <= CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))
				) D
	) X
		LEFT OUTER JOIN
			(
				SELECT	RSE.No_ AS OHS_ID
						, RSE.Date AS RSE_DATE
						, COALESCE(MIS_Reports.dbo.uf_NAV_RSE_UnitOHSDay(WOH.No_, 'OHS', RSE.No_, RSE.Date), 0) AS OHS_Day
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
																			AND RSE.Type = 1
																			AND RSE.Purpose = 'SHIFT'
																			AND RSE.No_ <> ''
																			AND RSE.Class NOT IN ('OHS_NURSE')
				WHERE S.Service_Date BETWEEN DATEADD(DAY, -6, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))) AND CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))
					AND WOH.service_type IN ('AUDIO', 'MMP')
					AND WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			) N ON N.OHS_ID = X.OHS_ID COLLATE Latin1_General_100_CI_AS
				AND N.RSE_DATE = X.DTE
	GROUP BY X.OHS_ID

IF OBJECT_ID('tempdb..#TBL_TC') IS NOT NULL
	DROP TABLE #TBL_TC

CREATE TABLE #TBL_TC
(
	OHS_ID			VARCHAR(20)
	, ST			DEC(10,2)
	, OT			DEC(10,2)
	, DT			DEC(10,2)
	, PTO			DEC(10,2)
	, PROD_OFF_PTO	DEC(10,2)
	, ROT			DEC(10,2)
	, HOL			DEC(10,2)
	, JURY			DEC(10,2)
	, BEREAVEMENT	DEC(10,2)
)

DECLARE @PARM_TC_START	DATETIME
DECLARE @PARM_TC_STOP	DATETIME
SET @PARM_TC_START	= DATEADD(DAY, -6, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP)))
SET @PARM_TC_STOP	= CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP))

INSERT INTO #TBL_TC
	SELECT	OHS_ID
 			, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('ST', OHS_ID, @PARM_TC_START, @PARM_TC_STOP)	AS ST 
			, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('OT', OHS_ID, @PARM_TC_START, @PARM_TC_STOP) AS OT 
			, Nav_Reports.dbo.NAV_OHS_RuleHours_V2('DT', OHS_ID, @PARM_TC_START, @PARM_TC_STOP)	AS DT
			, COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_TC_START, @PARM_TC_STOP, OHS_ID, 'PTO'), 0)
				+ COALESCE(Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_TC_START, @PARM_TC_STOP, OHS_ID, 'UNSCHED_PTO'), 0) AS PTO
			, Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_TC_START, @PARM_TC_STOP, OHS_ID, 'PROD_OFF_PTO') AS PROD_OFF_PTO
			, Nav_Reports.dbo.NAV_OHS_ROTHours(@PARM_TC_START, @PARM_TC_STOP, OHS_ID)			AS ROT
			, Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_TC_START, @PARM_TC_STOP, OHS_ID, 'HOLIDAY') AS HOL
			, Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_TC_START, @PARM_TC_STOP, OHS_ID, 'JURY') AS JURY
			, Nav_Reports.dbo.NAV_OHS_SumHours_V2(@PARM_TC_START, @PARM_TC_STOP, OHS_ID, 'BEREAVEMENT') AS BEREAVEMENT
	FROM #TBL_OHS

-- SELECT * FROM #TBL_TC

SELECT	OHS.SUP_ID
		, OHS.SUP_NAME
		, OHS.OHS_ID
		, OHS.OHS_NAME
		, CONVERT(DATETIME, CONVERT(DATE, @PARM_START)) AS START_DATE
		, CONVERT(DATETIME, CONVERT(DATE, @PARM_STOP)) AS END_DATE
		, DP.DP1
		, DP.DP2
		, DP.DP3
		, UL.WO_CT1
		, UL.UPLOAD_ERRS1
		, UL.AVG_DAYS1
		, UL.WO_CT2
		, UL.UPLOAD_ERRS2
		, UL.AVG_DAYS2
		, UL.WO_CT3
		, UL.UPLOAD_ERRS3
		, UL.AVG_DAYS3
		--, CASE WHEN TC.ST + TC.OT + TC.DT > 0 THEN UTIL.CAP_DAY ELSE 0 END AS CAP_DAY
		--, UTIL.OHS_Day
		--, UTIL.OHS_Util
		--, TC.ST + TC.OT + TC.DT AS HRS_WORKED
		--, TC.PTO + TC.PROD_OFF_PTO + TC.ROT + TC.HOL + TC.JURY + TC.BEREAVEMENT AS HRS_PTO
FROM #TBL_OHS OHS
	LEFT OUTER JOIN #TBL_MISSING_DATAPACKS DP ON DP.OHS_ID = OHS.OHS_ID
	LEFT OUTER JOIN #TBL_MISSING_UPLOADS UL ON UL.OHS_ID = OHS.OHS_ID
	--LEFT OUTER JOIN #TBL_OHS_UTIL UTIL ON UTIL.OHS_ID = OHS.OHS_ID
	--LEFT OUTER JOIN #TBL_TC TC ON TC.OHS_ID = OHS.OHS_ID
ORDER BY OHS.SUP_NAME
		, OHS.OHS_NAME

*/