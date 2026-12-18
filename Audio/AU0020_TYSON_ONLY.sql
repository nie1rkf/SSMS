
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @Path				VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @PathAndFilename	VARCHAR(355)

SET @PARM_CLIENTID		= '103984'
SET @PARM_START			= '1/1/2018'
SET @PARM_STOP			= '12/31/2018'

IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
	DROP TABLE #TBL_INITIAL

CREATE TABLE #TBL_INITIAL
(
	MARKER			VARCHAR(5)
	, EMPLOYEE_ID	VARCHAR(25)
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, REG_AGENCY	VARCHAR(20)
	, EVENT_ID		VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, TEST_DATE		DATETIME
	, INT_TEST_DT	DATETIME
	, INT_TEST_TYPE	VARCHAR(10)
	, INT_L_STS		BIT
	, INT_R_STS		BIT
	, INT_L_PR		BIT
	, INT_R_PR		BIT
	, INT_SOURCE	VARCHAR(20)
	, TWA			DEC(5, 1)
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

IF OBJECT_ID('tempdb..#TBL_ANNUALS') IS NOT NULL
	DROP TABLE #TBL_ANNUALS

CREATE TABLE #TBL_ANNUALS
(
	EMPLOYEE_ID		VARCHAR(25)
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, REG_AGENCY	VARCHAR(20)
	, EVENT_ID		VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, TEST_DATE		DATETIME
	, INT_TEST_DT	DATETIME
	, INT_TEST_TYPE	VARCHAR(10)
	, INT_L_STS		BIT
	, INT_R_STS		BIT
	, INT_L_PR		BIT
	, INT_R_PR		BIT
	, INT_SOURCE	VARCHAR(20)
	, TWA			DEC(5, 1)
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
	, VT_L_STS		BIT
	, VT_R_STS		BIT
	, VT_L_PR		BIT
	, VT_R_PR		BIT
	, VT_SOURCE		VARCHAR(20)
	, TWA			DEC(5, 1)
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

IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
	DROP TABLE #TBL_RETEST

CREATE TABLE #TBL_RETEST
(
	EMPLOYEE_ID		VARCHAR(25)
	, INT_TEST_DT	DATETIME
	, RT_TEST_DT	DATETIME  
	, RT_TEST_TYPE	VARCHAR(10)
	, RT_L_STS		BIT
	, RT_R_STS		BIT
	, RT_L_PR		BIT
	, RT_R_PR		BIT
	, RT_SOURCE		VARCHAR(20)
	, TWA			DEC(5, 1)
)

IF OBJECT_ID('tempdb..#TBL_FINDINGS') IS NOT NULL
	DROP TABLE #TBL_FINDINGS

CREATE TABLE #TBL_FINDINGS
(
	EMPLOYEE_ID				VARCHAR(25)
	, INT_TEST_DT			DATETIME
	, MRI_TEST_DT			DATETIME
	, Type_ID				INT
	, Review_Name			VARCHAR(100)
	, Hearing_Ears_Affected	VARCHAR(5)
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
	EMPLOYEE_ID	VARCHAR(25)
	, RB_FLAG		INT
	, RB_FLAG_BOTH	INT
	, RB_FLAG_LEFT	INT
	, RB_FLAG_RIGHT	INT
)

INSERT INTO #TBL_INITIAL 
	SELECT	NULL AS MARKER
			, EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, REG_AGENCY
			, EVENT_ID
			, BATCH_ID
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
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
				, COALESCE(WO_No, 'B' + B.BATCH_ID) AS EVENT_ID	
				, B.BATCH_ID
				, H.TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
				, H.TEST_TYPE AS INT_TEST_TYPE
				, COALESCE(EH.Left_STS, 0)	AS INT_L_STS		
				, COALESCE(EH.Right_STS, 0) AS INT_R_STS		
				, COALESCE(EH.Left_PR, 0)	AS INT_L_PR		
				, COALESCE(EH.Right_PR, 0)	AS INT_R_PR		
				, B.Source_Type AS INT_SOURCE	
				, H.NOISE_EXPOSURE AS TWA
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
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
	WHERE H.ORG2_ID = @PARM_CLIENTID
		AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
			OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
		AND TEST_TYPE IN ('B','P','A','H','T','O','R')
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
		WHERE H.TEST_DATE + H.TEST_TIME > V.INT_TEST_DT AND H.TEST_DATE + H.TEST_TIME < (SELECT MAX(TEST_DATE) FROM #TBL_INITIAL)
			AND H.TEST_TYPE IN ('B','P','A','H','T','O')
			AND (Left_STS = 0 AND Right_STS = 0)
	) T
	WHERE ROWNO = 1)

 	--SELECT * FROM #TBL_INITIAL WHERE employee_id = '14736478'

-- If any TEST_TYPE = 'R' in #TBL_INITIAL, then look backward to find the next annual test date to insert into #TBL_INITIAL.
INSERT INTO #TBL_ANNUALS
	SELECT	EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, REG_AGENCY
			, EVENT_ID
			, BATCH_ID
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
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
				, I.REG_AGENCY
				, COALESCE(WO_No, 'B' + B.BATCH_ID) AS EVENT_ID	
				, B.BATCH_ID
				, H.TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
				, H.TEST_TYPE AS INT_TEST_TYPE
				, Left_STS AS INT_L_STS		
				, Right_STS AS INT_R_STS		
				, Left_PR AS INT_L_PR		
				, Right_PR AS INT_R_PR		
				, B.Source_Type AS INT_SOURCE	
				, NOISE_EXPOSURE AS TWA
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
			, I.TWA
	FROM #TBL_INITIAL I
		INNER JOIN #TBL_ANNUALS A ON A.EMPLOYEE_ID = I.EMPLOYEE_ID
		INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.EMPLOYEE_ID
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
			, EVENT_ID
			, BATCH_ID
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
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
			, EVENT_ID
			, BATCH_ID
			, TEST_DATE
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, INT_SOURCE
			, TWA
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
				, I.REG_AGENCY
				, COALESCE(WO_No, 'B' + B.BATCH_ID) AS EVENT_ID	
				, B.BATCH_ID
				, H.TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
				, H.TEST_TYPE AS INT_TEST_TYPE
				, Left_STS AS INT_L_STS		
				, Right_STS AS INT_R_STS		
				, Left_PR AS INT_L_PR		
				, Right_PR AS INT_R_PR		
				, B.Source_Type AS INT_SOURCE	
				, NOISE_EXPOSURE AS TWA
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
									AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
		WHERE H.TEST_DATE + H.TEST_TIME BETWEEN @PARM_START AND @PARM_STOP
			AND (Left_STS = 1 OR Right_STS = 1)
			AND TEST_TYPE IN ('B','P','A','H','T','O')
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
			, TWA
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
				, H.NOISE_EXPOSURE					AS TWA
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
			AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(HH, 24, I.INT_TEST_DT)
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
			, TWA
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
				, H.NOISE_EXPOSURE AS TWA
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EXM.TEST_DATE = H.TEST_DATE
											AND EXM.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
			LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = I.EMPLOYEE_ID
									AND V.INT_TEST_DT = I.INT_TEST_DT
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND H.TEST_DATE <= @PARM_STOP
			AND H.TEST_TYPE NOT IN ('B', 'X')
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
			, TWA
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
				, NOISE_EXPOSURE AS TWA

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
			AND H.TEST_TYPE NOT IN ('X')
			AND (((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_L_PR = 1 OR V.VT_R_PR = 1) OR V.VT_TEST_DT IS NULL) 
				OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)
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
			, MR.Hearing_Ears_Affected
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
			, MR.Hearing_Ears_Affected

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
	) RB
		INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
	GROUP BY RB.EMPLOYEE_ID

