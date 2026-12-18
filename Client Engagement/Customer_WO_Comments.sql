													
--DECLARE @PARM_CLIENTID VARCHAR(12)													
--SET @PARM_CLIENTID = '100813'													
													
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	ORG2_ID	VARCHAR(20)
	, CE	VARCHAR(50)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
DROP TABLE #TMP_CDF_CURRENT;

INSERT INTO #TBL_TEMP
VALUES
 ('100692', 'LAURA McCAULEY')
, ('113274', 'LAURA McCAULEY')
, ('111248', 'LAURA McCAULEY')
, ('102050', 'LAURA McCAULEY')
, ('102354', 'LAURA McCAULEY')
, ('102096', 'LAURA McCAULEY')
, ('104465', 'LAURA McCAULEY')
, ('110390', 'LAURA McCAULEY')
, ('112038', 'LAURA McCAULEY')
, ('111016', 'LAURA McCAULEY')
, ('104320', 'LAURA McCAULEY')
, ('100953', 'LAURA McCAULEY')
, ('102232', 'LAURA McCAULEY')
, ('110544', 'LAURA McCAULEY')
, ('111426', 'LAURA McCAULEY')
, ('100952', 'LAURA McCAULEY')
, ('100888', 'LAURA McCAULEY')
, ('100907', 'LAURA McCAULEY')
, ('100313', 'LAURA McCAULEY')
, ('100656', 'LAURA McCAULEY')
, ('111659', 'LAURA McCAULEY')
, ('110803', 'LAURA McCAULEY')
, ('111442', 'LAURA McCAULEY')
, ('110522', 'LAURA McCAULEY')
, ('111910', 'LAURA McCAULEY')
, ('112984', 'LAURA McCAULEY')
, ('102427', 'LAURA McCAULEY')
, ('163095', 'LAURA McCAULEY')
, ('104038', 'LAURA McCAULEY')
, ('100392', 'LAURA McCAULEY')
, ('110697', 'GENA MUNSCH')
, ('103145', 'GENA MUNSCH')
, ('103192', 'GENA MUNSCH')
, ('102120', 'GENA MUNSCH')
, ('110016', 'GENA MUNSCH')
, ('102140', 'GENA MUNSCH')
, ('111378', 'GENA MUNSCH')
, ('103146', 'GENA MUNSCH')
, ('100684', 'GENA MUNSCH')
, ('110543', 'GENA MUNSCH')
, ('110582', 'GENA MUNSCH')
, ('111244', 'GENA MUNSCH')
, ('111740', 'GENA MUNSCH')
, ('100956', 'GENA MUNSCH')
, ('111159', 'GENA MUNSCH')
, ('161071', 'GENA MUNSCH')
, ('110654', 'GENA MUNSCH')
, ('161735', 'GENA MUNSCH')
, ('110630', 'GENA MUNSCH')
, ('100948', 'GENA MUNSCH')
, ('102347', 'GENA MUNSCH')
, ('110731', 'GENA MUNSCH')
, ('102365', 'GENA MUNSCH')
, ('103202', 'GENA MUNSCH')
, ('103202', 'GENA MUNSCH')
, ('113056', 'GENA MUNSCH')
, ('112936', 'GENA MUNSCH')
, ('102344', 'GENA MUNSCH')
, ('111890', 'KIM LAPSLEY')
, ('112660', 'KIM LAPSLEY')
, ('112304', 'KIM LAPSLEY')
, ('103141', 'KIM LAPSLEY')
, ('110006', 'KIM LAPSLEY')
, ('102113', 'KIM LAPSLEY')
, ('113741', 'KIM LAPSLEY')
, ('113044', 'KIM LAPSLEY')
, ('161445', 'KIM LAPSLEY')
, ('100919', 'KIM LAPSLEY')
, ('100845', 'KIM LAPSLEY')
, ('111166', 'KIM LAPSLEY')
, ('161466', 'KIM LAPSLEY')
, ('161471', 'KIM LAPSLEY')
, ('102186', 'KIM LAPSLEY')
, ('113005', 'KIM LAPSLEY')
, ('102214', 'KIM LAPSLEY')
, ('110525', 'KIM LAPSLEY')
, ('112690', 'KIM LAPSLEY')
, ('100968', 'KIM LAPSLEY')
, ('112122', 'KIM LAPSLEY')
, ('110865', 'KIM LAPSLEY')
, ('161596', 'KIM LAPSLEY')
, ('110925', 'KIM LAPSLEY')
, ('100417', 'KIM LAPSLEY')
, ('110338', 'KIM LAPSLEY')
, ('163196', 'KIM LAPSLEY')
, ('100696', 'KIM LAPSLEY')
, ('102489', 'KIM LAPSLEY')
, ('113217', 'JOE GAYOSSO')
, ('110098', 'JOE GAYOSSO')
, ('110619', 'JOE GAYOSSO')
, ('110342', 'JOE GAYOSSO')

DECLARE @PathAndFilename	VARCHAR(256)
SET @PathAndFilename = '\\mercator\CDF\Incoming\ADM\Comments.csv'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#DataToExport'))
DROP TABLE #DataToExport;

CREATE TABLE #DataToExport
(
	Sort	INT IDENTITY
	, Line	VARCHAR(MAX)
)

SELECT	'"' + COALESCE(CE, '') + '",'
		+ '"' + COALESCE(Comment_Type, '') + '",'												
		+ '"' + COALESCE(Company_No, '') + '",'										
		+ '"' + COALESCE(Company_Name, '') + '",'											
		+ '"' + COALESCE(Customer_No, '') + '",'										
		+ '"' + COALESCE(Customer_Name, '') + '",'											
		+ '"' + COALESCE([Role], '') + '",'											
		+ '"' + COALESCE(Comment, '') + '",'											
		+ '"' + COALESCE(CONVERT(VARCHAR(10), Date, 101), '') + '"' AS Line										
