
IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
	DROP TABLE #TMP_CDF_CURRENT

SELECT	X.*
		, M.MIN_TESTDATETIME
INTO #TMP_CDF_CURRENT
FROM
(
	SELECT	ID.ID AS TEST_ID
			, P.EMPLOYEE_ID	AS XID
			, COALESCE(P.SECOND_ID, '') AS CO_Employee_ID
			, CONVERT(VARCHAR(10), H.TEST_DATE, 101) AS TEST_DATE
			, CONVERT(VARCHAR(5), H.TEST_TIME, 114) AS TEST_TIME
			, H.TEST_DATE AS RECORD_DATE
			, H.TEST_TIME AS RECORD_TIME
			, CONVERT(VARCHAR(10), H.D1, 101) AS AUDCALDATE
			, COALESCE(CONVERT(VARCHAR(16), H.NOISE_EXPOSURE), '') AS NOISE_EXPOSURE
			, COALESCE(CONVERT(VARCHAR(10), MF.REVIEW_DATE, 101), '') AS REVIEW_DATE
			, COALESCE(H.TEST_TYPE, '') AS TEST_TYPE
			, CASE	WHEN I.INSTRUMENT_ID IS NOT NULL THEN I.Serial_Number 
					WHEN CHARINDEX('|', H.T0) > 0 THEN RTRIM(LTRIM(SUBSTRING(SUBSTRING(H.T0, CHARINDEX('|', H.T0) + 1, 99 )
							, CASE WHEN CHARINDEX('|', SUBSTRING(H.T0, CHARINDEX('|', H.T0) + 1, 99)) >= 1 THEN CHARINDEX('|', SUBSTRING(H.T0, CHARINDEX('|', H.T0) + 1, 99 ) ) + 1	ELSE 0 END
							, 99))) ELSE '' END AS AUDSN
			, COALESCE(LEFT(SUBSTRING(T1, 1, CASE WHEN CHARINDEX('|', T1, 1) > 1 THEN CHARINDEX('|', T1, 1) - 1 ELSE 60 END ), 60), '') AS CAHOC
			, CASE	WHEN PATINDEX('% |%', T1) > 1 THEN SUBSTRING(T1, 1, PATINDEX('% |%', T1) - 1)
					WHEN PATINDEX('%/[0-9][0-9][0-9]%', T1) > 1 THEN SUBSTRING(T1, 1, PATINDEX('%/[0-9][0-9][0-9]%', T1) - 1)
					ELSE T1 END  AS TESTER
			, COALESCE(H.PROTECTION_USED, '') AS PROTECTION_USED
			, '' AS RECOMMENDATION
			, COALESCE(CONVERT(VARCHAR(16), H.LEFT_500HZ), '') AS LEFT_500HZ
			, COALESCE(CONVERT(VARCHAR(16), H.LEFT_1KHZ	), '') AS LEFT_1KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.LEFT_2KHZ	), '') AS LEFT_2KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.LEFT_3KHZ	), '') AS LEFT_3KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.LEFT_4KHZ	), '') AS LEFT_4KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.LEFT_6KHZ	), '') AS LEFT_6KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.LEFT_8KHZ	), '') AS LEFT_8KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.RIGHT_500HZ), '') AS RIGHT_500HZ
			, COALESCE(CONVERT(VARCHAR(16), H.RIGHT_1KHZ ), '') AS RIGHT_1KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.RIGHT_2KHZ ), '') AS RIGHT_2KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.RIGHT_3KHZ ), '') AS RIGHT_3KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.RIGHT_4KHZ ), '') AS RIGHT_4KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.RIGHT_6KHZ ), '') AS RIGHT_6KHZ
			, COALESCE(CONVERT(VARCHAR(16), H.RIGHT_8KHZ ), '') AS RIGHT_8KHZ
			, REPLACE(REPLACE(CONVERT(VARCHAR(MAX), COALESCE(H.TEST_NOTES, '')), char(13), ''), char(10), '') AS TEST_NOTES
			, CASE WHEN LEFT_STS = 1 THEN 'Y' ELSE 'N' END AS STS_LEFT --(Y/N)
			, CASE WHEN RIGHT_STS = 1 THEN 'Y' ELSE 'N' END AS STS_RIGHT --(Y/N)
			, CASE WHEN LEFT_PR = 1 THEN 'Y' ELSE 'N' END AS REC_LEFT --(Y/N)
			, CASE WHEN RIGHT_PR = 1 THEN 'Y' ELSE 'N' END AS REC_RIGHT --(Y/N)
			, COALESCE(CONVERT(VARCHAR(16), CASE WHEN H.LEFT_OSCOPE in ('B','N','P','U') THEN H.LEFT_OSCOPE	ELSE NULL END), '') AS LEFT_OSCOPE
			, COALESCE(CONVERT(VARCHAR(16), CASE WHEN H.RIGHT_OSCOPE in ('B','N','P','U') THEN H.RIGHT_OSCOPE ELSE NULL END), '') AS RIGHT_OSCOPE
			, CASE WHEN B.Source_Type = 'UNIT' THEN 'Y' ELSE 'N' END AS TRAINING
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.HEARING H	ON H.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN dbo.BATCH B		ON B.BATCH_ID = H.BATCH_ID 
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
		INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID 
									AND EH.TEST_DATE = H.TEST_DATE 
									AND EH.TEST_TIME = H.TEST_TIME 
		LEFT OUTER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.EMPLOYEE_ID = H.EMPLOYEE_ID
									AND ID.Record_Date = H.TEST_DATE 
									AND ID.Record_Time = H.TEST_TIME 
		LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = H.INSTRUMENT_ID
		LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.Employee_ID = H.DOUBLE_CHECKED
													AND MF.Test_Date = H.TEST_DATE
													AND MF.Test_Time = H.TEST_TIME
													AND MF.Review_Category_ID = 15
													AND MF.Review_Action = 2
													AND	MF.Review_Status = 2
	WHERE P.ORG2_ID = '103984'
		AND H.TEST_DATE >= '8/1/2019'
) X
	LEFT OUTER JOIN
		(
			SELECT	EMPLOYEE_ID	AS XID
					, YEAR(TEST_DATE) AS YR
					, MIN(TEST_DATE + TEST_TIME) AS MIN_TESTDATETIME
			FROM dbo.HEARING
			GROUP BY EMPLOYEE_ID
					, YEAR(TEST_DATE)
		) M ON M.XID = X.XID
			AND M.YR = YEAR(X.RECORD_DATE + X.RECORD_TIME)
