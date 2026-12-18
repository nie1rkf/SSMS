
SELECT	Employee_ID
		, TEST_DATETIME
		, Level_ID
		, CASE WHEN NEXT_Level_ID IS NULL THEN Level_ID ELSE NEXT_Level_ID END AS NEXT_Level_ID
FROM
(
	SELECT	Employee_ID
			, Test_Date + Test_Time AS TEST_DATETIME
			, Level_ID
			, LEAD(Level_ID) OVER (PARTITION BY Employee_ID ORDER BY Test_Date + Test_Time) AS NEXT_Level_ID
	FROM EXM_Clearance
	WHERE Org2_ID = '111225'
		AND Test_Date BETWEEN '1/1/2014' AND '12/31/2014'
		AND Review_Category_ID = 2
) T
WHERE Level_ID < CASE WHEN NEXT_Level_ID IS NULL THEN Level_ID ELSE NEXT_Level_ID END


SELECT	C.Employee_ID
		, C.Test_Date
		, C.Level_ID
		, LEAD(C.Level_ID) OVER (PARTITION BY C.Employee_ID ORDER BY C.Test_Date + C.Test_Time) AS NEXT_Level_ID
		, MRF.Review_Action
		, CASE WHEN MRF.NEXT_Review_Action IS NULL THEN MRF.Review_Action ELSE MRF.NEXT_Review_Action END AS NEXT_Review_Action
FROM EXM_Clearance C
	INNER JOIN
		(
			SELECT	A.Employee_ID
					, A.Test_Date
					, A.Test_Time
					, A.Review_Category_ID
					, A.Review_Date
					, A.Review_Action
					, LEAD(A.Review_Action) OVER (PARTITION BY A.Employee_ID, A.Test_Date + A.Test_Time ORDER BY A.Test_Date + A.Test_Time) AS NEXT_Review_Action
					, A.Reviewer_Role
					, A.Reviewer_Name
			FROM dbo.EXM_MedicalReviewFindings A
			WHERE A.Test_Date BETWEEN '1/1/2014' AND '12/31/2014'
				AND A.Review_Category_ID = 2
		) MRF ON MRF.Employee_ID = C.Employee_ID
			AND MRF.Test_Date = C.Test_Date
			AND MRF.Test_Time = C.Test_Time
			AND MRF.Review_Category_ID = C.Review_Category_ID

WHERE C.Org2_ID = '111225'
	AND C.Test_Date BETWEEN '1/1/2014' AND '12/31/2014'
	AND C.Review_Category_ID = 2
	AND MRF.Review_Action < CASE WHEN MRF.NEXT_Review_Action IS NULL THEN MRF.Review_Action ELSE MRF.NEXT_Review_Action END
	--AND C.Employee_ID = '14847238'

ORDER BY C.Employee_ID
		, C.Test_Date


SELECT *
FROM dbo.EXM_MedicalReviewFindings
WHERE Employee_ID = '14847238'
	AND Test_Date BETWEEN '1/1/2014' AND '12/31/2014'
	

SELECT COUNT(DISTINCT EMPLOYEE_ID) AS EMP_CT
		, COUNT(EMPLOYEE_ID) AS EMP_CT

	FROM EXM_Clearance
	WHERE Org2_ID = '111225'
		AND Test_Date BETWEEN '1/1/2014' AND '12/31/2014'
		AND Review_Category_ID = 2

	
