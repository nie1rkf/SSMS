
DECLARE @PARM_CLIENTID		INT
DECLARE @PARM_FACILITYID	INT
DECLARE @PARM_EVENTID	VARCHAR(30)
DECLARE @PARM_PAGE			INT

SET @PARM_CLIENTID		= '110797'
--SET @PARM_FACILITYID	= '261945'
SET @PARM_EVENTID		= '549729'
SET @PARM_PAGE			= 10

IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
	DROP TABLE #TBL_INITIAL

CREATE TABLE #TBL_INITIAL
(
	PATIENT_ID		INT
	, EMPLOYEE_ID	VARCHAR(25)
	, ORG2_ID		INT
	, ORG9_ID		INT
	, REG_AGENCY	VARCHAR(20)
	, EVENT_ID		VARCHAR(30)
	, INT_TEST_DT	DATETIME
	, INT_TEST_TYPE	VARCHAR(10)
	, INT_L_STS		BIT
	, INT_R_STS		BIT
	, INT_L_PR		BIT
	, INT_R_PR		BIT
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
	, LEFT_OSCOPE	VARCHAR(8)
	, RIGHT_OSCOPE	VARCHAR(8)

)

IF OBJECT_ID('tempdb..#TBL_ANNUALS') IS NOT NULL
	DROP TABLE #TBL_ANNUALS

CREATE TABLE #TBL_ANNUALS
(
	PATIENT_ID		INT
	, EMPLOYEE_ID	VARCHAR(25)
	, ORG2_ID		INT
	, ORG9_ID		INT
	, REG_AGENCY	VARCHAR(20)
	, EVENT_ID		VARCHAR(30)
	, INT_TEST_DT	DATETIME
	, INT_TEST_TYPE	VARCHAR(10)
	, INT_L_STS		BIT
	, INT_R_STS		BIT
	, INT_L_PR		BIT
	, INT_R_PR		BIT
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
	, LEFT_OSCOPE	VARCHAR(8)
	, RIGHT_OSCOPE	VARCHAR(8)
)

IF OBJECT_ID('tempdb..#TBL_VAL') IS NOT NULL
	DROP TABLE #TBL_VAL

CREATE TABLE #TBL_VAL
(
	PATIENT_ID		INT
	, REG_AGENCY	VARCHAR(20)
	, INT_TEST_DT	DATETIME
	, VT_TEST_DT	DATETIME  
	, VT_TEST_TYPE	VARCHAR(10)
	, VT_L_STS		BIT
	, VT_R_STS		BIT
	, VT_L_PR		BIT
	, VT_R_PR		BIT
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
	, LEFT_OSCOPE	VARCHAR(8)
	, RIGHT_OSCOPE	VARCHAR(8)
)

IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
	DROP TABLE #TBL_RETEST

CREATE TABLE #TBL_RETEST
(
	PATIENT_ID		INT
	, INT_TEST_DT	DATETIME
	, RT_TEST_DT	DATETIME  
	, RT_TEST_TYPE	VARCHAR(10)
	, RT_L_STS		BIT
	, RT_R_STS		BIT
	, RT_L_PR		BIT
	, RT_R_PR		BIT
	, TWA			DEC(5, 1)
	, LEFT_OSCOPE	VARCHAR(8)
	, RIGHT_OSCOPE	VARCHAR(8)
)

IF OBJECT_ID('tempdb..#TBL_RB_FLAG') IS NOT NULL
	DROP TABLE #TBL_RB_FLAG

CREATE TABLE #TBL_RB_FLAG
(
	PATIENT_ID		INT
	, RB_FLAG		INT
	, RB_FLAG_BOTH	INT
	, RB_FLAG_LEFT	INT
	, RB_FLAG_RIGHT	INT
)