--WHERE X.XID = '15226890'



IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
	DROP TABLE #TBL_INITIAL

CREATE TABLE #TBL_INITIAL
(
	EMPLOYEE_ID	VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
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
	EMPLOYEE_ID	VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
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
	SELECT	H.EMPLOYEE_ID
			, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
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
		INNER JOIN
			(
				SELECT *
				FROM #TMP_CDF_CURRENT
				WHERE RECORD_DATE + RECORD_TIME = MIN_TESTDATETIME
					AND STS_LEFT = 'Y' OR STS_RIGHT = 'Y'
			) T ON T.XID = H.EMPLOYEE_ID
				AND	T.RECORD_DATE = H.TEST_DATE
				AND T.RECORD_TIME = H.TEST_TIME
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
	WHERE H.TEST_TYPE ='A'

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
			, REG_AGENCY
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
				, I.REG_AGENCY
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
		AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(YEAR, -1, I.INT_TEST_DT))
		AND H.TEST_DATE BETWEEN DATEADD(YEAR, DATEDIFF(YEAR, 0, I.INT_TEST_DT), 0) AND DATEADD(DAY, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, I.INT_TEST_DT) + 1, 0))
		AND H.TEST_TYPE IN ('B','P','A','H','T','O')

DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

INSERT INTO #TBL_INITIAL
	SELECT	EMPLOYEE_ID
			, REG_AGENCY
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

