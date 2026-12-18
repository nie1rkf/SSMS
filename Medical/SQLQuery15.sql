DECLARE	@PARM_START			DateTime			
DECLARE	@PARM_STOP				DateTime			

SET @PARM_START = '1/1/2020'
SET @PARM_STOP = '12/31/2020'


--	Counts of clearance cases touched by each Nurse
-- 'Liz Gonzalez, R.N. COHN-S', 'Debra Jonas, RN', 'Sherry Blakney-Johnson, LPN', 'Deatra Martin, RN', 'Susan Gambrill', 'Cheryl Hotchkiss'
SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(X.Review_Date) AS Period_Name
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodMonth(X.Review_Date) AS Period_No
		, X.Reviewer_Name
		, X.Reviewer_Role
		, X.Review_Category_ID
		, Y.Description
		, COUNT(*) AS CasesTouched
FROM 
(
	SELECT DISTINCT
			C.Employee_ID
			, C.Review_Category_ID
			, F.Review_Date
			, F.Reviewer_Name
			, F.Reviewer_Role
	FROM dbo.EXM_Clearance C
			INNER JOIN dbo.EXM_MedicalReviewFindings F ON C.Employee_ID = F.Employee_ID 
												AND C.Test_Date = F.Test_Date 
												AND C.Test_Time = F.Test_Time 
	WHERE C.Review_Category_ID <> 15
		AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
		AND F.Reviewer_Role IN ( 2)
	) X
		INNER JOIN dbo.EXM_Options Y ON CONVERT(INT, Y.Option_ID) = X.Review_Category_ID
								AND Y.Option_Type = 'MED_RVW_CATEGORIES'
--WHERE X.Reviewer_Name IN ('Liz Gonzalez, R.N. COHN-S', 'Debra Jonas, RN', 'Sherry Blakney-Johnson, LPN', 'Deatra Martin, RN', 'Susan Gambrill', 'Cheryl Hotchkiss')
GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriod(X.Review_Date)
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodMonth(X.Review_Date)
		, X.Review_Category_ID
		, X.Reviewer_Role
		, X.Reviewer_Name
		, Y.Description
ORDER BY X.Reviewer_Role
		, MIS_Reports.dbo.uf_NAV_AccountingPeriod(X.Review_Date)
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodMonth(X.Review_Date)
		, X.Reviewer_Name
		, Y.Description