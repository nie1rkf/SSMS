USE [MIS_Reports]
GO
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
ALTER PROC dbo.up_PBI_SALUX_WRE_Dashboard
AS
BEGIN 

	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME

	SET @PARM_START	= DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

--select @PARM_START, @PARM_STOP
	--====================================================================================================================================
	-- Start the process to find the WRE email candidates using the SFUR calculations
	--====================================================================================================================================
	PRINT 'Start the process to find the candidates using the SFUR calculations : ' + CONVERT(VARCHAR(27), GETDATE())
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_CODE54'))
	DROP TABLE #TBL_CODE54;

	CREATE TABLE #TBL_CODE54
	(
		EMPLOYEE_ID	VARCHAR(25)
	)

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
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.ORG2_ID				
					, H.ORG9_ID				
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, COALESCE(WO_No, 'B' + B.BATCH_ID) AS WO_No	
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
		FROM DataPipe_PROD.dbo.HEARING H
			INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			AND TEST_TYPE ='A'
		) T
		WHERE ROWNO = 1
	 --select * from #TBL_INITIAL where EMPLOYEE_ID = '15090161'

	-- Get the remaining most recent test that were not initially queried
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
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
					, H.ORG2_ID				
					, H.ORG9_ID				
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, COALESCE(WO_No, 'B' + B.BATCH_ID) AS WO_No	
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
		FROM DataPipe_PROD.dbo.HEARING H
			INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			AND TEST_TYPE IN ('B','P','H','T','O','R')
			AND H.EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_INITIAL)
		) T
		WHERE ROWNO = 1

	-- Get the remaining employees that had no shift in the INITIAL query but that a review message of "Recordable Shift Repealed by Baseline Revision" (54)
	INSERT INTO #TBL_CODE54	
		SELECT DISTINCT H.EMPLOYEE_ID
		FROM DataPipe_PROD.dbo.HEARING H
			INNER JOIN DataPipe_PROD.dbo.EXM_MedicalReviewIssues MRI ON MRI.Employee_ID = H.EMPLOYEE_ID
													AND	MRI.TEST_DATE = H.TEST_DATE
													AND MRI.TEST_TIME = H.TEST_TIME
													AND MRI.Type_ID = 54
			LEFT OUTER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND I.EMPLOYEE_ID IS NULL

	-- select * from #TBL_CODE54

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
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
					, H.ORG2_ID				
					, H.ORG9_ID				
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, COALESCE(WO_No, 'B' + B.BATCH_ID) AS WO_No	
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
		FROM DataPipe_PROD.dbo.HEARING H
			INNER JOIN #TBL_CODE54 T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE ROWNO = 1
	--select * from #TBL_INITIAL where EMPLOYEE_ID = '15090161'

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
			FROM DataPipe_PROD.dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND V.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_DATE + H.TEST_TIME > V.INT_TEST_DT AND H.TEST_DATE < (SELECT MAX(TEST_DATE) FROM #TBL_INITIAL)
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND (EXM.Left_STS = 0 AND EXM.Right_STS = 0)
		) T
		WHERE ROWNO = 1)

 		--SELECT * FROM #TBL_INITIAL WHERE employee_id = '19260717'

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
			FROM DataPipe_PROD.dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND I.INT_TEST_TYPE IN ('R')
				INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
			WHERE H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND H.TEST_DATE + H.TEST_TIME < I.INT_TEST_DT
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_ANNUALS WHERE employee_id = '19260717'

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
			INNER JOIN DataPipe_PROD.dbo.HEARING H ON H.EMPLOYEE_ID = I.EMPLOYEE_ID
		WHERE I.INT_TEST_TYPE = 'R'
			AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
			AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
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
			FROM DataPipe_PROD.dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
										AND I.INT_TEST_TYPE = 'R'
				INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
			WHERE H.TEST_DATE + H.TEST_TIME BETWEEN @PARM_START AND @PARM_STOP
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

	--	SELECT * FROM #TBL_INITIAL WHERE EMPLOYEE_ID = '19260717'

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
			FROM DataPipe_PROD.dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE	H.TEST_TYPE IN ('V')
				AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(HOUR, 24, I.INT_TEST_DT)
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_VAL WHERE employee_id = '19260717'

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
		FROM DataPipe_PROD.dbo.HEARING H
			INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
			LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = I.EMPLOYEE_ID
									AND V.INT_TEST_DT = I.INT_TEST_DT
			INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND H.TEST_DATE <= @PARM_STOP
			AND H.TEST_TYPE NOT IN ('B', 'X', 'BCM') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
			AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1

	 --select * from #TBL_RETEST where EMPLOYEE_ID = '15090161'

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
					, EXM.Left_STS AS RT_L_STS
					, EXM.Right_STS AS RT_R_STS
					, EXM.Left_PR AS RT_L_PR
					, EXM.Right_PR AS RT_R_PR
					, B.Source_Type AS RT_SOURCE
			FROM DataPipe_PROD.dbo.HEARING H
				INNER JOIN DataPipe_PROD.dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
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
				INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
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

	 --select * from #TBL_RETEST where EMPLOYEE_ID = '15090161'

	--=============================================================================================================================================================================================
	-- Get MAX Medical Review Findings
	INSERT INTO #TBL_FINDINGS
		SELECT  MR.EMPLOYEE_ID
				, RF.INT_TEST_DT
				, MAX(MR.TEST_DATE + MR.TEST_TIME) AS TEST_DATETIME
				, MR.Type_ID
				, MRT.Review_Type_Name
				, MIN(MR.Hearing_Ears_Affected) AS Hearing_Ears_Affected
		FROM DataPipe_PROD.dbo.EXM_MedicalReviewIssues MR
			INNER JOIN DataPipe_PROD.dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
			INNER JOIN DataPipe_PROD.dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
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
			AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53, 57, 58, 59, 60, 61, 62, 63) 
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
			LEFT OUTER JOIN DataPipe_PROD.dbo.EXM_MedicalReviewFindings MRF ON MRF.Employee_ID = X.EMPLOYEE_ID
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
				INNER JOIN DataPipe_PROD.dbo.EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = T.EMPLOYEE_ID
															AND MRI.TEST_DATE + MRI.TEST_TIME = T.MRI_TEST_DT
															AND MRI.Hearing_Ears_Affected = T.Hearing_Ears_Affected
				INNER JOIN DataPipe_PROD.dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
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
			FROM DataPipe_PROD.dbo.EXM_HEARING EH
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

