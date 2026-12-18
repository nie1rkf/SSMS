
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_BATCHID		VARCHAR(20)
DECLARE @PARM_EMPLOYSTATUS	VARCHAR(20)
DECLARE @PARM_STS			BIT
DECLARE @PARM_REC			BIT
DECLARE @PARM_OTO			BIT
DECLARE @PARM_MED			BIT
DECLARE @PARM_ASYM			BIT
DECLARE @PARM_RETEST		BIT
DECLARE @PARM_AREF			BIT
DECLARE @PARM_HIGH			BIT
DECLARE @PARM_OTHER			BIT


SET @PARM_CLIENTID = '103145'
SET @PARM_FACILITYID = '213059'
SET @PARM_ONE_FACILITY = '9999'
--SET @PARM_EVENTID = '428105'
--SET @PARM_BATCHID = '264506'
SET @PARM_START = '1/1/2019'
SET @PARM_STOP	= '11/28/2019'
SET @PARM_STS = 1
SET @PARM_REC = 1
SET @PARM_OTO = 1
SET @PARM_MED = 1
SET @PARM_ASYM = 1
SET @PARM_RETEST = 1
SET @PARM_AREF = 1
SET @PARM_HIGH = 1
SET @PARM_OTHER = 1

IF OBJECT_ID('tempdb..#TBL_MRT') IS NOT NULL
	DROP TABLE #TBL_MRT

CREATE TABLE #TBL_MRT
(
	MRT_Type_ID		INT
	, MRT_Message	VARCHAR(100)
	, MRT_Column	VARCHAR(25)
)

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
	EMPLOYEE_ID			VARCHAR (25)
	, LNF_NAME			VARCHAR (250)
	, USE_ID			VARCHAR(10)
	, USE_ID_VALUE		VARCHAR(25) 
	, ORG2_ID			VARCHAR(12)
	, ORG9_ID			VARCHAR(12) 
	, BATCH_ID			VARCHAR(20)
	, EVENT_ID			VARCHAR(20) 
	, TEST_DATE			DATETIME 
	, TEST_DATETIME		DATETIME 
	, Type_ID			INT 
	, MRT_Column		VARCHAR(25)
	, EARS_AFFECTED_RAW		VARCHAR(5)
	, Review_Type_Name	VARCHAR (MAX)
)

IF OBJECT_ID('tempdb..#TBL_BATCHID') IS NOT NULL
	DROP TABLE #TBL_BATCHID

CREATE TABLE #TBL_BATCHID
(
	EMPLOYEE_ID			VARCHAR (25)
	, LNF_NAME			VARCHAR (250)
	, USE_ID			VARCHAR(10)
	, USE_ID_VALUE		VARCHAR(25) 
	, ORG2_ID			VARCHAR(12)
	, ORG9_ID			VARCHAR(12) 
	, BATCH_ID			VARCHAR(20)
	, EVENT_ID			VARCHAR(20) 
	, TEST_DATE			DATETIME 
	, TEST_DATETIME		DATETIME 
	, Type_ID			INT 
	, MRT_Column		VARCHAR(25)
	, EARS_AFFECTED_RAW		VARCHAR(5)
	, Review_Type_Name	VARCHAR (MAX)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID			VARCHAR (25)
	, LNF_NAME			VARCHAR (250)
	, USE_ID			VARCHAR(10)
	, USE_ID_VALUE		VARCHAR(25) 
	, ORG2_ID			VARCHAR(12)
	, ORG9_ID			VARCHAR(12) 
	, BATCH_ID			VARCHAR(20)
	, EVENT_ID			VARCHAR(20) 
	, TEST_DATE			DATETIME 
	, TEST_DATETIME		DATETIME 
	, Type_ID			INT 
	, MRT_Column		VARCHAR(25)
	, EARS_AFFECTED_RAW		VARCHAR(5)
	, Review_Type_Name	VARCHAR (MAX)
	, Review_Sort		INT
	, EARS_AFFECTED		VARCHAR(800)
)

