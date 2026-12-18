IF EXISTS (	SELECT * FROM tempdb.dbo.sysobjects
			WHERE xtype in ('U')  
				AND id = OBJECT_ID(N'tempdb..#TMP_SEARCH'))
DROP TABLE #TMP_SEARCH

SELECT	IDENTITY(INT, 1,1) ID
		, 'SELECT * FROM dbo.PERSONNEL P WHERE ORG2_ID = ''' + FP.Org2_ID
			+ ''' AND (LAST_NAME LIKE ''%' + REPLACE(FP.Last_Name, '''', '''''') +  '%'' OR ''' + REPLACE(FP.Last_Name, '''','''''') + ''' LIKE ''%'' + LAST_NAME + ''%'') '
			+ ' AND LEFT(FIRST_NAME, 1) = ''' + LEFT(LTRIM(FP.FIRST_NAME), 1) + '''' AS CMD1
		, 'SELECT * FROM uf_EXM_PARTICIPANTduplicate(''' 
				+ REPLACE(FP.Second_ID, '''','''''') + ''', ''' 
				+ REPLACE(FP.Last_Name, '''','''''') + ''', ''' 
				+ REPLACE(FP.First_Name, '''','''''') +''', NULL, '''
				+ CONVERT(VARCHAR(27), FP.Birth_Date, 121) + ''', '''
				+ FP.GENDER 
				+ ''', NULL, NULL, NULL, NULL, NULL, '''
				+ FP.Org2_ID 
				+ ''', NULL, NULL)' AS cmd_DUPE
		, FP.* 
		, FI.OriginalImportDate
INTO #TMP_SEARCH
FROM dbo.EXM_FDI_Personnel FP 
	JOIN dbo.EXM_FDI_Import FI on FI.ImportId = FP.ImportId
							AND FI.ImportType = 'MobileCapture'
	JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = FP.XID
WHERE FP.ImportStatus = 'Created'
ORDER BY FI.OriginalImportDate  

UPDATE #TMP_SEARCH
SET cmd_DUPE =	REPLACE(cmd_DUPe , 'SELECT * ','SELECT ''' + CONVERT(VARCHAR(15), ID) +''', * ')

--  SELECT * FROM #TMP_SEARCH 

DECLARE @CMD VARCHAR(MAX)
set @CMD = ''

SELECT @CMD = @CMD + 'INSERT INTO ##TMP_DUPLIST ' + cmd_DUPE + ';' 
FROM #TMP_SEARCH

IF EXISTS (	SELECT * FROM tempdb.dbo.sysobjects
			WHERE xtype in ('U')  
				AND id = OBJECT_ID(N'tempdb..##TMP_DUPLIST'))
DROP TABLE ##TMP_DUPLIST;

SELECT	CONVERT(INT, NULL) AS ID
		, * 
INTO ##TMP_DUPLIST 
FROM dbo.uf_EXM_PARTICIPANTduplicate(NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
WHERE 1 = 2 

EXEC (@CMD)

SELECT	DL.ID
		, CO.ORG_NAME AS 'Client'
		, P.ORG2_ID
		, DL.RESULT
		, DL.EMPLOYEE_ID
		, CR.OriginalImportDate 'MC_CREATION'
		, DL.SECOND_ID
		, DL.LAST_NAME
		, DL.FIRST_NAME
		, DL.EMPLOYMENT_STATUS
		, DL.GENDER
		, DL.BIRTH_DATE
FROM ##TMP_DUPLIST DL 
	JOIN dbo.PERSONNEL p ON P.EMPLOYEE_ID = DL.EMPLOYEE_ID 
	JOIN dbo.EXM_ORGINFO CO ON co.org_id = P.ORG2_ID 
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT FI.OriginalImportDate
					,  FP.XID
			FROM dbo.EXM_FDI_Personnel FP
				JOIN dbo.EXM_FDI_Import FI on FI.ImportId = FP.ImportId
			WHERE FP.ImportStatus = 'Created' 
		) CR ON CR.XID = DL.EMPLOYEE_ID
	WHERE ID IN (SELECT ID FROM ##TMP_DUPLIST GROUP BY ID HAVING COUNT(*) > 1)
	ORDER BY CO.ORG_NAME
			, DL.ID
			, DL.EMPLOYEE_ID
			, DL.LAST_NAME
			, DL.FIRST_NAME