DECLARE @TBL_TESTS TABLE
(
	TEST_TYPE	VARCHAR(20)
)

INSERT INTO @TBL_TESTS(TEST_TYPE)

VALUES	('BLOODSAMPLE')
		, ('CVISIT')
		, ('ECG')
		, ('EXM_CLEARANCE')
		, ('HEARING')
		, ('ILOX')
		, ('QUESTIONNAIRE')
		, ('RESPFIT')
		, ('SPIROMETRY')
		, ('URINESAMPLE')
		, ('VISION')
		, ('XRAY')

SELECT  '------------------------------------------------------------------------------------------------------------------------------------------------------------'
		+ CHAR(13) + CHAR(10)
		+ 'UNION' + CHAR(13) + CHAR(10)
		+ 'SELECT B.BATCH_ID' + CHAR(13) + CHAR(10)
		+ 'FROM dbo.BATCH B' + CHAR(13) + CHAR(10) + CHAR(9)
		+ 'INNER JOIN dbo.' + TEST_TYPE + ' X ON X.BATCH_ID = B.BATCH_ID' + CHAR(13) + CHAR(10) + CHAR(9)
		+ 'INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID' + CHAR(13) + CHAR(10)
		+ 'WHERE B.Company_No <> P.ORG2_ID' + CHAR(13) + CHAR(10)
		+ 'UNION' + CHAR(13) + CHAR(10)
		+ 'SELECT B.BATCH_ID' + CHAR(13) + CHAR(10)
		+ 'FROM dbo.BATCH B' + CHAR(13) + CHAR(10) + CHAR(9)
		+ 'INNER JOIN dbo.' + TEST_TYPE + ' X ON B.BATCH_ID = X.BATCH_ID' + CHAR(13) + CHAR(10)
		+ 'WHERE B.Company_No <> X.ORG2_ID '

FROM @TBL_TESTS


--------------------------------------------------------------------------------------------------------------------------------------------------------------------
-- Creates the following code
--------------------------------------------------------------------------------------------------------------------------------------------------------------------
DECLARE @TBL_BATCHES TABLE
(
	BATCH_ID	VARCHAR(20)
)

INSERT INTO @TBL_BATCHES
------------------------------------------------------------------------------------------------------------------------------------------------------------
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.BLOODSAMPLE X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.BLOODSAMPLE X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.CVISIT X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.CVISIT X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.ECG X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.ECG X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.EXM_CLEARANCE X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.EXM_CLEARANCE X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.HEARING X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.HEARING X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.ILOX X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.ILOX X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.QUESTIONNAIRE X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.QUESTIONNAIRE X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.RESPFIT X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.RESPFIT X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.SPIROMETRY X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.SPIROMETRY X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.URINESAMPLE X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.URINESAMPLE X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.VISION X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.VISION X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 
------------------------------------------------------------------------------------------------------------------------------------------------------------
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.XRAY X ON X.BATCH_ID = B.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = X.EMPLOYEE_ID
WHERE B.Company_No <> P.ORG2_ID
UNION
SELECT B.BATCH_ID
FROM dbo.BATCH B
	INNER JOIN dbo.XRAY X ON B.BATCH_ID = X.BATCH_ID
WHERE B.Company_No <> X.ORG2_ID 

IF EXISTS (SELECT TOP 1 BATCH_ID FROM @TBL_BATCHES)
BEGIN
	SELECT BATCH_ID FROM @TBL_BATCHES
END
ELSE
BEGIN
	SELECT '9999999' AS BATCH_ID
END