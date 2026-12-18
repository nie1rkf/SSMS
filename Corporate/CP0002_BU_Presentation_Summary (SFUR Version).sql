
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(8000)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_GROUP		VARCHAR(20)
DECLARE @PARM_FISCALYR		INT

SET @PARM_CLIENTID		= '100813'
SET @PARM_START			= '1/1/2017'
SET @PARM_STOP			= '12/31/2017'
SET @PARM_GROUP			= 2	-- 2=BU Level 2; 3=BU Level 3; 99=Facility
SET @PARM_FISCALYR		= 2	-- 1=Yes; 2=No

IF OBJECT_ID('tempdb..#TBL_ORG9') IS NOT NULL
	DROP TABLE #TBL_ORG9

CREATE TABLE #TBL_ORG9
(
	ORGX_ID		VARCHAR(12)
	, ORGX_NAME	VARCHAR(50)
	, ORG_ID	VARCHAR(12)
	, ORG_NAME	VARCHAR(50)
)

IF OBJECT_ID('tempdb..#TBL_TOTAL_PARTICIPATES') IS NOT NULL
	DROP TABLE #TBL_TOTAL_PARTICIPATES

CREATE TABLE #TBL_TOTAL_PARTICIPATES	
(
	EMPLOYEE_ID		VARCHAR(25)
	, ORG2_ID		VARCHAR(12)
	, ORG2_NAME		VARCHAR(50)
	, ORG_ID		VARCHAR(12)
	, ORG_NAME		VARCHAR(50)
	, REG_AGENCY	VARCHAR(20)
	, ORG_STATE		VARCHAR(10)
	, YR			INT
	, TEST_DATE		DATETIME
	, TEST_DATETIME	DATETIME
	, TEST_TYPE		VARCHAR(10)
	, NORMAL		INT
	, SLIGHT		INT
	, MILD			INT
	, MODERATE		INT
	, SEVERE		INT
	, PROFOUND		INT
	, LIABILTY		DEC(14,2)
)

IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
    DROP TABLE #TBL_INITIAL

