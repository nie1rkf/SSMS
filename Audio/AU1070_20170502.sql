DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_STS			INT

SET @PARM_CLIENTID		= '110544'
SET @PARM_ONE_FACILITY	= '9999'
SET @PARM_START			= '1/1/2014'
SET @PARM_STOP			= '12/31/2014'
SET @PARM_STS			= 2	-- 1 = STS; 2 = REC

DECLARE @PAM_CLIENTID		VARCHAR(12)
DECLARE @PAM_ONE_FACILITY	VARCHAR(12)
DECLARE @PAM_START			DATETIME
DECLARE @PAM_STOP			DATETIME
DECLARE @PAM_STS			INT

SET @PAM_CLIENTID		= @PARM_CLIENTID		
SET @PAM_ONE_FACILITY	= @PARM_ONE_FACILITY	
SET @PAM_START			= @PARM_START			
SET @PAM_STOP			= @PARM_STOP			
SET @PAM_STS			= @PARM_STS

--================================================================================================================================================
--	4/13/2016 - When querying the initial set of employees, was originally looking for employees that had only a STS in their testing
--	Per Cassie, a MSHA employee could have a Recordable but not an STS, not necessarily if you had a recordable (a 25dB loss) you must automatically be a STS as well.
--  Also COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY for the code incase a Client is OSHA and a Facility is MSHA.
-----  Old Code below
--DECLARE @PARM_REG_AGENCY	VARCHAR(20)
--SET @PARM_REG_AGENCY = (SELECT COALESCE(REGULATORY_AGENCY, 'OSHA') FROM dbo.EXM_ORGINFO WHERE ORG_ID = @PARM_CLIENTID)
--================================================================================================================================================

IF OBJECT_ID('tempdb..#TBL_ORG9') IS NOT NULL
	DROP TABLE #TBL_ORG9

CREATE TABLE #TBL_ORG9
(
	ORG2_ID		VARCHAR(12)
	, ORG9_ID	VARCHAR(12)
)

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

INSERT INTO #TBL_ORG9
	SELECT	COMPANY AS ORG2_ID
			, ORG_ID AS ORG9_ID
	FROM dbo.EXM_ORGINFO
	WHERE COMPANY = @PAM_CLIENTID
		--AND ORG_ID IN (@PARM_FACILITYID)
		--AND INACTIVE = 0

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
		WHERE H.ORG2_ID = @PAM_CLIENTID
			AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			--AND (COALESCE(H.ORG9_ID, @PAM_ONE_FACILITY) IN (@PAM_FACILITYID) 
			--	OR (COALESCE(H.ORG9_ID, '10000') IN (@PAM_FACILITYID)))
			AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND TEST_TYPE NOT IN ('X')
	) T
	WHERE ROWNO = 1
	--	SELECT * FROM #TBL_TOTAL_PARTICIPATES where EMPLOYEE_ID = '1304004'
--=============================================================================================================================================================================================
-- #TBL_INITIAL
--=============================================================================================================================================================================================
INSERT INTO #TBL_INITIAL 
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
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND	EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
									AND B.Historical = 0
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = @PAM_CLIENTID
			AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND (EH.Left_STS = 1 OR EH.Right_STS = 1)
			AND H.TEST_TYPE IN ('B','P','A','H','T','O')
	) T
	WHERE ROWNO = 1

--=============================================================================================================================================================================================
-- Get Validation test after the initial test
-- Validation Test are only counted if within 24 hrs of the Initial Test
--=============================================================================================================================================================================================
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

--=============================================================================================================================================================================================
-- Get Retest between the Validation or INITIAL test and @PARM_STOP, even if the TEST_TYPE <> 'R'
-- Always look at the last test in the date range (other than B or X) 
--=============================================================================================================================================================================================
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
			AND H.TEST_DATE <= @PARM_STOP
			AND H.TEST_TYPE NOT IN ('B', 'X')
	) T
	WHERE ROWNO = 1

--=============================================================================================================================================================================================
-- If there is no other test in the date range after the Validation and/or Intial test, get the Retest after the Validation test, 
-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
--=============================================================================================================================================================================================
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
			AND H.TEST_DATE + H.TEST_TIME <= DATEADD(MONTH, 13, COALESCE(V.VT_TEST_DT, I.INT_TEST_DT))
			AND H.TEST_TYPE <> 'X'
			AND ((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_TEST_DT IS NULL)
				OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)
	) T
	WHERE ROWNO = 1
		AND EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_RETEST)

--=============================================================================================================================================================================================
-- Get MAX Medical Review Findings
--=============================================================================================================================================================================================
INSERT INTO #TBL_FINDINGS
	SELECT  MR.EMPLOYEE_ID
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
	) RB
		INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
	GROUP BY RB.EMPLOYEE_ID

