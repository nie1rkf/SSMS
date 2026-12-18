/*
--================================================================================================================================================================
-- AUDIO
--================================================================================================================================================================
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
SET @PARM_START			= '1/1/2014'
SET @PARM_STOP			= '12/31/2014'

IF OBJECT_ID('tempdb..#TBL_TOTAL_PARTICIPATES') IS NOT NULL
	DROP TABLE #TBL_TOTAL_PARTICIPATES

CREATE TABLE #TBL_TOTAL_PARTICIPATES	
(
	EMPLOYEE_ID		VARCHAR(25)
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, REG_AGENCY	VARCHAR(20)
	, TEST_DATE		DATETIME
	, TEST_DATETIME	DATETIME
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
)

IF OBJECT_ID('tempdb..#TBL_FINDINGS') IS NOT NULL
    DROP TABLE #TBL_FINDINGS

CREATE TABLE #TBL_FINDINGS
(
	EMPLOYEE_ID				VARCHAR(25)
	, INT_TEST_DT			DATETIME
	, MRI_TEST_DT			DATETIME
	, MRI_TYPE_ID			INT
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

IF OBJECT_ID('tempdb..#TBL_NEAR_REC') IS NOT NULL
	DROP TABLE #TBL_NEAR_REC

CREATE TABLE #TBL_NEAR_REC
(
	EMPLOYEE_ID		VARCHAR(25)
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

--=============================================================================================================================================================================================
-- #TBL_TOTAL_PARTICIPATES
--=============================================================================================================================================================================================
INSERT INTO #TBL_TOTAL_PARTICIPATES
	SELECT	EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, REG_AGENCY
			, TEST_DATE
			, TEST_DATETIME
	FROM
	(
		SELECT	DISTINCT H.EMPLOYEE_ID
				, H.ORG2_ID
				, H.ORG9_ID
				, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
				, H.TEST_DATE
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND TEST_TYPE NOT IN ('X')
	) T
	WHERE ROWNO = 1
	--	SELECT * FROM #TBL_TOTAL_PARTICIPATES WHERE EMPLOYEE_ID = '1000333'
--=============================================================================================================================================================================================
-- #TBL_INITIAL
--=============================================================================================================================================================================================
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
	WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
			OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
		AND TEST_TYPE IN ('B','P','A','H','T','O','R')
	) T
	WHERE ROWNO = 1

--SELECT * FROM #TBL_INITIAL WHERE EMPLOYEE_ID = '1000333'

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
		AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
		AND H.TEST_DATE BETWEEN @PARM_START and @PARM_STOP -- @PARM_START AND @PARM_STOP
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
									AND I.INT_TEST_TYPE = 'R'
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
			AND H.TEST_DATE <= @PARM_STOP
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
--=============================================================================================================================================================================================
INSERT INTO #TBL_FINDINGS
	SELECT  MR.EMPLOYEE_ID
			, RF.INT_TEST_DT
			, MAX(MR.TEST_DATE + MR.TEST_TIME) AS TEST_DATETIME
			, MR.Type_ID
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

--SELECT * FROM #TBL_FINDINGS WHERE employee_id = '15873328'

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
--=============================================================================================================================================================================================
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
			AND (EH.Left_10dB_BL_Revision_Reason	= 'SHIFT'
				OR EH.Left_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
				OR EH.Left_25dB_BL_Revision_Reason 	= 'SHIFT'
				OR EH.Left_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
				OR EH.Right_10dB_BL_Revision_Reason	= 'SHIFT'
				OR EH.Right_10dB_BL_Revision_Reason_Age_Corr = 'SHIFT'
				OR EH.Right_25dB_BL_Revision_Reason	= 'SHIFT'
				OR EH.Right_25dB_BL_Revision_Reason_Age_Corr = 'SHIFT')
	) RB
		INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
	GROUP BY RB.EMPLOYEE_ID


--=============================================================================================================================================================================================
	SELECT	N.DESCRIPTION
			, COUNT(DISTINCT T.EMPLOYEE_ID) AS EMP_CT
			, COUNT(T.EMPLOYEE_ID) AS TEST_CT
			, SUM(R.RT_RESULT_STS) AS RT_RESULT_STS
			, SUM(R.RT_RESULT_REC) AS RT_RESULT_REC
			--, SUM(R.REC_CT)					 AS REC_CT
			--, SUM(R.NOT_REC_CT)				 AS NOT_REC_CT
			--, SUM(R.NEAR_REC_CT)			 AS NEAR_REC_CT
			, SUM(CASE WHEN R.QUEST_RESULT_CT + R.ADDITIONAL_RESULT_CT + R.REC_CT > 0 THEN 1 ELSE 0 END) AS REC_AFTER_WRE
	FROM #TBL_TOTAL_PARTICIPATES T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = COALESCE(T.ORG9_ID, T.ORG2_ID) COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$NAICS_Codes N ON N.Code = LEFT(C.NAISC_Code, 2)
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
		LEFT OUTER JOIN
			(
				SELECT	EMPLOYEE_ID
						, ORG9_ID
						, INT_TEST_TYPE
						, INT_TEST_DT
						, INT_STATUS
						, VT_TEST_TYPE
						, VT_TEST_DT
						, VT_STATUS
						, CASE	WHEN VT_STATUS IN ('STS') THEN  1 ELSE 0 END AS VT_RESULT_STS
						, CASE	WHEN VT_STATUS IN ('REC') THEN  1 ELSE 0 END AS VT_RESULT_REC
						, RT_TEST_DT
						, RT_TEST_TYPE
						, CASE WHEN (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49) THEN 'REC' ELSE RT_STATUS END AS RT_STATUS

						, CASE	WHEN RT_STATUS IN ('STS') THEN 1 ELSE 0 END AS RT_RESULT_STS
						, CASE	WHEN RT_STATUS IN ('REC') THEN 1 ELSE 0 END AS RT_RESULT_REC

						, CASE WHEN (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49) THEN 1 ELSE 0 END AS RT_RESULT_CT

						, QUEST_DATE
						, CASE WHEN (RT_STATUS = 'REC' AND RT_TEST_DT IS NOT NULL) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49) AND QUEST_DATE IS NULL THEN 1 ELSE 0 END AS QUEST_RESULT_CT
						, MRI_TYPE_ID
						, CASE WHEN RT_STATUS = 'REC' AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49) THEN 1 ELSE 0 END AS REC_CT
						, CASE WHEN RT_STATUS = 'REC' AND COALESCE(MRI_TYPE_ID, 0) IN (32, 34, 39, 47) THEN 1 ELSE 0 END AS NOT_REC_CT
						, CASE WHEN RT_STATUS = 'REC' AND COALESCE(MRI_TYPE_ID, 0) = 49 THEN 1 ELSE 0 END AS ADDITIONAL_RESULT_CT
						, NEAR_REC_CT
				FROM
				(
					SELECT	IT.EMPLOYEE_ID
							, IT.ORG9_ID
							, IT.INT_TEST_TYPE
							, IT.INT_TEST_DT
							, CASE WHEN ((IT.INT_L_STS = 1 OR IT.INT_R_STS = 1) AND (IT.INT_L_PR = 0 AND IT.INT_R_PR = 0)) THEN 'STS'
									WHEN (IT.INT_L_PR = 1 OR IT.INT_R_PR = 1) THEN 'REC' ELSE 'NA' END AS INT_STATUS
							, VT.VT_TEST_TYPE
							, VT.VT_TEST_DT

							, CASE --'STS Only - Repealed By Validation'
									WHEN (INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0) AND (VT_L_STS = 0 AND RB_FLAG_LEFT = 0) AND (VT_R_STS = 0 AND RB_FLAG_RIGHT = 0)
									THEN 'STS_REP'

								-- 'STS Only - Confirmed By Validation'
									WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0 AND RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
										OR (((INT_L_STS = 1 AND RB_FLAG_LEFT <> 0) OR (INT_R_STS = 1 AND RB_FLAG_RIGHT <> 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0 AND VT_L_STS = 0 AND VT_R_STS = 0))
										OR (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL)
									THEN 'STS'

								-- 'Recordable - Repealed By Validation'
									WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_R_STS = 0 AND VT_L_PR = 0 AND VT_R_PR = 0 AND RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
									THEN 'REC_REP'

								-- 'Recordable - Confirmed By Validation'
									WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
										OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
										OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL)
									THEN 'REC' 
									ELSE 'NA' END AS VT_STATUS

							, RT.RT_TEST_TYPE
							, RT.RT_TEST_DT
							, CASE 
								-- 'STS Only - Repealed By Retest'
									WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND RB_FLAG = 0)
											OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND RB_FLAG = 0)
									THEN 'STS_REP'

								-- 'STS Only - Confirmed By Retest'
									WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
										OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL
										OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
										OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0) AND VT_TEST_DT IS NULL)
										OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND VT_L_STS = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND VT_R_STS = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
										OR (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)
									THEN 'STS'

									-- 'Recordable - Repealed By Retest'
									WHEN ((RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
										OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
										OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0) AND VT_TEST_DT IS NULL)
									THEN 'REC_REP'

									-- 'Recordable - Confirmed By Retest'
									WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
										OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND RT_TEST_DT IS NULL)
										OR (((VT_L_PR = 1 AND RB_FLAG_LEFT  > 0) OR (VT_R_PR = 1 AND RB_FLAG_RIGHT  > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
										OR (((INT_L_PR = 1 AND RB_FLAG_LEFT  > 0) OR (INT_R_PR = 1 AND RB_FLAG_RIGHT  > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
										OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)
									THEN 'REC'
									ELSE 'NA' END AS RT_STATUS
							, EVAL.QUEST_DATE
							, F.MRI_TYPE_ID
							, CASE WHEN R.EMPLOYEE_ID IS NOT NULL THEN 1 ELSE 0 END AS NEAR_REC_CT
					FROM #TBL_INITIAL IT
						LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
						LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND VT.INT_TEST_DT = IT.INT_TEST_DT
						LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID
													AND RT.INT_TEST_DT = IT.INT_TEST_DT
						LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
														AND F.INT_TEST_DT = IT.INT_TEST_DT
						LEFT OUTER JOIN #TBL_NEAR_REC R ON R.EMPLOYEE_ID = IT.EMPLOYEE_ID
						LEFT OUTER JOIN
							(
								SELECT	EX.EMPLOYEE_ID
										, MAX(Date_Work_Relatedness_Evaluation_Received) AS QUEST_DATE
								FROM dbo.EXM_Hearing EX
									INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
								WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
								GROUP BY EX.EMPLOYEE_ID
							) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
				) X
			) R ON R.EMPLOYEE_ID = T.EMPLOYEE_ID
		GROUP BY N.DESCRIPTION

--================================================================================================================================================================
-- Hearing Impairment
--================================================================================================================================================================
SELECT	DESCRIPTION
		, (SUM(LOW_NORMAL) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS LOW_NORMAL
		, (SUM(LOW_SLIGHT) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS LOW_SLIGHT
		, (SUM(LOW_MILD) * 1.0)		/ COUNT(EMPLOYEE_ID)	AS LOW_MILD
		, (SUM(LOW_MODERATE) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS LOW_MODERATE
		, (SUM(LOW_SEVERE) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS LOW_SEVERE
		, (SUM(LOW_PROFOUND) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS LOW_PROFOUND
		, (SUM(HIGH_NORMAL) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS HIGH_NORMAL
		, (SUM(HIGH_SLIGHT) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS HIGH_SLIGHT
		, (SUM(HIGH_MILD) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS HIGH_MILD
		, (SUM(HIGH_MODERATE) * 1.0)/ COUNT(EMPLOYEE_ID)	AS HIGH_MODERATE
		, (SUM(HIGH_SEVERE) * 1.0)	/ COUNT(EMPLOYEE_ID)	AS HIGH_SEVERE
		, (SUM(HIGH_PROFOUND) * 1.0)/ COUNT(EMPLOYEE_ID)	AS HIGH_PROFOUND
FROM
(
	SELECT	N.DESCRIPTION
			, EMPLOYEE_ID
			, CASE WHEN (CASE WHEN LEFT_LOW_LOSS_RATE > RIGHT_LOW_LOSS_RATE	THEN LEFT_LOW_LOSS_RATE	ELSE RIGHT_LOW_LOSS_RATE END) = 0	THEN 1 ELSE 0 END AS LOW_NORMAL
			, CASE WHEN (CASE WHEN LEFT_LOW_LOSS_RATE > RIGHT_LOW_LOSS_RATE	THEN LEFT_LOW_LOSS_RATE	ELSE RIGHT_LOW_LOSS_RATE END) = 10	THEN 1 ELSE 0 END AS LOW_SLIGHT
			, CASE WHEN (CASE WHEN LEFT_LOW_LOSS_RATE > RIGHT_LOW_LOSS_RATE	THEN LEFT_LOW_LOSS_RATE	ELSE RIGHT_LOW_LOSS_RATE END) = 20	THEN 1 ELSE 0 END AS LOW_MILD
			, CASE WHEN (CASE WHEN LEFT_LOW_LOSS_RATE > RIGHT_LOW_LOSS_RATE	THEN LEFT_LOW_LOSS_RATE	ELSE RIGHT_LOW_LOSS_RATE END) = 30	THEN 1 ELSE 0 END AS LOW_MODERATE
			, CASE WHEN (CASE WHEN LEFT_LOW_LOSS_RATE > RIGHT_LOW_LOSS_RATE	THEN LEFT_LOW_LOSS_RATE	ELSE RIGHT_LOW_LOSS_RATE END) = 40	THEN 1 ELSE 0 END AS LOW_SEVERE
			, CASE WHEN (CASE WHEN LEFT_LOW_LOSS_RATE > RIGHT_LOW_LOSS_RATE	THEN LEFT_LOW_LOSS_RATE	ELSE RIGHT_LOW_LOSS_RATE END) = 50	THEN 1 ELSE 0 END AS LOW_PROFOUND

			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE THEN LEFT_HIGH_LOSS_RATE ELSE RIGHT_HIGH_LOSS_RATE END) = 0	THEN 1 ELSE 0 END AS HIGH_NORMAL
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE THEN LEFT_HIGH_LOSS_RATE ELSE RIGHT_HIGH_LOSS_RATE END) = 10	THEN 1 ELSE 0 END AS HIGH_SLIGHT
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE THEN LEFT_HIGH_LOSS_RATE ELSE RIGHT_HIGH_LOSS_RATE END) = 20	THEN 1 ELSE 0 END AS HIGH_MILD
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE THEN LEFT_HIGH_LOSS_RATE ELSE RIGHT_HIGH_LOSS_RATE END) = 30	THEN 1 ELSE 0 END AS HIGH_MODERATE
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE THEN LEFT_HIGH_LOSS_RATE ELSE RIGHT_HIGH_LOSS_RATE END) = 40	THEN 1 ELSE 0 END AS HIGH_SEVERE
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE THEN LEFT_HIGH_LOSS_RATE ELSE	RIGHT_HIGH_LOSS_RATE END) = 50	THEN 1 ELSE 0 END AS HIGH_PROFOUND
	FROM
	(
		SELECT	DISTINCT EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID ORDER BY EMPLOYEE_ID, TEST_DATE + TEST_TIME DESC) AS ROWNO
				, CASE WHEN (COALESCE(LEFT_500HZ, 0) + COALESCE(LEFT_1KHZ, 0) + COALESCE(LEFT_2KHZ, 0) + COALESCE(LEFT_3KHZ, 0))/4 < 27 
							AND (COALESCE(LEFT_1KHZ, 0) >= 40 OR COALESCE(LEFT_2KHZ, 0) >= 40 OR COALESCE(LEFT_3KHZ, 0) >= 40)					THEN 10
						WHEN (COALESCE(LEFT_500HZ, 0) + COALESCE(LEFT_1KHZ, 0) + COALESCE(LEFT_2KHZ, 0) + COALESCE(LEFT_3KHZ, 0))/4 < 27		THEN 0
						WHEN (COALESCE(LEFT_500HZ, 0) + COALESCE(LEFT_1KHZ, 0) + COALESCE(LEFT_2KHZ, 0) + COALESCE(LEFT_3KHZ, 0))/4 < 41		THEN 20
						WHEN (COALESCE(LEFT_500HZ, 0) + COALESCE(LEFT_1KHZ, 0) + COALESCE(LEFT_2KHZ, 0) + COALESCE(LEFT_3KHZ, 0))/4 < 71		THEN 30
						WHEN (COALESCE(LEFT_500HZ, 0) + COALESCE(LEFT_1KHZ, 0) + COALESCE(LEFT_2KHZ, 0) + COALESCE(LEFT_3KHZ, 0))/4 <= 90		THEN 40
						ELSE 50	END AS LEFT_LOW_LOSS_RATE
				, CASE WHEN (COALESCE(RIGHT_500HZ, 0) + COALESCE(RIGHT_1KHZ, 0) + COALESCE(RIGHT_2KHZ, 0) + COALESCE(RIGHT_3KHZ, 0))/4 < 27 
							AND (COALESCE(RIGHT_1KHZ, 0) >= 40 OR COALESCE(RIGHT_2KHZ, 0) >= 40 OR COALESCE(RIGHT_3KHZ, 0) >= 40)				THEN 10
						WHEN (COALESCE(RIGHT_500HZ, 0) + COALESCE(RIGHT_1KHZ, 0) + COALESCE(RIGHT_2KHZ, 0) + COALESCE(RIGHT_3KHZ, 0))/4 < 27	THEN 0
						WHEN (COALESCE(RIGHT_500HZ, 0) + COALESCE(RIGHT_1KHZ, 0) + COALESCE(RIGHT_2KHZ, 0) + COALESCE(RIGHT_3KHZ, 0))/4 < 41	THEN 20
						WHEN (COALESCE(RIGHT_500HZ, 0) + COALESCE(RIGHT_1KHZ, 0) + COALESCE(RIGHT_2KHZ, 0) + COALESCE(RIGHT_3KHZ, 0))/4 < 71	THEN 30
						WHEN (COALESCE(RIGHT_500HZ, 0) + COALESCE(RIGHT_1KHZ, 0) + COALESCE(RIGHT_2KHZ, 0) + COALESCE(RIGHT_3KHZ, 0))/4 <= 90	THEN 40
						ELSE 50	END AS RIGHT_LOW_LOSS_RATE

				, CASE WHEN (COALESCE(LEFT_3KHZ, 0) + COALESCE(LEFT_4KHZ, 0) + COALESCE(LEFT_6KHZ, 0))/3 < 27 
						AND (COALESCE(LEFT_3KHZ, 0) >= 40 OR COALESCE(LEFT_4KHZ, 0) >= 40 OR COALESCE(LEFT_6KHZ, 0) >= 40)	THEN 10
						WHEN (COALESCE(LEFT_3KHZ, 0) + COALESCE(LEFT_4KHZ, 0) + COALESCE(LEFT_6KHZ, 0))/3 < 27				THEN 0
						WHEN (COALESCE(LEFT_3KHZ, 0) + COALESCE(LEFT_4KHZ, 0) + COALESCE(LEFT_6KHZ, 0))/3 < 41				THEN 20
						WHEN (COALESCE(LEFT_3KHZ, 0) + COALESCE(LEFT_4KHZ, 0) + COALESCE(LEFT_6KHZ, 0))/3 < 71				THEN 30
						WHEN (COALESCE(LEFT_3KHZ, 0) + COALESCE(LEFT_4KHZ, 0) + COALESCE(LEFT_6KHZ, 0))/3 <= 90				THEN 40
						ELSE 50	END AS LEFT_HIGH_LOSS_RATE
				, CASE WHEN (COALESCE(RIGHT_3KHZ, 0) + COALESCE(RIGHT_4KHZ, 0) + COALESCE(RIGHT_6KHZ, 0))/3 < 27 
						AND (COALESCE(RIGHT_3KHZ, 0) >= 40 OR COALESCE(RIGHT_4KHZ, 0) >= 40 OR COALESCE(RIGHT_6KHZ, 0) >= 40)	THEN 10
						WHEN (COALESCE(RIGHT_3KHZ, 0) + COALESCE(RIGHT_4KHZ, 0) + COALESCE(RIGHT_6KHZ, 0))/3 < 27				THEN 0
						WHEN (COALESCE(RIGHT_3KHZ, 0) + COALESCE(RIGHT_4KHZ, 0) + COALESCE(RIGHT_6KHZ, 0))/3 < 41				THEN 20
						WHEN (COALESCE(RIGHT_3KHZ, 0) + COALESCE(RIGHT_4KHZ, 0) + COALESCE(RIGHT_6KHZ, 0))/3 < 71				THEN 30
						WHEN (COALESCE(RIGHT_3KHZ, 0) + COALESCE(RIGHT_4KHZ, 0) + COALESCE(RIGHT_6KHZ, 0))/3 <= 90				THEN 40
						ELSE 50	END AS RIGHT_HIGH_LOSS_RATE
		FROM dbo.HEARING H
			INNER JOIN dbo.ORGINFO O2 ON O2.ORG_INFO_ID = H.ORG2_ID
			INNER JOIN dbo.EXM_ORGINFO EX_O2 ON EX_O2.ORG_ID = H.ORG2_ID
		WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND TEST_TYPE NOT IN ('X')
	) X
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = COALESCE(ORG9_ID, ORG2_ID) COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$NAICS_Codes N ON N.Code = LEFT(C.NAISC_Code, 2)
	WHERE ROWNO = 1
) T
GROUP BY DESCRIPTION
ORDER BY DESCRIPTION
*/
--================================================================================================================================================================
-- RESPFIT
--================================================================================================================================================================
SELECT	YR
		, DESCRIPTION
		, TEST_TYPE
		, MASK_MAKE
		, MASK_MODEL
		, MASK_TYPE
		, MASK_SIZE
		, COALESCE([T], 0) AS PASS
		, COALESCE([F], 0) AS FAIL