CREATE TABLE #TBL_INITIAL
(
	EMPLOYEE_ID	VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
	, YR			INT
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

IF OBJECT_ID('tempdb..#TBL_VAL') IS NOT NULL
    DROP TABLE #TBL_VAL

CREATE TABLE #TBL_VAL
(
	EMPLOYEE_ID		VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
	, YR			INT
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
	, YR			INT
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
	, YR					INT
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

IF OBJECT_ID('tempdb..#TBL_RB_FLAG') IS NOT NULL
    DROP TABLE #TBL_RB_FLAG

CREATE TABLE #TBL_RB_FLAG
(
	EMPLOYEE_ID		VARCHAR(25)
	, YR			INT
	, RB_FLAG		INT
	, RB_FLAG_BOTH	INT
	, RB_FLAG_LEFT	INT
	, RB_FLAG_RIGHT	INT
)

IF OBJECT_ID('tempdb..#TBL_NEAR_REC') IS NOT NULL
	DROP TABLE #TBL_NEAR_REC

CREATE TABLE #TBL_NEAR_REC
(
	EMPLOYEE_ID		VARCHAR(25)
	, YR			INT
)

IF OBJECT_ID('tempdb..#TBL_NEAR_STS') IS NOT NULL
	DROP TABLE #TBL_NEAR_STS

CREATE TABLE #TBL_NEAR_STS
(
	EMPLOYEE_ID		VARCHAR(25)
	, YR			INT
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID		VARCHAR(25)
	, ORG2_NAME		VARCHAR(50)
	, ORG_NAME		VARCHAR(50)
	, YR			INT
	, INT_SOURCE	VARCHAR(20)
	, RETEST_SOURCE	VARCHAR(20)
	, COUNT_TT_B	INT
	, INT_STATUS	VARCHAR(25)
	, INT_RESULT	INT
	, VT_STATUS		VARCHAR(25)
	, VT_RESULT		INT
	, RT_STATUS		VARCHAR(25)
	, RT_RESULT		INT
	, RETESTED		INT
	, STS_AFTER		INT
	, REC_AFTER		INT
	, MRI_TYPE_ID	INT
	, NEAR_STS		INT
	, NEAR_REC		INT
	, NORMAL		INT
	, SLIGHT		INT
	, MILD			INT
	, MODERATE		INT
	, SEVERE		INT
	, PROFOUND		INT
	, LIABILTY		DEC(14,2)
)

--  Get ORG9ID's based off the selection of Divisions and Facilities
IF  @PARM_GROUP = 1
BEGIN
	INSERT INTO #TBL_ORG9
		SELECT	COMPANY	AS ORGX_ID
				, COMPANY_NAME	AS ORGX_NAME
				, ORG_ID	AS ORG_ID
				, ORG_NAME	AS ORG_NAME
		FROM dbo.EXM_ORGINFO
		WHERE COMPANY = @PARM_CLIENTID
			--AND INACTIVE = 0
END
ELSE
IF  @PARM_GROUP = 99
BEGIN
	INSERT INTO #TBL_ORG9
		SELECT	ORG_ID	AS ORGX_ID
				, ORG_NAME	AS ORGX_NAME
				, ORG_ID	AS ORG_ID
				, ORG_NAME	AS ORG_NAME
		FROM dbo.EXM_ORGINFO
		WHERE COMPANY = @PARM_CLIENTID
			--AND INACTIVE = 0
END
ELSE
BEGIN
	;WITH CTE
	AS
	(
		SELECT	T.ORGX_ID
				, T.ORGX_NAME
				, O1.ORG_ID
				, O1.ORG_NAME
		FROM dbo.EXM_ORGINFO O1
			INNER JOIN 
				(
					SELECT	X.ORGX_ID
							, O.ORG_NAME AS ORGX_NAME
					FROM dbo.EXM_ORGINFO O
						INNER JOIN
							(
								SELECT	DISTINCT NAVISION_PARENT_ORG_ID	AS ORGX_ID
								FROM dbo.EXM_ORGINFO
								WHERE NAVISION_PARENT_ORG_ID IN ('263127', '244441', '140007', '214983', '140000', '140001', '140010', '245393', '140011', '223832', '140002', '140005') --(@PARM_FACILITYID) --
							) X ON X.ORGX_ID = O.ORG_ID
					WHERE O.INACTIVE = 0
				)  T ON T.ORGX_ID = O1.NAVISION_PARENT_ORG_ID
		WHERE O1.INACTIVE = 0

		UNION ALL
		SELECT	C.ORGX_ID
				, C.ORGX_NAME
				, O.ORG_ID
				, O.ORG_NAME
		FROM CTE C
			INNER JOIN dbo.EXM_ORGINFO O ON O.NAVISION_PARENT_ORG_ID = C.ORG_ID
										AND O.INACTIVE = 0
	)

	INSERT INTO #TBL_ORG9
		SELECT	DISTINCT ORGX_ID
				, ORGX_NAME
				, ORG_ID
				, ORG_NAME
		FROM CTE

		UNION
		SELECT	DISTINCT ORG_ID AS ORGX_ID
				, ORG_NAME AS ORGX_NAME
				, ORG_ID
				, ORG_NAME
		FROM dbo.EXM_ORGINFO
		WHERE ORG_ID IN ('263127', '244441', '140007', '214983', '140000', '140001', '140010', '245393', '140011', '223832', '140002', '140005') --(@PARM_FACILITYID) --
			AND INACTIVE = 0
END

 --	SELECT * FROM #TBL_ORG9 where orgx_id = '263127'

--=============================================================================================================================================================================================
-- #TBL_TOTAL_PARTICIPATES
--=============================================================================================================================================================================================
INSERT INTO #TBL_TOTAL_PARTICIPATES
	SELECT	EMPLOYEE_ID
			, ORG2_ID
			, ORG2_NAME
			, ORG_ID
			, ORG_NAME
			, REG_AGENCY
			, ORG_STATE
			, YR
			, TEST_DATE
			, TEST_DATETIME
			, TEST_TYPE
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE	THEN LEFT_HIGH_LOSS_RATE	ELSE	RIGHT_HIGH_LOSS_RATE	END) = 0	THEN 1 ELSE 0 END AS NORMAL
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE	THEN LEFT_HIGH_LOSS_RATE	ELSE	RIGHT_HIGH_LOSS_RATE	END) = 10	THEN 1 ELSE 0 END AS SLIGHT
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE	THEN LEFT_HIGH_LOSS_RATE	ELSE	RIGHT_HIGH_LOSS_RATE	END) = 20	THEN 1 ELSE 0 END AS MILD
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE	THEN LEFT_HIGH_LOSS_RATE	ELSE	RIGHT_HIGH_LOSS_RATE	END) = 30	THEN 1 ELSE 0 END AS MODERATE
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE	THEN LEFT_HIGH_LOSS_RATE	ELSE	RIGHT_HIGH_LOSS_RATE	END) = 40	THEN 1 ELSE 0 END AS SEVERE
			, CASE WHEN (CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE	THEN LEFT_HIGH_LOSS_RATE	ELSE	RIGHT_HIGH_LOSS_RATE	END) = 50	THEN 1 ELSE 0 END AS PROFOUND
			, LIABILTY
	FROM
	(
		SELECT	EMPLOYEE_ID
				, ORG2_ID
				, ORG2_NAME
				, ORG_ID
				, ORG_NAME
				, REG_AGENCY
				, ORG_STATE
				, YR
				, TEST_DATE
				, TEST_DATETIME
				, TEST_TYPE
				, CASE WHEN LEFT_HIGH_LOSS < 27 AND (COALESCE(LEFT_3KHZ, 0) >= 40 OR COALESCE(LEFT_4KHZ, 0) >= 40 OR COALESCE(LEFT_6KHZ, 0) >= 40)
												THEN 10
					WHEN LEFT_HIGH_LOSS < 27	THEN 0
					WHEN LEFT_HIGH_LOSS < 41	THEN 20
					WHEN LEFT_HIGH_LOSS < 71	THEN 30
					WHEN LEFT_HIGH_LOSS <= 90	THEN 40
												ELSE 50	END AS LEFT_HIGH_LOSS_RATE
				, CASE WHEN RIGHT_HIGH_LOSS < 27 AND (COALESCE(RIGHT_3KHZ, 0) >= 40 OR COALESCE(RIGHT_4KHZ, 0) >= 40 OR COALESCE(RIGHT_6KHZ, 0) >= 40)
												THEN 10
					WHEN RIGHT_HIGH_LOSS < 27	THEN 0
					WHEN RIGHT_HIGH_LOSS < 41	THEN 20
					WHEN RIGHT_HIGH_LOSS < 71	THEN 30
					WHEN RIGHT_HIGH_LOSS <= 90	THEN 40
												ELSE 50	END AS RIGHT_HIGH_LOSS_RATE
				, COALESCE(ROUND((Binaural_Impairment / 100) * CONVERT(DEC(14, 2), EO.DESCRIPTION), 0), 0) AS LIABILTY
		FROM
		(
			SELECT	DISTINCT H.EMPLOYEE_ID
					, H.ORG2_ID
					, O2.ORG_NAME	AS ORG2_NAME
					, T.ORGX_ID		AS ORG_ID
					, T.ORGX_NAME	AS ORG_NAME
					, COALESCE(EX_O9.REGULATORY_AGENCY, EX_O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, COALESCE(O9.STATE_PROV, O2.STATE_PROV) AS  ORG_STATE
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID, CASE WHEN @PARM_FISCALYR = 1 
																			AND H.TEST_DATE BETWEEN CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), MONTH(@PARM_START), DAY(@PARM_START))) AND CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), 12, 31))
																			THEN YEAR(H.TEST_DATE + H.TEST_TIME) + 1 
																			ELSE YEAR(H.TEST_DATE + H.TEST_TIME)  END ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, CASE WHEN @PARM_FISCALYR = 1 
							AND H.TEST_DATE BETWEEN CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), MONTH(@PARM_START), DAY(@PARM_START))) AND CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), 12, 31))
							THEN YEAR(H.TEST_DATE + H.TEST_TIME) + 1 
							ELSE YEAR(H.TEST_DATE + H.TEST_TIME)  END AS YR
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
					, H.TEST_TYPE
					, H.LEFT_3KHZ
					, H.LEFT_4KHZ
					, H.LEFT_6KHZ
					, H.RIGHT_3KHZ
					, H.RIGHT_4KHZ
					, H.RIGHT_6KHZ
					, (COALESCE(H.LEFT_500HZ, 0) + COALESCE(H.LEFT_1KHZ, 0) + COALESCE(H.LEFT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0))/4 AS LEFT_LOW_LOSS
					, (COALESCE(H.RIGHT_500HZ, 0) + COALESCE(H.RIGHT_1KHZ, 0) + COALESCE(H.RIGHT_2KHZ, 0) + COALESCE(H.RIGHT_3KHZ, 0))/4 AS RIGHT_LOW_LOSS
					, (COALESCE(H.LEFT_3KHZ, 0) + COALESCE(H.LEFT_4KHZ, 0) + COALESCE(H.LEFT_6KHZ, 0))/3 AS LEFT_HIGH_LOSS
					, (COALESCE(H.RIGHT_3KHZ, 0) + COALESCE(H.RIGHT_4KHZ, 0) + COALESCE(H.RIGHT_6KHZ, 0))/3 AS RIGHT_HIGH_LOSS
					, EH.Binaural_Impairment
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.ORGINFO O2 ON O2.ORG_INFO_ID = H.ORG2_ID
				INNER JOIN dbo.EXM_ORGINFO EX_O2 ON EX_O2.ORG_ID = H.ORG2_ID
				INNER JOIN #TBL_ORG9 T 
					INNER JOIN dbo.ORGINFO O9 ON O9.ORG_INFO_ID = T.ORG_ID
					INNER JOIN dbo.EXM_ORGINFO EX_O9 ON EX_O9.ORG_ID = T.ORG_ID
						ON T.ORG_ID = H.ORG9_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
				AND H.TEST_TYPE NOT IN ('X')
		) T
			LEFT OUTER JOIN dbo.EXM_Options EO ON EO.option_id = T.ORG_STATE
												AND EO.option_type = 'HEAR_SCHED_BENFT_AMT'
		WHERE ROWNO = 1
	) X

