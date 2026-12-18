USE [DataPipe_PROD]
GO

/*
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	5/21/2019
-- Description:	Stored procedure to process WestRock AUDIO Test Records and send to them
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_3] 
AS
BEGIN
*/
	DECLARE @ControlID			INT			; SET @ControlID = 3
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)

	IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
		BEGIN
			SELECT	@DestinationID = Destination_ID
					, @Format_ID = Format_ID
			FROM dbo.EXMCDF_Control
			WHERE ID = @ControlID

			--=========================================================================================================================================================================
			-- Insert starting record into dbo.EXMCDF_Execute_Log
			--=========================================================================================================================================================================
/*
			INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime)
				VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime)
			SET @Execute_Log_ID = @@IDENTITY		
*/
			--=========================================================================================================================================================================
			-- Create #TMP_CDF_CURRENT table of all records to be exported
			--=========================================================================================================================================================================
			IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))

			SELECT	S.Record_Execute_Status LS
					, S.START_RECORD_ID
					, S.Record_Date
					, S.Record_Time
					, S.ItemReference
					, S.ORG2_id
					, S.org9_id
					, S.Record_Type_ID
					, S.ActionID
					, S.Log_DateTime
					, S.Log_UserName
					, S.isPersDeleted
					, S.isSuperseded
					, S.isLastStartRecord
					, T.EXM_Employee_ID
					, T.LAST_NAME
					, T.FIRST_NAME
					, COALESCE(TEST_ID, '') + ','
						+ COALESCE(CASE	WHEN S.ActionID = 1 then 'NEW'  -- NEW
									WHEN s.ActionID = 2 then 'MOD'	-- MODIFIED
									WHEN s.ActionID = 3 then 'DEL'  -- DELETED 
									ELSE 'UNKNOWN' END, '') + ','
						+ COALESCE(T.EXM_Employee_ID, '') + ','
						+ COALESCE(T.MWV_Employee_ID, '') + ','
						+ COALESCE(T.LAST_NAME, '') + ','
						+ COALESCE(T.FIRST_NAME, '') + ','
						+ COALESCE(T.MIDDLE_NAME, '') + ','
						+ COALESCE(T.EMPLOYMENT_STATUS, '') + ','
						+ COALESCE(T.GENDER, '') + ','
						+ COALESCE(T.BIRTH_DATE, '') + ','
						+ COALESCE(T.COMPANY, '') + ','
						+ COALESCE(T.FACILITY, '') + ','
						+ COALESCE(T.POSITION, '') + ','
						+ COALESCE(T.DEPT, '') + ','
						+ COALESCE(T.JOB, '') + ','
						+ COALESCE(T.TEST_DATE, '') + ','
						+ COALESCE(T.TEST_TIME, '') + ','
						+ COALESCE(T.TEST_FACILITY, '') + ','
						+ COALESCE(T.TEST_TYPE, '') + ','
						+ COALESCE(T.PROTECTION_USED, '') + ','
						+ COALESCE(T.NOISE_EXPOSURE, '') + ','
						+ COALESCE(T.TEST_NOTES, '') + ','
						+ COALESCE(T.LEFT_250HZ, '') + ','
						+ COALESCE(T.LEFT_500HZ, '') + ','
						+ COALESCE(T.LEFT_750HZ, '') + ','
						+ COALESCE(T.LEFT_1KHZ, '') + ','
						+ COALESCE(T.LEFT_2KHZ, '') + ','
						+ COALESCE(T.LEFT_3KHZ, '') + ','
						+ COALESCE(T.LEFT_4KHZ, '') + ','
						+ COALESCE(T.LEFT_6KHZ, '') + ','
						+ COALESCE(T.LEFT_8KHZ, '') + ','
						+ COALESCE(T.LEFT_1KHZRT, '') + ','
						+ COALESCE(T.RIGHT_250HZ, '') + ','
						+ COALESCE(T.RIGHT_500HZ, '') + ','
						+ COALESCE(T.RIGHT_750HZ, '') + ','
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
						+ COALESCE(T.AUDCALDATE, '') + ','
						+ COALESCE(T.Left_10dB_Baseline, '') + ','
						+ COALESCE(T.Left_25dB_Baseline, '') + ','
						+ COALESCE(T.Right_10dB_Baseline, '') + ','
						+ COALESCE(T.Right_25dB_Baseline, '') + ','
						+ COALESCE(T.Profile_State, '') + ','
						+ COALESCE(T.Questionnaire_id, '') + ','
						+ COALESCE(T.A0100, '') + ','
						+ COALESCE(T.A0200, '') + ','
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
						+ COALESCE(T.A1600, '') + ','
						+ COALESCE(REVIEWCOMMENTS, '') AS LINE
			INTO #TMP_CDF_CURRENT
			FROM dbo.EXMCDF_START_STATUS S
				INNER JOIN dbo.EXMCDF_Meadwestvaco_Audio_V2 T ON T.EXM_EMPLOYEE_ID = S.EMPLOYEE_ID 
															AND T.RECORD_DATE = S.Record_Date 
															AND T.RECORD_TIME = S.Record_Time 
