DECLARE @PARM_CLIENTID AS VARCHAR(12)
DECLARE @PARM_FACILITYID AS VARCHAR(12)
DECLARE @PARM_EVENTID AS VARCHAR(20)
DECLARE @PARM_BATCHID AS VARCHAR(20)

SET @PARM_CLIENTID = '111426'
--SET @PARM_FACILITYID = '230516'
--SET @PARM_EVENTID = '305178'
SET @PARM_BATCHID = '409044'


DECLARE @VAR_EVENTID TABLE
(
	EMPLOYEE_ID	VARCHAR(25)
	, ORG2_ID	VARCHAR(12)
	, ORG9_ID	VARCHAR(12)
	, BATCH_ID	VARCHAR(20)
	, EVENT_ID	VARCHAR(20)
	, TEST_DATE	DATETIME
	, ROWNO		INT
)

DECLARE @VAR_FINAL TABLE
(
	EMPLOYEE_ID	VARCHAR(25)
	, ORG2_ID	VARCHAR(12)
	, ORG9_ID	VARCHAR(12)
	, BATCH_ID	VARCHAR(20)
	, EVENT_ID	VARCHAR(20)
	, TEST_DATE	DATETIME
	, ROWNO		INT
)

DECLARE @VAR_BT TABLE
(
	EMPLOYEE_ID	VARCHAR(25)
)

--====================================================================================================================
-- Get base employee information
--====================================================================================================================
IF @PARM_EVENTID IS NOT NULL
BEGIN
	INSERT INTO @VAR_EVENTID
		SELECT	EMPLOYEE_ID
			, ORG2_ID
			, ORG9_ID
			, BATCH_ID
			, EVENT_ID
			, TEST_DATE
			, ROWNO
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, B.BATCH_ID
					, COALESCE(WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
					, H.TEST_DATE
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE ORG2_ID = @PARM_CLIENTID
				AND (ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
				AND (WO_No = @PARM_EVENTID OR (LEFT(B.BATCH_ID, 1) = 'B' AND B.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', '')))
				AND H.TEST_DATE BETWEEN CONVERT(VARCHAR(4), YEAR(DATEADD(yyyy, -5, GETDATE()))) AND GETDATE()
		) T
		WHERE ROWNO = 1
	
	IF @PARM_BATCHID IS NOT NULL
	BEGIN
		INSERT INTO @VAR_FINAL
			SELECT	EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, ROWNO
			FROM @VAR_EVENTID
			WHERE BATCH_ID = @PARM_BATCHID
	END
	ELSE
	BEGIN
		INSERT INTO @VAR_FINAL
			SELECT	EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, ROWNO
			FROM @VAR_EVENTID
	END
END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO @VAR_FINAL
		SELECT	EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, BATCH_ID
				, EVENT_ID
				, TEST_DATE
				, ROWNO
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, B.BATCH_ID
					, COALESCE(WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
					, H.TEST_DATE
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE ORG2_ID = @PARM_CLIENTID
				AND (ORG9_ID = @PARM_FACILITYID OR @PARM_FACILITYID IS NULL)
				AND  B.BATCH_ID = @PARM_BATCHID
				AND H.TEST_DATE BETWEEN CONVERT(VARCHAR(4), YEAR(DATEADD(yyyy, -5, GETDATE()))) AND GETDATE()
		) T
		WHERE ROWNO = 1
END

--SELECT * FROM @VAR_FINAL where employee_id = @PARM_INTERNALID

--====================================================================================================================
-- Get BT employee information
--====================================================================================================================

	INSERT INTO @VAR_BT
		SELECT	EMPLOYEE_ID
		FROM
		(
			SELECT	MRI.EMPLOYEE_ID
					, Hearing_Ears_Affected
					, COUNT(YEAR(MRI.TEST_DATE)) AS CT_YEAR
			FROM dbo.EXM_MedicalReviewIssues MRI
				INNER JOIN @VAR_FINAL V ON V.EMPLOYEE_ID = MRI.EMPLOYEE_ID
			WHERE TYPE_ID = 11
			GROUP BY MRI.EMPLOYEE_ID
					, Hearing_Ears_Affected
		) T
		WHERE CT_YEAR > 1

-- SELECT * FROM @VAR_BT where employee_id = @PARM_INTERNALID

--====================================================================================================================
-- Combine tables
--====================================================================================================================

SELECT	DISTINCT H.EMPLOYEE_ID
		, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
		, H.ORG2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, H.ORG9_ID
		, O9.ORG_NAME AS ORG9_NAME
FROM @VAR_FINAL H
	INNER JOIN @VAR_BT V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
	INNER JOIN dbo.ORGINFO O2 ON O2.ORG_INFO_ID = H.ORG2_ID
	LEFT OUTER JOIN dbo.ORGINFO O9 ON O9.ORG_INFO_ID = H.ORG9_ID

--where H.employee_id = @PARM_INTERNALID

ORDER BY LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '')