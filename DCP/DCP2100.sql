DECLARE @PARM_YEAR INT
DECLARE @PARM_SWITCH INT	-- NULL = All Clearances
							-- 1 = Clearances with Review Completed only
							-- 2 = Clearances that do not have a Review Completed
SET @PARM_YEAR = 2013
SET @PARM_SWITCH = 2

DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME
SET @PARM_START = '1/1/' + CONVERT(VARCHAR(4), @PARM_YEAR)
SET @PARM_STOP = '12/31/' + CONVERT(VARCHAR(4), @PARM_YEAR)

DECLARE @TBL_CLEARANCES TABLE
(
	DCP_Owner	VARCHAR(20)
	, BATCH_ID	VARCHAR(20)
	, CATEGORY	VARCHAR(5)
	, IN_DATE	DATETIME
	, OUT_DATE	DATETIME
	, TESTS		INT
)

DECLARE @TBL_PLHCP TABLE
(
	BATCH_ID	VARCHAR(20)
	, PLHCP_CT	INT
)

IF (@PARM_SWITCH = 1 OR @PARM_SWITCH IS NULL)
BEGIN
	INSERT INTO @TBL_CLEARANCES
		SELECT	DCP_Owner
				, BATCH_ID	
				, CATEGORY
				, MAX(IN_DATE) AS IN_DATE
				, MAX(OUT_DATE) AS OUT_DATE
				, SUM(TESTS) AS TESTS
		FROM
		(
			SELECT	Name_Owner AS DCP_Owner
					, BATCH_ID
					, 'R' AS CATEGORY
					, Resp_Clearance_Date_Marked_For_Review AS IN_DATE
					, Resp_Clearance_Date_Review_Completed AS OUT_DATE
					, COALESCE(B.Resp_Clearance_Tests_Keyed, 0) + COALESCE(B.Resp_Clearance_Tests_Imported, 0) AS TESTS
			FROM BATCH B
			WHERE B.START BETWEEN @PARM_START AND @PARM_STOP
				AND COALESCE(B.Resp_Clearance_Tests_Keyed, 0) + COALESCE(B.Resp_Clearance_Tests_Imported, 0) > 0
			
			UNION ALL
			SELECT	Name_Owner AS DCP_Owner
					, BATCH_ID
					, 'O' AS CATEGORY
					, Other_Clearance_Date_Marked_For_Review AS IN_DATE
					, Other_Clearance_Date_Review_Completed AS OUT_DATE
					, COALESCE(B.Other_Clearance_Tests_Keyed, 0)  + COALESCE(B.Other_Clearance_Tests_Imported, 0) AS TESTS
			FROM BATCH B
			WHERE B.START BETWEEN @PARM_START AND @PARM_STOP
				AND COALESCE(B.Other_Clearance_Tests_Keyed, 0)  + COALESCE(B.Other_Clearance_Tests_Imported, 0) > 0
		) T
		GROUP BY DCP_Owner
			, BATCH_ID
			, CATEGORY
END
IF (@PARM_SWITCH = 2 OR @PARM_SWITCH IS NULL)
BEGIN
	INSERT INTO @TBL_CLEARANCES
		SELECT	Name_Owner AS DCP_Owner
				, BATCH_ID
				, 'R' AS CATEGORY
				, Resp_Clearance_Date_Marked_For_Review AS IN_DATE
				, Resp_Clearance_Date_Review_Completed AS OUT_DATE
				, COALESCE(B.Resp_Clearance_Tests_Marked_For_Review, 0) AS TESTS
		FROM BATCH B
		WHERE B.START BETWEEN @PARM_START AND @PARM_STOP
			AND Resp_Clearance_Date_Marked_For_Review IS NOT NULL
			AND Resp_Clearance_Date_Review_Completed IS NULL

	UNION ALL
	SELECT	Name_Owner AS DCP_Owner
			, BATCH_ID
			, 'O' AS CATEGORY
			, Other_Clearance_Date_Marked_For_Review AS IN_DATE
			, Other_Clearance_Date_Review_Completed AS OUT_DATE
			, COALESCE(B.Other_Clearance_Tests_Marked_For_Review, 0) AS TESTS
	FROM BATCH B
	WHERE B.START BETWEEN @PARM_START AND @PARM_STOP
		and Other_Clearance_Date_Marked_For_Review is not null
		and Other_Clearance_Date_Review_Completed is null
