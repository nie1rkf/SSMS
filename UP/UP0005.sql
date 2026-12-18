DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)

DECLARE @PARM_EVENTID	VARCHAR(20)
DECLARE @PARM_BATCHID	VARCHAR(20)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_CLIENTID = '100500'
SET @PARM_EVENTID = '348186'

DECLARE @TBL_EVENTID TABLE
(
	EMPLOYEE_ID				VARCHAR(25)
	, LNF_NAME				VARCHAR(250)
	, ORG2_ID				VARCHAR(12)
	, ORG9_ID				VARCHAR(12)
	, EVENT_ID				VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_TIME				DATETIME
	, TEST_DATETIME			DATETIME
	, TEST_TYPE				VARCHAR(10)
	, NOISE_EXPOSURE		DEC(5,1)
	, SOURCE_TYPE			VARCHAR(20)
	, SOURCE_DETAIL			VARCHAR(100)
	, RIGHT_1KHZRT			INT
	, RIGHT_500HZ			INT
	, RIGHT_1KHZ			INT
	, RIGHT_2KHZ			INT
	, RIGHT_3KHZ			INT
	, RIGHT_4KHZ			INT
	, RIGHT_6KHZ			INT
	, RIGHT_8KHZ			INT
	, LEFT_1KHZRT			INT
	, LEFT_500HZ			INT
	, LEFT_1KHZ				INT
	, LEFT_2KHZ				INT
	, LEFT_3KHZ				INT
	, LEFT_4KHZ				INT
	, LEFT_6KHZ				INT
	, LEFT_8KHZ				INT
	, Ears_Affected			VARCHAR(10)
	, Type_ID				INT
	, RPT					VARCHAR(10)
	, Review_Create_Date	DATETIME
	, Review_Type_Name		VARCHAR(100)
	, Current_Text			VARCHAR(MAX)
	, TEST					VARCHAR(10)
	, ReviewComments		VARCHAR(MAX)
	, Review_Action			INT
	, Finding_Status		INT
	, Reviewer_Name			VARCHAR(50)
	, Finding_Date			DATETIME
)

DECLARE @TBL_BATCHID TABLE
(
	EMPLOYEE_ID				VARCHAR(25)
	, LNF_NAME				VARCHAR(250)
	, ORG2_ID				VARCHAR(12)
	, ORG9_ID				VARCHAR(12)
	, EVENT_ID				VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_TIME				DATETIME
	, TEST_DATETIME			DATETIME
	, TEST_TYPE				VARCHAR(10)
	, NOISE_EXPOSURE		DEC(5,1)
	, SOURCE_TYPE			VARCHAR(20)
	, SOURCE_DETAIL			VARCHAR(100)
	, RIGHT_1KHZRT			INT
	, RIGHT_500HZ			INT
	, RIGHT_1KHZ			INT
	, RIGHT_2KHZ			INT
	, RIGHT_3KHZ			INT
	, RIGHT_4KHZ			INT
	, RIGHT_6KHZ			INT
	, RIGHT_8KHZ			INT
	, LEFT_1KHZRT			INT
	, LEFT_500HZ			INT
	, LEFT_1KHZ				INT
	, LEFT_2KHZ				INT
	, LEFT_3KHZ				INT
	, LEFT_4KHZ				INT
	, LEFT_6KHZ				INT
	, LEFT_8KHZ				INT
	, Ears_Affected			VARCHAR(10)
	, Type_ID				INT
	, RPT					VARCHAR(10)
	, Review_Create_Date	DATETIME
	, Review_Type_Name		VARCHAR(100)
	, Current_Text			VARCHAR(MAX)
	, TEST					VARCHAR(10)
	, ReviewComments		VARCHAR(MAX)
	, Review_Action			INT
	, Finding_Status		INT
	, Reviewer_Name			VARCHAR(50)
	, Finding_Date			DATETIME
)

