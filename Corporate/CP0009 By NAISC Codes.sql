DECLARE @PARM_CLIENTID	VARCHAR(25)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_FISCALYR	INT
DECLARE @PARM_GROUP		VARCHAR(20)
DECLARE @PARM_ORG9_ID	VARCHAR(12)
DECLARE @PARM_ORG9_NAME	VARCHAR(500)

SET	@PARM_CLIENTID	= '110803'
SET @PARM_START		= '1/1/2023'
SET	@PARM_STOP		= '12/31/2023'
SET @PARM_FISCALYR	= 0
SET @PARM_GROUP		= 1

SET @PARM_ORG9_ID	= '219575'
SET @PARM_ORG9_NAME	= (SELECT ORG_NAME FROM dbo.EXM_ORGINFO WHERE ORG_ID = @PARM_ORG9_ID)
--SELECT @PARM_ORG9_ID, @PARM_ORG9_NAME

-- 219575 - CT CEILINGS DIVISION (CLG)
-- 213396 - CT GYPSUM DIVISION (GYP)
-- 219564 - CT INSULATION DIVISION (INS)
-- 219569 - CT ROOFING DIVISION (RF)
-- 219574 - CT SIDING DIVISION (SD)
-- 219582 - GLASS SPECIALTIES DIVISION(GS)
-- 110067 - HPS - LIFE SCIENCES
-- 219579 - HPS - CERAMICS (CERA)
-- 216437 - HPS - MOBILITY (MOB)
-- 222695 - HPS - R AND D
-- 219578 - HPS - ABRASIVES/COMPOSITE SYSTEM

--DECLARE @PARM_ORG9_NAME	VARCHAR(500)
--SET @PARM_ORG9_NAME	= (SELECT ORG_NAME FROM dbo.EXM_ORGINFO WHERE ORG_ID = @PARM_ORG9_ID)
--SELECT @PARM_ORG9_ID, @PARM_ORG9_NAME

IF OBJECT_ID('tempdb..#TBL_ORG9_TEMP') IS NOT NULL
	DROP TABLE #TBL_ORG9_TEMP

CREATE TABLE #TBL_ORG9_TEMP
(
	ORG_ID			VARCHAR(12)
	, ORG_NAME		VARCHAR(50)
	, PARENT_ORG_ID	VARCHAR(12)
	, LEVEL			INT
	, HIERARCHY		VARCHAR(50)
)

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
	, SOURCE_TYPE	VARCHAR(20)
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
	MARKER			VARCHAR(5)
	, EMPLOYEE_ID	VARCHAR(25)
	, REG_AGENCY	VARCHAR(20)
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

IF OBJECT_ID('tempdb..#TBL_NEAR_REC') IS NOT NULL
	DROP TABLE #TBL_NEAR_REC

CREATE TABLE #TBL_NEAR_REC
(
	EMPLOYEE_ID		VARCHAR(25)
)

IF OBJECT_ID('tempdb..#TBL_NEAR_STS') IS NOT NULL
	DROP TABLE #TBL_NEAR_STS

