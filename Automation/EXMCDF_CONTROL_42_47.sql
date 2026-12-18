USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_38]    Script Date: 10/9/2025 12:04:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 10/16/2025
-- Description:	Stored procedure to process Associated Electric Cooperative (AECI) Audio Test Records and send to them.
-- ======================================================================================================================


CREATE PROC [dbo].[EXMCDF_CONTROL_42_47]
AS
BEGIN

DECLARE @ControlID			INT			; SET @ControlID = 42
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
		INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Record_Type_ID, Destination_id, Format_id, Start_DateTime)
			VALUES(@ControlID, @RecordTypeID, @DestinationID, @Format_id, @Start_DateTime)
		SET @Execute_Log_ID = @@IDENTITY		

		--=========================================================================================================================================================================
		-- Create #TMP_CDF_CURRENT table of all records to be exported
		--=========================================================================================================================================================================
		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT    S.Record_Execute_Status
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
				, T.BATCH_ID
				, T.SOURCE_TYPE
				, COALESCE(T.EXM_Employee_ID, '') + ','
					+ COALESCE(RIGHT(REPLICATE('0', 8) + T.CO_Employee_ID, 8), '') + ','
					+ COALESCE(T.LAST_NAME, '') + ','
					+ COALESCE(T.FIRST_NAME, '') + ','
					+ COALESCE(T.MIDDLE_NAME, '') + ','
					+ COALESCE(T.EMPLOYMENT_STATUS, '') + ','
					+ COALESCE(T.GENDER, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.BIRTH_DATE), 101), '') + ','
					+ COALESCE(PO9.ORG_NAME, '') + ','
					+ COALESCE(T.POSITION, '') + ','
					+ COALESCE(T.DEPT, '') + ','
					+ COALESCE(T.JOB, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.RECORD_DATE), 101), '') + ','
					+ COALESCE(T.TEST_TIME, '') + ','
					+ COALESCE(TO9.ORG_NAME, '') + ','
					+ COALESCE(CASE T.TEST_TYPE WHEN 'V' THEN 'T' WHEN 'O' THEN 'A'	ELSE T.TEST_TYPE END, '') + ','
					+ COALESCE(T.PROTECTION_USED, '') + ','
					+ COALESCE(T.NOISE_EXPOSURE, '') + ','
					+ COALESCE(T.UNPROTECTED_EXPOSURE, '') + ','
					+ COALESCE(T.TEST_NOTES, '') + ','
					+ COALESCE(T.LEFT_500HZ, '') + ','
					+ COALESCE(T.LEFT_1KHZ, '') + ','
					+ COALESCE(T.LEFT_2KHZ, '') + ','
					+ COALESCE(T.LEFT_3KHZ, '') + ','
					+ COALESCE(T.LEFT_4KHZ, '') + ','
					+ COALESCE(T.LEFT_6KHZ, '') + ','
					+ COALESCE(T.LEFT_8KHZ, '') + ','
					+ COALESCE(T.RIGHT_500HZ, '') + ','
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
					+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, T.AUDCALDATE), 101), '') + ','
					+ COALESCE(T.TESTER, '') + ','
					+ COALESCE(T.[Cert], '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), T.Right_Impairment), '') + ','
					+ COALESCE(T.Right_Baseline_Eligible, '') + ','
					+ COALESCE(CONVERT(VARCHAR(10), T.Left_Impairment), '') + ','
					+ COALESCE(T.Left_Baseline_Eligible, '') + ','
					+ COALESCE(T.Left_10dB_Baseline, '') + ','
					+ COALESCE(T.Left_25dB_Baseline, '') + ','
					+ COALESCE(T.Right_10dB_Baseline, '') + ','
					+ COALESCE(T.Right_25dB_Baseline, '') + ',' 
					+ COALESCE(T.Profile_State, '')  AS LINE
		INTO #TMP_CDF_CURRENT
/*
		FROM dbo.EXMCDF_Generic_Audio T 
			INNER JOIN dbo.EXM_ORGINFO PO9 ON PO9.ORG_ID = T.PERS_ORG9_ID
			INNER JOIN dbo.EXM_ORGINFO TO9 ON TO9.ORG_ID = T.TEST_ORG9_ID
		WHERE T.PERS_ORG2_ID = '113112'
*/
		FROM dbo.EXMCDF_START_STATUS S
			LEFT OUTER JOIN dbo.PERSONNEL P ON P.employee_id = S.Employee_ID 
			LEFT OUTER JOIN dbo.EXMCDF_Generic_Audio T 
				INNER JOIN dbo.EXM_ORGINFO PO9 ON PO9.ORG_ID = T.PERS_ORG9_ID
				INNER JOIN dbo.EXM_ORGINFO TO9 ON TO9.ORG_ID = T.TEST_ORG9_ID
					ON T.PERS_ORG2_ID = S.ORG2_id 
						AND T.EXM_EMPLOYEE_ID = S.EMPLOYEE_ID 
						AND T.RECORD_DATE = S.Record_Date 
						AND T.RECORD_TIME = S.Record_Time 
		WHERE S.CDF_ID = @ControlID
				AND S.isLiveStartRecord = 1
				AND S.isLastStartRecord = 1
				AND S.isDelayExpired = 1
				AND S.isPersDeleted = 0
				AND S.Record_Type_ID = @RecordTypeID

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

			SET @FileName = (	SELECT	'HEARING_' 
										+ CONVERT(varchar(4), DATEPART(YEAR, GETDATE()))
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
											+ '_'
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
											+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
											+ '.csv')

			SET @PathAndFilename = @Path + '\' + @Filename

		--=========================================================================================================================================================================
		-- Create temp table #DataToExport with header for exporting to file
		--=========================================================================================================================================================================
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
				SELECT 'EXM_Employee_ID,CO_Employee_ID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,EMPLOYMENT_STATUS,GENDER,BIRTH_DATE,LOCATION,POSITION,DEPT,JOB,'
						+ 'TEST_DATE,TEST_TIME,TEST_FACILITY,TEST_TYPE,PROTECTION_USED,NOISE_EXPOSURE,UNPROTECTED_EXPOSURE,TEST_NOTES,'
						+ 'LEFT_500HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,RIGHT_500HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT,'
						+ 'LEFT_VOLUME,LEFT_PEAK_PRESSURE,LEFT_ME_PRESSURE,LEFT_TYMP_TYPE,LEFT_OSCOPE,RIGHT_VOLUME,RIGHT_PEAK_PRESSURE,RIGHT_ME_PRESSURE,RIGHT_TYMP_TYPE,RIGHT_OSCOPE,'
						+ 'SRT,SDISC,SDB,AUDMAKE,AUDMODEL,AUDSN,CAHOC,AUDCALDATE,TESTER,Cert,Right_Impairment,Right_Baseline_Eligible,Left_Impairment,Left_Baseline_Eligible,'
						+ 'Left_10dB_Baseline,Left_25dB_Baseline,Right_10dB_Baseline,Right_25dB_Baseline,Profile_State'

				UNION ALL
				SELECT	LINE
				FROM #TMP_CDF_CURRENT

		--	SELECT * FROM #DataToExport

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

							, CASE WHEN isLastStartRecord = 1 THEN
									CASE WHEN Source_Type NOT IN ('3RD_PARTY', 'OTHER', 'CLIENT') THEN @PathAndFilename 
										WHEN Source_Type IN ('3RD_PARTY', 'OTHER', 'CLIENT') THEN '3RD_PARTY or OTHER or CLIENT' END
									ELSE 
								CASE WHEN isSuperseded = 1		THEN '[Superseded Record] '			ELSE '' END 
								+ CASE WHEN isPersDeleted <> 1	THEN '[Personnel Record Deleted] '  ELSE '' END 
								+ CASE WHEN ActionID = 3		THEN '[Test Record Deleted] '		ELSE '' END
								+ CASE WHEN ActionID <> 3		THEN '[Second_ID Error] '			ELSE '' END + 
								+ CASE WHEN isSuperseded <> 1 and ActionID <> 3 	THEN '[Batch_ID Error] ' ELSE '' END END AS 'FileName'
				FROM #TMP_CDF_CURRENT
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


