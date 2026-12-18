-- T1 with slash or backslash
SELECT	EMPLOYEE_ID
		, CONVERT(DATE, TEST_DATE) AS TESTDATE
		, TEST_DATE
		, TEST_TIME
		, T1 
		, MOD_USR_NAME
		, MOD_DATE_TIME
FROM HEARING
WHERE (T1 Like '%/%' Or T1 Like '%\%') 
	AND MOD_DATE_TIME < CONVERT(DATE, GETDATE())

-- T1 with no pipes or too many pipes, fixing these isn't quite as important as just getting rid of the slashes and backslashes
SELECT	EMPLOYEE_ID
		, CONVERT(DATE, TEST_DATE) AS TESTDATE
		, TEST_DATE
		, TEST_TIME
		, T1
		, MOD_USR_NAME
		, MOD_DATE_TIME
FROM HEARING
WHERE ((T1 NOT LIKE '%|%' AND T1 IS NOT NULL) OR T1 LIKE '%|%|%')
	AND MOD_DATE_TIME < CONVERT(DATE, GETDATE())

union

-- T0 with slash or backslash
SELECT	EMPLOYEE_ID
		, CONVERT(DATE, TEST_DATE) AS TESTDATE
		, TEST_DATE
		, TEST_TIME
		, T0
		, MOD_USR_NAME
		, MOD_DATE_TIME
FROM HEARING
WHERE INSTRUMENT_ID IS NULL
	AND (T0 LIKE '%/%' OR T0 LIKE '%\%') 
	AND MOD_DATE_TIME < CONVERT(DATE, GETDATE())

union

-- T0 with no pipes or too many pipes, fixing these isn't quite as important as just getting rid of the slashes and backslashes
SELECT	EMPLOYEE_ID
		, CONVERT(DATE, TEST_DATE) AS TESTDATE
		, TEST_DATE
		, TEST_TIME
		, T0
		, MOD_USR_NAME
		, MOD_DATE_TIME
FROM HEARING
WHERE INSTRUMENT_ID IS NULL
	AND ((T0 NOT LIKE '%|%|%' AND T0 IS NOT NULL AND T0 <> '') OR T0 LIKE '%|%|%|%')
		AND MOD_DATE_TIME < CONVERT(DATE, GETDATE())
