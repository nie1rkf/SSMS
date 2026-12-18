USE [DataPipe_PROD]
GO

/*
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		RKF
-- Create date: 11/20/2018
-- Description:	WRE Results for the Email Process
-- =============================================
CREATE PROCEDURE [dbo].[sp_WRE_Scheduling_Results]

AS
BEGIN
*/
	SET NOCOUNT ON;
	DECLARE @PARM_DATE			DATETIME
	DECLARE @PARM_WOSTART		DATETIME
	DECLARE @PARM_WOSTOP		DATETIME
	DECLARE @PARM_WRESTART		DATETIME
	DECLARE @PARM_WRESTOP		DATETIME

	SET @PARM_DATE		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	-- Set date range for WO's to evaluate
	SET @PARM_WOSTART	= DATEADD(WEEK, -2, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @PARM_DATE), @PARM_DATE))
	SET @PARM_WOSTOP	= DATEADD(WEEK, -2, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))

	-- Set first of the year and the end of the date range for the SFUR report
	SET @PARM_WRESTART	= CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(DATEADD(WEEK, -2, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @PARM_DATE), @PARM_DATE))) = YEAR(@PARM_DATE)
								THEN DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0) 
								ELSE DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0)) END
	SET @PARM_WRESTOP	= DATEADD(WEEK, -2, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))

	--====================================================================================================================================
	-- INSERT new WO's from the week specified above (@PARM_DATE) into dbo.EXM_WRE_Scheduling
	--====================================================================================================================================
	-- List of Clients that will not receive the WRE Emails
	--====================================================================================================================================
	IF OBJECT_ID('tempdb..#TBL_Client_Exceptions') IS NOT NULL
		DROP TABLE #TBL_Client_Exceptions

	CREATE TABLE #TBL_Client_Exceptions
	(
		ORG2_ID		VARCHAR(12)
		, ORG2_NAME	VARCHAR(50)
	)

	IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
		DROP TABLE #TBL_TEMP

	CREATE TABLE #TBL_TEMP
	(
		ORG2_ID				VARCHAR(12)
		, ORG9_ID			VARCHAR(12)
		, WO_No				VARCHAR(20)
		, Report_To_Send	INT
		, Service_End_Date	DATETIME
		, Execution_Date	DATETIME
	)

	PRINT 'INSERT INTO #TBL_Client_Exceptions: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TBL_Client_Exceptions (ORG2_ID)
		VALUES	  ('100392'), ('100500'), ('100577'), ('100692'), ('100696'), ('100783'), ('100813'), ('100845'), ('100888'), ('100913'), ('100921'), ('100946'), ('100960'), ('100968')
				, ('100983'), ('102050'), ('102096'), ('102110'), ('102140'), ('102154'), ('102186'), ('102232'), ('102320'), ('102354'), ('102394'), ('102425'), ('102457'), ('102489')
				, ('102936'), ('103145'), ('103146'), ('103180'), ('103184'), ('103192'), ('103202'), ('103203'), ('103207'), ('103977'), ('103984'), ('104038'), ('104320'), ('104320')
				, ('104579'), ('110016'), ('110390'), ('110522'), ('110525'), ('110543'), ('110544'), ('110609'), ('110630'), ('110654'), ('110697'), ('110752'), ('110758'), ('110784')
				, ('110803'), ('110865'), ('110904'), ('111016'), ('111225'), ('111248'), ('111251'), ('111279'), ('111419'), ('111426'), ('111564'), ('111612'), ('111741'), ('111766')
				, ('111786'), ('112122'), ('112151'), ('112267'), ('112304'), ('112690'), ('112923'), ('112993'), ('113056'), ('113060'), ('113274'), ('161213'), ('161468'), ('203910')
				, ('102293'), ('112676'), ('112038'), ('104455'), ('100656'), ('102113')

	UPDATE T
	SET T.ORG2_NAME = O.ORG_NAME
	FROM #TBL_Client_Exceptions T
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG2_ID

	-- SELECT * FROM #TBL_Client_Exceptions
	--====================================================================================================================================

	--====================================================================================================================================
	-- INSERT new WO's from the week specified above (@PARM_DATE)
	--====================================================================================================================================
	PRINT 'INSERT new WOs from the week specified @PARM_DATE: ' + CONVERT(VARCHAR(27), GETDATE())
	--INSERT INTO dbo.EXM_WRE_Scheduling (ORG2_ID, ORG9_ID, WO_No, Report_To_Send, Service_End_Date, Execution_Date)
	INSERT INTO #TBL_TEMP (ORG2_ID, ORG9_ID, WO_No, Report_To_Send, Service_End_Date, Execution_Date)
		SELECT	C.[Company No_]			AS ORG2_ID
				, WOC.[Customer No_]	AS ORG9_ID
				, WOH.No_				AS WO_No
				, 0						AS Report_To_Send
				, WOH.[Service End Date] AS Service_End_Date
				, @PARM_DATE			AS Execution_Date
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	WL.[Work Order No_] AS WO_No
							, SUM(WL.[No_ Completed]) AS Audio_Completed
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WL
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$panel] P ON P.panel_no = WL.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$panel_line] PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$test] T ON T.test_no = PL.test_no
																		AND T.dp_table = 'HEARING'
					WHERE WL.TYPE = 'PANEL'
					GROUP BY WL.[Work Order No_]
					HAVING SUM(WL.[No_ Completed]) > 0

					UNION ALL
					SELECT	WL.[Work Order No_] AS WO_No
							, SUM(WL.[No_ Completed]) AS Audio_Completed
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WL
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$test] T ON T.test_no = WL.No_
																		AND T.dp_table = 'HEARING'
					WHERE WL.TYPE = 'TEST'
					GROUP BY WL.[Work Order No_]
					HAVING SUM(WL.[No_ Completed]) > 0
				) P ON P.WO_No = WOH.No_
		WHERE WOH.[Service End Date] BETWEEN @PARM_WOSTART AND @PARM_WOSTOP
			AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')
			AND C.[Company No_] NOT IN (SELECT ORG2_ID COLLATE Latin1_General_100_CI_AS FROM #TBL_Client_Exceptions)

	--select * from dbo.EXM_WRE_Scheduling WHERE ORG9_ID = '153780'
	--====================================================================================================================================

	--====================================================================================================================================
	-- INSERT ORG9_ID's that received tests under the new WOs that were not included in the [Examinetics$Work Order Customers] table
	-- But have tests in DataPipe under those WOs
	--====================================================================================================================================
	PRINT 'INSERT ORG9_ID that received tests under the new WOs that were not included in the WOC: ' + CONVERT(VARCHAR(27), GETDATE())
	--INSERT INTO dbo.EXM_WRE_Scheduling (ORG2_ID, ORG9_ID, WO_No, Service_End_Date, Execution_Date)
	INSERT INTO #TBL_TEMP (ORG2_ID, ORG9_ID, WO_No, Report_To_Send, Service_End_Date, Execution_Date)
		SELECT DISTINCT WRE.ORG2_ID, H1.ORG9_ID, H1.WO_No, 0 AS Report_To_Send, WRE.Service_End_Date, WRE.Execution_Date
		FROM dbo.EXM_WRE_Scheduling WRE
			INNER JOIN 
				(
					SELECT	DISTINCT H.ORG9_ID
							, B.WO_No
							,  WRE1.ORG9_ID AS WRE1_ORG9_ID
					FROM dbo.HEARING H
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
						LEFT OUTER JOIN dbo.EXM_WRE_Scheduling WRE1 ON WRE1.WO_No = B.WO_No
																AND WRE1.ORG9_ID = H.ORG9_ID
																AND WRE1.Report_To_Send IS NULL
					WHERE WRE1.ORG9_ID IS NULL
				) H1 ON H1.WO_No = WRE.WO_No
		WHERE WRE.Report_To_Send IS NULL

	--====================================================================================================================================

	--====================================================================================================================================
	-- INSERT the facilities that had PENDINGs from the last time they were processed and are due to be sent to the client 
	-- After 4 weeks from the last communication
	--====================================================================================================================================
	PRINT 'INSERT the facilities that had PENDINGs from the last time they were processed and are due to be sent to the client : ' + CONVERT(VARCHAR(27), GETDATE())
	--INSERT INTO dbo.EXM_WRE_Scheduling (ORG2_ID, ORG9_ID, WO_No, Service_End_Date, Execution_Date)
	INSERT INTO #TBL_TEMP (ORG2_ID, ORG9_ID, WO_No, Report_To_Send, Service_End_Date, Execution_Date)
		SELECT	A.ORG2_ID, A.ORG9_ID, A.WO_No, A.Report_To_Send, A.Service_End_Date, @PARM_DATE
		FROM dbo.EXM_WRE_Scheduling A
			INNER JOIN 
				(
					SELECT	ORG2_ID
							, ORG9_ID
							, Wo_No
							, MAX(Execution_Date) AS MAX_Execution_Date
					FROM dbo.EXM_WRE_Scheduling S
					WHERE Report_To_Send IN (1, 2) -- 0 = NO PENDING, 1 = First time PENDING, 2 = Repeat every 30 days PENDING, 3 = All PENDING has been completed
					GROUP BY ORG2_ID
							, ORG9_ID
							, Wo_No
					--HAVING DATEADD(WEEK, 4, MAX(Execution_Date)) <= @PARM_DATE
				) B ON B.ORG2_ID = A.ORG2_ID
					AND B.ORG9_ID = A.ORG9_ID
					AND B.Wo_No = A.Wo_No
					AND B.MAX_Execution_Date = A.Execution_Date
			LEFT OUTER JOIN
				(
					SELECT	ORG2_ID
							, ORG9_ID
							, WO_No
					FROM dbo.EXM_WRE_Scheduling
					WHERE Report_To_Send = 3
				) S ON S.ORG2_ID = A.ORG2_ID
					AND S.ORG9_ID = A.ORG9_ID
					AND S.WO_No = A.WO_No
		WHERE A.Report_To_Send IN (1, 2) -- 0 = NO PENDING, 1 = First time PENDING, 2 = Repeat every 30 days PENDING, 3 = All PENDING has been completed
			AND S.ORG9_ID IS NULL

		--select * from #TBL_TEMP
	--====================================================================================================================================

	--====================================================================================================================================
	-- Start the process to find the WRE email candidates using the SFUR calculations
	--====================================================================================================================================
	PRINT 'Start the process to find the WRE email candidates using the SFUR calculations : ' + CONVERT(VARCHAR(27), GETDATE())
	IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
		DROP TABLE #TBL_INITIAL

	CREATE TABLE #TBL_INITIAL
	(
		MARKER			VARCHAR(5)
		, EMPLOYEE_ID	VARCHAR(25)
		, ORG2_ID		VARCHAR(12)
		, ORG9_ID		VARCHAR(12)
		, REG_AGENCY	VARCHAR(20)
		, WO_No			VARCHAR(20)
		, TEST_DATE		DATETIME
		, INT_TEST_DT	DATETIME
		, INT_TEST_TYPE	VARCHAR(10)
		, INT_L_STS		INT
		, INT_R_STS		INT
		, INT_L_PR		INT
		, INT_R_PR		INT
		, INT_SOURCE	VARCHAR(20)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		INT
	)

	IF OBJECT_ID('tempdb..#TBL_ANNUALS') IS NOT NULL
		DROP TABLE #TBL_ANNUALS

	CREATE TABLE #TBL_ANNUALS
	(
		EMPLOYEE_ID		VARCHAR(25)
		, ORG2_ID		VARCHAR(12)
		, ORG9_ID		VARCHAR(12)
		, REG_AGENCY	VARCHAR(20)
		, WO_No			VARCHAR(20)
		, TEST_DATE		DATETIME
		, INT_TEST_DT	DATETIME
		, INT_TEST_TYPE	VARCHAR(10)
		, INT_L_STS		BIT
		, INT_R_STS		BIT
		, INT_L_PR		BIT
		, INT_R_PR		BIT
		, INT_SOURCE	VARCHAR(20)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		BIT
	)

	IF OBJECT_ID('tempdb..#TBL_VAL') IS NOT NULL
		DROP TABLE #TBL_VAL

	CREATE TABLE #TBL_VAL
	(
		EMPLOYEE_ID		VARCHAR(25)
		, REG_AGENCY	VARCHAR(20)
		, INT_TEST_DT	DATETIME
		, VT_TEST_DT	DATETIME  
		, VT_TEST_TYPE	VARCHAR(10)
		, VT_L_STS		INT
		, VT_R_STS		INT
		, VT_L_PR		INT
		, VT_R_PR		INT
		, VT_SOURCE		VARCHAR(20)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		INT
	)

	IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
		DROP TABLE #TBL_RETEST

	CREATE TABLE #TBL_RETEST
	(
		EMPLOYEE_ID		VARCHAR(25)
		, INT_TEST_DT	DATETIME
		, RT_TEST_DT	DATETIME  
		, RT_TEST_TYPE	VARCHAR(10)
		, RT_L_STS		INT
		, RT_R_STS		INT
		, RT_L_PR		INT
		, RT_R_PR		INT
		, RT_SOURCE		VARCHAR(20)
	)

	IF OBJECT_ID('tempdb..#TBL_FINDINGS') IS NOT NULL
		DROP TABLE #TBL_FINDINGS

	CREATE TABLE #TBL_FINDINGS
	(
		EMPLOYEE_ID				VARCHAR(25)
		, INT_TEST_DT			DATETIME
		, MRI_TEST_DT			DATETIME
		, MRI_TYPE_ID			INT
		, Review_Type_Name		VARCHAR(100)
		, Hearing_Ears_Affected	VARCHAR(5)
	)

	IF OBJECT_ID('tempdb..#TBL_FINDINGS_DELETE') IS NOT NULL
		DROP TABLE #TBL_FINDINGS_DELETE

	CREATE TABLE #TBL_FINDINGS_DELETE
	(
		EMPLOYEE_ID	VARCHAR(25)
	)

	IF OBJECT_ID('tempdb..#TBL_REVIEWDATE') IS NOT NULL
		DROP TABLE #TBL_REVIEWDATE

	CREATE TABLE #TBL_REVIEWDATE
	(
		EMPLOYEE_ID			VARCHAR(25)
		, MAX_TEST_DT		DATETIME
		, Last_Review_Date	DATETIME
	)

	IF OBJECT_ID('tempdb..#TBL_RB_FLAG') IS NOT NULL
		DROP TABLE #TBL_RB_FLAG

	CREATE TABLE #TBL_RB_FLAG
	(
		EMPLOYEE_ID		VARCHAR(25)
		, RB_FLAG		INT
		, RB_FLAG_BOTH	INT
		, RB_FLAG_LEFT	INT
		, RB_FLAG_RIGHT	INT
	)

	IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
		DROP TABLE #TBL_FINAL

	CREATE TABLE #TBL_FINAL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, ORG2_ID				VARCHAR(12)
		, ORG2_NAME				VARCHAR(50)
		, ORG9_ID				VARCHAR(12)
		, ORG9_NAME				VARCHAR(50)
		, WO_No					VARCHAR(20)
		, PENDING_STS_RETEST	INT
		, PENDING_REC_RETEST	INT
		, PENDING_QUEST			INT
		, PENDING_ADDITIONAL_INFO	INT
	)

	--=============================================================================================================================================================================================
	-- #TBL_INITIAL
	--=============================================================================================================================================================================================
	INSERT INTO #TBL_INITIAL 
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, B.WO_No
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, COALESCE(EH.Left_STS, 0)	AS INT_L_STS		
					, COALESCE(EH.Right_STS, 0) AS INT_R_STS		
					, COALESCE(EH.Left_PR, 0)	AS INT_L_PR		
					, COALESCE(EH.Right_PR, 0)	AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
								AND B.Historical = 0
			INNER JOIN
				(
					SELECT	DISTINCT ORG2_ID
							, ORG9_ID
					FROM #TBL_TEMP
					WHERE Execution_Date = @PARM_DATE
						--AND Report_To_Send IS NULL
				) WRE ON WRE.ORG2_ID = H.ORG2_ID
					AND WRE.ORG9_ID = H.ORG9_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.TEST_DATE BETWEEN @PARM_WRESTART AND @PARM_WRESTOP
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			AND H.TEST_TYPE IN ('B','P','A','H','T','O','R')
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_INITIAL WHERE employee_id = @PARM_INTERNALID

	--=============================================================================================================================================================================================
	-- If there are any TEST_TYPE = 'R' in the Initial Tests, delete any future tests within the date range where TEST_TYPE IN (B, P, A, H, T, O) that show NO STS
	DELETE 
	FROM #TBL_INITIAL
	WHERE EMPLOYEE_ID IN (
		SELECT	DISTINCT EMPLOYEE_ID
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND V.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_DATE + H.TEST_TIME > V.INT_TEST_DT AND H.TEST_DATE < (SELECT MAX(TEST_DATE) FROM #TBL_INITIAL)
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND (EXM.Left_STS = 0 AND EXM.Right_STS = 0)
		) T
		WHERE ROWNO = 1)

 		--SELECT * FROM #TBL_INITIAL WHERE employee_id = '14736478'

	-- If any TEST_TYPE = 'R' in #TBL_INITIAL, then look backward to find the next annual test date to insert into #TBL_INITIAL.
	INSERT INTO #TBL_ANNUALS
		SELECT	EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.REG_AGENCY
					, B.WO_No
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, Left_STS AS INT_L_STS		
					, Right_STS AS INT_R_STS		
					, Left_PR AS INT_L_PR		
					, Right_PR AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND I.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND H.TEST_DATE + H.TEST_TIME < I.INT_TEST_DT
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_ANNUALS WHERE employee_id = '1061035'

	INSERT INTO #TBL_RETEST
		SELECT	I.EMPLOYEE_ID
				, A.INT_TEST_DT	
				, I.INT_TEST_DT		AS RT_TEST_DT
				, I.INT_TEST_TYPE	AS RT_TEST_TYPE
				, I.INT_L_STS		AS RT_L_STS
				, I.INT_R_STS		AS RT_R_STS
				, I.INT_L_PR		AS RT_L_PR
				, I.INT_R_PR		AS RT_R_PR
				, I.INT_SOURCE		AS RT_SOURCE
		FROM #TBL_INITIAL I
			INNER JOIN #TBL_ANNUALS A ON A.EMPLOYEE_ID = I.EMPLOYEE_ID
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.EMPLOYEE_ID
		WHERE I.INT_TEST_TYPE = 'R'
			AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_WRESTART))
			AND H.TEST_DATE BETWEEN @PARM_WRESTART AND @PARM_WRESTOP
			AND H.TEST_TYPE IN ('B','P','A','H','T','O')

	DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

	INSERT INTO #TBL_INITIAL
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, L_10dB
				, L_10dB_Age
				, L_25dB
				, L_25dB_Age
				, R_10dB
				, R_10dB_Age
				, R_25dB
				, R_25dB_Age
				, Age_Corr
		FROM #TBL_ANNUALS

	--	Ticket 64392 
	--	If any TEST_TYPE = 'R' in #TBL_INITIAL, then look foreward to find the next annual test date to insert into #TBL_INITIAL.
	--	In the case there is another SHIFT in future testing within that date range 
	--	This may cause multiple line entries for the individual.
	INSERT INTO #TBL_INITIAL
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, WO_No
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.REG_AGENCY
					, B.WO_No
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, EH.Left_STS AS INT_L_STS		
					, EH.Right_STS AS INT_R_STS		
					, EH.Left_PR AS INT_L_PR		
					, EH.Right_PR AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_WRESTART))
										AND I.INT_TEST_TYPE = 'R'
			WHERE H.TEST_DATE + H.TEST_TIME BETWEEN @PARM_WRESTART AND @PARM_WRESTOP
				AND (EH.Left_STS = 1 OR EH.Right_STS = 1)
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')
		) T
		WHERE ROWNO = 1

	-- Update record to show it already has a Retest associated with it and will not need to find one later
	UPDATE I
	SET MARKER = '*'
	FROM #TBL_INITIAL I
		INNER JOIN #TBL_RETEST R ON R.EMPLOYEE_ID = I.EMPLOYEE_ID
							AND R.INT_TEST_DT = I.INT_TEST_DT

	--SELECT * FROM #TBL_INITIAL WHERE EMPLOYEE_ID = @PARM_INTERNALID

	--=============================================================================================================================================================================================
	-- Get Validation test after the initial test
	-- Validation Test are only counted if within 24 hrs of the Initial Test
	INSERT INTO #TBL_VAL
		SELECT	EMPLOYEE_ID
				, REG_AGENCY
				, INT_TEST_DT
				, VT_TEST_DT
				, VT_TEST_TYPE
				, VT_L_STS
				, VT_R_STS
				, VT_L_PR
				, VT_R_PR
				, VT_SOURCE
				, L_10dB	
				, L_10dB_Age
				, L_25dB	
				, L_25dB_Age
				, R_10dB	
				, R_10dB_Age
				, R_25dB	
				, R_25dB_Age
				, Age_Corr	
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, I.REG_AGENCY
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT						AS INT_TEST_DT
					, H.TEST_DATE + H.TEST_TIME			AS VT_TEST_DT
					, H.TEST_TYPE						AS VT_TEST_TYPE
					, EXM.Left_STS						AS VT_L_STS
					, EXM.Right_STS						AS VT_R_STS
					, EXM.Left_PR						AS VT_L_PR
					, EXM.Right_PR						AS VT_R_PR
					, B.Source_Type						AS VT_SOURCE
					, EXM.Left_10dB_Baseline			AS L_10dB
					, EXM.Left_10dB_Baseline_Age_Corr	AS L_10dB_Age
					, EXM.Left_25dB_Baseline			AS L_25dB
					, EXM.Left_25dB_Baseline_Age_Corr	AS L_25dB_Age
					, EXM.Right_10dB_Baseline			AS R_10dB
					, EXM.Right_10dB_Baseline_Age_Corr	AS R_10dB_Age
					, EXM.Right_25dB_Baseline			AS R_25dB
					, EXM.Right_25dB_Baseline_Age_Corr	AS R_25dB_Age
					, EXM.Age_Correction_Applied		AS Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE	H.TEST_TYPE IN ('V')
				AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(HOUR, 24, I.INT_TEST_DT)
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_VAL WHERE employee_id = '14736478'

	--=============================================================================================================================================================================================
	-- If Test Type = 'R' does not exist
	-- Get Retest after the Validation test, even if the TEST_TYPE <> 'R' but as least 13 months out
	-- Always look at the last test in the date range (other than B or X) 
	INSERT INTO #TBL_RETEST
		SELECT	EMPLOYEE_ID
				, INT_TEST_DT
				, RT_TEST_DT
				, RT_TEST_TYPE
				, RT_L_STS
				, RT_R_STS
				, RT_L_PR
				, RT_R_PR
				, RT_SOURCE
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT
					, V.VT_TEST_DT
					, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
					, H.TEST_TYPE AS RT_TEST_TYPE
					, EXM.Left_STS AS RT_L_STS
					, EXM.Right_STS AS RT_R_STS
					, EXM.Left_PR AS RT_L_PR
					, EXM.Right_PR AS RT_R_PR
					, B.Source_Type AS RT_SOURCE
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
				LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = I.EMPLOYEE_ID
										AND V.INT_TEST_DT = I.INT_TEST_DT
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
				AND H.TEST_DATE <= @PARM_WRESTOP
	--			AND TEST_TYPE = 'R'  --  3/18/2013 - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE IN ('V','R')  --  5/20/2013 - A change in the original criteria to - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R OR TEST TYPE V in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE NOT IN ('X') -- 5/23/2013 - A change NOW to include any test type as a retest with the exception of "X"
	--			AND TEST_TYPE NOT IN ('A', 'B', 'X') -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X) per Cindy
	--			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL) -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X)
				AND H.TEST_TYPE NOT IN ('B', 'X') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1

	-- select * from #TBL_RETEST where EMPLOYEE_ID = @PARM_INTERNALID

	-- If there is no other test in the date range after the initial and/or validation test, get the Retest after the Validation test, 
	-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
	INSERT INTO #TBL_RETEST
		SELECT	EMPLOYEE_ID
				, INT_TEST_DT
				, RT_TEST_DT
				, RT_TEST_TYPE
				, RT_L_STS
				, RT_R_STS
				, RT_L_PR
				, RT_R_PR
				, RT_SOURCE
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT
					, INT_RB_FLAG
					, VT_RB_FLAG
					, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
					, H.TEST_TYPE AS RT_TEST_TYPE
					, Left_STS AS RT_L_STS
					, Right_STS AS RT_R_STS
					, Left_PR AS RT_L_PR
					, Right_PR AS RT_R_PR
					, Source_Type AS RT_SOURCE
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, INT_TEST_DT
								, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
										OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
									THEN 1 END AS INT_RB_FLAG
								, MARKER
						FROM #TBL_INITIAL
					) I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID	
				LEFT OUTER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, VT_TEST_DT
								, VT_L_STS
								, VT_R_STS
								, VT_L_PR
								, VT_R_PR
								, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
										OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
									THEN 1 END AS VT_RB_FLAG
						FROM #TBL_VAL
					) V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
				AND H.TEST_DATE + H.TEST_TIME <= COALESCE(DATEADD(MONTH, 13, V.VT_TEST_DT), DATEADD(MONTH, 13, I.INT_TEST_DT))
				AND H.TEST_TYPE NOT IN ('X') -- 3/18/2013 - If there are no test types R subsequent to the initial test date, look for the last test 13 months out from the initial test date – this date will be the Retest Date
				AND (((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_L_PR = 1 OR V.VT_R_PR = 1) OR V.VT_TEST_DT IS NULL) 
					OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)	-- 2/23/2016 - Per Cassie - If the employee does have a Validation test but there are no Shifts look for RB's in the Initial and Validation tests 
																-- to query for other tests up to 13 months out from the COALESCE(Validation, Initial) dates
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1
			AND EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_RETEST)

		--select * from #TBL_RETEST WHERE employee_id = @PARM_INTERNALID

	--=============================================================================================================================================================================================
	-- Get MAX Medical Review Findings
	INSERT INTO #TBL_FINDINGS
		SELECT  MR.EMPLOYEE_ID
				, RF.INT_TEST_DT
				, MAX(MR.TEST_DATE + MR.TEST_TIME) AS TEST_DATETIME
				, MR.Type_ID
				, MRT.Review_Type_Name
				, MIN(MR.Hearing_Ears_Affected) AS Hearing_Ears_Affected
		FROM dbo.EXM_MedicalReviewIssues MR
			INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
			INNER JOIN
				(
					SELECT	 EMPLOYEE_ID	
							, INT_TEST_DT
							, MIN(TEST_DT) AS MIN_TEST_DT
							, MAX(TEST_DT) AS MAX_TEST_DT
					FROM
					(
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, INT_TEST_DT AS TEST_DT
						FROM #TBL_INITIAL
						UNION ALL
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, VT_TEST_DT AS TEST_DT
						FROM #TBL_VAL
						UNION ALL
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, RT_TEST_DT AS TEST_DT
						FROM #TBL_RETEST
					) T
					GROUP BY EMPLOYEE_ID
							, INT_TEST_DT
				) RF ON MR.EMPLOYEE_ID = RF.EMPLOYEE_ID
					AND MR.TEST_DATE + MR.TEST_TIME >= RF.MIN_TEST_DT
					AND MR.TEST_DATE + MR.TEST_TIME <= RF.MAX_TEST_DT
		WHERE MR.review_category_id = 15
			AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53) 
			AND MF.REVIEW_ACTION = 2 
			AND MF.REVIEW_STATUS = 2
		GROUP BY MR.EMPLOYEE_ID
				, RF.INT_TEST_DT
				, MR.Type_ID
				, MRT.Review_Type_Name

	--SELECT * FROM #TBL_FINDINGS WHERE employee_id = '3695982'

	--===========================================================================================================================
	-- RKF - 11/16/2015 - Get the latest Review Date per WHD Ticket 62774
	--===========================================================================================================================
	INSERT INTO #TBL_REVIEWDATE
		SELECT	X.EMPLOYEE_ID
				, X.MAX_TEST_DT
				, CONVERT(DATE, MAX(MRF.Review_Date)) AS Last_Review_Date
		FROM
		(
			SELECT	 EMPLOYEE_ID	
					, MAX(TEST_DT) AS MAX_TEST_DT
			FROM
			(
				SELECT	EMPLOYEE_ID, INT_TEST_DT AS TEST_DT
				FROM #TBL_INITIAL
				UNION ALL
				SELECT	EMPLOYEE_ID, VT_TEST_DT AS TEST_DT
				FROM #TBL_VAL
				UNION ALL
				SELECT	EMPLOYEE_ID, RT_TEST_DT AS TEST_DT
				FROM #TBL_RETEST
			) T
			GROUP BY EMPLOYEE_ID
		) X
			LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Employee_ID = X.EMPLOYEE_ID
															AND MRF.Test_Date + MRF.Test_Time = X.MAX_TEST_DT
															AND MRF.Review_Category_ID = 15
															--AND MRF.REVIEW_ACTION = 2		-- (WHD Ticket #115366 - Per Cassie, every employee should have a Last Review Date)
															--AND MRF.REVIEW_STATUS = 2
		GROUP BY X.EMPLOYEE_ID
				, X.MAX_TEST_DT

	-- If there are any tests where Medical Review_Type_ID IN (54, 55) on the same ear as the shift, delete tests and not show on report
	DELETE 
	FROM #TBL_INITIAL
	WHERE EMPLOYEE_ID IN 
		(
			SELECT T.EMPLOYEE_ID
			FROM #TBL_FINDINGS T
				INNER JOIN dbo.EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = T.EMPLOYEE_ID
															AND MRI.TEST_DATE + MRI.TEST_TIME = T.MRI_TEST_DT
															AND MRI.Hearing_Ears_Affected = T.Hearing_Ears_Affected
				INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
			WHERE MRI.Review_Category_ID = 15
				AND MRI.TYPE_ID IN (54, 55)
				AND MRF.REVIEW_ACTION = 2 
				AND MRF.REVIEW_STATUS = 2
		)

	--=============================================================================================================================================================================================
	-- Create a Revised Baseline table to get all the Revised Baselines for all the participants.  Used later in the main query, below.
	INSERT INTO #TBL_RB_FLAG
		SELECT	RB.EMPLOYEE_ID
				, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA') 
								OR (RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA') 
								OR (RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG
				, SUM(CASE WHEN ((((RB.Left_10dB_Baseline = 'RB'  AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
							OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
						AND ((((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
							OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
					THEN 1 ELSE 0 END) AS RB_FLAG_BOTH
				, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG_LEFT
				, SUM(CASE WHEN (((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG_RIGHT
		FROM
		(
			SELECT	EH.EMPLOYEE_ID
					, EH.TEST_DATE + EH.TEST_TIME AS TEST_DATE_TIME
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
					, S.MIN_TEST_DATE_TIME
					, S.MAX_TEST_DATE_TIME
			FROM dbo.EXM_HEARING EH
				INNER JOIN
					(
						SELECT	EMPLOYEE_ID
								, MIN(TEST_DATE_TIME) AS MIN_TEST_DATE_TIME
								, MAX(TEST_DATE_TIME) AS MAX_TEST_DATE_TIME
						FROM
						(
							SELECT	EMPLOYEE_ID		
									, INT_TEST_DT AS TEST_DATE_TIME
							FROM #TBL_INITIAL
							UNION ALL 
							SELECT	EMPLOYEE_ID		
									, VT_TEST_DT  AS TEST_DATE_TIME
							FROM #TBL_VAL
							UNION ALL 
							SELECT	EMPLOYEE_ID		
									, RT_TEST_DT AS TEST_DATE_TIME
							FROM #TBL_RETEST
						) T
						GROUP BY EMPLOYEE_ID
					) S ON S.EMPLOYEE_ID = EH.EMPLOYEE_ID
			WHERE (EH.TEST_DATE + EH.TEST_TIME >= S.MIN_TEST_DATE_TIME
				AND EH.TEST_DATE + EH.TEST_TIME <=S.MAX_TEST_DATE_TIME)
				AND (EH.Left_10dB_BL_Revision_Reason = 'SHIFT'
					OR EH.Left_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
					OR EH.Left_25dB_BL_Revision_Reason = 'SHIFT'
					OR EH.Left_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
					OR EH.Right_10dB_BL_Revision_Reason	= 'SHIFT'
					OR EH.Right_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
					OR EH.Right_25dB_BL_Revision_Reason	= 'SHIFT'
					OR EH.Right_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT')
		) RB
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
		GROUP BY RB.EMPLOYEE_ID

	--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = 16600116

	INSERT INTO #TBL_FINAL
		SELECT	EMPLOYEE_ID
				, ORG2_ID
				, ORG2_NAME
				, ORG9_ID
				, ORG9_NAME
				, WO_No
				, PENDING_STS_RETEST
				, PENDING_REC_RETEST
				, PENDING_QUEST
				, PENDING_ADDITIONAL_INFO
		FROM
		(
			SELECT	DISTINCT EMPLOYEE_ID
					, ORG2_ID
					, ORG2_NAME
					, ORG9_ID
					, ORG9_NAME
					, WO_No
					, CASE WHEN ((VT_STATUS = 'STS' AND RT_TEST_DT IS NULL) 
								OR (INT_STATUS = 'STS' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 48, 49) THEN 1 ELSE 0 END AS PENDING_STS_RETEST
					, CASE WHEN ((VT_STATUS = 'REC' AND RT_TEST_DT IS NULL) 
								OR (INT_STATUS = 'REC' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 48, 49) THEN 1 ELSE 0 END AS PENDING_REC_RETEST
					, CASE WHEN (RT_STATUS = 'REC' AND RT_TEST_DT IS NOT NULL) 
								AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49) 
								AND QUEST_DATE IS NULL THEN 1 ELSE 0 END AS PENDING_QUEST
					, CASE WHEN RT_STATUS = 'REC' AND COALESCE(MRI_TYPE_ID, 0) = 49 THEN 1 ELSE 0 END AS PENDING_ADDITIONAL_INFO
			FROM
			(
				SELECT	IT.EMPLOYEE_ID
						, IT.ORG2_ID
						, O2.ORG_NAME AS ORG2_NAME
						, IT.ORG9_ID
						, O9.ORG_NAME AS ORG9_NAME
						, IT.WO_No
						, CASE WHEN ((IT.INT_L_STS = 1 OR IT.INT_R_STS = 1) AND (IT.INT_L_PR = 0 AND IT.INT_R_PR = 0)) THEN 'STS'
								WHEN (IT.INT_L_PR = 1 OR IT.INT_R_PR = 1) THEN 'REC' ELSE 'NA' END AS INT_STATUS
						, VT.VT_TEST_DT
						--=====================================================================================================================
						-- Validation Testing Results
						--=====================================================================================================================
						, CASE	-- 'STS Only - Confirmed By Validation'
								-- 'STS Only - Test Not Done By Examinetics'
								-- 'STS Only - Validation Not Conducted'
							WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
									OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
									OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
									OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT'))
								THEN 'STS'

							-- 'Recordable - Confirmed By Validation'
							-- 'Recordable - Test Not Done By Examinetics'
							-- 'Recordable - Validation Not Conducted'
							WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
									OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
									OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
									OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') )
								THEN 'REC'
							END AS VT_STATUS
				
						--=====================================================================================================================
						-- Retest Testing Results
						--=====================================================================================================================
						, RT.RT_TEST_DT
						, CASE	-- 'STS Only - Confirmed By Retest'
							WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
									OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
									OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
								THEN 'STS'

							-- 'Recordable - Confirmed By Retest'
							WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
									OR (((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
									OR (((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
								THEN 'REC'
							END AS RT_STATUS
						--=====================================================================================================================
						-- Done
						--=====================================================================================================================
						, F.MRI_TYPE_ID
						, EVAL.QUEST_DATE
				FROM #TBL_INITIAL IT
					INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = IT.ORG2_ID
					LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = IT.ORG9_ID
					LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
									AND VT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID 
									AND RT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
									AND F.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
					LEFT OUTER JOIN
						(
							SELECT EX.EMPLOYEE_ID
								, MAX(Date_Work_Relatedness_Evaluation_Received) AS QUEST_DATE
							FROM dbo.EXM_Hearing EX
								INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
							WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
							GROUP BY EX.EMPLOYEE_ID
					) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
			) X
		) R

	--	select * from #TBL_FINAL

	--================================================================================================================================
	-- Flag all WO's that have completed the outstanding WRE process and insert those entries into the dbo.EXM_WRE_Scheduling table
	-- So they will no longer be candidates for the email blast
	--================================================================================================================================
	UPDATE T
	SET T.Report_To_Send = 3
	FROM #TBL_TEMP T
		INNER JOIN
			(
				SELECT	ORG2_ID
						, ORG9_ID
						, WO_No
						, SUM(PENDING_STS_RETEST)	AS PENDING_STS_RETEST
						, SUM(PENDING_REC_RETEST)	AS PENDING_REC_RETEST
						, SUM(PENDING_QUEST)		AS PENDING_QUEST
						, SUM(PENDING_ADDITIONAL_INFO)	AS PENDING_ADDITIONAL_INFO
				FROM #TBL_FINAL
				GROUP BY ORG2_ID
						, ORG9_ID
						, WO_No
			) F	ON F.ORG2_ID = T.ORG2_ID
				AND F.ORG9_ID = T.ORG9_ID
				AND F.WO_No = T.WO_No
	WHERE T.Report_To_Send <> 0
		AND F.PENDING_STS_RETEST + F.PENDING_REC_RETEST + F.PENDING_QUEST + F.PENDING_ADDITIONAL_INFO = 0

	INSERT INTO dbo.EXM_WRE_Scheduling (ORG2_ID, ORG9_ID, WO_No, Service_End_Date, Execution_Date, Report_To_Send, Pending_STS_Retest, Pending_REC_Retest, Pending_Quest, Pending_Addition_Info)
		SELECT	T.ORG2_ID
				, T.ORG9_ID
				, T.WO_No
				, T.Service_End_Date
				, T.Execution_Date
				, T.Report_To_Send
				, F.PENDING_STS_RETEST
				, F.PENDING_REC_RETEST
				, F.PENDING_QUEST
				, F.PENDING_ADDITIONAL_INFO
		FROM #TBL_TEMP T
			INNER JOIN
				(
					SELECT	ORG2_ID
							, ORG9_ID
							, WO_No
							, SUM(PENDING_STS_RETEST)	AS PENDING_STS_RETEST
							, SUM(PENDING_REC_RETEST)	AS PENDING_REC_RETEST
							, SUM(PENDING_QUEST)		AS PENDING_QUEST
							, SUM(PENDING_ADDITIONAL_INFO)	AS PENDING_ADDITIONAL_INFO
					FROM #TBL_FINAL
					GROUP BY ORG2_ID
							, ORG9_ID
							, WO_No
				) F	ON F.ORG2_ID = T.ORG2_ID
					AND F.ORG9_ID = T.ORG9_ID
					AND F.WO_No = T.WO_No
		WHERE T.Report_To_Send = 3



	select *
	FROM #TBL_TEMP T
		INNER JOIN dbo.EXM_WRE_Scheduling S
			INNER JOIN
				(
					SELECT	ORG2_ID
							, ORG9_ID
							, WO_No
							, MAX(ID) AS MAX_ID
					FROM dbo.EXM_WRE_Scheduling
					GROUP BY ORG2_ID
							, ORG9_ID
							, WO_No
				) B ON B.MAX_ID = S.ID
			ON S.ORG2_ID = T.ORG2_ID
				AND S.ORG9_ID = T.ORG9_ID
				AND S.WO_No = T.WO_No
		INNER JOIN
			(
				SELECT	ORG2_ID
						, ORG9_ID
						, WO_No
						, SUM(PENDING_STS_RETEST)	AS PENDING_STS_RETEST
						, SUM(PENDING_REC_RETEST)	AS PENDING_REC_RETEST
						, SUM(PENDING_QUEST)		AS PENDING_QUEST
						, SUM(PENDING_ADDITIONAL_INFO)	AS PENDING_ADDITIONAL_INFO
				FROM #TBL_FINAL
				GROUP BY ORG2_ID
						, ORG9_ID
						, WO_No
			) F	ON F.ORG2_ID = T.ORG2_ID
				AND F.ORG9_ID = T.ORG9_ID
				AND F.WO_No = T.WO_No
	WHERE T.Report_To_Send NOT IN (0, 3)
		AND F.PENDING_STS_RETEST + F.PENDING_REC_RETEST + F.PENDING_QUEST + F.PENDING_ADDITIONAL_INFO > 0
		AND DATEADD(WEEK, 4, S.Execution_Date) <= '2019-01-02 00:00:00.000' --@PARM_DATE



	select *
	FROM #TBL_TEMP T
		INNER JOIN dbo.EXM_WRE_Scheduling S ON S.ORG2_ID = T.ORG2_ID
										AND S.ORG9_ID = T.ORG9_ID
										AND S.WO_No = T.WO_No
		LEFT OUTER JOIN
			(
				SELECT	ORG2_ID
						, ORG9_ID
						, WO_No
						, SUM(PENDING_STS_RETEST)	AS PENDING_STS_RETEST
						, SUM(PENDING_REC_RETEST)	AS PENDING_REC_RETEST
						, SUM(PENDING_QUEST)		AS PENDING_QUEST
						, SUM(PENDING_ADDITIONAL_INFO)	AS PENDING_ADDITIONAL_INFO
				FROM #TBL_FINAL
				GROUP BY ORG2_ID
						, ORG9_ID
						, WO_No
			) F	ON F.ORG2_ID = T.ORG2_ID
				AND F.ORG9_ID = T.ORG9_ID
				AND F.WO_No = T.WO_No
	WHERE T.Report_To_Send = 0
	--	AND PENDING_STS_RETEST + PENDING_REC_RETEST + PENDING_QUEST + PENDING_ADDITIONAL_INFO = 0
	where PENDING_STS_RETEST + PENDING_REC_RETEST + PENDING_QUEST + PENDING_ADDITIONAL_INFO = 0


SELECT * FROM dbo.EXM_WRE_Scheduling 
WHERE WO_No IN (
SELECT t.WO_No
FROM #TBL_TEMP T
	INNER JOIN
		(
			SELECT	ORG2_ID
					, ORG9_ID
					, WO_No
					, SUM(PENDING_STS_RETEST)	AS PENDING_STS_RETEST
					, SUM(PENDING_REC_RETEST)	AS PENDING_REC_RETEST
					, SUM(PENDING_QUEST)		AS PENDING_QUEST
					, SUM(PENDING_ADDITIONAL_INFO)	AS PENDING_ADDITIONAL_INFO
			FROM #TBL_FINAL
			GROUP BY ORG2_ID
					, ORG9_ID
					, WO_No
		) F	ON F.ORG2_ID = T.ORG2_ID
			AND F.ORG9_ID = T.ORG9_ID
			AND F.WO_No = T.WO_No
WHERE T.Report_To_Send = 3)
and WO_No not in ('420159', '420554')
order by WO_No, Execution_Date
*/
	--====================================================================================================================================
/*
	--===============================================================================================================================================
	-- Update the dbo.EXM_WRE_Scheduling table with the results from the SFUR calculations off of the #TBL_FINAL table
	-- 0 = NO PENDING, 1 = First time PENDING, 2 = Repeat every 30 days PENDING, 3 = All PENDING has been completed
	--===============================================================================================================================================
	PRINT 'Update the dbo.EXM_WRE_Scheduling table with the results from the SFUR calculations off of the #TBL_FINAL table : ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE S
	SET S.Pending_STS_Retest		= COALESCE(T.PENDING_STS_RETEST, 0)
		, S.Pending_REC_Retest		= COALESCE(T.PENDING_REC_RETEST, 0)
		, S.Pending_Quest			= COALESCE(T.PENDING_QUEST, 0)
		, S.Pending_Addition_Info	= COALESCE(T.PENDING_ADDITIONAL_INFO, 0)
		, S.Report_To_Send			= CASE	-- 0 = NO PENDING
											WHEN (S1.ORG2_ID IS NULL OR S1.CT = 1)
												AND (COALESCE(T.PENDING_STS_RETEST, 0) + COALESCE(T.PENDING_REC_RETEST, 0) 
													+ COALESCE(T.PENDING_QUEST, 0) + COALESCE(T.PENDING_ADDITIONAL_INFO, 0) = 0) THEN 0 -- 0 = NO PENDING
											-- 1 = First time PENDING
											WHEN (S1.ORG2_ID IS NULL OR S1.CT = 1)
												AND (COALESCE(T.PENDING_STS_RETEST, 0) + COALESCE(T.PENDING_REC_RETEST, 0) 
													+ COALESCE(T.PENDING_QUEST, 0) + COALESCE(T.PENDING_ADDITIONAL_INFO, 0) > 0)
												OR (S1.CT > 1 
													AND Service_End_Date BETWEEN DATEADD(WEEK, -2, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @PARM_DATE), @PARM_DATE)) 
																		AND DATEADD(WEEK, -2, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))) THEN 1 -- 1 = First time PENDING
											-- 2 = Repeat every 30 days PENDING
											WHEN (S1.CT > 1 
												AND  COALESCE(T.PENDING_STS_RETEST, 0) + COALESCE(T.PENDING_REC_RETEST, 0) 
														+ COALESCE(T.PENDING_QUEST, 0) + COALESCE(T.PENDING_ADDITIONAL_INFO, 0) > 0) THEN 2 -- 2 = Repeat every 30 days PENDING
											-- 3 = All PENDING has been completed
											WHEN (S1.CT > 1 
												AND  COALESCE(T.PENDING_STS_RETEST, 0) + COALESCE(T.PENDING_REC_RETEST, 0) 
														+ COALESCE(T.PENDING_QUEST, 0) + COALESCE(T.PENDING_ADDITIONAL_INFO, 0) = 0) THEN 3 END -- 3 = All PENDING has been completed
	FROM dbo.EXM_WRE_Scheduling S
		LEFT OUTER JOIN
			(
				SELECT	ORG2_ID
						, ORG9_ID
						, WO_No
						, COUNT(*) AS CT
				FROM
				(
					SELECT	DISTINCT ORG2_ID
							, ORG9_ID
							, WO_No
							, Execution_Date
					FROM dbo.EXM_WRE_Scheduling
					WHERE (Report_To_Send <> 0
						OR Report_To_Send IS NULL)
				) A
				GROUP BY ORG2_ID
						, ORG9_ID
						, WO_No
			) S1 ON S1.ORG2_ID = S.ORG2_ID
				AND S1.ORG9_ID = S.ORG9_ID
				AND S1.WO_No = S.WO_No
		LEFT OUTER JOIN 
			(
				SELECT	ORG2_ID
						, ORG9_ID
						, WO_No
						, SUM(PENDING_STS_RETEST)	AS PENDING_STS_RETEST
						, SUM(PENDING_REC_RETEST)	AS PENDING_REC_RETEST
						, SUM(PENDING_QUEST)		AS PENDING_QUEST
						, SUM(PENDING_ADDITIONAL_INFO)	AS PENDING_ADDITIONAL_INFO
				FROM #TBL_FINAL
				GROUP BY ORG2_ID
						, ORG9_ID
						, WO_No
			) T ON T.ORG2_ID = S.ORG2_ID
				AND T.ORG9_ID = S.ORG9_ID
				AND T.WO_No = S.WO_No
	WHERE S.Report_To_Send IS NULL 
*/
--END

GO