--	select * from  #TBL_TOTAL_PARTICIPATES where org_id = '263127'
--=============================================================================================================================================================================================
-- #TBL_INITIAL
--=============================================================================================================================================================================================
INSERT INTO #TBL_INITIAL 
	SELECT	EMPLOYEE_ID
			, REG_AGENCY
			, YR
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
				, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY


				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID, CASE WHEN @PARM_FISCALYR = 1 
																		AND H.TEST_DATE BETWEEN CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), MONTH(@PARM_START), DAY(@PARM_START))) AND CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), 12, 31))
																		THEN YEAR(H.TEST_DATE + H.TEST_TIME) + 1 
																		ELSE YEAR(H.TEST_DATE + H.TEST_TIME)  END ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
				, CASE WHEN @PARM_FISCALYR = 1 
						AND H.TEST_DATE BETWEEN CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), MONTH(@PARM_START), DAY(@PARM_START))) AND CONVERT(DATETIME, DATEFROMPARTS(YEAR(H.TEST_DATE), 12, 31))
						THEN YEAR(H.TEST_DATE + H.TEST_TIME) + 1 
						ELSE YEAR(H.TEST_DATE + H.TEST_TIME)  END AS YR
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
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
									AND B.Historical = 0
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			INNER JOIN #TBL_ORG9 T 
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG_ID
					ON T.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = @PARM_CLIENTID
			AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND (EH.Left_STS = 1 OR EH.Right_STS = 1)
			AND H.TEST_TYPE IN ('B','P','A','H','T','O')
	) T
	WHERE ROWNO = 1

