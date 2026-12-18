	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)
	DECLARE @DestinationID		INT	

		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT	EMPLOYEE_ID
				, '"' + COALESCE(EXM_PARTICIPANT_ID, '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101), '') + '",'	
					+ '"' + COALESCE(CONVERT(VARCHAR(5), TEST_TIME, 114), '') + '",'	
					+ '"' + COALESCE(TEST_TYPE, '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR, TEST_NOTES), '') + '",'		
					+ '"' + COALESCE(RB_LEFT, '') + '",'	
					+ '"' + COALESCE(RB_RIGHT, '') + '",'	
					+ '"' + COALESCE(CONVERT(VARCHAR(5), LEFT_500HZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), LEFT_1KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), LEFT_2KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), LEFT_3KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), LEFT_4KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), LEFT_6KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), LEFT_8KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_500HZ), '') + '",'	
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_1KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_2KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_3KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_4KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_6KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_8KHZ), '') + '",'		
					+ '"' + COALESCE(CONVERT(VARCHAR(5), RIGHT_1KHZRT), '') + '",'	
					+ '"' + COALESCE(LEFT_OSCOPE, '') + '",'	
					+ '"' + COALESCE(RIGHT_OSCOPE, '') + '",'	
					+ '"' + COALESCE(AUDMODEL, '') + '",'		
					+ '"' + COALESCE(AUDSN, '') + '",'			
					+ '"' + COALESCE(AUDCALDATE, '') + '",'		
					+ '"' + COALESCE(REVIEWCOMMENTS, '') + '"' AS LINE
		INTO #TMP_CDF_CURRENT
		FROM
		(
			SELECT	P.EMPLOYEE_ID
					, P.SECOND_ID AS EXM_PARTICIPANT_ID
					, T.TEST_DATE
					, T.TEST_TIME
					, T.TEST_TYPE
					, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR, T.TEST_NOTES), '"', ''''''), '&#x0D;', ''),'&#x09', CHAR(9)),'&#x0A;', ''), '&amp;', '&'),'&#x18;', '*'),'&gt;', '>'),'&lt;', '<'), CHAR(10), ' ') AS TEST_NOTES
					, CASE WHEN COALESCE(NULLIF(EH.Left_10dB_Baseline , ''), NULLIF(EH.Left_25dB_Baseline , '')) = 'RB' THEN 'RB' ELSE NULL END AS RB_LEFT
					, CASE WHEN COALESCE(NULLIF(EH.Right_10dB_Baseline, ''), NULLIF(EH.Right_25dB_Baseline, '')) = 'RB' THEN 'RB' ELSE NULL END AS RB_RIGHT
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
					, COALESCE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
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
							, '"', ''''''), '&#x0D;', ''),'&#x09', CHAR(9)),'&#x0A;', ''), '&amp;', '&'),'&#x18;', '*'),'&gt;', '>'),'&lt;', '<'), CHAR(10), ' '), '') AS REVIEWCOMMENTS
			FROM dbo.HEARING T 
				INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = T.EMPLOYEE_ID
											AND EH.TEST_DATE = T.TEST_DATE
											AND EH.TEST_TIME = T.TEST_TIME
				LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = T.INSTRUMENT_ID 
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			WHERE T.ORG2_ID = '111016'
				AND P.EMPLOYMENT_STATUS = 'Active'
		) X

		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = 43)

		SET @FileName = (SELECT	DISTINCT 'DukeEnergy_AUDIO_'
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
			SELECT 'EXM_PARTICIPANT_ID,TEST_DATE,TEST_TIME,TEST_TYPE,TEST_NOTES,RB_LEFT,RB_RIGHT'
					+ ',LEFT_500HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,RIGHT_500HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT'
					+ ',LEFT_OSCOPE,RIGHT_OSCOPE,AUDMODEL,AUDSN,AUDCALDATE,REVIEWCOMMENTS'
			UNION ALL
			SELECT	LINE
			FROM #TMP_CDF_CURRENT

		--SELECT * FROM #DataToExport

		--=========================================================================================================================================================================
		-- Export file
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