--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = @PARM_INTERNALID

--=============================================================================================================================================================================================
-- Build data for report
--=============================================================================================================================================================================================
IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
	DROP TABLE #TMP_CDF_CURRENT

SELECT COALESCE(EXM_EMPLOYEE_ID, '') + ','	
		+ COALESCE(CO_EMPLOYEE_ID, '') + ','	
		+ COALESCE(FACILITY_NUM, '') + ','	
		+ COALESCE(FACILITY_NAME, '') + ','	
		+ COALESCE(REG_AGENCY, '') + ','	
		+ COALESCE(LAST_NAME, '') + ','	
		+ COALESCE(FIRST_NAME, '') + ','	
		+ COALESCE(JOBPOSITION, '') + ','	
		+ COALESCE(DEPT, '') + ','	
		+ COALESCE(INITIAL_SOURCE, '') + ','	
		+ COALESCE(INITIAL_TEST_TYPE, '') + ','	
		+ COALESCE(REPLACE(CONVERT(VARCHAR(11), INITIAL_TEST_DATE),' ','-'), '') + ','	
		+ COALESCE(VALIDATION_SOURCE, '') + ','	
		+ COALESCE(VALIDATION_TEST_TYPE, '') + ','	
		+ COALESCE(REPLACE(CONVERT(VARCHAR(11), VALIDATION_TEST_DATE),' ','-'), '') + ','	
		+ COALESCE(VT_RESULT, '') + ','	
		+ COALESCE(RETEST_SOURCE, '') + ','	
		+ COALESCE(RETEST_TEST_TYPE, '') + ','	
		+ COALESCE(REPLACE(CONVERT(VARCHAR(11), RETEST_TEST_DATE),' ','-'), '') + ','	
		+ COALESCE(RT_RESULT, '') + ','	
		+ COALESCE(QUEST_DATE, '') + ','	
		+ COALESCE(WRE_DESCRIPTION, '') AS LINE
