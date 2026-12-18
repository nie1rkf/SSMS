
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '10/1/2026'
SET @PARM_STOP = '11/10/2026'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_NURSES'))
DROP TABLE #TBL_NURSES;

CREATE TABLE #TBL_NURSES
(
	INITALS	VARCHAR(2)
	, NURSE	VARCHAR(30)
)

INSERT INTO #TBL_NURSES
	VALUES ('AR', 'Amber Rehagen')
		, ('BB', 'Brooke Burks')
		, ('BW', 'Becky West')
		, ('DJ', 'Debbie Jonas')
		, ('CG', 'Chelsea Gross')
		, ('KS', 'Karen Santoya')
		, ('MC', 'Maureen Coleman')

SELECT	DISTINCT X.ORG2_ID
		, X.ORG2_NAME
		, X.ORG9_ID
		, X.ORG9_NAME
		, X.EMPLOYEE_ID	
		, X.LF_NAME
		, X.Clearance_Type												
		, X.TEST_DATE									
		, X.Target_Level_ID												
		, X.Level_ID												
		, X.Review_Date												
		, X.Review_Comments												
		, X.Review_Type		
		, N.NURSE
FROM
(
	SELECT	DISTINCT
			P.ORG2_ID	AS ORG2_ID
			, O2.ORG_NAME		AS ORG2_NAME
			, P.ORG9_ID			AS ORG9_ID
			, O9.ORG_NAME		AS ORG9_NAME
			, C.EMPLOYEE_ID		AS EMPLOYEE_ID	
			, P.LAST_NAME + ', ' + P.FIRST_NAME	AS LF_NAME
			, EO.description	AS Clearance_Type												
			, C.Test_Date												
			, CL1.Title			AS Target_Level_ID												
			, CL.Title			AS Level_ID												
			, MRF.REVIEW_DATE	AS Review_Date												
			, MRF.REVIEWCOMMENTS AS Review_Comments												
			, CASE WHEN MRF.REVIEWER_ROLE = 0 THEN 'Rules'												
				WHEN MRF.REVIEWER_ROLE = 1 THEN 'Physican' 											
				WHEN MRF.REVIEWER_ROLE = 2 THEN 'PLHCP' END AS Review_Type		
			 , SUBSTRING(MRF.REVIEWCOMMENTS, CHARINDEX('<',  MRF.REVIEWCOMMENTS) + 1, 2) AS INITALS
	FROM dbo.EXM_Clearance C
			INNER JOIN dbo.PERSONNEL P
					INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
					LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
				ON P.EMPLOYEE_ID = C.Employee_ID
			INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID 												
												AND CL.LEVEL_ID = C.LEVEL_ID			
			INNER JOIN dbo.EXM_ClearanceLevels CL1 ON CL1.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID 												
												AND CL1.LEVEL_ID = C.Target_Minimum_Level_ID			
			INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = C.EMPLOYEE_ID 												
														AND MRF.TEST_DATE = C.TEST_DATE 	
														AND MRF.TEST_TIME = C.TEST_TIME 	
														AND MRF.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID	
			LEFT OUTER JOIN dbo.EXM_Options EO ON EO.OPTION_ID = C.REVIEW_CATEGORY_ID												
															AND EO.OPTION_TYPE = 'MED_RVW_CATEGORIES'
	WHERE MRF.REVIEW_DATE BETWEEN @PARM_START AND @PARM_STOP									
		AND (MRF.ReviewComments like '%<%'
			OR MRF.ReviewComments like '%>%')
) X
	LEFT OUTER JOIN #TBL_NURSES N ON N.INITALS = X.INITALS
ORDER BY N.NURSE, X.REVIEW_DATE DESC