FROM
(
	SELECT	TEST_TYPE
			, YR
			, DESCRIPTION
			, QNFT_OVERALL
			, MASK_MAKE
			, MASK_MODEL
			, MASK_TYPE
			, MASK_SIZE
			, COUNT(EMPLOYEE_ID) AS TEST_NO
	FROM
	(
		SELECT	'QNFT' AS TEST_TYPE
				, YEAR (START_DATE) AS YR
				, R.EMPLOYEE_ID
				, R.ORG2_ID
				, R.ORG9_ID
				, COALESCE(N.DESCRIPTION, 'Other') AS DESCRIPTION
				, PPE.DESCRIPTION AS MASK_NAME
				, CASE	WHEN PPE.T2 = 'H' AND COALESCE(R.QNFT_OVERALL, 0) < 100 THEN 'F'
						WHEN PPE.T2 = 'F' AND COALESCE(R.QNFT_OVERALL, 0) < 500 THEN 'F' ELSE 'T' END AS QNFT_OVERALL
				, PPE.T0 AS MASK_MAKE
				, PPE.T1 AS MASK_MODEL
				, CASE PPE.T2 
					WHEN 'F' THEN 'Full'
					WHEN 'H' THEN 'Half' END AS MASK_TYPE
				, CASE	WHEN PPE.L0 = '1' THEN 'One Size'
						WHEN PPE.L0 IN ('L', 'XL') THEN 'Large'
						WHEN PPE.L0 IN ('M', 'ML') THEN 'Medium'
						WHEN PPE.L0 IN ('S', 'XS', 'SM') THEN 'Small'
						WHEN PPE.L0 IN ('R','ST') THEN 'Regular'
						ELSE PPE.L0 END AS MASK_SIZE
		FROM dbo.RESPFIT R
			INNER JOIN dbo.PPE ON PPE.PPE_ID = R.PPE_ID
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C 
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$NAICS_Codes N ON N.Code = LEFT(C.NAISC_Code, 2)
				ON C.No_ = COALESCE(ORG9_ID, ORG2_ID) COLLATE Latin1_General_100_CI_AS
		WHERE YEAR(START_DATE) BETWEEN 2014 AND 2018
			AND R.TEST_TYPE IN ('QNFT')
			AND PPE.L0 NOT IN ('U', '')
	) QNFT
	GROUP BY YR
			, DESCRIPTION
			, TEST_TYPE
			, QNFT_OVERALL
			, MASK_MAKE
			, MASK_MODEL
			, MASK_TYPE
			, MASK_SIZE
) X
PIVOT (SUM(TEST_NO) FOR QNFT_OVERALL IN ([T], [F])) P

