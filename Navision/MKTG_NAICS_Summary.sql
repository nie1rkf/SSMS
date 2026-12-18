DECLARE @VAR_NAISC TABLE
(
	CODE		VARCHAR(5),
	DESCRIPTION	VARCHAR(MAX)
)

DECLARE @VAR_ORG2 TABLE
(
	ORG2_ID		VARCHAR(12), 
	ORG2_NAME	VARCHAR(30), 
	NAISC_Code	VARCHAR(40),
	CODE		VARCHAR(5)
)

DECLARE @VAR_ORG9 TABLE
(
	ORG9_ID		VARCHAR(12), 
	ORG9_NAME	VARCHAR(30), 
	COMPANY_NO	VARCHAR(12), 
	NAISC_Code	VARCHAR(40),
	CODE		VARCHAR(5)
)

INSERT INTO @VAR_NAISC
	SELECT 11, 'Agriculture, Forestry, Fishing and Hunting'
	UNION
	SELECT 21, 'Mining, Quarrying, and Oil and Gas Extraction'
	UNION
	SELECT 22, 'Utilities'
	UNION
	SELECT 23, 'Construction'
	UNION
	SELECT 31, 'Manufacturing'
	UNION
	SELECT 32, 'Manufacturing'
	UNION
	SELECT 33, 'Manufacturing'
	UNION
	SELECT 42, 'Wholesale Trade'
	UNION
	SELECT 44, 'Retail Trade'
	UNION
	SELECT 45, 'Retail Trade'
	UNION
	SELECT 48, 'Transportation and Warehousing'
	UNION
	SELECT 49, 'Transportation and Warehousing'
	UNION
	SELECT 51, 'Information'
	UNION
	SELECT 52, 'Finance and Insurance'
	UNION
	SELECT 53, 'Real Estate and Rental and Leasing'
	UNION
	SELECT 54, 'Professional, Scientific, and Technical Services'
	UNION
	SELECT 55, 'Management of Companies and Enterprises'
	UNION
	SELECT 56, 'Administrative and Support and Waste Management and Remediation Services'
	UNION
	SELECT 61, 'Educational Services'
	UNION
	SELECT 62, 'Health Care and Social Assistance'
	UNION
	SELECT 71, 'Arts, Entertainment, and Recreation'
	UNION
	SELECT 72, 'Accommodation and Food Services'
	UNION
	SELECT 81, 'Other Services (except Public Administration)'
	UNION
	SELECT 92, 'Public Administration'
--SELECT * FROM @VAR_NAISC

INSERT INTO @VAR_ORG2
SELECT	No_
		, [Name]
		, NAISC_Code
		, CASE WHEN NAISC_Code IS NOT NULL THEN LEFT(NAISC_Code, 2) END AS CODE
FROM [Examinetics$Contact]
WHERE Inactive = 0
	AND [Type] = '0'
	AND No_ NOT IN ('100000', '100001', '100007')

INSERT INTO @VAR_ORG9
SELECT	No_
		, [Name]
		, [Company No_]
		, NAISC_Code
		, CASE WHEN NAISC_Code IS NOT NULL THEN LEFT(NAISC_Code, 2) END AS CODE
FROM [Examinetics$Contact]
WHERE Inactive = 0
	AND [Type] = '2'
	AND No_ NOT IN ('100000', '100001', '100007')

SELECT	'1' AS PK
		, CASE WHEN DESCRIPTION IS NULL
			THEN 'Not Assigned' 
			ELSE DESCRIPTION END AS DESCRIPTION
		, COUNT(ORG2_ID) AS CT
FROM @VAR_ORG2 O2
	LEFT OUTER JOIN @VAR_NAISC N2 ON N2.CODE = O2.CODE
GROUP BY DESCRIPTION

UNION
SELECT	'2' AS PK
		, CASE WHEN DESCRIPTION IS NULL
			THEN 'Not Assigned' 
			ELSE DESCRIPTION END AS DESCRIPTION
		, COUNT(ORG9_ID) AS CT
FROM @VAR_ORG9 O9
	LEFT OUTER JOIN @VAR_NAISC N9 ON N9.CODE = O9.CODE
GROUP BY DESCRIPTION