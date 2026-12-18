USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
/*
-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	2/18/2020
-- Description:	Stored procedure to process Owens Corning AUDIO Test Records and send to them
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_28] 
AS
BEGIN
*/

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

		--SELECT	S.Record_Execute_Status LS
		--		, S.START_RECORD_ID
		--		, S.Record_Date
		--		, S.Record_Time
		--		, S.ItemReference
		--		, S.ORG2_id
		--		, S.Record_Type_ID
		--		, S.ActionID
		--		, S.Log_DateTime
		--		, S.Log_UserName
		--		, S.isPersDeleted
		--		, S.isSuperseded
		--		, S.isLastStartRecord
		SELECT  T.CO_Employee_ID									AS EmployeeNo
				, T.PERS_ORG9_ID									AS ORG9_ID
				, CONVERT(VARCHAR(10), T.RECORD_DATE, 111)			AS TestDate
				, CONVERT(VARCHAR(5), CONVERT(TIME, T.RECORD_TIME))	AS TestTime
				, CONVERT(VARCHAR(10), T.RECORD_DATE, 111)			AS EntryDate
				, CASE WHEN COALESCE(NULLIF(T.Left_10dB_Baseline , ''), NULLIF(T.Left_25dB_Baseline , '')) IN ('B', 'RB') THEN -1 ELSE 0 END AS BaselineLeft
				, ''												AS AudiometerName
				, NULLIF(T.AUDSN, '')								AS AudiometerSerialNo
				, CONVERT(VARCHAR(10), REPLACE(T.AUDCALDATE, '-', '/'), 111)	AS AudiometerCalibrationDate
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
		WHERE T.PERS_ORG2_ID = '100313'
			AND YEAR(T.RECORD_DATE) >= 2018
			--AND T.PERS_ORG9_ID = '150140'
		--FROM dbo.EXMCDF_START_STATUS S
		--	INNER JOIN dbo.EXMCDF_Generic_Audio T ON T.EXM_EMPLOYEE_ID = S.EMPLOYEE_ID 
		--										AND T.RECORD_DATE = S.Record_Date 
		--										AND T.RECORD_TIME = S.Record_Time 
		--WHERE S.CDF_ID = 28
		--	AND S.isLiveStartRecord = 1
		--	AND S.isLastRecordLogForStart = 1
		--	AND S.isDelayExpired = 1
		--	AND S.isPersDeleted = 0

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
		/*
			INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime)
				VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime)
			SET @Execute_Log_ID = @@IDENTITY		
		*/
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

				SELECT	COALESCE(EmployeeNo, '') + ','
							+ COALESCE(TestDate, '') + ','
							+ COALESCE(TestTime, '') + ','
							+ COALESCE(EntryDate, '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), BaselineLeft), '') + ','
							+ COALESCE(AudiometerName, '') + ','
							+ COALESCE(AudiometerSerialNo, '') + ','
							+ COALESCE(CONVERT(VARCHAR(10), AudiometerCalibrationDate), '') + ','
							+ COALESCE(Examiner, '') + ','
							+ COALESCE(HealthCenter, '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), Booth), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), NoiseFreePrior), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), HearProtection), '') + ','
							+ COALESCE(HearingProtectionBrand, '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), ExposedToNoise), '') + ','
							+ COALESCE(ExposedLevel, '') + ','
							+ COALESCE(ExposedDuration, '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), L500), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), R500), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), L1000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), R1000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), L2000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), R2000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), L3000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), R3000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), L4000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), R4000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), L6000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), R6000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), L8000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), R8000), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), SendResults), '') + ','
							+ COALESCE(LetterCode, '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), ResultsSent), '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), Recall), '') + ','
							+ COALESCE(RecallDate, '') + ','
							+ COALESCE(ReferTo, '') + ','
							+ COALESCE(Notes, '') + ','
							+ COALESCE(CONVERT(VARCHAR(2), BaselineRight), '')  + ''	AS LINE
				FROM #TMP_CDF_CURRENT
				WHERE ORG9_ID = @VAR_ORG9_ID

/*
			--=========================================================================================================================================================================
			-- Update RECORD_COUNT record in dbo.EXMCDF_Execute_Log table
			--=========================================================================================================================================================================
			UPDATE dbo.EXMCDF_Execute_Log
			SET RECORD_COUNT = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT WHERE ORG9_ID = @VAR_ORG9_ID)
			WHERE ID = @Execute_Log_ID 
*/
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
				WHERE ORG9_ID = @VAR_ORG9_ID
*/
			FETCH NEXT
			FROM Cursor_ORG9
			INTO @VAR_ORG9_ID
		END

		-- Release cursor
		CLOSE Cursor_ORG9
		DEALLOCATE Cursor_ORG9
	END
--END
--GO