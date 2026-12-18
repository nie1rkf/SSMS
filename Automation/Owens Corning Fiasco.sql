USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_28]    Script Date: 6/4/2026 1:19:29 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

	DECLARE @ControlID			INT			; SET @ControlID = 28
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)
	DECLARE @VAR_ORG9_ID		VARCHAR(12)
	DECLARE @VAR_ORG9_NAME		VARCHAR(100)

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

		SELECT	T.PERS_ORG2_ID
				, COALESCE(T.TEST_ORG9_ID, T.PERS_ORG9_ID)			AS ORG9_ID
				, T.EXM_Employee_ID									AS XID
				, T.CO_Employee_ID									AS EmployeeNo
				, CONVERT(VARCHAR(10), T.RECORD_DATE, 111)			AS TestDate
				, CONVERT(VARCHAR(5), CONVERT(TIME, T.RECORD_TIME))	AS TestTime
				, CONVERT(VARCHAR(10), T.RECORD_DATE, 111)			AS EntryDate
				, CASE WHEN COALESCE(NULLIF(T.Left_10dB_Baseline , ''), NULLIF(T.Left_25dB_Baseline , '')) IN ('B', 'RB') THEN -1 ELSE 0 END AS BaselineLeft
				, ''												AS AudiometerName
				, NULLIF(T.AUDSN, '')								AS AudiometerSerialNo
				, CONVERT(VARCHAR(10), CONVERT(DATETIME, CONVERT(DATE, REPLACE(T.AUDCALDATE, '-', '/'))), 111) AS AudiometerCalibrationDate
--				, ''												AS AudiometerCalibrationDate
				, CASE	WHEN CHARINDEX('|', COALESCE(T.TESTER, '')) = 0 AND NULLIF(Cert, '') IS NOT NULL 
						THEN COALESCE(T.TESTER, '') + '|' + REPLACE(Cert, '/', '') 
						ELSE COALESCE(T.TESTER, '') END				AS Examiner
				, ''												AS HealthCenter
				, 0													AS Booth
				, 0													AS NoiseFreePrior
				, 1													AS HearProtection
				, ''												AS HearingProtectionBrand
				, 0													AS ExposedToNoise
				, ''												AS ExposedLevel
				, ''												AS ExposedDuration
				, CASE T.LEFT_500HZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.LEFT_500HZ)	END	AS L500
				, CASE T.RIGHT_500HZ	WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.RIGHT_500HZ)	END	AS R500
				, CASE T.LEFT_1KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.LEFT_1KHZ)	END	AS L1000
				, CASE T.RIGHT_1KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.RIGHT_1KHZ)	END	AS R1000
				, CASE T.LEFT_2KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.LEFT_2KHZ)	END	AS L2000
				, CASE T.RIGHT_2KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.RIGHT_2KHZ)	END	AS R2000
				, CASE T.LEFT_3KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.LEFT_3KHZ)	END	AS L3000
				, CASE T.RIGHT_3KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.RIGHT_3KHZ)	END	AS R3000
				, CASE T.LEFT_4KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.LEFT_4KHZ)	END	AS L4000
				, CASE T.RIGHT_4KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.RIGHT_4KHZ)	END	AS R4000
				, CASE T.LEFT_6KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.LEFT_6KHZ)	END	AS L6000
				, CASE T.RIGHT_6KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.RIGHT_6KHZ)	END	AS R6000
				, CASE T.LEFT_8KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.LEFT_8KHZ)	END	AS L8000
				, CASE T.RIGHT_8KHZ		WHEN 92 THEN 'NT' WHEN 99 THEN 'NR' ELSE CONVERT(VARCHAR(2), T.RIGHT_8KHZ)	END	AS R8000
				, 0													AS SendResults
				, ''												AS LetterCode
				, 0													AS ResultsSent
				, 0													AS Recall
				, ''												AS RecallDate
				, ''												AS ReferTo
				, ''												AS Notes
				, CASE WHEN COALESCE(NULLIF(T.Right_10dB_Baseline, ''), NULLIF(T.Right_25dB_Baseline, '')) IN ('B', 'RB') THEN -1 ELSE 0 END AS BaselineRight
		INTO #TMP_CDF_CURRENT
		FROM dbo.EXMCDF_Generic_Audio T 
			inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = t.EXM_Employee_ID
								and p.EMPLOYMENT_STATUS = 'active'
		WHERE T.PERS_ORG2_ID = '100313'
			AND T.PERS_ORG9_ID = '330886'
			AND NULLIF(T.CO_Employee_ID, '') IS NOT NULL

		--=========================================================================================================================================================================
		-- Create temp table #DataToExport with header for exporting to file
		--=========================================================================================================================================================================
		DECLARE Cursor_ORG9 cursor FOR
		SELECT	DISTINCT ORG9_ID
		FROM #TMP_CDF_CURRENT

		OPEN Cursor_ORG9
		FETCH NEXT
		FROM Cursor_ORG9
		INTO @VAR_ORG9_ID

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			--=========================================================================================================================================================================
			-- Insert starting record into dbo.EXMCDF_Execute_Log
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

				SELECT	'"' + COALESCE(EmployeeNo, '') + '",'
							+ COALESCE(TestDate, '') + ','
							+ COALESCE(TestTime, '') + ','
							+ COALESCE(EntryDate, '') + ',"'
							+ COALESCE(CONVERT(VARCHAR(2), BaselineLeft), '') + '","'
							+ COALESCE(AudiometerName, '') + '","'
							+ COALESCE(AudiometerSerialNo, '') + '","'
							+ COALESCE(AudiometerCalibrationDate, '') + '","'
							+ COALESCE(Examiner, '') + '","'
							+ COALESCE(HealthCenter, '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), Booth), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), NoiseFreePrior), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), HearProtection), '') + '","'
							+ COALESCE(HearingProtectionBrand, '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), ExposedToNoise), '') + '","'
							+ COALESCE(ExposedLevel, '') + '","'
							+ COALESCE(ExposedDuration, '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), L500), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), R500), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), L1000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), R1000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), L2000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), R2000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), L3000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), R3000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), L4000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), R4000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), L6000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), R6000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), L8000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), R8000), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), SendResults), '') + '","'
							+ COALESCE(LetterCode, '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), ResultsSent), '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), Recall), '') + '",'
							+ COALESCE(RecallDate, '') + ',"'
							+ COALESCE(ReferTo, '') + '","'
							+ COALESCE(Notes, '') + '","'
							+ COALESCE(CONVERT(VARCHAR(2), BaselineRight), '')  + '"'	AS LINE
				FROM #TMP_CDF_CURRENT
				WHERE ORG9_ID = @VAR_ORG9_ID

			--	SELECT * FROM #DataToExport

			--=========================================================================================================================================================================
			-- Create @Path + '\' + @FileName = @PathAndFilename
			--=========================================================================================================================================================================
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
	
			FETCH NEXT
			FROM Cursor_ORG9
			INTO @VAR_ORG9_ID
		END

		-- Release cursor
		CLOSE Cursor_ORG9
		DEALLOCATE Cursor_ORG9
	END