INSERT INTO #TBL_INITIAL 
	SELECT	PATIENT_ID
			, EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, REG_AGENCY
			, EVENT_ID
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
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
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM
	(
		SELECT	P.ID	AS PATIENT_ID
				, P.InternalID AS EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
				, P.ClientID	AS ORG2_ID				
				, P.FacilityID	AS ORG9_ID				
				, COALESCE(O9.RegulatoryAgency, O2.RegulatoryAgency, 'OSHA') AS REG_AGENCY
				, WO.WorkOrderNo AS EVENT_ID	
				, H.TestDT AS INT_TEST_DT
				, H.TestType AS INT_TEST_TYPE
				, COALESCE(H.LeftSTS, 0)	AS INT_L_STS		
				, COALESCE(H.RightSTS, 0)	AS INT_R_STS		
				, COALESCE(H.LeftPR, 0)	AS INT_L_PR		
				, COALESCE(H.RightPR, 0)	AS INT_R_PR		
				, H.NoiseExposureTWA AS TWA
				, H.Left10dBBaseline				AS Left_10dB_Baseline
				, H.Left10dBBaselineAgeCorrected	AS Left_10dB_Baseline_Age_Corr
				, H.Left25dBBaseline				AS Left_25dB_Baseline
				, H.Left25dBBaselineAgeCorrected	AS Left_25dB_Baseline_Age_Corr
				, H.Right10dBBaseline				AS Right_10dB_Baseline
				, H.Right10dBBaselineAgeCorrected	AS Right_10dB_Baseline_Age_Corr
				, H.Right25dBBaseline				AS Right_25dB_Baseline
				, H.Right25dBBaselineAgeCorrected	AS Right_25dB_Baseline_Age_Corr
				, H.AgeCorrectionApplied			AS Age_Correction_Applied
				, H.LeftOscope						AS LEFT_OSCOPE
				, H.RightOscope						AS RIGHT_OSCOPE
	FROM dbo.PATIENT_DATA P
		INNER JOIN dbo.EXAM_HEARING H ON H.PatientID = P.ID
		LEFT OUTER JOIN dbo.PATIENT_WORKORDER PWO
				INNER JOIN dbo.WORKORDER WO ON WO.ID = PWO.WorkOrderID
			ON PWO.ID = H.PatientWorkOrderID
		INNER JOIN dbo.CLIENT_DATA O2 ON O2.ID = P.ClientID
		LEFT OUTER JOIN dbo.CLIENT_FACILITY O9 ON O9.ID = P.FacilityID
	WHERE P.ClientID = @PARM_CLIENTID
		AND (P.FacilityID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
		AND WO.WorkOrderNo = @PARM_EVENTID
		AND ((H.LeftSTS = 1 OR H.RightSTS = 1) 
			OR ((H.LeftSTS = 0 AND H.RightSTS = 0) AND ((H.LeftPR = 1 OR H.RightPR = 1) AND COALESCE(O9.RegulatoryAgency, O2.RegulatoryAgency, 'OSHA') = 'MSHA')))
		AND H.TestType ='A'
	) T
	WHERE ROWNO = 1

-- Get the remaining most recent test that were not initially queried
INSERT INTO #TBL_INITIAL 
	SELECT	PATIENT_ID
			, EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, REG_AGENCY
			, EVENT_ID
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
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
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM
	(
		SELECT	P.ID	AS PATIENT_ID
				, P.InternalID AS EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
				, P.ClientID	AS ORG2_ID				
				, P.FacilityID	AS ORG9_ID				
				, COALESCE(O9.RegulatoryAgency, O2.RegulatoryAgency, 'OSHA') AS REG_AGENCY
				, WO.WorkOrderNo AS EVENT_ID	
				, H.TestDT AS INT_TEST_DT
				, H.TestType AS INT_TEST_TYPE
				, COALESCE(H.LeftSTS, 0)	AS INT_L_STS		
				, COALESCE(H.RightSTS, 0)	AS INT_R_STS		
				, COALESCE(H.LeftPR, 0)	AS INT_L_PR		
				, COALESCE(H.RightPR, 0)	AS INT_R_PR		
				, H.NoiseExposureTWA AS TWA
				, H.Left10dBBaseline				AS Left_10dB_Baseline
				, H.Left10dBBaselineAgeCorrected	AS Left_10dB_Baseline_Age_Corr
				, H.Left25dBBaseline				AS Left_25dB_Baseline
				, H.Left25dBBaselineAgeCorrected	AS Left_25dB_Baseline_Age_Corr
				, H.Right10dBBaseline				AS Right_10dB_Baseline
				, H.Right10dBBaselineAgeCorrected	AS Right_10dB_Baseline_Age_Corr
				, H.Right25dBBaseline				AS Right_25dB_Baseline
				, H.Right25dBBaselineAgeCorrected	AS Right_25dB_Baseline_Age_Corr
				, H.AgeCorrectionApplied			AS Age_Correction_Applied
				, H.LeftOscope						AS LEFT_OSCOPE
				, H.RightOscope						AS RIGHT_OSCOPE
	FROM dbo.PATIENT_DATA P
		INNER JOIN dbo.EXAM_HEARING H ON H.PatientID = P.ID
		LEFT OUTER JOIN dbo.PATIENT_WORKORDER PWO
				INNER JOIN dbo.WORKORDER WO ON WO.ID = PWO.WorkOrderID
			ON PWO.ID = H.PatientWorkOrderID
		INNER JOIN dbo.CLIENT_DATA O2 ON O2.ID = P.ClientID
		LEFT OUTER JOIN dbo.CLIENT_FACILITY O9 ON O9.ID = P.FacilityID
	WHERE P.ClientID = @PARM_CLIENTID
		AND P.FacilityID = @PARM_FACILITYID
		AND WO.WorkOrderNo = @PARM_EVENTID
		AND ((H.LeftSTS = 1 OR H.RightSTS = 1) 
			OR ((H.LeftSTS = 0 AND H.RightSTS = 0) AND ((H.LeftPR = 1 OR H.RightPR = 1) AND COALESCE(O9.RegulatoryAgency, O2.RegulatoryAgency, 'OSHA') = 'MSHA')))
		AND H.TestType IN ('B','P','H','T','O','R')
		AND P.InternalID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_INITIAL)
	) T
	WHERE ROWNO = 1

