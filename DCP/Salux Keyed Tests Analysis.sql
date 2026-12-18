SELECT year(t.CreatedDate) as Yr
		, MONTH(t.CreatedDate) as Mon
		, H.BATCH_ID
		, COUNT(*) AS KEYED_CT
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_Hearing_Test_ID T ON T.Employee_id = H.EMPLOYEE_ID
									AND T.Record_Date = H.TEST_DATE
									AND T.Record_Time = H.TEST_TIME
WHERE CHARINDEX('EXAM', T.CreatedByHostName) = 0
	AND CHARINDEX('LINCOLN', T.CreatedByHostName) = 0
	AND CHARINDEX('MERCATOR', T.CreatedByHostName) = 0
	AND YEAR(T.CreatedDate) = 2023
	AND CHARINDEX('SALUX', H.T0) > 0
	AND H.BATCH_ID = '4836671'
GROUP BY year(t.CreatedDate)
		, MONTH(t.CreatedDate)
		, H.BATCH_ID
ORDER BY year(t.CreatedDate)
		, MONTH(t.CreatedDate)

SELECT	H.T0 AS Device
		, H.T1 AS Tech
		, COUNT(*) AS KEYED_CT
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_Hearing_Test_ID T ON T.Employee_id = H.EMPLOYEE_ID
									AND T.Record_Date = H.TEST_DATE
									AND T.Record_Time = H.TEST_TIME
WHERE CHARINDEX('EXAM', T.CreatedByHostName) = 0
	AND CHARINDEX('LINCOLN', T.CreatedByHostName) = 0
	AND CHARINDEX('MERCATOR', T.CreatedByHostName) = 0
	AND YEAR(T.CreatedDate) >= 2022
	AND CHARINDEX('SALUX', H.T0) > 0
GROUP BY H.T0
		, H.T1
ORDER BY H.T1,H.T0

SELECT * FROM DBO.BATCH WHERE BATCH_ID = '4836671'