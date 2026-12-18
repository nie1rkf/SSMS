		DECLARE @Path				VARCHAR(100)
		DECLARE @Filename			VARCHAR(100)
		DECLARE @PathAndFilename	VARCHAR(355)

		SET @Path = '\\mercator\CDF\OutGoing\Google\PremiseHealth'

		SET @FileName = 'HEARING_' 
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
							+ '.csv'

		SET @PathAndFilename = @Path + '\' + @Filename


		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#DataToExport'))
		DROP TABLE #DataToExport;

		CREATE TABLE #DataToExport
		(
			Sort	INT IDENTITY
			, Line	VARCHAR(MAX)
		)

		INSERT INTO #DataToExport (Line)
			SELECT 'EXM_Employee_ID,CO_Employee_ID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,EMPLOYMENT_STATUS,GENDER,BIRTH_DATE,LOCATION,POSITION,DEPT,JOB,'
					+ 'TEST_DATE,TEST_TIME,TEST_FACILITY,TEST_TYPE,PROTECTION_USED,NOISE_EXPOSURE,UNPROTECTED_EXPOSURE,TEST_NOTES,'
					+ 'LEFT_500HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,RIGHT_500HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT,'
					+ 'LEFT_VOLUME,LEFT_PEAK_PRESSURE,LEFT_ME_PRESSURE,LEFT_TYMP_TYPE,LEFT_OSCOPE,RIGHT_VOLUME,RIGHT_PEAK_PRESSURE,RIGHT_ME_PRESSURE,RIGHT_TYMP_TYPE,RIGHT_OSCOPE,'
					+ 'SRT,SDISC,SDB,AUDMAKE,AUDMODEL,AUDSN,CAHOC,AUDCALDATE,TESTER,Cert,Right_Impairment,Right_Baseline_Eligible,Left_Impairment,Left_Baseline_Eligible,'
					+ 'Left_10dB_Baseline,Left_25dB_Baseline,Right_10dB_Baseline,Right_25dB_Baseline,Profile_State,'
					+ 'Questionnaire_id,A0100,A0200,A0300,A0400,A0500,A0600,A0700,A0800,A0900,A1000,A1100,A1200,A1300,A1400,A1500,A1600'

			UNION ALL
			SELECT	COALESCE(T.EXM_Employee_ID, '') + ','
					+ COALESCE(T.CO_Employee_ID, '') + ','
					+ COALESCE(T.LAST_NAME, '') + ','
					+ COALESCE(T.FIRST_NAME, '') + ','
					+ COALESCE(T.MIDDLE_NAME, '') + ','
					+ COALESCE(T.EMPLOYMENT_STATUS, '') + ','
					+ COALESCE(T.GENDER, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.BIRTH_DATE), 101), '') + ','
					+ COALESCE(PO9.ClientCode, '') + ','
					+ COALESCE(T.POSITION, '') + ','
					+ COALESCE(T.DEPT, '') + ','
					+ COALESCE(T.JOB, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.RECORD_DATE), 101), '') + ','
					+ COALESCE(T.TEST_TIME, '') + ','
					+ COALESCE(TO9.ClientCode, '') + ','
					+ COALESCE(CASE T.TEST_TYPE WHEN 'V' THEN 'T' WHEN 'O' THEN 'A'	ELSE T.TEST_TYPE END, '') + ','
					+ COALESCE(T.PROTECTION_USED, '') + ','
					+ COALESCE(T.NOISE_EXPOSURE, '') + ','
					+ COALESCE(T.UNPROTECTED_EXPOSURE, '') + ','
					+ COALESCE(T.TEST_NOTES, '') + ','
					+ COALESCE(T.LEFT_500HZ, '') + ','
					+ COALESCE(T.LEFT_1KHZ, '') + ','
					+ COALESCE(T.LEFT_2KHZ, '') + ','
					+ COALESCE(T.LEFT_3KHZ, '') + ','
					+ COALESCE(T.LEFT_4KHZ, '') + ','
					+ COALESCE(T.LEFT_6KHZ, '') + ','
					+ COALESCE(T.LEFT_8KHZ, '') + ','
					+ COALESCE(T.RIGHT_500HZ, '') + ','
					+ COALESCE(T.RIGHT_1KHZ, '') + ','
					+ COALESCE(T.RIGHT_2KHZ, '') + ','
					+ COALESCE(T.RIGHT_3KHZ, '') + ','
					+ COALESCE(T.RIGHT_4KHZ, '') + ','
					+ COALESCE(T.RIGHT_6KHZ, '') + ','
					+ COALESCE(T.RIGHT_8KHZ, '') + ','
					+ COALESCE(T.RIGHT_1KHZRT, '') + ','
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
					+ COALESCE(T.CAHOC, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.AUDCALDATE), 101), '') + ','
					+ COALESCE(T.TESTER, '') + ','
					+ COALESCE(T.[Cert], '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), T.Right_Impairment), '') + ','
					+ COALESCE(T.Right_Baseline_Eligible, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), T.Left_Impairment), '') + ','
					+ COALESCE(T.Left_Baseline_Eligible, '') + ','
					+ COALESCE(T.Left_10dB_Baseline, '') + ','
					+ COALESCE(T.Left_25dB_Baseline, '') + ','
					+ COALESCE(T.Right_10dB_Baseline, '') + ','
					+ COALESCE(T.Right_25dB_Baseline, '') + ',' 
					+ COALESCE(T.Profile_State, '') + ','
					+ COALESCE(T.Questionnaire_id, '') + ','
					+ COALESCE(CASE T.A0100
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0200
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0300
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0400
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0500
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0600
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0700
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0800
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A0900
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A1000
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A1100
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A1200
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A1300
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A1400
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A1500
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') + ','
					+ COALESCE(CASE T.A1600
								WHEN 'Y' THEN 'y'
								WHEN 'N' THEN 'n'
								WHEN 'U' THEN '.' END, '') AS LINE
			FROM dbo.EXMCDF_Generic_Audio T 
				INNER JOIN dbo.EXM_ORGINFO PO9 ON PO9.ORG_ID = T.PERS_ORG9_ID	-- Google wants to have the Client Code as their Personnel Facility in the feed
				INNER JOIN dbo.EXM_ORGINFO TO9 ON TO9.ORG_ID = T.TEST_ORG9_ID	-- Google wants to have the Client Code as their Test Facility in the feed
			WHERE T.WO_NO = '456748'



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