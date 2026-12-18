
SELECT	Org2_ID
		, ORG_NAME
		, YR
		, Title
		, COUNT(Employee_ID) CT
		, COUNT(Abnormal_ILOX) AS Abnormal_ILOX
		, COUNT(PLHCP) AS PLHCP
FROM
(
	select	DISTINCT C.Org2_ID
			, O2.ORG_NAME
			, YEAR(C.Test_Date) AS YR
			, CASE WHEN CL.Title = 'Administratively Deferred' THEN 'Deferred' ELSE CL.Title END AS Title
			, C.Employee_ID
			, X.TEST_RANGE_CODE AS Abnormal_ILOX
			, P.EMPLOYEE_ID AS PLHCP
	from dbo.EXM_Clearance C
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = C.Org2_ID
		LEFT OUTER JOIN dbo.EXM_ILOX X ON X.Employee_ID = C.Employee_ID
										AND YEAR(X.TEST_DATE) = YEAR(C.TEST_DATE)
										AND X.TEST_RANGE_CODE = '*'
		LEFT OUTER JOIN
			(
				SELECT	C.Org2_ID
						, YEAR(C.TEST_DATE + C.Test_Time) AS YR
						, MIN(MRF.REVIEW_DATE) AS PLHCP_DATE
						, C.EMPLOYEE_ID
				FROM dbo.EXM_Clearance C
					INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = C.Org2_ID
					INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID
														AND CL.LEVEL_ID = C.LEVEL_ID
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = C.EMPLOYEE_ID
														AND MRF.TEST_DATE = C.TEST_DATE
														AND MRF.TEST_TIME = C.TEST_TIME
														AND MRF.REVIEW_CATEGORY_ID = C.REVIEW_CATEGORY_ID
				WHERE YEAR(C.Test_Date) > 2016
					AND C.REVIEW_CATEGORY_ID = 24
					AND CL.Category_Precedence <> 1
					AND C.LEVEL_ID <> C.Target_Minimum_Level_ID
					AND MRF.REVIEWER_ROLE = 2
				GROUP BY C.EMPLOYEE_ID
						, C.Org2_ID
						, O2.ORG_NAME
						, YEAR(C.TEST_DATE + C.Test_Time)
			) P ON P.Org2_ID = C.Org2_ID
				AND P.YR = YEAR(C.Test_Date)
				AND P.EMPLOYEE_ID = C.EMPLOYEE_ID
	where C.Review_Category_ID = 24
	and YEAR(C.Test_Date) > 2016
	--AND C.Org2_ID = '113177'
) X
GROUP BY Org2_ID
		, ORG_NAME
		, Title
		, YR
ORDER BY ORG_NAME
		, YR