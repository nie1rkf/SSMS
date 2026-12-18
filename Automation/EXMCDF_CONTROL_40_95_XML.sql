USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:	11/14/2024
-- Description:	Stored procedure to process Union Pacific To Acuity RespFit Test Records 
-- ======================================================================================================================

alter PROC [dbo].[EXMCDF_CONTROL_40_95] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID = 40
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 95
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
	DECLARE @PARM_ExamType		VARCHAR(25)	; SET @PARM_ExamType = 'REG/RFT'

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
					, CASE	WHEN LHI.Ref_str IS NOT NULL OR B.SOURCE_TYPE LIKE '%CLIENT%' OR B.SOURCE_TYPE LIKE '%3RD_PARTY%' THEN 'LHI' 
							WHEN B.SOURCE_TYPE LIKE '%UNIT%' OR B.SOURCE_TYPE LIKE '%EXAMINETICS%' then 'Examinetics'
							WHEN B.SOURCE_TYPE like '%UNIT%' THEN 'OHN' ELSE 'OHN' END AS PerformedBy
					, S.Employee_ID AS XID
					, RIGHT(REPLICATE('0', 8) + P.SECOND_ID, 8) AS CO_Employee_ID
					, COALESCE(LHI.Ref_str, '')		AS ExamID
					, B.WO_NO						AS OrderID
					, R.TEST_TYPE					AS TestType
					, CONVERT(DATE, S.Record_Date)	AS ExamDate
					, CONVERT(VARCHAR(8), CONVERT(TIME, S.Record_Date))	AS ExamTime
					, R.QNFT_OVERALL
					, CASE	WHEN CHARINDEX('QLFT', R.TEST_TYPE) > 0  THEN 
							CASE WHEN R.QLFT_OVERALL = 'T' THEN 'PASS' 
								WHEN R.QLFT_OVERALL IS NULL AND EO.use_owner = 0 THEN 'TNP' -- Test Not Performed
								ELSE 'FAIL' END 
							ELSE 
							CASE WHEN R.QNFT_OVERALL >= 500 OR (R.QNFT_OVERALL >= 100 AND PPE.T2 = 'H') THEN 'PASS' 
								WHEN R.QNFT_OVERALL IS NULL AND EO.use_owner = 0 THEN 'TNP' -- Test Not Performed
								ELSE 'FAIL' END 
							END AS FINAL_OVERALL
					, PPE.T0 AS MASKMAKE
					, PPE.T1 AS MASKMODEL
					, PPE.T2 AS MASKTYPE
					, PPE.L0 AS MASKSIZE
				FROM dbo.EXMCDF_START_STATUS S
					INNER JOIN dbo.RESPFIT R
							INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
							INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.EMPLOYEE_ID
							INNER JOIN dbo.PPE ON PPE.PPE_ID = R.PPE_ID
							LEFT OUTER JOIN dbo.EXM_OptionsXref EX 
								INNER JOIN dbo.EXM_Options EO ON EO.option_type = EX.option_type
															AND EO.option_id = EX.option_id
															AND EO.option_type IN ('QCS', 'QCS_FIT')
															AND EO.use_owner = 0
											ON EX.EMPLOYEE_ID = R.EMPLOYEE_ID
												AND EX.TEST_DATE = R.START_DATE
												AND EX.TEST_TIME = R.START_TIME
												AND EX.table_ref = 'RESPFIT'
						ON R.EMPLOYEE_ID = S.Employee_ID
						AND R.START_DATE = S.Record_Date
						AND R.START_TIME = S.Record_Time
					LEFT OUTER JOIN dbo.EXM_VendorTestRef LHI ON LHI.EMPLOYEE_ID = S.Employee_ID 
														AND LHI.RECORD_DATE = S.RECORD_DATE
														AND LHI.RECORD_TIME = S.RECORD_TIME 
														AND LHI.RefType_ID = 1
				WHERE S.CDF_ID = @ControlID
					AND S.Record_Type_ID = @RecordTypeID
					AND S.isLiveStartRecord = 1
					AND S.isLastStartRecord = 1
					AND S.isDelayExpired = 1
					AND S.isPersDeleted = 0
					AND S.isTerminal = 0
					AND S.Record_Date >= S.Start_Date
		) X

		--	select * from #TMP_CDF_CURRENT

		IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
		BEGIN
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
						, HA.START_DATE AS TEST_DATE
						, HA.START_TIME AS TEST_TIME
						, HA.PAGE_ID
						, HA.FILE_SOURCE 
						, HA.DESCRIPTION
				FROM dbo.RESPFITATTCH HA
					INNER JOIN #TMP_CDF_CURRENT S ON S.XID = HA.EMPLOYEE_ID
											AND S.Record_Date = HA.START_DATE
											AND S.Record_Time = HA.START_TIME
											AND S.Record_Type_ID = @RecordTypeID
											AND S.START_RECORD_ID = (SELECT MAX(S1.START_RECORD_ID) 
																	FROM #TMP_CDF_CURRENT S1 
																	WHERE S1.XID = S.XID
																		AND S1.Record_Date = S.Record_Date
																		AND S1.Record_Time = S.Record_Time
																		AND S1.Record_Type_ID = S.Record_Type_ID) 
				WHERE HA.DESCRIPTION IN ('RespFit Test Card')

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
		
		--SELECT * FROM ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB;

		--=========================================================================================================================================================================
		-- Create XML Files
		--=========================================================================================================================================================================
			DECLARE @START_RECORD_ID	INT
			DECLARE @isPersDeleted		INT
			DECLARE @isSuperseded		INT
			DECLARE @isLastStartRecord	INT
			DECLARE @ActionID			INT
			DECLARE @PerformedBy		VARCHAR(25)
			DECLARE @CO_Employee_ID		VARCHAR(25)
			DECLARE @ExamID				VARCHAR(25)
			DECLARE @OrderID			VARCHAR(25)
			DECLARE @TestType			VARCHAR(25)
			DECLARE @ExamDate			VARCHAR(10)
			DECLARE @ExamTime			VARCHAR(8)
			DECLARE @QNFT_OVERALL		VARCHAR(10)
			DECLARE @FINAL_OVERALL		VARCHAR(10)
			DECLARE @MASKMAKE			VARCHAR(40)
			DECLARE @MASKMODEL			VARCHAR(40)
			DECLARE @MASKTYPE			VARCHAR(20)
			DECLARE @MASKSIZE			VARCHAR(20)

		DECLARE Cursor_ExamResults CURSOR FOR
			SELECT	DISTINCT S.START_RECORD_ID, S.isPersDeleted, S.isSuperseded, S.isLastStartRecord, S.ActionID
					, S.PerformedBy, S.CO_Employee_ID, S.ExamID, S.OrderID, S.TestType, S.ExamDate, S.ExamTime
					, S.QNFT_OVERALL, S.FINAL_OVERALL, S.MASKMAKE, S.MASKMODEL, S.MASKTYPE, S.MASKSIZE
			FROM #TMP_CDF_CURRENT S
			WHERE S.START_RECORD_ID = (	SELECT MAX(S1.START_RECORD_ID) 
										FROM #TMP_CDF_CURRENT S1 
										WHERE S1.XID = S.XID
											AND S1.Record_Date = S.Record_Date
											AND S1.Record_Time = S.Record_Time
											AND S1.Record_Type_ID = S.Record_Type_ID) 
			ORDER BY S.START_RECORD_ID

			OPEN Cursor_ExamResults
			FETCH NEXT 
			FROM Cursor_ExamResults 
			INTO @START_RECORD_ID, @isPersDeleted, @isSuperseded, @isLastStartRecord, @ActionID
				, @PerformedBy, @CO_Employee_ID, @ExamID, @OrderID, @TestType, @ExamDate, @ExamTime
				, @QNFT_OVERALL, @FINAL_OVERALL, @MASKMAKE, @MASKMODEL, @MASKTYPE, @MASKSIZE

			WHILE @@FETCH_STATUS = 0 
			BEGIN
	
			--=========================================================================================================================================================================
			-- Create @Path + '\' + @FileName = @PathAndFilename
			--=========================================================================================================================================================================
				SET @FILECOUNT	= @FILECOUNT + 1
				SET @Path		= (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)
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
				SET @PathAndFilename = @Path + '\' + @Filename

				SET  @ExamResults_XML = (SELECT (
											SELECT	'EXAMINETICS'	AS 'Source'
													, (SELECT @PerformedBy	AS 'PerformedBy'
															, @CO_Employee_ID AS 'EmployeeID'
															, ''			AS 'ExamID'
															, @OrderID		AS 'OrderID'
															, @PARM_ExamType AS 'ExamType'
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
																	SELECT	'QNFT' AS TestID, @QNFT_OVERALL AS TestValue
																	UNION ALL
																	SELECT	'RESPFIT' AS TestID, @FINAL_OVERALL AS TestValue
																	UNION ALL
																	SELECT	'RESPMAK' AS TestID, @MASKMAKE AS TestValue
																	UNION ALL
																	SELECT	'RESPMOD' AS TestID, @MASKMODEL AS TestValue
																	UNION ALL
																	SELECT	'RESPTYP' AS TestID, @MASKTYPE AS TestValue
																	UNION ALL
																	SELECT	'RESPSIZ' AS TestID, @MASKSIZE AS TestValue
																) Test 	
																FOR XML PATH('Test'), TYPE
												
															) FOR XML PATH('Tests'), TYPE)
															, ''			AS 'Restrictions'

														--========================================================================
														-- Documents
														--========================================================================
															--, ''			AS 'Documents'
															, (SELECT
																(	SELECT	IA.ImageData AS 'Image' 
																			, 'Physical Exam' AS 'DocumentType'
 																			, 'RespFit' AS 'PhysicalType'
																	FROM ##TMP_IMAGE80D24B09CE8F4EA9AB34A8FD2C7D56AB IA
																	WHERE IA.RECORD_ID = @START_RECORD_ID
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
				FROM Cursor_ExamResults
				INTO @START_RECORD_ID, @isPersDeleted, @isSuperseded, @isLastStartRecord, @ActionID
					, @PerformedBy, @CO_Employee_ID, @ExamID, @OrderID, @TestType, @ExamDate, @ExamTime
					, @QNFT_OVERALL, @FINAL_OVERALL, @MASKMAKE, @MASKMODEL, @MASKTYPE, @MASKSIZE
			END

			-- Release cursor
			CLOSE Cursor_ExamResults
			DEALLOCATE Cursor_ExamResults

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