INTO #TMP_CDF_CURRENT
FROM
(
--Return the relevant comments.													
SELECT	T1.CE
		, 'Customer Comments' AS Comment_Type
		, T.COMPANY COLLATE Latin1_General_100_CI_AS AS Company_No
		, T.COMPANY_NAME COLLATE Latin1_General_100_CI_AS AS Company_Name
		, T.ORG_ID COLLATE Latin1_General_100_CI_AS AS Customer_No											
		, CON.Name AS Customer_Name											
		, C.[Role]											
		, REPLACE(REPLACE(C.Comment, CHAR(10), ' '), '"', '') AS Comment											
		, NULLIF(CONVERT(VARCHAR(10), C.Date, 1), '1/1/1753') AS Date 											
FROM dbo.[Examinetics$Comment Line] C													
	INNER JOIN DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL T 
			INNER JOIN #TBL_TEMP T1 ON T1.ORG2_ID = T.COMPANY
		ON T.ORG_ID = C.No_ COLLATE Latin1_General_100_CI_AS	
													AND T.COMPANY IN (SELECT ORG2_ID FROM #TBL_TEMP)
	INNER JOIN dbo.Examinetics$Contact CON ON CON.No_= T.ORG_ID COLLATE Latin1_General_100_CI_AS												
WHERE CON.Inactive = 0 													
	AND C.Inactive = 0												
	AND LTRIM(RTRIM(Comment)) <> ''												
	--AND Role <> 'OHS'												
													
	union all												
SELECT	T1.CE
		, 'WO Comments' AS Comment_Type
		, C.[Company No_] AS Company_No
		, C.[Company Name] AS Company_Name
		, WOH.[Customer No_]	AS Customer_No										
		, WOH.[Customer Name]	AS Customer_Name										
		, WOC.Code AS Role											
		, REPLACE(REPLACE(WOC.Comment, CHAR(10), ' '), '"', '') AS Comment											
		, CONVERT(VARCHAR(10), WOC.Date, 101) AS Dte											
FROM dbo.[Examinetics$Work Order Comment] WOC													
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = WOC.[Document No_]												
	INNER JOIN dbo.Examinetics$Contact C
			INNER JOIN #TBL_TEMP T1 ON T1.ORG2_ID = C.[Company No_] COLLATE Latin1_General_100_CI_AS
		ON C.No_ = WOH.[Customer No_]												
) X
--WHERE CE = 'GENA MUNSCH'
ORDER BY CE, Comment_Type, Customer_Name

INSERT INTO #DataToExport (Line)
	SELECT 'CE,Comment_Type,Company_No,Company_Name,Customer_No,Customer_Name,[Role],Comment,Date'
	UNION ALL
	SELECT	LINE
	FROM #TMP_CDF_CURRENT

--SELECT * FROM #DataToExport


					DECLARE @fso	INT
					DECLARE @hr		INT
					DECLARE @ts		INT
					DECLARE @IOMode	INT				;SET @IOMode = 2 
					DECLARE @src	VARCHAR(255)
					DECLARE @desc	VARCHAR(255)

					-- Create a filesystem object
					EXEC @hr = sp_OACreate 'Scripting.FileSystemObject', @fso OUT
					IF @hr <> 0
					BEGIN
						EXEC sp_OAGetErrorInfo @fso, @src OUT, @desc OUT
						SELECT hr = CONVERT(varbinary(4),@hr), Source = @src, Description = @desc
						RETURN
					END
					
					--Open a text file
					--Parameters are object.OpenTextFile(filename[, iomode[, create[,format]]])
					--ioMode constants are: 1 (readint), 2 (writing), 8 (appending)
					EXEC @hr = sp_OAMethod @fso, 'OpenTextFile', @ts OUT, @PathAndFilename, @IOMode, true
					IF @hr <> 0
					BEGIN
						SELECT 'Error opening text file: ' + @PathAndFilename AS ReportStatus
						EXECUTE sp_OADestroy @fso
						RETURN
					END

					--Write out the custom data.
					DECLARE @DataLine VARCHAR(MAX)
					DECLARE Line_Cursor CURSOR FOR
			
					SELECT Line 
					FROM #DataToExport
					ORDER BY Sort

					OPEN Line_Cursor
					FETCH NEXT FROM Line_Cursor INTO @DataLine

					WHILE @@FETCH_STATUS = 0
					BEGIN
						EXEC @hr = sp_OAMethod @ts, 'WriteLine', NULL, @DataLine
						IF @hr <> 0
						BEGIN
							SELECT 'Error writing text file: ' + @PathAndFilename AS ReportStatus
							EXECUTE sp_OADestroy @ts
							EXECUTE sp_OADestroy @fso
							RETURN
						END
				
						FETCH NEXT FROM Line_Cursor INTO @DataLine
					END
					CLOSE Line_Cursor
					DEALLOCATE Line_Cursor

					-- Close the text stream.
					EXEC @hr = sp_OAMethod @ts, 'Close', NULL
					IF @hr <> 0
					BEGIN
						SELECT 'Error closing text file: ' + @PathAndFilename AS ReportStatus
						EXECUTE sp_OADestroy @ts
						EXECUTE sp_OADestroy @fso
						RETURN
					END

					-- Clean up. 
					EXECUTE sp_OADestroy @ts
					EXECUTE sp_OADestroy @fso