--SELECT * FROM #TBL_INITIAL

--=============================================================================================================================================================================================
-- If there are any TEST_TYPE = 'R' in the Initial Tests, delete any future tests within the date range where TEST_TYPE IN (B, P, A, H, T, O) that show NO STS
DELETE 
FROM #TBL_INITIAL
WHERE PATIENT_ID IN (
	SELECT	DISTINCT PatientID
	FROM
	(
		SELECT	H.PatientID
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
		FROM dbo.EXAM_HEARING H
			INNER JOIN #TBL_INITIAL V ON V.PATIENT_ID = H.PatientID
									AND V.INT_TEST_TYPE IN ('R')
		WHERE H.TestDT > V.INT_TEST_DT AND H.PatientID < (SELECT MAX(INT_TEST_DT) FROM #TBL_INITIAL)
			AND H.TestType IN ('B','P','A','H','T','O')
			AND (H.LeftSTS = 0 AND H.RightSTS = 0)
	) T
	WHERE ROWNO = 1)

 	--SELECT * FROM #TBL_INITIAL

-- If any TEST_TYPE = 'R' in #TBL_INITIAL, then look backward to find the next annual test date to insert into #TBL_INITIAL.
INSERT INTO #TBL_ANNUALS
	SELECT	PATIENT_ID
			, EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, REG_AGENCY
			, EVENT_ID
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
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
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM
	(
		SELECT	P.ID	AS PATIENT_ID
				, P.InternalID AS EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
				, P.ClientID	AS ORG2_ID				
				, P.FacilityID	AS ORG9_ID				
				, COALESCE(O9.RegulatoryAgency, O2.RegulatoryAgency, 'OSHA') AS REG_AGENCY
				, I.EVENT_ID	
				, H.TestDT AS INT_TEST_DT
				, H.TestType AS INT_TEST_TYPE
				, COALESCE(H.LeftSTS, 0)	AS INT_L_STS		
				, COALESCE(H.RightSTS, 0)	AS INT_R_STS		
				, COALESCE(H.LeftPR, 0)	AS INT_L_PR		
				, COALESCE(H.RightPR, 0)	AS INT_R_PR		
				, H.NoiseExposureTWA AS TWA
				, H.Left10dBBaseline				AS Left_10dB_Baseline
				, H.Left10dBBaselineAgeCorrected	AS Left_10dB_Baseline_Age_Corr
				, H.Left25dBBaseline				AS Left_25dB_Baseline
				, H.Left25dBBaselineAgeCorrected	AS Left_25dB_Baseline_Age_Corr
				, H.Right10dBBaseline				AS Right_10dB_Baseline
				, H.Right10dBBaselineAgeCorrected	AS Right_10dB_Baseline_Age_Corr
				, H.Right25dBBaseline				AS Right_25dB_Baseline
				, H.Right25dBBaselineAgeCorrected	AS Right_25dB_Baseline_Age_Corr
				, H.AgeCorrectionApplied			AS Age_Correction_Applied
				, H.LeftOscope						AS LEFT_OSCOPE
				, H.RightOscope						AS RIGHT_OSCOPE
	FROM dbo.PATIENT_DATA P
		INNER JOIN dbo.EXAM_HEARING H ON H.PatientID = P.ID
		INNER JOIN dbo.CLIENT_DATA O2 ON O2.ID = P.ClientID
		LEFT OUTER JOIN dbo.CLIENT_FACILITY O9 ON O9.ID = P.FacilityID
		INNER JOIN #TBL_INITIAL I ON I.PATIENT_ID = H.PatientID
									AND I.INT_TEST_TYPE IN ('R')
		WHERE H.TestType IN ('B','P','A','H','T','O')
			AND H.TestDT < I.INT_TEST_DT
	) T
	WHERE ROWNO = 1

--SELECT * FROM #TBL_ANNUALS WHERE employee_id = '1061035'

INSERT INTO #TBL_RETEST
	SELECT	PATIENT_ID
			, INT_TEST_DT	
			, RT_TEST_DT
			, RT_TEST_TYPE
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
			, TWA
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM
	(
		SELECT	I.PATIENT_ID
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
				, A.INT_TEST_DT	
				, I.INT_TEST_DT		AS RT_TEST_DT
				, I.INT_TEST_TYPE	AS RT_TEST_TYPE
				, I.INT_L_STS		AS RT_L_STS
				, I.INT_R_STS		AS RT_R_STS
				, I.INT_L_PR		AS RT_L_PR
				, I.INT_R_PR		AS RT_R_PR
				, I.TWA				AS TWA
				, I.LEFT_OSCOPE		AS LEFT_OSCOPE
				, I.RIGHT_OSCOPE	AS RIGHT_OSCOPE
		FROM #TBL_INITIAL I
			INNER JOIN #TBL_ANNUALS A ON A.PATIENT_ID = I.PATIENT_ID
			INNER JOIN dbo.EXAM_HEARING H ON H.PatientID = I.PATIENT_ID
		WHERE I.INT_TEST_TYPE = 'R'
			AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(YEAR, -1, GETDATE()))
			AND H.TestDT < A.INT_TEST_DT
			AND H.TestType IN ('B','P','A','H','T','O')
	) R
	WHERE ROWNO = 1

DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

INSERT INTO #TBL_INITIAL
	SELECT	PATIENT_ID
			, EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, REG_AGENCY
			, EVENT_ID
			, INT_TEST_DT
			, INT_TEST_TYPE
			, INT_L_STS
			, INT_R_STS
			, INT_L_PR
			, INT_R_PR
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
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM #TBL_ANNUALS

--=============================================================================================================================================================================================
-- Get Validation test after the initial test
-- Validation Test are only counted if within 24 hrs of the Initial Test
INSERT INTO #TBL_VAL
	SELECT	PATIENT_ID
			, REG_AGENCY
			, INT_TEST_DT
			, VT_TEST_DT
			, VT_TEST_TYPE
			, VT_L_STS
			, VT_R_STS
			, VT_L_PR
			, VT_R_PR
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
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM
	(
		SELECT	H.PatientID			AS PATIENT_ID
				, I.REG_AGENCY
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
				, I.INT_TEST_DT					AS INT_TEST_DT
				, H.TestDT						AS VT_TEST_DT
				, H.TestType					AS VT_TEST_TYPE
				, H.LeftSTS						AS VT_L_STS
				, H.RightSTS					AS VT_R_STS
				, H.LeftPR						AS VT_L_PR
				, H.RightPR						AS VT_R_PR
				, H.NoiseExposureTWA			AS TWA
				, H.Left10dBBaseline			AS L_10dB
				, H.Left10dBBaselineAgeCorrected AS L_10dB_Age
				, H.Left25dBBaseline			AS L_25dB
				, H.Left25dBBaselineAgeCorrected AS L_25dB_Age
				, H.Right10dBBaseline			AS R_10dB
				, H.Right10dBBaselineAgeCorrected AS R_10dB_Age
				, H.Right25dBBaseline			AS R_25dB
				, H.Right25dBBaselineAgeCorrected AS R_25dB_Age
				, H.AgeCorrectionApplied		AS Age_Corr
				, H.LeftOscope					AS LEFT_OSCOPE
				, H.RightOscope					AS RIGHT_OSCOPE
		FROM dbo.EXAM_HEARING H
			INNER JOIN #TBL_INITIAL I ON I.PATIENT_ID = H.PatientID
		WHERE H.TestType IN ('V')
			AND H.TestDT BETWEEN I.INT_TEST_DT AND DATEADD(HOUR, 24, I.INT_TEST_DT)
	) T
	WHERE ROWNO = 1

	--SELECT * FROM #TBL_VAL WHERE employee_id = @PARM_INTERNALID

--=============================================================================================================================================================================================
-- If Test Type = 'R' does not exist
-- Get Retest after the Validation test, even if the TEST_TYPE <> 'R' but as least 13 months out
-- Always look at the last test in the date range (other than B or X) 
INSERT INTO #TBL_RETEST
	SELECT	PATIENT_ID
			, INT_TEST_DT
			, RT_TEST_DT
			, RT_TEST_TYPE
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
			, TWA
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM
	(
		SELECT	H.PatientID AS PATIENT_ID
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
				, I.INT_TEST_DT
				, V.VT_TEST_DT
				, H.TestDT				AS RT_TEST_DT
				, H.TestType			AS RT_TEST_TYPE
				, H.LeftSTS				AS RT_L_STS
				, H.RightSTS			AS RT_R_STS
				, H.LeftPR				AS RT_L_PR
				, H.RightPR				AS RT_R_PR
				, H.NoiseExposureTWA	AS TWA
				, H.LeftOscope			AS LEFT_OSCOPE
				, H.RightOscope			AS RIGHT_OSCOPE
		FROM dbo.EXAM_HEARING H
			INNER JOIN #TBL_INITIAL I ON I.PATIENT_ID = H.PatientID
			LEFT OUTER JOIN #TBL_VAL V ON V.PATIENT_ID = I.PATIENT_ID
									AND V.INT_TEST_DT = I.INT_TEST_DT
		WHERE H.TestDT > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND H.TestDT <= GETDATE()
			AND H.TestType NOT IN ('B', 'X')
	) T
	WHERE ROWNO = 1

-- select * from #TBL_RETEST

