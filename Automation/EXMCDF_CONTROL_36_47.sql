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
-- Description:	Stored procedure to process BNSF To Cority AUDIO Test Records 
-- ======================================================================================================================
CREATE PROC [dbo].[EXMCDF_CONTROL_36_47] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 36
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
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
				, COALESCE([Employee.EmployeeNumber], '') + ','
					+ COALESCE([TestDate], '') + ','
					+ COALESCE([TestTime], '') + ','
					+ COALESCE([CalibratedBy], '') + ','
					+ COALESCE([HealthCenter.Code], '') + ','
					+ COALESCE([HealthCenter.Description], '') + ','
					+ COALESCE([TestType.Code], '') + ','
					+ COALESCE([HearingProtection.Code], '') + ','
					+ COALESCE([HearingProtection.Description], '') + ','
					+ COALESCE([L250], '') + ','
					+ COALESCE([L500], '') + ','
					+ COALESCE([L1000], '') + ','
					+ COALESCE([L2000], '') + ','
					+ COALESCE([L3000], '') + ','
					+ COALESCE([L4000], '') + ','
					+ COALESCE([L6000], '') + ','
					+ COALESCE([L8000], '') + ','
					+ COALESCE([L1K], '') + ','
					+ COALESCE([R250], '') + ','
					+ COALESCE([R500], '') + ','
					+ COALESCE([R1000], '') + ','
					+ COALESCE([R2000], '') + ','
					+ COALESCE([R3000], '') + ','
					+ COALESCE([R4000], '') + ','
					+ COALESCE([R6000], '') + ','
					+ COALESCE([R8000], '') + ','
					+ COALESCE([R1K], '') + ','
					+ COALESCE([OtoscopicExamLeft], '') + ','
					+ COALESCE([OtoscopicExamRight], '') + ','
					+ COALESCE([BaseLineRight], '') + ','
					+ COALESCE([BaseLineLeft], '') + ','
					+ COALESCE([Notes], '') AS LINE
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
					, RIGHT(REPLICATE('0', 8) + T.CO_Employee_ID, 8) AS [Employee.EmployeeNumber]
					, CONVERT(VARCHAR(10), T.RECORD_DATE, 101)	AS [TestDate]
					, CONVERT(VARCHAR(5), T.RECORD_TIME, 108)	AS [TestTime]
					, CASE T.SOURCE_TYPE
						WHEN 'UNIT' THEN 'VAN'
						WHEN '3RD_PARTY' THEN 'CLINIC'
						WHEN 'CLIENT' THEN 'SHOP'
						WHEN 'ONLINE' THEN 'SHOP' END			AS [CalibratedBy]
					, O.ORG_ID									AS [HealthCenter.Code]
					, T.TEST_FACILITY							AS [HealthCenter.Description]
					, T.TEST_TYPE								AS [TestType.Code]
					, T.PROTECTION_USED							AS [HearingProtection.Code]
					, T.PROTECTION_USED							AS [HearingProtection.Description]
					, CASE WHEN T.LEFT_250HZ	IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_250HZ, '')		END AS [L250]
					, CASE WHEN T.LEFT_500HZ	IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_500HZ, '')		END AS [L500]
					, CASE WHEN T.LEFT_1KHZ		IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_1KHZ, '')		END AS [L1000]
					, CASE WHEN T.LEFT_2KHZ		IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_2KHZ, '')		END AS [L2000]
					, CASE WHEN T.LEFT_3KHZ		IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_3KHZ, '')		END AS [L3000]
					, CASE WHEN T.LEFT_4KHZ		IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_4KHZ, '')		END AS [L4000]
					, CASE WHEN T.LEFT_6KHZ		IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_6KHZ, '')		END AS [L6000]
					, CASE WHEN T.LEFT_8KHZ		IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_8KHZ, '')		END AS [L8000]
					, CASE WHEN T.LEFT_1KHZRT	IN (92, 99) THEN NULL ELSE NULLIF(T.LEFT_1KHZRT, '')	END AS [L1K]
					, CASE WHEN T.RIGHT_250HZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_250HZ, '')	END AS [R250]
					, CASE WHEN T.RIGHT_500HZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_500HZ, '')	END AS [R500]
					, CASE WHEN T.RIGHT_1KHZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_1KHZ, '')		END AS [R1000]
					, CASE WHEN T.RIGHT_2KHZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_2KHZ, '')		END AS [R2000]
					, CASE WHEN T.RIGHT_3KHZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_3KHZ, '')		END AS [R3000]
					, CASE WHEN T.RIGHT_4KHZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_4KHZ, '')		END AS [R4000]
					, CASE WHEN T.RIGHT_6KHZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_6KHZ, '')		END AS [R6000]
					, CASE WHEN T.RIGHT_8KHZ	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_8KHZ, '')		END AS [R8000]
					, CASE WHEN T.RIGHT_1KHZRT	IN (92, 99) THEN NULL ELSE NULLIF(T.RIGHT_1KHZRT, '')	END AS [R1K]
					, CASE WHEN T.LEFT_OSCOPE	= 'Y' THEN 1 ELSE 0 END	AS [OtoscopicExamLeft]
					, CASE WHEN T.RIGHT_OSCOPE	= 'Y' THEN 1 ELSE 0 END	AS [OtoscopicExamRight]
					, CASE WHEN T.Right_Baseline_Eligible	= 'T' THEN 1 ELSE 0 END	AS [BaseLineRight]
					, CASE WHEN T.Left_Baseline_Eligible	= 'T' THEN 1 ELSE 0 END	AS [BaseLineLeft]
					, 'Test ID:' + CONVERT(VARCHAR(50), T.[TEST_ID])
						+ CHAR(10) + 'Record Date:' + CONVERT(VARCHAR(10), T.[RECORD_DATE], 101)
						+ CHAR(10) + 'Record Time:' + CONVERT(VARCHAR(5), T.[RECORD_TIME], 108)
						+ CHAR(10) + 'Test Notes:' +  COALESCE(NULLIF(T.[TEST_NOTES], ''), 'N/A')
						+ CHAR(10) + 'Tester/Cert:' + COALESCE(NULLIF(T.[TESTER], ''), 'N/A') AS [Notes]
				--FROM dbo.EXMCDF_Generic_Audio T
				--	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.PERS_ORG9_ID
				--WHERE PERS_ORG2_ID = '102457'
				--	AND YEAR(RECORD_DATE) = 2023
			FROM dbo.EXMCDF_START_STATUS S
				INNER JOIN dbo.EXMCDF_Generic_Audio T 
					INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.PERS_ORG9_ID
				ON T.PERS_ORG2_ID = @ORG2_ID
					AND T.EXM_Employee_ID = S.Employee_ID
					AND T.RECORD_DATE = S.Record_Date
					AND T.RECORD_TIME = S.Record_Time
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
					SELECT 'Employee.EmployeeNumber,TestDate,TestTime,CalibratedBy,HealthCenter.Code,HealthCenter.Description,TestType.Code'
							+ ',HearingProtection.Code,HearingProtection.Description,L250,L500,L1000,L2000,L3000,L4000,L6000,L8000,L1K'
							+ ',R250,R500,R1000,R2000,R3000,R4000,R6000,R8000,R1K,OtoscopicExamLeft,OtoscopicExamRight,BaseLineRight,BaseLineLeft,Notes'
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


