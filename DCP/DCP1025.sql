DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_STATUS INT

SET @PARM_STATUS = 2

DECLARE @tbl_ScopeBatches		Table 
(
	BATCH_ID					VARCHAR(20)
	, ORG2_ID					VARCHAR(12)
	, ORG9_ID					VARCHAR(12)
	, START_DATE				DATETIME 
	, STOP_DATE					DATETIME
	, DCPDone					BIT
	, AudiologyReviewRequired	BIT
	, AudiologyReviewDone		BIT
)

DECLARE @tbl_AudiologyReviewRequired Table 
(
	BATCH_ID	VARCHAR(20)
)

DECLARE @tbl_AudiologyReviewDone	Table 
(
	BATCH_ID	VARCHAR(20)
)

SET @PARM_START = '1/1/2012'
SET @PARM_STOP = '12/31/2012'
--
INSERT INTO @tbl_ScopeBatches
	SELECT	DISTINCT BATCH_ID
					, ORG2_ID
					, ORG9_ID
					, MIN(TEST_DATE)
					, MAX(TEST_DATE)
					, 1
					, 0
					, 0
	FROM dbo.HEARING
	WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND MOD_USR_NAME NOT IN ('SQL Importer', 'XM Demo')
	GROUP BY BATCH_ID
			, ORG2_ID
			, ORG9_ID


INSERT INTO @tbl_AudiologyReviewRequired
	SELECT DISTINCT H.BATCH_ID
	FROM dbo.HEARING H
		INNER JOIN EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = H.EMPLOYEE_ID 
											AND MRI.TEST_DATE = H.TEST_DATE 
											AND MRI.TEST_TIME = H.TEST_TIME
		INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Review_Issue_ID = MRI.Issue_ID
		WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND MRI.Review_Category_ID = 15
			AND MRI.Type_ID IN (1,2,3,4,11,12,13,20,36,37,38,42,43,46,50)
			AND MRF.Review_Status IN (1)

UPDATE @tbl_ScopeBatches 
SET DCPDone = 0
	, AudiologyReviewRequired = 1
	WHERE BATCH_ID IN (SELECT BATCH_ID FROM @tbl_AudiologyReviewRequired)

--SELECT * FROM @tbl_AudiologyReviewRequired

INSERT INTO @tbl_AudiologyReviewDone
	SELECT DISTINCT	H.BATCH_ID
	FROM dbo.HEARING H
		INNER JOIN EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = H.EMPLOYEE_ID 
											AND MRI.TEST_DATE = H.TEST_DATE 
											AND MRI.TEST_TIME = H.TEST_TIME
		INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Review_Issue_ID = MRI.Issue_ID
	WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND MRI.Review_Category_ID = 15
		AND MRI.Type_ID IN (1,2,3,4,11,12,13,20,36,37,38,42,43,46,50)
		AND MRF.Review_Status IN (2)

--SELECT * FROM @tbl_AudiologyReviewDone

UPDATE @tbl_ScopeBatches 
SET DCPDone = 0
	, AudiologyReviewDone = (CASE WHEN AudiologyReviewRequired = 1 THEN 0 ELSE 1 END)
	WHERE BATCH_ID IN (SELECT BATCH_ID FROM @tbl_AudiologyReviewDone)

--SELECT * FROM @tbl_ScopeBatches

SELECT 	ORG2_NAME
		, ORG2_ID
		, ORG9_NAME
		, ORG9_ID
		, START_DATE
		, STOP_DATE
		, BATCH_ID
		, REVIEW_STATUS
		, REVIEW_OPTION
FROM
(
	SELECT	O2.ORG_NAME AS ORG2_NAME
			, ORG2_ID
			, O9.ORG_NAME AS ORG9_NAME
			, ORG9_ID
			, START_DATE
			, STOP_DATE
			, BATCH_ID
			, CASE WHEN DCPDone = 1 THEN 'N/A'
				WHEN AudiologyReviewRequired = 1 THEN 'Required'
				WHEN AudiologyReviewDone = 1 THEN 'Completed'
				END AS REVIEW_STATUS
			, CASE WHEN DCPDone = 1 THEN 1
				WHEN AudiologyReviewRequired = 1 THEN 2
				WHEN AudiologyReviewDone = 1 THEN 3
				END AS REVIEW_OPTION
	FROM @tbl_ScopeBatches S
		INNER JOIN dbo.ORGINFO O2 ON O2.ORG_INFO_ID = S.ORG2_ID
		LEFT OUTER JOIN dbo.ORGINFO O9 ON O9.ORG_INFO_ID = S.ORG9_ID
) T
WHERE REVIEW_OPTION IN (@PARM_STATUS)
ORDER BY ORG2_NAME, ORG9_NAME, BATCH_ID
