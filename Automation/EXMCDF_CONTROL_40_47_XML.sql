USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	11/14/2024
-- Description:	Stored procedure to process Union Pacific To Acuity AUDIO Test Records 
-- ======================================================================================================================
alter PROC [dbo].[EXMCDF_CONTROL_40_47] 
AS
BEGIN
	DECLARE @ControlID			INT			; SET @ControlID = 40
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 47
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(250)
	DECLARE	@ORG2_ID			VARCHAR(12)	; SET @ORG2_ID = (SELECT Client_Org2 FROM dbo.EXMCDF_Control WHERE ID = @ControlID)

	DECLARE @ExamResults_XML	XML
	DECLARE @FILECOUNT			INT			; SET @FILECOUNT = 0 
	DECLARE @RC					INT			; SET @RC = 0 
	DECLARE @PARM_XMLFile		VARCHAR(MAX)
	DECLARE @PARM_result_code	INT
	DECLARE @PARM_result_msg	VARCHAR(2000)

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

		SELECT *
		INTO #TMP_CDF_CURRENT
		FROM
		(
			SELECT	DISTINCT S.Record_Execute_Status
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
					, CASE	WHEN LHI.Ref_str IS NOT NULL OR T.SOURCE_TYPE LIKE '%CLIENT%' OR T.SOURCE_TYPE LIKE '%3RD_PARTY%' THEN 'LHI' 
							WHEN T.SOURCE_TYPE LIKE '%UNIT%' OR T.SOURCE_TYPE LIKE '%EXAMINETICS%' then 'Examinetics'
							WHEN T.SOURCE_TYPE like '%UNIT%' THEN 'OHN' ELSE 'OHN' END AS PerformedBy
					, S.Employee_ID AS XID
					, RIGHT(REPLICATE('0', 8) + T.CO_Employee_ID, 8) AS CO_Employee_ID
					, T.WO_NO						AS OrderID
					, T.TEST_TYPE					AS TestType
					, CONVERT(DATE, T.RECORD_DATE)	AS ExamDate
					, CONVERT(VARCHAR(8), CONVERT(TIME, T.RECORD_TIME))	AS ExamTime
					, T.LEFT_500HZ	AS L500
					, T.LEFT_1KHZ	AS L1000
					, T.LEFT_2KHZ	AS L2000
					, T.LEFT_3KHZ	AS L3000
					, T.LEFT_4KHZ	AS L4000
					, T.LEFT_6KHZ	AS L6000
					, T.LEFT_8KHZ	AS L8000
					, T.RIGHT_500HZ	AS R500
					, T.RIGHT_1KHZ	AS R1000
					, T.RIGHT_2KHZ	AS R2000
					, T.RIGHT_3KHZ	AS R3000
					, T.RIGHT_4KHZ	AS R4000
					, T.RIGHT_6KHZ	AS R6000
					, T.RIGHT_8KHZ	AS R8000
				FROM dbo.EXMCDF_START_STATUS S
					INNER JOIN dbo.EXMCDF_Generic_Audio T 
						INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.PERS_ORG2_ID
					ON T.PERS_ORG2_ID = @ORG2_ID
						AND T.EXM_Employee_ID = S.Employee_ID
						AND T.RECORD_DATE = S.Record_Date
						AND T.RECORD_TIME = S.Record_Time
					LEFT OUTER JOIN dbo.EXM_VendorTestRef LHI ON LHI.EMPLOYEE_ID = S.Employee_ID 
														AND LHI.RECORD_DATE = S.RECORD_DATE
														AND LHI.RECORD_TIME = S.RECORD_TIME 
														AND LHI.RefType_ID = 2
				WHERE S.CDF_ID = @ControlID
					AND S.Record_Type_ID = @RecordTypeID
					AND S.isLiveStartRecord = 1
					AND S.isLastStartRecord = 1
					AND S.isDelayExpired = 1
					AND S.isPersDeleted = 0
					AND S.isTerminal = 0
					AND S.Record_Date >= S.Start_Date
					AND T.WO_NO IS NOT NULL
		) X

		--select * from #TMP_CDF_CURRENT order by Log_DateTime desc
		--=========================================================================================================================================================================
		-- Create XML Files
		--=========================================================================================================================================================================
		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
			DECLARE @START_RECORD_ID	INT
			DECLARE @isPersDeleted		INT
			DECLARE @isSuperseded		INT
			DECLARE @isLastStartRecord	INT
			DECLARE @ActionID			INT
			DECLARE @PerformedBy		VARCHAR(25)
			DECLARE @XID				VARCHAR(25)
			DECLARE @CO_Employee_ID		VARCHAR(25)
			DECLARE @OrderID			VARCHAR(25)
			DECLARE @TestType			VARCHAR(25)
			DECLARE @ExamDate			VARCHAR(10)
			DECLARE @ExamTime			VARCHAR(8)
			DECLARE @L500				INT
			DECLARE @L1000				INT
			DECLARE @L2000				INT
			DECLARE @L3000				INT
			DECLARE @L4000				INT
			DECLARE @L6000				INT
			DECLARE @L8000				INT
			DECLARE @R500				INT
			DECLARE @R1000				INT
			DECLARE @R2000				INT
			DECLARE @R3000				INT
			DECLARE @R4000				INT
			DECLARE @R6000				INT
			DECLARE @R8000				INT

			--=========================================================================================================================================================================
			-- Create XML Files for REG/AUDIO ExamType
			--=========================================================================================================================================================================
			DECLARE Cursor_AUDIO CURSOR FOR
				SELECT	DISTINCT S.START_RECORD_ID, S.isPersDeleted, S.isSuperseded, S.isLastStartRecord, S.ActionID
						, S.PerformedBy, S.CO_Employee_ID, S.OrderID, S.TestType, S.ExamDate, S.ExamTime
						, S.L500, S.L1000, S.L2000, S.L3000, S.L4000, S.L6000, S.L8000, S.R500, S.R1000, S.R2000, S.R3000, S.R4000, S.R6000, S.R8000
				FROM #TMP_CDF_CURRENT S
				WHERE S.START_RECORD_ID = (	SELECT MAX(S1.START_RECORD_ID) 
											FROM #TMP_CDF_CURRENT S1 
											WHERE S1.XID = S.XID
												AND S1.Record_Date = S.Record_Date
												AND S1.Record_Time = S.Record_Time
												AND S1.Record_Type_ID = S.Record_Type_ID) 
				ORDER BY S.START_RECORD_ID

			OPEN Cursor_AUDIO
			FETCH NEXT 
			FROM Cursor_AUDIO 
			INTO @START_RECORD_ID, @isPersDeleted, @isSuperseded, @isLastStartRecord, @ActionID
				, @PerformedBy, @CO_Employee_ID, @OrderID, @TestType, @ExamDate, @ExamTime
				, @L500, @L1000, @L2000, @L3000, @L4000, @L6000, @L8000, @R500, @R1000, @R2000, @R3000, @R4000, @R6000, @R8000

			WHILE @@FETCH_STATUS = 0 
			BEGIN
				--=========================================================================================================================================================================
				-- Create @Path + '\' + @FileName
				--=========================================================================================================================================================================
				SET @FILECOUNT	= @FILECOUNT + 1
				SET @Path		= (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID) + '\XML'
				SET @Filename	= 'UnionPacific_ExamResults_'	+ CONVERT(VARCHAR(4), DATEPART(YEAR, GETDATE()))
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(3), DATEPART(MILLISECOND, GETDATE())), 3)
																+ '_' 
																+ RIGHT('00000' + CONVERT(VARCHAR(5), @FILECOUNT), 5)
																+ '.xml'
				SET  @ExamResults_XML = (SELECT (
											SELECT	'EXAMINETICS'	AS 'Source'
													, (SELECT @PerformedBy	AS 'PerformedBy'
															, @CO_Employee_ID AS 'EmployeeID'
															, ''			AS 'ExamID'
															, @OrderID		AS 'OrderID'
															, 'REG/AUDIO'	AS 'ExamType'
															, @TestType		AS 'TestType'
															, ''			AS 'CertExprDate'
															, 'PASS'		AS 'Result'
															, @ExamDate		AS 'ExamDate'
															, @ExamTime		AS 'ExamTime'
															, ''			AS 'DeferralCodes'
															, ''			AS 'ExamNotes'
															, (	SELECT (
																SELECT	TestID
																		, TestValue
																FROM
																(
																	SELECT	'L500' AS TestID, @L500 AS TestValue
																	UNION ALL
																	SELECT	'L1000' AS TestID, @L1000 AS TestValue
																	UNION ALL
																	SELECT	'L2000' AS TestID, @L2000 AS TestValue
																	UNION ALL
																	SELECT	'L3000' AS TestID, @L3000 AS TestValue
																	UNION ALL
																	SELECT	'L4000' AS TestID, @L4000 AS TestValue
																	UNION ALL
																	SELECT	'L6000' AS TestID, @L6000 AS TestValue
																	UNION ALL
																	SELECT	'L8000' AS TestID, @L8000 AS TestValue
																	UNION ALL
																	SELECT	'R500' AS TestID, @R500 AS TestValue
																	UNION ALL
																	SELECT	'R1000' AS TestID, @R1000 AS TestValue
																	UNION ALL
																	SELECT	'R2000' AS TestID, @R2000 AS TestValue
																	UNION ALL
																	SELECT	'R3000' AS TestID, @R3000 AS TestValue
																	UNION ALL
																	SELECT	'R4000' AS TestID, @R4000 AS TestValue
																	UNION ALL
																	SELECT	'R6000' AS TestID, @R6000 AS TestValue
																	UNION ALL
																	SELECT	'R8000' AS TestID, @R8000 AS TestValue
																) Test 	
																FOR XML PATH('Test'), TYPE
												
															) FOR XML PATH('Tests'), TYPE)
															, ''			AS 'Restrictions'
															, ''			AS 'Documents'
														FOR	XML PATH('ExamResult'),	TYPE
													)
													, 'No'			AS 'Override'
												FOR XML PATH('ExamResults')) AS LINE
										)

				SET @PARM_XMLFile =   '<?xml version="1.0" encoding="UTF-8"?>' 
									+ CHAR(13) + CHAR(10) 
									+ REPLACE(REPLACE(CONVERT(VARCHAR(MAX), @ExamResults_XML), '<ExamResults>', '<ns0:ExamResults xmlns:ns0="URN:COM.UPRR.HSC-EXAMRESULTS_STATUS">'), '</ExamResults>', '</ns0:ExamResults>')
												
				EXECUTE @RC = [dbo].[dba_WriteStringToFile] 
						@Path
						,@Filename
						,@PARM_XMLFile
						,@PARM_result_code OUTPUT
						,@PARM_result_msg OUTPUT

			--=========================================================================================================================================================================
			-- Insert records into dbo.EXMCDF_Record_Log table
			--=========================================================================================================================================================================
			INSERT INTO dbo.EXMCDF_Record_Log (Execute_Log_ID, Record_id, Record_Execute_Status, FileName) 
				VALUES (@Execute_Log_ID
						, @START_RECORD_ID

						, CASE	WHEN @isPersDeleted = 1 
									AND @isSuperseded <> 1
									AND @isLastStartRecord = 1	-- LAST ACTION for Respfit Batch or clearance. 
								THEN 0 ELSE 
									CASE WHEN @isPersDeleted <> 1	THEN 1 ELSE 0 END	-- Personnel Record is Missing
									+ CASE WHEN @ActionID = 3		THEN 2 ELSE 0 END	-- Test Record was deleted
									+ CASE WHEN @ActionID <> 3		THEN 4 ELSE 0 END	-- Second_ID is not populated or is a duplicate, keep trying
									+ CASE WHEN @isSuperseded = 1	THEN 8 ELSE 0 END 	-- Superseded record...
									+ CASE WHEN @isSuperseded <> 1 AND @ActionID <> 3	THEN 16 ELSE 0 END	-- Missing Batch_id...
								END 
							, @Filename)	

				SET @Filename = NULL
	
				FETCH NEXT
				FROM Cursor_AUDIO
				INTO @START_RECORD_ID, @isPersDeleted, @isSuperseded, @isLastStartRecord, @ActionID
					, @PerformedBy, @CO_Employee_ID, @OrderID, @TestType, @ExamDate, @ExamTime
					, @L500, @L1000, @L2000, @L3000, @L4000, @L6000, @L8000, @R500, @R1000, @R2000, @R3000, @R4000, @R6000, @R8000
			END

			-- Release cursor
			CLOSE Cursor_AUDIO
			DEALLOCATE Cursor_AUDIO

			--=========================================================================================================================================================================
			-- Create XML Files for REG/AUDIONOTIF ExamType
			--=========================================================================================================================================================================
			--=========================================================================================================================================================================
			-- Create ###TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB table for Image BLOBS
			--=========================================================================================================================================================================
			IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
						WHERE O.xtype IN ('U')  
							AND O.id = object_id(N'tempdb..##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB'))
			DROP TABLE ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB;

			CREATE TABLE ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB
			(
				RECORD_ID			BIGINT
				, Record_Type_ID	INT
				, EMPLOYEE_ID		VARCHAR(25)
				, TEST_DATE			DATETIME
				, TEST_TIME			DATETIME
				, PAGE_ID			VARCHAR(5)
				, FILE_SOURCE		VARCHAR(2000)
				, DESCRIPTION		VARCHAR(50)
				, ImageData			varbinary(MAX)
			)

			INSERT INTO ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB (RECORD_ID, Record_Type_ID, EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, FILE_SOURCE, DESCRIPTION)
				SELECT	S.START_RECORD_ID
						, S.Record_Type_ID
						, HA.EMPLOYEE_ID
						, HA.TEST_DATE
						, HA.TEST_TIME
						, HA.PAGE_ID
						, HA.FILE_SOURCE 
						, HA.DESCRIPTION
				FROM dbo.HEARATTCH HA
					INNER JOIN #TMP_CDF_CURRENT S ON S.XID = HA.EMPLOYEE_ID
											AND S.Record_Date = HA.TEST_DATE
											AND S.Record_Time = HA.TEST_TIME
											AND S.Record_Type_ID = @RecordTypeID
											AND S.START_RECORD_ID = (SELECT MAX(S1.START_RECORD_ID) 
																	FROM #TMP_CDF_CURRENT S1 
																	WHERE S1.XID = S.XID
																		AND S1.Record_Date = S.Record_Date
																		AND S1.Record_Time = S.Record_Time
																		AND S1.Record_Type_ID = S.Record_Type_ID) 
				WHERE HA.DESCRIPTION IN ('Salux Signed Audio Notification', 'Audio Notification Graph', 'Audiology Review')

			DECLARE @SQLCMD			VARCHAR(MAX)
			DECLARE @MissingImages	BIT	; SET @MissingImages = 0
			DECLARE @imagepath		VARCHAR(2000)

			DECLARE Cursor_ImageList CURSOR FOR
				SELECT FILE_SOURCE
				FROM ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB

				OPEN Cursor_ImageList

				FETCH FROM Cursor_ImageList
				INTO @ImagePath 

				WHILE @@Fetch_status = 0 
				BEGIN
					BEGIN TRY
						SET @SQLCMD = 'UPDATE ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB 
										SET ImageData = (SELECT BulkColumn 
														 FROM OPENROWSET(BULK N''' + @ImagePath + ''', SINGLE_BLOB) AS Document)
										WHERE FILE_SOURCE = ''' + @ImagePath + ''''

						EXEC (@SQLCMD)
					END TRY
					BEGIN CATCH
						SET @MissingImages = 1 						
					END CATCH

					FETCH NEXT FROM Cursor_ImageList
					INTO @ImagePath 
				END

			CLOSE Cursor_ImageList
			DEALLOCATE Cursor_ImageList

			DECLARE Cursor_AUDIONOTIF CURSOR FOR
				SELECT	DISTINCT S.START_RECORD_ID, S.PerformedBy, S.XID, S.CO_Employee_ID, S.OrderID, S.TestType, S.ExamDate, S.ExamTime
				FROM #TMP_CDF_CURRENT S
				WHERE S.START_RECORD_ID = (	SELECT MAX(S1.START_RECORD_ID) 
											FROM #TMP_CDF_CURRENT S1 
											WHERE S1.XID = S.XID
												AND S1.Record_Date = S.Record_Date
												AND S1.Record_Time = S.Record_Time
												AND S1.Record_Type_ID = S.Record_Type_ID) 
				ORDER BY S.CO_Employee_ID

			OPEN Cursor_AUDIONOTIF
			FETCH NEXT 
			FROM Cursor_AUDIONOTIF
			INTO @START_RECORD_ID, @PerformedBy, @XID, @CO_Employee_ID, @OrderID, @TestType, @ExamDate, @ExamTime

			WHILE @@FETCH_STATUS = 0 
			BEGIN
				--=========================================================================================================================================================================
				-- Create @Path + '\' + @FileName
				--=========================================================================================================================================================================
				SET @FILECOUNT	= @FILECOUNT + 1
				SET @Path		= (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID) + '\XML'
				SET @Filename	= 'UnionPacific_ExamResults_'	+ CONVERT(VARCHAR(4), DATEPART(YEAR, GETDATE()))
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
																+ RIGHT('00' + CONVERT(VARCHAR(3), DATEPART(MILLISECOND, GETDATE())), 3)
																+ '_' 
																+ RIGHT('00000' + CONVERT(VARCHAR(5), @FILECOUNT), 5)
																+ '.xml'

				SET @ExamResults_XML = (SELECT (
											SELECT	'EXAMINETICS'	AS 'Source'
													, (SELECT @PerformedBy	AS 'PerformedBy'
															, @CO_Employee_ID AS 'EmployeeID'
															, ''			AS 'ExamID'
															, @OrderID		AS 'OrderID'
															, 'REG/AUDIONOTIF' AS 'ExamType'
															, @TestType		AS 'TestType'
															, ''			AS 'CertExprDate'
															, 'PASS'		AS 'Result'
															, @ExamDate		AS 'ExamDate'
															, @ExamTime		AS 'ExamTime'
															, ''			AS 'DeferralCodes'
															, ''			AS 'ExamNotes'
															, ''			AS 'Tests'
															, ''			AS 'Restrictions'
														--========================================================================
														-- Documents
														--========================================================================
															--, ''			AS 'Documents'
															, (SELECT
																(	SELECT	IA.ImageData AS 'Image' 
																			, 'Physical Exam' AS 'DocumentType'
 																			, 'Hearing' AS 'PhysicalType'
																	FROM ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB IA
																	WHERE IA.RECORD_ID = @START_RECORD_ID
																		AND IA.EMPLOYEE_ID = @XID
																		AND IA.TEST_DATE = CONVERT(DATETIME, CONVERT(DATE, @ExamDate))
																		AND IA.TEST_TIME = CONVERT(DATETIME, @ExamTime)
																	FOR XML PATH ('Document'), TYPE, BINARY BASE64)
																FOR XML PATH('Documents'), TYPE)
														--========================================================================
														-- End Documents
														--========================================================================
														FOR	XML PATH('ExamResult'),	TYPE
													)
													, 'No'			AS 'Override'
												FOR XML PATH('ExamResults')) AS LINE
										)

				SET @PARM_XMLFile =   '<?xml version="1.0" encoding="UTF-8"?>' 
									+ CHAR(13) + CHAR(10) 
									+ REPLACE(REPLACE(CONVERT(VARCHAR(MAX), @ExamResults_XML), '<ExamResults>', '<ns0:ExamResults xmlns:ns0="URN:COM.UPRR.HSC-EXAMRESULTS_STATUS">'), '</ExamResults>', '</ns0:ExamResults>')
												
				EXECUTE @RC = [dbo].[dba_WriteStringToFile] 
						@Path
						,@Filename
						,@PARM_XMLFile
						,@PARM_result_code OUTPUT
						,@PARM_result_msg OUTPUT

				SET @Filename = NULL
	
				FETCH NEXT
				FROM Cursor_AUDIONOTIF
				INTO @START_RECORD_ID, @PerformedBy, @XID, @CO_Employee_ID, @OrderID, @TestType, @ExamDate, @ExamTime
			END

			-- Release cursor
			CLOSE Cursor_AUDIONOTIF
			DEALLOCATE Cursor_AUDIONOTIF
		END
		
		UPDATE dbo.EXMCDF_EXECUTE_LOG 
		SET End_DateTime = GETDATE()
			, Record_Count = (SELECT COUNT(*) FROM #TMP_CDF_CURRENT)
			, Execute_Status = 0
			, FileName = '-'
		WHERE ID = @Execute_Log_ID

	END
END
GO