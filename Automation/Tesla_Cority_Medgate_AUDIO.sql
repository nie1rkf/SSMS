			IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
				DROP TABLE #TMP_CDF_CURRENT

SELECT	EXM_Employee_ID
		, COALESCE(T.CO_Employee_ID, '') + ','
			+ COALESCE(T.LAST_NAME, '') + ','
			+ COALESCE(T.FIRST_NAME, '') + ','
			+ COALESCE(T.MIDDLE_NAME, '') + ','
			+ COALESCE(T.EMPLOYMENT_STATUS, '') + ','
			+ COALESCE(T.GENDER, '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.BIRTH_DATE), 101), '') + ','
			+ COALESCE(REPLACE(T.FACILITY, ',', ''), '') + ','
			+ COALESCE(T.POSITION, '') + ','
			+ COALESCE(T.DEPT, '') + ','
			+ COALESCE(T.JOB, '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.RECORD_DATE), 101), '') + ','
			+ COALESCE(T.TEST_TIME, '') + ','
			+ COALESCE(T.TEST_TYPE, '') + ','
			+ COALESCE(T.PROTECTION_USED, '') + ','
			+ COALESCE(T.NOISE_EXPOSURE, '') + ','
			+ '' + ','	-- TEST_NOTES
			+ COALESCE(CASE WHEN T.LEFT_500HZ	= 92 THEN 'NT' WHEN T.LEFT_500HZ	= 99 THEN 'NR' ELSE T.LEFT_500HZ	END, '') + ','
			+ COALESCE(CASE WHEN T.LEFT_1KHZ	= 92 THEN 'NT' WHEN T.LEFT_1KHZ		= 99 THEN 'NR' ELSE T.LEFT_1KHZ		END, '') + ','
			+ COALESCE(CASE WHEN T.LEFT_2KHZ	= 92 THEN 'NT' WHEN T.LEFT_2KHZ		= 99 THEN 'NR' ELSE T.LEFT_2KHZ		END, '') + ','
			+ COALESCE(CASE WHEN T.LEFT_3KHZ	= 92 THEN 'NT' WHEN T.LEFT_3KHZ		= 99 THEN 'NR' ELSE T.LEFT_3KHZ		END, '') + ','
			+ COALESCE(CASE WHEN T.LEFT_4KHZ	= 92 THEN 'NT' WHEN T.LEFT_4KHZ		= 99 THEN 'NR' ELSE T.LEFT_4KHZ		END, '') + ','
			+ COALESCE(CASE WHEN T.LEFT_6KHZ	= 92 THEN 'NT' WHEN T.LEFT_6KHZ		= 99 THEN 'NR' ELSE T.LEFT_6KHZ		END, '') + ','
			+ COALESCE(CASE WHEN T.LEFT_8KHZ	= 92 THEN 'NT' WHEN T.LEFT_8KHZ		= 99 THEN 'NR' ELSE T.LEFT_8KHZ		END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_500HZ	= 92 THEN 'NT' WHEN T.RIGHT_500HZ	= 99 THEN 'NR' ELSE T.RIGHT_500HZ	END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_1KHZ	= 92 THEN 'NT' WHEN T.RIGHT_1KHZ	= 99 THEN 'NR' ELSE T.RIGHT_1KHZ	END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_2KHZ	= 92 THEN 'NT' WHEN T.RIGHT_2KHZ	= 99 THEN 'NR' ELSE T.RIGHT_2KHZ	END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_3KHZ	= 92 THEN 'NT' WHEN T.RIGHT_3KHZ	= 99 THEN 'NR' ELSE T.RIGHT_3KHZ	END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_4KHZ	= 92 THEN 'NT' WHEN T.RIGHT_4KHZ	= 99 THEN 'NR' ELSE T.RIGHT_4KHZ	END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_6KHZ	= 92 THEN 'NT' WHEN T.RIGHT_6KHZ	= 99 THEN 'NR' ELSE T.RIGHT_6KHZ	END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_8KHZ	= 92 THEN 'NT' WHEN T.RIGHT_8KHZ	= 99 THEN 'NR' ELSE T.RIGHT_8KHZ	END, '') + ','
			+ COALESCE(CASE WHEN T.RIGHT_1KHZRT	= 92 THEN 'NT' WHEN T.RIGHT_1KHZRT	= 99 THEN 'NR' ELSE T.RIGHT_1KHZRT	END, '') + ','
			+ COALESCE(T.LEFT_VOLUME, '') + ','
			+ COALESCE(T.LEFT_PEAK_PRESSURE, '') + ','
			+ COALESCE(T.LEFT_ME_PRESSURE, '') + ','
			+ COALESCE(T.LEFT_TYMP_TYPE, '') + ','
			+ COALESCE(T.LEFT_OSCOPE, '') + ','
			+ COALESCE(T.RIGHT_VOLUME, '') + ','
			+ COALESCE(T.RIGHT_PEAK_PRESSURE, '') + ','
			+ COALESCE(T.RIGHT_ME_PRESSURE, '') + ','
			+ COALESCE(T.RIGHT_TYMP_TYPE, '') + ','
			+ COALESCE(T.RIGHT_OSCOPE, '') + ','
			+ COALESCE(T.SRT, '') + ','
			+ COALESCE(T.SDISC, '') + ','
			+ COALESCE(T.SDB, '') + ','
			+ COALESCE(T.AUDMAKE, '') + ','
			+ COALESCE(T.AUDMODEL, '') + ','
			+ COALESCE(T.AUDSN, '') + ','
			+ COALESCE(REPLACE(T.CAHOC, ',', ''), '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, NULLIF(T.AUDCALDATE, '')), 101), '') + ','
			+ COALESCE(T.Left_10dB_Baseline, '') + ','
			+ COALESCE(T.Left_25dB_Baseline, '') + ','
			+ COALESCE(T.Right_10dB_Baseline, '') + ','
			+ COALESCE(T.Right_25dB_Baseline, '') + ',' 
			+ COALESCE(T.Profile_State, '') + ',' 
			+ COALESCE(T.Questionnaire_id, '') + ','
			+ COALESCE(T.A0100, '') + ','
			+ COALESCE(T.A0200, '') + ','
			+ COALESCE(T.A0250, '') + ','
			+ COALESCE(T.A0300, '') + ','
			+ COALESCE(T.A0400, '') + ','
			+ COALESCE(T.A0500, '') + ','
			+ COALESCE(T.A0600, '') + ','
			+ COALESCE(T.A0700, '') + ','
			+ COALESCE(T.A0800, '') + ','
			+ COALESCE(T.A0900, '') + ','
			+ COALESCE(T.A1000, '') + ','
			+ COALESCE(T.A1100, '') + ','
			+ COALESCE(T.A1200, '') + ','
			+ COALESCE(T.A1300, '') + ','
			+ COALESCE(T.A1400, '') + ','
			+ COALESCE(T.A1500, '') + ','
			+ COALESCE(T.A1600, '')	AS LINE
INTO #TMP_CDF_CURRENT
FROM dbo.EXMCDF_Generic_Audio T
WHERE PERS_ORG2_ID = '111875'
	AND PERS_ORG9_ID = '280305'

-- Create @Path + '\' + @FileName = @PathAndFilename
DECLARE @Path				VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @PathAndFilename	VARCHAR(355)
--=========================================================================================================================================================================
	SET @Path = '\\mercator\CDF\OutGoing\Tesla\Medgate'

	SET @FileName = (	SELECT	DISTINCT 'HEARING_' 
								+ convert(varchar(4), DATEPART(YEAR, GETDATE()))
									+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
									+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
									+ '_'
									+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
									+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
									+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
									+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' and db_name() = 'DataPipe_Prod' THEN '_A'
											WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' and db_name() = 'DataPipe_Prod' THEN '_T'
											WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' and db_name() = 'DataPipe_Prod' THEN '_D'
											ELSE '_Z' END
									+ '.csv')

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
	SELECT 'CO_Employee_ID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,EMPLOYMENT_STATUS,GENDER,BIRTH_DATE,LOCATION,POSITION,DEPT,JOB'
			+ ',TEST_DATE,TEST_TIME,TEST_TYPE,PROTECTION_USED,NOISE_EXPOSURE,TEST_NOTES'
			+ ',LEFT_500HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,RIGHT_500HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT'
			+ ',LEFT_VOLUME,LEFT_PEAK_PRESSURE,LEFT_ME_PRESSURE,LEFT_TYMP_TYPE,LEFT_OSCOPE,RIGHT_VOLUME,RIGHT_PEAK_PRESSURE,RIGHT_ME_PRESSURE,RIGHT_TYMP_TYPE,RIGHT_OSCOPE'
			+ ',SRT,SDISC,SDB,AUDMAKE,AUDMODEL,AUDSN,CAHOC,AUDCALDATE'
			+ ',Left_10dB_Baseline,Left_25dB_Baseline,Right_10dB_Baseline,Right_25dB_Baseline,Profile_State'
			+ ',Questionnaire_id,A0100,A0200,A0250,A0300,A0400,A0500,A0600,A0700,A0800,A0900,A1000,A1100,A1200,A1300,A1400,A1500,A1600'
UNION ALL
SELECT	LINE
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