UNION ALL
SELECT	YR
		, DESCRIPTION
		, TEST_TYPE
		, MASK_MAKE
		, MASK_MODEL
		, MASK_TYPE
		, MASK_SIZE
		, COALESCE([T], 0) AS PASS
		, COALESCE([F], 0) AS FAIL
FROM
(
	SELECT	YR
			, TEST_TYPE
			, DESCRIPTION
			, QLFT_OVERALL
			, MASK_MAKE
			, MASK_MODEL
			, MASK_TYPE
			, MASK_SIZE
			, COUNT(EMPLOYEE_ID) AS TEST_NO
	FROM
	(
		SELECT	'QLFT' AS TEST_TYPE
				, YEAR (START_DATE) AS YR
				, R.EMPLOYEE_ID
				, R.ORG2_ID
				, R.ORG9_ID
				, COALESCE(N.DESCRIPTION, 'Other') AS DESCRIPTION
				, PPE.DESCRIPTION AS MASK_NAME
				, R.QLFT_OVERALL AS QLFT_OVERALL
				, PPE.T0 AS MASK_MAKE
				, PPE.T1 AS MASK_MODEL
				, CASE PPE.T2 
					WHEN 'F' THEN 'Full'
					WHEN 'H' THEN 'Half' END AS MASK_TYPE
				, CASE	WHEN PPE.L0 = '1' THEN 'One Size'
						WHEN PPE.L0 IN ('L', 'XL') THEN 'Large'
						WHEN PPE.L0 IN ('M', 'ML') THEN 'Medium'
						WHEN PPE.L0 IN ('S', 'XS', 'SM') THEN 'Small'
						WHEN PPE.L0 IN ('R','ST') THEN 'Regular'
						ELSE PPE.L0 END AS MASK_SIZE
		FROM dbo.RESPFIT R
			INNER JOIN dbo.PPE ON PPE.PPE_ID = R.PPE_ID
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C 
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$NAICS_Codes N ON N.Code = LEFT(C.NAISC_Code, 2)
				ON C.No_ = COALESCE(ORG9_ID, ORG2_ID) COLLATE Latin1_General_100_CI_AS
		WHERE YEAR(START_DATE) BETWEEN 2014 AND 2018
			AND R.TEST_TYPE NOT IN ('QNFT')
			AND R.QLFT_OVERALL IS NOT NULL
			AND PPE.L0 NOT IN ('U', '')
	) QLFT
	GROUP BY YR
			, DESCRIPTION
			, TEST_TYPE
			, QLFT_OVERALL
			, MASK_MAKE
			, MASK_MODEL
			, MASK_TYPE
			, MASK_SIZE
) X
PIVOT (SUM(TEST_NO) FOR QLFT_OVERALL IN ([T], [F])) P

ORDER BY YR
		, DESCRIPTION
		, TEST_TYPE
		, MASK_MAKE
		, MASK_MODEL
		, MASK_TYPE
		, MASK_SIZE