CREATE TABLE #TBL_NEAR_STS
(
	EMPLOYEE_ID		VARCHAR(25)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	YR				INT
	, EMPLOYEE_ID	VARCHAR(25)
	, ORG2_NAME		VARCHAR(50)
	, ORG_NAME		VARCHAR(50)
	, REG_AGENCY	VARCHAR(20)
	, COUNT_TT_B	INT
	, COUNT_TT_W	INT
	, INT_SOURCE	VARCHAR(20)
	, INT_TEST_DT	DATETIME
	, INT_STATUS	VARCHAR(25)
	, INT_RESULT	INT
	, VT_SOURCE		VARCHAR(20)
	, VT_TEST_DT	DATETIME
	, VT_STATUS		VARCHAR(25)
	, VT_RESULT		INT
	, RT_SOURCE		VARCHAR(20)
	, RT_TEST_DT	DATETIME
	, RT_STATUS		VARCHAR(25)
	, RT_RESULT		INT
	, VT_RETESTED	INT
	, RT_RETESTED	INT
	, STS_AFTER		INT
	, REC_AFTER		INT
	, PENDING_RETEST	INT
	, PENDING_QUEST	INT
	, PENDING_ADDITIONAL	INT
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

--=======================================================================================================================================
--	Code in the report to create a dataset of all the facilities base on the BU criteria (hierarchy level) selected
--=======================================================================================================================================
IF @PARM_GROUP = 1
BEGIN
	INSERT INTO #TBL_ORG9
	--====================================================================================================================
	-- Use code below for all other locations with the same NAISC codes at their St Gobain's Divisions
	--====================================================================================================================
		SELECT	[Company No_] AS ORGX_ID
				, [Company Name] AS ORGX_NAME
				, No_ AS ORG_ID
				, Name AS ORG_NAME
		FROM EXM_NAVISION.dbo.Examinetics$Contact 
		WHERE Type = 2
			AND Inactive = 0 
			AND [Company No_] <> '110803' 
			AND NAISC_code IN (	SELECT DISTINCT C.NAISC_code
								FROM dbo.EXM_CustomerHierarchyTBL O
									INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = O.ORG_ID COLLATE Latin1_General_100_CI_AS
								WHERE CHARINDEX(@PARM_ORG9_ID, HIERARCHY) > 0
									AND O.ORG_NUM = 9
									AND O.INACTIVE = 0)


	--====================================================================================================================
	-- Use code below for St Gobain's Divisions
	--====================================================================================================================
		--SELECT	ORG_ID		AS ORGX_ID
		--		, ORG_NAME	AS ORGX_NAME
		--		, ORG_ID
		--		, ORG_NAME
		--FROM dbo.EXM_ORGINFO
		--WHERE ORG_ID IN (SELECT ORG_ID FROM dbo.EXM_CustomerHierarchyTBL WHERE CHARINDEX(@PARM_ORG9_ID, HIERARCHY) > 0)
		--	AND ORG_NUM = 9
		--	AND INACTIVE = 0
END
ELSE
IF @PARM_GROUP = 99
BEGIN
	INSERT INTO #TBL_ORG9
		SELECT	ORG_ID		AS ORGX_ID
				, ORG_NAME	AS ORGX_NAME
				, ORG_ID
				, ORG_NAME
		FROM dbo.EXM_ORGINFO
		WHERE COMPANY = @PARM_CLIENTID
			AND ORG_NUM = 9
			AND INACTIVE = 0
END
ELSE
BEGIN
WITH CTE
AS
(
	SELECT	C.ORG_ID
			, C.ORG_NAME
			, C.PARENT_ORG_ID
			, 1 AS LEVEL
			, CONVERT(VARCHAR(2000), C.ORG_ID) AS HIERARCHY
	FROM dbo.EXM_ORGINFO C
	WHERE C.COMPANY = @PARM_CLIENTID
		AND C.ORG_NUM = 2

	UNION ALL
	SELECT	A.ORG_ID
			, A.ORG_NAME
			, A.NAVISION_PARENT_ORG_ID AS PARENT_ORG_ID
			, CTE.LEVEL + 1 AS LEVEL
			, CONVERT(VARCHAR(2000), CTE.Hierarchy + '\' + A.ORG_ID) AS HIERARCHY
	FROM dbo.EXM_ORGINFO A
		INNER JOIN CTE ON CTE.ORG_ID = A.NAVISION_PARENT_ORG_ID
	WHERE A.ORG_NUM = 9
		AND A.ORG_ID <> A.COMPANY
		AND A.INACTIVE = 0
)

	INSERT INTO #TBL_ORG9_TEMP
		SELECT	ORG_ID
				, ORG_NAME
				, PARENT_ORG_ID
				, LEVEL
				, HIERARCHY
		FROM  CTE
		WHERE ORG_ID <> PARENT_ORG_ID

	INSERT INTO #TBL_ORG9
		SELECT	A.ORG_ID AS ORGX_ID
				, A.ORG_NAME AS ORGX_NAME
				, B.ORG_ID
				, B.ORG_NAME
		FROM #TBL_ORG9_TEMP A
			INNER JOIN #TBL_ORG9_TEMP B ON LEFT(B.HIERARCHY, (A.LEVEL * 7) - 1) = A.HIERARCHY
									AND B.LEVEL = (SELECT MAX(LEVEL) FROM #TBL_ORG9_TEMP)
		WHERE A.LEVEL = @PARM_GROUP
END
SELECT * FROM #TBL_ORG9 order by ORG_NAME

--select * from dbo.hearing where ORG9_ID in ('280459', '239804')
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
			, SOURCE_TYPE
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
				, SOURCE_TYPE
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
						, B.Source_Type	AS SOURCE_TYPE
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
						INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
													AND	EH.TEST_DATE = H.TEST_DATE
													AND EH.TEST_TIME = H.TEST_TIME
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
											--AND B.Historical = 0
						INNER JOIN dbo.ORGINFO O2 ON O2.ORG_INFO_ID = H.ORG2_ID
						INNER JOIN dbo.EXM_ORGINFO EX_O2 ON EX_O2.ORG_ID = H.ORG2_ID
						INNER JOIN #TBL_ORG9 T
						INNER JOIN dbo.ORGINFO O9 ON O9.ORG_INFO_ID = T.ORG_ID
							INNER JOIN dbo.EXM_ORGINFO EX_O9 ON EX_O9.ORG_ID = T.ORG_ID
								ON T.ORG_ID = H.ORG9_ID
					WHERE --H.ORG2_ID = @PARM_CLIENTID
						H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
						AND H.TEST_TYPE NOT IN ('X')
			) T
					LEFT OUTER JOIN dbo.EXM_Options EO ON EO.option_id = T.ORG_STATE
													AND EO.option_type = 'HEAR_SCHED_BENFT_AMT'
				WHERE ROWNO = 1
		) X

--select * from #TBL_TOTAL_PARTICIPATES where EMPLOYEE_ID	= '15293972'
--=============================================================================================================================================================================================
-- #TBL_INITIAL
--=============================================================================================================================================================================================
INSERT INTO #TBL_INITIAL
	SELECT	NULL AS MARKER
			, EMPLOYEE_ID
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
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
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
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
									AND B.Historical = 0
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE -- H.ORG2_ID = @PARM_CLIENTID
			H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9)
			AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1)
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			AND TEST_TYPE IN ('B','P','A','H','T','O','R')
	) T
	WHERE ROWNO = 1