--	SELECT * FROM #TBL_INITIAL 

--=============================================================================================================================================================================================
-- Get Validation test after the initial test
-- Validation Test are only counted if within 24 hrs of the Initial Test
--=============================================================================================================================================================================================
INSERT INTO #TBL_VAL
	SELECT	EMPLOYEE_ID
			, REG_AGENCY
			, YR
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
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID, YEAR(H.TEST_DATE) ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.YR								AS YR
				, I.INT_TEST_DT						AS INT_TEST_DT
				, H.TEST_DATE + H.TEST_TIME			AS VT_TEST_DT
				, H.TEST_TYPE						AS VT_TEST_TYPE
				, EH.Left_STS						AS VT_L_STS
				, EH.Right_STS						AS VT_R_STS
				, EH.Left_PR						AS VT_L_PR
				, EH.Right_PR						AS VT_R_PR
				, B.Source_Type						AS VT_SOURCE
				, EH.Left_10dB_Baseline				AS L_10dB
				, EH.Left_10dB_Baseline_Age_Corr	AS L_10dB_Age
				, EH.Left_25dB_Baseline				AS L_25dB
				, EH.Left_25dB_Baseline_Age_Corr	AS L_25dB_Age
				, EH.Right_10dB_Baseline			AS R_10dB
				, EH.Right_10dB_Baseline_Age_Corr	AS R_10dB_Age
				, EH.Right_25dB_Baseline			AS R_25dB
				, EH.Right_25dB_Baseline_Age_Corr	AS R_25dB_Age
				, EH.Age_Correction_Applied			AS Age_Corr
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_TYPE IN ('V')
			AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(DAY, 1, I.INT_TEST_DT)
	) T
	WHERE ROWNO = 1

