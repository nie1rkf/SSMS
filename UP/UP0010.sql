DECLARE @PARM_INTERNALID	VARCHAR(25)
DECLARE @PARM_TESTDATETIME	DATETIME
DECLARE @PARM_COVERLETTER	INT
DECLARE @PARM_LANGUAGE		VARCHAR(5)

SET @PARM_INTERNALID	= '1904997'
SET @PARM_TESTDATETIME	= '9/3/2026 03:00'
SET @PARM_COVERLETTER	= 1
SET @PARM_LANGUAGE		= 'eng'

DECLARE @PARM_XID	VARCHAR(25)
SET @PARM_XID		= @PARM_INTERNALID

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
		WHERE H.EMPLOYEE_ID = @PARM_XID
			AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
END
ELSE 
IF @PARM_COVERLETTER IN (1, 2)
BEGIN

	DECLARE @VAR_CT INT

	-- LHI and Keyed Data
--===================================================================================================================================
-- Insert STS with Medical Review Issues Type_ID IN (16, 21, 30, 49, 57, 58) that were completed (RPT_ISSUE = 5) 5-STS Needs Retest Letter
-- Insert STS with Medical Review Issues Type_ID IN (16, 30) that were completed (RPT_ISSUE = 6) 6-Retest & Incomplete Test Letter
--===================================================================================================================================
/*
16 - Incomplete Test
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
				, CASE WHEN MR.Type_ID IN (21, 49, 57, 58) THEN 5 
						WHEN MR.Type_ID IN (16, 30) THEN 6 END AS RPT_ISSUE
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
		WHERE H.EMPLOYEE_ID = @PARM_XID
			AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
			--AND (COALESCE(EH.Left_STS, 0) <> 0 OR COALESCE(EH.Right_STS, 0) <> 0)
			AND MR.Type_ID IN (16, 21, 30, 49, 57, 58)
			AND MRF.Review_Action = 2
			AND MRF.Review_Status = 2

	SET @VAR_CT = (SELECT COUNT(EMPLOYEE_ID) FROM #TBL_FINAL)

	IF @VAR_CT = 0
	BEGIN
--===================================================================================================================================
--  Insert STS Remaining Information (RPT_ISSUE = 1) 1-STS No Retest Needed letter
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
			WHERE H.EMPLOYEE_ID = @PARM_XID
				AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
				AND (COALESCE(EH.Left_STS, 0) <> 0 OR COALESCE(EH.Right_STS, 0) <> 0)

		SET @VAR_CT = (SELECT COUNT(EMPLOYEE_ID) FROM #TBL_FINAL)

	IF @VAR_CT = 0
	BEGIN
--===================================================================================================================================
-- Insert Medical Review Issues Type_ID IN (1, 2, 3, 4, 9, 10, 36, 46, 50) that were completed (RPT_ISSUE = 2) 2-No Shift - Medical Referral Letter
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
			WHERE H.EMPLOYEE_ID = @PARM_XID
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
			WHERE H.EMPLOYEE_ID = @PARM_XID
				AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
				AND B.SOURCE_TYPE <> 'UNIT'
	END END END END

--SELECT * FROM #TBL_FINAL

--===================================================================================================================================
--  Main Report
--===================================================================================================================================
SELECT	EMPLOYEE_ID
		, ORG2_ID
		, ORG9_ID
		, EVENT_ID
		, BATCH_ID
		, TEST_DATE_TIME
		, GENDER
		, AGE
		, TEST_TYPE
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
			CASE WHEN RPT_ISSUE IS NULL AND (LEFT_HIGH_LOSS <> 'Normal' OR RIGHT_HIGH_LOSS <> 'Normal') THEN 3	-- 3-No Shift - Hearing Loss Letter
				WHEN RPT_ISSUE IS NULL AND RIGHT_HIGH_LOSS = 'Normal' AND RIGHT_HIGH_LOSS = 'Normal' THEN 4		-- 4-No Shift - Normal Hearing Letter
				ELSE RPT_ISSUE END END AS RPT_ISSUE
FROM
(
	SELECT	T.EMPLOYEE_ID
			, H.ORG2_ID
			, H.ORG9_ID
			, T.EVENT_ID
			, T.BATCH_ID
			, T.TEST_DATE_TIME
			, T.GENDER
			, T.AGE
			, T.TEST_TYPE
			, H.NOISE_EXPOSURE
			, H.INSTRUMENT_ID
			, H.PROVIDER_ID
			, REPLACE(H.T0,'|',', ') AS ACTIVE_MAKE
			, I.MAKE_MODEL AS ACTIVE_MODEL		
			, I.SERIAL_NUMBER AS ACTIVE_SERIAL
			, COALESCE((SELECT ACTIVE_CALIBRATION FROM dbo.uf_EXM_InstrumentDetails(H.INSTRUMENT_ID, NULL, H.TEST_DATE + H.TEST_TIME)), H.D1) AS ACTIVE_CALIBRATION
			, REPLACE(H.T1,'|',', ') AS ACTIVE_OHS
			, CASE WHEN COALESCE(Left_STS, 0) <> 0 THEN 'Yes' ELSE 'No' END AS FINAL_LEFT_STS
			, CASE WHEN COALESCE(Right_STS, 0) <> 0 THEN 'Yes' ELSE 'No' END AS FINAL_RIGHT_STS
			, CASE WHEN REVIEW_ISSUES <> 0 THEN 'No' ELSE CASE WHEN COALESCE(Left_PR, 0) <> 0 THEN 'Yes' ELSE 'No' END END AS FINAL_LEFT_RECORDABLE
			, CASE WHEN REVIEW_ISSUES <> 0 THEN 'No' ELSE CASE WHEN COALESCE(Right_PR, 0) <> 0 THEN 'Yes' ELSE 'No' END END AS FINAL_RIGHT_RECORDABLE
			, EH.Age_Correction_Applied
			, dbo.uf_EXM_HearingLowStatus(H.LEFT_500HZ, H.LEFT_1KHZ, H.LEFT_2KHZ, H.LEFT_3KHZ, @PARM_LANGUAGE) AS LEFT_LOW_LOSS
			, dbo.uf_EXM_HearingLowStatus(H.RIGHT_500HZ, H.RIGHT_1KHZ, H.RIGHT_2KHZ, H.RIGHT_3KHZ, @PARM_LANGUAGE) AS RIGHT_LOW_LOSS
			, dbo.uf_EXM_HearingHighStatus(H.LEFT_3KHZ, H.LEFT_4KHZ, H.LEFT_6KHZ, @PARM_LANGUAGE) AS LEFT_HIGH_LOSS
			, dbo.uf_EXM_HearingHighStatus(H.RIGHT_3KHZ, H.RIGHT_4KHZ, H.RIGHT_6KHZ, @PARM_LANGUAGE) AS RIGHT_HIGH_LOSS
			, H.LEFT_OSCOPE
			, H.RIGHT_OSCOPE
			, LOSCOPE.Text1 AS LEFT_OSCOPE_TRANS
			, ROSCOPE.Text1	AS RIGHT_OSCOPE_TRANS
			, T.STATUS_ID
			, T.RPT_ISSUE
	FROM #TBL_FINAL T
		INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
									AND H.TEST_DATE + H.TEST_TIME = T.TEST_DATE_TIME
		INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
									AND EH.TEST_DATE = H.TEST_DATE
									AND EH.TEST_TIME = H.TEST_TIME
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations LOSCOPE ON LOSCOPE.KEY1 = H.LEFT_OSCOPE
													AND LOSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
													AND LOSCOPE.Language_ID = COALESCE(@PARM_LANGUAGE, 'eng')
		LEFT OUTER JOIN dbo.EXM_LanguageTranslations ROSCOPE ON ROSCOPE.KEY1 = H.RIGHT_OSCOPE
													AND ROSCOPE.TABLE_NAME = 'OTOSCOPE_RESULT'
													AND ROSCOPE.Language_ID = COALESCE(@PARM_LANGUAGE, 'eng')
		LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = H.INSTRUMENT_ID

		LEFT OUTER JOIN
			(
				SELECT MRI.EMPLOYEE_ID
					, MRI.TEST_DATE
					, MRI.TEST_TIME
					, COUNT(ISSUE_ID) AS REVIEW_ISSUES 
				FROM dbo.EXM_MedicalReviewIssues MRI
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
				WHERE MRI.REVIEW_CATEGORY_ID = '15'
					AND Type_ID IN (32, 34, 39, 47)
					AND REVIEW_ACTION = '2'
				GROUP BY MRI.EMPLOYEE_ID
						, MRI.TEST_DATE
						, MRI.TEST_TIME
			) R ON R.EMPLOYEE_ID = H.EMPLOYEE_ID
				AND R.TEST_DATE = H.TEST_DATE
				AND R.TEST_TIME = H.TEST_TIME
) X