
Declare @Namespace2005 NVARCHAR(500) 
Declare @SQL2005   VARCHAR(max) 
set @Namespace2005 = 'xmlns="http://schemas.microsoft.com/sqlserver/reporting/2005/01/reportdefinition'
SELECT @Namespace2005 = REPLACE(@Namespace2005,'xmlns="','') + '' 

SELECT @SQL2005 = 'WITH XMLNAMESPACES ( DEFAULT ''' + @Namespace2005 + ''', ''http://schemas.microsoft.com/SQLServer/reporting/reportdesigner'' AS rd ) 
SELECT	DISTINCT Report_Path
		, Dir
		, ReportName
		, CommandText
FROM
(
	SELECT   Report_Path
			, Dir
			, name														 AS ReportName		
			, x.value(''(ActionInfo/Actions/Action)[1]'',''VARCHAR(MAX)'') 		 AS CommandText     
	FROM
	(
		SELECT	REPLACE(C.Path, ''/'' + C.Name, '''') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
	) a 
	  CROSS APPLY reportXML.nodes(''/Report/ReportSections/ReportSection/Body/ReportItems/Tablix/TablixBody/TablixRows/TablixRow/TablixCells/TablixCell/CellContents/Textbox'') r (x) 
) Z
WHERE CHARINDEX(''DynamicsNAV:'', CommandText) > 0
ORDER BY REPORT_PATH, ReportName'

EXEC(@SQL2005)

Declare @Namespace2008 NVARCHAR(500) 
Declare @SQL2008   VARCHAR(max) 
set @Namespace2008 = 'xmlns="http://schemas.microsoft.com/sqlserver/reporting/2008/01/reportdefinition'
SELECT @Namespace2008 = REPLACE(@Namespace2008,'xmlns="','') + '' 

SELECT @SQL2008 = 'WITH XMLNAMESPACES ( DEFAULT ''' + @Namespace2008 + ''', ''http://schemas.microsoft.com/SQLServer/reporting/reportdesigner'' AS rd ) 

SELECT	DISTINCT Report_Path
		, Dir
		, ReportName
		, CommandText
FROM
(
	SELECT   Report_Path
			, Dir
			, name														 AS ReportName		
			, x.value(''(ActionInfo/Actions/Action)[1]'',''VARCHAR(MAX)'') 		 AS CommandText     
	FROM
	(
		SELECT	REPLACE(C.Path, ''/'' + C.Name, '''') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
	) a 
	  CROSS APPLY reportXML.nodes(''/Report/ReportSections/ReportSection/Body/ReportItems/Tablix/TablixBody/TablixRows/TablixRow/TablixCells/TablixCell/CellContents/Textbox'') r (x) 
) Z
WHERE CHARINDEX(''DynamicsNAV:'', CommandText) > 0
ORDER BY REPORT_PATH, ReportName'

EXEC(@SQL2008)

Declare @Namespace2010 NVARCHAR(500) 
Declare @SQL2010   VARCHAR(max) 
set @Namespace2010 = 'xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/01/reportdefinition'
SELECT @Namespace2010 = REPLACE(@Namespace2010,'xmlns="','') + '' 

SELECT @SQL2010 = 'WITH XMLNAMESPACES ( DEFAULT ''' + @Namespace2010 + ''', ''http://schemas.microsoft.com/SQLServer/reporting/reportdesigner'' AS rd ) 

SELECT	DISTINCT Report_Path
		, Dir
		, ReportName
		, CommandText   
FROM
(
	SELECT   Report_Path
			, Dir
			, name														 AS ReportName		
			, x.value(''(ActionInfo/Actions/Action)[1]'',''VARCHAR(MAX)'') 		 AS CommandText     
	FROM
	(
		SELECT	REPLACE(C.Path, ''/'' + C.Name, '''') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
	) a 
	  CROSS APPLY reportXML.nodes(''/Report/ReportSections/ReportSection/Body/ReportItems/Tablix/TablixBody/TablixRows/TablixRow/TablixCells/TablixCell/CellContents/Textbox'') r (x) 
) Z
WHERE CHARINDEX(''DynamicsNAV:'', CommandText) > 0
ORDER BY REPORT_PATH, ReportName'
EXEC(@SQL2010)