--	SELECT * FROM #TBL_INITIAL WHERE employee_id = @PARM_INTERNALID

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
		INNER JOIN dbo.EXM_Hearing EXM ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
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
		AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PARM_START))
		AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND H.TEST_TYPE IN ('B','P','A','H','T','O')

DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

INSERT INTO #TBL_INITIAL
	SELECT	NULL AS MARKER
			, EMPLOYEE_ID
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

--	Ticket 64392 
--	If any TEST_TYPE = 'R' in #TBL_INITIAL, then look foreward to find the next annual test date to insert into #TBL_INITIAL.
--	In the case there is another SHIFT in future testing within that date range 
--	This may cause multiple line entries for the individual.
INSERT INTO #TBL_INITIAL
	SELECT	NULL AS MARKER
			, EMPLOYEE_ID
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
-- Create Near STS Table
--=============================================================================================================================================================================================
INSERT INTO #TBL_NEAR_STS
	SELECT	EMPLOYEE_ID
	FROM
	(
		SELECT	H.EMPLOYEE_ID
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
	FROM
	(
		SELECT	H.EMPLOYEE_ID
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
		AND ((Left_Mid_Range_Avg >= 25 AND ROUND(Left_10dB_Change_Age_Corr, 2) >= 7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
			OR (Right_Mid_Range_Avg >= 25 and ROUND(Right_10dB_Change_Age_Corr, 2) >= 7 AND ROUND(Right_10dB_Change_Age_Corr ,2) < 10))

--	SELECT * FROM #TBL_NEAR_REC
--=============================================================================================================================================================================================
--SELECT * FROM #TBL_FINAL WHERE YR = 2015 AND RETESTED = 1 ORDER BY CONVERT(INT, EMPLOYEE_ID)
--SELECT * FROM #TBL_RETEST WHERE EMPLOYEE_ID = '15253637'

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT YR
			, EMPLOYEE_ID
			, ORG2_NAME
			, ORG_NAME
			, REG_AGENCY
			, COUNT_TT_B
			, COUNT_TT_W
			, INT_SOURCE
			, INT_TEST_DT
			, INT_STATUS
			, INT_RESULT
			
			, VT_SOURCE
			, VT_TEST_DT
			, VT_STATUS
			, CASE	WHEN VT_STATUS IN ('STS_REP', 'REC_REP', 'NA') THEN 0
					WHEN VT_STATUS IN ('STS', 'REC') THEN 1 END AS VT_RESULT

			, RETEST_SOURCE
			, RT_TEST_DT
			, RT_STATUS
			, CASE	WHEN RT_STATUS IN ('STS_REP', 'REC_REP', 'NA') THEN 0
					WHEN RT_STATUS IN ('STS', 'REC') OR (VT_STATUS = 'STS' AND RT_TEST_DT IS NULL) THEN 1 END AS RT_RESULT

			, VT_RETESTED
			, RT_RETESTED

			, CASE WHEN (RT_STATUS = 'STS' 
					OR (VT_STATUS = 'STS' AND RT_TEST_DT IS NULL)
					OR (INT_STATUS = 'STS' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) THEN 1 ELSE 0 END AS STS_AFTER

			, CASE WHEN (RT_STATUS = 'REC' 
					OR (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL)
					OR (INT_STATUS = 'REC' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) 
					-- Comment out so all REC's are include in the count.  Do not evaluate based on a WRE
					/*AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47)*/ THEN 1 ELSE 0 END AS REC_AFTER

			, CASE WHEN ((VT_STATUS = 'REC' AND RT_TEST_DT IS NULL) 
						OR (INT_STATUS = 'REC' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49, 57, 58, 59, 60, 61) THEN 1 ELSE 0 END AS PENDING_RETEST

			, CASE WHEN (RT_STATUS = 'REC' AND RT_TEST_DT IS NOT NULL) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49, 57, 58, 59, 60, 61) AND QUEST_DATE IS NULL THEN 1 ELSE 0 END AS PENDING_QUEST

			, CASE WHEN (RT_STATUS = 'REC' 
						OR (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL) 
						OR (INT_STATUS = 'REC' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)) 
						AND COALESCE(MRI_TYPE_ID, 0) IN (49, 57, 58, 59, 60, 61) THEN 1 ELSE 0 END AS PENDING_ADDITIONAL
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
		SELECT	P.YR
				, P.EMPLOYEE_ID
				, P.ORG2_NAME
				, P.ORG_NAME
				, P.REG_AGENCY
				, CASE WHEN P.TEST_TYPE = 'B' THEN 1 ELSE 0 END AS COUNT_TT_B		-- baseline (original)
				, CASE WHEN P.TEST_TYPE = 'W' THEN 1 ELSE 0 END AS COUNT_TT_W		-- Wellness (Exclude from Calculations)

				, COALESCE(IT.INT_SOURCE, P.SOURCE_TYPE) AS INT_SOURCE
				, IT.INT_TEST_DT
				, CASE WHEN ((IT.INT_L_STS = 1 OR IT.INT_R_STS = 1) AND (IT.INT_L_PR = 0 AND IT.INT_R_PR = 0)) THEN 'STS'
						WHEN (IT.INT_L_PR = 1 OR IT.INT_R_PR = 1) THEN 'REC' ELSE 'NA' END AS INT_STATUS
				, CASE	WHEN (IT.INT_L_STS = 1 OR IT.INT_R_STS = 1) THEN 1 ELSE 0 END AS INT_RESULT

				, CASE WHEN VT.VT_TEST_DT IS NOT NULL THEN VT.VT_SOURCE ELSE IT.INT_SOURCE END AS VT_SOURCE
				, VT.VT_TEST_DT
				--=====================================================================================================================
				-- Validation Testing Results
				--=====================================================================================================================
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
					END AS VT_STATUS
				
				--=====================================================================================================================
				-- Retest Testing Results
				--=====================================================================================================================
				, CASE WHEN VT.VT_TEST_DT IS NOT NULL OR  RT.RT_TEST_DT IS NOT NULL THEN COALESCE(RT.RT_SOURCE, VT.VT_SOURCE) END AS RETEST_SOURCE
				, RT.RT_TEST_DT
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
					END AS RT_STATUS

				, CASE WHEN VT.VT_TEST_DT IS NOT NULL THEN 1 ELSE 0 END AS VT_RETESTED
				, CASE WHEN RT.RT_TEST_DT IS NOT NULL THEN 1 ELSE 0 END AS RT_RETESTED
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
				, EVAL.QUEST_DATE
		FROM #TBL_TOTAL_PARTICIPATES P
			LEFT OUTER JOIN #TBL_INITIAL IT ON IT.EMPLOYEE_ID = P.EMPLOYEE_ID
			LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID
							AND VT.INT_TEST_DT = IT.INT_TEST_DT
			LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID 
							AND RT.INT_TEST_DT = IT.INT_TEST_DT
			LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
							AND F.INT_TEST_DT = IT.INT_TEST_DT
			LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
			LEFT OUTER JOIN #TBL_NEAR_REC R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID
			LEFT OUTER JOIN #TBL_NEAR_STS S ON S.EMPLOYEE_ID = P.EMPLOYEE_ID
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

--SELECT * FROM EXM_NAVISION.dbo.Examinetics$NAICS_Codes WHERE CODE LIKE '325199%'


SELECT  YR
		,  2 AS GROUPBY
		, ORG_ID
		, ORG_NAME
		, EMPLOYEES_TESTED_CT
		, COUNT_TT_B
		, COUNT_TT_W

		, SOURCE
		, INT_STS
		, VT_STS
		, VT_STS_REP
		, RT_STS
		, RT_STS_REP
		

		--, VT_RETESTED_STS
		--, RT_RETESTED_STS
		--, STS_AFTER

		, INT_REC
		--, VT_RETESTED_REC
		, VT_REC
		, VT_REC_REP
		--, RT_RETESTED_REC
		, RT_REC
		, RT_REC_REP
		, REC_AFTER
		, REC_CT
		, NOT_REC_CT

		, PENDING_WRE
		, PENDING_RETEST
		, PENDING_QUEST
		, PENDING_ADDITIONAL

		, STS_TO_REC
		, REC_TO_STS

		, NEAR_STS
		, NEAR_REC

		, NORMAL_CT
		, MILD_CT
		, MODERATE_CT
		, SEVERE_CT
		, PROFOUND_CT
		, LIABILTY
FROM
(
	SELECT	YR
			, @PARM_ORG9_ID AS ORG_ID
			, @PARM_ORG9_NAME AS ORG_NAME
			, REG_AGENCY			AS SOURCE
			, COUNT(DISTINCT EMPLOYEE_ID)	AS EMPLOYEES_TESTED_CT
			, SUM(COUNT_TT_B)			AS COUNT_TT_B
			, SUM(COUNT_TT_W)		AS COUNT_TT_W
			, SUM(CASE WHEN INT_STATUS IN ('STS', 'REC')	THEN INT_RESULT ELSE 0 END)	AS INT_STS
			, SUM(CASE WHEN VT_STATUS IN ('STS', 'REC')		THEN VT_RESULT ELSE 0 END)	AS VT_STS
			, SUM(CASE WHEN VT_STATUS IN ('STS_REP', 'REC_REP')	THEN 1 ELSE 0 END) AS VT_STS_REP
			, SUM(CASE WHEN RT_STATUS IN ('STS', 'REC') OR (VT_STATUS IN ('STS', 'REC') AND RT_TEST_DT IS NULL)	THEN COALESCE(RT_RESULT, 1) ELSE 0 END) AS RT_STS -- 15
			, SUM(CASE WHEN RT_STATUS IN ('STS_REP', 'REC_REP')	THEN 1 ELSE 0 END) AS RT_STS_REP

			--, SUM(CASE WHEN INT_STATUS = 'STS'		THEN VT_RETESTED ELSE 0 END)	AS VT_RETESTED_STS
			--, SUM(CASE WHEN VT_STATUS = 'STS' OR (INT_STATUS = 'STS' AND VT_RETESTED = 0)	THEN RT_RETESTED ELSE 0 END)	AS RT_RETESTED_STS
			--, SUM(STS_AFTER)													AS STS_AFTER
			--, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE (SUM(CASE WHEN INT_STATUS = 'STS' THEN STS_AFTER ELSE 0 END) * 1.0) / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_STS_AFTER

			, SUM(CASE WHEN INT_STATUS = 'REC'		THEN INT_RESULT ELSE 0 END)	AS INT_REC
			, SUM(CASE WHEN VT_STATUS = 'REC'		THEN VT_RESULT ELSE 0 END)	AS VT_REC
			, SUM(CASE WHEN VT_STATUS = 'REC_REP'	THEN 1 ELSE 0 END)			AS VT_REC_REP
			--, SUM(CASE WHEN VT_STATUS = 'REC' OR (INT_STATUS = 'REC' AND VT_RETESTED = 0)	THEN RT_RETESTED ELSE 0 END)	AS RT_RETESTED_REC
			, SUM(CASE WHEN RT_STATUS = 'REC' OR (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL)	OR (INT_STATUS = 'REC' AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL) THEN RT_RESULT ELSE 0 END) AS RT_REC
			, SUM(CASE WHEN RT_STATUS = 'REC_REP'	THEN 1 ELSE 0 END)			AS RT_REC_REP

			, SUM(REC_AFTER)	AS REC_AFTER
			, SUM(CASE WHEN (RT_STATUS = 'REC' AND RT_TEST_DT IS NOT NULL) AND COALESCE(MRI_TYPE_ID, 0) NOT IN (0, 32, 34, 39, 47, 49, 57, 58, 59, 60, 61) THEN 1 ELSE 0 END) AS REC_CT
			, SUM(CASE WHEN REC_AFTER = 1 AND COALESCE(MRI_TYPE_ID, 0) IN (32, 34, 39, 47) THEN 1 ELSE 0 END) AS NOT_REC_CT


			, SUM(CASE WHEN PENDING_RETEST + PENDING_QUEST + PENDING_ADDITIONAL > 0 THEN 1 ELSE 0 END) AS PENDING_WRE
			, SUM(PENDING_RETEST)	AS PENDING_RETEST
			, SUM(PENDING_QUEST)	AS PENDING_QUEST
			, SUM(PENDING_ADDITIONAL)	AS PENDING_ADDITIONAL

--			, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE (SUM(CASE WHEN INT_STATUS = 'REC' THEN WRE_AFTER ELSE 0 END) * 1.0) / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_REC_AFTER

			, SUM(CASE WHEN INT_STATUS = 'STS' AND RT_STATUS = 'REC' THEN 1 ELSE 0 END)		AS STS_TO_REC
			, SUM(CASE WHEN INT_STATUS = 'REC' AND RT_STATUS = 'STS' THEN 1 ELSE 0 END)		AS REC_TO_STS

			, SUM(NEAR_STS)				AS NEAR_STS
			--, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE SUM(NEAR_STS) * 1.0 / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_NEAR_STS
			, SUM(NEAR_REC)				AS NEAR_REC
			--, CASE	WHEN (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) = 0 THEN 0 ELSE SUM(NEAR_REC) * 1.0 / (COUNT(DISTINCT EMPLOYEE_ID) - SUM(COUNT_TT_B)) END AS PCT_NEAR_REC
			, SUM(NORMAL) + SUM(SLIGHT)	AS NORMAL_CT
			--, ROUND(((SUM(NORMAL) + SUM(SLIGHT)) * 1.0) / COUNT(DISTINCT EMPLOYEE_ID), 4)	AS NORMAL
			, SUM(MILD)					AS MILD_CT
			--, ROUND((SUM(MILD)	* 1.0)	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS MILD
			, SUM(MODERATE)				AS MODERATE_CT
			--, ROUND((SUM(MODERATE)* 1.0) 	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS MODERATE
			, SUM(SEVERE)				AS SEVERE_CT
			--, ROUND((SUM(SEVERE)	* 1.0)	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS SEVERE
			, SUM(PROFOUND)				AS PROFOUND_CT
			--, ROUND((SUM(PROFOUND)* 1.0) 	/ COUNT(DISTINCT EMPLOYEE_ID), 4)				AS PROFOUND
			--, ((SUM(MILD) + SUM(MODERATE) + SUM(SEVERE) + SUM(PROFOUND)) * 1.0) / COUNT(DISTINCT EMPLOYEE_ID) AS HEARING_LOSS_PCT
			, SUM(LIABILTY)				AS LIABILTY
	FROM #TBL_FINAL
	GROUP BY YR
			--, ORG2_NAME
			--, ORG_NAME
			, REG_AGENCY
) Z