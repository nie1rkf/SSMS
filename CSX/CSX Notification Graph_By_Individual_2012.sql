
DECLARE @PARM_INTERNALID	VARCHAR(12)
DECLARE @PARM_TESTDATETIME	DATETIME
DECLARE @PARM_AGESHOW		VARCHAR(6)
DECLARE @PARM_COVERLETTER	BIT

SET @PARM_INTERNALID = '2774479'
SET @PARM_TESTDATETIME = '2018-05-04 03:00:00.000'
SET @PARM_AGESHOW = 'HIDE'
SET @PARM_COVERLETTER = 1

/*
2764264		2014-01-14 13:32:00.000 -- 1
14720079	2013-12-27 00:00:00.000	-- 2
2757278		2014-04-02 00:00:00.000	-- 3
14772317	2014-02-28 00:00:00.000 -- 4
2825893		2014-04-08 00:00:00.000 -- 5
2824258		2014-04-02 00:00:00.000	-- 6
*/

DECLARE @VAR_INTERNALID		VARCHAR(12)
SET @VAR_INTERNALID		= @PARM_INTERNALID	

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID			VARCHAR(25)
	, LNF_NAME			VARCHAR(100)
	, EVENT_ID			VARCHAR(20)
	, BATCH_ID			VARCHAR(20)
	, TEST_DATE_TIME	DATETIME
	, TEST_TYPE			VARCHAR(5)
	, GENDER			VARCHAR(6)
	, AGE				INT
	, STATUS_ID			INT
	, RPT_ISSUE			INT
)

IF @PARM_COVERLETTER  = 0
BEGIN
	INSERT INTO #TBL_FINAL
		SELECT	H.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
				, B.BATCH_ID
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
				, H.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, H.TEST_DATE - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 0 AS STATUS_ID
				, NULL AS RPT_ISSUE
		FROM dbo.HEARING H
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		WHERE H.EMPLOYEE_ID = @VAR_INTERNALID
			AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