INSERT INTO #TBL_MRT (MRT_Type_ID, MRT_Message, MRT_Column)
VALUES	(1, 'Medical Evaluation', 'MED_TAG')
		, (2, 'Asymmetrical Loss (New): Retest Recommended', 'ASYM_TAG')
		, (3, 'Medical Evaluation, Second Notice', 'MED_TAG')
		, (4, 'Asymmetric Loss, Second Notice', 'ASYM_TAG')
		, (5, 'Pre-Existing Loss', 'OTHER_FINAL')
		, (6, 'Noise Notch', 'HIGH_TAG')
		, (7, 'Switched Ears', 'OTHER_FINAL')
		, (8, 'High Frequency', 'HIGH_TAG')
		, (9, 'Otoscopic Problem', 'OTO_TAG')
		, (10, 'Otoscopic Blockage', 'OTO_TAG')
		, (11, 'Better Test', 'OTHER_FINAL')
		, (12, 'Recordable Shift', 'REC_TAG')
		, (13, 'Standard Threshold Shift', 'STS_TAG')
		, (14, 'Change at 2k', 'OTHER_FINAL')
		, (15, 'Inconsistent Test', 'OTHER_FINAL')
		, (16, 'Incomplete Test', 'OTHER_FINAL')
		, (17, 'Progressive noise notch', 'HIGH_TAG')
		, (18, 'Progressive High Frequency loss', 'HIGH_TAG')
		, (19, 'Progressive Change at 2000 Hz', 'HIGH_TAG')
		, (20, 'Standard Threshold Shift with Abnormal Otoscopic Findings', 'OTO_TAG')
		, (20, 'Standard Threshold Shift with Abnormal Otoscopic Findings', 'STS_TAG')
		, (21, 'Additional Testing Referral', 'OTHER_FINAL')
		, (22, 'Dizziness Referral', 'MED_TAG')
		, (23, 'Tinnitus Referral', 'MED_TAG')
		, (24, 'Earaches/Ear Drainage Referral', 'MED_TAG')
		, (25, 'Recurring Shift', 'OTHER_FINAL')
		, (26, 'Work Noise Exposure without Hearing Protection', 'OTHER_FINAL')
		, (27, 'Audiologist Referral', 'AREF_TAG')
		, (28, 'Progressive Loss', 'OTHER_FINAL')
		, (29, 'Gunfire Exposure', 'OTHER_FINAL')
		, (30, 'Retest', 'RETEST_TAG')
		, (31, 'Family Physician', 'MED_TAG')
		, (32, 'Not Recordable/Reportable based on Examinetics determination', 'OTHER_FINAL')
		, (33, 'Abnormal Baseline', 'OTHER_FINAL')
		, (34, 'Not recordable/reportable based on outside determination', 'OTHER_FINAL')
		, (35, 'Noise Notch - Longstanding', 'HIGH_TAG')
		, (36, 'Asymmetrical Loss (Longstanding) : Medical Evaluation Recommended', 'ASYM_TAG')
		, (37, 'Confirmed Recordable Shift', 'REC_TAG')
		, (38, 'Confirmed Standard Threshold Shift (STS)', 'STS_TAG')
		, (39, 'Workplace Noise Exposure Insufficient to Cause Shift', 'OTHER_FINAL')
		, (40, 'Baseline Revised at Client Request', 'OTHER_FINAL')
		, (41, 'Baseline Revison for Rehire - Client Request Denied', 'OTHER_FINAL')
		, (42, 'Recordable Shift Repealed', 'REC_TAG')
		, (43, 'Standard Threshold Shift Repealed', 'STS_TAG')
		, (44, 'Retest - After 30 Days (STS Only)', 'RETEST_TAG')
		, (45, 'Retest - After 30 Days (Recordable Shift)', 'RETEST_TAG')
		, (46, 'Progressive Low Frequency loss', 'MED_TAG')
		, (47, 'Not Recordable/Reportable due to audiogram configuration', 'OTHER_FINAL')
		, (48, 'Work relatedness cannot be ruled out', 'OTHER_FINAL')
		, (49, 'Recordable/reportable pending additional information', 'OTHER_FINAL')
		, (50, 'Second Completed Medical Evaluation Override', 'MED_TAG')
		, (51, 'Invalid Original Baseline', 'OTHER_FINAL')
		, (52, 'Additional Comment', 'OTHER_FINAL')
		, (53, 'Work relatedness was not ruled out (outside source) ', 'OTHER_FINAL')
		, (54, 'Recordable Shift Repealed by Baseline Revision', 'REC_TAG')
		, (55, 'Standard Threshold Shift (STS) Repealed by Baseline Revision', 'STS_TAG')
		, (56, 'Recordable Shift with Abnormal Otoscopic Findings', 'OTO_TAG')
		, (56, 'Recordable Shift with Abnormal Otoscopic Findings', 'REC_TAG')
		, (57, 'Recordable/reportable pending receipt of retest', 'OTHER_FINAL')
		, (58, 'Recordable/reportable pending receipt of valid retest', 'OTHER_FINAL')
		, (59, 'Recordable/reportable pending receipt of workplace noise exposure levels for this employee', 'OTHER_FINAL')
		, (60, 'Recordable/reportable pending earwax removal and retest for this employee', 'OTHER_FINAL')
		, (61, 'Recordable/reportable pending receipt of historical hearing test data for this employee', 'OTHER_FINAL')
		, (62, 'Recordable Shift - Logged', 'OTHER_FINAL')
		, (63, 'Recordable Shift - Did Not Log', 'OTHER_FINAL')