INTO #TMP_CDF_CURRENT
FROM
(
	SELECT	DISTINCT 
			EXM_EMPLOYEE_ID
			, CO_EMPLOYEE_ID
			, FACILITY_NUM
			, FACILITY_NAME
			, REG_AGENCY
			, LAST_NAME
			, FIRST_NAME
			, JOBPOSITION
			, DEPT
			, INT_SOURCE	AS INITIAL_SOURCE
			, INT_TEST_TYPE	AS INITIAL_TEST_TYPE
			, CONVERT(DATETIME, CONVERT(DATE, INT_TEST_DT))	AS INITIAL_TEST_DATE
			, VT_SOURCE		AS VALIDATION_SOURCE
			, VT_TEST_TYPE	AS VALIDATION_TEST_TYPE
			, CONVERT(DATETIME, CONVERT(DATE, VT_TEST_DT))	AS VALIDATION_TEST_DATE
			, VT_RESULT
			, RT_SOURCE		AS RETEST_SOURCE
			, RT_TEST_TYPE	AS RETEST_TEST_TYPE
			, CONVERT(DATETIME, CONVERT(DATE, RT_TEST_DT))	AS RETEST_TEST_DATE
			, RT_RESULT
			, CASE WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)
					OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND RT_TEST_DT IS NULL)
					OR (((VT_L_PR = 0 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)) AND RT_TEST_DT IS NULL)
					OR (RT_L_PR = 1 OR RT_R_PR = 1)
					OR ((RT_L_PR = 0 AND RT_R_PR = 0 AND RB_FLAG > 0) AND RT_RESULT NOT IN ('STS Only - Repealed By Retest', 'STS Only - Confirmed By Retest', 'Recordable - Repealed By Retest'))
					THEN CONVERT(VARCHAR, QUEST_DATE, 101)
					ELSE 'Not Needed' END AS QUEST_DATE
			, Review_Name AS WRE_DESCRIPTION
	FROM
	(
		SELECT	IT.EMPLOYEE_ID	AS EXM_EMPLOYEE_ID
				, P.SECOND_ID	AS CO_EMPLOYEE_ID
				, IT.ORG9_ID	AS FACILITY_NUM
				, O9.ORG_NAME	AS FACILITY_NAME
				, IT.REG_AGENCY
				, LAST_NAME + COALESCE(' ' + LTRIM(RTRIM(NICKNAME)), '') AS LAST_NAME
				, FIRST_NAME
				, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantPosition(IT.EMPLOYEE_ID, IT.TEST_DATE)) AS JOBPOSITION
				, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantDepartment(IT.EMPLOYEE_ID, IT.TEST_DATE)) AS DEPT
				, IT.INT_SOURCE
				, IT.INT_TEST_TYPE
				, IT.INT_TEST_DT	
				, IT.INT_L_STS
				, IT.INT_R_STS
				, IT.INT_L_PR
				, IT.INT_R_PR
				, VT.VT_SOURCE
				, VT.VT_TEST_TYPE
				, VT.VT_TEST_DT
				, VT.VT_L_STS
				, VT.VT_R_STS
				, VT.VT_L_PR
				, VT.VT_R_PR
				, RT.RT_SOURCE
				, RT.RT_TEST_TYPE
				, RT.RT_TEST_DT
				, RT.RT_L_STS
				, RT.RT_R_STS
				, RT.RT_L_PR
				, RT.RT_R_PR
				, F.Type_ID
				, F.Review_Name
				, F.Hearing_Ears_Affected
				, EVAL.QUEST_DATE
				, RB.RB_FLAG
				, RB.RB_FLAG_BOTH
				, RB.RB_FLAG_LEFT
				, RB.RB_FLAG_RIGHT
				, IT.L_10dB		AS IT_L_10dB
				, IT.L_10dB_Age AS IT_L_10dB_Age
				, IT.L_25dB		AS IT_L_25dB
				, IT.L_25dB_Age AS IT_L_25dB_Age
				, IT.R_10dB		AS IT_R_10dB
				, IT.R_10dB_Age AS IT_R_10dB_Age
				, IT.R_25dB		AS IT_R_25dB
				, IT.R_25dB_Age	AS IT_R_25dB_Age
				, IT.Age_Corr	AS IT_Age_Corr
				, VT.L_10dB		AS VT_L_10dB
				, VT.L_10dB_Age	AS VT_L_10dB_Age
				, VT.L_25dB		AS VT_L_25dB
				, VT.L_25dB_Age	AS VT_L_25dB_Age
				, VT.R_10dB		AS VT_R_10dB
				, VT.R_10dB_Age	AS VT_R_10dB_Age
				, VT.R_25dB		AS VT_R_25dB
				, VT.R_25dB_Age	AS VT_R_25dB_Age
				, VT.Age_Corr	AS VT_Age_Corr

				, CASE --'STS Only - Repealed By Validation'
					WHEN (INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0) AND (VT_L_STS = 0 AND RB_FLAG_LEFT = 0) AND (VT_R_STS = 0 AND RB_FLAG_RIGHT = 0)
						THEN 'STS Only - Repealed By Validation'

					-- 'STS Only - Confirmed By Validation'
					WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0 AND RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
						OR (((INT_L_STS = 1 AND RB_FLAG_LEFT <> 0) OR (INT_R_STS = 1 AND RB_FLAG_RIGHT <> 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0 AND VT_L_STS = 0 AND VT_R_STS = 0))
						THEN 'STS Only - Confirmed By Validation'

					--'STS Only - Test Not Done By Examinetics'
					WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT') 
						THEN 'STS Only - Test Not Done By Examinetics'

					-- 'STS Only - Validation Not Conducted'
					WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') 
						THEN 'STS Only - Validation Not Conducted'

					-- 'Recordable - Repealed By Validation'
					WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_R_STS = 0 AND VT_L_PR = 0 AND VT_R_PR = 0 AND RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
						THEN 'Recordable - Repealed By Validation'
				
					-- 'Recordable - Confirmed By Validation'
					WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
						OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
						THEN 'Recordable - Confirmed By Validation'

					-- 'Recordable - Test Not Done By Examinetics'
					WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT') 
						THEN 'Recordable - Test Not Done By Examinetics'
	
					-- 'Recordable - Validation Not Conducted'
					WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') 
						THEN 'Recordable - Validation Not Conducted' 
					END AS VT_RESULT
			
				, CASE -- 'STS Only - Repealed By Retest'
					WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND RB_FLAG = 0)
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND RB_FLAG = 0)
						THEN 'STS Only - Repealed By Retest' 

					-- 'STS Only - Confirmed By Retest'
					WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
						OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
						OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0) AND VT_TEST_DT IS NULL)
					THEN 'STS Only - Confirmed By Retest'

					-- 'Recordable - Repealed By Retest'
					WHEN ((RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
					OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
					OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0) AND VT_TEST_DT IS NULL)
					THEN 'Recordable - Repealed By Retest'

					-- 'Recordable - Confirmed By Retest'
					WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
						OR (((VT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
						OR (((INT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
						THEN 'Recordable - Confirmed By Retest'

						-- 'Not Needed'
						WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND RB_FLAG = 0)
						OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND RB_FLAG = 0)
						THEN 'Not Needed'
						END AS RT_RESULT

				, F.MRI_TEST_DT
				, RD.Last_Review_Date
				FROM #TBL_INITIAL IT
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = IT.EMPLOYEE_ID
					INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = IT.ORG2_ID
					LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = IT.ORG9_ID
					INNER JOIN #TBL_REVIEWDATE RD ON RD.EMPLOYEE_ID = IT.EMPLOYEE_ID
					INNER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
					LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND VT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND RT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND F.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN
					(
						SELECT EX.EMPLOYEE_ID
							, MAX(Date_Work_Relatedness_Evaluation_Received) AS QUEST_DATE
						FROM dbo.EXM_Hearing EX
							INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
						WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
						GROUP BY EX.EMPLOYEE_ID
				) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
	) FINAL
) X

IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
BEGIN

	SET @Path = '\\Mercator\cdf\OutGoing\Tyson'

	SET @FileName = 'Tyson_Examinetics_'
						+ convert(varchar(4), DATEPART(YEAR, GETDATE()))
						+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
						+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
						+ '_'
						+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
						+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
						+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
						+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' and db_name() = 'DataPipe_Prod' THEN '_A'
								WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' and db_name() = 'DataPipe_Prod' THEN '_T'
								WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' and db_name() = 'DataPipe_Prod' THEN '_D'
								ELSE '_Z' END
						+ '.csv'

	SET @PathAndFilename = @Path + '\' + @Filename

	IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
		DROP TABLE #DataToExport

		CREATE TABLE #DataToExport
		(
			Sort	INT IDENTITY
			, Line	VARCHAR(MAX)
		)

	INSERT INTO #DataToExport (Line)
		SELECT	'EXM_EMPLOYEE_ID, CO_EMPLOYEE_ID, FACILITY_NUM, FACILITY_NAME, REG_AGENCY, LAST_NAME, FIRST_NAME, JOBPOSITION, DEPT'
				+ ', INITIAL_SOURCE, INITIAL_TEST_TYPE, INITIAL_TEST_DATE'
				+ ', VALIDATION_SOURCE, VALIDATION_TEST_TYPE, VALIDATION_TEST_DATE, VT_RESULT'
				+ ', RETEST_SOURCE, RETEST_TEST_TYPE, RETEST_TEST_DATE, RT_RESULT'
				+ ', QUEST_DATE, WRE_DESCRIPTION'

		UNION ALL
		SELECT	LINE
		FROM #TMP_CDF_CURRENT

	--SELECT * FROM #DataToExport

	--=========================================================================================================================================================================
	-- Export file
	--=========================================================================================================================================================================
		DECLARE @fso	INT
		DECLARE @hr		INT
		DECLARE @ts		INT
		DECLARE @IOMode	INT				;SET @IOMode = 2 
		DECLARE @src	VARCHAR(255)
		DECLARE @desc	VARCHAR(255)

		-- Create a filesystem object
		EXEC @hr = sp_OACreate 'Scripting.FileSystemObject', @fso OUT
		SELECT @hr
		IF @hr <> 0
		BEGIN
			EXEC sp_OAGetErrorInfo @fso, @src OUT, @desc OUT
			SELECT hr = CONVERT(varbinary(4),@hr), Source = @src, Description = @desc
			RETURN
		END
					
		--Open a text file
		--Parameters are object.OpenTextFile(filename[, iomode[, create[,format]]])
		--ioMode constants are: 1 (readint), 2 (writing), 8 (appending)
		EXEC @hr = sp_OAMethod @fso, 'OpenTextFile', @ts OUT, @PathAndFilename, @IOMode, true

		SELECT @hr
		IF @hr <> 0
		BEGIN
			SELECT 'Error opening text file: ' + @PathAndFilename AS ReportStatus
			EXECUTE sp_OADestroy @fso
			RETURN
		END

		--Write out the custom data.
		DECLARE @DataLine VARCHAR(MAX)
		DECLARE Line_Cursor CURSOR FOR
			
		SELECT Line 
		FROM #DataToExport
		ORDER BY Sort

		OPEN Line_Cursor
		FETCH NEXT FROM Line_Cursor INTO @DataLine

		WHILE @@FETCH_STATUS = 0
		BEGIN
			EXEC @hr = sp_OAMethod @ts, 'WriteLine', NULL, @DataLine
			IF @hr <> 0
			BEGIN
				SELECT 'Error writing text file: ' + @PathAndFilename AS ReportStatus
				EXECUTE sp_OADestroy @ts
				EXECUTE sp_OADestroy @fso
				RETURN
			END
				
			FETCH NEXT FROM Line_Cursor INTO @DataLine
		END
		CLOSE Line_Cursor
		DEALLOCATE Line_Cursor

		-- Close the text stream.
		EXEC @hr = sp_OAMethod @ts, 'Close', NULL
		IF @hr <> 0
		BEGIN
			SELECT 'Error closing text file: ' + @PathAndFilename AS ReportStatus
			EXECUTE sp_OADestroy @ts
			EXECUTE sp_OADestroy @fso
			RETURN
		END

		-- Clean up. 
		EXECUTE sp_OADestroy @ts
		EXECUTE sp_OADestroy @fso
END