--	SELECT * FROM #TBL_INITIAL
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
		WHERE H.TEST_TYPE IN ('V')
			AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(HOUR, 24, I.INT_TEST_DT)
	) T
	WHERE ROWNO = 1

--SELECT * FROM #TBL_VAL WHERE employee_id = '15674675'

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
			AND H.TEST_DATE <= DATEADD(DAY, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, I.INT_TEST_DT) + 1, 0))
			AND H.TEST_TYPE NOT IN ('B', 'X')
	) T
	WHERE ROWNO = 1

-- select * from #TBL_RETEST where EMPLOYEE_ID = '15674675'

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
	) T
	WHERE ROWNO = 1
		AND EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_RETEST)

 	--select * from #TBL_RETEST --WHERE employee_id = '15674675'

--=============================================================================================================================================================================================
-- Get MAX Medical Review Findings
/*
32 - Not Recordable/Reportable based on Examinetics determination
34 - Not recordable/reportable based on outside determination
39 - Workplace Noise Exposure Insufficient to Cause Shift
47 - Not Recordable/Reportable due to audiogram configuration
48 - Work relatedness cannot be ruled out
49 - Recordable/reportable pending additional information
53 - Work relatedness was not ruled out (outside source) 
54 - Recordable Shift Repealed by Baseline Revision
55 - Standard Threshold Shift (STS) Repealed by Baseline Revision
57 - Recordable/reportable pending receipt of retest
58 - Recordable/reportable pending receipt of valid retest
59 - Recordable/reportable pending receipt of workplace noise exposure levels for this employee
60 - Recordable/reportable pending earwax removal and retest for this employee
61 - Recordable/reportable pending receipt of historical hearing test data for this employee
*/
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
		AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53, 57, 58, 59, 60, 61) 
		AND MF.REVIEW_ACTION = 2 
		AND MF.REVIEW_STATUS = 2
	GROUP BY MR.EMPLOYEE_ID
			, RF.INT_TEST_DT
			, MR.Type_ID
			, MRT.Review_Type_Name

--	SELECT * FROM #TBL_FINDINGS WHERE employee_id = '14622831'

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

--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = 16600116
--=============================================================================================================================================================================================
-- Build data for report
--=============================================================================================================================================================================================
/*
	1 =	Enter/Keep On OSHA Log - Recordable Confirmed By Retest - Pending Work Relatedness Evaluation (WRE)
	2 = Enter/Keep On OSHA Log - Recordable Pending Retest
	3 = Enter/Keep On OSHA Log - Recordable Pending Additional Information
	4 = Retest recommended (best practice) - STS Only
*/

SELECT	EMPLOYEE_ID
		, CASE WHEN (Type_ID > 0 AND (RT_RESULT_SHORT = 'REC' OR RT_RESULT_SHORT IS NULL))
				OR ((Type_ID IN (49, 57, 58, 59, 60, 61) AND RT_RESULT_SHORT = 'REC_REP') AND RT_TEST_DT = MRI_TEST_DT)  THEN REVIEW_STATUS
			WHEN RT_TEST_DT IS NULL OR RT_TEST_DT = 'N/A' THEN VT_STATUS
			ELSE RT_STATUS END AS FINAL_REVIEW_STATUS
