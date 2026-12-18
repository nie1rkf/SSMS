USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date:07/12/2018
-- Description:	Stored procedure to process Barnes Jewish Hospital QUESTIONNAIRE Records and send to them
-- ======================================================================================================================


CREATE PROC [dbo].[EXMCDF_CONTROL_22] 
AS
BEGIN

	DECLARE @ControlID			INT			; SET @ControlID	= 22
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 94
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
			INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Destination_id, Format_id, Start_DateTime)
				VALUES(@ControlID, @DestinationID, @Format_id, @Start_DateTime)
			SET @Execute_Log_ID = @@IDENTITY		

			--=========================================================================================================================================================================
			-- Create #TMP_CDF_CURRENT table of all records to be exported
			--=========================================================================================================================================================================

			IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
				DROP TABLE #TMP_CDF_CURRENT

				SELECT	RL.Record_Execute_Status LS
						, S.ID
						, S.Employee_ID
						, S.Record_Date
						, S.Record_Time
						, S.ItemReference
						, S.ORG2_id
						, S.org9_id
						, S.Record_Type_ID
						, S.Record_Status_ID
						, FA.Record_Status_ID	AS FA_Record_Status_ID
						, FA.Log_DateTime		AS FA_Log_DateTime
						, LA.Record_Status_ID	AS LA_Record_Status_ID
						, LA.Log_DateTime		AS LA_Log_DateTime
						, CASE WHEN LA.Record_Status_ID = 3 THEN DATEDIFF(DAY, FA.Log_DateTime , LA.Log_DateTime ) ELSE NULL END AS FLA_SPAN
						, CASE WHEN LA.Record_Status_ID = 3 AND FA.Record_Status_ID <> 1 THEN 1 ELSE 0 END AS RESCIND
						, S.Log_DateTime
						, S.Log_UserName
						, COALESCE(P.SECOND_ID, '') AS SECOND_ID
						, CASE WHEN P.EMPLOYEE_ID IS NULL THEN 0 ELSE 1 END AS PersExists
						, CASE WHEN S.ID = FLA.LastID AND s.Record_Status_ID = 3 THEN 1 ELSE 0 END AS TestRecordDeleted
						, CASE WHEN S.ID = FLA.LastID THEN 1 ELSE 0 END AS LA
						, CASE WHEN S.ID <> FLA.LastID THEN 1 ELSE 0 END AS Superseded
						, CASE WHEN S.ID = FLA.LastID AND NOT (fa.Record_Status_ID = 1 and la.Record_Status_ID = 3) THEN 1 ELSE 0 END AS SEND 
						, CONVERT(INT, NULL) AS Record_execute_Status
						, COALESCE(RIGHT(REPLICATE('0',10) + X.BJC_ID, 10), '') + ','							-- BJC_ID
							+ COALESCE(X.LAST_NAME, '') + ','													-- LAST_NAME
							+ COALESCE(X.FIRST_NAME, '') + ','													-- FIRST_NAME
							+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, X.BIRTH_DATE), 101), '') + ','	-- BIRTH_DATE
							+ COALESCE(CONVERT(VARCHAR(1), X.MedType), '') + ','								-- MedType
							+ COALESCE(CONVERT(VARCHAR(10), CONVERT(DATETIME, X.RECORD_DATE), 101), '') + ','	-- MedDate
							+ COALESCE(CONVERT(VARCHAR(1), X.TestRes), '')										-- TestRes
							AS LINE
				INTO #TMP_CDF_CURRENT
				FROM dbo.EXMCDF_Start S
					LEFT OUTER JOIN
						(
							SELECT	MIN(S1.id) FirstID
									, MAX(S1.id) LastID
									, S1.Employee_ID
									, S1.Record_Date
									, S1.Record_Time
									, S1.Record_Type_ID
									, COALESCE(S1.ItemReference, '') AS ItemReference
							FROM dbo.EXMCDF_Start S1
								LEFT OUTER JOIN dbo.EXMCDF_Record_Log RL3 
									INNER JOIN dbo.EXMCDF_Execute_Log EL3 ON EL3.ID = RL3.Execute_Log_ID
											ON RL3.Record_ID = S1.ID 
												AND EL3.CDF_ID = @ControlID
												AND RL3.ID = (	SELECT MAX(RL2.ID) 
																FROM dbo.EXMCDF_Record_Log RL2
																	INNER JOIN dbo.EXMCDF_Execute_Log EL2 ON EL2.ID = RL2.Execute_Log_ID
																										AND EL2.CDF_ID = @ControlID
																WHERE RL2.Record_id = S1.ID)
							WHERE ((RL3.ID IS NULL -- not processed
										OR (RL3.Record_execute_Status & 20 > 0  -- BAD BATCH (16) or BAD SECOND_ID (4) = RETRY
												AND RL3.Record_Execute_Status & 11 = 0   -- is not (Superseded (8) Deleted Test (2) or Deleted Personnel (1)) 
												AND RL3.ID = (SELECT MAX(L2.id) from dbo.EXMCDF_Record_Log L2 where l2.record_id = RL3.record_id))  -- Latest 
									)
									  -- 1=personnel record is missing; 2=Test Record Deleted; 4=Blank Second_ID-Keep Trying; 8=Superseded Record; 16=Missing Batch_id; 32=DO NOT SEND TO SWA 
									 OR COALESCE(EL3.Execute_Status, 99) <> 0  -- the execution failed 
									)  
							GROUP BY S1.Employee_ID
									, S1.Record_Date
									, S1.Record_Time
									, S1.Record_Type_ID
									, COALESCE(S1.ItemReference, '')
						) FLA ON FLA.Employee_ID = S.Employee_ID 
							AND FLA.Record_Type_ID = S.Record_Type_ID 
							AND FLA.Record_Date = S.Record_Date 
							AND FLA.Record_Time = S.Record_Time 
							AND COALESCE(FLA.ItemReference, '') = COALESCE(S.ItemReference, '') 
						INNER JOIN dbo.EXMCDF_Start FA ON FA.ID = FLA.FirstID 
						INNER JOIN dbo.EXMCDF_Start LA ON LA.ID = FLA.LastID 

						INNER JOIN dbo.EXMCDF_Record_Type RT ON RT.ID = S.Record_Type_ID
						INNER JOIN dbo.EXMCDF_Record_Status RS ON RS.ID = S.Record_Status_ID
						LEFT OUTER JOIN dbo.EXMCDF_Record_Log RL 
							INNER JOIN dbo.EXMCDF_Execute_Log EL ON EL.ID = RL.Execute_Log_ID
																AND EL.CDF_ID = @ControlID
									ON RL.Record_ID = S.ID 
									AND RL.ID = (	SELECT MAX(RL2.ID) 
													FROM dbo.EXMCDF_Record_Log RL2
														INNER JOIN dbo.EXMCDF_Execute_Log EL2 ON EL2.ID = RL2.Execute_Log_ID
																							AND EL2.CDF_ID = @ControlID
													WHERE RL2.record_id = S.ID)
				
						INNER JOIN dbo.EXMCDF_CONTROL C ON C.Client_Org2 = S.ORG2_id 
						INNER JOIN dbo.EXMCDF_Control_Facility CRF ON CRF.Control_ID = C.ID
															AND (CRF.ORG9_id = 'ALL' OR CRF.ORG9_id = S.ORG9_id)
						INNER JOIN dbo.EXMCDF_Control_Record_Type CRT 
								INNER JOIN dbo.EXMCDF_Record_Type CRTRT ON CRTRT.id = CRT.Record_Type_ID 
													ON CRT.control_id = C.ID
													AND CRT.Record_Type_ID = S.Record_Type_ID
						LEFT OUTER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
						--=====================================================================================================================
						-- Query to retreive the information needed for the file
						--=====================================================================================================================
						LEFT OUTER JOIN
							(
								SELECT	Q.ORG2_ID
										, Q.EMPLOYEE_ID
										, P.SECOND_ID AS BJC_ID
										, P.LAST_NAME 
										, P.FIRST_NAME
										, P.BIRTH_DATE
										, CASE WHEN A.CT = 1 THEN 1 ELSE 2 END AS MedType
										, Q.APPLY_DATE	AS RECORD_DATE
										, Q.APPLY_TIME	AS RECORD_TIME
										, CASE WHEN C.Level_ID <= C.Target_Minimum_Level_ID THEN 1 ELSE 0 END AS TestRes
								FROM dbo.QUESTIONNAIRE Q
									INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = Q.EMPLOYEE_ID
									INNER JOIN
										(
											SELECT	EMPLOYEE_ID
													, COUNT(*) AS CT
											FROM dbo.QUESTIONNAIRE
											GROUP BY EMPLOYEE_ID
										) A ON A.EMPLOYEE_ID = Q.EMPLOYEE_ID
									INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = Q.EMPLOYEE_ID
																AND C.Questionnaire_Date_Time = Q.APPLY_DATE + Q.APPLY_TIME
																AND C.Review_Category_ID = 2
								WHERE Q.ORG2_ID = '113217'
							) X ON X.ORG2_ID = S.ORG2_id
								AND X.EMPLOYEE_ID = S.Employee_ID
								AND X.RECORD_DATE = S.Record_Date
								AND X.RECORD_TIME = S.Record_Time
	
					WHERE ((RL.ID IS NULL   -- not processed
							OR (RL.Record_Execute_Status & (16 + 4 + 32) > 0  -- BAD BATCH (16) or BAD SECOND_ID (4) = RETRY
									AND RL.Record_Execute_Status & (1 + 2 + 8) = 0  -- is not (Not Ready (32) Superseded (8) Deleted Test (2) or Deleted Personnel (1)) 
									AND RL.ID = (SELECT MAX(L2.ID) FROM dbo.EXMCDF_Record_Log L2 WHERE L2.Record_id = Rl.Record_id)) -- Latest 
							)
							  -- 1=personnel record is missing; 2=Test Record Deleted; 4=Blank Second_ID-Keep Trying; 8=Superseded Record; 16=Missing Batch_id; 32=DO NOT SEND TO SWA 
							OR COALESCE(EL.Execute_Status, 99) <> 0  -- the execution failed 
							) 
						AND C.ID = @ControlID
						AND S.Log_DateTime between C.Start_Date and COALESCE(C.END_Date, '99991231 11:59:59')
						AND GETDATE() >= S.Log_DateTime + C.SEND_Delay 
					ORDER BY S.ID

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
													+ '.txt'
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
						SELECT 'BJC_ID,LAST_NAME,FIRST_NAME,BIRTH_DATE,MedType,MedDate,TestRes'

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
								, id AS Record_id
								, CASE	WHEN PersExists = 1 
											AND Superseded <> 1
											AND LA = 1               -- LAST ACTION for Respfit Batch or clearance. 
											AND SEND = 1 
										THEN 0 ELSE 
											CASE WHEN PersExists <> 1				THEN 1 ELSE 0 END	-- Personnel Record is Missing
											+ CASE WHEN Record_Status_ID = 3		THEN 2 ELSE 0 END	-- Test Record was deleted
											+ CASE WHEN Record_Status_ID <> 3		THEN 4 ELSE 0 END	-- Second_ID is not populated or is a duplicate, keep trying
											+ CASE WHEN Superseded = 1			THEN 8 ELSE 0 END 	-- Superseded record...
											+ CASE WHEN Superseded <> 1
													AND Record_Status_ID <> 3	THEN 16 ELSE 0 END	-- Missing Batch_id...
								
										END AS 'Record_Execute_Status'
									, CASE WHEN LA = 1 THEN @PathAndFilename ELSE 
										CASE WHEN Superseded = 1				THEN '[Superseded Record] '			ELSE '' END 
										+ CASE WHEN PersExists <> 1				THEN '[Personnel Record Deleted] '  ELSE '' END 
										+ CASE WHEN Record_Status_ID = 3		THEN '[Test Record Deleted] '		ELSE '' END
										+ CASE WHEN Record_Status_ID <> 3		THEN '[Second_ID Error] '			ELSE '' END + 
										+ CASE WHEN Superseded <> 1
													and Record_Status_ID <> 3 	THEN '[Batch_ID Error] '			ELSE '' END END AS 'FileName'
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
