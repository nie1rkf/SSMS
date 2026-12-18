USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_35]    Script Date: 11/10/2023 1:08:44 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	11/10/2023
-- Description:	Stored procedure to process BNSF To Cority CLEARANCE Test Records 
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_36_177] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 36
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 177
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(250)
	DECLARE	@ORG2_ID			VARCHAR(12)	; SET @ORG2_ID = (SELECT Client_Org2 FROM dbo.EXMCDF_Control WHERE ID = @ControlID)
	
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

		SELECT	X.*
				, COALESCE(	   X.[Clearance ID], '') + ','
					+ COALESCE(X.[Employee.EmployeeNumber], '') + ','
					+ COALESCE(X.[DateRequested], '') + ','
					+ COALESCE(X.[UDFText1], '') + ','
					+ COALESCE(X.[ClearanceType.Code], '') + ','
					+ COALESCE(X.[DateClearance], '') + ','
					+ COALESCE(X.[ClearanceStatus.Code], '') + ','
					+ COALESCE(X.[TravelClearanceExpiry], '') + ','
					+ COALESCE(X.[UDFText2], '') AS LINE
		INTO #TMP_CDF_CURRENT
		FROM	  
		(
			SELECT	S.Record_Execute_Status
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
					, NULL											AS [Clearance ID]
					, RIGHT(REPLICATE('0', 8) + P.SECOND_ID, 8)		AS [Employee.EmployeeNumber]
					, CONVERT(VARCHAR(10), T.TEST_DATE, 101)		AS [DateRequested]
					, CONVERT(VARCHAR(5), T.TEST_TIME, 108)			AS [UDFText1]
					, 'RESP'										AS [ClearanceType.Code]
					, CONVERT(VARCHAR(10), T.Date_Completed, 101)	AS [DateClearance]
					, CASE	WHEN T.LEVEL_ID <= T.Target_Minimum_Level_ID AND T.LEVEL_ID IN (4, 5) AND GETDATE() + 1 <= DATEADD(YEAR, 3, T.Date_Completed) THEN 'C' 
							WHEN T.LEVEL_ID = 6 AND GETDATE() + 1 <= DATEADD(YEAR, 3, T.Date_Completed) THEN 'CPAPR' 
							ELSE 'NC' END AS [ClearanceStatus.Code]
					, CONVERT(VARCHAR(10), DATEADD(YEAR, 3, T.Date_Completed), 101)	AS [TravelClearanceExpiry]
					, 'Record Date: ' + CONVERT(VARCHAR(10), T.TEST_DATE, 101)
						+ CHAR(10) + 'Record Time: ' + CONVERT(VARCHAR(5), T.TEST_TIME, 108) AS [UDFText2]
			FROM dbo.EXMCDF_START_STATUS S
				INNER JOIN  dbo.EXM_Clearance T
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.Employee_ID
				ON S.ORG2_id = @ORG2_ID
					AND T.EMPLOYEE_ID = S.Employee_ID
					AND T.TEST_DATE = S.Record_Date
					AND T.TEST_TIME = S.Record_Time
			WHERE S.CDF_ID = @ControlID
				AND S.Record_Type_ID = @RecordTypeID
				AND S.isLiveStartRecord = 1
				AND S.isDelayExpired = 1
				AND S.isPersDeleted = 0
		) X

--		select * from #TMP_CDF_CURRENT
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

			SET @FileName = (SELECT	DISTINCT 'ExamineticsAudio_'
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
					SELECT 'Clearance ID],Employee.EmployeeNumber,DateRequested,UDFText1,ClearanceType.Code,DateClearance,ClearanceStatus.Code ,TravelClearanceExpiry,UDFText2'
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
									+ CASE WHEN isSuperseded <> 1 and ActionID <> 3 	THEN '[Batch_ID Error] '			ELSE '' END END AS 'FileName'
					FROM #TMP_CDF_CURRENT

			--=========================================================================================================================================================================
			-- Update End_DateTime, Execute_Status and FILENAME records in dbo.EXMCDF_EXECUTE_LOG table
			--=========================================================================================================================================================================
		END

		UPDATE dbo.EXMCDF_EXECUTE_LOG 
		SET End_DateTime = GETDATE()
			, Execute_Status = 0
			, FileName = @PathAndFilename
		WHERE ID = @Execute_Log_ID

	END
END
GO


