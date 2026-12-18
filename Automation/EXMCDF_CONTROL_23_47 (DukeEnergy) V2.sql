	DECLARE @ControlID			INT			; SET @ControlID = 23
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = getdate()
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
		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT	CDF_Employee_ID
				, Record_Execute_Status
				, START_RECORD_ID
				, Record_Date
				, Record_Time
				, ItemReference
				, Record_Type_ID
				, ActionID
				, Log_DateTime
				, Log_UserName
				, isLiveStartRecord
				, isLastRecordLogForStart
				, isPersDeleted
				, isSuperseded
				, isLastStartRecord
				, isDelayExpired
				, EMPLOYEE_ID
				, COALESCE(EXM_PARTICIPANT_ID, '') + ','		
					+ COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101), '') + ','	
					+ COALESCE(CONVERT(VARCHAR(5), TEST_TIME, 114), '') + ','	
					+ COALESCE(TEST_TYPE, '') + ','		
					+ COALESCE(CONVERT(VARCHAR, TEST_NOTES), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), LEFT_500HZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), LEFT_1KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), LEFT_2KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), LEFT_3KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), LEFT_4KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), LEFT_6KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), LEFT_8KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_500HZ), '') + ','	
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_1KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_2KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_3KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_4KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_6KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_8KHZ), '') + ','		
					+ COALESCE(CONVERT(VARCHAR(5), RIGHT_1KHZRT), '') + ','	
					+ COALESCE(LEFT_OSCOPE, '') + ','	
					+ COALESCE(RIGHT_OSCOPE, '') + ','	
					+ COALESCE(AUDMODEL, '') + ','		
					+ COALESCE(AUDSN, '') + ','			
					+ COALESCE(AUDCALDATE, '') + ','		
					+ COALESCE(REVIEWCOMMENTS, '') AS LINE
		INTO #TMP_CDF_CURRENT
		FROM
		(
			SELECT	S.Employee_ID AS CDF_Employee_ID
					, S.Record_Execute_Status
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
					, S.isLiveStartRecord
					, S.isLastRecordLogForStart
					, S.isPersDeleted
					, S.isSuperseded
					, S.isLastStartRecord
					, S.isDelayExpired
					, P.EMPLOYEE_ID
					, P.SECOND_ID AS EXM_PARTICIPANT_ID
					, T.TEST_DATE
					, T.TEST_TIME
					, T.TEST_TYPE
					, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR, T.TEST_NOTES), '"', ''''''), '&#x0D;', ''),'&#x09', CHAR(9)),'&#x0A;', ''), '&amp;', '&'),'&#x18;', '*'),'&gt;', '>'),'&lt;', '<') AS TEST_NOTES
					, T.LEFT_500HZ
					, T.LEFT_1KHZ	
					, T.LEFT_2KHZ	
					, T.LEFT_3KHZ	
					, T.LEFT_4KHZ	
					, T.LEFT_6KHZ	
					, T.LEFT_8KHZ	
					, T.RIGHT_500HZ
					, T.RIGHT_1KHZ
					, T.RIGHT_2KHZ
					, T.RIGHT_3KHZ
					, T.RIGHT_4KHZ
					, T.RIGHT_6KHZ
					, T.RIGHT_8KHZ
					, T.RIGHT_1KHZRT
					, T.LEFT_OSCOPE
					, T.RIGHT_OSCOPE
					, CASE	WHEN I.INSTRUMENT_ID IS NOT NULL THEN I.Make_model 
							WHEN CHARINDEX('|', T.T0) > 0 THEN RTRIM(LTRIM(SUBSTRING(SUBSTRING(T.T0, CHARINDEX('|', T.T0) + 1, 99), 1
								, CASE WHEN CHARINDEX('|', SUBSTRING(T.T0, CHARINDEX('|', T.T0) + 1, 99)) >= 1 THEN CHARINDEX('|', SUBSTRING(T.T0, CHARINDEX('|', T.T0) + 1, 99)) - 1 ELSE 0 END)))
							ELSE '' END AS AUDMODEL
					, CASE	WHEN I.INSTRUMENT_ID IS NOT NULL THEN I.SERIAL_NUMBER 
							WHEN CHARINDEX('|', T.T0) > 0 THEN RTRIM(LTRIM(SUBSTRING(SUBSTRING(T.T0, CHARINDEX('|', T.T0) + 1, 99)
								, CASE WHEN CHARINDEX('|', SUBSTRING(T.T0, CHARINDEX('|', T.T0) + 1, 99)) >= 1 THEN CHARINDEX('|', SUBSTRING(T.T0, CHARINDEX('|', T.T0) + 1, 99)) + 1 ELSE 0 END, 99))) 
							ELSE '' END AS AUDSN
					, COALESCE(CONVERT(VARCHAR(10), T.D1, 121)	, '') AS AUDCALDATE
					, COALESCE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
							(SELECT 'COMMENT: ' + COALESCE(RIT.Current_Text, '')
									+ ' EARS AFFECTED: ['+ COALESCE(MR.hearing_ears_affected, '') + ']' 
									+ ' NAME: ' + COALESCE(MF.reviewer_name, '') 
									+ ' REVIEW_DATE: ' + COALESCE(CONVERT(VARCHAR(10), MF.review_date, 121), '' )
									+  COALESCE( ' ADDITIONAL COMMENT: ' +  ReviewComments, '')  AS "data()"
							FROM dbo.EXM_MedicalReviewIssues MR
								INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.EMPLOYEE_ID = MR.EMPLOYEE_ID
																		AND MF.Test_Date = MR.Test_Date
																		AND MF.Test_Time = MR.Test_Time
																		AND MF.Review_Category_ID = MR.Review_Category_ID
																		AND MF.Review_Issue_ID = MR.Issue_ID
								INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_ID = MR.Type_id
								INNER JOIN dbo.EXM_MedicalReviewIssueText RIT ON RIT.Review_Type_ID = MR.Type_id
							WHERE MR.EMPLOYEE_ID = T.EMPLOYEE_ID
								AND MR.test_date = T.TEST_DATE
								AND MR.test_time = T.TEST_TIME 
								AND MR.Review_Category_id = 15 
								AND MF.Review_Action = 2
								AND	MF.Review_Status = 2
							FOR XML PATH(''))  
							, '"', ''''''), '&#x0D;', ''),'&#x09', CHAR(9)),'&#x0A;', ''), '&amp;', '&'),'&#x18;', '*'),'&gt;', '>'),'&lt;', '<'), '') AS REVIEWCOMMENTS
		FROM dbo.EXMCDF_START_STATUS S
			INNER JOIN dbo.HEARING T 
					LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = T.INSTRUMENT_ID 
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
				ON T.EMPLOYEE_ID = S.EMPLOYEE_ID 
					AND T.TEST_DATE = S.Record_Date 
					AND T.TEST_TIME = S.Record_Time 
		WHERE S.CDF_ID = @ControlID
			AND S.Record_Type_ID = @RecordTypeID
			AND isLiveStartRecord = 1
			AND isDelayExpired = 1
			AND isLastStartRecord = 1
			AND isPersDeleted = 0
			AND ActionID <> 3
		) X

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

			SET @FileName = (SELECT	DISTINCT 'DukeEnergy_Audio_'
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
				SELECT 'EXM_PARTICIPANT_ID,TEST_DATE,TEST_TIME,TEST_TYPE,TEST_NOTES'
						+ ',LEFT_500HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,RIGHT_500HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT'
						+ ',LEFT_OSCOPE,RIGHT_OSCOPE,AUDMODEL,AUDSN,AUDCALDATE,REVIEWCOMMENTS'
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
								+ CASE WHEN isSuperseded <> 1 and ActionID <> 3 	THEN '[Batch_ID Error] '	ELSE '' END END AS 'FileName'
				FROM #TMP_CDF_CURRENT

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
