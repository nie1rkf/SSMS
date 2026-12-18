USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	8/25/2020
-- Description:	Stored procedure to process Evergy CLEARANCE Test Records 
--				and send to email with the file to Corporatesafety@evergy.com 
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_31] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 31
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 177
	DECLARE @DestinationID		INT	
	DECLARE @FormatID			INT		
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)
	DECLARE @Format				VARCHAR(25)
	DECLARE	@ORG2_ID			VARCHAR(12)	; SET @ORG2_ID = (SELECT Client_Org2 FROM dbo.EXMCDF_Control WHERE ID = @ControlID)
	DECLARE	@ORG9_ID			VARCHAR(12)	; SET @ORG9_ID = (SELECT ORG9_id FROM dbo.EXMCDF_Control_Facility WHERE Control_ID = @ControlID)

	IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND Start_Date < GETDATE())
	BEGIN
		SELECT	@DestinationID = Destination_ID
				, @FormatID = Format_ID
		FROM dbo.EXMCDF_Control
		WHERE ID = @ControlID

		--=========================================================================================================================================================================
		-- Create #TMP_CDF_CURRENT table of all records to be exported
		--=========================================================================================================================================================================
		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT  P.SECOND_ID AS Evergy_ID
				, C.Date_Completed
				, CS.Title AS Clearance_Level
				, COALESCE(P.SECOND_ID, '') + ',' 
					+ COALESCE(CONVERT(VARCHAR(10), C.Date_Completed, 101), '') + ',' 
					+ COALESCE(CS.Title, '') AS LINE
		INTO #TMP_CDF_CURRENT
		FROM dbo.EXM_Clearance C
			INNER JOIN dbo.vw_EXM_ClearanceStatus CS ON CS.Employee_ID = C.Employee_ID
													AND CS.Test_Date = C.Test_Date
													AND CS.Test_Time = C.Test_Time
													AND CS.Review_Category_ID = C.Review_Category_ID
													AND CS.Status IN ('FIT_COMPL', 'COMPL')
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
		WHERE C.Org2_ID = @ORG2_ID
			AND C.Org9_ID = @ORG9_ID
			AND YEAR(C.Date_Completed) >= 2020

		--select * from #TMP_CDF_CURRENT

		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
			SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)
			SET @Format = (SELECT Name FROM dbo.EXMCDF_Format WHERE ID = @FormatID)

			SET @FileName = (SELECT	DISTINCT 'Evergy_Clearance_'
									+ REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(27), GETDATE(), 121), '-', ''), ':', ''), '.', ''), ' ', '_')
									+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
											WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
											WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
											ELSE '_Z' END 
									+ @Format)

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
					SELECT 'Evergy_ID,Date_Completed,Clearance_Level'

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
		END

		--=========================================================================================================================================================================
		-- Create email to send to Client that there is a file for them to retreive
		--=========================================================================================================================================================================
		DECLARE @Output_Name VARCHAR(50)
		SET @Output_Name = 'Evergy_Clearance_Test_Export'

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
			DECLARE @FileAttachments 	VARCHAR(MAX)
		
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

			SET @EmailBody =
				N'<H2>Evergy Medical Clearance File From Examinetics</H2>'
				+ CASE	WHEN (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0 
						THEN N'<H4>Attached is today''s Medical Clearance file for the SAFETY & TRAINING CENTER</H4>'
						ELSE N'<H4>There were no Medical Clearance Questionnaires submitted the previous day</H4>' END
	
			SET @FileAttachments = @PathAndFilename

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name			= @EmailProfileName 
				, @recipients			=  @EmailTO
				, @copy_recipients		= @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address			= @EmailFrom 
				, @subject				= @EmailSubject
				, @body					= @EmailBody
				, @body_format			= 'HTML' 
				, @file_attachments		= @FileAttachments
				, @importance			= @EmailImportance
				, @sensitivity			= @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
		END
	END
END
GO


