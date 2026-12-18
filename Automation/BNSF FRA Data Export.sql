DECLARE @Path				VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @PathAndFilename	VARCHAR(355)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
DROP TABLE #TMP_CDF_CURRENT;

SELECT	LINE_NEW
INTO #TMP_CDF_CURRENT
FROM dbo.EXMCDF_BNSF_FRA 
WHERE PERS_ORG2_ID = '102457'
	AND YEAR([H_TEST_DATE]) = 2019

IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
BEGIN
	SET @Path = '\\mercator\cdf\OutGoing\BNSF\TEST\'

	SET @FileName = (SELECT	DISTINCT 'ExamineticsData.BNSF_FRA_'
							+ REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(27), GETDATE(), 121), '-', ''), ':', ''), '.', ''), ' ', '_')
							+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
									WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
									WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
									ELSE '_Z' END 
							+ '.txt')

	SET @PathAndFilename = @Path + '\' + @Filename

	--=========================================================================================================================================================================
	-- Create temp table #DataToExport with header for exporting to file
	--=========================================================================================================================================================================
	IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
		DROP TABLE #DataToExport

		CREATE TABLE #DataToExport
		(
			Sort	INT IDENTITY
			, Line	VARCHAR(MAX)
		)

		INSERT INTO #DataToExport (Line)
			SELECT 'VENDOR,WO_No,CO_EMPLOYEE_ID,LAST_NAME,FIRST_NAME,LOCATION,TEST_DATE,FAR_TEST_LENSES,TEST_TYPE,UNKNOWN,RIGHT_EAR_AVG,LEFT_EAR_AVG,HEARING_RESULT'
				+ ',ACUITY_RIGHT,ACUITY_LEFT,ACUITY_BOTH,ACUITY_RESULT,CORRECTIVE_LENS,VF_RIGHT,VF_LEFT,VF_RESULT,COLOR_RESULT,COLOR,FARNS_FLAG,PROFICIENCY,EXCEPTION,RESOLVED'

			UNION ALL
			SELECT	LINE_NEW
			FROM #TMP_CDF_CURRENT

		--SELECT * FROM #DataToExport

	--=========================================================================================================================================================================
	-- Export file
	--=========================================================================================================================================================================
	-- Greg, for some reason, does not like my BCP method below

	-- DECLARE @sql VARCHAR(8000)
	-- SELECT @sql = 'bcp "SELECT Line FROM #DataToExport" queryout ' + @PathAndFilename + ' -c -t -T -S' + @@servername
	-- EXEC MASTER..xp_cmdshell @sql
	--=========================================================================================================================================================================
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
END