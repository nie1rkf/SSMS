DECLARE @PARM_INTERNALID	VARCHAR(25)
DECLARE @PARM_TESTDATETIME	DATETIME

SET @PARM_INTERNALID	= '14873745'	-- 12 - Recordable Shift; 13 - Standard Threshold Shift
SET @PARM_INTERNALID	= '14873703'	-- 13 - Standard Threshold Shift
SET @PARM_INTERNALID	= '14873726'	-- 20 - Standard Threshold Shift with Abnormal Otoscopic Findings; 37 - Confirmed Recordable Shift; 56 - Recordable Shift with Abnormal Otoscopic Findings
SET @PARM_INTERNALID	= '14873606'	-- 37 - Confirmed Recordable Shift
SET @PARM_INTERNALID	= '14873726'	-- 56 - Recordable Shift with Abnormal Otoscopic Findings
SET @PARM_INTERNALID	= '14442783'	-- 57 - Recordable/reportable pending receipt of retest;12 - Recordable Shift; 13 - Standard Threshold Shift
--SET @PARM_INTERNALID	= '15044783'	-- 58 - Recordable/reportable pending receipt of valid retest
--SET @PARM_INTERNALID	= '15075637'	-- 60 - Recordable/reportable pending earwax removal and retest for this employee

SET @PARM_TESTDATETIME	= '4/20/2021 14:48:00.000'
SET @PARM_TESTDATETIME	= '4/13/2021 09:48:00.000'
SET @PARM_TESTDATETIME	= '5/19/2021 15:56:00.000'
SET @PARM_TESTDATETIME	= '7/21/2021 13:17:00.000'
SET @PARM_TESTDATETIME	= '5/19/2021 15:56:00.000'
SET @PARM_TESTDATETIME	= '5/25/2021 3:00:00 AM'
--SET @PARM_TESTDATETIME	= '2/23/2021 13:17:00.000'
--SET @PARM_TESTDATETIME	= '5/25/2021 3:00:00 AM'


SET @PARM_INTERNALID = '19900218'
SET @PARM_TESTDATETIME = '2023-05-19 16:25:00.000'
--------------------------------------------------------------------------------------------------------------------------------------------
-- Get info for XM_Audio_Reviews
--------------------------------------------------------------------------------------------------------------------------------------------
DECLARE @VAR_INTERNALID	VARCHAR(25)
SET @VAR_INTERNALID		= @PARM_INTERNALID

SELECT	P.ORG2_ID
		, H.EMPLOYEE_ID
		, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
		, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
		, MR.Type_ID
		, CASE WHEN MR.Type_ID IN (1,2,3,4,36,46,47,50) THEN 'B' ELSE 'A' END AS RPT
		, CASE	WHEN  MR.Hearing_Ears_Affected = 'LEFT'	THEN 'Left'
			WHEN  MR.Hearing_Ears_Affected = 'RIGHT'	THEN 'Right'
			ELSE 'Both' END AS  Ear_Affected
		, MRI.Review_Type_Name
		, MR.Type_ID
		, LTRIM(RTRIM(CASE	WHEN MR.Type_ID IN (12, 13, 20, 37, 56, 57, 58, 60) THEN LEFT(MRT.CURRENT_TEXT, CHARINDEX('<>', Current_Text) - 1)
							WHEN MR.Type_ID = 52 THEN ''
							WHEN P.ORG2_ID = '113020' AND MR.Type_ID = 1 THEN LEFT(MRT.CURRENT_TEXT, CHARINDEX(':', Current_Text)) 
								+ CHAR(10) + 'None.  Employee was notified of the recommendation to follow-up with an ear specialist at the time of the testing.'
							ELSE COALESCE(MRT.Current_Text, '') END)) AS Current_Text1
		, LTRIM(RTRIM(CASE	WHEN MR.Type_ID IN (12, 13, 20, 37, 56, 57, 58, 60) THEN RIGHT(CURRENT_TEXT, LEN(CURRENT_TEXT) - CHARINDEX('<>', Current_Text) - 1)
				ELSE '' END)) AS Current_Text2
		, LTRIM(RTRIM(COALESCE(MRF.ReviewComments, ''))) AS ReviewComments
		, MRF.Reviewer_Name
		, MR.Date_Created AS Review_Create_Date
		, CONVERT(DATETIME, CONVERT(VARCHAR(10), MRF.Review_Date, 101)) AS FINDING_DATE
	FROM dbo.HEARING H
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
	INNER JOIN dbo.EXM_MedicalReviewIssues MR ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
					AND MR.TEST_DATE = H.TEST_DATE
					AND MR.TEST_TIME = H.TEST_TIME
	INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRI ON MR.Type_ID = MRI.Review_Type_ID
	INNER JOIN dbo.EXM_MedicalReviewIssueText  MRT ON MRT.Review_Type_ID = MR.Type_ID
					AND (MRT.ORG2_ID = H.ORG2_ID OR MRT.ORG2_ID IS NULL)
					AND (MRT.ORG9_ID = H.ORG9_ID OR MRT.ORG9_ID IS NULL)
	INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = H.EMPLOYEE_ID 
					AND MRF.Review_Issue_ID = MR.Issue_ID
					AND MRF.TEST_DATE = H.TEST_DATE
					AND MRF.TEST_TIME = H.TEST_TIME
WHERE H.EMPLOYEE_ID = @VAR_INTERNALID
	AND H.TEST_DATE + H.TEST_TIME = @PARM_TESTDATETIME
	AND MRF.Review_Action = 2 
	AND MRF.Review_Status = 2
ORDER BY RPT
		, MR.Hearing_Ears_Affected DESC
		, MRI.Review_Type_Name



select * from dbo.EXM_MedicalReviewIssueTypes where Review_Type_Name like '%asym%'