--	SELECT * FROM #TBL_VAL

--=============================================================================================================================================================================================
-- Get Retest between the Validation or INITIAL test and @PARM_STOP, even if the TEST_TYPE <> 'R'
-- Always look at the last test in the date range (other than B or X) 
--=============================================================================================================================================================================================
INSERT INTO #TBL_RETEST
	SELECT	EMPLOYEE_ID
			, YR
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
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID, YEAR(H.TEST_DATE) ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.YR
				, I.INT_TEST_DT
				, V.VT_TEST_DT
				, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
				, H.TEST_TYPE				AS RT_TEST_TYPE
				, EH.Left_STS				AS RT_L_STS
				, EH.Right_STS				AS RT_R_STS
				, EH.Left_PR				AS RT_L_PR
				, EH.Right_PR				AS RT_R_PR
				, B.Source_Type				AS RT_SOURCE
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
			LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = I.EMPLOYEE_ID
									AND V.INT_TEST_DT = I.INT_TEST_DT
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND I.YR = YEAR(H.TEST_DATE)
			AND H.TEST_TYPE NOT IN ('B', 'X')
	) T
	WHERE T.ROWNO = 1

--=============================================================================================================================================================================================
-- If there is no other test in the date range after the initial and/or validation test, get the Retest after the Validation test, 
-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
--=============================================================================================================================================================================================
INSERT INTO #TBL_RETEST
	SELECT	EMPLOYEE_ID
			, YR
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
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID, YEAR(H.TEST_DATE) ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, I.YR
				, I.INT_TEST_DT
				, I.INT_RB_FLAG
				, V.VT_RB_FLAG
				, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
				, H.TEST_TYPE	AS RT_TEST_TYPE
				, EH.Left_STS	AS RT_L_STS
				, EH.Right_STS	AS RT_R_STS
				, EH.Left_PR	AS RT_L_PR
				, EH.Right_PR	AS RT_R_PR
				, B.Source_Type	AS RT_SOURCE
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, YR
							, INT_TEST_DT
							, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
									OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
								THEN 1 END AS INT_RB_FLAG
					FROM #TBL_INITIAL
				) I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID	
			LEFT OUTER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, INT_TEST_DT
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
					AND V.INT_TEST_DT = I.INT_TEST_DT
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND H.TEST_DATE + H.TEST_TIME <= DATEADD(MONTH, 13, COALESCE(V.VT_TEST_DT, I.INT_TEST_DT))
			AND H.TEST_TYPE <> 'X'
			AND ((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_TEST_DT IS NULL) 
				OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)
	) T
	WHERE ROWNO = 1
		AND EMPLOYEE_ID + CONVERT(VARCHAR(4), YR) NOT IN (SELECT DISTINCT EMPLOYEE_ID + CONVERT(VARCHAR(4), YR) FROM #TBL_RETEST)

--	SELECT * FROM #TBL_RETEST

--=============================================================================================================================================================================================
-- Get MAX Medical Review Findings
--=============================================================================================================================================================================================
INSERT INTO #TBL_FINDINGS
	SELECT  MR.EMPLOYEE_ID
			, RF.YR
			, RF.INT_TEST_DT
			, MAX(MR.TEST_DATE + MR.TEST_TIME) AS MRI_TEST_DT
			, MR.Type_ID
			, MR.Hearing_Ears_Affected
	FROM dbo.EXM_MedicalReviewIssues MR
		INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
		INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
		INNER JOIN
			(
				SELECT	 EMPLOYEE_ID
						, YR
						, INT_TEST_DT
						, MIN(TEST_DT) AS MIN_TEST_DT
						, MAX(TEST_DT) AS MAX_TEST_DT
				FROM
				(
					SELECT	EMPLOYEE_ID, YR, INT_TEST_DT, INT_TEST_DT AS TEST_DT
					FROM #TBL_INITIAL
					UNION ALL
					SELECT	EMPLOYEE_ID, YR, INT_TEST_DT, VT_TEST_DT AS TEST_DT
					FROM #TBL_VAL
					UNION ALL
					SELECT	EMPLOYEE_ID, YR, INT_TEST_DT, RT_TEST_DT AS TEST_DT
					FROM #TBL_RETEST
				) T
				GROUP BY EMPLOYEE_ID
						, YR
						, INT_TEST_DT
			) RF ON MR.EMPLOYEE_ID = RF.EMPLOYEE_ID
				AND MR.TEST_DATE + MR.TEST_TIME >= RF.MIN_TEST_DT
				AND MR.TEST_DATE + MR.TEST_TIME <= RF.MAX_TEST_DT
	WHERE MR.Review_Category_ID = 15
		AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53) 
		AND MF.Review_Action = 2 
		AND MF.Review_Status = 2
	GROUP BY MR.EMPLOYEE_ID
			, RF.YR
			, RF.INT_TEST_DT
			, MR.Type_ID
			, MR.Hearing_Ears_Affected

