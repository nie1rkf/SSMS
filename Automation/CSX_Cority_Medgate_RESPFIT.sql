/*
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	11/16/2020
-- Description:	Stored procedure to process CSX Cority AUDIO Test Records and send to them
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_25_95] 
AS
BEGIN
*/
	DECLARE @ControlID			INT			; SET @ControlID = 25
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 95
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)

	--IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
	--BEGIN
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

		IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
			DROP TABLE #TMP_CDF_CURRENT

		SELECT	EXM_Employee_ID
				, COALESCE(CO_Employee_ID, '') AS CO_Employee_ID
				, LAST_NAME
				, FIRST_NAME
				, BIRTH_DATE
				, LOCATION
				, TEST_DATE
				, TEST_TIME
				, TEST_TYPE
				, MASK_MAKE_MODEL
				, MASK_SIZE
				, OVERALL_EVALUATION
				, QNFT_OVERALL
				, PROTOCOL
				, TestingRecallDate
				,  COALESCE(CO_Employee_ID, '') + ','
					+  COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101), '') + ','
					+  COALESCE(TEST_TIME, '') + ','
					+  COALESCE(TEST_TYPE, '') + ','
					+  COALESCE(MASK_MAKE_MODEL, '') + ','
					+  COALESCE(MASK_SIZE, '') + ','
					+  COALESCE(CONVERT(VARCHAR(1), OVERALL_EVALUATION), '') + ','
					+  COALESCE(CONVERT(VARCHAR(10), QNFT_OVERALL), '') + ','
					+  COALESCE(PROTOCOL, '') + ','
					+  COALESCE(CONVERT(VARCHAR(10), TestingRecallDate, 101), '') AS LINE
		INTO #TMP_CDF_CURRENT
		FROM
		(
			SELECT	TOP 1000 T.EXM_Employee_ID
					, T.CO_Employee_ID
					, P.LAST_NAME
					, P.FIRST_NAME
					, CONVERT(VARCHAR(10), P.BIRTH_DATE, 101) AS BIRTH_DATE
					, O9.ORG_NAME AS LOCATION
					, CONVERT(DATETIME, CONVERT(DATE, T.TEST_DATE)) AS TEST_DATE
					, T.TEST_TIME
					, CASE WHEN CHARINDEX('QNFT', T.TEST_TYPE) > 0 THEN 'Quantitative' ELSE 'Qualitative' END AS TEST_TYPE
					, T.MASK_MAKE + '-' + T.MASK_MODEL AS MASK_MAKE_MODEL
					, T.MASK_SIZE
					, CASE WHEN T.OVERALL_EVALUATION <> 'Pass' THEN 0 ELSE 1 END AS OVERALL_EVALUATION
					, T.QNFT_OVERALL
					, 'REDON' AS PROTOCOL
					, DATEADD(YEAR, 1, CONVERT(DATETIME, CONVERT(DATE, T.TEST_DATE))) AS TestingRecallDate
/*
		FROM dbo.EXMCDF_START_STATUS S
			INNER JOIN dbo.EXMCDF_Generic_Respiratory T
				INNER JOIN dbo.PERSONNEL P 
						LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
					ON P.EMPLOYEE_ID = T.EXM_Employee_ID
					ON T.EXM_Employee_ID = S.EMPLOYEE_ID 
					AND T.TEST_DATE = S.Record_Date 
					AND T.TEST_TIME = S.Record_Time 
		WHERE S.CDF_ID = @ControlID
			AND S.Record_Type_ID = @RecordTypeID
			AND isLiveStartRecord = 1
			AND isDelayExpired = 1
			AND isLastStartRecord = 1
			AND isPersDeleted = 0
			AND ActionID <> 3
*/
		-- Use below to query a sample batch for testing
			FROM dbo.EXMCDF_Generic_Respiratory T
				INNER JOIN dbo.PERSONNEL P 
						LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
					ON P.EMPLOYEE_ID = T.EXM_Employee_ID
			WHERE T.PERS_ORG2_ID = '110390'
				AND YEAR(T.TEST_DATE) = 2020
				AND MONTH(T.TEST_DATE) IN (2, 3, 4)
		) X


/*
		--=========================================================================================================================================================================
		-- Update RECORD_COUNT record in dbo.EXMCDF_Execute_Log table
		--=========================================================================================================================================================================
		UPDATE dbo.EXMCDF_Execute_Log
		SET RECORD_COUNT = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT WHERE LEN(CO_Employee_ID) = 6)
		WHERE ID = @Execute_Log_ID 
*/
		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
			SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)

			SET @FileName = (SELECT	DISTINCT 'RESPFIT_'
									+ REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(27), GETDATE(), 121), '-', ''), ':', ''), '.', ''), ' ', '_')
									+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
											WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
											WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
											ELSE '_Z' END 
									+ '.CSV')

			SET @PathAndFilename = @Path + '\' + @Filename

			--=========================================================================================================================================================================
			IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
				DROP TABLE #DataToExport

				CREATE TABLE #DataToExport
				(
					Sort	INT IDENTITY
					, Line	VARCHAR(MAX)
				)

			INSERT INTO #DataToExport (Line)
				SELECT	'CO_Employee_ID,TEST_DATE,TEST_TIME,TEST_TYPE,MASK_MAKE_MODEL,MASK_SIZE,OVERALL_EVALUATION,QNFT_OVERALL,PROTOCOL,TestingRecallDate'
				UNION ALL
				SELECT LINE 
				FROM #TMP_CDF_CURRENT
				WHERE LEN(CO_Employee_ID) = 6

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
				WHERE LEN(CO_Employee_ID) = 6
	*/
			--=========================================================================================================================================================================
			-- Create email to send to Client that there is a file for them to retreive
			--=========================================================================================================================================================================
			DECLARE @Output_Name VARCHAR(50)
			SET @Output_Name = 'CSX_Cority_RESPFIT_Test_Export'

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
				N'<H2>CSX Cority RESPFIT File Issues From Examinetics</H2>'
				+ N'<H4>There were missing Employee IDs in the test file that was sent out on ' + CONVERT(VARCHAR(10), GETDATE(), 101) +  ' .</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>XID</th>'
				+ N'<th>LAST_NAME</th>'
				+ N'<th>FIRST_NAME</th>'
				+ N'<th>BIRTH_NAME</th>'
				+ N'<th>LOCATION</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(EXM_EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
								COALESCE(LAST_NAME, '')			AS "td"	, '',
								COALESCE(FIRST_NAME, '')		AS "td"	, '',
								COALESCE(BIRTH_DATE, '')		AS "td"	, '',
								COALESCE(LOCATION, '')			AS "td"	, ''
						FROM 
						(
							SELECT	EXM_Employee_ID
									, LAST_NAME
									, FIRST_NAME
									, BIRTH_DATE
									, LOCATION
							FROM #TMP_CDF_CURRENT
							WHERE LEN(CO_Employee_ID) <> 6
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
*/
	--END
GO