END

--SELECT * FROM @TBL_CLEARANCES

INSERT INTO @TBL_PLHCP
	SELECT	B.BATCH_ID
			, COUNT(DISTINCT C.EMPLOYEE_ID) AS PLHCP_CT
	FROM dbo.BATCH B
		INNER JOIN dbo.EXM_Clearance C ON C.BATCH_ID = B.BATCH_ID
--		INNER JOIN dbo.EXM_ClearanceLevels CL	ON CL.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID 
--												AND CL.LEVEL_ID = C.LEVEL_ID
--		INNER JOIN dbo.EXM_MedicalReviewFindings MRF	ON MRF.EMPLOYEE_ID = C.EMPLOYEE_ID 
--														AND MRF.TEST_DATE = C.TEST_DATE 
--														AND MRF.TEST_TIME = C.TEST_TIME 
--														AND MRF.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID
	WHERE C.REVIEW_CATEGORY_ID <> 15 
		AND C.STATUS = 'PLHCP'
--		AND CL.Category_Precedence <> 1
--		AND C.LEVEL_ID <> C.Target_Minimum_Level_ID
--		AND MRF.REVIEWER_ROLE IN (2)
		AND B.START BETWEEN @PARM_START AND @PARM_STOP
	GROUP BY B.BATCH_ID

