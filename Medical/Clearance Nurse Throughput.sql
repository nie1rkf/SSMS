--		PART 1

DECLARE	@PARM_START			DateTime			
DECLARE	@PARM_STOP				DateTime			

SET @PARM_START = '1/1/2020'
SET @PARM_STOP = '12/31/2020'

select Description
		, Reviewer_Name
		, Review_Date
		, count(*) as ct
from
(
--	List of clearance cases touched by each Nurse
SELECT	X.Employee_ID
		, X.WO_No
		, X.Test_Date
		, X.Test_Time 
		, X.Review_Category_ID
		, Y.Description
		, X.Reviewer_Name
		, X.Review_Date
		, X.RPR_Revenue
FROM 
(
	SELECT DISTINCT
			C.Employee_ID
			, B.WO_No
			, C.Test_Date
			, C.Test_Time 
			, C.Review_Category_ID
			, F.Review_Date
			, F.Reviewer_Name
			, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(B.WO_No, 'OPEN', NULL, 'CLEAR'), 0)) AS RPR_Revenue
	FROM dbo.EXM_Clearance C
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
		INNER JOIN dbo.EXM_MedicalReviewFindings F ON C.Employee_ID = F.Employee_ID 
											AND C.Test_Date = F.Test_Date 
											AND C.Test_Time = F.Test_Time 
	WHERE C.Review_Category_ID <> 15
		AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
		AND F.Reviewer_Role = 2
			
	UNION
	SELECT DISTINCT
			C.Employee_ID
			, B.WO_No
			, C.Test_Date
			, C.Test_Time 
			, C.Review_Category_ID
			, F.Review_Date
			, F.Name_Creator AS Reviewer_Name
			, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(B.WO_No, 'OPEN', NULL, 'CLEAR'), 0)) AS RPR_Revenue
	FROM dbo.EXM_Clearance C
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
		INNER JOIN dbo.EXM_MedicalReviewFindings F ON C.Employee_ID = F.Employee_ID 
											AND C.Test_Date = F.Test_Date 
											AND C.Test_Time = F.Test_Time 
	WHERE C.Review_Category_ID <> 15
		AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
		AND F.Reviewer_Role = 1
		AND F.Name_Creator IS NOT NULL
	) X
		INNER JOIN dbo.EXM_Options Y ON CONVERT(INT, Y.Option_ID) = X.Review_Category_ID
								AND Y.Option_Type = 'MED_RVW_CATEGORIES'
--WHERE Review_Category_ID = 2
	--AND Reviewer_Name = 'Debra Jonas, RN'
	--AND MONTH(X.Review_Date) = 1
) t
group by Description
		, Reviewer_Name
		, Review_Date
--select * from dbo.EXM_Options where option_Type = 'MED_RVW_CATEGORIES'


--	Counts of clearance cases touched by each Nurse
-- 'Liz Gonzalez, R.N. COHN-S', 'Debra Jonas, RN', 'Sherry Blakney-Johnson, LPN', 'Deatra Martin, RN', 'Susan Gambrill', 'Cheryl Hotchkiss'

SELECT	Month_Name
		, Month_No
		, Reviewer_Name
		, Description
		, SUM(CasesTouched) AS CasesTouched
		, SUM(RPR_Revenue) AS RPR_Revenue
FROM
(
	SELECT	Month_Name
			, Month_No
			, WO_No
			, Reviewer_Name
			, Description
			, CasesTouched
			, CONVERT(INT, ROUND(COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WO_No, 'OPEN', NULL, 'CLEAR'), 0), 0)) AS RPR_Revenue
	FROM
	(
		SELECT	DATENAME(MONTH, X.Review_Date) AS Month_Name
				, MONTH(X.Review_Date) AS Month_No
				, X.WO_No
				, X.Reviewer_Name
				, Y.Description
				, COUNT(*) AS CasesTouched
		FROM 
		(
			SELECT DISTINCT
					C.Employee_ID
					, B.WO_No
					, C.Review_Category_ID
					, F.Review_Date
					, F.Reviewer_Name
					, F.Reviewer_Role
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
				INNER JOIN dbo.EXM_MedicalReviewFindings F ON C.Employee_ID = F.Employee_ID 
													AND C.Test_Date = F.Test_Date 
													AND C.Test_Time = F.Test_Time 
			WHERE C.Review_Category_ID <> 15
				AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
				AND F.Reviewer_Role = 2

			UNION ALL
			SELECT DISTINCT
					C.Employee_ID
					, B.WO_No
					, C.Review_Category_ID
					, F.Review_Date
					, F.Name_Creator AS Reviewer_Name
					, F.Reviewer_Role
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
				INNER JOIN dbo.EXM_MedicalReviewFindings F ON C.Employee_ID = F.Employee_ID 
													AND C.Test_Date = F.Test_Date 
													AND C.Test_Time = F.Test_Time 
			WHERE C.Review_Category_ID <> 15
				AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
				AND F.Reviewer_Role = 1
				AND F.Name_Creator IS NOT NULL
			) X
				INNER JOIN dbo.EXM_Options Y ON CONVERT(INT, Y.Option_ID) = X.Review_Category_ID
										AND Y.Option_Type = 'MED_RVW_CATEGORIES'
		--WHERE X.Reviewer_Name IN ('Liz Gonzalez, R.N. COHN-S', 'Debra Jonas, RN', 'Sherry Blakney-Johnson, LPN', 'Deatra Martin, RN', 'Susan Gambrill', 'Cheryl Hotchkiss')
		--where MIS_Reports.dbo.uf_NAV_AccountingPeriodMonth(X.Review_Date) = 12
		GROUP BY DATENAME(MONTH, X.Review_Date)
				, MONTH(X.Review_Date)
				, X.WO_No
				, X.Reviewer_Name
				, Y.Description
	) T1
) T
GROUP BY T.Month_Name
		, T.Month_No
		, T.Reviewer_Name
		, T.Description