INSERT INTO #TBL_ORG9
	SELECT	COMPANY AS ORG2_ID
			, ORG_ID AS ORG9_ID
	FROM dbo.EXM_ORGINFO
	WHERE COMPANY = @PARM_CLIENTID
		AND ORG_ID IN (@PARM_FACILITYID)

--SELECT * FROM #TBL_ORG9	

IF @PARM_EVENTID IS NOT NULL
BEGIN
	INSERT INTO #TBL_EVENTID 
		SELECT	H.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
				, COALESCE(O9.USE_ID, O2.USE_ID) AS USE_ID
				, CASE WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'EID' THEN SECOND_ID
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'GID' THEN SOCIAL_ID	
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'NONE' THEN ''
						ELSE H.EMPLOYEE_ID END AS USE_ID_VALUE
				, H.ORG2_ID
				, H.ORG9_ID
				, H.BATCH_ID
				, B.WO_No AS EVENT_ID
				, H.TEST_DATE
				, H.TEST_DATE + ' ' + H.TEST_TIME AS TEST_DATETIME
				, MR.Type_ID
				, MRT.MRT_Column
				, CASE MR.Hearing_EARS_AFFECTED
					WHEN 'LEFT' THEN 'Left'
					WHEN 'RIGHT' THEN 'Right'
					ELSE 'Both' END AS EARS_AFFECTED_RAW
				, MRI.Review_Type_Name
		FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
				INNER JOIN dbo.EXM_MedicalReviewIssues MR 
					LEFT OUTER JOIN #TBL_MRT MRT ON MRT.MRT_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = MR.EMPLOYEE_ID 
																AND MR.TEST_DATE = MR.TEST_DATE 
																AND MRF.TEST_TIME = MR.TEST_TIME
																AND MRF.Review_Issue_ID = MR.Issue_ID
																AND MRF.Review_Action = 2
																AND MRF.Review_Status = 2
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRI ON MRI.Review_Type_ID = MR.Type_ID
						ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
							AND MR.TEST_DATE = H.TEST_DATE 
							AND MR.TEST_TIME = H.TEST_TIME	
		WHERE H.ORG2_ID = @PARM_CLIENTID
			AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			AND B.WO_No = @PARM_EVENTID
			AND (P.EMPLOYMENT_STATUS = @PARM_EMPLOYSTATUS OR @PARM_EMPLOYSTATUS IS NULL)

		IF @PARM_BATCHID IS NOT NULL
		BEGIN
			INSERT INTO #TBL_BATCHID
				SELECT	EMPLOYEE_ID
						, LNF_NAME
						, USE_ID
						, USE_ID_VALUE
						, ORG2_ID
						, ORG9_ID
						, BATCH_ID
						, EVENT_ID
						, TEST_DATE
						, TEST_DATETIME
						, Type_ID
						, MRT_Column
						, EARS_AFFECTED_RAW
						, Review_Type_Name
				FROM #TBL_EVENTID
				WHERE  BATCH_ID = @PARM_BATCHID
		END
		ELSE
		BEGIN
			INSERT INTO #TBL_BATCHID
				SELECT	EMPLOYEE_ID
						, LNF_NAME
						, USE_ID
						, USE_ID_VALUE
						, ORG2_ID
						, ORG9_ID
						, BATCH_ID
						, EVENT_ID
						, TEST_DATE
						, TEST_DATETIME
						, Type_ID
						, MRT_Column
						, EARS_AFFECTED_RAW
						, Review_Type_Name
					FROM #TBL_EVENTID
		END

		IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
		BEGIN
			INSERT INTO #TBL_FINAL
				SELECT	EMPLOYEE_ID
						, LNF_NAME
						, USE_ID
						, USE_ID_VALUE
						, ORG2_ID
						, ORG9_ID
						, BATCH_ID
						, EVENT_ID
						, TEST_DATE
						, TEST_DATETIME
						, Type_ID
						, MRT_Column
						, EARS_AFFECTED_RAW
						, Review_Type_Name
						, NULL AS Review_Sort
						, NULL AS EARS_AFFECTED
				FROM #TBL_BATCHID
				WHERE  TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		END
		ELSE
		BEGIN
			INSERT INTO #TBL_FINAL
				SELECT	EMPLOYEE_ID
						, LNF_NAME
						, USE_ID
						, USE_ID_VALUE
						, ORG2_ID
						, ORG9_ID
						, BATCH_ID
						, EVENT_ID
						, TEST_DATE
						, TEST_DATETIME
						, Type_ID
						, MRT_Column
						, EARS_AFFECTED_RAW
						, Review_Type_Name
						, NULL AS Review_Sort
						, NULL AS EARS_AFFECTED
				FROM #TBL_BATCHID
		END

	END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO #TBL_BATCHID 
		SELECT	H.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
				, COALESCE(O9.USE_ID, O2.USE_ID) AS USE_ID
				, CASE WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'EID' THEN SECOND_ID
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'GID' THEN SOCIAL_ID	
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'NONE' THEN ''
						ELSE H.EMPLOYEE_ID END AS USE_ID_VALUE
				, H.ORG2_ID
				, H.ORG9_ID
				, H.BATCH_ID
				, COALESCE(B.WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
				, H.TEST_DATE
				, H.TEST_DATE + ' ' + H.TEST_TIME AS TEST_DATETIME
				, MR.Type_ID
				, MRT.MRT_Column
				, CASE MR.Hearing_EARS_AFFECTED
					WHEN 'LEFT' THEN 'Left'
					WHEN 'RIGHT' THEN 'Right'
					ELSE 'Both' END AS EARS_AFFECTED_RAW
				, MRI.Review_Type_Name
		FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
				INNER JOIN dbo.EXM_MedicalReviewIssues MR 
					INNER JOIN #TBL_MRT MRT ON MRT.MRT_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRI ON MRI.Review_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = MR.EMPLOYEE_ID 
																AND MR.TEST_DATE = MR.TEST_DATE 
																AND MRF.TEST_TIME = MR.TEST_TIME
																AND MRF.Review_Issue_ID = MR.Issue_ID
																AND MRF.Review_Action = 2
																AND MRF.Review_Status = 2
						ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
							AND MR.TEST_DATE = H.TEST_DATE 
							AND MR.TEST_TIME = H.TEST_TIME	
		WHERE H.ORG2_ID = @PARM_CLIENTID
			AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			AND H.BATCH_ID = @PARM_BATCHID 
			AND (P.EMPLOYMENT_STATUS = @PARM_EMPLOYSTATUS OR @PARM_EMPLOYSTATUS IS NULL)

		IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
		BEGIN
			INSERT INTO #TBL_FINAL
				SELECT	EMPLOYEE_ID
						, LNF_NAME
						, USE_ID
						, USE_ID_VALUE
						, ORG2_ID
						, ORG9_ID
						, BATCH_ID
						, EVENT_ID
						, TEST_DATE
						, TEST_DATETIME
						, Type_ID
						, MRT_Column
						, EARS_AFFECTED_RAW
						, Review_Type_Name
						, NULL AS Review_Sort
						, NULL AS EARS_AFFECTED
				FROM #TBL_BATCHID
				WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		END
		ELSE
		BEGIN
			INSERT INTO #TBL_FINAL
				SELECT	EMPLOYEE_ID
						, LNF_NAME
						, USE_ID
						, USE_ID_VALUE
						, ORG2_ID
						, ORG9_ID
						, BATCH_ID
						, EVENT_ID
						, TEST_DATE
						, TEST_DATETIME
						, Type_ID
						, MRT_Column
						, EARS_AFFECTED_RAW
						, Review_Type_Name
						, NULL AS Review_Sort
						, NULL AS EARS_AFFECTED
				FROM #TBL_BATCHID
		END
END
ELSE
BEGIN
	INSERT INTO #TBL_FINAL 
		SELECT	H.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
				, COALESCE(O9.USE_ID, O2.USE_ID) AS USE_ID
				, CASE WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'EID' THEN SECOND_ID
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'GID' THEN SOCIAL_ID	
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'NONE' THEN ''
						ELSE H.EMPLOYEE_ID END AS USE_ID_VALUE
				, H.ORG2_ID
				, H.ORG9_ID
				, H.BATCH_ID
				, COALESCE(B.WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
				, H.TEST_DATE
				, H.TEST_DATE + ' ' + H.TEST_TIME AS TEST_DATETIME
				, MR.Type_ID
				, MRT.MRT_Column
				, CASE MR.Hearing_EARS_AFFECTED
					WHEN 'LEFT' THEN 'Left'
					WHEN 'RIGHT' THEN 'Right'
					ELSE 'Both' END AS EARS_AFFECTED_RAW
				, MRI.Review_Type_Name
				, NULL AS Review_Sort
				, NULL AS EARS_AFFECTED
		FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
				INNER JOIN dbo.EXM_MedicalReviewIssues MR 
					INNER JOIN #TBL_MRT MRT ON MRT.MRT_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRI ON MRI.Review_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = MR.EMPLOYEE_ID 
																AND MR.TEST_DATE = MR.TEST_DATE 
																AND MRF.TEST_TIME = MR.TEST_TIME
																AND MRF.Review_Issue_ID = MR.Issue_ID
																AND MRF.Review_Action = 2
																AND MRF.Review_Status = 2
						ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
							AND MR.TEST_DATE = H.TEST_DATE 
							AND MR.TEST_TIME = H.TEST_TIME	
		WHERE H.ORG2_ID = @PARM_CLIENTID
			AND (H.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9) OR H.ORG9_ID IS NULL)
			AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND (P.EMPLOYMENT_STATUS = @PARM_EMPLOYSTATUS OR @PARM_EMPLOYSTATUS IS NULL)
			AND	((@PARM_STS = 1	AND MRT.MRT_Column = 'STS_TAG')
				OR	(@PARM_REC = 1	AND MRT.MRT_Column = 'REC_TAG')
				OR	(@PARM_OTO = 1	AND MRT.MRT_Column = 'OTO_TAG')
				OR	(@PARM_MED = 1	AND MRT.MRT_Column = 'MED_TAG')
				OR	(@PARM_ASYM = 1	AND MRT.MRT_Column = 'ASYM_TAG')
				OR	(@PARM_RETEST = 1 AND MRT.MRT_Column = 'RETEST_TAG')
				OR	(@PARM_AREF = 1	AND MRT.MRT_Column = 'AREF_TAG')
				OR	(@PARM_HIGH = 1	AND MRT.MRT_Column = 'HIGH_TAG')
				OR	(@PARM_OTHER = 1 AND MRT.MRT_Column = 'OTHER_FINAL'))
END

--SELECT * FROM #TBL_EVENTID order by LNF_NAME
UPDATE #TBL_FINAL
SET  EARS_AFFECTED = CASE	WHEN Type_ID IN (37, 38) THEN 'Conf' + CHAR(10) + CHAR(13) + '(' + EARS_AFFECTED_RAW + ')'		-- STS, REC
							WHEN Type_ID IN (1,2,3,4,6,8,12,13,17,18,19,22,23,24,27,30,31,35,36,44,45,46,50,55,56) THEN EARS_AFFECTED_RAW
							WHEN Type_ID IN (42, 43, 54) THEN 'Repeal' + CHAR(10) + CHAR(13) + '(' + EARS_AFFECTED_RAW + ')'	-- STS, REC
							WHEN Type_ID = 9 THEN 'Problem' + CHAR(10) + CHAR(13) + '(' + EARS_AFFECTED_RAW + ')'		-- OTO
							WHEN Type_ID = 10 THEN 'Blockage' + CHAR(10) + CHAR(13) + '(' + EARS_AFFECTED_RAW + ')'	-- OTO
							WHEN Type_ID = 20 THEN 'Abnormal' + CHAR(10) + CHAR(13) + '(' + EARS_AFFECTED_RAW + ')'	-- OTO
							WHEN Type_ID IN (5,7,11,14,15,16,21,25,26,28,29,32,33,34,39,40,41,47,48,49,51,52,53,57,58,59,60,61,62,63)
							THEN Review_Type_Name + '(' + EARS_AFFECTED_RAW + ')'	END 
	, Review_Sort = CASE	WHEN Type_ID IN (37, 38) THEN 1
							WHEN Type_ID IN (12, 13) THEN 2
							WHEN Type_ID IN (42, 43) THEN 3
							ELSE 1 END

--SELECT	* FROM #TBL_FINAL WHERE EMPLOYEE_ID = '15063933' ORDER BY TEST_DATETIME -- '15063933'
--SELECT * FROM dbo.EXM_MedicalReviewIssues WHERE EMPLOYEE_ID = '15063933' AND Test_Time = '1900-01-01 21:48:00.000'
--====================================================================================================================================================================
SELECT	EMPLOYEE_ID
		, LNF_NAME
		, USE_ID
		, USE_ID_VALUE
		, ORG2_ID
		, ORG9_ID
		, BATCH_ID
		, EVENT_ID
		, TEST_DATETIME
		, [STS_TAG], [REC_TAG], [OTO_TAG], [MED_TAG], [ASYM_TAG], [RETEST_TAG], [AREF_TAG], [HIGH_TAG], [OTHER_FINAL]
FROM
(
	SELECT	X.EMPLOYEE_ID
			, X.LNF_NAME
			, X.USE_ID
			, X.USE_ID_VALUE
			, X.ORG2_ID
			, X.ORG9_ID
			, X.BATCH_ID
			, X.EVENT_ID
			, X.TEST_DATETIME
			, X.MRT_Column
			, X.EARS_AFFECTED
	FROM #TBL_FINAL X
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, TEST_DATETIME
						, MRT_Column
						, MIN(Review_Sort) AS Review_Sort
				FROM #TBL_FINAL
				GROUP BY EMPLOYEE_ID
						, TEST_DATETIME
						, MRT_Column
			) M ON M.EMPLOYEE_ID = X.EMPLOYEE_ID
				AND M.TEST_DATETIME = X.TEST_DATETIME
				AND M.MRT_Column = X.MRT_Column
				AND M.Review_Sort = X.Review_Sort
	--WHERE X.EMPLOYEE_ID = '15063933'-- '15752685'
) T
PIVOT
(
	MAX(EARS_AFFECTED) FOR MRT_Column IN ([STS_TAG], [REC_TAG], [OTO_TAG], [MED_TAG], [ASYM_TAG], [RETEST_TAG], [AREF_TAG], [HIGH_TAG], [OTHER_FINAL])
) P
ORDER BY LNF_NAME, TEST_DATETIME

