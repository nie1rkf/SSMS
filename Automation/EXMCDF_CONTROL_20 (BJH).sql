USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_20_V2]    Script Date: 11/5/2018 7:38:45 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:10/23/2017
-- Description:	Stored procedure to process Barnes Jewish Hospital RESPFIT Test Records and send to them
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_20_V2] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 20
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 95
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
			INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime)
				VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime)
			SET @Execute_Log_ID = @@IDENTITY		

			--=========================================================================================================================================================================
			-- Create #TMP_CDF_CURRENT table of all records to be exported
			--=========================================================================================================================================================================

			IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
				DROP TABLE #TMP_CDF_CURRENT

			SELECT	S.Record_Execute_Status LS
					, S.START_RECORD_ID
					, S.Employee_ID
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
					, COALESCE(P.SECOND_ID, '') AS SECOND_ID
					, COALESCE(RIGHT(REPLICATE('0',10) + T.CO_Employee_ID, 10), '') + ','									-- BJC_ID
						+ COALESCE(T.LAST_NAME, '') + ','																	-- LAST_NAME
						+ COALESCE(T.FIRST_NAME, '') + ','																	-- FIRST_NAME
						+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.BIRTH_DATE), 101), '') + ','					-- BIRTH_DATE
						+ COALESCE(CASE WHEN S.ActionID = 2 THEN '3' ELSE '2' END, '') + ','								-- fittype (reason code 1=Initial, 2=Annual, 3=Update)
						+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.RECORD_DATE), 101), '') + ','					-- fitdate
						+ COALESCE(CASE	WHEN T.OVERALL_EVALUATION = 'PASS' THEN '1'
										WHEN T.OVERALL_EVALUATION = 'FAIL' THEN '3' END, '') + ','							-- fitresult (result code 1=pass, 3=Fail)
						+ COALESCE(CASE WHEN T.MASK_MAKE IN ('3M', 'KIMBERLY CLARK') THEN 'N95' ELSE T.MASK_MAKE END, '') + ','	-- masktype (N95, PAPR)
						+ COALESCE(CASE WHEN T.MASK_MAKE = '3M' THEN 
										CASE WHEN T.MASK_MODEL LIKE '%Flex%' THEN REPLACE(T.MASK_MODEL, ' ', '') ELSE T.MASK_MAKE + ' ' + T.MASK_MODEL END
										WHEN T.MASK_MAKE = 'KIMBERLY CLARK' THEN MASK_MAKE
										WHEN T.MASK_MODEL LIKE '%TECNOL%' THEN 'TECNOL' 
										ELSE T.MASK_MODEL END, '') + ','														-- maskbrand (VFlex1805, 3M1860, Kimberly-Clark, etc.)
						+ COALESCE(CASE T.MASK_SIZE
										WHEN 'S' THEN '1'
										WHEN 'M' THEN '2'
										WHEN 'R' THEN '3'
										WHEN 'L' THEN '4'
										WHEN 'SM' THEN '5'
										WHEN 'ML' THEN '6' END, '') + ','													-- masksize (1=small, 2=medium, 3=regular, 4=large, 5=small/medium, 6=medium/large size)
						+ COALESCE(T.MASK_DESCRIPTION, '') + ','															-- maskother
						+ COALESCE(REPLACE(T.REVIEWCOMMENTS, CHAR(10), ''), '')	AS LINE
			INTO #TMP_CDF_CURRENT
			FROM dbo.EXMCDF_START_STATUS S
				LEFT OUTER JOIN dbo.PERSONNEL P ON P.employee_id = S.Employee_ID 
				LEFT OUTER JOIN dbo.EXMCDF_Generic_Respiratory T ON T.PERS_ORG2_ID = S.ORG2_id 
															AND T.EXM_EMPLOYEE_ID = S.EMPLOYEE_ID 
															AND T.RECORD_DATE = S.Record_Date 
															AND T.RECORD_TIME = S.Record_Time 
			WHERE S.CDF_ID = @ControlID
				AND S.isLiveStartRecord = 1
				AND S.isDelayExpired = 1
				AND S.isPersDeleted = 0
			ORDER BY S.START_RECORD_ID

				--SELECT * FROM #TMP_CDF_CURRENT

				--=========================================================================================================================================================================
				-- Update RECORD_COUNT record in dbo.EXMCDF_Execute_Log table
				--=========================================================================================================================================================================
				UPDATE dbo.EXMCDF_Execute_Log
				SET RECORD_COUNT = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT)
				WHERE ID = @Execute_Log_ID 

				--=========================================================================================================================================================================
				-- Create @Path + '\' + @FileName = @PathAndFilename
				--=========================================================================================================================================================================
				IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
				BEGIN
					SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)

					SET @FileName = (	SELECT	DISTINCT RT.NAME + '_' 
												+ CONVERT(varchar(4), DATEPART(YEAR, GETDATE()))
													+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
													+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
													+ '_'
													+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
													+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
													+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
													+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
															WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
															WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
															ELSE '_Z' END
													+ '.txt'
											FROM dbo.EXMCDF_Start S
												JOIN dbo.EXMCDF_CONTROL C ON C.Client_Org2 = S.ORG2_ID
												JOIN dbo.EXMCDF_Control_Facility CRF ON CRF.Control_id = C.ID
																					AND (CRF.ORG9_ID = 'ALL' OR CRF.ORG9_ID = S.ORG9_ID)
												INNER JOIN dbo.EXMCDF_Control_Record_Type CRT ON CRT.Control_ID = C.ID
												INNER JOIN dbo.EXMCDF_Record_Type RT ON RT.ID = CRT.Record_Type_ID
												INNER JOIN dbo.EXMCDF_Destination D ON D.id  = C.destination_id
											WHERE C.id = @ControlID 
												AND RT.ID = @RecordTypeID)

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
						SELECT 'BJC_ID,LAST_NAME,FIRST_NAME,BIRTH_DATE,fittype,fitdate,fitresult,masktype,maskbrand,masksize,maskother,remarks'

						UNION ALL
						SELECT	LINE
						FROM #TMP_CDF_CURRENT
						WHERE ActionID <> 3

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

				--=========================================================================================================================================================================
				-- Create email to send to Client that there is a file for them to retreive
				--=========================================================================================================================================================================
					DECLARE @Output_Name VARCHAR(50)
					SET @Output_Name = 'BJH_RespFit_Test_Export'

					DECLARE @EmailSubject		VARCHAR(255)
					DECLARE @EmailTO			VARCHAR(500)
					DECLARE @EmailCC			VARCHAR(500)
					DECLARE @EmailBC			VARCHAR(500)
					DECLARE @EmailProfileName	VARCHAR(255)
					DECLARE @EmailFrom			VARCHAR(255)
					DECLARE @EmailImportance	VARCHAR(40)
					DECLARE @EmailSensitivity	VARCHAR(40)
					DECLARE @EmailBody			NVARCHAR(MAX)
					DECLARE @PGP_Filename		VARCHAR(100)

					SET @PGP_Filename = 'BJH_RespFitExport_' + SUBSTRING(@Filename, 9, 8) + '.zip'

					SELECT	@EmailSubject		= EmailSubject
							--, @EmailTO = 'randy.frain@examinetics.com'
							, @EmailTO			= EmailTo
							, @EmailCC			= EmailCC
							, @EmailBC			= EmailBC
							, @EmailProfileName = EmailProfileName 
							, @EmailFrom		= NULLIF(EmailFrom , 'Default')
							, @EmailImportance	= EmailImportance 
							, @EmailSensitivity = EmailSensitivity 
					FROM EXM_QC_DESTINATION
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0  

					SET @EmailBody =
						N'<H2>Barnes Jewish Hospital RespFit File From Examinetics</H2>'
						+ N'<H4>There is an RespFit file available at sftp.examinetics.com in your /Outbound folder.</H4>'
						+ N'<H4>The filename is: ' + @PGP_Filename +'</H4>';

						EXEC msdb.dbo.sp_send_dbmail 
							@profile_name = @EmailProfileName 
							, @recipients =  @EmailTO
							, @copy_recipients = @EmailCC
							, @blind_copy_recipients = @EmailBC
							, @from_address = @EmailFrom 
							, @subject = @EmailSubject
							, @body = @EmailBody
							, @body_format = 'HTML' 
							, @importance = @EmailImportance
							, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
				END
				
				--=========================================================================================================================================================================
				-- Update End_DateTime, Execute_Status and FILENAME records in dbo.EXMCDF_EXECUTE_LOG table
				--=========================================================================================================================================================================
				UPDATE dbo.EXMCDF_EXECUTE_LOG 
				SET End_DateTime = GETDATE()
					, Execute_Status = 0
					, FILENAME = @PathAndFilename
				WHERE ID = @Execute_Log_ID
		END
	END


GO


