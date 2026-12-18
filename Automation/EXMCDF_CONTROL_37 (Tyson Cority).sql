USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_37_30Days]    Script Date: 12/9/2026 10:42:01 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	12/12/2025
-- Description:	Stored procedure to process Tyson AUDIO Test Records for the past 30 Days
-- ======================================================================================================================
--CREATE PROC  [dbo].[EXMCDF_CONTROL_37_30Days]  
--AS
--BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 37
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(250)
	DECLARE	@ORG2_ID			VARCHAR(12)	; SET @ORG2_ID = (SELECT Client_Org2 FROM dbo.EXMCDF_Control WHERE ID = @ControlID)
	
	IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
	BEGIN
		SELECT	@DestinationID = Destination_ID
				, @Format_ID = Format_ID
		FROM dbo.EXMCDF_Control
		WHERE ID = @ControlID

		--=========================================================================================================================================================================
		-- Create #TMP_CDF_CURRENT table of all records to be exported
		--=========================================================================================================================================================================
		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT	X.*
				, COALESCE(CONVERT(VARCHAR(1000), TEST_ID), '') + '|'
					+ COALESCE(EXM_Employee_ID, '') + '|'
					+ COALESCE(PERS_ORG2_ID, '') + '|'
					+ COALESCE(PERS_ORG9_ID, '') + '|'
					+ COALESCE(TEST_ORG2_ID, '') + '|'
					+ COALESCE(TEST_ORG9_ID, '') + '|'
					+ COALESCE(LOCATION_CODE, '') + '|'
					+ COALESCE(CONVERT(VARCHAR(10), RECORD_DATE, 112), '') + '|'
					+ COALESCE(CONVERT(VARCHAR(5), RECORD_TIME, 114), '') + '|'
					+ COALESCE(WO_NO, '') + '|'
					+ COALESCE(BATCH_ID, '') + '|'
					+ COALESCE(SOURCE_TYPE, '') + '|'
					+ COALESCE(CO_Employee_ID, '') + '|'
					+ COALESCE(LAST_NAME, '') + '|'
					+ COALESCE(FIRST_NAME, '') + '|'
					+ COALESCE(MIDDLE_NAME, '') + '|'
					+ COALESCE(EMPLOYMENT_STATUS, '') + '|'
					+ COALESCE(GENDER, '') + '|'
					+ COALESCE(BIRTH_DATE, '') + '|' 
					+ COALESCE(FACILITY, '') + '|'
					+ COALESCE(POSITION, '') + '|'
					+ COALESCE(DEPT, '') + '|'
					+ COALESCE(JOB, '') + '|'
					+ COALESCE(TEST_DATE, '') + '|' 
					+ COALESCE(TEST_TIME, '') + '|' 
					+ COALESCE(TEST_FACILITY, '') + '|'
					+ COALESCE(TEST_TYPE, '') + '|' 
					+ COALESCE(PROTECTION_USED, '') + '|'
					+ COALESCE(NOISE_EXPOSURE, '') + '|'
					+ COALESCE(UNPROTECTED_EXPOSURE, '') + '|' 
					+ COALESCE(TEST_NOTES, '') + '|'
					+ COALESCE(LEFT_250HZ, '') + '|'
					+ COALESCE(LEFT_500HZ, '') + '|'
					+ COALESCE(LEFT_750HZ, '') + '|'
					+ COALESCE(LEFT_1KHZ, '') + '|'
					+ COALESCE(LEFT_2KHZ, '') + '|'
					+ COALESCE(LEFT_3KHZ, '') + '|'
					+ COALESCE(LEFT_4KHZ, '') + '|'
					+ COALESCE(LEFT_6KHZ, '') + '|'
					+ COALESCE(LEFT_8KHZ, '') + '|'
					+ COALESCE(LEFT_1KHZRT, '') + '|'
					+ COALESCE(RIGHT_250HZ, '') + '|'
					+ COALESCE(RIGHT_500HZ, '') + '|'
					+ COALESCE(RIGHT_750HZ, '') + '|'
					+ COALESCE(RIGHT_1KHZ, '') + '|'
					+ COALESCE(RIGHT_2KHZ, '') + '|'
					+ COALESCE(RIGHT_3KHZ, '') + '|'
					+ COALESCE(RIGHT_4KHZ, '') + '|'
					+ COALESCE(RIGHT_6KHZ, '') + '|'
					+ COALESCE(RIGHT_8KHZ, '') + '|'
					+ COALESCE(RIGHT_1KHZRT, '') + '|'
					+ COALESCE(LEFT_VOLUME, '') + '|'
					+ COALESCE(LEFT_PEAK_PRESSURE, '') + '|'
					+ COALESCE(LEFT_ME_PRESSURE, '') + '|'
					+ COALESCE(LEFT_TYMP_TYPE, '') + '|'
					+ COALESCE(LEFT_OSCOPE, '') + '|'
					+ COALESCE(RIGHT_VOLUME, '') + '|'
					+ COALESCE(RIGHT_PEAK_PRESSURE, '') + '|'
					+ COALESCE(RIGHT_ME_PRESSURE, '') + '|'
					+ COALESCE(RIGHT_TYMP_TYPE, '') + '|'
					+ COALESCE(RIGHT_OSCOPE, '') + '|'
					+ COALESCE(SRT, '') + '|'
					+ COALESCE(SDISC, '') + '|'
					+ COALESCE(SDB, '') + '|'
					+ COALESCE(AUDMAKE, '') + '|'
					+ COALESCE(AUDMODEL, '') + '|'
					+ COALESCE(AUDSN, '') + '|'
					+ COALESCE(CAHOC, '') + '|'
					+ COALESCE(AUDCALDATE, '') + '|'
					+ COALESCE(TESTER, '') + '|'
					+ COALESCE(Cert, '') + '|'
					+ COALESCE(CONVERT(VARCHAR(10), Right_Impairment), '') + '|'
					+ COALESCE(Right_Baseline_Eligible, '') + '|'
					+ COALESCE(CONVERT(VARCHAR(10), Left_Impairment), '') + '|'
					+ COALESCE(Left_Baseline_Eligible, '') + '|'
					+ COALESCE(Left_10dB_Baseline, '') + '|'
					+ COALESCE(Left_25dB_Baseline, '') + '|'
					+ COALESCE(Right_10dB_Baseline, '') + '|'
					+ COALESCE(Right_25dB_Baseline, '') + '|'
					+ COALESCE(Profile_State, '') + '|'
					+ COALESCE(Questionnaire_id, '') + '|'
					+ COALESCE(A0100, '') + '|'
					+ COALESCE(A0200, '') + '|'
					+ COALESCE(A0250, '') + '|'
					+ COALESCE(A0300, '') + '|'
					+ COALESCE(A0400, '') + '|'
					+ COALESCE(A0500, '') + '|'
					+ COALESCE(A0600, '') + '|'
					+ COALESCE(A0700, '') + '|'
					+ COALESCE(A0800, '') + '|'
					+ COALESCE(A0900, '') + '|'
					+ COALESCE(A1000, '') + '|'
					+ COALESCE(A1100, '') + '|'
					+ COALESCE(A1200, '') + '|'
					+ COALESCE(A1300, '') + '|'
					+ COALESCE(A1400, '') + '|'
					+ COALESCE(A1500, '') + '|'
					+ COALESCE(A1600, '') + '|'
					+ COALESCE(D0100, '') + '|'
					+ COALESCE(D0200, '') + '|'
					+ COALESCE(D0300, '') + '|'
					+ COALESCE(D0400, '') + '|'
					+ COALESCE(D0500, '') + '|'
					+ COALESCE(D0600, '') + '|'
					+ COALESCE(D0700, '') + '|'
					+ COALESCE(D5200, '') + '|'
					+ COALESCE(D5300, '') + '|'
					+ COALESCE(D6000, '') AS LINE
		INTO #TMP_CDF_CURRENT
		FROM	  
		(
			SELECT	T.TEST_ID 
					, T.EXM_Employee_ID 
					, T.PERS_ORG2_ID 
					, T.PERS_ORG9_ID 
					, T.TEST_ORG2_ID 
					, T.TEST_ORG9_ID 
					, O.ClientCode AS LOCATION_CODE
					, T.RECORD_DATE 
					, T.RECORD_TIME 
					, T.WO_NO 
					, T.BATCH_ID 
					, T.SOURCE_TYPE 
					, T.CO_Employee_ID 
					, T.LAST_NAME 
					, T.FIRST_NAME 
					, T.MIDDLE_NAME 
					, T.EMPLOYMENT_STATUS 
					, T.GENDER 
					, T.BIRTH_DATE 
					, T.FACILITY 
					, T.POSITION 
					, T.DEPT 
					, T.JOB 
					, T.TEST_DATE 
					, T.TEST_TIME 
					, T.TEST_FACILITY 
					, T.TEST_TYPE 
					, T.PROTECTION_USED 
					, T.NOISE_EXPOSURE 
					, T.UNPROTECTED_EXPOSURE 
					, T.TEST_NOTES 
					, T.LEFT_250HZ 
					, T.LEFT_500HZ 
					, T.LEFT_750HZ 
					, T.LEFT_1KHZ 
					, T.LEFT_2KHZ 
					, T.LEFT_3KHZ 
					, T.LEFT_4KHZ 
					, T.LEFT_6KHZ 
					, T.LEFT_8KHZ 
					, T.LEFT_1KHZRT 
					, T.RIGHT_250HZ 
					, T.RIGHT_500HZ 
					, T.RIGHT_750HZ 
					, T.RIGHT_1KHZ 
					, T.RIGHT_2KHZ 
					, T.RIGHT_3KHZ 
					, T.RIGHT_4KHZ 
					, T.RIGHT_6KHZ 
					, T.RIGHT_8KHZ 
					, T.RIGHT_1KHZRT 
					, T.LEFT_VOLUME 
					, T.LEFT_PEAK_PRESSURE 
					, T.LEFT_ME_PRESSURE 
					, T.LEFT_TYMP_TYPE 
					, T.LEFT_OSCOPE 
					, T.RIGHT_VOLUME 
					, T.RIGHT_PEAK_PRESSURE 
					, T.RIGHT_ME_PRESSURE 
					, T.RIGHT_TYMP_TYPE 
					, T.RIGHT_OSCOPE 
					, T.SRT 
					, T.SDISC 
					, T.SDB 
					, T.AUDMAKE 
					, T.AUDMODEL 
					, T.AUDSN 
					, REPLACE(T.CAHOC, '|', ' ') AS CAHOC
					, T.AUDCALDATE 
					, REPLACE(T.TESTER , '|', ' ') AS TESTER
					, REPLACE(T.Cert, '|', ' ') AS Cert
					, T.Right_Impairment 
					, T.Right_Baseline_Eligible 
					, T.Left_Impairment 
					, T.Left_Baseline_Eligible 
					, T.Left_10dB_Baseline 
					, T.Left_25dB_Baseline 
					, T.Right_10dB_Baseline 
					, T.Right_25dB_Baseline 
					, T.Profile_State 
					, T.Questionnaire_id 
					, T.A0100 
					, T.A0200 
					, T.A0250 
					, T.A0300 
					, T.A0400 
					, T.A0500 
					, T.A0600 
					, T.A0700 
					, T.A0800 
					, T.A0900 
					, T.A1000 
					, T.A1100 
					, T.A1200 
					, T.A1300 
					, T.A1400 
					, T.A1500 
					, T.A1600 
					, T.D0100 
					, T.D0200 
					, T.D0300 
					, T.D0400 
					, T.D0500 
					, T.D0600 
					, T.D0700 
					, T.D5200 
					, T.D5300 
					, T.D6000 
			FROM dbo.EXMCDF_Generic_Audio T 
					INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.PERS_ORG9_ID
			WHERE T.PERS_ORG2_ID = @ORG2_ID
				AND T.TEST_DATE BETWEEN DATEADD(DAY, -35, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND DATEADD(DAY, -5, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		) X
		--select * from #TMP_CDF_CURRENT

		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
			SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)

			SET @FileName = (SELECT	DISTINCT 'Examinetics_Audio_Last30Days_'
									+ REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(27), GETDATE(), 121), '-', ''), ':', ''), '.', ''), ' ', '_')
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
					SELECT	'TEST_ID|EXM_Employee_ID|PERS_ORG2_ID|PERS_ORG9_ID|TEST_ORG2_ID|TEST_ORG9_ID|LOCATION_CODE|RECORD_DATE|RECORD_TIME|WO_NO|BATCH_ID|SOURCE_TYPE'
							+ '|CO_Employee_ID|LAST_NAME|FIRST_NAME|MIDDLE_NAME|EMPLOYMENT_STATUS|GENDER|BIRTH_DATE|FACILITY|POSITION|DEPT|JOB|TEST_DATE|TEST_TIME'
							+ '|TEST_FACILITY|TEST_TYPE|PROTECTION_USED|NOISE_EXPOSURE|UNPROTECTED_EXPOSURE|TEST_NOTES'
							+ '|LEFT_250HZ|LEFT_500HZ|LEFT_750HZ|LEFT_1KHZ|LEFT_2KHZ|LEFT_3KHZ|LEFT_4KHZ|LEFT_6KHZ|LEFT_8KHZ|LEFT_1KHZRT'
							+ '|RIGHT_250HZ|RIGHT_500HZ|RIGHT_750HZ|RIGHT_1KHZ|RIGHT_2KHZ|RIGHT_3KHZ|RIGHT_4KHZ|RIGHT_6KHZ|RIGHT_8KHZ|RIGHT_1KHZRT'
							+ '|LEFT_VOLUME|LEFT_PEAK_PRESSURE|LEFT_ME_PRESSURE|LEFT_TYMP_TYPE|LEFT_OSCOPE|RIGHT_VOLUME|RIGHT_PEAK_PRESSURE|RIGHT_ME_PRESSURE'
							+ '|RIGHT_TYMP_TYPE|RIGHT_OSCOPE|SRT|SDISC|SDB|AUDMAKE|AUDMODEL|AUDSN|CAHOC|AUDCALDATE|TESTER|Cert|Right_Impairment|Right_Baseline_Eligible'
							+ '|Left_Impairment|Left_Baseline_Eligible|Left_10dB_Baseline|Left_25dB_Baseline|Right_10dB_Baseline|Right_25dB_Baseline|Profile_State'
							+ '|Questionnaire_id|A0100|A0200|A0250|A0300|A0400|A0500|A0600|A0700|A0800|A0900|A1000|A1100|A1200|A1300|A1400|A1500|A1600'
							+ '|D0100|D0200|D0300|D0400|D0500|D0600|D0700|D5200|D5300|D6000'
					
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
				--Parameters are object.OpenTextFile(filename , iomode , create ,format   )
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
	END
--END
--GO


