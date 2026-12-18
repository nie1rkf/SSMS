SELECT	C.EMPLOYEE_ID AS XID
		, P.SECOND_ID AS EMPLOYEE_ID
		, P.LAST_NAME + ', ' + P.FIRST_NAME AS LNF_NAME
		, C.Level_ID
		, CL.Title AS TY_LEVEL
		, LY.LY_LEVEL
		, CASE WHEN LY.LY_LEVEL IS NULL THEN
			CASE WHEN A.CT = 1 THEN 'First Clearance'
				WHEN A1.MAX_TEST_YR < 2019 THEN 'Last test in ' + convert(varchar(4), MAX_TEST_YR)
				WHEN A.CT > 1 THEN '2019 test ' + LY.Mod_Usr_Name END END AS COMMENTS
		, LY.Mod_Usr_Name
		, A.CT
		, A1.MAX_TEST_YR
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
										AND CL.Level_ID = C.Level_ID
	LEFT OUTER JOIN
		(
			SELECT	C1.Employee_ID
					, C1.Mod_Usr_Name
					, CL1.Title AS LY_LEVEL
			FROM dbo.EXM_Clearance C1
				INNER JOIN
					(
						SELECT Employee_ID
								, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
						FROM dbo.EXM_Clearance
						WHERE YEAR(Test_Date) = 2019
							AND Review_Category_ID = 2
							--AND Employee_ID = '14602497'
						GROUP BY Employee_ID
					) M ON M.Employee_ID = C1.Employee_ID
						AND M.MAX_TEST_DATETIME = C1.Test_Date + C1.Test_Time
				LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL1 ON CL1.Review_Category_ID = C1.Review_Category_ID
													AND CL1.Level_ID = C1.Level_ID
			WHERE C1.Review_Category_ID = 2
		) LY ON LY.Employee_ID = C.Employee_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
	INNER JOIN
		(
			SELECT Employee_ID
					, COUNT(*) AS CT
			FROM dbo.EXM_Clearance
			WHERE Review_Category_ID = 2
			GROUP BY Employee_ID
		) A ON A.Employee_ID = C.Employee_ID
	LEFT OUTER JOIN
		(
			SELECT Employee_ID
					, MAX(year(TEST_DATE)) AS MAX_TEST_YR
			FROM dbo.EXM_Clearance
			WHERE Review_Category_ID = 2
				AND year(TEST_DATE) < 2019
			GROUP BY Employee_ID
		) A1 ON A1.Employee_ID = C.Employee_ID
WHERE B.WO_No = '507512'
	AND C.Review_Category_ID = 2
	--AND LY.LY_LEVEL IS NULL
	--AND C.Employee_ID = '15654888'
ORDER BY  P.LAST_NAME + ', ' + P.FIRST_NAME

	--SELECT * FROM DBO.EXM_Clearance WHERE Employee_ID = '15654888' AND Review_Category_ID = 2