-- SELECT * FROM @TBL_PLHCP
DECLARE @TBL_FINAL TABLE
(
	TEST_DATE					DATETIME	
	, MON_NO					INT
	, [MONTH]					VARCHAR(25)
	, CLIENT					VARCHAR(50)
	, BATCH_ID					VARCHAR(20)
	, DCP_Owner					VARCHAR(20)
	, [# Of Participants]		INT
	, [# Of Resp]				INT
	, [# Of Other]				INT
	, [# Of Clearances]			INT
	, [Date In Clearance]		DATETIME
	, [Out Of Clearance]		DATETIME
	, IN_OUT_DATE_DIFF			INT
	, [PLHCP Release]			INT
	, [Update]					VARCHAR(25)
	, [Special Notification]	INT
	, [Special Name]			VARCHAR(20)
	, [DOT]						INT
	, [DOT Name]				VARCHAR(20)
	, [PMD Letters]				INT
	, [PMD Name]				VARCHAR(20)
	, NOTES						VARCHAR(25)
)

IF (@PARM_SWITCH = 1 OR @PARM_SWITCH IS NULL)
BEGIN
	INSERT INTO @TBL_FINAL
		SELECT	B.START AS TEST_DATE
				, MONTH(COALESCE(C.OUT_DATE, C.IN_DATE, B.START)) AS MON_NO
				, DATENAME(MONTH, COALESCE(C.OUT_DATE, C.IN_DATE, B.START)) AS [MONTH]
				, O.ORG_NAME AS CLIENT 
				, B.BATCH_ID 
				, DCP_Owner       
				, COALESCE(B.MMP_Total_Participants, 0) AS [# Of Participants]
				, CASE WHEN C.CATEGORY = 'R' THEN TESTS END AS [# Of Resp] 
				, CASE WHEN C.CATEGORY = 'O' THEN TESTS END AS [# Of Other]
				, C.TESTS AS [# Of Clearances]
				, C.IN_DATE AS [Date In Clearance]
				, C.OUT_DATE AS [Out Of Clearance]
				, DATEDIFF(dd, C.IN_DATE, C.OUT_DATE) AS IN_OUT_DATE_DIFF
				, COALESCE(PLHCP.PLHCP_CT, 0) AS [PLHCP Release]
				, NULL AS [Update]
				, COALESCE(B.Special_Notifications_Performed, 0) AS [Special Notification]
				, B.Special_Notifications_Name AS [Special Name]
				, COALESCE(B.DOT_Clearances_Performed, 0) AS [DOT]
				, B.DOT_Clearances_Name AS [DOT Name]
				, COALESCE(B.PMD_Letters_Performed, 0) AS [PMD Letters]
				, B.PMD_Letters_Name AS [PMD Name]
				, NULL AS NOTES
		FROM dbo.BATCH B
			INNER JOIN dbo.ORGINFO O ON O.ORG_INFO_ID = B.Company_No
			LEFT OUTER JOIN @TBL_CLEARANCES C ON C.BATCH_ID = B.BATCH_ID
			LEFT OUTER JOIN @TBL_PLHCP PLHCP ON PLHCP.BATCH_ID = B.BATCH_ID
		WHERE (B.START >= @PARM_START AND B.START <= @PARM_STOP)
			AND (C.TESTS > 0
				OR COALESCE(B.Special_Notifications_Performed, 0) > 0
				OR COALESCE(B.DOT_Clearances_Performed, 0) > 0
				OR COALESCE(B.PMD_Letters_Performed, 0) > 0)
END
IF (@PARM_SWITCH = 2 OR @PARM_SWITCH IS NULL)
BEGIN
	INSERT INTO @TBL_FINAL
		SELECT	DISTINCT B.START AS TEST_DATE
				, MONTH(COALESCE(C.OUT_DATE, C.IN_DATE, B.START)) AS MON_NO
				, DATENAME(MONTH, COALESCE(C.OUT_DATE, C.IN_DATE, B.START)) AS [MONTH]
				, O.ORG_NAME AS CLIENT 
				, B.BATCH_ID
				, DCP_Owner   
				, COALESCE(B.MMP_Total_Participants, 0) AS [# Of Participants]
				, CASE WHEN C.CATEGORY = 'R' THEN TESTS END AS [# Of Resp] 
				, CASE WHEN C.CATEGORY = 'O' THEN TESTS END AS [# Of Other]
				, C.TESTS AS [# Of Clearances]
				, C.IN_DATE AS [Date In Clearance]
				, C.OUT_DATE AS [Out Of Clearance]
				, DATEDIFF(dd, C.IN_DATE, C.OUT_DATE) AS IN_OUT_DATE_DIFF
				, COALESCE(PLHCP.PLHCP_CT, 0) AS [PLHCP Release]
				, NULL AS [Update]
				, COALESCE(B.Special_Notifications_Performed, 0) AS [Special Notification]
				, B.Special_Notifications_Name AS [Special Name]
				, COALESCE(B.DOT_Clearances_Performed, 0) AS [DOT]
				, B.DOT_Clearances_Name AS [DOT Name]
				, COALESCE(B.PMD_Letters_Performed, 0) AS [PMD Letters]
				, B.PMD_Letters_Name AS [PMD Name]
				, NULL AS NOTES
		FROM dbo.BATCH B
			INNER JOIN dbo.ORGINFO O ON O.ORG_INFO_ID = B.Company_No
			LEFT OUTER JOIN @TBL_CLEARANCES C ON C.BATCH_ID = B.BATCH_ID
			LEFT OUTER JOIN @TBL_PLHCP PLHCP ON PLHCP.BATCH_ID = B.BATCH_ID
		WHERE (B.START >= @PARM_START AND B.START <= @PARM_STOP)
			AND (C.IN_DATE IS NOT NULL AND C.OUT_DATE IS NULL AND C.TESTS  > 0)
END

SELECT * 
FROM @TBL_FINAL
ORDER BY MON_NO
		, CLIENT
		, TEST_DATE