ORDER BY T.Month_No
		, T.Reviewer_Name
		, T.Description


/*
DECLARE	@PARM_START			DateTime			
DECLARE	@PARM_STOP				DateTime			

SET @PARM_START = '1/1/2020'
SET @PARM_STOP = '12/31/2020'

SELECT	'System/Business Rules',
		Y.description
	FROM EXM_Clearance C1
		INNER JOIN (SELECT	C.Employee_ID,
							C.Test_Date,
							C.Test_Time, 
							C.Review_Category_ID
						FROM EXM_Clearance C
								INNER JOIN EXM_MedicalReviewFindings F ON C.Employee_ID = F.Employee_ID AND C.Test_Date = F.Test_Date AND C.Test_Time = F.Test_Time 
						WHERE C.Review_Category_ID = 2	--	Respirator
							AND C.Test_Date BETWEEN @PARM_START AND @PARM_STOP
							--AND C.Level_ID <= C.Target_Minimum_Level_ID
						GROUP BY C.Employee_ID,
							C.Test_Date,
							C.Test_Time, 
							C.Review_Category_ID
						HAVING COUNT(C.Review_Category_ID) = 1) D ON C1.Employee_ID = D.Employee_ID AND C1.Test_Date = D.Test_Date AND C1.Test_Time = D.Test_Time AND C1.Review_Category_ID = D.Review_Category_ID
		INNER JOIN 
			(
				SELECT CAST(Option_ID AS Int) AS Review_Category_ID,
						[Description]
					FROM EXM_Options
					WHERE Option_Type = 'MED_RVW_CATEGORIES'
			) Y ON C1.Review_Category_ID = Y.Review_Category_ID
	WHERE C1.Status IN ('COMPL','FIT_COMPL')

*/
--		PART 2
--	Queries to populate the Name_Created column for each member of the Medical Review team

BEGIN TRANSACTION

--	Karen Kono
UPDATE EXM_MedicalReviewFindings
SET Name_Creator = 'Karen Kono, RN COHN'
WHERE CHARINDEX('<KK>', ReviewComments) > 0
	AND Test_Date >= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	AND Reviewer_Role = 1
	AND Name_Creator IS NULL

--	Sherry Blakney-Johnson
UPDATE EXM_MedicalReviewFindings 
SET Name_Creator = 'Sherry Blakney-Johnson, LPN'
WHERE CHARINDEX('<sbj>', ReviewComments) > 0
	AND Test_Date >= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	AND Reviewer_Role = 1
	AND Name_Creator IS NULL

--	Debra Jonas
UPDATE EXM_MedicalReviewFindings
SET Name_Creator = 'Debra Jonas, RN'
WHERE CHARINDEX('<dj>', ReviewComments) > 0
	AND Test_Date >= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	AND Reviewer_Role = 1
	AND Name_Creator IS NULL

--	Susan Gambrill
UPDATE EXM_MedicalReviewFindings
SET Name_Creator = 'Susan Gambrill'
WHERE (CHARINDEX('<SG>', ReviewComments) > 0 OR RIGHT(ReviewComments, 3) = ' SG')
	AND Test_Date >= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	AND Reviewer_Role = 1
	AND Name_Creator IS NULL

--	Cheryl Hotchkiss
UPDATE EXM_MedicalReviewFindings
SET Name_Creator = 'Cheryl Hotchkiss'
WHERE CHARINDEX('<CH>', ReviewComments) > 0
	AND Test_Date >= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	AND Reviewer_Role = 1
	AND Name_Creator IS NULL

--	Amber Wallace
UPDATE EXM_MedicalReviewFindings
SET Name_Creator = 'Amber Wallace, LPN'
WHERE CHARINDEX('<AW>', ReviewComments) > 0
	AND Test_Date >= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
	AND Reviewer_Role = 1
	AND Name_Creator IS NULL

COMMIT TRANSACTION