DECLARE @TBL_FINAL TABLE
(
	EMPLOYEE_ID				VARCHAR(25)
	, LNF_NAME				VARCHAR(250)
	, ORG2_ID				VARCHAR(12)
	, ORG9_ID				VARCHAR(12)
	, EVENT_ID				VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_TIME				DATETIME
	, TEST_DATETIME			DATETIME
	, TEST_TYPE				VARCHAR(10)
	, NOISE_EXPOSURE		DEC(5,1)
	, SOURCE_TYPE			VARCHAR(20)
	, SOURCE_DETAIL			VARCHAR(100)
	, RIGHT_1KHZRT			INT
	, RIGHT_500HZ			INT
	, RIGHT_1KHZ			INT
	, RIGHT_2KHZ			INT
	, RIGHT_3KHZ			INT
	, RIGHT_4KHZ			INT
	, RIGHT_6KHZ			INT
	, RIGHT_8KHZ			INT
	, LEFT_1KHZRT			INT
	, LEFT_500HZ			INT
	, LEFT_1KHZ				INT
	, LEFT_2KHZ				INT
	, LEFT_3KHZ				INT
	, LEFT_4KHZ				INT
	, LEFT_6KHZ				INT
	, LEFT_8KHZ				INT
	, Ears_Affected			VARCHAR(10)
	, Type_ID				INT
	, RPT					VARCHAR(10)
	, Review_Create_Date	DATETIME
	, Review_Type_Name		VARCHAR(100)
	, Current_Text			VARCHAR(MAX)
	, TEST					VARCHAR(10)
	, ReviewComments		VARCHAR(MAX)
	, Review_Action			INT
	, Finding_Status		INT
	, Reviewer_Name			VARCHAR(50)
	, Finding_Date			DATETIME
)

