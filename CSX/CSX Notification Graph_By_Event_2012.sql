
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_BATCHID		VARCHAR(20)
DECLARE @PARM_LANGUAGE		VARCHAR(5)
DECLARE @PARM_AGESHOW		VARCHAR(6)
DECLARE @PARM_COVERLETTER	BIT

SET @PARM_CLIENTID = '110390'
SET @PARM_ONE_FACILITY = '99999'
SET @PARM_EVENTID = '476899' -- UNIT
--SET @PARM_EVENTID = '215636' -- NON UNIT
--SET @PARM_BATCHID = '216870' -- UNIT
--SET @PARM_BATCHID = '476899' -- 6
SET @PARM_LANGUAGE = 'eng'
SET @PARM_AGESHOW = 'HIDE'
SET @PARM_COVERLETTER = 1


IF OBJECT_ID('tempdb..#TBL_EVENTID') IS NOT NULL
    DROP TABLE #TBL_EVENTID

CREATE TABLE #TBL_EVENTID
(
	EMPLOYEE_ID			VARCHAR(25)
	, EVENT_ID			VARCHAR(20)
	, BATCH_ID			VARCHAR(20)
	, TEST_DATE_TIME	DATETIME
	, TEST_TYPE			VARCHAR(5)
)

IF OBJECT_ID('tempdb..#TBL_TESTS') IS NOT NULL
    DROP TABLE #TBL_TESTS

CREATE TABLE #TBL_TESTS
(
	EMPLOYEE_ID			VARCHAR(25)
	, EVENT_ID			VARCHAR(20)
	, BATCH_ID			VARCHAR(20)
	, TEST_DATE_TIME	DATETIME
	, TEST_TYPE			VARCHAR(5)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID			VARCHAR(25)
	, LNF_NAME			VARCHAR(100)
	, EVENT_ID			VARCHAR(20)
	, BATCH_ID			VARCHAR(20)
	, TEST_DATE_TIME	DATETIME
	, T_TEST_TYPE		VARCHAR(5)
	, TEST_TYPE			VARCHAR(5)
	, GENDER			VARCHAR(6)
	, AGE				INT
	, STATUS_ID			INT
	, RPT_ISSUE			INT
)

