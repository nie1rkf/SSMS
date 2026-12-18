--==========================================================================================================
-- Check for Duplicates
--==========================================================================================================
IF OBJECT_ID('tempdb..#TBL_CC_Dups') IS NOT NULL
	DROP TABLE #TBL_CC_Dups

CREATE TABLE #TBL_CC_Dups
(
	Customer_No		VARCHAR(20)
	, Customer_Name	VARCHAR(50)
	, Client_Code	VARCHAR(30)
	, Address		VARCHAR(50)
	, City			VARCHAR(30)
	, ST			VARCHAR(30)
	, Zip			VARCHAR(20)
)

INSERT INTO #TBL_CC_Dups
	SELECT	No_			AS Customer_No
			, Name		AS Customer_Name
			, Client_Code
			, Address
			, City
			, County AS ST
			, [Post Code] AS Zip
	FROM EXAM_PROD.dbo.Examinetics$Contact
	WHERE Client_Code IN (
				SELECT Client_Code
				FROM
				(
					SELECT	A.Customer_No
							, A.Customer_Name
							, Split.A.value('.', 'varchar(10)') AS Client_Code
					FROM
					(
						SELECT	No_			AS Customer_No
								, Name		AS Customer_Name
								, Client_Code
								, CONVERT(XML, '<M>' + REPLACE(Client_Code, '|', '</M><M>') + '</M>') AS STRING
						FROM EXAM_PROD.dbo.Examinetics$Contact
						WHERE [Company No_] = '112936'
							AND Inactive = 0
							AND Type = 2
							AND Client_Code <> ''
					) A
						CROSS APPLY STRING.nodes ('/M') AS Split(A)
				) X
				GROUP BY Client_Code
				HAVING COUNT(*) > 1)
	ORDER BY Client_Code
			, Name

SELECT * FROM #TBL_CC_Dups

--==========================================================================================================
-- Navision Facilities with no Client Codes
--==========================================================================================================
IF OBJECT_ID('tempdb..#TBL_CC_FEED') IS NOT NULL
	DROP TABLE #TBL_CC_FEED

CREATE TABLE #TBL_CC_FEED
(
	ClientCode	VARCHAR(30)
	, ORG9_ID	VARCHAR(20)
	, ORG9_NAME	VARCHAR(50)
)

INSERT INTO #TBL_CC_FEED
	SELECT	DISTINCT ClientCode
			, ORG9_ID
			, ORG9_NAME
	FROM dbo.EXM_EMPLOYEE_FEED_112936
	WHERE LOG_ID = 23
		AND ProcessedStatus & 256 <> 256 -- Not including Corporate employees

SELECT	C.No_ AS Customer_No
		, C.Name AS Customer_Name
		, C.Client_Code
		, C.Address
		, C.City
		, C.County AS ST
		, C.[Post Code] AS Zip
		, T.ClientCode
		, T.ORG9_NAME
FROM EXAM_PROD.dbo.Examinetics$Contact C 
	LEFT OUTER JOIN #TBL_CC_FEED T ON T.ClientCode = C.Client_Code COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE C.[Company No_] = '112936'
	AND C.Type = 2
	AND C.Inactive = 0
	and T.ClientCode IS NULL
ORDER BY C.Name


--==========================================================================================================
-- Feed Facilities with Navision Locations
--==========================================================================================================
SELECT	T.ClientCode
		, T.ORG9_NAME
		, C.No_ AS Customer_No
		, C.Name AS Customer_Name
		, C.Client_Code
		, C.Address
		, C.City
		, C.County AS ST
		, C.[Post Code] AS Zip
FROM #TBL_CC_FEED T
	LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact C  ON C.Client_Code = T.ClientCode COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE C.No_ IS NULL
ORDER BY T.ORG9_NAME

