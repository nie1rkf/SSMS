
--SELECT	Org2_ID
--		, ORG_NAME
--		, YR
--		, Title
--		, COUNT(Employee_ID) CT
--		, COUNT(Abnormal_ILOX) AS Abnormal_ILOX
--		, COUNT(PLHCP) AS PLHCP
--FROM
--(
--SELECT Employee_ID
--		, COUNT(*) CT
SELECT *
FROM
(
	SELECT	DISTINCT C.Org2_ID
			, O2.ORG_NAME
			, YEAR(C.Test_Date) AS YR
			, C.Employee_ID
			, C.Test_Date
			, CASE WHEN CL.Title = 'Administratively Deferred' THEN 'Deferred' ELSE CL.Title END AS Title
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FEV_1_Reported') AS 'FEV_1_Reported'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FEV_1_PercentFVC') AS 'FEV_1_PercentFVC'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FEV_1_Predicted') AS 'FEV_1_Predicted'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FEV_1_PercentPredicted') AS 'FEV_1_PercentPredicted'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FVC_Reported') AS 'FVC_Reported'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FVC_Predicted') AS 'FVC_Predicted'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FVC_PercentPredicted') AS 'FVC_PercentPredicted'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FEF_25_75_Reported') AS 'FEF_25_75_Reported'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FEF_25_75_Predicted') AS 'FEF_25_75_Predicted'
			, (SELECT MAX(TEST_RESULT_PRINT) FROM dbo.EXM_SPIROMETRY WHERE EMPLOYEE_ID = C.Employee_ID
																	AND YEAR(TEST_DATE) = YEAR(C.Test_Date)
																	AND TEST_ID = 'FEF_25_75_PercentPredicted') AS 'FEF_25_75_PercentPredicted'
			, CV.BP
			, STUFF((	SELECT ';' + TEST_RESULT_PRINT
						FROM dbo.EXM_ILOX 
						WHERE EMPLOYEE_ID = C.EMPLOYEE_ID 
							AND YEAR(TEST_DATE) = YEAR(C.TEST_DATE)
							AND TEST_RANGE_CODE = '*'
							AND TEST_ID <> '1FILM_NEG'
						FOR XML PATH('')),1,1,''
				) AS Abnormal_ILOX
			, STUFF((SELECT	';' + ReviewComments
					FROM dbo.EXM_MedicalReviewFindings
					WHERE EMPLOYEE_ID = C.Employee_ID
						AND YEAR(Test_Date) = YEAR(C.Test_Date)
						AND Review_Category_ID = 24
						AND REVIEWER_ROLE = 2
					FOR XML PATH('')),1,1,'') AS ReviewComments
	FROM dbo.EXM_Clearance C
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
				FROM dbo.EXM_Clearance
				GROUP BY Employee_ID
						, YEAR(TEST_DATE + TEST_TIME)
			) M ON M.Employee_ID = C.Employee_ID
				AND M.MAX_TEST_DATETIME = C.Test_Date + C.Test_Time
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = C.Org2_ID
		LEFT OUTER JOIN dbo.EXM_ILOX X ON X.Employee_ID = C.Employee_ID
										AND YEAR(X.TEST_DATE) = YEAR(C.TEST_DATE)
										AND X.TEST_RANGE_CODE = '*'
 		LEFT OUTER JOIN 
			(
				SELECT	A.EMPLOYEE_ID
						, YEAR(A.VISIT_DATE + A.VISIT_TIME) AS YR
						, CONVERT(VARCHAR(5), A.Systolic_Calculated) + '/' + CONVERT(VARCHAR(5), A.Diastolic_Calculated) AS BP				FROM dbo.EXM_CVisit A
					INNER JOIN
						(
							SELECT	EMPLOYEE_ID
									, MAX(VISIT_DATE + VISIT_TIME) AS MAX_TEST_DATETIME
							FROM dbo.EXM_CVisit
							GROUP BY EMPLOYEE_ID
									, YEAR(VISIT_DATE + VISIT_TIME)
						) B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
							AND B.MAX_TEST_DATETIME = A.VISIT_DATE + VISIT_TIME
			) CV ON CV.EMPLOYEE_ID = C.Employee_ID
				AND CV.YR = YEAR(C.Test_Date)
	WHERE C.Review_Category_ID = 24
		AND YEAR(C.Test_Date) > 2016
) X
ORDER BY ORG_NAME
		, YR
		, Employee_ID