TRUNCATE TABLE MIS_Reports.dbo.PBI_SALUX_WRE_Dashboard
INSERT INTO MIS_Reports.dbo.PBI_SALUX_WRE_Dashboard
SELECT	ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, WO_No
		, SALUX
		, CONVERT(INT, RIGHT(Tier_Level, 1)) AS Tier_Level_Sort
		, Tier_Level
		, COUNT(EMPLOYEE_ID) AS INT_STATUS
		, SUM(CASE WHEN ((VT_STATUS = 'STS' OR VT_STATUS = 'REC') 
						OR ((INT_STATUS = 'STS' OR INT_STATUS = 'REC') AND VT_TEST_DT IS NULL)
					AND COALESCE(MRI_TYPE_ID, 0) NOT IN  (32, 34, 39, 47, 48, 49, 57, 58, 59, 60, 61, 62, 63)) THEN 1 ELSE 0 END) AS PENDING_RETEST
		, SUM(CASE WHEN RT_TEST_DT IS NOT NULL THEN 1 ELSE 0 END) AS RETESTED -- 230
		, SUM(CASE WHEN RT_STATUS IS NOT NULL THEN 1 ELSE 0 END) AS RETESTED_CONFIRMED
		, SUM(CASE WHEN RT_STATUS = 'REC' THEN 1 ELSE 0 END) AS ELIGIBLE_WRE
		, SUM(CASE WHEN COALESCE(MRI_TYPE_ID, 0) IN  (32, 39, 47, 48, 49, 57, 58, 59, 60, 61, 62, 63) AND RT_STATUS = 'REC' THEN 1 ELSE 0 END) AS WRE
FROM
(
	SELECT	DISTINCT IT.EMPLOYEE_ID
			, IT.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, IT.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, IT.WO_No
			, IT.INT_SOURCE AS INT_SOURCE
			, CASE WHEN SCP.[Work Order No_] IS NOT NULL THEN 'On-Demand' ELSE 'Not On-Demand' END AS SALUX
			, SCP.[Tier Level] AS Tier_Level
			, IT.INT_TEST_DT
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
		INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = IT.ORG2_ID
		LEFT OUTER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9	
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$EXM_SaluxCustomerProgram SCP ON SCP.Customer_No = O9.ORG_ID COLLATE Latin1_General_100_CI_AS
																					AND NULLIF(SCP.[Work Order No_], '') IS NOT NULL
			ON O9.ORG_ID = IT.ORG9_ID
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
				FROM DataPipe_PROD.dbo.EXM_Hearing EX
					INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
				WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
				GROUP BY EX.EMPLOYEE_ID
			) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
) X
GROUP BY ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, WO_No
		, SALUX
		, Tier_Level


-- Get MAX Medical Review Findings
/*
32 - Not Recordable/Reportable based on Examinetics determination **
34 - Not recordable/reportable based on outside determination
39 - Workplace Noise Exposure Insufficient to Cause Shift **
47 - Not Recordable/Reportable due to audiogram configuration **
48 - Work relatedness cannot be ruled out **
49 - Recordable/reportable pending additional information **
53 - Work relatedness was not ruled out (outside source) 
54 - Recordable Shift Repealed by Baseline Revision
55 - Standard Threshold Shift (STS) Repealed by Baseline Revision
57 - Recordable/reportable pending receipt of retest **
58 - Recordable/reportable pending receipt of valid retest **
59 - Recordable/reportable pending receipt of workplace noise exposure levels for this employee **
60 - Recordable/reportable pending earwax removal and retest for this employee **
61 - Recordable/reportable pending receipt of historical hearing test data for this employee **
*/
END
GO