IF @PARM_EVENTID IS NOT NULL
BEGIN
	INSERT INTO @TBL_EVENTID
		SELECT	EMPLOYEE_ID
				, LNF_NAME
				, ORG2_ID
				, ORG9_ID
				, EVENT_ID
				, BATCH_ID
				, TEST_DATE
				, TEST_TIME
				, TEST_DATETIME
				, TEST_TYPE
				, NOISE_EXPOSURE
				, SOURCE_TYPE
				, SOURCE_DETAIL
				, RIGHT_1KHZRT
				, RIGHT_500HZ
				, RIGHT_1KHZ
				, RIGHT_2KHZ
				, RIGHT_3KHZ
				, RIGHT_4KHZ
				, RIGHT_6KHZ
				, RIGHT_8KHZ
				, LEFT_1KHZRT
				, LEFT_500HZ
				, LEFT_1KHZ
				, LEFT_2KHZ
				, LEFT_3KHZ
				, LEFT_4KHZ
				, LEFT_6KHZ
				, LEFT_8KHZ
				, Ears_Affected
				, Type_ID
				, RPT
				, Review_Create_Date
				, Review_Type_Name
				, Current_Text
				, TEST
				, ReviewComments
				, Review_Action
				, Finding_Status
				, Reviewer_Name
				, Finding_Date
		FROM
		(
			SELECT	DISTINCT H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
					, H.ORG2_ID
					, H.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
					, H.TEST_TYPE
					, H.NOISE_EXPOSURE
					, SOURCE_TYPE
					, CASE WHEN CHARINDEX('|', SOURCE_DETAIL)>0 
							THEN LEFT(Source_Detail, CHARINDEX('|', SOURCE_DETAIL)-1)
							ELSE SOURCE_DETAIL END AS SOURCE_DETAIL
					, H.RIGHT_1KHZRT
					, H.RIGHT_500HZ
					, H.RIGHT_1KHZ
					, H.RIGHT_2KHZ
					, H.RIGHT_3KHZ
					, H.RIGHT_4KHZ
					, H.RIGHT_6KHZ
					, H.RIGHT_8KHZ
					, H.LEFT_1KHZRT
					, H.LEFT_500HZ
					, H.LEFT_1KHZ
					, H.LEFT_2KHZ
					, H.LEFT_3KHZ
					, H.LEFT_4KHZ
					, H.LEFT_6KHZ
					, H.LEFT_8KHZ
					, CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END AS Ears_Affected
					, Type_ID
					, CASE WHEN MR.Type_ID IN (1,2,3,4,36,46,47,50) THEN 'A' ELSE 'B' END AS RPT
					, MR.Date_Created AS Review_Create_Date
					, MRI.Review_Type_Name
					, CASE WHEN MR.Type_ID <> 52 THEN COALESCE(MRT.Current_Text, '') ELSE '' END AS Current_Text
					, LEFT(MRT.Current_Text, 3) AS TEST
					, LTRIM(RTRIM(COALESCE(MRF.ReviewComments, ''))) AS ReviewComments
					, MRF.Review_Action
					, MRF.Review_Status AS Finding_Status
					, MRF.Reviewer_Name
					, MRF.Review_Date AS Finding_Date
			FROM	dbo.HEARING H
					INNER JOIN dbo.EXM_MedicalReviewIssues AS MR ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
																AND MR.TEST_DATE = H.TEST_DATE 
																AND MR.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes AS MRI ON MRI.Review_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewIssueText AS MRT ON MRT.Review_Type_ID = MR.Type_ID
																	AND ((MRT.ORG2_ID = @PARM_CLIENTID) OR MRT.ORG2_ID IS NULL)
																	AND ((MRT.ORG9_ID = @PARM_FACILITYID) OR MRT.ORG9_ID IS NULL)
					LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings AS MRF ON MRF.Review_Issue_ID = MR.Issue_ID
																		AND MRF.EMPLOYEE_ID = H.EMPLOYEE_ID 
																		AND MRF.TEST_DATE = H.TEST_DATE 
																		AND MRF.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (H.ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
				AND (B.WO_No = @PARM_EVENTID OR (LEFT(B.BATCH_ID, 1) = 'B' AND B.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', '')))
				AND MR.Type_ID IN ('1', '2', '3', '4', '9', '10', '36')
				AND MRF.Review_Action = 2 
				AND MRF.Review_Status = 2
		) T
		WHERE ROWNO = 1
	
	IF @PARM_BATCHID IS NOT NULL
	BEGIN
		INSERT INTO @TBL_BATCHID
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
			FROM @TBL_EVENTID
			WHERE BATCH_ID = @PARM_BATCHID
	END
	ELSE
	BEGIN
		INSERT INTO @TBL_BATCHID
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
			FROM @TBL_EVENTID
	END

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
			FROM @TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
			FROM @TBL_BATCHID
	END
END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO @TBL_BATCHID
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
		FROM
		(
			SELECT	DISTINCT H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
					, H.ORG2_ID
					, H.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
					, H.TEST_TYPE
					, H.NOISE_EXPOSURE
					, SOURCE_TYPE
					, CASE WHEN CHARINDEX('|', SOURCE_DETAIL)>0 
							THEN LEFT(Source_Detail, CHARINDEX('|', SOURCE_DETAIL)-1)
							ELSE SOURCE_DETAIL END AS SOURCE_DETAIL
					, H.RIGHT_1KHZRT
					, H.RIGHT_500HZ
					, H.RIGHT_1KHZ
					, H.RIGHT_2KHZ
					, H.RIGHT_3KHZ
					, H.RIGHT_4KHZ
					, H.RIGHT_6KHZ
					, H.RIGHT_8KHZ
					, H.LEFT_1KHZRT
					, H.LEFT_500HZ
					, H.LEFT_1KHZ
					, H.LEFT_2KHZ
					, H.LEFT_3KHZ
					, H.LEFT_4KHZ
					, H.LEFT_6KHZ
					, H.LEFT_8KHZ
					, CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END AS Ears_Affected
					, Type_ID
					, CASE WHEN MR.Type_ID IN (1,2,3,4,36,46,47,50) THEN 'A' ELSE 'B' END AS RPT
					, MR.Date_Created AS Review_Create_Date
					, MRI.Review_Type_Name
					, CASE WHEN MR.Type_ID <> 52 THEN COALESCE(MRT.Current_Text, '') ELSE '' END AS Current_Text
					, LEFT(MRT.Current_Text, 3) AS TEST
					, LTRIM(RTRIM(COALESCE(MRF.ReviewComments, ''))) AS ReviewComments
					, MRF.Review_Action
					, MRF.Review_Status AS Finding_Status
					, MRF.Reviewer_Name
					, MRF.Review_Date AS Finding_Date
			FROM	dbo.HEARING H
					INNER JOIN dbo.EXM_MedicalReviewIssues AS MR ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
																AND MR.TEST_DATE = H.TEST_DATE 
																AND MR.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes AS MRI ON MRI.Review_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewIssueText AS MRT ON MRT.Review_Type_ID = MR.Type_ID
																	AND ((MRT.ORG2_ID = @PARM_CLIENTID) OR MRT.ORG2_ID IS NULL)
																	AND ((MRT.ORG9_ID = @PARM_FACILITYID) OR MRT.ORG9_ID IS NULL)
					LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings AS MRF ON MRF.Review_Issue_ID = MR.Issue_ID
																		AND MRF.EMPLOYEE_ID = H.EMPLOYEE_ID 
																		AND MRF.TEST_DATE = H.TEST_DATE 
																		AND MRF.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (H.ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
				AND B.BATCH_ID = @PARM_BATCHID
				AND MR.Type_ID IN ('1', '2', '3', '4', '9', '10', '36')
				AND MRF.Review_Action = 2 
				AND MRF.Review_Status = 2
		) T
		WHERE ROWNO = 1

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
			FROM @TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
			FROM @TBL_BATCHID
	END
END
ELSE
BEGIN
	INSERT INTO @TBL_FINAL
			SELECT	EMPLOYEE_ID
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATETIME
					, TEST_TYPE
					, NOISE_EXPOSURE
					, SOURCE_TYPE
					, SOURCE_DETAIL
					, RIGHT_1KHZRT
					, RIGHT_500HZ
					, RIGHT_1KHZ
					, RIGHT_2KHZ
					, RIGHT_3KHZ
					, RIGHT_4KHZ
					, RIGHT_6KHZ
					, RIGHT_8KHZ
					, LEFT_1KHZRT
					, LEFT_500HZ
					, LEFT_1KHZ
					, LEFT_2KHZ
					, LEFT_3KHZ
					, LEFT_4KHZ
					, LEFT_6KHZ
					, LEFT_8KHZ
					, Ears_Affected
					, Type_ID
					, RPT
					, Review_Create_Date
					, Review_Type_Name
					, Current_Text
					, TEST
					, ReviewComments
					, Review_Action
					, Finding_Status
					, Reviewer_Name
					, Finding_Date
		FROM
		(
			SELECT	DISTINCT H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
					, H.ORG2_ID
					, H.ORG9_ID
					, COALESCE(B.WO_No, 'B' + B.BATCH_ID) AS EVENT_ID
					, B.BATCH_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
					, H.TEST_TYPE
					, H.NOISE_EXPOSURE
					, SOURCE_TYPE
					, CASE WHEN CHARINDEX('|', SOURCE_DETAIL)>0 
							THEN LEFT(Source_Detail, CHARINDEX('|', SOURCE_DETAIL)-1)
							ELSE SOURCE_DETAIL END AS SOURCE_DETAIL
					, H.RIGHT_1KHZRT
					, H.RIGHT_500HZ
					, H.RIGHT_1KHZ
					, H.RIGHT_2KHZ
					, H.RIGHT_3KHZ
					, H.RIGHT_4KHZ
					, H.RIGHT_6KHZ
					, H.RIGHT_8KHZ
					, H.LEFT_1KHZRT
					, H.LEFT_500HZ
					, H.LEFT_1KHZ
					, H.LEFT_2KHZ
					, H.LEFT_3KHZ
					, H.LEFT_4KHZ
					, H.LEFT_6KHZ
					, H.LEFT_8KHZ
					, CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END AS Ears_Affected
					, Type_ID
					, CASE WHEN MR.Type_ID IN (1,2,3,4,36,46,47,50) THEN 'A' ELSE 'B' END AS RPT
					, MR.Date_Created AS Review_Create_Date
					, MRI.Review_Type_Name
					, CASE WHEN MR.Type_ID <> 52 THEN COALESCE(MRT.Current_Text, '') ELSE '' END AS Current_Text
					, LEFT(MRT.Current_Text, 3) AS TEST
					, LTRIM(RTRIM(COALESCE(MRF.ReviewComments, ''))) AS ReviewComments
					, MRF.Review_Action
					, MRF.Review_Status AS Finding_Status
					, MRF.Reviewer_Name
					, MRF.Review_Date AS Finding_Date
			FROM	dbo.HEARING H
					INNER JOIN dbo.EXM_MedicalReviewIssues AS MR ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
																AND MR.TEST_DATE = H.TEST_DATE 
																AND MR.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes AS MRI ON MRI.Review_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewIssueText AS MRT ON MRT.Review_Type_ID = MR.Type_ID
																	AND ((MRT.ORG2_ID = @PARM_CLIENTID) OR MRT.ORG2_ID IS NULL)
																	AND ((MRT.ORG9_ID = @PARM_FACILITYID) OR MRT.ORG9_ID IS NULL)
					LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings AS MRF ON MRF.Review_Issue_ID = MR.Issue_ID
																		AND MRF.EMPLOYEE_ID = H.EMPLOYEE_ID 
																		AND MRF.TEST_DATE = H.TEST_DATE 
																		AND MRF.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID 
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (H.ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
				AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
				AND MR.Type_ID IN ('1', '2', '3', '4', '9', '10', '36')
				AND MRF.Review_Action = 2 
				AND MRF.Review_Status = 2
		) T
		WHERE ROWNO = 1
END

--SELECT * FROM @TBL_EVENTID
--SELECT * FROM @TBL_BATCHID

SELECT * 
FROM @TBL_FINAL
 --where employee_id = '1979962'
ORDER BY LNF_NAME
