--The first CTE gets the content as a varbinary(max)
--as well as the other important columns for all reports,
--data sources and shared datasets.
WITH ItemContentBinaries AS
(
	SELECT	ItemID
			, Path
			, Name
			,[Type]
			, CASE Type
				   WHEN 2 THEN 'Report'
				   WHEN 5 THEN 'Data Source'
				   WHEN 7 THEN 'Report Part'
				   WHEN 8 THEN 'Shared Dataset'
				   ELSE 'Other' END AS TypeDescription
			, CONVERT(VARBINARY(MAX), Content) AS Content
  FROM dbo.Catalog
  WHERE Type = 2
),

--The second CTE strips off the BOM if it exists...
ItemContentNoBOM AS
(
	SELECT	ItemID
			, Path
			, Name
			, [Type]
			, TypeDescription
			, CASE WHEN LEFT(Content,3) = 0xEFBBBF THEN CONVERT(varbinary(max),SUBSTRING(Content,4,LEN(Content))) ELSE Content END AS Content
  FROM ItemContentBinaries
)
/*
--The outer query gets the content in its varbinary, varchar and xml representations...
SELECT	ReportName
		, TypeDescription
		, v_Content
		, x_Content
FROM
(
	SELECT	Name AS ReportName
			, TypeDescription
			, Content --varbinary
			, CONVERT(VARCHAR(MAX), Content) AS v_Content --varchar
			, CONVERT(XML, Content) AS x_Content --xml
	FROM ItemContentNoBOM
) T
*/

--The old outer query is now a CTE to get the content in its xml form only...
,ItemContentXML AS
(
	SELECT	ItemID
			, Path
			, Name
			, [Type]
			, TypeDescription
			, CONVERT(xml,Content) AS ContentXML
	FROM ItemContentNoBOM
)
--now use the XML data type to extract the queries, and their command types and text....
SELECT	DISTINCT Path
		, ReportName
FROM
(
	SELECT	ItemID
			, Path
			, Name AS ReportName
			, [Type]
			, TypeDescription
			, ContentXML
			, ISNULL(Query.value('(./*:CommandType/text())[1]','nvarchar(1024)'),'Query') AS CommandType
			, Query.value('(./*:CommandText/text())[1]','nvarchar(max)') AS CommandText
	FROM ItemContentXML
	--Get all the Query elements (The "*:" ignores any xml namespaces)
	CROSS APPLY ItemContentXML.ContentXML.nodes('//*:Query') Queries(Query)
) X
WHERE CommandType = 'Query'
	AND CommandText LIKE'%MMP%'

ORDER BY Path, ReportName