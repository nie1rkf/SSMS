SELECT	CONVERT(DATETIME, CONVERT(DATE, T.ProcessedDate)) AS LastDateReceived
		, T.SECOND_ID AS EMPLOYEE_ID
		, T.LAST_NAME
		, T.FIRST_NAME
		, O.ORG_NAME
		--, C.Test_Date, EO.description AS [Clearance Type], CL.Title AS Level
FROM dbo.EXM_EMPLOYEE_FEED_100692 T
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.Employee_ID
	inner join dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG9_ID
	--INNER JOIN dbo.EXM_Clearance C ON C.EMPLOYEE_ID = T.Employee_ID
	--							AND year(C.Test_Date) = 2019
	--INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.LEVEL_ID = C.LEVEL_ID
	--									AND CL.Review_Category_ID = C.Review_Category_ID
	--INNER JOIN EXM_Options EO ON EO.option_id = C.Review_Category_ID
	--					AND EO.option_type = 'MED_RVW_CATEGORIES'	
	INNER JOIN
		(
			select	EMPLOYEE_ID, MAX(LOG_ID) as MAX_LOG_ID
			from dbo.EXM_EMPLOYEE_FEED_100692
			where EMPLOYEE_ID in (
			select distinct Employee_ID
			from dbo.EXM_Clearance
			where Org2_ID = '100692'
				and year(Test_Date) = 2019)
			--AND LOG_ID <> (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_100692)
			GROUP BY EMPLOYEE_ID
		) A ON A.EMPLOYEE_ID = T.EMPLOYEE_ID
			AND A.MAX_LOG_ID = T.LOG_ID
WHERE MAX_LOG_ID <> 85
ORDER BY T.LAST_NAME, T.FIRST_NAME


SELECT * FROM dbo.EXM_EMPLOYEE_FEED_LOG_100692 ORDER BY id DESC

-- 1218
-- 1159

SELECT *
FROM dbo.PERSONNEL P
	
WHERE EMPLOYEE_ID IN (


select P.LAST_NAME, P.FIRST_NAME, P.SECOND_ID AS EMPLOYEE_ID, O.ORG_NAME, C.Test_Date, EO.description AS [Clearance Type], CL.Title AS Level
from dbo.EXM_Clearance C
	INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.LEVEL_ID = C.LEVEL_ID
										AND CL.Review_Category_ID = C.Review_Category_ID
	INNER JOIN EXM_Options EO ON EO.option_id = C.Review_Category_ID
						AND EO.option_type = 'MED_RVW_CATEGORIES'	
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
	inner join dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG9_ID
	LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_100692 T ON T.SECOND_ID = P.SECOND_ID
where C.Org2_ID = '100692'
	and year(C.Test_Date) = 2019
	AND T.SECOND_ID IS NULL
	--)
ORDER BY LAST_NAME, FIRST_NAME



SELECT *
from dbo.EXM_EMPLOYEE_FEED_100692
WHERE SECOND_ID = '141083'
ORDER BY FIRST_NAME

SELECT *
from dbo.EXM_Clearance
WHERE Employee_ID = '17330550'