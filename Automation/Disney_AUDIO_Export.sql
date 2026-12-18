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
	DECLARE @IOMode		INT	;SET @IOMode = 2 
	DECLARE @property	VARCHAR(255)
	DECLARE @RETURN		VARCHAR(255)
	DECLARE @src		VARCHAR(255)
	DECLARE @desc		VARCHAR(255)

	SET @ORG2_ID	= '112096'
	SET @PARM_DATE	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @EXT		= 'csv'
	SET @Path		= '\\mercator\CDF\OutGoing\DISNEY'
	SET @PARM_START = DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @PARM_DATE), @PARM_DATE))
	SET @PARM_STOP	= DATEADD(WEEK, -1, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))
	--SELECT CONVERT(XML, @ExamType)

	--SELECT @PARM_START, @PARM_STOP
	SET @WO_NO = '482604'
	--=========================================================================================================
	-- Create #TBL_WOs
	--=========================================================================================================
	IF OBJECT_ID('tempdb..#TBL_WOs') IS NOT NULL
		DROP TABLE #TBL_WOs

	CREATE TABLE #TBL_WOs
	(
		ID		INT IDENTITY(1,1) NOT NULL
		, WO_No	VARCHAR(20)
	)

	INSERT INTO #TBL_WOs (WO_No)
		SELECT	WOH.No_						AS WO_No
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
															AND C.[Company No_] = @ORG2_ID
		--WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		WHERE WOH.No_ = @WO_NO
			AND WOH.service_type IN ('AUDIO', 'MMP')
		ORDER BY WOH.[Service End Date]

	--SELECT * FROM #TBL_WOs

	--=========================================================================================================
	-- Create File
	--=========================================================================================================
	IF (SELECT COUNT(*) FROM #TBL_WOs) > 0
	BEGIN
		SET @I = 1
		SET @WO_CT = (SELECT MAX(ID) FROM #TBL_WOs)

		WHILE @I <= @WO_CT
		BEGIN
			SELECT @WO_NO = WO_No FROM #TBL_WOs WHERE ID = @I
		
			IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
				DROP TABLE #DataToExport
			CREATE TABLE #DataToExport
			(
				Sort	INT IDENTITY
				, Line	VARCHAR(MAX)
			)

			IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
				DROP TABLE #TMP_CDF_CURRENT

	--=========================================================================================================
	-- Create #TMP_CDF_CURRENT
	--=========================================================================================================
			SELECT	COALESCE([Pat No], '') + ','
					+ COALESCE([Surname], '') + ','
					+ COALESCE([Forenames], '') + ','
					+ COALESCE([Last Test], '') + ','
					+ COALESCE([Time of Test], '') + ','
					+ COALESCE([Previous Test], '') + ','
					+ COALESCE([Date of Birth], '') + ','
					+ COALESCE([Categorisation], '') + ','
					+ COALESCE([Position/Rank], '') + ','
					+ COALESCE([Dept/Unit], '') + ','
					+ COALESCE([Company], '') + ','
					+ COALESCE([Location], '') + ','
					+ COALESCE([Sex], '') + ','
					+ COALESCE([Examiner], '') + ','
					+ COALESCE([Recall Data], '') + ','
					+ COALESCE([Status], '') + ','
					+ COALESCE([Date Joined], '') + ','
					+ COALESCE([Date Left], '') + ','
					+ COALESCE([Leaving Reason], '') + ','
					+ COALESCE([Length of Service], '') + ','
					+ COALESCE([X], '') + ','
					+ COALESCE([Serial No.], '') + ','
					+ COALESCE([Calibrated], '') + ','
					+ COALESCE([F1], '') + ','
					+ COALESCE([F2], '') + ','
					+ COALESCE([F3], '') + ','
					+ COALESCE([Notes], '') + ','
					+ COALESCE([Address1], '') + ','
					+ COALESCE([Address2], '') + ','
					+ COALESCE([Address3], '') + ','
					+ COALESCE([Address4], '') + ','
					+ COALESCE([Address5], '') + ','
					+ COALESCE([Address6], '') + ','
					+ COALESCE([L_250Hz], '') + ','
					+ COALESCE([L_500Hz], '') + ','
					+ COALESCE([L_1KHz], '') + ','
					+ COALESCE([L_1.5kHz], '') + ','
					+ COALESCE([L_2kHz], '') + ','
					+ COALESCE([L_3kHz], '') + ','
					+ COALESCE([L_4kHz], '') + ','
					+ COALESCE([L_6kHz], '') + ','
					+ COALESCE([L_8kHz], '') + ','
					+ COALESCE([R_250Hz], '') + ','
					+ COALESCE([R_500Hz], '') + ','
					+ COALESCE([R_1KHz], '') + ','
					+ COALESCE([R_1.5kHz], '') + ','
					+ COALESCE([R_2kHz], '') + ','
					+ COALESCE([R_3kHz], '') + ','
					+ COALESCE([R_4kHz], '') + ','
					+ COALESCE([R_6kHz], '') + ','
					+ COALESCE([R_8kHz], '') AS LINE
			INTO #TMP_CDF_CURRENT
			FROM
			(
				SELECT	P.SECOND_ID		AS [Pat No]
						, P.LAST_NAME	AS Surname
						, P.FIRST_NAME	AS Forenames
						, CONVERT(VARCHAR(10), H.TEST_DATE, 103)	AS [Last Test]
						, CASE	WHEN DATEPART(HOUR, H.TEST_TIME) > 12 THEN CONVERT(VARCHAR(12), DATEADD(HOUR, -12, H.TEST_TIME), 108) +' PM'
								WHEN DATEPART(HOUR, H.TEST_TIME) = 12 THEN CONVERT(VARCHAR(28), H.TEST_TIME, 108) +' PM'
								ELSE CONVERT(VARCHAR(12), H.TEST_TIME, 108) +' AM' END AS [Time Of Test]
						, ''	AS [Previous Test]
						, CONVERT(VARCHAR(10), P.BIRTH_DATE, 103)	AS [Date of Birth]
						, ''					AS [Categorisation]
						, ''					AS [Position/Rank]
						, ''					AS [Dept/Unit]
						, ''					AS [Company]
						, O9.ORG_NAME			AS [Location]
						, ''					AS [Sex]
						, 'externalprovider'	AS [Examiner]
						, ''					AS [Recall Data]
						, ''					AS [Status]
						, ''					AS [Date Joined]
						, ''					AS [Date Left]
						, ''					AS [Leaving Reason]
						, ''					AS [Length of Service]
						, ''					AS [X]
						, ''					AS [Serial No.] 
						, CONVERT(VARCHAR(10), H.D1, 103)	AS [Calibrated]
						, ''					AS [F1]
						, ''					AS [F2]
						, ''					AS [F3]
						, ''					AS [Notes]
						, ''					AS [Address1]
						, ''					AS [Address2]
						, ''					AS [Address3]
						, ''					AS [Address4]
						, ''					AS [Address5]
						, ''					AS [Address6]
						, ''					AS [L_250Hz]
						, CONVERT(VARCHAR(5), H.LEFT_500HZ)	AS [L_500Hz]
						, CONVERT(VARCHAR(5), H.LEFT_1KHZ)	AS [L_1KHz]
						, ''					AS [L_1.5kHz]
						, CONVERT(VARCHAR(5), H.LEFT_2KHZ)	AS [L_2kHz]
						, CONVERT(VARCHAR(5), H.LEFT_3KHZ)	AS [L_3kHz]
						, CONVERT(VARCHAR(5), H.LEFT_4KHZ)	AS [L_4kHz]
						, CONVERT(VARCHAR(5), H.LEFT_6KHZ)	AS [L_6kHz]
						, CONVERT(VARCHAR(5), H.LEFT_8KHZ)	AS [L_8kHz]
						, ''								AS [R_250Hz]
						, CONVERT(VARCHAR(5), H.RIGHT_500HZ) AS [R_500Hz]
						, CONVERT(VARCHAR(5), H.RIGHT_1KHZ)	 AS [R_1KHz]
						, ''								AS [R_1.5kHz]
						, CONVERT(VARCHAR(5), H.RIGHT_2KHZ) AS [R_2kHz]
						, CONVERT(VARCHAR(5), H.RIGHT_3KHZ) AS [R_3kHz]
						, CONVERT(VARCHAR(5), H.RIGHT_4KHZ) AS [R_4kHz]
						, CONVERT(VARCHAR(5), H.RIGHT_6KHZ) AS [R_6kHz]
						, CONVERT(VARCHAR(5), H.RIGHT_8KHZ) AS [R_8kHz]
				FROM dbo.HEARING H
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
					INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
				WHERE H.ORG2_ID = @ORG2_ID
					AND B.WO_No = @WO_NO
			) X

		--=========================================================================================================
		-- Create #DataToExport
		--=========================================================================================================
		IF EXISTS (SELECT 1 FROM #TMP_CDF_CURRENT) 
		BEGIN
			INSERT INTO #DataToExport (Line)
				SELECT	''

				UNION ALL
				SELECT	'Pat No,Surname,Forenames,Last Test,Time of Test,Previous Test,Date of Birth,Categorisation,Position/Rank,Dept/Unit,Company,Location'
						+ ',Sex,Examiner,Recall Data,Status,Date Joined,Date Left,Leaving Reason,Length of Service,,Serial No.,Calibrated,F1,F2,F3,Notes'
						+ ',Address1,Address2,Address3,Address4,Address5,Address6'
						+ ',250Hz,500Hz,1KHz,1.5kHz,2kHz,3kHz,4kHz,6kHz,8kHz,250Hz,500Hz,1KHz,1.5kHz,2kHz,3kHz,4kHz,6kHz,8kHz'

				UNION ALL
				SELECT	LINE
				FROM #TMP_CDF_CURRENT

			--SELECT * FROM #DataToExport

			SELECT @Filename = 'Audio_' + @WO_NO + '_'
								+ CONVERT(VARCHAR(8), GETDATE(), 112) + '_' + REPLACE(CONVERT(VARCHAR(8), GETDATE(), 108), ':', '') 
								+ REPLACE('.' + @EXT, '..', '.')

			SET @PathAndFilename =  @Path + '\' + @Filename
			--SELECT @Path, @Filename, @PathAndFilename

			--=========================================================================================================================================================================
			-- Export file
			--=========================================================================================================================================================================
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
		END

			SET @I = @I + 1
		END


	END