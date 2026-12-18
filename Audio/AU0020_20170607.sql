DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(800)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_BATCHID		VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_HISTORICAL	BIT
DECLARE @PARM_INTERNALID	VARCHAR(10)
DECLARE @PARM_SHIFTS		INT

SET @PARM_CLIENTID		= '161113'
SET @PARM_FACILITYID	= '255316'
SET @PARM_ONE_FACILITY	= '9999'
--SET @PARM_EVENTID		= '422725'
SET @PARM_START			= '1/1/2017'
SET @PARM_STOP			= '12/31/2017'
SET @PARM_HISTORICAL	= 0
SET @PARM_SHIFTS		= 0	-- 0=All Shifts; 1=STS Only; 2=REC/STS Only

DECLARE @PAM_INTERNALID VARCHAR(25)
SET @PARM_INTERNALID = '15810132'

--================================================================================================================================================
--	4/13/2016 - When querying the initial set of employees, was originally looking for employees that had only a STS in their testing
--	Per Cassie, a MSHA employee could have a Recordable but not an STS, not necessarily if you had a recordable (a 25dB loss) you must automatically be a STS as well.
--  Also COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY for the code incase a Client is OSHA and a Facility is MSHA.
-----  Old Code below
--DECLARE @PARM_REG_AGENCY	VARCHAR(20)
--SET @PARM_REG_AGENCY = (SELECT COALESCE(REGULATORY_AGENCY, 'OSHA') FROM dbo.EXM_ORGINFO WHERE ORG_ID = @PARM_CLIENTID)
-- 9/22/2016 - Changed verbiage to disquish between OSHA and MSHA on final Validation, Retest and Next Steps
-- 1/30/2017 - Added REGULATORY_AGENCY of FRA to the code.  Included FRA reference with OSHA
--================================================================================================================================================

DECLARE @PAM_CLIENTID		VARCHAR(12)
DECLARE @PAM_ONE_FACILITY	VARCHAR(12)
DECLARE @PAM_EVENTID		VARCHAR(20)
DECLARE @PAM_BATCHID		VARCHAR(20)
DECLARE @PAM_START			DATETIME
DECLARE @PAM_STOP			DATETIME
DECLARE @PAM_HISTORICAL		BIT
DECLARE @PAM_SHIFTS			INT

SET @PAM_CLIENTID		= @PARM_CLIENTID		
SET @PAM_ONE_FACILITY	= @PARM_ONE_FACILITY	
SET @PAM_EVENTID		= @PARM_EVENTID		
SET @PAM_BATCHID		= @PARM_BATCHID		
SET @PAM_START			= @PARM_START			
SET @PAM_STOP			= @PARM_STOP			
SET @PAM_HISTORICAL		= @PARM_HISTORICAL	
SET @PAM_SHIFTS			= @PARM_SHIFTS

IF OBJECT_ID('tempdb..#TBL_ORG9') IS NOT NULL
	DROP TABLE #TBL_ORG9

CREATE TABLE #TBL_ORG9
(
	ORG2_ID		VARCHAR(12)
	, ORG9_ID	VARCHAR(12)
)

IF OBJECT_ID('tempdb..#TBL_EVENTID') IS NOT NULL
	DROP TABLE #TBL_EVENTID

CREATE TABLE #TBL_EVENTID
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

IF OBJECT_ID('tempdb..#TBL_BATCHID') IS NOT NULL
	DROP TABLE #TBL_BATCHID

CREATE TABLE #TBL_BATCHID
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

IF OBJECT_ID('tempdb..#TBL_FINDINGS_DELETE') IS NOT NULL
	DROP TABLE #TBL_FINDINGS_DELETE

CREATE TABLE #TBL_FINDINGS_DELETE
(
	EMPLOYEE_ID	VARCHAR(25)
)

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

INSERT INTO #TBL_ORG9
	SELECT	COMPANY AS ORG2_ID
			, ORG_ID AS ORG9_ID
	FROM dbo.EXM_ORGINFO
	WHERE COMPANY = @PAM_CLIENTID
		AND INACTIVE = 0
		--AND ORG_ID IN (@PARM_FACILITYID)

