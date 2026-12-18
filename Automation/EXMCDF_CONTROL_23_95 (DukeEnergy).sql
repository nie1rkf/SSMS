USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 11/06/2018
-- Description:	Stored procedure to process Duke Energy RESPFIT Test Records and send to them
-- ======================================================================================================================
ALTER PROC [dbo].[EXMCDF_CONTROL_23_95] 
AS
BEGIN
	DECLARE @ControlID			INT			; SET @ControlID = 23
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 95
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @VAR_WO_No			VARCHAR(20)
	DECLARE @VAR_Location		VARCHAR(50)

	IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
		BEGIN
		SELECT	@DestinationID = Destination_ID
				, @Format_ID = Format_ID
		FROM dbo.EXMCDF_Control
		WHERE ID = @ControlID

		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT	S.START_RECORD_ID
				, S.CDF_ID
				, S.Name
				, S.Employee_ID AS XID
				, S.Record_Date 
				, S.Record_Time
				, S.Record_Type_ID
				, S.itemreference
				, S.ActionID
				, S.ActionName
				, S.isPersDeleted
				, S.isSuperseded
				, S.isLastStartRecord
				, S.Log_DateTime
				, D.Path
				, F.[Format]
				, R1.WO_No
				, R1.Service_Type
				, P.SECOND_ID AS CO_EMPLOYEE_ID
				, P.LAST_NAME
				, P.FIRST_NAME
				, O9.ORG_NAME AS FACILITY
				--===================================================================================================
				-- Template1
				--===================================================================================================
				, CONVERT(VARCHAR(10), S.RECORD_DATE, 101)	+ ','		-- Test Date
					+ COALESCE(P.SECOND_ID, '"' + P.LAST_NAME + ', ' + P.FIRST_NAME + '"')	+ ','	-- Employee ID
					+ COALESCE(R1.MASK_NAME, '')										-- Mask Name
					AS Template1
				, 'DukeEnergy_FitTest1_' + R1.WO_No
					 + '_'
					 + CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
					+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
							WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
							WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
							ELSE 'Z' END
					+ '.' + F.[Format]
					AS Template1_FileName

				--===================================================================================================
				-- Template2
				--===================================================================================================
				, COALESCE(P.SECOND_ID, '"' + P.LAST_NAME + ', ' + P.FIRST_NAME + '"')	+ ','		-- Employee ID
					+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
					+ COALESCE(CONVERT(VARCHAR(5), S.RECORD_TIME, 114), '')		+ ','	-- Test Time
					+ 'AMSP112'													+ ','	-- Approved Medical Services Provider
					+ 'Fit Testing Clearance'									+ ','	-- RespFit Test
					+ 'FIT'																-- Clinic Visit Reason
					AS Template2
				, 'DukeEnergy_FitTest2_' + R1.WO_No
					+ '_'
					+ CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
					+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
							WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
							WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
					ELSE 'Z' END
					+ '.' + F.[Format]
					AS Template2_FileName

				--===================================================================================================
				-- Template3
				--===================================================================================================
				, COALESCE(P.SECOND_ID, '"' + P.LAST_NAME + ', ' + P.FIRST_NAME + '"')	+ ','		-- Employee ID
					+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
					+ COALESCE(CONVERT(VARCHAR(5), S.RECORD_TIME, 108), '')		+ ','	-- Test Time
					+ 'FIT'														+ ','	-- Schedule Activity Code
					+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
					+ '1'														+ ','	-- Test Sequence											
					+ '-1'																-- Completed
					AS Template3
				, 'DukeEnergy_FitTest3_' + R1.WO_No
					+ '_'
					+ CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
					+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
							WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
							WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
					ELSE 'Z' END
					+ '.' + F.[Format]
					AS Template3_FileName

				--===================================================================================================
				-- Template4
				--===================================================================================================
				, COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')			+ ','	-- Test Date
					+ COALESCE(P.SECOND_ID, '"' + P.LAST_NAME + ', ' + P.FIRST_NAME + '"')		+ ','	-- Employee ID
					+ COALESCE(R1.MASK_NAME, '')									+ ','	-- Mask Name
					+ CASE WHEN R1.OVERALL = 'T' THEN 'APPROVED' ELSE 'FAILED' END	+ ','	-- Overall Evaluations
					+ 'AMSP112'														+ ','	-- Approved Medical Services Provider
					+ COALESCE(CONVERT(VARCHAR(10), EOMONTH(DATEADD(YEAR, 1, S.RECORD_DATE)), 101), '') -- Expiration Date
					AS Template4

				, 'DukeEnergy_FitTest4_' + R1.WO_No
					+ '_'
					+ CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
					+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
							WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
							WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
					ELSE 'Z' END
					+ '.' + F.[Format]
					AS Template4_FileName
		INTO #TMP_CDF_CURRENT
		FROM dbo.EXMCDF_START_STATUS S
			INNER JOIN dbo.EXMCDF_Control C 
				INNER JOIN dbo.EXMCDF_Destination D on D.ID = C.Destination_ID
				INNER JOIN dbo.EXMCDF_Format F on F.ID = C.Format_ID
				ON C.id = S.CDF_ID
			INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
				ON P.EMPLOYEE_ID = S.Employee_ID
			LEFT OUTER JOIN
				(
					SELECT	R.EMPLOYEE_ID
							, R.START_DATE	AS RECORD_DATE
							, R.START_TIME	AS RECORD_TIME
							, M.Note		AS MASK_NAME
							, R.OVERALL_EVALUATION AS OVERALL
							, B.WO_No
							, WOH.service_type AS Service_Type
					FROM dbo.RESPFIT R
						INNER JOIN dbo.EXM_ClientMaskRef M ON M.ORG2_ID = '111016'
														AND M.PPE_ID = R.PPE_ID
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
																					AND WOH.service_type NOT IN ('DATASVCS', 'PROSVCS', 'OTHER', 'NESS')
				) R1 ON R1.EMPLOYEE_ID = S.Employee_ID
					AND R1.RECORD_DATE = S.Record_Date
					AND R1.RECORD_TIME = S.Record_Time
		WHERE S.CDF_ID = @ControlID
			AND S.isLiveStartRecord = 1
			AND S.isDelayExpired = 1
			AND S.isPersDeleted = 0
			AND S.ActionID <> 3
			AND CASE WHEN R1.WO_No IS NULL THEN 1 ELSE 0 END = 0	-- No WO_No
			AND S.Record_Type_ID = @RecordTypeID
		ORDER BY S.Record_Type_ID

		--SELECT * FROM #TMP_CDF_CURRENT

		DECLARE Cursor_WO cursor FOR
			SELECT	DISTINCT WO_No
			FROM #TMP_CDF_CURRENT
			ORDER BY WO_No

			OPEN Cursor_WO
			FETCH NEXT
			FROM Cursor_WO
			INTO @VAR_WO_No

			-- Loop until no more records fetched
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
			--=========================================================================================================================================================================
			-- Insert starting record and Update RECORD_COUNT in dbo.EXMCDF_Execute_Log
			INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime, Record_Count)
				VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime, (SELECT COUNT(*) FROM #TMP_CDF_CURRENT WHERE WO_No = @VAR_WO_No))
			SET @Execute_Log_ID = @@IDENTITY		
			--=========================================================================================================================================================================

			--=======================================================================================================================================
			-- Create List of Template_FileName Files
			--=======================================================================================================================================
			IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_FilenameList'))
			DROP TABLE #TMP_FilenameList;

			SELECT Req_type, TemplateFilename, PathAndFilename		
			INTO #TMP_FilenameList
			FROM
			(
				SELECT	DISTINCT 'TEMPLATE1' AS Req_type
						, Template1_FileName AS TemplateFilename
						, Path + '\' + Template1_FileName AS PathAndFilename
				FROM #TMP_CDF_CURRENT
				WHERE WO_No = @VAR_WO_No

				UNION ALL
				SELECT	DISTINCT 'TEMPLATE2' AS Req_type
						, Template2_FileName AS TemplateFilename
						, Path + '\' + Template2_FileName AS PathAndFilename
				FROM #TMP_CDF_CURRENT
				WHERE WO_No = @VAR_WO_No

				UNION ALL
				SELECT	DISTINCT 'TEMPLATE3' AS Req_type
						, Template3_FileName AS TemplateFilename
						, Path + '\' + Template3_FileName AS PathAndFilename
				FROM #TMP_CDF_CURRENT
				WHERE WO_No = @VAR_WO_No

				UNION ALL
				SELECT	DISTINCT 'TEMPLATE4' AS Req_type
						, Template4_FileName AS TemplateFilename
						, Path + '\' + Template4_FileName AS PathAndFilename
				FROM #TMP_CDF_CURRENT
				WHERE WO_No = @VAR_WO_No
			) X

			--SELECT * FROM #TMP_FilenameList

			IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
				DROP TABLE #DataToExport
			CREATE TABLE #DataToExport
			(
				Sort	INT IDENTITY
				, Line	VARCHAR(MAX)
			)

			--=======================================================================================================================================
			-- Create Files
			--=======================================================================================================================================
			DECLARE @Req_type			VARCHAR(20)
			DECLARE @TemplateFilename	VARCHAR(800)
			DECLARE @PathAndFilename	VARCHAR(800)
			DECLARE @fso				INT
			DECLARE @hr					INT
			DECLARE @ts					INT
			DECLARE @IOMode				INT	;SET @IOMode = 2 
			DECLARE @src				VARCHAR(255)
			DECLARE @desc				VARCHAR(255)
			DECLARE @DataLine			VARCHAR(MAX)

			-- Declare the cursor, now that the variables are set
			DECLARE Cursor_File cursor FOR
				SELECT	Req_type, TemplateFilename, PathAndFilename
				FROM #TMP_FilenameList

				OPEN Cursor_File
				FETCH NEXT
				FROM Cursor_File
				INTO @Req_type, @TemplateFilename, @PathAndFilename

				-- Loop until no more records fetched
				WHILE (@@FETCH_STATUS <> -1)
				BEGIN
					--=========================================================================================================================================
					--TEMPLATE1
					--=========================================================================================================================================
					IF @Req_type = 'TEMPLATE1'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport (Line)
							SELECT	Template1 			
							FROM #TMP_CDF_CURRENT
							WHERE Template1_FileName = @TemplateFilename
								AND WO_No = @VAR_WO_No
							ORDER BY CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END 
					--=========================================================================================================================================
					--TEMPLATE2
					--=========================================================================================================================================
					IF @Req_type = 'TEMPLATE2'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport (Line)
							SELECT	Template2 			
							FROM #TMP_CDF_CURRENT
							WHERE Template2_FileName = @TemplateFilename
								AND WO_No = @VAR_WO_No
							ORDER BY CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END 
					--=========================================================================================================================================
					--TEMPLATE3
					--=========================================================================================================================================
					IF @Req_type = 'TEMPLATE3'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport (Line)
							SELECT	Template3 			
							FROM #TMP_CDF_CURRENT
							WHERE Template3_FileName = @TemplateFilename
								AND WO_No = @VAR_WO_No
							ORDER BY CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END
					--=========================================================================================================================================
					--TEMPLATE4
					--=========================================================================================================================================
					IF @Req_type = 'TEMPLATE4'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport (Line)
							SELECT	Template4 			
							FROM #TMP_CDF_CURRENT
							WHERE Template4_FileName = @TemplateFilename
								AND WO_No = @VAR_WO_No
							ORDER BY CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END 

					--=========================================================================================================================================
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
					DECLARE Line_Cursor CURSOR FOR
						SELECT Line FROM #DataToExport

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

					-- Fetch next record
					FETCH NEXT
					FROM Cursor_File
					INTO @Req_type, @TemplateFilename, @PathAndFilename

				END
				-- Release cursor
				CLOSE Cursor_File
				DEALLOCATE Cursor_File

				--=========================================================================================================================================================================
				-- Insert records into dbo.EXMCDF_Record_Log table
				--=========================================================================================================================================================================
				INSERT INTO dbo.EXMCDF_Record_Log (Execute_Log_ID, Record_id, Record_Execute_Status, FileName) 
					SELECT	@Execute_Log_ID
							, START_RECORD_ID AS Record_id
							, CASE	WHEN isPersDeleted = 0 AND isSuperseded <> 1 THEN 0 
									ELSE CASE WHEN isPersDeleted <> 0	THEN 1 ELSE 0 END	-- Personnel Record is Missing
										+ CASE WHEN ActionID = 3		THEN 2 ELSE 0 END	-- Test Record was deleted
										+ CASE WHEN ActionID <> 3		THEN 4 ELSE 0 END	-- Second_ID is not populated or is a duplicate, keep trying
										+ CASE WHEN isSuperseded = 1	THEN 8 ELSE 0 END 	-- Superseded record...
										+ CASE WHEN isSuperseded <> 1
												AND ActionID <> 3		THEN 16 ELSE 0 END	-- Missing Batch_id...
									END AS 'Record_Execute_Status'
								, CASE WHEN isLastStartRecord = 1 THEN @PathAndFilename ELSE 
									CASE WHEN isSuperseded = 1			THEN '[Superseded Record] '			ELSE '' END 
									+ CASE WHEN isPersDeleted <> 0		THEN '[Personnel Record Deleted] '  ELSE '' END 
									+ CASE WHEN ActionID = 3			THEN '[Test Record Deleted] '		ELSE '' END
									+ CASE WHEN ActionID <> 3			THEN '[Second_ID Error] '			ELSE '' END + 
									+ CASE WHEN isSuperseded <> 1 AND ActionID <> 3 THEN '[Batch_ID Error] ' ELSE '' END END AS 'FileName'
					FROM #TMP_CDF_CURRENT
					WHERE WO_No = @VAR_WO_No

				--=========================================================================================================================================================================
				-- Create email to send to Client that there is a file for them to retreive
				--=========================================================================================================================================================================
				DECLARE @Output_Name VARCHAR(50)
				SET @Output_Name = 'Duke_RESPFIT_Test_Export'

				IF	EXISTS (SELECT	* 
							FROM dbo.EXM_ClientEmail_DESTINATION 
							WHERE Output_Server = @@SERVERNAME 
								AND Output_Name = @Output_Name 
								AND Output_Type = 'Email'
								AND GETDATE() BETWEEN Start_Date AND End_Date 
								AND Deleted = 0)
				BEGIN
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
					DECLARE @FileAttachments 	VARCHAR(MAX)
		
					SELECT	@EmailSubject		= EmailSubject
							--, @EmailTO = 'randy.frain@examinetics.com'
							, @EmailTO			= EmailTo
							, @EmailCC			= EmailCC
							, @EmailBC			= EmailBC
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

					SET @VAR_Location = (SELECT [Customer Name] FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No)

					SET @EmailBody =
						N'<H2>Duke RESPFIT Files From Examinetics</H2>'
						+ N'<H4>There are RESPFIT files attached for ' + @VAR_Location + ', workorder ' + @VAR_WO_No + '.</H4>'

					IF EXISTS (SELECT 1 FROM #TMP_CDF_CURRENT WHERE COALESCE(CO_EMPLOYEE_ID, '') = '')
					BEGIN
						SET @EmailBody = @EmailBody
										+ N'<H4>There are Employee(s) with out a Employee ID in the files.  Below are the details.</H4>'
										+ N'<table border="1">'
										+ N'<tr>'
										+ N'<th>XID</th>'
										+ N'<th>Last Name</th>'
										+ N'<th>First Name</th>'
										+ N'<th>Facility</th>'
										+ N'<th>Test Date</th>'
										+ N'</tr>' 
										+ N'<center>'
										+ CAST((SELECT	DISTINCT
														td = XID, '',
														td = LAST_NAME, '',
														td = FIRST_NAME, '',
														td = FACILITY, '',
														td = CONVERT(CHAR(10), Record_Date, 101), ''
												FROM #TMP_CDF_CURRENT
												WHERE COALESCE(CO_EMPLOYEE_ID, '') = ''
												ORDER BY LAST_NAME
														, FIRST_NAME
												FOR XML PATH('tr'), TYPE 
											) AS NVARCHAR(MAX) ) 
											+ N'</table>' ;
					END
	
					SET @FileAttachments = (SELECT RTRIM(LTRIM(STUFF((SELECT ';' + PathAndFilename
											FROM #TMP_FilenameList
											FOR XML PATH('')),1,1,''))))

					EXEC msdb.dbo.sp_send_dbmail 
						@profile_name = @EmailProfileName 
						, @recipients =  @EmailTO
						, @copy_recipients = @EmailCC
						, @blind_copy_recipients = @EmailBC
						, @from_address = @EmailFrom 
						, @subject = @EmailSubject
						, @body = @EmailBody
						, @body_format = 'HTML' 
						, @file_attachments = @FileAttachments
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

				-- fetch next record
				FETCH NEXT
				FROM Cursor_WO
				INTO @VAR_WO_No
			END
				-- Release cursor
				CLOSE Cursor_WO
				DEALLOCATE Cursor_WO
		END

END
GO


