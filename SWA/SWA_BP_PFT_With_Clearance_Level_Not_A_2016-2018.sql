SELECT	P.EMPLOYEE_ID	AS XID
		, P.SECOND_ID	AS CO_EMPLOYEE_ID
		, P.LAST_NAME
		, P.FIRST_NAME
		, O9.ORG_NAME
		, X.YR
		, X.BP
		, X.PFT
		, X.CLR_TYPE
		, X.Target_Clearance_Level
		, X.Clearance_Level
FROM dbo.PERSONNEL P
	INNER JOIN
		(
			SELECT	A.EMPLOYEE_ID
					, A.YR
					, A.BP
					, A.PFT
					, c.CLR_TYPE
					, C.Target_Clearance_Level
					, C.Clearance_Level
					, C.Test_Date
					, C.Date_Completed
			FROM
			(
				SELECT	CV.EMPLOYEE_ID
						, CV.YR
						, CV.BP
						, S.PFT

				FROM
				(
					SELECT	A.EMPLOYEE_ID
							, YEAR(A.VISIT_DATE) AS YR
							, A.VISIT_DATE AS TEST_DATE
							, 'Yes' AS BP
					FROM dbo.CVISIT A
						INNER JOIN
							(
								SELECT	EMPLOYEE_ID
										, YEAR(VISIT_DATE) AS YR
										, MAX(VISIT_DATE + VISIT_TIME) AS MAX_TestDateTime
								FROM dbo.CVISIT
								GROUP BY EMPLOYEE_ID
										, YEAR(VISIT_DATE)
							) B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
								AND B.MAX_TestDateTime = A.VISIT_DATE + A.VISIT_TIME
					WHERE A.ORG2_ID = '111225'
						AND YEAR(A.VISIT_DATE) > 2015
				) CV
					INNER JOIN
						(
							SELECT	A.EMPLOYEE_ID
									, YEAR(A.TEST_DATE) AS YR
									, A.TEST_DATE
									, 'Yes' AS PFT
							FROM dbo.SPIROMETRY A
						INNER JOIN
							(
								SELECT	EMPLOYEE_ID
										, YEAR(TEST_DATE) AS YR
										, MAX(TEST_DATE + TEST_TIME) AS MAX_TestDateTime
								FROM dbo.SPIROMETRY
								GROUP BY EMPLOYEE_ID
										, YEAR(TEST_DATE)
							) B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
								AND B.MAX_TestDateTime = A.TEST_DATE + A.TEST_TIME
							WHERE ORG2_ID = '111225'
								AND YEAR(TEST_DATE) > 2015
						) S ON S.EMPLOYEE_ID = CV.EMPLOYEE_ID
							AND S.YR = CV.YR
			) A
				INNER JOIN
					(
						SELECT	A.EMPLOYEE_ID
								, YEAR(A.TEST_DATE) AS YR
								, CASE A.Review_Category_ID
									WHEN 2 THEN 'Respiratory'
									WHEN 13 THEN 'Hex Chrome' END AS CLR_TYPE
								, A.TEST_DATE
								, CLT.Title AS Target_Clearance_Level
								, CL.Title AS Clearance_Level
								, A.Date_Completed
						FROM dbo.EXM_Clearance A
							INNER JOIN
								(
									SELECT	EMPLOYEE_ID
											, YEAR(TEST_DATE) AS YR
											, Review_Category_ID
											, MAX(Test_Date + Test_Time) AS MAX_TestDateTime
									FROM dbo.EXM_Clearance
									WHERE Review_Category_ID in (2, 13)
									GROUP BY EMPLOYEE_ID
											, Review_Category_ID
											, YEAR(TEST_DATE)
								) M ON M.Employee_ID = A.Employee_ID
									AND M.Review_Category_ID = A.Review_Category_ID
									AND M.YR = YEAR(A.TEST_DATE)
									AND M.MAX_TestDateTime = A.Test_Date + A.Test_Time
							INNER JOIN dbo.EXM_ClearanceLevels CLT ON CLT.Review_Category_ID = A.Review_Category_ID
																AND CLT.Level_ID = A.Target_Minimum_Level_ID
							INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = A.Review_Category_ID
																AND CL.Level_ID = A.Level_ID
						WHERE A.ORG2_ID = '111225'
							AND YEAR(A.TEST_DATE) > 2015
							AND (A.Level_ID <> 4 AND A.Review_Category_ID = 2
								OR A.Level_ID NOT IN (47, 48) AND A.Review_Category_ID = 13)
					) C ON C.Employee_ID = A.EMPLOYEE_ID
						AND C.YR = A.YR
	) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
ORDER BY YR, LAST_NAME, FIRST_NAME