--=============================================================================================================================================================================================
-- Create Near Recordables Table
--=============================================================================================================================================================================================
INSERT INTO #TBL_NEAR_REC
	SELECT	EMPLOYEE_ID
	FROM
	(
		SELECT	H.EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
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


--=============================================================================================================================================================================================
	SELECT	T.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, T.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, T.EMPLOYEE_ID
			, O2.USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID
				WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE T.EMPLOYEE_ID END AS USE_ID_VALUE
			, LEFT(P.LAST_NAME, 1) + LOWER(RIGHT(P.LAST_NAME, LEN(P.LAST_NAME)-1)) + COALESCE(' ' + P.NICKNAME, '') + ', ' + LEFT(P.FIRST_NAME, 1) + LOWER(RIGHT(P.FIRST_NAME, LEN(P.FIRST_NAME)-1))  AS LNF_NAME
			, R.INT_TEST_TYPE
			, R.INT_TEST_DT
			, R.INT_STATUS
			, R.VT_TEST_TYPE
			, R.VT_TEST_DT
			, R.VT_STATUS
			, R.VT_RESULT
			, R.RT_TEST_TYPE
			, R.RT_TEST_DT
			, R.RT_STATUS
			, R.RT_RESULT
			, R.RT_RESULT_CT + R.QUEST_RESULT_CT + R.ADDITIONAL_RESULT_CT AS INCOMPLETE_PROCESS
			, R.RT_RESULT_CT
			, R.QUEST_DATE
			, R.QUEST_RESULT_CT
			, R.MRI_TYPE_ID
			, R.ADDITIONAL_RESULT_CT
			, R.REC_CT
			, R.NOT_REC_CT
			, R.NEAR_REC_CT
			, CASE @PARM_STS
				WHEN 1 THEN CASE WHEN RT_RESULT = 1 and COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47) THEN 1 ELSE 0 END
				WHEN 2 THEN R.RT_RESULT_CT + R.QUEST_RESULT_CT + R.ADDITIONAL_RESULT_CT + R.REC_CT END AS SHIFT_AFTER_WRE
	FROM #TBL_TOTAL_PARTICIPATES T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
		LEFT OUTER JOIN
			(
				SELECT	EMPLOYEE_ID
						, INT_TEST_TYPE
						, INT_TEST_DT
						, INT_STATUS
						, VT_TEST_TYPE
						, VT_TEST_DT
						, VT_STATUS
						, CASE	WHEN VT_STATUS IN ('STS') AND @PARM_STS = 1 THEN  1 
								WHEN VT_STATUS IN ('REC') AND @PARM_STS = 2 THEN  1 ELSE 0 END AS VT_RESULT
						, RT_TEST_DT
						, RT_TEST_TYPE
						, CASE WHEN (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL) AND @PARM_STS = 2 THEN 'REC' ELSE RT_STATUS END AS RT_STATUS

						, CASE	WHEN RT_STATUS IN ('STS') AND @PARM_STS = 1 THEN  1 
								WHEN RT_STATUS IN ('REC') AND @PARM_STS = 2 THEN  1 ELSE 0 END AS RT_RESULT

						, CASE WHEN (VT_STATUS = 'REC' AND RT_TEST_DT IS NULL) 
									AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49) 
									AND @PARM_STS = 2 THEN 1 ELSE 0 END AS RT_RESULT_CT

						, QUEST_DATE
						, CASE WHEN (RT_STATUS = 'REC' AND RT_TEST_DT IS NOT NULL) 
									AND COALESCE(MRI_TYPE_ID, 0) NOT IN (32, 34, 39, 47, 49) 
									AND QUEST_DATE IS NULL
									AND @PARM_STS = 2  THEN 1 ELSE 0 END AS QUEST_RESULT_CT
						, MRI_TYPE_ID
						, CASE WHEN COALESCE(MRI_TYPE_ID, 0) = 49 THEN 1 ELSE 0 END AS ADDITIONAL_RESULT_CT
						, CASE WHEN RT_STATUS = 'REC' AND COALESCE(MRI_TYPE_ID, 0) NOT IN (0, 32, 34, 39, 47) THEN 1 ELSE 0 END AS REC_CT
						, CASE WHEN RT_STATUS = 'REC' AND COALESCE(MRI_TYPE_ID, 0) IN (32, 34, 39, 47) THEN 1 ELSE 0 END AS NOT_REC_CT
						, NEAR_REC_CT
				FROM
				(
					SELECT	IT.EMPLOYEE_ID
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
										OR (((VT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
										OR (((INT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND ((VT_L_PR = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL) AND ((RT_L_PR = 0 AND RT_R_PR = 0) OR RT_TEST_DT IS NULL))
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
								SELECT EX.EMPLOYEE_ID
								, MAX(Date_Work_Relatedness_Evaluation_Received) AS QUEST_DATE
								FROM dbo.EXM_Hearing EX
									INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
								WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
								GROUP BY EX.EMPLOYEE_ID
							) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
				) X
			WHERE ((INT_STATUS = 'STS' OR VT_STATUS = 'STS' OR RT_STATUS = 'STS') AND @PARM_STS = 1)
				OR ((INT_STATUS = 'REC' OR VT_STATUS = 'REC' OR RT_STATUS = 'REC') AND @PARM_STS = 2)
		) R ON R.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE INT_TEST_DT IS NOT NULL
	ORDER BY ORG9_NAME
			, LAST_NAME
			, FIRST_NAME
