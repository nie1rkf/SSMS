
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
			, x.value(''(@Name)[1]'', ''VARCHAR(250)'')  				 AS DataSetName     
			, x.value(''(Query/DataSourceName)[1]'',''VARCHAR(250)'') 	 AS DataSourceName  
			, x.value(''(Query/CommandText)[1]'',''VARCHAR(MAX)'') 		 AS CommandText     
	FROM
	(
		SELECT	REPLACE(C.Path, ''/'' + C.Name, '''') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
			--AND C.Name = ''AA_Corporate_Summary''
		
	) a 
	  CROSS APPLY reportXML.nodes(''/Report/DataSets/DataSet'') r (x) 
) Z
WHERE CHARINDEX(''service_type'', CommandText) > 0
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
			, x.value(''(@Name)[1]'', ''VARCHAR(250)'')  				 AS DataSetName     
			, x.value(''(Query/DataSourceName)[1]'',''VARCHAR(250)'') 	 AS DataSourceName  
			, x.value(''(Query/CommandText)[1]'',''VARCHAR(MAX)'') 		 AS CommandText     
	FROM
	(
		SELECT	REPLACE(C.Path, ''/'' + C.Name, '''') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
			--AND C.Name = ''AA_Corporate_Summary''
		
	) a 
	  CROSS APPLY reportXML.nodes(''/Report/DataSets/DataSet'') r (x) 
) Z
WHERE CHARINDEX(''service_type'', CommandText) > 0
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
			, x.value(''(@Name)[1]'', ''VARCHAR(250)'')  				 AS DataSetName     
			, x.value(''(Query/DataSourceName)[1]'',''VARCHAR(250)'') 	 AS DataSourceName
			, x.value(''(Query/CommandText)[1]'',''VARCHAR(MAX)'') 		 AS CommandText     
	FROM
	(
		SELECT	REPLACE(C.Path, ''/'' + C.Name, '''') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
				--AND C.Name = ''AA_Corporate_Summary''
	
	) a 
	  CROSS APPLY reportXML.nodes(''/Report/DataSets/DataSet'') r (x) 
) Z
WHERE CHARINDEX(''service_type'', CommandText) > 0
ORDER BY REPORT_PATH, ReportName'

EXEC(@SQL2010)

/*
		SELECT	REPLACE(C.Path, '/' + C.Name, '') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
			--and c.Name = 'MKTG_CSC_Scheduling_Email'
			and CAST(CAST(content AS varbinary(max)) AS varchar(max)) like '%DynamicsNAV%'

	SELECT	REPLACE(C.Path, '/' + C.Name, '') AS Report_Path
				, C.Path AS Dir
				, C.Name
				, CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)) AS reportXML 
		FROM  ReportServer$ALPHA.dbo.Catalog C 
		WHERE  C.Content is not null 
			AND  C.Type = 2 
			--and c.Name = 'MKTG_CSC_Scheduling_Email'
			and CAST(CAST(content AS varbinary(max)) AS varchar(max)) like '%Fields!DrKentPeterson_logo.Value%'
			--and CAST(CAST(content AS varbinary(max)) AS varchar(max)) not like '%DrKentPeterson_logo%'


*/

/*
 DataSourceName = ''EXAM_PROD''

CHARINDEX(''EXAM_PROD'', CommandText) > 0
		 , DataSetName
		, CommandText 
		, CHARINDEX(''EXAM_PROD'', CommandText) AS RF
			, x.value(''(Query/CommandText)[1]'',''VARCHAR(MAX)'') 		 AS CommandText     

	  CROSS APPLY x.nodes(''Fields/Field'') f(df)  



SELECT *
		, CHARINDEX('EXAM_PROD', CommandText) AS RF
FROM ##TBL_TEMP
		, df.value(''(@Name)[1]'',''VARCHAR(250)'') 				 AS Fields          
		, df.value(''(DataField)[1]'',''VARCHAR(250)'') 			 AS DataField       
		, df.value(''(rd:TypeName)[1]'',''VARCHAR(250)'') 			 AS DataType        

Declare @Namespace NVARCHAR(500) 

SELECT @Namespace= SUBSTRING( 
                   x.CatContent   
                  ,x.CIndex 
                  ,CHARINDEX('"',x.CatContent,x.CIndex+7) - x.CIndex 
                ) 
      FROM 
     ( 
         SELECT CatContent = CONVERT(NVARCHAR(MAX),CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content))) 
                ,CIndex    = CHARINDEX('xmlns="',CONVERT(NVARCHAR(MAX),CONVERT(XML,CONVERT(VARBINARY(MAX),C.Content)))) 
           FROM dbo.Catalog C 
          WHERE C.Content is not null 
            AND C.Type  = 2 

     ) X 
SELECT @Namespace
*/