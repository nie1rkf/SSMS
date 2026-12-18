	DECLARE @ControlID			INT			; SET @ControlID = 28
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = getdate()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)
	DECLARE @VAR_ORG9_ID		VARCHAR(12)
	DECLARE @VAR_ORG9_NAME		VARCHAR(100)

	--IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
	--BEGIN
		SELECT	@DestinationID = Destination_ID
				, @Format_ID = Format_ID
		FROM dbo.EXMCDF_Control
		WHERE ID = @ControlID

		--=========================================================================================================================================================================
		-- Insert starting record into dbo.EXMCDF_Execute_Log
		--=========================================================================================================================================================================
		--INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime)
		--	VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime)
		--SET @Execute_Log_ID = @@IDENTITY		

		--=========================================================================================================================================================================
		-- Create #TMP_CDF_CURRENT table of all records to be exported
		--=========================================================================================================================================================================
		DECLARE Cursor_ORG9 cursor FOR
			SELECT	DISTINCT PERS_ORG9_ID
			FROM dbo.EXMCDF_Generic_Audio
			WHERE PERS_ORG2_ID = '100313'
				AND YEAR(RECORD_DATE) = 2020
				and PERS_ORG9_ID = '150140'

			OPEN Cursor_ORG9
			FETCH NEXT
			FROM Cursor_ORG9
			INTO @VAR_ORG9_ID

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)    -- GDG 20190613
		BEGIN
			IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
						WHERE O.xtype IN ('U')  
							AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
			DROP TABLE #TMP_CDF_CURRENT;
			
			SELECT	'"' + COALESCE(T.EmployeeNo, '') + '","'
						+ COALESCE(T.TestDate, '') + '","'
						+ COALESCE(T.TestTime, '') + '","'
						+ COALESCE(T.EntryDate, '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.BaselineLeft), '') + '","'
						+ COALESCE(T.AudiometerName, '') + '","'
						+ COALESCE(T.AudiometerSerialNo, '') + '","'
						+ COALESCE(CONVERT(VARCHAR(10), T.AudiometerCalibrationDate), '') + '","'
						+ COALESCE(T.Examiner, '') + '","'
						+ COALESCE(T.HealthCenter, '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.Booth), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.NoiseFreePrior), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.HearProtection), '') + '","'
						+ COALESCE(T.HearingProtectionBrand, '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.ExposedToNoise), '') + '","'
						+ COALESCE(T.ExposedLevel, '') + '","'
						+ COALESCE(T.ExposedDuration, '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.L500), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.R500), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.L1000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.R1000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.L2000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.R2000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.L3000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.R3000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.L4000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.R4000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.L6000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.R6000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.L8000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.R8000), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), SendResults), '') + '","'
						+ COALESCE(LetterCode, '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), ResultsSent), '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), Recall), '') + '","'
						+ COALESCE(RecallDate, '') + '","'
						+ COALESCE(ReferTo, '') + '","'
						+ COALESCE(Notes, '') + '","'
						+ COALESCE(CONVERT(VARCHAR(2), T.BaselineRight), '')  + '"'
						AS LINE
			INTO #TMP_CDF_CURRENT
			FROM
			(
				SELECT	CO_Employee_ID										AS EmployeeNo
						, CONVERT(VARCHAR(10), RECORD_DATE, 111)			AS TestDate
						, CONVERT(VARCHAR(5), CONVERT(TIME, RECORD_TIME))	AS TestTime
						, CONVERT(VARCHAR(10), RECORD_DATE, 111)			AS EntryDate
						, CASE WHEN COALESCE(NULLIF(Left_10dB_Baseline , ''), NULLIF(Left_25dB_Baseline , '')) IN ('B', 'RB') THEN -1 ELSE 0 END AS BaselineLeft
						, NULL												AS AudiometerName
						, NULLIF(AUDSN, '')									AS AudiometerSerialNo
						, REPLACE(AUDCALDATE, '-', '/')						AS AudiometerCalibrationDate
						, CASE	WHEN CHARINDEX('|', COALESCE(TESTER, '')) = 0 AND NULLIF(Cert, '') IS NOT NULL 
								THEN COALESCE(TESTER, '') + '|' + REPLACE(Cert, '/', '') 
								ELSE COALESCE(TESTER, '') END				AS Examiner
						, NULL												AS HealthCenter
						, 0													AS Booth
						, 0													AS NoiseFreePrior
						, 1													AS HearProtection
						, NULL												AS HearingProtectionBrand
						, 0													AS ExposedToNoise
						, NULL												AS ExposedLevel
						, NULL												AS ExposedDuration
						, LEFT_500HZ										AS L500
						, RIGHT_500HZ										AS R500
						, LEFT_1KHZ											AS L1000
						, RIGHT_1KHZ										AS R1000
						, LEFT_2KHZ											AS L2000
						, RIGHT_2KHZ										AS R2000
						, LEFT_3KHZ											AS L3000
						, RIGHT_3KHZ										AS R3000
						, LEFT_4KHZ											AS L4000
						, RIGHT_4KHZ										AS R4000
						, LEFT_6KHZ											AS L6000
						, RIGHT_6KHZ										AS R6000
						, LEFT_8KHZ											AS L8000
						, RIGHT_8KHZ										AS R8000
						, 0													AS SendResults
						, NULL												AS LetterCode
						, 0													AS ResultsSent
						, 0													AS Recall
						, NULL												AS RecallDate
						, NULL												AS ReferTo
						, NULL												AS Notes
						, CASE WHEN COALESCE(NULLIF(Right_10dB_Baseline, ''), NULLIF(Right_25dB_Baseline, '')) IN ('B', 'RB') THEN -1 ELSE 0 END AS BaselineRight
				FROM dbo.EXMCDF_Generic_Audio
				WHERE PERS_ORG2_ID = '100313'
					AND YEAR(RECORD_DATE) = 2020
					AND PERS_ORG9_ID = @VAR_ORG9_ID
			) T

		--=========================================================================================================================================================================
		-- Update RECORD_COUNT record in dbo.EXMCDF_Execute_Log table
		--=========================================================================================================================================================================
		--UPDATE dbo.EXMCDF_Execute_Log
		--SET RECORD_COUNT = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT)
		--WHERE ID = @Execute_Log_ID 

		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
			SET @Path = (SELECT path + '\Cority' FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)
			SET @VAR_ORG9_NAME = (SELECT DISTINCT REPLACE(REPLACE(ORG_NAME, 'OC-', ''), ' ', '') FROM dbo.EXM_ORGINFO WHERE ORG_ID = @VAR_ORG9_ID)
			SET @FileName = (	SELECT	DISTINCT 'ExamineticsAudio' 
										+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
											+ CONVERT(VARCHAR(4), DATEPART(YEAR, GETDATE()))
											+ @VAR_ORG9_NAME
											+ '.csv')

			SET @PathAndFilename = @Path + '\' + @Filename
			--=========================================================================================================================================================================
			-- Create temp table #DataToExport with header for exporting to file
			--=========================================================================================================================================================================
			IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
				DROP TABLE #DataToExport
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
				--SELECT 'EmployeeNo,TestDate,TestTime,EntryDate,BaselineLeft,AudiometerName,AudiometerSerialNo,AudiometerCalibrationDate'
				--		+ ',Examiner,HealthCenter,Booth,NoiseFreePrior,HearProtection,HearingProtectionBrand,ExposedToNoise,ExposedLevel,ExposedDuration'
				--		+ ',L500,R500,L1000,R1000,L2000,R2000,L3000,R3000,L4000,R4000,L6000,R6000,L8000,R8000'
				--		+ ',SendResults,LetterCode,ResultsSent,Recall,RecallDate,ReferTo,Notes,BaselineRight'
				--UNION ALL
				SELECT	LINE
				FROM #TMP_CDF_CURRENT

			--	SELECT * FROM #DataToExport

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
		END
		FETCH NEXT
		FROM Cursor_ORG9
		INTO @VAR_ORG9_ID
	END

	-- Release cursor
	CLOSE Cursor_ORG9
	DEALLOCATE Cursor_ORG9
	--END