--=============================================================================================================================================================================================
-- If there are any tests where Medical Review_Type_ID IN (54, 55) on the same ear as the shift, delete tests and not show on report
-- 54 = Recordable Shift Repealed by Baseline Revision
-- 55 = Standard Threshold Shift (STS) Repealed by Baseline Revision
--=============================================================================================================================================================================================
INSERT INTO #TBL_FINDINGS_DELETE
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

DELETE 
FROM #TBL_INITIAL
WHERE EMPLOYEE_ID IN (SELECT EMPLOYEE_ID FROM #TBL_FINDINGS_DELETE)

DELETE 
FROM #TBL_VAL
WHERE EMPLOYEE_ID IN (SELECT EMPLOYEE_ID FROM #TBL_FINDINGS_DELETE)

DELETE 
FROM #TBL_RETEST
WHERE EMPLOYEE_ID IN (SELECT EMPLOYEE_ID FROM #TBL_FINDINGS_DELETE)

--	SELECT * FROM #TBL_FINDINGS

--=============================================================================================================================================================================================
-- Create a Revised Baseline table to get all the Revised Baselines for all the participants.  Used later in the main query, below.
--=============================================================================================================================================================================================
INSERT INTO #TBL_RB_FLAG
	SELECT	RB.EMPLOYEE_ID
			, RB.YR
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
				, S.YR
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
							, YR		
							, MIN(TEST_DATE_TIME) AS MIN_TEST_DATE_TIME
							, MAX(TEST_DATE_TIME) AS MAX_TEST_DATE_TIME
					FROM
					(
						SELECT	EMPLOYEE_ID
								, YR		
								, TEST_DATE AS TEST_DATE_TIME
						FROM #TBL_INITIAL
						UNION ALL 
						SELECT	EMPLOYEE_ID		
								, YR		
								, VT_TEST_DT  AS TEST_DATE_TIME
						FROM #TBL_VAL
						UNION ALL 
						SELECT	EMPLOYEE_ID		
								, YR		
								, RT_TEST_DT AS TEST_DATE_TIME
						FROM #TBL_RETEST
					) T
					GROUP BY EMPLOYEE_ID
							, YR		
				) S ON S.EMPLOYEE_ID = EH.EMPLOYEE_ID
		WHERE (EH.TEST_DATE + EH.TEST_TIME >= S.MIN_TEST_DATE_TIME
			AND EH.TEST_DATE + EH.TEST_TIME <= S.MAX_TEST_DATE_TIME)
	) RB
		INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
								AND I.YR = RB.YR
	GROUP BY RB.EMPLOYEE_ID
			, RB.YR

--	SELECT * FROM #TBL_RB_FLAG

--=============================================================================================================================================================================================
-- Create Near STS Table
--=============================================================================================================================================================================================
INSERT INTO #TBL_NEAR_STS
	SELECT	EMPLOYEE_ID
			, YR
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, YEAR(H.TEST_DATE) AS YR
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID, YEAR(H.TEST_DATE) ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, EH.Left_Mid_Range_Avg
				, EH.Left_10dB_Change_Age_Corr
				, EH.Right_Mid_Range_Avg
				, EH.Right_10dB_Change_Age_Corr
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_HEARING EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_TOTAL_PARTICIPATES T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	) T
	WHERE ROWNO = 1
		AND ((Left_Mid_Range_Avg >= 0 AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
			OR (Right_Mid_Range_Avg >= 0 and ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr ,2) < 10))

