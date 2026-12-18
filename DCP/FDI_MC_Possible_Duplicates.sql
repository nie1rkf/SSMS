IF EXISTS ( SELECT * FROM tempdb.dbo.sysobjects
                  WHERE xtype in ('U')  
                        AND id = OBJECT_ID(N'tempdb..#TMP_SEARCH'))
DROP TABLE #TMP_SEARCH

--==============================================================================================================================================================
-- Create #TMP_SEARCH table with possible duplicate candidates from new employee added in recent uploads
--==============================================================================================================================================================
SELECT IDENTITY(INT, 1,1) ID
    , 'SELECT * FROM dbo.PERSONNEL P WHERE ORG2_ID = ''' + FP.Org2_ID
            + ''' AND (LAST_NAME LIKE ''%' + REPLACE(FP.Last_Name, 0'', 0'''') +  '%'' OR ''' + REPLACE(FP.Last_Name, 0'','''''') + ''' LIKE ''%'' + LAST_NAME + ''%'') '
            + ' AND LEFT(FIRST_NAME, 1) = ''' + LEFT(LTRIM(FP.FIRST_NAME), 1) + '''' AS CMD1
    , 'SELECT * FROM uf_EXM_PARTICIPANTduplicate(''' 
                + REPLACE(coalesce(P.SECOND_ID, FP.Second_ID), 0'','''''') + ''', 0' 
                + REPLACE(FP.Last_Name, 0'','''''') + ''', 0' 
                + REPLACE(FP.First_Name, 0'','''''') +''', NULL, 0'
                + CONVERT(VARCHAR(27), FP.Birth_Date, 121) + ''', 0'
                + FP.GENDER 
                + ''', NULL, NULL, NULL, NULL, NULL, 0'
                + FP.Org2_ID 
                + ''', NULL, NULL)' AS cmd_DUPE
    , FP.* 
    , FI.OriginalImportDate
INTO #TMP_SEARCH
FROM dbo.EXM_FDI_Personnel FP 
	INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FP.ImportId
								AND FI.ImportType = 'MobileCapture'
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = FP.XID
WHERE FP.ImportStatus = 'Created'
ORDER BY FI.OriginalImportDate  

UPDATE #TMP_SEARCH
SET cmd_DUPE =    REPLACE(cmd_DUPe , 'SELECT * ','SELECT ''' + CONVERT(VARCHAR(15), ID) +''', 0' + CONVERT(VARCHAR(128), Importid) + ''' AS ImportId, 0' + Employee_ID + ''' AS FDI_EID, * ')

--  SELECT * FROM #TMP_SEARCH 

--==============================================================================================================================================================
-- Create @GT_NAME temp table 
--==============================================================================================================================================================
DECLARE @CMD VARCHAR(MAX)
SET @CMD = ''

declare @GT_NAME varchar(128); set @GT_NAME = (select '##TMP_DUPLIST' + replace(newid(), '-', 0) )
PRINT @GT_NAME

IF EXISTS ( SELECT * FROM tempdb.dbo.sysobjects
                  WHERE xtype in ('U')  
                        AND id = OBJECT_ID(@GT_NAME))
BEGIN 
      SET @CMD = 'DROP TABLE ' + @GT_NAME
      EXEC (@CMD)
END 

SET @CMD = 'SELECT	CONVERT(INT, NULL) AS ID
					, CONVERT(VARCHAR(128), NULL) AS ImportId
					, CONVERT(VARCHAR(25), NULL) AS FDI_EID
					, * 
			INTO ' + @GT_NAME + '
			FROM dbo.uf_EXM_PARTICIPANTduplicate(NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL)
			WHERE 1 = 2'
EXEC (@CMD)

--==============================================================================================================================================================
-- INSERT INTO @GT_NAME all the SQL commands for the new employees to be executed
--==============================================================================================================================================================
SET @CMD = '' 
SELECT @CMD = @CMD + 'INSERT INTO ' + @GT_NAME + ' '  + cmd_DUPE + ';' 
FROM #TMP_SEARCH

EXEC (@CMD)

--==============================================================================================================================================================
-- UPDATE dbo.EXM_FDI_Personnel ImportStatus to Created-NoDuplicateFound for non-duplicates
--==============================================================================================================================================================
SET @CMD = '' 
SET @CMD = 'UPDATE FP
			SET FP.ImportStatus = ''Created-NoDuplicateFound''
			FROM ' + @GT_NAME + ' GL
				INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = GL.ImportId
													AND FP.Employee_ID = GL.FDI_EID
			WHERE GL.ID NOT IN (SELECT ID FROM ' + @GT_NAME + ' GROUP BY ID HAVING COUNT(*) > 1)'
EXEC (@CMD)

--==============================================================================================================================================================
-- Return result set for report
--==============================================================================================================================================================
SET @CMD = 'SELECT	DL.ID
					, CO.ORG_NAME AS ''Client''
					, P.ORG2_ID
					, DL.RESULT
					, DL.EMPLOYEE_ID
					, CR.OriginalImportDate ''MC_CREATION''
					, DL.SECOND_ID + CASE WHEN CR.SECOND_ID IS NOT NULL AND COALESCE(CR.SECOND_ID, 0'') <> COALESCE(DL.SECOND_ID, 0'') 
										THEN '' (FDI:'' + COALESCE(CR.SECOND_ID, 0'') + '')'' 
										ELSE '''' END AS SECOND_ID 
					, DL.LAST_NAME
					, DL.FIRST_NAME
					, DL.EMPLOYMENT_STATUS
					, DL.GENDER
					, DL.BIRTH_DATE
			FROM ' + @GT_NAME + ' DL 
				  JOIN dbo.PERSONNEL p ON P.EMPLOYEE_ID = DL.EMPLOYEE_ID 
				  JOIN dbo.EXM_ORGINFO CO ON co.org_id = P.ORG2_ID 
				  LEFT OUTER JOIN
						(
							SELECT	DISTINCT FI.OriginalImportDate
										  , FP.XID
										  , fp.second_id
							  FROM dbo.EXM_FDI_Personnel FP
									JOIN dbo.EXM_FDI_Import FI on FI.ImportId = FP.ImportId
							  WHERE FP.ImportStatus = ''Created'' 
						) CR ON CR.XID = DL.EMPLOYEE_ID
				  WHERE ID IN (SELECT ID FROM ' + @GT_NAME+ ' GROUP BY ID HAVING COUNT(*) > 1)
				  ORDER BY CO.ORG_NAME
							  , DL.ID
							  , DL.EMPLOYEE_ID
							  , DL.LAST_NAME
							  , DL.FIRST_NAME'
EXEC (@CMD)
