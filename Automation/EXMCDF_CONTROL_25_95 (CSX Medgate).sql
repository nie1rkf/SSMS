USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 12/17/2018
-- Description:	Stored procedure to process CSX AUDIO Test Records and send to them
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_25_95] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 25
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
		INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime)
			VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime)
		SET @Execute_Log_ID = @@IDENTITY		
		--=========================================================================================================================================================================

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
				, T.EXM_Employee_ID
				, COALESCE(T.CO_Employee_ID, '') + ','
					+  COALESCE(CONVERT(VARCHAR(10), T.TEST_DATE), '') + ','
					+  COALESCE(T.TEST_TIME, '') + ','
					+  COALESCE(CASE WHEN T.TEST_TYPE = 'QNFT' THEN 'Quantitative' ELSE 'Quailitative' END, '') + ','
					+  COALESCE(T.MASK_MAKE + '-' + T.MASK_MODEL, '') + ','
					+  COALESCE(T.MASK_SIZE, '') + ','
					+  COALESCE(CONVERT(VARCHAR(10), T.QNFT_OVERALL), '') + ','
					+  COALESCE(CASE WHEN (COALESCE(T.QNFT_NORM_BREATHING1, 0) + COALESCE(T.QNFT_DEEP_BREATHING, 0) + COALESCE(T.QNFT_TURN_HEAD, 0) + COALESCE(T.QNFT_NOD_HEAD, 0)
											+ COALESCE(T.QNFT_READING, 0) + COALESCE( T.QNFT_BENDING, 0) + COALESCE(T.QNFT_NORM_BREATHING2, 0))/7 = T.QNFT_OVERALL 
									 THEN 'REDON' ELSE 'PORTACOUNT' END, '') AS LINE
		INTO #TMP_CDF_CURRENT
		FROM dbo.EXMCDF_START_STATUS S
			INNER JOIN dbo.EXMCDF_Control C 
				INNER JOIN dbo.EXMCDF_Destination D on D.ID = C.Destination_ID
				INNER JOIN dbo.EXMCDF_Format F on F.ID = C.Format_ID
				ON C.id = S.CDF_ID
			INNER JOIN dbo.EXMCDF_Generic_Respiratory T ON T.EXM_Employee_ID = S.Employee_ID
														AND T.RECORD_DATE = S.Record_Date
														AND T.RECORD_TIME = S.Record_Time
		WHERE S.CDF_ID = @ControlID
			AND S.isLiveStartRecord = 1
			AND S.isDelayExpired = 1
			AND S.isPersDeleted = 0
			AND S.Record_Type_ID = @RecordTypeID
		ORDER BY S.Record_Type_ID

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
											+ '.csv'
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
				SELECT	'CO_Employee_ID,TEST_DATE,TEST_TIME,TEST_TYPE,MASK_MAKE_MODEL,MASK_SIZE,OVERALL_EVALUATION,PROTOCOL'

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
			-- Update End_DateTime, Execute_Status and FILENAME records in dbo.EXMCDF_EXECUTE_LOG table
			--=========================================================================================================================================================================
			UPDATE dbo.EXMCDF_EXECUTE_LOG 
			SET End_DateTime = GETDATE()
				, Execute_Status = 0
				, FILENAME = @PathAndFilename
			WHERE ID = @Execute_Log_ID
		END
	END
END
GO