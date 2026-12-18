DECLARE @PARM_INTERNALID			VARCHAR(25)
DECLARE @PARM_TESTDATETIME			DATETIME
DECLARE @PARM_REVIEW_CATEGORY_ID	VARCHAR(20)

SET @PARM_INTERNALID			= '2184639'
SET @PARM_INTERNALID			= '2188057'
--SET @PARM_REVIEW_CATEGORY_ID	= 2
SET @PARM_TESTDATETIME			= '2014-06-20 09:17:53.000'
SET @PARM_TESTDATETIME			= '1/8/2014 12:01:00 AM'
SET @PARM_REVIEW_CATEGORY_ID	= 2  -- 2 = RESPFIT OR 13 = HEX OR BOTH

DECLARE @PAM_INTERNALID			VARCHAR(25)
DECLARE @PAM_TESTDATETIME		DATETIME
DECLARE @PAM_REVIEW_CATEGORY_ID	VARCHAR(20)

SET @PAM_INTERNALID			= @PARM_INTERNALID
SET @PAM_TESTDATETIME		= @PARM_TESTDATETIME
SET @PAM_REVIEW_CATEGORY_ID = @PARM_REVIEW_CATEGORY_ID

SELECT DISTINCT TEST_DATE + TEST_TIME AS TEST_DATETIME
FROM dbo.EXM_Clearance
WHERE Employee_ID = @PARM_INTERNALID
ORDER BY TEST_DATE + TEST_TIME DESC

SELECT	C.Review_Category_ID
		, EO.DESCRIPTION AS CLEAR_CATEGORY
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.EXM_Options EO ON EO.option_id =  C.Review_Category_ID
								AND EO.option_type = 'MED_RVW_CATEGORIES'
WHERE C.Employee_ID = @PARM_INTERNALID
	AND C.Test_Date + Test_Time = @PARM_TESTDATETIME
ORDER BY C.Review_Category_ID

SELECT	EMPLOYEE_ID
		, FNL_NAME
		, LNF_NAME
		, TEST_DATETIME
		, CLEAR_CATEGORY
		, Target_Minimum_Level_Description
		, Clearance_Description
		, CLEAR_LEVEL
		, CASE WHEN Review_Category_ID = 13 
				THEN 'According to the information we’ve received from Examinetics, your ' + CLEAR_CATEGORY + ' screening status is "' + Clearance_Description + '".'
			WHEN Review_Category_ID = 2 
				THEN 'According to the information we’ve received from Examinetics, you have a Respiratory Clearance Level of ' + Clearance_Description + ' (' + CLEAR_LEVEL + ').' 
			END AS REPORT_DESCRIPTION_STATUS
FROM
(
	SELECT	C.EMPLOYEE_ID
			, P.FIRST_NAME + COALESCE(' ' + P.MIDDLE_NAME, '') + ' ' + P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') AS FNL_NAME
			, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.MIDDLE_NAME, '') + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, C.Review_Category_ID
			, C.TEST_DATE + C.TEST_TIME AS TEST_DATETIME
			, EO.DESCRIPTION AS CLEAR_CATEGORY
			, CASE WHEN CL.Title = 'Administratively Deferred' THEN 'Admin Deferred' ELSE
				CASE WHEN C.LEVEL_ID <= Target_Minimum_Level_ID 
						AND CL.Title <> 'Administratively Deferred' 
						AND GETDATE() + 1 <= DATEADD(yyyy, 3, C.Date_Completed) THEN 'Cleared'
					ELSE 'Not Cleared'
					END END AS CLEAR_LEVEL
			, CL1.Title AS Target_Minimum_Level_Description
			, CL.Title	AS Clearance_Description
	FROM dbo.EXM_Clearance C 
		INNER JOIN dbo.EXM_ClearanceLevels CL1 ON CL1.Review_Category_ID = C.Review_Category_ID
											AND CL1.Level_ID = C.Target_Minimum_Level_ID
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
		INNER JOIN dbo.EXM_Options EO ON EO.option_id =  C.Review_Category_ID
									AND EO.option_type = 'MED_RVW_CATEGORIES' 
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
) T
WHERE EMPLOYEE_ID = @PAM_INTERNALID
	AND TEST_DATETIME = @PAM_TESTDATETIME
	AND Review_Category_ID = @PAM_REVIEW_CATEGORY_ID