-- If there is no other test in the date range after the initial and/or validation test, get the Retest after the Validation test, 
-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
INSERT INTO #TBL_RETEST
	SELECT	PATIENT_ID
			, INT_TEST_DT
			, RT_TEST_DT
			, RT_TEST_TYPE
			, RT_L_STS
			, RT_R_STS
			, RT_L_PR
			, RT_R_PR
			, TWA
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
	FROM
	(
		SELECT	H.PatientID AS PATIENT_ID
				, ROW_NUMBER() OVER (PARTITION BY H.PatientID ORDER BY H.PatientID, H.TestDT DESC) AS ROWNO
				, I.INT_TEST_DT
				, INT_RB_FLAG
				, VT_RB_FLAG
				, H.TestDT				AS RT_TEST_DT
				, H.TestType			AS RT_TEST_TYPE
				, H.LeftSTS				AS RT_L_STS
				, H.RightSTS			AS RT_R_STS
				, H.LeftPR				AS RT_L_PR
				, H.RightPR				AS RT_R_PR
				, H.NoiseExposureTWA	AS TWA
				, H.LeftOscope			AS LEFT_OSCOPE
				, H.RightOscope			AS RIGHT_OSCOPE
		FROM dbo.EXAM_HEARING H
			INNER JOIN 
				(
					SELECT	PATIENT_ID
							, INT_TEST_DT
							, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
									OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
								THEN 1 END AS INT_RB_FLAG
					FROM #TBL_INITIAL
				) I ON I.PATIENT_ID = H.PatientID	
			LEFT OUTER JOIN 
				(
					SELECT	PATIENT_ID
							, VT_TEST_DT
							, VT_L_STS
							, VT_R_STS
							, VT_L_PR
							, VT_R_PR
							, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
									OR (((L_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY IN ('OSHA', 'FRA')) OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
								THEN 1 END AS VT_RB_FLAG
					FROM #TBL_VAL
				) V ON V.PATIENT_ID = H.PatientID
		WHERE H.TestDT > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
			AND H.TestDT <= COALESCE(DATEADD(MONTH, 13, V.VT_TEST_DT), DATEADD(MONTH, 13, I.INT_TEST_DT))
			AND H.TestType <> 'X'
			AND (((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_L_PR = 1 OR V.VT_R_PR = 1) OR V.VT_TEST_DT IS NULL) 
				OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)
	) T
	WHERE ROWNO = 1
		AND PATIENT_ID NOT IN (SELECT DISTINCT PATIENT_ID FROM #TBL_RETEST)

 	--select * from #TBL_RETEST WHERE employee_id = @PARM_INTERNALID

--=============================================================================================================================================================================================
-- Create a Revised Baseline table to get all the Revised Baselines for all the participants.  Used later in the main query, below.
INSERT INTO #TBL_RB_FLAG
	SELECT	RB.PATIENT_ID
			, SUM(CASE WHEN (((RB.Left10dBBaseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left25dBBaseline = 'RB' AND I.REG_AGENCY = 'MSHA') 
							OR (RB.Right10dBBaseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right25dBBaseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 0)
					OR (((RB.Left10dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left25dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY = 'MSHA') 
							OR (RB.Right10dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right25dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 1) 
				THEN 1 ELSE 0 END) AS RB_FLAG
			, SUM(CASE WHEN ((((RB.Left10dBBaseline = 'RB'  AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left25dBBaseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.AgeCorrectionApplied = 0)
						OR (((RB.Left10dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left25dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 1))
					AND ((((RB.Right10dBBaseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right25dBBaseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.AgeCorrectionApplied = 0)
						OR (((RB.Right10dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right25dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 1))
				THEN 1 ELSE 0 END) AS RB_FLAG_BOTH
			, SUM(CASE WHEN (((RB.Left10dBBaseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left25dBBaseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 0)
					OR (((RB.Left10dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Left25dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 1) 
				THEN 1 ELSE 0 END) AS RB_FLAG_LEFT
			, SUM(CASE WHEN (((RB.Right10dBBaseline = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right25dBBaseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 0)
					OR (((RB.Right10dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY IN ('OSHA', 'FRA')) OR (RB.Right25dBBaselineAgeCorrected = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.AgeCorrectionApplied = 1) 
				THEN 1 ELSE 0 END) AS RB_FLAG_RIGHT
	FROM
	(
		SELECT	H.PatientID AS PATIENT_ID
				, H.TestDT AS TESTDATETIME
				, H.Left10dBBaseline
				, H.Left10dBBaselineAgeCorrected
				, H.Left25dBBaseline
				, H.Left25dBBaselineAgeCorrected
				, H.Right10dBBaseline
				, H.Right10dBBaselineAgeCorrected
				, H.Right25dBBaseline
				, H.Right25dBBaselineAgeCorrected
				, H.AgeCorrectionApplied
				, S.MIN_TEST_DATE_TIME
				, S.MAX_TEST_DATE_TIME
		FROM dbo.EXAM_HEARING H
			INNER JOIN
				(
					SELECT	PATIENT_ID
							, MIN(TEST_DATE_TIME) AS MIN_TEST_DATE_TIME
							, MAX(TEST_DATE_TIME) AS MAX_TEST_DATE_TIME
					FROM
					(
						SELECT	PATIENT_ID		
								, INT_TEST_DT AS TEST_DATE_TIME
						FROM #TBL_INITIAL
						UNION ALL 
						SELECT	PATIENT_ID		
								, VT_TEST_DT  AS TEST_DATE_TIME
						FROM #TBL_VAL
						UNION ALL 
						SELECT	PATIENT_ID		
								, RT_TEST_DT AS TEST_DATE_TIME
						FROM #TBL_RETEST
					) T
					GROUP BY PATIENT_ID
				) S ON S.PATIENT_ID = H.PatientID
		WHERE (H.TestDT >= S.MIN_TEST_DATE_TIME
			AND H.TestDT <=S.MAX_TEST_DATE_TIME)
			AND (H.Left10dBBaselineRevisionName	= 'SHIFT'
				OR H.Left10dBBaselineRevisionNameAgeCorrected = 'SHIFT'
				OR H.Left25dBBaselineRevisionName 	= 'SHIFT'
				OR H.Left25dBBaselineRevisionNameAgeCorrected = 'SHIFT'
				OR H.Right10dBBaselineRevisionName	= 'SHIFT'
				OR H.Right10dBBaselineRevisionNameAgeCorrected = 'SHIFT'
				OR H.Right25dBBaselineRevisionName	= 'SHIFT'
				OR H.Right25dBBaselineRevisionNameAgeCorrected = 'SHIFT')
	) RB
		INNER JOIN #TBL_INITIAL I ON I.PATIENT_ID = RB.PATIENT_ID
	GROUP BY RB.PATIENT_ID

	--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = '2597971'

IF EXISTS (SELECT DISTINCT 1 FROM #TBL_INITIAL)
BEGIN
	SELECT	CASE WHEN RT_TEST_DT IS NULL OR RT_TEST_DT = 'N/A' THEN VT_STATUS ELSE RT_STATUS END AS FINAL_REVIEW_STATUS
			, *
	FROM
	(
		SELECT	DISTINCT ROW_HEIGHT
				, ORG2_ID
				, ORG2_NAME
				, ORG9_ID
				, ORG9_NAME
				, REG_AGENCY
				, EMPLOYEE_ID
				, USE_ID_VALUE
				, LNF_NAME
				, JOBPOSITION
				, DEPT
				, EVENT_ID
				, TWA
				, INT_TEST_TYPE
				, INT_TEST_DT
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, VT_TEST_TYPE
				, VT_TEST_DT
				, VT_L_STS
				, VT_R_STS
				, VT_L_PR
				, VT_R_PR
				, VT_RESULT_SHORT
				, VT_RESULT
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

					-- Otoscope Blockage verbiage
					WHEN VT_RESULT_SHORT = 'REC' THEN
						CASE WHEN COALESCE(VT_LEFT_OSCOPE, INT_LEFT_OSCOPE) = 'B' AND COALESCE(VT_RIGHT_OSCOPE, INT_RIGHT_OSCOPE) = 'B' AND VT_REC_EARS = 'Both Ears'
							THEN 'Enter/Keep On OSHA Log - Recordable/Reportable Pending Earwax Removal And Retest For This Employee - Both Ears'
							WHEN COALESCE(VT_LEFT_OSCOPE, INT_LEFT_OSCOPE) = 'B' AND VT_REC_EARS = 'Left Ear'
							THEN 'Enter/Keep On OSHA Log - Recordable/Reportable Pending Earwax Removal And Retest For This Employee - Left Ear'
							WHEN COALESCE(VT_RIGHT_OSCOPE, INT_RIGHT_OSCOPE) = 'B' AND VT_REC_EARS = 'Right Ear'
							THEN 'Enter/Keep On OSHA Log - Recordable/Reportable Pending Earwax Removal And Retest For This Employee - Right Ear'
					
					------ New Simplify Shift Followup Verbiage
					ELSE
						CASE WHEN REG_AGENCY = 'MSHA' 
							 THEN 'Retest Needed - Reportable - ' + VT_REC_EARS 
							 ELSE 'Enter/Keep On OSHA Log - Recordable Pending Retest - ' + VT_REC_EARS END END
					 END AS VT_STATUS

				--=========================================================================================================================
				, RT_TEST_TYPE
				, CASE WHEN RT_RESULT_SHORT = 'NA' THEN 'N/A' ELSE CONVERT(VARCHAR, RT_TEST_DT, 101) END AS RT_TEST_DT
				, RT_L_STS
				, RT_R_STS
				, RT_L_PR
				, RT_R_PR
				, RT_RESULT_SHORT
				, RT_RESULT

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

					WHEN RT_RESULT_SHORT = 'REC' THEN
					-- Otoscope Blockage verbiage
						CASE WHEN RT_RESULT_SHORT = 'REC' AND COALESCE(RT_LEFT_OSCOPE, VT_LEFT_OSCOPE, INT_LEFT_OSCOPE) = 'B' AND COALESCE(RT_RIGHT_OSCOPE, VT_RIGHT_OSCOPE, INT_RIGHT_OSCOPE) = 'B' AND RT_REC_EARS = 'Both Ears'
							THEN 'Enter/Keep On OSHA Log - Recordable/Reportable Pending Earwax Removal And Retest For This Employee - Both Ears'
							WHEN RT_RESULT_SHORT = 'REC' AND COALESCE(RT_LEFT_OSCOPE, VT_LEFT_OSCOPE, INT_LEFT_OSCOPE) = 'B' AND RT_REC_EARS = 'Left Ear'
							THEN 'Enter/Keep On OSHA Log - Recordable/Reportable Pending Earwax Removal And Retest For This Employee - Left Ear'
							WHEN RT_RESULT_SHORT = 'REC' AND COALESCE(RT_RIGHT_OSCOPE, VT_RIGHT_OSCOPE, INT_RIGHT_OSCOPE) = 'B' AND RT_REC_EARS = 'Right Ear'
							THEN 'Enter/Keep On OSHA Log - Recordable/Reportable Pending Earwax Removal And Retest For This Employee - Right Ear'

					ELSE -- New Simplify Shift Followup Verbiage 
						CASE WHEN REG_AGENCY = 'MSHA' 
							THEN 'Work Relatedness Evaluation Needed - Reportable Confirmed By Retest - ' + RT_REC_EARS
							ELSE 'Enter/Keep On OSHA Log - Recordable Confirmed By Retest - Pending Work Relatedness Evaluation (WRE) - ' + RT_REC_EARS END END

					--+ Char(13) + Char(10) + '*Complete Recordable Shift Questionnaire (Both Employer And Employee Portion) And Submit To Examinetics'
					--+ Char(13) + Char(10) + '*Submit both to Examinetics' 
					END AS RT_STATUS

				, CASE WHEN RT_RESULT_SHORT IN ('STS', 'REC') OR (VT_RESULT_SHORT IN ('STS', 'REC') AND RT_RESULT_SHORT IS NULL) THEN 1 ELSE 0 END AS PENDING_RETEST
				, COALESCE(RB_FLAG, 0)		AS RB_FLAG
				, COALESCE(RB_FLAG_BOTH, 0) AS RB_FLAG_BOTH
				, COALESCE(RB_FLAG_LEFT, 0) AS RB_FLAG_LEFT
				, COALESCE(RB_FLAG_RIGHT, 0) AS RB_FLAG_RIGHT
				, COALESCE(RT_TEST_DT, VT_TEST_DT, INT_TEST_DT) AS PARM_TESTDATETIME
		FROM
		(
			SELECT	IT.ORG2_ID
					, O2.Name AS ORG2_NAME
					, IT.ORG9_ID
					, O9.Name AS ORG9_NAME
					, IT.PATIENT_ID
					, IT.EMPLOYEE_ID
					, COALESCE(NULLIF(P.SecondID, ''), P.InternalID) AS USE_ID_VALUE
					, LEFT(LTRIM(RTRIM(P.LastName)), 1) + LOWER(RIGHT(LTRIM(RTRIM(P.LastName)), LEN(LTRIM(RTRIM(P.LastName))) - 1)) + ', ' + LEFT(LTRIM(RTRIM(P.FirstName)), 1) + LOWER(RIGHT(LTRIM(RTRIM(P.FirstName)), LEN(LTRIM(RTRIM(P.FirstName))) - 1))  AS LNF_NAME
					, IT.REG_AGENCY
					, P.Job AS JOBPOSITION
					, P.Department AS DEPT
					, IT.EVENT_ID
					, COALESCE(RT.TWA, VT.TWA, IT.TWA) AS TWA
					, IT.INT_TEST_TYPE
					, IT.INT_TEST_DT	
					, IT.INT_L_STS
					, IT.INT_R_STS
					, IT.INT_L_PR
					, IT.INT_R_PR
					, IT.LEFT_OSCOPE AS INT_LEFT_OSCOPE
					, IT.RIGHT_OSCOPE AS INT_RIGHT_OSCOPE
					, VT.VT_TEST_TYPE
					, VT.VT_TEST_DT
					, VT.VT_L_STS
					, VT.VT_R_STS
					, VT.VT_L_PR
					, VT.VT_R_PR
					, VT.LEFT_OSCOPE AS VT_LEFT_OSCOPE
					, VT.RIGHT_OSCOPE AS VT_RIGHT_OSCOPE
					, RT.RT_TEST_TYPE
					, RT.RT_TEST_DT
					, RT.RT_L_STS
					, RT.RT_R_STS
					, RT.RT_L_PR
					, RT.RT_R_PR
					, RT.LEFT_OSCOPE AS RT_LEFT_OSCOPE
					, RT.RIGHT_OSCOPE AS RT_RIGHT_OSCOPE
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
								OR (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL)
							THEN 'STS'

						-- 'Recordable - Repealed By Validation'
						WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'REC_REP'
				
						-- 'Recordable - Confirmed By Validation'
						-- 'Recordable - Test Not Done By Examinetics'
						-- 'Recordable - Validation Not Conducted'
						WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
								OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL)
							THEN 'REC'
						END AS VT_RESULT_SHORT

					, CASE WHEN (VT_L_PR = 1 AND VT_R_PR = 1)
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
							THEN 'Right Ear' END AS VT_REC_EARS

					, CASE --'STS Only - Repealed By Validation'
						WHEN ((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) 
								AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'STS Only - Repealed By Validation'

						-- 'STS Only - Confirmed By Validation'
						WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0)))
								OR ((((INT_L_STS = 1 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_STS = 1 AND COALESCE(RB_FLAG_RIGHT, 0) > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND (VT_L_STS = 0 AND VT_R_STS = 0))
							THEN 'STS Only - Confirmed By Validation'

						-- 'STS Only - Validation Not Conducted'
						WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL)
							THEN 'STS Only - Validation Not Conducted'

						-- 'Recordable - Repealed By Validation'
						WHEN (INT_L_PR = 1 OR INT_R_PR = 1) AND ((VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) = 0) AND (VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) = 0))
							THEN 'Recordable - Repealed By Validation'
				
						-- 'Recordable - Confirmed By Validation'
						WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND COALESCE(RB_FLAG_LEFT, 0) > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND COALESCE(RB_FLAG_RIGHT, 0) > 0))
							THEN 'Recordable - Confirmed By Validation'

						-- 'Recordable - Validation Not Conducted'
						WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL)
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

				, CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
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
					THEN 'Right Ear' END AS RT_REC_EARS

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
							THEN 'Not Needed' END AS RT_RESULT
				, @PARM_PAGE - (ROW_NUMBER() OVER (ORDER BY P.LastName + ', ' + P.FirstName, IT.INT_TEST_DT) * .25) AS ROW_HEIGHT
			FROM #TBL_INITIAL IT
				INNER JOIN dbo.PATIENT_DATA P ON P.ID = IT.PATIENT_ID
				INNER JOIN dbo.CLIENT_DATA O2 ON O2.ID = IT.ORG2_ID
				LEFT OUTER JOIN dbo.CLIENT_FACILITY O9 ON O9.ID = IT.ORG9_ID
				LEFT OUTER JOIN #TBL_RB_FLAG RB ON RB.PATIENT_ID = IT.PATIENT_ID
				LEFT OUTER JOIN #TBL_VAL VT ON VT.PATIENT_ID = IT.PATIENT_ID
												AND VT.INT_TEST_DT = IT.INT_TEST_DT
				LEFT OUTER JOIN #TBL_RETEST RT ON RT.PATIENT_ID = IT.PATIENT_ID
												AND RT.INT_TEST_DT = IT.INT_TEST_DT
		) FINAL
	) X
	WHERE PENDING_RETEST > 0
	ORDER BY ORG9_NAME
			, LNF_NAME
END
ELSE
BEGIN
	SELECT	NULL AS FINAL_REVIEW_STATUS
			, NULL AS ROW_HEIGHT
			, @PARM_CLIENTID AS ORG2_ID
			, (SELECT [Name] FROM dbo.CLIENT_DATA WHERE ID = @PARM_CLIENTID) AS ORG2_NAME
			, @PARM_FACILITYID AS ORG9_ID
			, (SELECT [Name] FROM dbo.CLIENT_FACILITY WHERE ID = @PARM_FACILITYID) AS ORG9_NAME
			, NULL AS REG_AGENCY
			, NULL AS EMPLOYEE_ID
			, NULL AS USE_ID_VALUE
			, NULL AS LNF_NAME
			, NULL AS JOBPOSITION
			, NULL AS DEPT
			, @PARM_EVENTID AS EVENT_ID
			, NULL AS TWA
			, NULL AS INT_TEST_TYPE
			, NULL AS INT_TEST_DT
			, NULL AS INT_L_STS
			, NULL AS INT_R_STS
			, NULL AS INT_L_PR
			, NULL AS INT_R_PR
			, NULL AS VT_TEST_TYPE
			, NULL AS VT_TEST_DT
			, NULL AS VT_L_STS
			, NULL AS VT_R_STS
			, NULL AS VT_L_PR
			, NULL AS VT_R_PR
			, NULL AS VT_RESULT_SHORT
			, NULL AS VT_RESULT
			, NULL AS VT_STATUS
			, NULL AS RT_TEST_TYPE
			, NULL AS RT_TEST_DT
			, NULL AS RT_L_STS
			, NULL AS RT_R_STS
			, NULL AS RT_L_PR
			, NULL AS RT_R_PR
			, NULL AS RT_RESULT_SHORT
			, NULL AS RT_RESULT
			, NULL AS RT_STATUS
			, NULL AS RB_FLAG
			, NULL AS RB_FLAG_BOTH
			, NULL AS RB_FLAG_LEFT
			, NULL AS RB_FLAG_RIGHT
			, NULL AS PARM_TESTDATETIME
END