--															AND COALESCE(T.MWV_Employee_ID, '') <> ''
			WHERE S.CDF_ID = @ControlID
				AND S.isLiveStartRecord = 1
				AND S.isLastRecordLogForStart = 1
				AND S.isDelayExpired = 1
				AND S.isPersDeleted = 0
/*
			--=========================================================================================================================================================================
			-- Update RECORD_COUNT record in dbo.EXMCDF_Execute_Log table
			--=========================================================================================================================================================================
			UPDATE dbo.EXMCDF_Execute_Log
			SET RECORD_COUNT = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT)
			WHERE ID = @Execute_Log_ID 
*/
			--=========================================================================================================================================================================
			-- Create @Path + '\' + @FileName = @PathAndFilename
			--=========================================================================================================================================================================
			IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
			BEGIN
				SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)

				SET @FileName = (SELECT	DISTINCT 'MWV_AUDIO_'
										+ REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(27), GETDATE(), 121), '-', ''), ':', ''), '.', ''), ' ', '_')
										+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
												WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
												WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
												ELSE '_Z' END 
										+ '.CSV')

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
						SELECT 'TEST_ID,ACTION,EXM_Employee_ID,MWV_Employee_ID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,EMPLOYMENT_STATUS,GENDER,BIRTH_DATE,COMPANY,FACILITY,POSITION,DEPT,JOB'
								+ ',TEST_DATE,TEST_TIME,TEST_FACILITY,TEST_TYPE,PROTECTION_USED,NOISE_EXPOSURE,TEST_NOTES'
								+ ',LEFT_250HZ,LEFT_500HZ,LEFT_750HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,LEFT_1KHZRT'
								+ ',RIGHT_250HZ,RIGHT_500HZ,RIGHT_750HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT'
								+ ',LEFT_VOLUME,LEFT_PEAK_PRESSURE,LEFT_ME_PRESSURE,LEFT_TYMP_TYPE,LEFT_OSCOPE,RIGHT_VOLUME,RIGHT_PEAK_PRESSURE,RIGHT_ME_PRESSURE,RIGHT_TYMP_TYPE,RIGHT_OSCOPE'
								+ ',SRT,SDISC,SDB,AUDMAKE,AUDMODEL,AUDSN,CAHOC,AUDCALDATE,Left_10dB_Baseline,Left_25dB_Baseline,Right_10dB_Baseline,Right_25dB_Baseline,Profile_State'
								+ ',Questionnaire_id,A0100,A0200,A0300,A0400,A0500,A0600,A0700,A0800,A0900,A1000,A1100,A1200,A1300,A1400,A1500,A1600,REVIEWCOMMENTS'

						UNION ALL
						SELECT	LINE
						FROM #TMP_CDF_CURRENT
						WHERE COALESCE(T.MWV_Employee_ID, '') <> ''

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
/*
				--=========================================================================================================================================================================
				-- Insert records into dbo.EXMCDF_Record_Log table
				--=========================================================================================================================================================================
					INSERT INTO dbo.EXMCDF_Record_Log (Execute_Log_ID, Record_id, Record_Execute_Status, FileName) 
						SELECT	@Execute_Log_ID
								, START_RECORD_ID AS Record_id
								, CASE	WHEN isPersDeleted = 1 
											AND isSuperseded <> 1
											AND isLastStartRecord = 1               -- LAST ACTION for Respfit Batch or clearance. 
										THEN 0 ELSE 
											CASE WHEN isPersDeleted <> 1	THEN 1 ELSE 0 END	-- Personnel Record is Missing
											+ CASE WHEN ActionID = 3		THEN 2 ELSE 0 END	-- Test Record was deleted
											+ CASE WHEN ActionID <> 3		THEN 4 ELSE 0 END	-- Second_ID is not populated or is a duplicate, keep trying
											+ CASE WHEN isSuperseded = 1	THEN 8 ELSE 0 END 	-- Superseded record...
											+ CASE WHEN isSuperseded <> 1 AND ActionID <> 3	THEN 16 ELSE 0 END	-- Missing Batch_id...
										END AS 'Record_Execute_Status'

									, CASE WHEN isLastStartRecord = 1 THEN @PathAndFilename ELSE 
										CASE WHEN isSuperseded = 1		THEN '[Superseded Record] '			ELSE '' END 
										+ CASE WHEN isPersDeleted <> 1	THEN '[Personnel Record Deleted] '  ELSE '' END 
										+ CASE WHEN ActionID = 3		THEN '[Test Record Deleted] '		ELSE '' END
										+ CASE WHEN ActionID <> 3		THEN '[Second_ID Error] '			ELSE '' END + 
										+ CASE WHEN isSuperseded <> 1 and ActionID <> 3 	THEN '[Batch_ID Error] '			ELSE '' END END AS 'FileName'
						FROM #TMP_CDF_CURRENT
						WHERE COALESCE(T.MWV_Employee_ID, '') <> ''
*/
				--=========================================================================================================================================================================
				-- Create email to send to Client that there is a file for them to retreive
				--=========================================================================================================================================================================
					DECLARE @Output_Name VARCHAR(50)
					SET @Output_Name = 'WestRock_AUDIO_Test_Export'

					DECLARE @EmailSubject		VARCHAR(255)
					DECLARE @EmailTO			VARCHAR(500)
					DECLARE @EmailCC			VARCHAR(500)
					DECLARE @EmailBC			VARCHAR(500)
					DECLARE @EmailProfileName	VARCHAR(255)
					DECLARE @EmailFrom			VARCHAR(255)
					DECLARE @EmailImportance	VARCHAR(40)
					DECLARE @EmailSensitivity	VARCHAR(40)
					DECLARE @tableHTML			NVARCHAR(MAX)

					SELECT	@EmailSubject		= EmailSubject
							, @EmailTO = 'randy.frain@examinetics.com'
							--, @EmailTO			= EmailTo
							--, @EmailCC			= EmailCC
							--, @EmailBC			= EmailBC
							, @EmailProfileName = EmailProfileName 
							, @EmailFrom		= NULLIF(EmailFrom , 'Default')
							, @EmailImportance	= EmailImportance 
							, @EmailSensitivity = EmailSensitivity 
					FROM dbo.EXM_ClientEmail_DESTINATION
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0  

					SET @tableHTML =
						N'<H2>WestRock Audio File Errors From Examinetics</H2>'
						+ N'<H4>There were missing Employee IDs in the test file that was sent out on ' + CONVERT(VARCHAR(10), GETDATE(), 101) +  ' .</H4>'
						+ N'<table border="1">'
						+ N'<tr>'
						+ N'<th>EXM_EMPLOYEE_ID</th>'
						+ N'<th>LAST_NAME</th>'
						+ N'<th>FIRST_NAME</th>'
						+ N'</tr>'
						+ CAST (( 
								SELECT	'vertical-align:top'			AS "@style",
										COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
										COALESCE(LAST_NAME, '')			AS "td"	, '',
										COALESCE(FIRST_NAME, '')		AS "td"	, ''
								FROM 
								(
									SELECT	EXM_Employee_ID
											, LAST_NAME
											, FIRST_NAME
									FROM #TMP_CDF_CURRENT
									WHERE COALESCE(MWV_Employee_ID, '') <> ''
								) T	
								ORDER BY LAST_NAME
										, FIRST_NAME
								FOR XML PATH('tr'), TYPE 
						) AS NVARCHAR(MAX))

						+ N'</table>'

						EXEC msdb.dbo.sp_send_dbmail 
							@profile_name = @EmailProfileName 
							, @recipients =  @EmailTO
							, @copy_recipients = @EmailCC
							, @blind_copy_recipients = @EmailBC
							, @from_address = @EmailFrom 
							, @subject = @EmailSubject
							, @body = @tableHTML
							, @body_format = 'HTML' 
							, @importance = @EmailImportance
							, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
				END
/*				
				--=========================================================================================================================================================================
				-- Update End_DateTime, Execute_Status and FILENAME records in dbo.EXMCDF_EXECUTE_LOG table
				--=========================================================================================================================================================================
				UPDATE dbo.EXMCDF_EXECUTE_LOG 
				SET End_DateTime = GETDATE()
					, Execute_Status = 0
					, FILENAME = @PathAndFilename
				WHERE ID = @Execute_Log_ID
		END
*/
--	END


--GO