FROM
(
	SELECT	DISTINCT EMPLOYEE_ID
			--=========================================================================================================================
			-- Validation Tests
			--=========================================================================================================================
			-- STS Only
			, CASE	WHEN VT_RESULT_SHORT = 'STS_REP'	-- New Simplify Shift Followup Verbiage
					THEN 'STS Only - Repealed By Validation' + CHAR(10) + CHAR(13) + '*All Actions Completed'	
			
				WHEN VT_RESULT_SHORT = 'STS' -- New Simplify Shift Followup Verbiage
					THEN 'Retest recommended (best practice) - STS Only - ' +
						CASE WHEN (VT_L_STS = 1 AND VT_L_PR = 0 AND VT_R_STS = 1 AND VT_R_PR = 0) 
								OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL)
								OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								THEN 'Both Ears'
							WHEN (VT_L_STS = 1 AND VT_L_PR = 0) 
								OR (INT_L_STS = 1 AND INT_L_PR = 0 AND VT_TEST_DT IS NULL) 
								OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								THEN 'Left Ear' 
							WHEN (VT_R_STS = 1 AND VT_R_PR = 0) 
								OR (INT_R_STS = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL) 
								OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								THEN 'Right Ear' 
						END
					--+ Char(13) + Char(10) + '*Retest Using Form - Retest and Makeup Card' 
					--+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'

			-- Recordable
				WHEN VT_RESULT_SHORT = 'REC_REP' THEN	-- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Repealed Reportable Shift' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
						ELSE 'Line-out - Repealed Recordable Shift' + CHAR(10) + CHAR(13) + '*All Actions Completed' END

				WHEN VT_RESULT_SHORT = 'REC' THEN -- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Retest Needed - Reportable - ' 
						ELSE 'Enter/Keep On OSHA Log - Recordable Pending Retest - ' END +

						CASE WHEN (VT_L_PR = 1 AND VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL) 
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
							THEN 'Both Ears'
							WHEN VT_L_PR = 1
								OR (INT_L_PR = 1 AND VT_TEST_DT IS NULL) 
								OR (INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) 
							THEN 'Left Ear' 
							WHEN VT_R_PR = 1
								OR (INT_R_PR = 1 AND VT_TEST_DT IS NULL) 
								OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) 
							THEN 'Right Ear' 
						END
					--+ Char(13) + Char(10) + '*Retest using Form - Retest and Makeup Card' 
					--+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'
				END AS VT_STATUS

			--=========================================================================================================================
			, CASE WHEN RT_RESULT_SHORT = 'NA' THEN 'N/A' ELSE CONVERT(VARCHAR, RT_TEST_DT, 101) END AS RT_TEST_DT
			, RT_RESULT_SHORT

			--=========================================================================================================================
			-- Retest Tests
			--=========================================================================================================================
			-- STS Only
			, CASE	WHEN RT_RESULT_SHORT = 'STS_REP'	-- New Simplify Shift Followup Verbiage
					THEN 'STS Only - Repealed By Retest *All Actions Completed' 

				WHEN RT_RESULT_SHORT = 'STS'	-- New Simplify Shift Followup Verbiage
					THEN 'STS Only - Confirmed By Retest - ' +
						CASE WHEN ((RT_L_STS = 1 AND RT_L_PR = 0) AND (RT_R_STS = 1 AND RT_R_PR = 0))
								OR (((VT_L_STS = 1 AND VT_L_PR = 0) AND (VT_R_STS = 1 AND VT_R_PR = 0)) AND ((RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
								OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
							THEN 'Both Ears' 
							WHEN (RT_L_STS = 1 AND RT_L_PR = 0)
								OR ((VT_L_STS = 1 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
								OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
							THEN 'Left Ear' 
							WHEN (RT_R_STS = 1 AND RT_R_PR = 0)
								OR ((VT_R_STS = 1 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							THEN 'Right Ear' 
						END 
					+ ' *All Actions Completed'

			-- Recordable
				WHEN RT_RESULT_SHORT = 'REC_REP' THEN	-- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Repealed Reportable Shift *All Actions Completed' 
						ELSE 'Line-out - Repealed Recordable Shift *All Actions Completed' END

				WHEN RT_RESULT_SHORT = 'REC' THEN	-- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Work Relatedness Evaluation Needed - Reportable Confirmed By Retest - ' 
						ELSE 'Enter/Keep On OSHA Log - Recordable Confirmed By Retest - Pending Work Relatedness Evaluation (WRE) - ' END + 			
					CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
							OR ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND RT_R_PR = 1)
							OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND RT_TEST_DT IS NULL)
							OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
							OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)))
							OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND RT_TEST_DT IS NULL)
							OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
						THEN 'Both Ears' 
						WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
							OR (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0)
							OR ((VT_L_PR = 1  ) AND RT_TEST_DT IS NULL)
							OR ((VT_L_PR = 1  ) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
							OR ((INT_L_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
							OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) AND RT_TEST_DT IS NULL)
							OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
							OR ((INT_L_PR = 1 ) AND VT_L_PR = 1 AND (RT_L_STS = 0 AND RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0))
						THEN 'Left Ear' 
						WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
							OR (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)
							OR ((VT_R_PR = 1  ) AND RT_TEST_DT IS NULL)
							OR ((VT_R_PR = 1  ) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR ((INT_R_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND RT_TEST_DT IS NULL)
							OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR ((INT_R_PR = 1 ) AND VT_R_PR = 1 AND (RT_R_STS = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
						THEN 'Right Ear' 
					END 
				--+ Char(13) + Char(10) + '*Complete Recordable Shift Questionnaire (Both Employer And Employee Portion) And Submit To Examinetics'
				--+ Char(13) + Char(10) + '*Submit both to Examinetics' 
				END AS RT_STATUS
			, CASE WHEN RT_RESULT_SHORT = 'REC_REP' AND Type_ID NOT IN (57, 58, 59, 60, 61) THEN 0 ELSE COALESCE(Type_ID, 0) END AS Type_ID
			, CASE	WHEN Review_Name IS NOT NULL THEN
				CASE WHEN Type_ID IN (32, 39, 47)	THEN	-- New Simplify Shift Followup Verbiage
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Not Work Related - Reportable Shift Determined By Examinetics' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
							ELSE 'Line-out - Recordable Shift Determined Not Work Related By Examinetics' + CHAR(10) + CHAR(13) + '*All Actions Completed' END	
				
					WHEN Type_ID IN (34) THEN	-- New Simplify Shift Followup Verbiage
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Not Work Related - Reportable Shift Determined By Outside Source' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
							ELSE 'Line-out - Recordable Shift Determined Not Work Related By Outside Source' + CHAR(10) + CHAR(13) + '*All Actions Completed' END

					WHEN Type_ID IN (48, 53) THEN	-- New Simplify Shift Followup Verbiage
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Complete MSHA Form 7000-1 - Work Relatedness Could Not Be Ruled Out - ' 
							ELSE 'Enter/Keep On OSHA Log - Work Relatedness Could Not Be Ruled Out - ' END + 
							+ Hearing_Ears_Affected 
							+ CASE WHEN Hearing_Ears_Affected IN ('Right', 'Left') THEN ' Ear' ELSE ' Ears' END
							+ CHAR(10) + CHAR(13) + '*All action completed'	

				WHEN Type_ID IN (49, 57, 58, 59, 60, 61) THEN 
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN Review_Name + ' - ' 
						ELSE 'Enter/Keep On OSHA Log - ' + Review_Name END + ' - ' + Hearing_Ears_Affected 
						+ CASE WHEN Hearing_Ears_Affected IN ('Right', 'Left') THEN ' Ear' ELSE ' Ears' END
				END END AS REVIEW_STATUS
			, MRI_TEST_DT
	FROM
	(
		SELECT	IT.EMPLOYEE_ID
				, IT.REG_AGENCY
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
				, COALESCE(RB.RB_FLAG, 0) AS RB_FLAG
				, COALESCE(RB.RB_FLAG_BOTH, 0) AS RB_FLAG_BOTH
				, COALESCE(RB.RB_FLAG_LEFT, 0) AS RB_FLAG_LEFT
				, COALESCE(RB.RB_FLAG_RIGHT, 0) AS RB_FLAG_RIGHT

				, CASE -- 'STS Only - Repealed By Validation'
					WHEN ((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) 
							AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
						THEN 'STS_REP'

					-- 'STS Only - Confirmed By Validation'
					-- 'STS Only - Test Not Done By Examinetics'
					-- 'STS Only - Validation Not Conducted'
					WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
							OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT'))
						THEN 'STS'

					-- 'Recordable - Repealed By Validation'
					WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
						THEN 'REC_REP'
				
					-- 'Recordable - Confirmed By Validation'
					-- 'Recordable - Test Not Done By Examinetics'
					-- 'Recordable - Validation Not Conducted'
					WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
							OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT'))
							OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') )
						THEN 'REC'
					END AS VT_RESULT_SHORT

				, CASE --'STS Only - Repealed By Validation'
					WHEN ((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) 
							AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
						THEN 'STS Only - Repealed By Validation'

					-- 'STS Only - Confirmed By Validation'
					WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
							OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
						THEN 'STS Only - Confirmed By Validation'

					--'STS Only - Test Not Done By Examinetics'
					WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT')
						THEN 'STS Only - Test Not Done By Examinetics'

					-- 'STS Only - Validation Not Conducted'
					WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT')
						THEN 'STS Only - Validation Not Conducted'

					-- 'Recordable - Repealed By Validation'
					WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
						THEN 'Recordable - Repealed By Validation'
				
					-- 'Recordable - Confirmed By Validation'
					WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
							OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
						THEN 'Recordable - Confirmed By Validation'

					-- 'Recordable - Test Not Done By Examinetics'
					WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT') 
						THEN 'Recordable - Test Not Done By Examinetics'
	
					-- 'Recordable - Validation Not Conducted'
					WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') 
						THEN 'Recordable - Validation Not Conducted' 
					END AS VT_RESULT
			
				, CASE -- 'STS Only - Repealed By Retest'
					WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG, 0) = 0)
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND COALESCE(RB_FLAG, 0) = 0)
						THEN 'STS_REP' 

					-- 'STS Only - Confirmed By Retest'
					WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
							OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
						THEN 'STS'

					-- 'Recordable - Repealed By Retest'
					WHEN ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)) AND VT_TEST_DT IS NULL)
						THEN 'REC_REP'

					-- 'Recordable - Confirmed By Retest'
					WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
							OR (((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
							OR (((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
						THEN 'REC'

					-- 'Not Needed'
					WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
						OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
						THEN 'NA'
					END AS RT_RESULT_SHORT

				, CASE -- 'STS Only - Repealed By Retest'
					WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND COALESCE(RB_FLAG, 0) = 0)
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND COALESCE(RB_FLAG, 0) = 0)
						THEN 'STS Only - Repealed By Retest' 

					-- 'STS Only - Confirmed By Retest'
					WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
						OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
						OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0) AND VT_TEST_DT IS NULL)
						THEN 'STS Only - Confirmed By Retest'

				  -- 'Recordable - Repealed By Retest'
					WHEN ((RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							OR (((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (RT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)) AND VT_TEST_DT IS NULL)
						THEN 'Recordable - Repealed By Retest'

					-- 'Recordable - Confirmed By Retest'
					WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
							OR (((VT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (VT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
							OR (((INT_L_PR = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
						THEN 'Recordable - Confirmed By Retest'

					-- 'Not Needed'
					WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
							OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND COALESCE(RB_FLAG, 0) = 0)
						THEN 'Not Needed'
						END AS RT_RESULT

			  , F.MRI_TEST_DT
			  , RD.Last_Review_Date
          FROM #TBL_INITIAL IT
				INNER JOIN #TBL_REVIEWDATE RD ON RD.EMPLOYEE_ID = IT.EMPLOYEE_ID
				LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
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

