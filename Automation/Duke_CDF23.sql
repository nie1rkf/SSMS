	-- ======================================================================================================================
	-- Status Codes
	-- 0		= SEND
	-- 1		= No WO_No
	-- 2		= Clearance not COMPL or FIT_COMPL
	-- 4		= 
	-- 8		= 
	-- 16		= 
	-- 32		= 
	-- 64		= 
	-- 128		= 
	-- 256		= 
	-- 512		= 
	-- 1024		= 
	-- >= 16384	= 
	-- ======================================================================================================================

	DECLARE @ControlID			INT			; SET @ControlID = 23
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 95
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		
	DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
	DECLARE @Execute_Log_ID		INT
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)

	--IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
	--	BEGIN
		SELECT	@DestinationID = Destination_ID
				, @Format_ID = Format_ID
		FROM dbo.EXMCDF_Control
		WHERE ID = @ControlID

		IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
					WHERE O.xtype IN ('U')  
						AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
		DROP TABLE #TMP_CDF_CURRENT;

		SELECT	S.CDF_ID
				, S.Name
				, S.Employee_ID
				, S.Record_Date
				, S.Record_Time
				, S.Record_Type_ID
				, S.itemreference
				, S.ActionID
				, S.ActionName
				, S.Log_DateTime
				, D.Path
				, F.[Format]
				, CASE S.Record_Type_ID
					WHEN 47 THEN H1.WO_No
					WHEN 95 THEN R1.WO_No
					WHEN 177 THEN C1.WO_No END AS WO_No
				, CASE	WHEN S.Record_Type_ID = 47 AND H1.WO_No IS NULL THEN 1	-- No WO_No
						WHEN S.Record_Type_ID = 95 AND R1.WO_No IS NULL THEN 1	-- No WO_No
						WHEN S.Record_Type_ID = 177 AND C1.WO_No IS NULL THEN 1	-- No WO_No
						WHEN S.Record_Type_ID = 177 AND C1.Clearance_Status NOT IN ('COMPL', 'FIT_COMPL') THEN 2	-- Clearance not COMPL or FIT_COMPL
						ELSE 0 END AS ErrorCode
				, CASE S.Record_Type_ID
					-- Hearing
					WHEN 47 THEN COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ 'MSOH16'													+ ','	-- Clearance Group Code
								+ CONVERT(VARCHAR(10), S.RECORD_DATE , 101)							-- Test Date
					-- RespFit
					WHEN 95 THEN CONVERT(VARCHAR(10), S.RECORD_DATE, 101)					+ ','	-- Test Date
								+ COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ COALESCE(R1.MASK_NAME, '')										-- Mask Name
					-- Clearance
					WHEN 177 THEN COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
								+ COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ COALESCE(C1.CLEARANCE_CODE, '')							+ ','	-- Clearance Code
								+ COALESCE(P.LAST_NAME, '')											-- Employee Last Name
					END AS Template1
				, CASE S.Record_Type_ID
					WHEN 47 THEN 'DukeEnergy_Audiotest1_' + H1.WO_No
					WHEN 95 THEN 'DukeEnergy_FitTest1_' + R1.WO_No
					WHEN 177 THEN 'DukeEnergy_ClearanceTest1_' + C1.WO_No END
					 + '_'
					 + CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
					+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
							WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
							WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
							ELSE 'Z' END
					+ '.' + F.[Format]
					AS Template1_FileName

				, CASE S.Record_Type_ID
					-- Hearing
					WHEN 47 THEN COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ CONVERT(VARCHAR(10), S.RECORD_DATE, 101)					+ ','	-- Test Date
								+ CONVERT(VARCHAR(5), S.RECORD_TIME , 114)					+ ','	-- Test Time
								+ 'AMSP112'													+ ','	-- Approved Medical Services Provider
								+ 'Hearing Test'											+ ','	-- Hearing Test
								+ 'HRT'																-- Clinic Visit Reason
					-- RespFit
					WHEN 95 THEN COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
								+ COALESCE(CONVERT(VARCHAR(5), S.RECORD_TIME, 114), '')		+ ','	-- Test Time
								+ 'AMSP112'													+ ','	-- Approved Medical Services Provider
								+ 'Fit Testing Clearance'									+ ','	-- RespFit Test
								+ 'FIT'																-- Clinic Visit Reason
					-- Clearance
					WHEN 177 THEN COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
								+ COALESCE(CONVERT(VARCHAR(5), S.RECORD_TIME, 108), '')		+ ','	-- Test Time
								+ 'AMSP112'													+ ','	-- Approved Medical Services Provider
								+ CASE WHEN C1.CLEARANCE_CODE IN ('MSOH01', 'MSOH02') THEN 'Questionnaire' ELSE 'Physical' END + ',' -- Clearance Test
								+ CASE WHEN C1.CLEARANCE_CODE IN ('MSOH01', 'MSOH02') THEN 'QUEST' ELSE 'PHYS' END	-- Clinic Visit Reason
					END AS Template2

				, CASE S.Record_Type_ID
					WHEN 47 THEN 'DukeEnergy_Audiotest2_' + H1.WO_No
					WHEN 95 THEN 'DukeEnergy_FitTest2_' + R1.WO_No
					WHEN 177 THEN 'DukeEnergy_ClearanceTest2_' + C1.WO_No END
						+ '_'
						+ CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
						+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
								WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
								WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
						ELSE 'Z' END
						+ '.' + F.[Format]
					AS Template2_FileName

				, CASE S.Record_Type_ID
					-- Hearing
					WHEN 47 THEN COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ CONVERT(VARCHAR(10), S.RECORD_DATE, 101)					+ ','	-- Test Date
								+ CONVERT(VARCHAR(5), S.RECORD_TIME, 114)					+ ','	-- Test Time
								+ 'HRT'														+ ','	-- Schedule Activity Code
								+ CONVERT(VARCHAR(10), S. RECORD_DATE, 101)					+ ','	-- Date Completed
								+ '1'														+ ','	-- Test Sequence
								+ '-1'																-- Completed
					-- RespFit
					WHEN 95 THEN COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
								+ COALESCE(CONVERT(VARCHAR(5), S.RECORD_TIME, 108), '')		+ ','	-- Test Time
								+ 'FIT'														+ ','	-- Schedule Activity Code
								+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
								+ '1'														+ ','	-- Test Sequence											
								+ '-1'																-- Completed
					-- Clearance
					WHEN 177 THEN COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')	+ ','	-- Test Date
								+ COALESCE(CONVERT(VARCHAR(5), S.RECORD_TIME, 108), '')		+ ','	-- Test Time
								+ CASE WHEN C1.CLEARANCE_CODE IN ('MSOH01', 'MSOH02') THEN 'RESQ' ELSE 'DPE' END + ','	-- Schedule Activity Code
								+ COALESCE(CONVERT(VARCHAR(10), C1.MAX_Date_Completed, 101), '') + ','	-- Date Completed
								+ '1'														+ ','	-- Test Sequence											
								+ '-1'																-- Completed
					END AS Template3
				, CASE S.Record_Type_ID
					WHEN 47 THEN 'DukeEnergy_Audiotest3_' + H1.WO_No
					WHEN 95 THEN 'DukeEnergy_FitTest3_' + R1.WO_No
					WHEN 177 THEN 'DukeEnergy_ClearanceTest3_' + C1.WO_No END
						+ '_'
						+ CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
						+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
								WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
								WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
						ELSE 'Z' END
						+ '.' + F.[Format]
					AS Template3_FileName


				, CASE S.Record_Type_ID
					-- Hearing
					WHEN 47 THEN CONVERT(VARCHAR(10), S.RECORD_DATE, 101)					+ ','	-- Test Date
								+ COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)	+ ','	-- Employee ID
								+ 'MSOH16'													+ ','	-- Clearance Group Code	-- Changed per Duke WHD 91087
								+ 'APPROVED'												+ ','	-- Clearance Status Code
								+ 'AMSP112'													+ ','	-- Approved Medical Services Provider
								+ CONVERT(VARCHAR(10), DATEADD(DAY, DATEPART(DAY, DATEADD(MONTH, 1, DATEADD(YEAR, 1, S.RECORD_DATE))) * -1 , DATEADD(MONTH, 1, DATEADD(YEAR, 1, S.RECORD_DATE))), 101) + ','  -- Expiration Date
								+ ''																-- Activity Due (comments)
					-- RespFit
					WHEN 95 THEN COALESCE(CONVERT(VARCHAR(10), S.RECORD_DATE, 101), '')			+ ','	-- Test Date
								+ COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)		+ ','	-- Employee ID
								+ COALESCE(R1.MASK_NAME, '')									+ ','	-- Mask Name
								+ CASE WHEN R1.OVERALL = 'T' THEN 'APPROVED' ELSE 'FAILED' END	+ ','	-- Overall Evaluations
								+ 'AMSP112'														+ ','	-- Approved Medical Services Provider
								+ COALESCE(CONVERT(VARCHAR(10), EOMONTH(DATEADD(YEAR, 1, S.RECORD_DATE)), 101), '') -- Expiration Date
					-- Clearance
					WHEN 177 THEN COALESCE(CONVERT(VARCHAR(10), C1.MAX_Date_Completed, 101), '')	+ ','	-- Date Completed
								+ COALESCE(P.SECOND_ID, P.LAST_NAME + ', ' + P.FIRST_NAME)			+ ','	-- Employee ID
								+ COALESCE(C1.CLEARANCE_CODE, '')									+ ','	-- Clearance Code
								+ COALESCE(TEST_STATUS, '')											+ ','	-- Overall Evaluations
								+ 'AMSP112'															+ ','	-- Approved Medical Services Provider
								+ COALESCE(CONVERT(VARCHAR(10), C1.EXPIRATION_DATE, 101), '')				-- Expiration Date
					END Template4

				, CASE S.Record_Type_ID
					WHEN 47 THEN 'DukeEnergy_Audiotest4_' + H1.WO_No
					WHEN 95 THEN 'DukeEnergy_FitTest4_' + R1.WO_No
					WHEN 177 THEN 'DukeEnergy_ClearanceTest4_' + C1.WO_No END
						+ '_'
						+ CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
						+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
								WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
								WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
						ELSE 'Z' END
						+ '.' + F.[Format]
					AS Template4_FileName
		INTO #TMP_CDF_CURRENT
		FROM dbo.EXMCDF_START_STATUS S
			INNER JOIN dbo.EXMCDF_Control C 
				INNER JOIN dbo.EXMCDF_Destination D on D.ID = C.Destination_ID
				INNER JOIN dbo.EXMCDF_Format F on F.ID = C.Format_ID
				ON C.id = S.CDF_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
			LEFT OUTER JOIN
				(
					SELECT	H.EMPLOYEE_ID
							, H.TEST_DATE	AS RECORD_DATE
							, H.TEST_TIME	AS RECORD_TIME
							, B.WO_No
					FROM dbo.HEARING H
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				) H1 ON H1.EMPLOYEE_ID = S.Employee_ID
					AND H1.RECORD_DATE = S.Record_Date
					AND H1.RECORD_TIME = S.Record_Time
			LEFT OUTER JOIN 
				(
					SELECT	R.EMPLOYEE_ID
							, R.START_DATE	AS RECORD_DATE
							, R.START_TIME	AS RECORD_TIME
							, M.Note		AS MASK_NAME
							, R.OVERALL_EVALUATION AS OVERALL
							, B.WO_No
					FROM dbo.RESPFIT R
						INNER JOIN dbo.EXM_ClientMaskRef M ON M.ORG2_ID = '111016'
														AND M.PPE_ID = R.PPE_ID
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
				) R1 ON R1.EMPLOYEE_ID = S.Employee_ID
					AND R1.RECORD_DATE = S.Record_Date
					AND R1.RECORD_TIME = S.Record_Time
			LEFT OUTER JOIN
				(
					SELECT	A.EMPLOYEE_ID
							, A.RECORD_DATE
							, A.RECORD_TIME
							, A.CLEARANCE_CODE
							, M.MAX_Date_Completed
							, A.TEST_STATUS
							, A.EXPIRATION_DATE
							, A.WO_No
							, A.Clearance_Status
					FROM
					(
						SELECT	C.EMPLOYEE_ID
								, C.TEST_DATE	AS RECORD_DATE
								, C.TEST_TIME	AS RECORD_TIME
								, CASE	WHEN C.Review_Category_ID = 2 AND C.Target_Minimum_Level_ID = 5 THEN 'MSOH01'	 -- Respirator Clearance
										WHEN C.Review_Category_ID = 2 AND C.Target_Minimum_Level_ID = 4 THEN 'MSOH02'	 -- SCBA  Clearance
										WHEN C.Review_Category_ID = 11	THEN 'MSOH03'	-- Fire Brigade Clearance
										WHEN C.Review_Category_ID = 8	THEN 'MSOH06'	-- Hazmat Clearance
										WHEN C.Review_Category_ID = 9	THEN 'MSOH07'	-- Crane Operator Clearance 
										WHEN C.Review_Category_ID = 1	THEN 'MSOH08'	-- Asbestos
										WHEN C.Review_Category_ID = 24	THEN 'MSOH021'	-- Crystalline Silica
										WHEN C.Review_Category_ID = 5	THEN 'HSMC09'	-- Arsenic
										WHEN C.Review_Category_ID = 3	THEN 'HSMC12'	-- Lead
										WHEN C.Review_Category_ID = 13	THEN 'HSMC18'	-- Hexavalent Chromium 
										WHEN C.Review_Category_ID = 99	THEN 'HSMC30'	-- DOT
										END AS CLEARANCE_CODE					
								, C.Date_Completed
								, CASE WHEN C.Target_Minimum_Level_ID = C.Level_ID THEN 'APPROVED' ELSE 'NOT APPROVED' END AS TEST_STATUS
								, CASE	WHEN C.Review_Category_ID IN (2, 9, 24)		THEN EOMONTH(DATEADD(YEAR, 2, C.DATE_COMPLETED))	-- Respirator Clearance, SCBA  Clearance, Crane Operator Clearance, Crystalline Silica
										WHEN C.Review_Category_ID IN (1, 5, 8, 11)	THEN EOMONTH(DATEADD(YEAR, 1, C.DATE_COMPLETED))	-- Asbestos, Arsenic, Hazmat Clearance, Fire Brigade Clearance
										WHEN C.Review_Category_ID = 3				THEN DATEADD(YEAR, 1, C.DATE_COMPLETED)				-- Lead
										WHEN C.Review_Category_ID = 13				THEN DATEADD(YEAR, 1, C.Date_Completed)				-- Hexavalent Chromium 
										WHEN C.Review_Category_ID = 99				THEN DATEADD(YEAR, 1, C.Date_Completed)				-- DOT
										END AS EXPIRATION_DATE
								, B.WO_No
								, C.Status AS Clearance_Status		
						FROM dbo.EXM_Clearance C
							INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
	
						UNION ALL
						SELECT	 EX.EMPLOYEE_ID
								, EX.TEST_DATE	AS RECORD_DATE	
								, EX.TEST_TIME	AS RECORD_TIME
								, 'MSOH01'		AS CLEARANCE_CODE	
								, EX.Date_Completed
								, CASE WHEN EX.Level_ID IN (4, 5) THEN 'APPROVED' ELSE 'NOT APPROVED' END TEST_STATUS	
								, EOMONTH(DATEADD(YEAR, 2, EX.Date_Completed)) AS EXPIRATION_DATE	-- Respirator Clearance 
								, B.WO_No			
								, EX.Status AS Clearance_Status		
						FROM dbo.EXM_Clearance EX
							INNER JOIN dbo.BATCH B ON B.BATCH_ID = EX.BATCH_ID
						WHERE Target_Minimum_Level_ID = 4
					) A
						INNER JOIN
							(
								SELECT	EMPLOYEE_ID
										, TEST_DATE	AS RECORD_DATE	
										, TEST_TIME	AS RECORD_TIME
										, MAX(Date_Completed) AS MAX_Date_Completed
								FROM dbo.EXM_Clearance
								GROUP BY EMPLOYEE_ID
										, TEST_DATE
										, TEST_TIME
							) M ON M.EMPLOYEE_ID = A.EMPLOYEE_ID
								AND M.RECORD_DATE = A.RECORD_DATE
								AND M.RECORD_TIME = A.RECORD_TIME
				) C1 ON C1.EMPLOYEE_ID = S.Employee_ID
					AND C1.RECORD_DATE = S.Record_Date
					AND C1.RECORD_TIME = S.Record_Time

		WHERE S.CDF_ID = 23
			AND S.isLiveStartRecord = 1
			AND S.isDelayExpired = 1
			AND CASE WHEN S.Record_Type_ID = 47 AND H1.WO_No IS NULL THEN 1	-- No WO_No
					WHEN S.Record_Type_ID = 95 AND R1.WO_No IS NULL THEN 1	-- No WO_No
					WHEN S.Record_Type_ID = 177 AND C1.WO_No IS NULL THEN 1	-- No WO_No
					WHEN S.Record_Type_ID = 177 AND C1.Clearance_Status NOT IN ('COMPL', 'FIT_COMPL') THEN 2	-- Clearance not COMPL or FIT_COMPL
					ELSE 0 END = 0
		--	AND S.Record_Type_ID = 47
		ORDER BY S.Record_Type_ID

		--=======================================================================================================================================
		-- Create Files
		--=======================================================================================================================================
		DECLARE @fso	INT
		DECLARE @hr		INT
		DECLARE @ts		INT
		DECLARE @IOMode	INT				;SET @IOMode = 2 
		DECLARE @src	VARCHAR(255)
		DECLARE @desc	VARCHAR(255)
		DECLARE @DataLine VARCHAR(MAX)

		SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)
		--=======================================================================================================================================
		-- Template1_FileName
		--=======================================================================================================================================
		-- Declare the cursor, now that the variables are set
		DECLARE Cursor_FileName cursor FOR
			SELECT	DISTINCT Template1_FileName
			FROM #TMP_CDF_CURRENT

			OPEN Cursor_FileName
			FETCH NEXT
			FROM Cursor_FileName
			INTO @FileName


			-- Loop until no more records fetched
			WHILE (@@FETCH_STATUS <> -1)
			BEGIN
				SET @PathAndFilename = @Path + '\' + @Filename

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
				DECLARE Line_Cursor CURSOR FOR
			
				SELECT Template1 
				FROM #TMP_CDF_CURRENT
				WHERE Template1_FileName = @FileName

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

				-- Fetch next record
				FETCH NEXT
				FROM Cursor_FileName
				INTO @FileName
			END
			-- Release cursor
			CLOSE Cursor_FileName
			DEALLOCATE Cursor_FileName

		--=======================================================================================================================================
		-- Template2_FileName
		--=======================================================================================================================================
		-- Declare the cursor, now that the variables are set
		DECLARE Cursor_FileName cursor FOR
			SELECT	DISTINCT Template2_FileName
			FROM #TMP_CDF_CURRENT

			OPEN Cursor_FileName
			FETCH NEXT
			FROM Cursor_FileName
			INTO @FileName


			-- Loop until no more records fetched
			WHILE (@@FETCH_STATUS <> -1)
			BEGIN
				SET @PathAndFilename = @Path + '\' + @Filename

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
				DECLARE Line_Cursor CURSOR FOR
			
				SELECT Template2
				FROM #TMP_CDF_CURRENT
				WHERE Template2_FileName = @FileName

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

				-- Fetch next record
				FETCH NEXT
				FROM Cursor_FileName
				INTO @FileName
			END
			-- Release cursor
			CLOSE Cursor_FileName
			DEALLOCATE Cursor_FileName

		--=======================================================================================================================================
		-- Template3_FileName
		--=======================================================================================================================================
		-- Declare the cursor, now that the variables are set
		DECLARE Cursor_FileName cursor FOR
			SELECT	DISTINCT Template3_FileName
			FROM #TMP_CDF_CURRENT

			OPEN Cursor_FileName
			FETCH NEXT
			FROM Cursor_FileName
			INTO @FileName


			-- Loop until no more records fetched
			WHILE (@@FETCH_STATUS <> -1)
			BEGIN
				SET @PathAndFilename = @Path + '\' + @Filename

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
				DECLARE Line_Cursor CURSOR FOR
			
				SELECT Template3 
				FROM #TMP_CDF_CURRENT
				WHERE Template3_FileName = @FileName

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

				-- Fetch next record
				FETCH NEXT
				FROM Cursor_FileName
				INTO @FileName
			END
			-- Release cursor
			CLOSE Cursor_FileName
			DEALLOCATE Cursor_FileName

		--=======================================================================================================================================
		-- Template4_FileName
		--=======================================================================================================================================
		-- Declare the cursor, now that the variables are set
		DECLARE Cursor_FileName cursor FOR
			SELECT	DISTINCT Template4_FileName
			FROM #TMP_CDF_CURRENT

			OPEN Cursor_FileName
			FETCH NEXT
			FROM Cursor_FileName
			INTO @FileName


			-- Loop until no more records fetched
			WHILE (@@FETCH_STATUS <> -1)
			BEGIN
				SET @PathAndFilename = @Path + '\' + @Filename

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
				DECLARE Line_Cursor CURSOR FOR
			
				SELECT Template4
				FROM #TMP_CDF_CURRENT
				WHERE Template4_FileName = @FileName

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

				-- Fetch next record
				FETCH NEXT
				FROM Cursor_FileName
				INTO @FileName
			END
			-- Release cursor
			CLOSE Cursor_FileName
			DEALLOCATE Cursor_FileName

select * from #TMP_CDF_CURRENT