-- Get list of employees that were tested based off of the base criteria (Client, Facility, Event, Batch)
IF @PARM_EVENTID IS NOT NULL
BEGIN
	INSERT INTO #TBL_EVENTID
		SELECT	EMPLOYEE_ID
				, EVENT_ID
				, BATCH_ID
				, TEST_DATE_TIME
				, TEST_TYPE
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + ' ' + H.TEST_TIME DESC) AS ROWNO
					, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, CASE WHEN NULLIF(P.HOME_ADDRESS, '') IS NULL 
							OR NULLIF(P.HOME_CITY, '')  IS NULL
							OR NULLIF(P.HOME_STATE_PROV, '')  IS NULL
							OR COALESCE(P.HOME_ZIP_PC, '')  IS NULL THEN 0 ELSE 1 END HOME_ADDRESS_ON_FILE
			FROM dbo.HEARING H
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
					OR (COALESCE(H.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
				AND (WO_No = @PARM_EVENTID OR (LEFT(@PARM_EVENTID, 1) = 'B' AND B.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', '')))
		) T
		-- Audiology wants to see notification graphs for all the tests for all the participants (Except if Cover Letters is selected) (Ticket 7713)
		WHERE @PARM_COVERLETTER = 0 OR (@PARM_COVERLETTER = 1 AND ROWNO = 1)
			AND (HOME_ADDRESS_ON_FILE = 1 AND @PARM_ADDRESS = 1 OR @PARM_ADDRESS = 0)

	IF @PARM_BATCHID IS NOT NULL
	BEGIN
		INSERT INTO #TBL_TESTS
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE_TIME
					, TEST_TYPE
			FROM #TBL_EVENTID
			WHERE BATCH_ID = @PARM_BATCHID
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_TESTS
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE_TIME
					, TEST_TYPE
			FROM #TBL_EVENTID
	END 
END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO #TBL_TESTS
		SELECT	EMPLOYEE_ID
				, EVENT_ID
				, BATCH_ID
				, TEST_DATE_TIME
				, TEST_TYPE
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + ' ' + H.TEST_TIME DESC) AS ROWNO
					, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, CASE WHEN NULLIF(P.HOME_ADDRESS, '') IS NULL 
							OR NULLIF(P.HOME_CITY, '')  IS NULL
							OR NULLIF(P.HOME_STATE_PROV, '')  IS NULL
							OR COALESCE(P.HOME_ZIP_PC, '')  IS NULL THEN 0 ELSE 1 END HOME_ADDRESS_ON_FILE
			FROM dbo.HEARING H
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
					OR (COALESCE(H.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
				AND B.BATCH_ID = @PARM_BATCHID
		) T
		-- Audiology wants to see notification graphs for all the tests for all the participants (Except if Cover Letters is selected) (Ticket 7713)
		WHERE @PARM_COVERLETTER = 0 OR (@PARM_COVERLETTER = 1 AND ROWNO = 1)
			AND (HOME_ADDRESS_ON_FILE = 1 AND @PARM_ADDRESS = 1 OR @PARM_ADDRESS = 0)
END

--SELECT * FROM #TBL_TESTS

IF @PARM_COVERLETTER  = 0
BEGIN
	INSERT INTO #TBL_FINAL
		SELECT	T.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, T.EVENT_ID
				, T.BATCH_ID
				, T.TEST_DATE_TIME
				, 'C' AS T_TEST_TYPE
				, T.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, T.TEST_DATE_TIME - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 0 AS STATUS_ID
				, NULL AS RPT_ISSUE
		FROM #TBL_TESTS T
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
END
ELSE 
IF @PARM_COVERLETTER  = 1
BEGIN
	-- LHI and Keyed Data
--===================================================================================================================================
-- Insert STS with Medical Review Issues Type_ID IN (21, 30, 49, 57, 58) that were completed (RPT_ISSUE = 6)
--===================================================================================================================================
/*
21 - Additional Testing Referral
30 - Retest
49 - Recordable/reportable pending additional information
57 - Recordable/reportable pending receipt of retest
58 - Recordable/reportable pending receipt of valid retest
*/
	INSERT INTO #TBL_FINAL
		SELECT	T.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, T.EVENT_ID
				, T.BATCH_ID
				, T.TEST_DATE_TIME
				, 'C' AS T_TEST_TYPE
				, T.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, T.TEST_DATE_TIME - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 1 AS STATUS_ID
				, 6 AS RPT_ISSUE
		FROM #TBL_TESTS T
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = T.EMPLOYEE_ID
										AND EH.TEST_DATE + EH.TEST_TIME = T.TEST_DATE_TIME 
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssues MR ON MR.EMPLOYEE_ID = T.EMPLOYEE_ID 
														AND MR.TEST_DATE + MR.TEST_TIME = T.TEST_DATE_TIME 
			LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = T.EMPLOYEE_ID 
															AND MRF.TEST_DATE + MR.TEST_TIME = T.TEST_DATE_TIME 
															AND MRF.Review_Issue_ID = MR.Issue_ID
		WHERE (COALESCE(EH.Left_STS, 0) <> 0 OR COALESCE(EH.Right_STS, 0) <> 0)
			AND MR.Type_ID IN (21, 30, 49, 57, 58)
			AND MRF.Review_Action = 2
			AND MRF.Review_Status = 2

--===================================================================================================================================
--  Insert STS Remaining Information (RPT_ISSUE = 1)
--===================================================================================================================================
	INSERT INTO #TBL_FINAL
		SELECT	T.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, T.EVENT_ID
				, T.BATCH_ID
				, T.TEST_DATE_TIME
				, 'C' AS T_TEST_TYPE
				, T.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, T.TEST_DATE_TIME  - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 1 AS STATUS_ID
				, 1 AS RPT_ISSUE
		FROM #TBL_TESTS T
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = T.EMPLOYEE_ID
										AND EH.TEST_DATE + EH.TEST_TIME = T.TEST_DATE_TIME 
			INNER JOIN dbo.PERSONNEL P on P.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE (COALESCE(EH.Left_STS, 0) <> 0 OR COALESCE(EH.Right_STS, 0) <> 0)
			AND T.EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID FROM #TBL_FINAL)

--===================================================================================================================================
-- Insert No STS with Medical Review Issues Type_ID in (21, 30) that were completed (RPT_ISSUE = 5)
--===================================================================================================================================
	INSERT INTO #TBL_FINAL
		SELECT	T.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, T.EVENT_ID
				, T.BATCH_ID
				, T.TEST_DATE_TIME
				, 'C' AS T_TEST_TYPE
				, T.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, T.TEST_DATE_TIME - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 1 AS STATUS_ID
				, 5 AS RPT_ISSUE
		FROM #TBL_TESTS T
			INNER JOIN dbo.PERSONNEL P on P.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssues MR ON MR.EMPLOYEE_ID = T.EMPLOYEE_ID 
														AND MR.TEST_DATE + MR.TEST_TIME = T.TEST_DATE_TIME 
			LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = T.EMPLOYEE_ID 
															AND MRF.TEST_DATE + MR.TEST_TIME = T.TEST_DATE_TIME 
															AND MRF.Review_Issue_ID = MR.Issue_ID
			WHERE MR.Type_ID IN (21, 30)
				AND MRF.Review_Action = 2
				AND MRF.Review_Status = 2
				AND T.EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID FROM #TBL_FINAL)			

--===================================================================================================================================
-- Insert Medical Review Issues Type_ID IN (1, 2, 3, 4, 9, 10, 36, 46, 50) that were completed (RPT_ISSUE = 2)
--===================================================================================================================================
/*
 1 - Medical Evaluation
 2 - Asymmetrical Loss (New): Retest Recommended
 3 - Medical Evaluation, Second Notice
 4 - Asymmetric Loss, Second Notice
 9 - Otoscopic Problem
10 - Otoscopic Blockage
36 - Asymmetrical Loss (Longstanding) : Medical Evaluation Recommended
46 - Progressive Low Frequency loss
50 - Second Completed Medical Evaluation Override
*/	INSERT INTO #TBL_FINAL
		SELECT	T.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, T.EVENT_ID
				, T.BATCH_ID
				, T.TEST_DATE_TIME
				, 'C' AS T_TEST_TYPE
				, T.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, T.TEST_DATE_TIME - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 1 AS STATUS_ID
				, 2 AS RPT_ISSUE
		FROM #TBL_TESTS T
			INNER JOIN dbo.PERSONNEL P on P.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssues MR ON MR.EMPLOYEE_ID = T.EMPLOYEE_ID 
													AND MR.TEST_DATE + MR.TEST_TIME = T.TEST_DATE_TIME 
			LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = T.EMPLOYEE_ID 
															AND MRF.TEST_DATE + MR.TEST_TIME = T.TEST_DATE_TIME 
															AND MRF.Review_Issue_ID = MR.Issue_ID
		WHERE MR.Type_ID IN (1, 2, 3, 4, 9, 10, 36, 46, 50)
			AND MRF.Review_Action = 2
			AND MRF.Review_Status = 2
			AND T.EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID FROM #TBL_FINAL)

--===================================================================================================================================
--  Insert remaining tests (RPT_ISSUE IS NULL, will update later)
--===================================================================================================================================
	INSERT INTO #TBL_FINAL
		SELECT	T.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, T.EVENT_ID
				, T.BATCH_ID
				, T.TEST_DATE_TIME
				, 'C' AS T_TEST_TYPE
				, T.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, T.TEST_DATE_TIME - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 1 AS STATUS_ID
				, NULL AS RPT_ISSUE
		FROM #TBL_TESTS T
			INNER JOIN dbo.PERSONNEL P on P.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.SOURCE_TYPE <> 'UNIT'
			AND T.EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID FROM #TBL_FINAL)
	END

--SELECT * FROM #TBL_FINAL ORDER BY LNF_NAME
--===================================================================================================================================
--  Create final report
--===================================================================================================================================
/*
32 - Not Recordable/Reportable based on Examinetics determination
34 - Not recordable/reportable based on outside determination
39 - Workplace Noise Exposure Insufficient to Cause Shift
47 - Not Recordable/Reportable due to audiogram configuration
*/
	SELECT	EMPLOYEE_ID
			, LNF_NAME
			, ORG2_ID
			, ORG9_ID
			, EVENT_ID
			, BATCH_ID
			, TEST_DATE_TIME
			, TEST_TYPE
			, GENDER
			, AGE
			, NOISE_EXPOSURE
			, INSTRUMENT_ID
			, PROVIDER_ID
			, ACTIVE_MAKE
			, ACTIVE_MODEL
			, ACTIVE_SERIAL
			, ACTIVE_CALIBRATION
			, ACTIVE_OHS
			, FINAL_LEFT_STS
			, FINAL_RIGHT_STS
			, FINAL_LEFT_RECORDABLE
			, FINAL_RIGHT_RECORDABLE
			, Age_Correction_Applied
			, LEFT_LOW_LOSS
			, RIGHT_LOW_LOSS
			, LEFT_HIGH_LOSS
			, RIGHT_HIGH_LOSS
			, LEFT_OSCOPE
			, RIGHT_OSCOPE
			, LEFT_OSCOPE_TRANS
			, RIGHT_OSCOPE_TRANS
			, STATUS_ID
			, CASE WHEN @PARM_COVERLETTER = 0 THEN RPT_ISSUE ELSE
				CASE WHEN RPT_ISSUE IS NULL AND (LEFT_HIGH_LOSS <> 'Normal' OR RIGHT_HIGH_LOSS <> 'Normal') THEN 3 
					WHEN RPT_ISSUE IS NULL AND RIGHT_HIGH_LOSS = 'Normal' AND RIGHT_HIGH_LOSS = 'Normal' THEN 4 
					ELSE RPT_ISSUE END END AS RPT_ISSUE
FROM
(
	SELECT	T.EMPLOYEE_ID
			, T.LNF_NAME
			, H.ORG2_ID
			, H.ORG9_ID
			, T.EVENT_ID
			, T.BATCH_ID
			, T.TEST_DATE_TIME
			, T.TEST_TYPE
			, T.GENDER
			, T.AGE
			, H.NOISE_EXPOSURE
			, H.INSTRUMENT_ID
			, H.PROVIDER_ID
			, REPLACE(H.T0, '|', ', ') AS ACTIVE_MAKE
			, I.MAKE_MODEL AS ACTIVE_MODEL
			, I.SERIAL_NUMBER AS ACTIVE_SERIAL
			, COALESCE(I1.ACTIVE_CALIBRATION, H.D1) AS ACTIVE_CALIBRATION
			, REPLACE(H.T1, '|', ', ') AS ACTIVE_OHS
			, CASE WHEN COALESCE (EH.Left_STS, 0) <> 0 THEN 'Yes' ELSE 'No' END AS FINAL_LEFT_STS
			, CASE WHEN COALESCE (EH.Right_STS, 0) <> 0 THEN 'Yes' ELSE 'No' END AS FINAL_RIGHT_STS
			, CASE WHEN REVIEW_ISSUES <> 0 THEN 'No' ELSE CASE WHEN COALESCE (EH.Left_PR, 0) <> 0 THEN 'Yes' ELSE 'No' END END AS FINAL_LEFT_RECORDABLE
			, CASE WHEN REVIEW_ISSUES <> 0 THEN 'No' ELSE CASE WHEN COALESCE (EH.Right_PR, 0) <> 0 THEN 'Yes' ELSE 'No' END END AS FINAL_RIGHT_RECORDABLE
			, EH.Age_Correction_Applied
			, CASE 
				-- Slight Loss Hearing
				WHEN (COALESCE(H.LEFT_500HZ, 0) + COALESCE(H.LEFT_1KHZ, 0) + COALESCE(H.LEFT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0)) / 4 < 27 
					AND (COALESCE(H.LEFT_500HZ, 0) >= 40 OR COALESCE(H.LEFT_1KHZ, 0) >= 40 OR COALESCE(H.LEFT_2KHZ, 0) >= 40 OR COALESCE(H.LEFT_3KHZ, 0) >= 40) THEN 'Slight'
				-- Normal Hearing
				WHEN (COALESCE(H.LEFT_500HZ, 0) + COALESCE(H.LEFT_1KHZ, 0) + COALESCE(H.LEFT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0)) / 4 < 27 THEN 'Normal'
				-- Mild Loss Hearing
				WHEN (COALESCE(H.LEFT_500HZ, 0) + COALESCE(H.LEFT_1KHZ, 0) + COALESCE(H.LEFT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0)) / 4 < 41 THEN 'Mild'
				-- Moderate Loss Hearing
				WHEN (COALESCE(H.LEFT_500HZ, 0) + COALESCE(H.LEFT_1KHZ, 0) + COALESCE(H.LEFT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0)) / 4 < 71 THEN 'Moderate'
				-- Severe Loss Hearing
				WHEN (COALESCE(H.LEFT_500HZ, 0) + COALESCE(H.LEFT_1KHZ, 0) + COALESCE(H.LEFT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0)) / 4 <= 90 THEN 'Severe'
				-- Severe Loss Hearing
				ELSE 'Profound' END AS LEFT_LOW_LOSS
			, CASE 
				-- Slight Loss Hearing
				WHEN (COALESCE(H.RIGHT_500HZ, 0) + COALESCE(H.RIGHT_1KHZ, 0) + COALESCE(H.RIGHT_2KHZ, 0) + COALESCE(H.RIGHT_3KHZ, 0)) / 4 < 27 
					AND (COALESCE(H.RIGHT_500HZ, 0) >= 40 OR COALESCE(H.RIGHT_1KHZ, 0) >= 40 OR COALESCE(H.RIGHT_2KHZ, 0) >= 40 OR COALESCE(H.RIGHT_3KHZ, 0) >= 40) THEN 'Slight'
				-- Normal Hearing
				WHEN (COALESCE(H.RIGHT_500HZ, 0) + COALESCE(H.RIGHT_1KHZ, 0) + COALESCE(H.RIGHT_2KHZ, 0) + COALESCE(H.RIGHT_3KHZ, 0)) / 4 < 27 THEN 'Normal'
				-- Mild Loss Hearing
				WHEN (COALESCE(H.RIGHT_500HZ, 0) + COALESCE(H.RIGHT_1KHZ, 0) + COALESCE(H.RIGHT_2KHZ, 0) + COALESCE(H.RIGHT_3KHZ, 0)) / 4 < 41 THEN 'Mild'
				-- Moderate Loss Hearing
				WHEN (COALESCE(H.RIGHT_500HZ, 0) + COALESCE(H.RIGHT_1KHZ, 0) + COALESCE(H.RIGHT_2KHZ, 0) + COALESCE(H.RIGHT_3KHZ, 0)) / 4 < 71 THEN 'Moderate'
				-- Severe Loss Hearing
				WHEN (COALESCE(H.RIGHT_500HZ, 0) + COALESCE(H.RIGHT_1KHZ, 0) + COALESCE(H.RIGHT_2KHZ, 0) + COALESCE(H.RIGHT_3KHZ, 0)) / 4 <= 90 THEN 'Severe'
				-- Severe Loss Hearing
				ELSE 'Profound' END AS RIGHT_LOW_LOSS
			, CASE 
				-- Slight Loss Hearing
				WHEN (COALESCE(H.LEFT_3KHZ, 0) + COALESCE(H.LEFT_4KHZ, 0) + COALESCE(H.LEFT_6KHZ, 0)) / 3 < 27 
					AND (COALESCE(H.LEFT_3KHZ, 0) >= 40 OR COALESCE(H.LEFT_4KHZ, 0) >= 40 OR COALESCE(H.LEFT_6KHZ, 0) >= 40) THEN 'Slight'
				-- Normal Hearing
				WHEN (COALESCE(H.LEFT_3KHZ, 0) + COALESCE(H.LEFT_4KHZ, 0) + COALESCE(H.LEFT_6KHZ, 0)) / 3 < 27 THEN 'Normal'
				-- Mild Loss Hearing
				WHEN (COALESCE(H.LEFT_3KHZ, 0) + COALESCE(H.LEFT_4KHZ, 0) + COALESCE(H.LEFT_6KHZ, 0)) / 3 < 41 THEN 'Mild'
				-- Moderate Loss Hearing
				WHEN (COALESCE(H.LEFT_3KHZ, 0) + COALESCE(H.LEFT_4KHZ, 0) + COALESCE(H.LEFT_6KHZ, 0)) / 3 < 71 THEN 'Moderate'
				-- Severe Loss Hearing
				WHEN (COALESCE(H.LEFT_3KHZ, 0) + COALESCE(H.LEFT_4KHZ, 0) + COALESCE(H.LEFT_6KHZ, 0)) / 3 <= 90 THEN 'Severe'
				-- Severe Loss Hearing
				ELSE 'Profound' END AS LEFT_HIGH_LOSS
			, CASE 
				-- Slight Loss Hearing
				WHEN (COALESCE(H.RIGHT_3KHZ, 0) + COALESCE(H.RIGHT_4KHZ, 0) + COALESCE(H.RIGHT_6KHZ, 0)) / 3 < 27 
					AND (COALESCE(H.RIGHT_3KHZ, 0) >= 40 OR COALESCE(H.RIGHT_4KHZ, 0) >= 40 OR COALESCE(H.RIGHT_6KHZ, 0) >= 40) THEN 'Slight'
				-- Normal Hearing
				WHEN (COALESCE(H.RIGHT_3KHZ, 0) + COALESCE(H.RIGHT_4KHZ, 0) + COALESCE(H.RIGHT_6KHZ, 0)) / 3 < 27 THEN 'Normal'
				-- Mild Loss Hearing
				WHEN (COALESCE(H.RIGHT_3KHZ, 0) + COALESCE(H.RIGHT_4KHZ, 0) + COALESCE(H.RIGHT_6KHZ, 0)) / 3 < 41 THEN 'Mild'
				-- Moderate Loss Hearing
				WHEN (COALESCE(H.RIGHT_3KHZ, 0) + COALESCE(H.RIGHT_4KHZ, 0) + COALESCE(H.RIGHT_6KHZ, 0)) / 3 < 71 THEN 'Moderate'
				-- Severe Loss Hearing
				WHEN (COALESCE(H.RIGHT_3KHZ, 0) + COALESCE(H.RIGHT_4KHZ, 0) + COALESCE(H.RIGHT_6KHZ, 0)) / 3 <= 90 THEN 'Severe'
				-- Severe Loss Hearing
				ELSE 'Profound' END AS RIGHT_HIGH_LOSS
			, H.LEFT_OSCOPE
			, H.RIGHT_OSCOPE
			, LOSCOPE.Text1 AS LEFT_OSCOPE_TRANS
			, ROSCOPE.Text1 AS RIGHT_OSCOPE_TRANS
			, STATUS_ID
			, CASE WHEN @PARM_COVERLETTER = 0 THEN RPT_ISSUE ELSE
				CASE WHEN RPT_ISSUE IS NULL 
					AND (dbo.uf_EXM_HearingHighStatus(H.LEFT_3KHZ, H.LEFT_4KHZ, H.LEFT_6KHZ, @PARM_LANGUAGE) <> 'Normal' 
						OR dbo.uf_EXM_HearingHighStatus(H.RIGHT_3KHZ, H.RIGHT_4KHZ, H.RIGHT_6KHZ, @PARM_LANGUAGE) <> 'Normal') THEN 3 
				WHEN RPT_ISSUE IS NULL 
					AND (dbo.uf_EXM_HearingHighStatus(H.LEFT_3KHZ, H.LEFT_4KHZ, H.LEFT_6KHZ, @PARM_LANGUAGE) = 'Normal' 
						AND dbo.uf_EXM_HearingHighStatus(H.RIGHT_3KHZ, H.RIGHT_4KHZ, H.RIGHT_6KHZ, @PARM_LANGUAGE) = 'Normal') THEN 4 
				ELSE RPT_ISSUE END END AS RPT_ISSUE
	FROM #TBL_FINAL T
		INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
								AND H.TEST_DATE + H.TEST_TIME = T.TEST_DATE_TIME
		INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID 
								AND EH.TEST_DATE = H.TEST_DATE
								AND EH.TEST_TIME = H.TEST_TIME
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations LOSCOPE ON LOSCOPE.KEY1 = H.LEFT_OSCOPE
															AND LOSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
															AND LOSCOPE.Language_ID = COALESCE(@PARM_LANGUAGE, 'eng')
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations ROSCOPE ON ROSCOPE.KEY1 = H.RIGHT_OSCOPE
															AND ROSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
															AND ROSCOPE.Language_ID = COALESCE(@PARM_LANGUAGE, 'eng')
		LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = H.INSTRUMENT_ID
		LEFT OUTER JOIN
			(
				SELECT	INSTRUMENT_ID
						, MAX(ACTIVITY_DATE) AS ACTIVE_CALIBRATION
				FROM dbo.INSTRACTIVITY
				WHERE CALIBRATED = 'T'
				GROUP BY INSTRUMENT_ID
			) I1 ON I1.INSTRUMENT_ID = H.INSTRUMENT_ID
				AND ACTIVE_CALIBRATION <= T.TEST_DATE_TIME
		LEFT OUTER JOIN
			(
				SELECT	MRI.EMPLOYEE_ID
						, MRI.TEST_DATE + MRI.TEST_TIME AS TEST_DATE_TIME
						, COUNT(MRI.ISSUE_ID) AS REVIEW_ISSUES
				FROM dbo.EXM_MedicalReviewIssues MRI
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
				WHERE MRI.REVIEW_CATEGORY_ID = 15
					AND MRI.Type_ID IN (32, 34, 39, 47)
					AND  MRF.REVIEW_ACTION = 2
				GROUP BY MRI.EMPLOYEE_ID
						, MRI.TEST_DATE + MRI.TEST_TIME
			) R ON R.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND R.TEST_DATE_TIME = T.TEST_DATE_TIME
) F
	ORDER BY LNF_NAME