END
ELSE 
IF @PARM_COVERLETTER  = 1
BEGIN

	DECLARE @VAR_CT INT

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
		SELECT	DISTINCT H.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
				, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
				, B.BATCH_ID
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
				, H.TEST_TYPE
				, P.GENDER
				, COALESCE(DATEPART(YEAR, H.TEST_DATE - P.BIRTH_DATE) - 1900, 40) AS AGE
				, 1 AS STATUS_ID
				, 6 AS RPT_ISSUE
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND EH.TEST_DATE = H.TEST_DATE
										AND EH.TEST_TIME = H.TEST_TIME 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssues MR ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
														AND MR.TEST_DATE = H.TEST_DATE
														AND MR.TEST_TIME = H.TEST_TIME 
			LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = H.EMPLOYEE_ID 
														AND MRF.TEST_DATE = H.TEST_DATE
														AND MRF.TEST_TIME = H.TEST_TIME 
		WHERE H.EMPLOYEE_ID = @VAR_INTERNALID
			AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
			AND (COALESCE(EH.Left_STS, 0) <> 0 OR COALESCE(EH.Right_STS, 0) <> 0)
			AND MR.Type_ID IN (21, 30, 49, 57, 58)
			AND MRF.Review_Action = 2
			AND MRF.Review_Status = 2

	SET @VAR_CT = (SELECT COUNT(EMPLOYEE_ID) FROM #TBL_FINAL)

	IF @VAR_CT = 0
	BEGIN
--===================================================================================================================================
--  Insert STS Remaining Information (RPT_ISSUE = 1)
--===================================================================================================================================
		INSERT INTO #TBL_FINAL
			SELECT	DISTINCT H.EMPLOYEE_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
					, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, P.GENDER
					, COALESCE(DATEPART(YEAR, H.TEST_DATE - P.BIRTH_DATE) - 1900, 40) AS AGE
					, 1 AS STATUS_ID
					, 1 AS RPT_ISSUE
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P on P.EMPLOYEE_ID = H.EMPLOYEE_ID
			WHERE H.EMPLOYEE_ID = @VAR_INTERNALID
				AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
				AND (COALESCE(EH.Left_STS, 0) <> 0 OR COALESCE(EH.Right_STS, 0) <> 0)

		SET @VAR_CT = (SELECT COUNT(EMPLOYEE_ID) FROM #TBL_FINAL)

	IF @VAR_CT = 0
	BEGIN
--===================================================================================================================================
-- Insert No STS with Medical Review Issues Type_ID in (21, 30) that were completed (RPT_ISSUE = 5)
--===================================================================================================================================
		INSERT INTO #TBL_FINAL
			SELECT	DISTINCT H.EMPLOYEE_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
					, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, P.GENDER
					, COALESCE(DATEPART(YEAR, H.TEST_DATE - P.BIRTH_DATE) - 1900, 40) AS AGE
					, 1 AS STATUS_ID
					, 5 AS RPT_ISSUE
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.EXM_MedicalReviewIssues MR ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
															AND MR.TEST_DATE = H.TEST_DATE
															AND MR.TEST_TIME = H.TEST_TIME 
				LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = H.EMPLOYEE_ID 
															AND MRF.TEST_DATE = H.TEST_DATE
															AND MRF.TEST_TIME = H.TEST_TIME 
			WHERE H.EMPLOYEE_ID = @VAR_INTERNALID
				AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
				AND MR.Type_ID IN (21, 30)
				AND MRF.Review_Action = 2
				AND MRF.Review_Status = 2

	SET @VAR_CT = (SELECT COUNT(EMPLOYEE_ID) FROM #TBL_FINAL)

	IF @VAR_CT = 0
	BEGIN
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
*/
		INSERT INTO #TBL_FINAL
			SELECT	DISTINCT H.EMPLOYEE_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
					, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, P.GENDER
					, COALESCE(DATEPART(YEAR, H.TEST_DATE - P.BIRTH_DATE) - 1900, 40) AS AGE
					, 1 AS STATUS_ID
					, 2 AS RPT_ISSUE
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.EXM_MedicalReviewIssues MR ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
															AND MR.TEST_DATE = H.TEST_DATE
															AND MR.TEST_TIME = H.TEST_TIME 
				LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = H.EMPLOYEE_ID 
															AND MRF.TEST_DATE = H.TEST_DATE
															AND MRF.TEST_TIME = H.TEST_TIME 
			WHERE H.EMPLOYEE_ID = @VAR_INTERNALID
				AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
				AND MR.Type_ID IN (1, 2, 3, 4, 9, 10, 36, 46, 50)
				AND MRF.Review_Action = 2
				AND MRF.Review_Status = 2

	SET @VAR_CT = (SELECT COUNT(EMPLOYEE_ID) FROM #TBL_FINAL)

	IF @VAR_CT = 0
	BEGIN
--===================================================================================================================================
--  Insert remaining tests (RPT_ISSUE IS NULL, will update later)
--===================================================================================================================================
		INSERT INTO #TBL_FINAL
			SELECT	DISTINCT H.EMPLOYEE_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')AS LNF_NAME
					, COALESCE(WO_No, 'B' +  B.BATCH_ID)  AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, P.GENDER
					, COALESCE(DATEPART(YEAR, H.TEST_DATE - P.BIRTH_DATE) - 1900, 40) AS AGE
					, 1 AS STATUS_ID
					, NULL AS RPT_ISSUE
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
			WHERE H.EMPLOYEE_ID = @VAR_INTERNALID
				AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
				AND B.SOURCE_TYPE <> 'UNIT'
		END
	END END END END

--SELECT * FROM @TBL_FINAL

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
			, T.STATUS_ID
			, T.RPT_ISSUE
	FROM #TBL_FINAL T
		INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
								AND H.TEST_DATE + H.TEST_TIME = T.TEST_DATE_TIME
		INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID 
								AND EH.TEST_DATE = H.TEST_DATE
								AND EH.TEST_TIME = H.TEST_TIME
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations LOSCOPE ON LOSCOPE.KEY1 = H.LEFT_OSCOPE
															AND LOSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
															AND LOSCOPE.Language_ID = 'eng'
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations ROSCOPE ON ROSCOPE.KEY1 = H.RIGHT_OSCOPE
															AND ROSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
															AND ROSCOPE.Language_ID = 'eng'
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