--	SELECT * FROM #TBL_NEAR_STS

--=============================================================================================================================================================================================
-- Create Near Recordables Table
--=============================================================================================================================================================================================
INSERT INTO #TBL_NEAR_REC
	SELECT	EMPLOYEE_ID
			, YR
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, YEAR(H.TEST_DATE) AS YR
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID, YEAR(H.TEST_DATE) ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, EH.Left_Mid_Range_Avg
				, EH.Left_10dB_Change_Age_Corr
				, EH.Right_Mid_Range_Avg
				, EH.Right_10dB_Change_Age_Corr
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_HEARING EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN #TBL_TOTAL_PARTICIPATES T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	) T
	WHERE ROWNO = 1
		AND ((Left_Mid_Range_Avg >= 25 AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
			OR (Right_Mid_Range_Avg >= 25 and ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr ,2) < 10))

--	SELECT * FROM #TBL_NEAR_REC

--=============================================================================================================================================================================================
INSERT INTO #TBL_FINAL
	SELECT	DISTINCT EMPLOYEE_ID
			, ORG2_NAME
			, ORG_NAME
			, YR
			, INT_SOURCE
			, RETEST_SOURCE
			, COUNT_TT_B
			, INT_STATUS
			, INT_RESULT
			, VT_STATUS
			, CASE	WHEN VT_STATUS IN ('STS_REP', 'REC_REP', 'NA') THEN 0
					WHEN VT_STATUS IN ('STS', 'REC') THEN 1 END AS VT_RESULT
			, RT_STATUS
			, CASE	WHEN RT_STATUS IN ('STS_REP', 'REC_REP', 'NA') THEN 0
					WHEN RT_STATUS IN ('STS', 'REC') THEN 1 END AS RT_RESULT
			, RETESTED
			, CASE WHEN (RT_STATUS = 'STS' 
					OR (VT_STATUS = 'STS' AND RT_TEST_DT IS NULL)
					OR (INT_STATUS = 'STS' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) THEN 1 ELSE 0 END AS STS_AFTER

			, CASE WHEN (RT_STATUS = 'REC' 
					OR (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL)
					OR (INT_STATUS = 'REC' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) 
					-- Comment out so all REC's are include in the count.  Do not evaluate based on a WRE
					/*AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47)*/ THEN 1 ELSE 0 END AS REC_AFTER
			, MRI_TYPE_ID
			, NEAR_STS
			, NEAR_REC
			, NORMAL	
			, SLIGHT	
			, MILD
			, MODERATE
			, SEVERE	
			, PROFOUND
			, LIABILTY

	FROM
	(
		SELECT	P.EMPLOYEE_ID
				, P.ORG2_NAME
				, P.ORG_NAME
				, P.YR
				, IT.INT_SOURCE
				, CASE WHEN VT.VT_TEST_DT IS NOT NULL OR  RT.RT_TEST_DT IS NOT NULL THEN COALESCE(RT.RT_SOURCE, VT.VT_SOURCE) END AS RETEST_SOURCE
				, CASE	WHEN P.TEST_TYPE = 'B' THEN 1 ELSE 0 END AS COUNT_TT_B		-- baseline (original)
				, CASE WHEN VT.VT_TEST_DT IS NOT NULL OR  RT.RT_TEST_DT IS NOT NULL THEN 1 ELSE 0 END AS RETESTED
				, CASE WHEN ((IT.INT_L_STS = 1 OR IT.INT_R_STS = 1) AND (IT.INT_L_PR = 0 AND IT.INT_R_PR = 0)) THEN 'STS'
						WHEN (IT.INT_L_PR = 1 OR IT.INT_R_PR = 1) THEN 'REC' ELSE 'NA' END AS INT_STATUS
				, CASE	WHEN (IT.INT_L_STS = 1 OR IT.INT_R_STS = 1) THEN 1 ELSE 0 END AS INT_RESULT
				--=====================================================================================================================
				-- Validation Testing Results
				--=====================================================================================================================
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

				--=====================================================================================================================
				-- Retest Testing Results
				--=====================================================================================================================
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
							OR (((VT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
							OR (((INT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
							OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL AND COALESCE(F.MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49))
						THEN 'REC' 
						ELSE 'NA' END AS RT_STATUS
				--=====================================================================================================================
				-- Done
				--=====================================================================================================================
				, CASE WHEN S.EMPLOYEE_ID IS NOT NULL THEN 1 ELSE 0 END AS NEAR_STS
				, CASE WHEN R.EMPLOYEE_ID IS NOT NULL THEN 1 ELSE 0 END AS NEAR_REC
				, P.NORMAL	
				, P.SLIGHT	
				, P.MILD		
				, P.MODERATE
				, P.SEVERE	
				, P.PROFOUND
				, P.LIABILTY
				, F.MRI_TYPE_ID
				, VT.VT_TEST_DT
				, RT.RT_TEST_DT
		FROM #TBL_TOTAL_PARTICIPATES P
			LEFT OUTER JOIN #TBL_INITIAL IT ON IT.EMPLOYEE_ID = P.EMPLOYEE_ID
											AND IT.YR = P.YR
			LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
										AND VT.INT_TEST_DT = IT.INT_TEST_DT
			LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID 
										AND RT.INT_TEST_DT = IT.INT_TEST_DT
			LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
										AND F.INT_TEST_DT = IT.INT_TEST_DT
			LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
										AND RB.YR = IT.YR
			LEFT OUTER JOIN #TBL_NEAR_REC R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID
										AND R.YR = P.YR
			LEFT OUTER JOIN #TBL_NEAR_STS S ON S.EMPLOYEE_ID = P.EMPLOYEE_ID
										AND S.YR = P.YR
	) X

--	SELECT * FROM #TBL_FINAL

SELECT	ORG2_NAME
		, ORG_NAME
		, YR
		, YR_SORT
		, EMPLOYEES_TESTED_CT
		, STS_BEFORE
		, RETESTED
		, VT_RESULT
		, RT_RESULT
		, STS_AFTER
		, PCT_STS_AFTER
		, REC_AFTER
		, PCT_REC_AFTER
		, NEAR_STS
		, PCT_NEAR_STS
		, NEAR_REC
		, PCT_NEAR_REC
		, NORMAL
		, MILD
		, MODERATE
		, SEVERE
		, PROFOUND
		, HEARING_LOSS_PCT
		, LIABILTY
FROM
(
	SELECT	ORG2_NAME
			, ORG_NAME
			, YR
			, ROW_NUMBER() OVER (ORDER BY YR)	AS YR_SORT
			, COUNT(DISTINCT EMPLOYEE_ID)		AS EMPLOYEES_TESTED_CT
			, SUM(INT_RESULT)					AS STS_BEFORE
			, SUM(RETESTED)						AS RETESTED
			, SUM(VT_RESULT)					AS VT_RESULT
			, SUM(RT_RESULT)					AS RT_RESULT
			, SUM(STS_AFTER) + SUM(REC_AFTER)	AS STS_AFTER
			, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE ((SUM(STS_AFTER) +  SUM(REC_AFTER)) * 1.0) / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_STS_AFTER
			, SUM(REC_AFTER)						AS REC_AFTER
			, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE SUM(REC_AFTER) * 1.0 / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_REC_AFTER
			, SUM(NEAR_STS)							AS NEAR_STS
			, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE SUM(NEAR_STS) * 1.0 / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_NEAR_STS
			, SUM(NEAR_REC)							AS NEAR_REC
			, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE SUM(NEAR_REC) * 1.0 / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_NEAR_REC
			, ROUND(((SUM(NORMAL) + SUM(SLIGHT)) * 1.0) / COUNT(DISTINCT EMPLOYEE_ID), 4)	AS NORMAL
			, SUM(MILD) AS MILD_CT
			, ROUND((SUM(MILD)	* 1.0)	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS MILD
			, ROUND((SUM(MODERATE)* 1.0) 	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS MODERATE
			, ROUND((SUM(SEVERE)	* 1.0)	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS SEVERE
			, ROUND((SUM(PROFOUND)* 1.0) 	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS PROFOUND
			, ((SUM(MILD) + SUM(MODERATE) + SUM(SEVERE) + SUM(PROFOUND)) * 1.0) / COUNT(DISTINCT EMPLOYEE_ID) AS HEARING_LOSS_PCT
			, SUM(LIABILTY)						AS LIABILTY
	FROM #TBL_FINAL
	GROUP BY ORG2_NAME
			, ORG_NAME
			, YR
) Z
ORDER BY YR

