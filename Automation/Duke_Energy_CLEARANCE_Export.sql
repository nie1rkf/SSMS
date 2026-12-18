USE [DataPipe_PROD]
GO
/*

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




alter PROCEDURE [dbo].[up_EXM_Export_DUKE_CLEARANCE]
AS

SET NOCOUNT ON
BEGIN
*/
	DECLARE @ControlID			INT			; SET @ControlID = 23
	DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 95	-- RESPFIT
	DECLARE @DestinationID		INT	
	DECLARE @Format_ID			INT		

	DECLARE @WO_NO				VARCHAR(20)
	DECLARE @ORG2_ID			VARCHAR(12)		
	DECLARE @PARM_DATE			DATETIME
	DECLARE @PARM_START			DATETIME
	DECLARE @PARM_STOP			DATETIME
	DECLARE @Template			VARCHAR(500)	
	DECLARE @ExamType			VARCHAR(500)	
	DECLARE @EXT				VARCHAR(10)		
	DECLARE @TheCount			INT
	DECLARE @Path				VARCHAR(256)
	DECLARE @Filename			VARCHAR(256)
	DECLARE @PathAndFilename	VARCHAR(256)

	-- FileSystem Object Variables
	DECLARE @I			INT
	DECLARE @WO_CT		INT
	DECLARE @fso		INT
	DECLARE @hr			INT
	DECLARE @ts			INT
	DECLARE @property	VARCHAR(255)
	DECLARE @RETURN		VARCHAR(255)
	DECLARE @IOMode		INT
	DECLARE @src		VARCHAR(255)
	DECLARE @desc		VARCHAR(255)
	DECLARE @DataLine	VARCHAR(MAX)

	SELECT	@DestinationID = Destination_ID
			, @Format_ID = Format_ID
	FROM dbo.EXMCDF_Control
	WHERE ID = @ControlID

	SET @ORG2_ID	= '111016'
	SET @PARM_DATE	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @Template	= 'TEMPLATE01,TEMPLATE02,TEMPLATE03,TEMPLATE04'
	SET @ExamType	= '<types><type>'+ REPLACE(RTRIM(REPLACE(@Template, ',',' ')), ' ', '</type><type>') + '</type></types>'
	SET @EXT		= (SELECT [Format] FROM dbo.EXMCDF_Format WHERE ID = @Format_ID)
	SET @Path		= (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = @DestinationID)
	SET @PARM_START = DATEADD(WEEK, -2, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @PARM_DATE), @PARM_DATE))
	SET @PARM_STOP	= DATEADD(WEEK, -2, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))

	--SELECT @PARM_START, @PARM_STOP
	--=========================================================================================================
	-- Create #TBL_WOs
	--=========================================================================================================
	IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
		DROP TABLE #TBL_WOs

	CREATE TABLE #TBL_WOs
	(
		ID						INT IDENTITY(1,1) NOT NULL
		, WO_No					VARCHAR(20)
	)

	INSERT INTO #TBL_WOs (WO_No)
		SELECT	WOH.No_						AS WO_No
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_STATUS S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
															AND C.[Company No_] = @ORG2_ID
		--WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		WHERE WOH.No_ = '442966'
			AND WOH.service_type IN ('AUDIO', 'MMP')
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND Cancelled <> 1
		ORDER BY WOH.[Service End Date]

	--SELECT * FROM #TBL_WOs

	--=========================================================================================================
	-- Create #TBL_TESTS
	--=========================================================================================================
	IF (SELECT COUNT(*) FROM #TBL_WOs) > 0
	BEGIN
		IF OBJECT_ID('tempdb..#TBL_TESTS') IS NOT NULL
			DROP TABLE #TBL_TESTS

		CREATE TABLE #TBL_TESTS
		(
			 WO_No				VARCHAR(20)
			, XID				VARCHAR(25)
			, EMPLOYEE_ID		VARCHAR(25)
			, LAST_NAME			VARCHAR(30)
			, FIRST_NAME		VARCHAR(30)
			, FACILITY			VARCHAR(50)
			, TEST_DATE			DATETIME
			, TEST_TIME			DATETIME
			, CLEAR_CODE		VARCHAR(20)
			, DATE_COMPLETED	DATETIME
			, Min_Level_ID		INT
			, Level_ID			INT
			, TEST_STATUS		VARCHAR(20)
			, EXPIRATION_DATE	DATETIME
		)

		IF OBJECT_ID('tempdb..#TBL_RESULTS') IS NOT NULL
			DROP TABLE #TBL_RESULTS

		CREATE TABLE #TBL_RESULTS
		(
			Sort	INT IDENTITY
			, XID			VARCHAR(25)
			, LAST_NAME	VARCHAR(30)
			, FIRST_NAME	VARCHAR(30)
			, FACILITY		VARCHAR(50)
			, TEST_DATE		DATETIME
		)

		INSERT INTO #TBL_TESTS
			SELECT	WO.WO_No
					, C.EMPLOYEE_ID	AS XID
					, P.SECOND_ID	AS EMPLOYEE_ID
					, P.LAST_NAME
					, P.FIRST_NAME
					, O9.ORG_NAME	AS FACILITY
					, C.TEST_DATE	AS TEST_DATE
					, C.TEST_TIME	AS TEST_TIME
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
					, C.Target_Minimum_Level_ID AS Min_Level_ID
					, C.Level_ID
					, CASE WHEN C.Target_Minimum_Level_ID = C.Level_ID THEN 'APPROVED' ELSE 'NOT APPROVED' END AS TEST_STATUS
					, CASE	WHEN C.Review_Category_ID IN (2, 9, 24)		THEN EOMONTH(DATEADD(YEAR, 2, C.DATE_COMPLETED))	-- Respirator Clearance, SCBA  Clearance, Crane Operator Clearance, Crystalline Silica
							WHEN C.Review_Category_ID IN (1, 5, 8, 11)	THEN EOMONTH(DATEADD(YEAR, 1, C.DATE_COMPLETED))	-- Asbestos, Arsenic, Hazmat Clearance, Fire Brigade Clearance
							WHEN C.Review_Category_ID = 3				THEN DATEADD(YEAR, 1, C.DATE_COMPLETED)				-- Lead
							WHEN C.Review_Category_ID = 13				THEN DATEADD(YEAR, 1, C.Date_Completed)				-- Hexavalent Chromium 
							WHEN C.Review_Category_ID = 99				THEN DATEADD(YEAR, 1, C.Date_Completed)				-- DOT
							END AS EXPIRATION_DATE					
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.PERSONNEL P 
					INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
					ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B
					INNER JOIN #TBL_WOs WO ON WO.WO_No = B.WO_No
					ON B.BATCH_ID = C.BATCH_ID
	
		INSERT INTO #TBL_TESTS
			SELECT	 WO_No			
					, XID			
					, EMPLOYEE_ID	
					, LAST_NAME		
					, FIRST_NAME	
					, FACILITY		
					, TEST_DATE		
					, TEST_TIME		
					, 'MSOH01' AS CLEAR_CODE	
					, DATE_COMPLETED
					, Min_Level_ID	
					, Level_ID		
					, CASE WHEN Level_ID IN (4, 5) THEN 'APPROVED' ELSE 'NOT APPROVED' END TEST_STATUS	
					, EXPIRATION_DATE
			FROM #TBL_TESTS 
			WHERE CLEAR_CODE = 'MSOH02'

		--SELECT * FROM #TBL_TESTS

		--=========================================================================================================
		-- Create file
		--=========================================================================================================
		IF (SELECT COUNT(*) FROM #TBL_TESTS) > 0
		BEGIN
			IF OBJECT_ID('tempdb..#TMP_Req_List') IS NOT NULL
				DROP TABLE #TMP_Req_List
			CREATE TABLE #TMP_Req_List
			(
				Req_type				VARCHAR(20)
				, RecordCount			INT
				, DestinationFileName	VARCHAR(256)
				, LINK					VARCHAR(256)
			)

			INSERT INTO #TMP_Req_List
				SELECT	UPPER(CONVERT(VARCHAR(20), x_etype.query('.').value('(.)', 'VARCHAR(20)'))) AS Req_type 
						, CONVERT(INT, NULL)			AS RecordCount
						, CONVERT(VARCHAR(256), NULL)	AS DestinationFileName
						, CONVERT(VARCHAR(256), NULL)	AS LINK
				FROM 
				(
					SELECT CONVERT(XML, @ExamType) AS Types
				) T1 (Types)
				CROSS APPLY Types.nodes('/types/type') Types (x_etype) 

			--SELECT * FROM #TMP_Req_List

			IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
				DROP TABLE #DataToExport
			CREATE TABLE #DataToExport
			(
				Sort	INT IDENTITY
				, Line	VARCHAR(MAX)
			)

			-- Used later in the body of the email identifying EMPLOYEE_ID's that are blank
			INSERT INTO #TBL_RESULTS (XID, LAST_NAME, FIRST_NAME, FACILITY, TEST_DATE)
				SELECT	DISTINCT XID
						, LAST_NAME
						, FIRST_NAME	
						, FACILITY	
						, TEST_DATE	
				FROM #TBL_TESTS
				WHERE COALESCE(EMPLOYEE_ID, '') = ''

			SET @I = 1
			SET @WO_CT = (SELECT MAX(ID) FROM #TBL_WOs)

			WHILE @I <= @WO_CT
			BEGIN
				DECLARE @Req_type VARCHAR(20) 
	
				DECLARE Type_Cursor CURSOR FOR 
				SELECT Req_type FROM #TMP_Req_List
				SELECT @WO_NO = WO_No FROM #TBL_WOs WHERE ID = @I

				OPEN Type_Cursor
				FETCH NEXT FROM Type_Cursor INTO @Req_type

				WHILE @@fetch_status = 0 
				BEGIN
					SELECT @Filename = REPLACE(@Req_Type, 'TEMPLATE0', 'DukeEnergy_ClearanceTest') + '_'
										+ @WO_NO + '_'
										+ CONVERT(VARCHAR(8), GETDATE(), 112) +  REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
										+ CASE	WHEN serverproperty('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
												WHEN serverproperty('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
												WHEN serverproperty('ServerName') = 'FRAMAURO\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
												ELSE 'Z' END
										+ REPLACE('.' + @EXT, '..', '.')

					--SELECT @Filename
					SET @PathAndFilename =  @Path + '\' + @Filename

					--=========================================================================================================================================
					-- Template01
					IF @Req_type = 'TEMPLATE01'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport(LINE)
							SELECT	LINE
							FROM
							(
								SELECT	TEST_DATE
										, COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME) AS EMPLOYEE_ID
										, CLEAR_CODE
										, LAST_NAME
										, COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101), '') + ','
											+ COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME) + ','
											+ COALESCE(CLEAR_CODE, '') + ','
											+ COALESCE(LAST_NAME, '') AS LINE
								FROM #TBL_TESTS
								WHERE WO_No = @WO_NO
							) X
							ORDER BY EMPLOYEE_ID, CLEAR_CODE
					END

					--=========================================================================================================
					-- Template02
					IF @Req_type = 'TEMPLATE02'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport(LINE)
							SELECT	LINE
							FROM
							(
								SELECT	DISTINCT COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME) AS EMPLOYEE_ID
										, TEST_DATE
										, TEST_TIME
										, COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME) + ','
											+ COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101), '') + ','
											+ COALESCE(CONVERT(VARCHAR(5), TEST_TIME, 108), '') + ','
											+ 'AMSP112,'
											+ CASE WHEN CLEAR_CODE IN ('MSOH01', 'MSOH02') THEN 'Questionnaire,' ELSE 'Physical,' END 
											+ CASE WHEN CLEAR_CODE IN ('MSOH01', 'MSOH02') THEN 'QUEST' ELSE 'PHYS' END 	AS LINE
								FROM #TBL_TESTS
								WHERE WO_No = @WO_NO
							) X
							ORDER BY EMPLOYEE_ID
					END

					--=========================================================================================================
					-- Template03
					IF @Req_type = 'TEMPLATE03'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport(LINE)
							SELECT	LINE
							FROM
							(
								SELECT	DISTINCT COALESCE(T.EMPLOYEE_ID, T.LAST_NAME + ' ' + T.FIRST_NAME) AS EMPLOYEE_ID
										, T.TEST_DATE
										, T.TEST_TIME
										, M.MAX_DATE_COMPLETED
										, COALESCE(T.EMPLOYEE_ID, T.LAST_NAME + ' ' + T.FIRST_NAME) + ','
											+ COALESCE(CONVERT(VARCHAR(10), T.TEST_DATE, 101), '') + ','
											+ COALESCE(CONVERT(VARCHAR(5), T.TEST_TIME, 108), '') + ','
											+ CASE WHEN T.CLEAR_CODE IN ('MSOH01', 'MSOH02') THEN 'RESQ,' ELSE 'DPE,' END 
											+ COALESCE(CONVERT(VARCHAR(10), M.MAX_DATE_COMPLETED, 101), '') + ','
											+ CONVERT(VARCHAR(1), 1)  + ','
											+ CONVERT(VARCHAR(2), -1) AS LINE
								FROM #TBL_TESTS T
									INNER JOIN
										(
											SELECT	COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME) AS EMPLOYEE_ID
													, MAX(DATE_COMPLETED) AS MAX_DATE_COMPLETED
											FROM #TBL_TESTS 
											GROUP BY COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME)
										) M ON M.EMPLOYEE_ID = T.EMPLOYEE_ID
								WHERE WO_No = @WO_NO
							) X
							ORDER BY EMPLOYEE_ID
						END

					--=========================================================================================================
					-- Template04
					IF @Req_type = 'TEMPLATE04'		
					BEGIN
						TRUNCATE TABLE #DataToExport

						INSERT INTO #DataToExport(LINE)
							SELECT	LINE
							FROM
							(
								SELECT	TEST_DATE
										, COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME) AS EMPLOYEE_ID
										, CLEAR_CODE
										, TEST_STATUS
										, COALESCE(CONVERT(VARCHAR(10), DATE_COMPLETED, 101), '') + ','
											+ COALESCE(EMPLOYEE_ID, LAST_NAME + ' ' + FIRST_NAME) + ','
											+ COALESCE(CLEAR_CODE, '') + ','
											+ COALESCE(TEST_STATUS, '') + ','
											+ 'AMSP112,'
											+ COALESCE(CONVERT(VARCHAR(10), EXPIRATION_DATE, 101), '') 
											AS LINE
								FROM #TBL_TESTS
								WHERE WO_No = @WO_NO
							) X
							ORDER BY EMPLOYEE_ID
					END

				--SELECT * FROM #DataToExport

				--=========================================================================================================================================
				-- Export file
				--=========================================================================================================================================
				SELECT @TheCount = COUNT(*) FROM #DataToExport

				UPDATE #TMP_Req_List 
				SET RecordCount = @TheCount 
				WHERE Req_Type = @Req_type

				IF @TheCount > 0
				BEGIN
					UPDATE #TMP_Req_List 
					SET DestinationFileName = @Filename
						, LINK =  @PathAndFilename
					WHERE Req_Type = @Req_type

					-- Create a filesystem object
					EXEC @hr = sp_OACreate 'Scripting.FileSystemObject', @fso OUT
					IF @hr <> 0
					BEGIN
						EXEC sp_OAGetErrorInfo @fso, @src OUT, @desc OUT
						SELECT hr = CONVERT(varbinary(4),@hr), Source = @src, Description = @desc
						RETURN
					END
					
					/*Open a text file
					Parameters are object.OpenTextFile(filename[, iomode[, create[,
					format]]])
					ioMode constants are:
					1- ForReading
					2 - ForWriting
					8 - ForAppending
					*/
					SET @IOMode = 2

					EXEC @hr = sp_OAMethod @fso, 'OpenTextFile', @ts OUT, @PathAndFilename, @IOMode, true
					IF @hr <> 0
					BEGIN
						SELECT 'Error opening text file: ' + @PathAndFilename AS ReportStatus
						EXECUTE sp_OADestroy @fso
						RETURN
					END

					--Write out the custom data.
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

				END
				FETCH NEXT FROM Type_Cursor INTO @Req_type
			END

			CLOSE type_cursor
			DEALLOCATE type_cursor

			SET @I = @I + 1
		END

		--=========================================================================================================================================================================
		-- Create email to send to Client that there is a file for them to retreive
		--=========================================================================================================================================================================
		DECLARE @Output_Name VARCHAR(50)
		SET @Output_Name = 'Duke_CLEARANCE_Test_Export'

		DECLARE @EmailSubject		VARCHAR(255)
		DECLARE @EmailTO			VARCHAR(500)
		DECLARE @EmailCC			VARCHAR(500)
		DECLARE @EmailBC			VARCHAR(500)
		DECLARE @EmailProfileName	VARCHAR(255)
		DECLARE @EmailFrom			VARCHAR(255)
		DECLARE @EmailImportance	VARCHAR(40)
		DECLARE @EmailSensitivity	VARCHAR(40)
		DECLARE @EmailBody			NVARCHAR(MAX)
		DECLARE @FileAttachments 	VARCHAR(MAX)

		SELECT	@EmailSubject		= EmailSubject
				, @EmailTO = 'randy.frain@examinetics.com'
				--, @EmailTO			= EmailTo
				--, @EmailCC			= EmailCC
				--, @EmailBC			= EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom		= NULLIF(EmailFrom , 'Default')
				, @EmailImportance	= EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM EXM_QC_DESTINATION
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date AND End_Date 
			AND Deleted = 0  

		SET @EmailBody =
			N'<H2>Duke CLEARANCE Files From Examinetics</H2>'
			+ N'<H4>There are CLEARANCE files attached in this email.</H4>';

		IF EXISTS (SELECT 1 FROM #TBL_RESULTS)
		BEGIN

			SET @EmailBody = @EmailBody
							+ N'<H4>There are Employee(s) with out a Employee ID in the files.  Below are the details.</H4>'
							+ N'<table border="1">'
							+ N'<tr>'
							+ N'<th>XID</th>'
							+ N'<th>Last Name</th>'
							+ N'<th>First Name</th>'
							+ N'<th>Facility</th>'
							+ N'<th>Test Date</th>'
							+ N'</tr>' 
							+ N'<center>'
							+ CAST((SELECT DISTINCT
											td = XID, '',
											td = LAST_NAME, '',
											td = FIRST_NAME, '',
											td = FACILITY, '',
											td = CONVERT(CHAR(10), TEST_DATE, 101), ''
									FROM #TBL_RESULTS
									ORDER BY LAST_NAME
											, FIRST_NAME
									FOR XML PATH('tr'), TYPE 
								) AS NVARCHAR(MAX) ) 
								+ N'</table>' ;
		END
		
		SET @FileAttachments = (SELECT RTRIM(LTRIM(STUFF((	SELECT ';' + LINK
								FROM #TMP_Req_List
								FOR XML PATH('')),1,1,''))))

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = @EmailSubject
				, @body = @EmailBody
				, @body_format = 'HTML' 
				, @file_attachments = @fileattachments
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
		END
	END

--END



--GO