--SELECT * FROM #TBL_ORG9
--=============================================================================================================================================================================================
-- Get employee tests based on @PAM_EVENTID and filter though the @PAM_BATCHID and @PAM_START and @PAM_STOP dates
IF @PAM_EVENTID IS NOT NULL
BEGIN
	INSERT INTO #TBL_EVENTID 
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
					, Left_10dB_Baseline
					, Left_10dB_Baseline_Age_Corr		
					, Left_25dB_Baseline
					, Left_25dB_Baseline_Age_Corr
					, Right_10dB_Baseline
					, Right_10dB_Baseline_Age_Corr
					, Right_25dB_Baseline
					, Right_25dB_Baseline_Age_Corr
					, Age_Correction_Applied
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
								AND (B.Historical = @PAM_HISTORICAL OR @PAM_HISTORICAL = 1)
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = @PAM_CLIENTID
			AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			--AND (COALESCE(H.ORG9_ID, @PAM_ONE_FACILITY) IN (@PAM_FACILITYID) 
			--	OR (COALESCE(H.ORG9_ID, '10000') IN (@PAM_FACILITYID)))
			AND (B.WO_No = @PAM_EVENTID OR (LEFT(@PAM_EVENTID, 1) = 'B' AND B.BATCH_ID = REPLACE(@PAM_EVENTID, 'B', '')))
			-- 3/29/2017 per Diane - Include all STS's regardless of the REGULATORY_AGENCY instead of the criteria below
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			--AND (((EH.Left_STS = 1 OR EH.Right_STS = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') <> 'MSHA')
			--	OR ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA'))
			AND TEST_TYPE IN ('B','P','A','H','T','O','R')
		) T
		--WHERE ROWNO = 1

	IF @PAM_BATCHID IS NOT NULL
	BEGIN
		INSERT INTO #TBL_BATCHID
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
					, TWA, L_10dB
					, L_10dB_Age
					, L_25dB
					, L_25dB_Age
					, R_10dB
					, R_10dB_Age
					, R_25dB
					, R_25dB_Age
					, Age_Corr
			FROM	#TBL_EVENTID
			WHERE	BATCH_ID = @PAM_BATCHID
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_BATCHID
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
					, TWA, L_10dB
					, L_10dB_Age
					, L_25dB
					, L_25dB_Age
					, R_10dB
					, R_10dB_Age
					, R_25dB
					, R_25dB_Age
					, Age_Corr
			FROM	#TBL_EVENTID
	END

	IF @PAM_START IS NOT NULL AND @PAM_STOP IS NOT NULL
	BEGIN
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
					, TWA, L_10dB
					, L_10dB_Age
					, L_25dB
					, L_25dB_Age
					, R_10dB
					, R_10dB_Age
					, R_25dB
					, R_25dB_Age
					, Age_Corr
			FROM	#TBL_BATCHID
			WHERE	TEST_DATE BETWEEN @PAM_START AND @PAM_STOP
	END
	ELSE
	BEGIN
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
					, TWA, L_10dB
					, L_10dB_Age
					, L_25dB
					, L_25dB_Age
					, R_10dB
					, R_10dB_Age
					, R_25dB
					, R_25dB_Age
					, Age_Corr
			FROM #TBL_BATCHID
	END
END
-- Get employee tests based on @PAM_BATCHID and filter though the @PAM_START and @PAM_STOP dates
ELSE
IF @PAM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO #TBL_BATCHID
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
					, NOISE_EXPOSURE AS TWA
					, Left_10dB_Baseline
					, Left_10dB_Baseline_Age_Corr		
					, Left_25dB_Baseline
					, Left_25dB_Baseline_Age_Corr
					, Right_10dB_Baseline
					, Right_10dB_Baseline_Age_Corr
					, Right_25dB_Baseline
					, Right_25dB_Baseline_Age_Corr
					, Age_Correction_Applied
		FROM	dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
				AND	EH.TEST_DATE = H.TEST_DATE
				AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
								AND (B.Historical = @PAM_HISTORICAL OR @PAM_HISTORICAL = 1)
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = @PAM_CLIENTID
			AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			--AND (COALESCE(H.ORG9_ID, @PAM_ONE_FACILITY) IN (@PAM_FACILITYID) 
			--	OR (COALESCE(H.ORG9_ID, '10000') IN (@PAM_FACILITYID)))
			AND H.BATCH_ID = @PAM_BATCHID
			-- 3/29/2017 per Diane - Include all STS's regardless of the REGULATORY_AGENCY instead of the criteria below
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			--AND (((EH.Left_STS = 1 OR EH.Right_STS = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') <> 'MSHA')
			--	OR ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA'))
			AND TEST_TYPE IN ('B','P','A','H','T','O','R')
		) T
		WHERE ROWNO = 1

	IF @PAM_START IS NOT NULL AND @PAM_STOP IS NOT NULL
	BEGIN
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
					, TWA, L_10dB
					, L_10dB_Age
					, L_25dB
					, L_25dB_Age
					, R_10dB
					, R_10dB_Age
					, R_25dB
					, R_25dB_Age
					, Age_Corr
			FROM #TBL_BATCHID
			WHERE  TEST_DATE BETWEEN @PAM_START AND @PAM_STOP
	END
	ELSE
	BEGIN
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
					, TWA, L_10dB
					, L_10dB_Age
					, L_25dB
					, L_25dB_Age
					, R_10dB
					, R_10dB_Age
					, R_25dB
					, R_25dB_Age
					, Age_Corr
			FROM #TBL_BATCHID
	END
END
-- Get employee tests based on @PAM_START and @PAM_STOP dates
ELSE
BEGIN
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
								AND (B.Historical = @PAM_HISTORICAL OR @PAM_HISTORICAL = 1)
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = @PAM_CLIENTID
			--AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			AND H.TEST_DATE BETWEEN @PAM_START AND @PAM_STOP
			-- 3/29/2017 per Diane - Include all STS's regardless of the REGULATORY_AGENCY instead of the criteria below
			AND ((EH.Left_STS = 1 OR EH.Right_STS = 1) 
				OR ((EH.Left_STS = 0 AND EH.Right_STS = 0) AND ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA')))
			--AND (((EH.Left_STS = 1 OR EH.Right_STS = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') <> 'MSHA')
			--	OR ((EH.Left_PR = 1 OR EH.Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA'))
			AND TEST_TYPE IN ('B','P','A','H','T','O','R')
		) T
		WHERE ROWNO = 1
END

	 --SELECT * FROM #TBL_INITIAL WHERE employee_id = '15810132'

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
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL IT ON IT.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND IT.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_DATE + H.TEST_TIME > IT.INT_TEST_DT 
				AND H.TEST_DATE + H.TEST_TIME < (SELECT MAX(TEST_DATE) FROM #TBL_INITIAL)
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND (Left_STS = 0 AND Right_STS = 0)
		) T
		WHERE ROWNO = 1)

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

	--SELECT * FROM #TBL_ANNUALS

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
			AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PAM_START))
			AND H.TEST_DATE BETWEEN @PAM_START AND @PAM_STOP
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
										AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(y, -1, @PAM_START))
			WHERE H.TEST_DATE + H.TEST_TIME BETWEEN @PAM_START AND @PAM_STOP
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

	--SELECT * FROM #TBL_INITIAL WHERE EMPLOYEE_ID = @PAM_INTERNALID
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
				AND H.TEST_DATE <= @PAM_STOP
	--			AND TEST_TYPE = 'R'  --  3/18/2013 - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE IN ('V','R')  --  5/20/2013 - A change in the original criteria to - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R OR TEST TYPE V in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE NOT IN ('X') -- 5/23/2013 - A change NOW to include any test type as a retest with the exception of "X"
	--			AND TEST_TYPE NOT IN ('A', 'B', 'X') -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X) per Cindy
	--			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL) -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X)
				AND H.TEST_TYPE NOT IN ('B', 'X') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1

	-- select * from #TBL_RETEST where EMPLOYEE_ID = @PAM_INTERNALID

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
				AND H.TEST_TYPE NOT IN ('X') -- 3/18/2013 - If there are no test types R subsequent to the initial test date, look for the last test 13 months out from the initial test date – this date will be the Retest Date
				AND (((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_L_PR = 1 OR V.VT_R_PR = 1) OR V.VT_TEST_DT IS NULL) 
					OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)	-- 2/23/2016 - Per Cassie - If the employee does have a Validation test but there are no Shifts look for RB's in the Initial and Validation tests 
																-- to query for other tests up to 13 months out from the COALESCE(Validation, Initial) dates
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1
			AND EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_RETEST)

	 --select * from #TBL_RETEST WHERE employee_id = @PAM_INTERNALID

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

	--===========================================================================================================================
	-- If there are any tests where Medical Review_Type_ID IN (54, 55) on the same ear as the shift, delete tests and not show on report
	--===========================================================================================================================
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
															AND MRF.REVIEW_ACTION = 2 
															AND MRF.REVIEW_STATUS = 2
		GROUP BY X.EMPLOYEE_ID
				, X.MAX_TEST_DT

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

	--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = @PAM_INTERNALID

	--=============================================================================================================================================================================================
	-- Build data for report
	--=============================================================================================================================================================================================
	SELECT	DISTINCT ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, REG_AGENCY
			, EMPLOYEE_ID
			, USE_ID
			, USE_ID_VALUE
			, LNF_NAME
			, JOBPOSITION
			, DEPT
			, CRAFT
			, BATCH_ID
			, EVENT_ID
			, TWA
			, INT_SOURCE
			, INT_TEST_TYPE
			, INT_TEST_DT
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
			, VT_SOURCE
			, VT_TEST_TYPE
			, VT_TEST_DT
			, VT_L_STS
			, VT_R_STS
			, VT_L_PR
			, VT_R_PR
			, VT_RESULT
			--=========================================================================================================================
			-- Validation Tests
			--=========================================================================================================================
			-- STS Only
			, CASE	WHEN VT_RESULT = 'STS Only - Repealed By Validation'	-- New Simplify Shift Followup Verbiage
					THEN 'STS Only Repealed By Validation' + CHAR(10) + CHAR(13) + '*All Actions Completed'	
			
				WHEN VT_RESULT = 'STS Only - Confirmed By Validation' OR VT_RESULT = 'STS Only - Validation Not Conducted' OR VT_RESULT = 'STS Only - Test Not Done By Examinetics' -- New Simplify Shift Followup Verbiage
					THEN 'Retest Needed - STS Only - ' +
						CASE WHEN (VT_L_STS = 1 AND VT_L_PR = 0 AND VT_R_STS = 1 AND VT_R_PR = 0) 
								OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL)
								OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
								THEN 'Both Ears'
							WHEN (VT_L_STS = 1 AND VT_L_PR = 0) 
								OR (INT_L_STS = 1 AND INT_L_PR = 0 AND VT_TEST_DT IS NULL) 
								OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0))
								THEN 'Left Ear' 
							WHEN (VT_R_STS = 1 AND VT_R_PR = 0) 
								OR (INT_R_STS = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL) 
								OR ((INT_L_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
								THEN 'Right Ear' 
						END
					+ Char(13) + Char(10) + '*Retest Using Form - Retest and Makeup Card' 
					+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'

			-- Recordable
				WHEN VT_RESULT = 'Recordable - Repealed By Validation' THEN	-- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Repealed Reportable Shift' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
						ELSE 'Line-out - Repealed Recordable Shift' + CHAR(10) + CHAR(13) + '*All Actions Completed' END

				WHEN VT_RESULT = 'Recordable - Confirmed By Validation' OR VT_RESULT = 'Recordable - Validation Not Conducted' OR VT_RESULT = 'Recordable - Test Not Done By Examinetics' THEN -- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Retest Needed - Reportable - ' 
						ELSE 'Enter/Keep On OSHA Log - Recordable Pending Retest - ' END +

						CASE WHEN (VT_L_PR = 1 AND VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL) 
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND RB_FLAG_LEFT > 0) AND (VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND RB_FLAG_LEFT > 0) AND (VT_R_PR = 0 AND RB_FLAG_RIGHT = 0)))
								OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND RB_FLAG_LEFT = 0) AND (VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
							THEN 'Both Ears'
							WHEN VT_L_PR = 1
								OR (INT_L_PR = 1 AND VT_TEST_DT IS NULL) 
								OR (INT_L_PR = 1 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) 
							THEN 'Left Ear' 
							WHEN VT_R_PR = 1
								OR (INT_R_PR = 1 AND VT_TEST_DT IS NULL) 
								OR (INT_R_PR = 1 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0) 
							THEN 'Right Ear' 
						END
					+ Char(13) + Char(10) + '*Retest using Form - Retest and Makeup Card' 
					+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'
				END AS VT_STATUS

			--=========================================================================================================================
			, RT_SOURCE
			, RT_TEST_TYPE
			, CASE WHEN RT_RESULT = 'Not Needed' THEN 'N/A' ELSE CONVERT(VARCHAR, RT_TEST_DT, 101) END AS RT_TEST_DT
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
			, RT_RESULT

			--=========================================================================================================================
			-- Retest Tests
			--=========================================================================================================================
			-- STS Only
			, CASE	WHEN RT_RESULT = 'STS Only - Repealed By Retest'	-- New Simplify Shift Followup Verbiage
					THEN 'STS Only Repealed By Retest  *All Actions Completed' 

				WHEN RT_RESULT = 'STS Only - Confirmed By Retest'	-- New Simplify Shift Followup Verbiage
					THEN 'STS Only - Confirmed By Retest - ' +
						CASE WHEN ((RT_L_STS = 1 AND RT_L_PR = 0) AND (RT_R_STS = 1 AND RT_R_PR = 0))
								OR (((VT_L_STS = 1 AND VT_L_PR = 0) AND (VT_R_STS = 1 AND VT_R_PR = 0)) AND ((RT_L_STS = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0)))
								OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0)))
								OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0)))
							THEN 'Both Ears' 
							WHEN (RT_L_STS = 1 AND RT_L_PR = 0)
								OR ((VT_L_STS = 1 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND RB_FLAG_LEFT > 0))
								OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND RB_FLAG_LEFT > 0))
								OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0))
							THEN 'Left Ear' 
							WHEN (RT_R_STS = 1 AND RT_R_PR = 0)
								OR ((VT_R_STS = 1 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
								OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
								OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
							THEN 'Right Ear' 
						END 
					+ '  *All Actions Completed'

			-- Recordable
				WHEN RT_RESULT = 'Recordable - Repealed By Retest' THEN	-- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Repealed Reportable Shift  *All Actions Completed' 
						ELSE 'Line-out - Repealed Recordable Shift  *All Actions Completed' END

				WHEN RT_RESULT = 'Recordable - Confirmed By Retest' THEN	-- New Simplify Shift Followup Verbiage
					CASE WHEN REG_AGENCY = 'MSHA' 
						THEN 'Work Relatedness Evaluation Needed - Reportable Confirmed By Retest - ' 
						ELSE 'Enter/Keep On OSHA Log - Recordable Confirmed By Retest - Pending Work Relateness Evaluation - ' END + 			
					CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
							OR ((RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND RT_R_PR = 1)
							OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND RT_TEST_DT IS NULL)
							OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
							OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
							OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)) AND RT_TEST_DT IS NULL)
							OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
							OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
						THEN 'Both Ears' 
						WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
							OR (RT_L_PR = 0 AND RB_FLAG_LEFT > 0)
							OR ((VT_L_PR = 1  ) AND RT_TEST_DT IS NULL)
							OR ((VT_L_PR = 1  ) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
							OR ((INT_L_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
							OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND RT_TEST_DT IS NULL)
							OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
							OR ((INT_L_PR = 1 ) AND VT_L_PR = 1 AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
						THEN 'Left Ear' 
						WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
							OR (RT_R_PR = 0 AND RB_FLAG_RIGHT > 0)
							OR ((VT_R_PR = 1  ) AND RT_TEST_DT IS NULL)
							OR ((VT_R_PR = 1  ) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
							OR ((INT_R_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
							OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL)
							OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
							OR ((INT_R_PR = 1 ) AND VT_R_PR = 1 AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
						THEN 'Right Ear' 
					END 
				+ Char(13) + Char(10) + '*Complete Recordable Shift Questionnaire (Both Employer And Employee Portion) And Submit To Examinetics'
				+ Char(13) + Char(10) + '*Submit both to Examinetics' 
			END AS RETEST_STATUS

			, CASE WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)
					OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND RT_TEST_DT IS NULL)
					OR (((VT_L_PR = 0 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)) AND RT_TEST_DT IS NULL)
					OR (RT_L_PR = 1 OR RT_R_PR = 1)
					OR ((RT_L_PR = 0 AND RT_R_PR = 0 AND RB_FLAG > 0) AND RT_RESULT NOT IN ('STS Only - Repealed By Retest', 'STS Only - Confirmed By Retest', 'Recordable - Repealed By Retest'))
					THEN CONVERT(VARCHAR, QUEST_DATE, 101)
					ELSE 'Not Needed' END AS QUEST_DATE

			, MRI_TEST_DT
				-- Set Type_ID to 0 if 'Recordable - Repealed By Retest' but there is a MRI with Employer Notification set To Complete so report can display the correct status
			, CASE WHEN RT_RESULT = 'Recordable - Repealed By Retest' THEN 0 ELSE COALESCE(Type_ID, 0) END AS Type_ID
			, Review_Name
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
						CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 1 AND VT_R_PR = 1))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
								OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1))
								OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
								OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 1))
							THEN 'Both Ears' 
							WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
								OR (((RT_L_STS = 0 AND RT_L_PR = 0) AND RB_FLAG_LEFT > 0) AND (VT_L_PR = 1 AND VT_R_PR = 0))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0) AND RB_FLAG_LEFT > 0) AND (INT_L_PR = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL))
								OR (((VT_L_STS = 0 AND VT_L_PR = 0) AND RB_FLAG_LEFT > 0 AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
								OR ((RT_L_STS = 0 AND RT_L_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0) AND RB_FLAG_LEFT > 0 AND (INT_L_PR = 1 AND INT_R_PR = 0))
								OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
								OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 0))
							THEN 'Left Ear' 
							WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
								OR ((RT_R_STS = 0 AND RT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND (VT_L_PR = 0 AND VT_R_PR = 1))
								OR ((RT_R_STS = 0 AND RT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND (INT_L_PR = 0 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
								OR (((VT_R_STS = 0 AND VT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND RT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
								OR ((RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND (INT_L_PR = 0 AND INT_R_PR = 1))
								OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
								OR (RT_TEST_DT IS NULL AND (VT_L_PR = 0 AND VT_R_PR = 1))
							THEN 'Right Ear' 
						END
					+ CHAR(10) + CHAR(13) + '*All action completed'	

				WHEN Type_ID IN (49) THEN 
					CASE WHEN REG_AGENCY = 'MSHA' THEN 'Recordable - Pending Additional Information - ' ELSE 'Enter/Keep On OSHA Log - Recordable Pending Additional Information - ' END +
						CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 1 AND VT_R_PR = 1))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
								OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1))
								OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
								OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 1))
							THEN 'Both Ears' 
							WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 1 AND VT_R_PR = 0))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL))
								OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 0))
								OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
								OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 0))
							THEN 'Left Ear' 
							WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 0 AND VT_R_PR = 1))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
								OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
								OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 1))
								OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
								OR (RT_TEST_DT IS NULL AND (VT_L_PR = 0 AND VT_R_PR = 1))
							THEN 'Right Ear' 
						END 
					+ CHAR(10) + CHAR(13) 
					+ '*Review audiologist review report to determine additional information needed' + CHAR(10) + CHAR(13) 
					+ '*Submit required information to Examinetics'
				END END AS REVIEW_STATUS

			, RB_FLAG
			, RB_FLAG_BOTH
			, RB_FLAG_LEFT
			, RB_FLAG_RIGHT
			, IT_L_10dB
			, IT_L_10dB_Age
			, IT_L_25dB
			, IT_L_25dB_Age
			, IT_R_10dB
			, IT_R_10dB_Age
			, IT_R_25dB
			, IT_R_25dB_Age
			, IT_Age_Corr
			, VT_L_10dB
			, VT_L_10dB_Age
			, VT_L_25dB
			, VT_L_25dB_Age
			, VT_R_10dB
			, VT_R_10dB_Age
			, VT_R_25dB
			, VT_R_25dB_Age
			, VT_Age_Corr
			, Last_Review_Date
	FROM
	(
		SELECT	IT.ORG2_ID
				, O2.ORG_NAME AS ORG2_NAME
				, IT.ORG9_ID
				, O9.ORG_NAME AS ORG9_NAME
				, IT.EMPLOYEE_ID
				, O9.USE_ID
				, CASE WHEN O9.USE_ID = 'EID' THEN SECOND_ID
					WHEN O9.USE_ID = 'GID' THEN SOCIAL_ID	
					WHEN O9.USE_ID = 'NONE' THEN ''
					ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
				, LEFT(LTRIM(RTRIM(LAST_NAME)), 1) + LOWER(RIGHT(LTRIM(RTRIM(LAST_NAME)), LEN(LTRIM(RTRIM(LAST_NAME))) - 1)) + COALESCE(' ' + LTRIM(RTRIM(NICKNAME)), '') + ', ' + LEFT(LTRIM(RTRIM(FIRST_NAME)), 1) + LOWER(RIGHT(LTRIM(RTRIM(FIRST_NAME)), LEN(LTRIM(RTRIM(FIRST_NAME))) - 1))  AS LNF_NAME
				, IT.REG_AGENCY
				, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantPosition(IT.EMPLOYEE_ID, IT.TEST_DATE)) AS JOBPOSITION
				, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantDepartment(IT.EMPLOYEE_ID, IT.TEST_DATE)) AS DEPT
				, (SELECT DESCRIPTION FROM dbo.uf_EXM_ParticipantCraft(IT.EMPLOYEE_ID, IT.TEST_DATE)) AS CRAFT
				, IT.BATCH_ID
				, IT.EVENT_ID
				, COALESCE(RT.TWA, VT.TWA, IT.TWA) AS TWA -- Per Cassie on 7/11/2013 - Use TWA from last test date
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
					--WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
					--	OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND RT_TEST_DT IS NULL)
					--	OR (((VT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
					--	OR (((INT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
					--	OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)
					--THEN 'Recordable - Confirmed By Retest'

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
			LEFT JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = IT.ORG9_ID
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
	WHERE (((COALESCE(INT_L_STS, 0) + COALESCE(INT_R_STS, 0) + COALESCE(VT_L_STS, 0) + COALESCE(VT_R_STS, 0) + COALESCE(RT_L_STS, 0) + COALESCE(RT_R_STS, 0)) > 0 
				AND (COALESCE(INT_L_PR, 0) + COALESCE(INT_R_PR, 0) + COALESCE(VT_L_PR, 0) + COALESCE(VT_R_PR, 0) + COALESCE(RT_L_PR, 0) + COALESCE(RT_R_PR, 0)) = 0 
				AND @PAM_SHIFTS = 1)
			OR ((COALESCE(INT_L_PR, 0) + COALESCE(INT_R_PR, 0) + COALESCE(VT_L_PR, 0) + COALESCE(VT_R_PR, 0) + COALESCE(RT_L_PR, 0) + COALESCE(RT_R_PR, 0)) > 0 
				AND @PAM_SHIFTS = 2)
			OR @PAM_SHIFTS = 0)
			--AND employee_id = '15834122'
	ORDER BY ORG9_NAME
			, LNF_NAME

/*
--============================================================================================================
-- Raw test data
--============================================================================================================
select	h.employee_id
		, H.ORG2_ID
		, H.ORG9_ID
		, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
		, h.test_date + h.test_time as test_date_time
		, test_type
		, Left_STS
		, Right_STS
		, Left_PR 
		, Right_PR
		, Left_10dB_Baseline
		, Left_10dB_Baseline_Age_Corr
		, Left_10dB_BL_DateTime
		, Left_25dB_Baseline
		, Left_25dB_Baseline_Age_Corr
		, Left_25dB_BL_DateTime
		, Right_10dB_Baseline
		, Right_10dB_Baseline_Age_Corr
		, Right_10dB_BL_DateTime
		, Right_10dB_BL_Revision_Date
		, Right_25dB_Baseline
		, Right_25dB_Baseline_Age_Corr
		, Right_25dB_BL_DateTime
		, Right_25dB_BL_Revision_Date
		, Age_Correction_Applied
		, H.*
FROM	dbo.HEARING H
	INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
									AND	EH.TEST_DATE = H.TEST_DATE
									AND EH.TEST_TIME = H.TEST_TIME
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
WHERE h.employee_id = '15810132'
	and h.test_date > '1/1/2016'
*/

/*
	SELECT MRI.EMPLOYEE_ID
			, SF.TEST_DATETIME
			, MRI.TEST_DATE + MRI.TEST_TIME AS MRI_TEST_DT
			, MRI.Type_ID
			, MRT.Review_Type_Name
			, MRI.Hearing_Ears_Affected
	FROM dbo.EXM_MedicalReviewIssues MRI
		INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
		INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MRI.Type_ID
		INNER JOIN
			(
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
							where EMPLOYEE_ID = '1061035'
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
			)SF ON SF.EMPLOYEE_ID = MRI.EMPLOYEE_ID
				AND SF.TEST_DATETIME = MRI.TEST_DATE + MRI.TEST_TIME
	WHERE MRI.review_category_id = 15
		AND MRI.Type_ID IN (32, 34, 39, 47, 48, 49, 53) 
		AND MRF.REVIEW_ACTION = 2 
		AND MRF.REVIEW_STATUS = 2
*/