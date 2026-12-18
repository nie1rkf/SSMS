USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


/***************************************************************************************************************/
ALTER PROCEDURE [dbo].[up_EXM_Export_DUKE_AUDIO_V2]
AS

SET NOCOUNT ON
BEGIN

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
	DECLARE @src		VARCHAR(255)
	DECLARE @desc		VARCHAR(255)

	SET @ORG2_ID	= '111016'
	SET @PARM_DATE	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @Template	= 'TEMPLATE1,TEMPLATE2,TEMPLATE3,TEMPLATE4'
	SET @ExamType	= '<types><type>'+ REPLACE(RTRIM(REPLACE(@Template, ',',' ')), ' ', '</type><type>') + '</type></types>'
	SET @EXT		= 'csv'
	SET @Path		= '\\Mercator\cdf\OutGoing\DukeEnergy'
	SET @PARM_START = DATEADD(WEEK, -6, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @PARM_DATE), @PARM_DATE))
	SET @PARM_STOP	= DATEADD(WEEK, -6, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))
	--SELECT CONVERT(XML, @ExamType)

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
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
															AND C.[Company No_] = @ORG2_ID
		WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN ('AUDIO', 'MMP')
		ORDER BY WOH.[Service End Date]

	--SELECT * FROM #TBL_WOs
	--=========================================================================================================
	-- Create #TBL_TESTS
	--=========================================================================================================
	IF (SELECT COUNT(*) FROM #TBL_WOs) > 0
	BEGIN
		IF OBJECT_ID('tempdb..#RESULTS') IS NOT NULL
			DROP TABLE #RESULTS

		CREATE TABLE #RESULTS
		(
			Sort	INT IDENTITY
			, Line	VARCHAR(256)
			, LINK	VARCHAR(256)
		)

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

		--=========================================================================================================================================
		-- Create Files
		--=========================================================================================================================================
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
				SELECT @Filename = REPLACE(@Req_Type, 'TEMPLATE', 'DukeEnergy_Audiotest') + '_'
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
				--TEMPLATE1
				IF @Req_type = 'TEMPLATE1'		
				BEGIN
					TRUNCATE TABLE #DataToExport

					IF NOT EXISTS (SELECT 1 FROM dbo.EXMCDF_DUKE_AUDIO WHERE WO_NO = @WO_NO AND COALESCE(CO_EMPLOYEE_ID, '') = '')
					BEGIN
						INSERT INTO #DataToExport (Line)
							SELECT	Template1 			
							FROM dbo.EXMCDF_DUKE_AUDIO
							WHERE WO_NO = @WO_NO 
							ORDER BY CASE WHEN ISNUMERIC(CO_EMPLOYEE_ID) <> 1 THEN 1 ELSE 2 END
									, CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END
					ELSE
					BEGIN
						INSERT INTO #RESULTS (LINE) 
							VALUES ('BAD SECOND_IDs prevent generation of ' + @Req_type + ' file.' )
					END				
				END 
				-- TEMPLATE1
				--=========================================================================================================================================

				--=========================================================================================================================================
				--TEMPLATE2
				IF @Req_type = 'TEMPLATE2'		
				BEGIN
					TRUNCATE TABLE #DataToExport

					IF NOT EXISTS (SELECT 1 FROM dbo.EXMCDF_DUKE_AUDIO 	WHERE WO_NO = @WO_NO AND COALESCE(CO_EMPLOYEE_ID, '') = '')
					BEGIN
						INSERT INTO #DataToExport (Line)
							SELECT	Template2
							FROM dbo.EXMCDF_DUKE_AUDIO
							WHERE WO_NO = @WO_NO 
							ORDER BY CASE WHEN ISNUMERIC(CO_EMPLOYEE_ID) <> 1 THEN 1 ELSE 2 END
									, CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END
					ELSE
					BEGIN
						INSERT INTO #RESULTS (LINE) 
							VALUES ('BAD SECOND_IDs prevent generation of ' + @Req_type + ' file.' )
					END				
				END 
				-- TEMPLATE2
				--=========================================================================================================================================

				--=========================================================================================================================================
				--TEMPLATE3
				IF @Req_type = 'TEMPLATE3'		
				BEGIN
					TRUNCATE TABLE #DataToExport

					IF NOT EXISTS (SELECT 1 FROM dbo.EXMCDF_DUKE_AUDIO 	WHERE WO_NO = @WO_NO AND COALESCE(CO_EMPLOYEE_ID, '') = '')
					BEGIN
						INSERT INTO #DataToExport (Line)
							SELECT	Template3
							FROM dbo.EXMCDF_DUKE_AUDIO
							WHERE WO_NO = @WO_NO 
							ORDER BY CASE WHEN ISNUMERIC(CO_EMPLOYEE_ID) <> 1 THEN 1 ELSE 2 END
									, CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END
					ELSE
					BEGIN
						INSERT INTO #RESULTS (LINE) 
							VALUES ('BAD SECOND_IDs prevent generation of ' + @Req_type + ' file.' )
					END				
				END
				-- TEMPLATE3
				--=========================================================================================================================================

				--=========================================================================================================================================
				--TEMPLATE4
				IF @Req_type = 'TEMPLATE4'		
				BEGIN
					TRUNCATE TABLE #DataToExport

					IF NOT EXISTS (SELECT 1 FROM dbo.EXMCDF_DUKE_AUDIO 	WHERE WO_NO = @WO_NO AND COALESCE(CO_EMPLOYEE_ID, '') = '')
					BEGIN
						INSERT INTO #DataToExport (Line)
							SELECT	Template4 			
							FROM dbo.EXMCDF_DUKE_AUDIO
							WHERE WO_NO = @WO_NO 
							ORDER BY CASE WHEN ISNUMERIC(CO_EMPLOYEE_ID) <> 1 THEN 1 ELSE 2 END
									, CO_EMPLOYEE_ID
									, RECORD_DATE
									, RECORD_TIME
					END
					ELSE
					BEGIN
						INSERT INTO #RESULTS (LINE) 
							VALUES ('BAD SECOND_IDs prevent generation of ' + @Req_type + ' file.' )
					END				
				END 
				-- TEMPLATE4
				--=========================================================================================================================================

				--=========================================================================================================================================
				-- Export file
				--=========================================================================================================================================
				SELECT @TheCount = COUNT(*) FROM #DataToExport

				UPDATE #TMP_Req_List 
				SET RecordCount = @TheCount 
				WHERE Req_Type = @Req_type
			
		--			SELECT * FROM #DataToExport order by sort 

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
						SELECT hr=CONVERT(varbinary(4),@hr), Source=@src, Description=@desc
						RETURN
					END
					--PRINT @fso
						
					/*Open a text file
					Parameters are object.OpenTextFile(filename[, iomode[, create[,
					format]]])
					ioMode constants are:
					1- ForReading
					2 - ForWriting
					8 - ForAppending
					*/
					EXEC @hr = sp_OAMethod @fso, 'OpenTextFile', @ts OUT, @PathAndFilename, 8, true
					IF @hr <> 0
					BEGIN
						EXEC sp_OAGetErrorInfo @fso, @src OUT, @desc OUT
						SELECT hr=CONVERT(varbinary(4),@hr), Source=@src, Description=@desc
						RETURN
					END
					--PRINT @ts

					--Write out the custom data
					DECLARE @Line VARCHAR(MAX)
					DECLARE Line_Cursor CURSOR FOR
						SELECT Line
						FROM #DataToExport 
						ORDER BY Sort 

					OPEN Line_Cursor
					FETCH NEXT FROM Line_Cursor INTO @Line

					WHILE @@FETCH_STATUS = 0
					BEGIN
						EXEC @hr = sp_OAMethod @ts, 'WriteLine', NULL, @Line
						IF @hr <> 0
						BEGIN
							EXEC sp_OAGetErrorInfo @ts, @src OUT, @desc OUT
							SELECT hr=CONVERT(varbinary(4),@hr), Source=@src, Description=@desc
							RETURN
						END
						FETCH NEXT FROM Line_Cursor INTO @Line
					END
					CLOSE Line_Cursor
					DEALLOCATE Line_Cursor

					-- Close the text stream
					EXEC @hr = sp_OAMethod @ts, 'Close', NULL
					IF @hr <> 0
					BEGIN
						EXEC sp_OAGetErrorInfo @ts, @src OUT, @desc OUT
						SELECT hr=CONVERT(varbinary(4),@hr), Source=@src, Description=@desc
						RETURN
					END
					-- 
					EXECUTE sp_OADestroy @ts
					EXECUTE sp_OADestroy @fso

					INSERT INTO #RESULTS (LINE, LINK) 
						SELECT	CONVERT(VARCHAR(16), @TheCount) + ' ' + @Req_type + ' records written to ' +
								@Path + '\' + @Filename
								, @Path + '\' + @Filename	
				END
				ELSE
				BEGIN
					INSERT INTO #RESULTS (LINE) 
						SELECT '0 ' + @Req_type + ' records written'
				END

				FETCH NEXT FROM Type_Cursor INTO @Req_type
			END

			CLOSE type_cursor
			DEALLOCATE type_cursor

			SELECT	0			AS Sort
					, 'FOLDER'	AS ReportStatus
					, @Path		AS LINK 
			UNION ALL
			SELECT	Sort
					, LINE AS ReportStatus
					, LINK 
			FROM #RESULTS 
			ORDER BY Sort 

			SET @I = @I + 1
		END
	END

	--=========================================================================================================================================================================
	-- Create email to send to Client that there is a file for them to retreive
	--=========================================================================================================================================================================
	DECLARE @Output_Name VARCHAR(50)
	SET @Output_Name = 'Duke_AUDIO_Test_Export'

	DECLARE @EmailSubject		VARCHAR(255)
	DECLARE @EmailTO			VARCHAR(500)
	DECLARE @EmailCC			VARCHAR(500)
	DECLARE @EmailBC			VARCHAR(500)
	DECLARE @EmailProfileName	VARCHAR(255)
	DECLARE @EmailFrom			VARCHAR(255)
	DECLARE @EmailImportance	VARCHAR(40)
	DECLARE @EmailSensitivity	VARCHAR(40)
	DECLARE @EmailBody			NVARCHAR(MAX)
	DECLARE @PGP_Filename		VARCHAR(100)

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
		N'<H2>Duke AUDIO Files From Examinetics</H2>'
		+ N'<H4>There are AUDIO files available at sftp.examinetics.com in your /Outbound folder.</H4>';

		EXEC msdb.dbo.sp_send_dbmail 
			@profile_name = @EmailProfileName 
			, @recipients =  @EmailTO
			, @copy_recipients = @EmailCC
			, @blind_copy_recipients = @EmailBC
			, @from_address = @EmailFrom 
			, @subject = @EmailSubject
			, @body = @EmailBody
			, @body_format = 'HTML' 
			, @importance = @EmailImportance
			, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'

END

GO


