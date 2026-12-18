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
		ID						INT IDENTITY(1,1) NOT NULL
		, WO_No					VARCHAR(20)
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

			SELECT	COALESCE([Personnel ID], '') + ','
					+ COALESCE([First Name], '') + ','
					+ COALESCE([Last Name], '') + ','
					+ COALESCE([Middle Initial], '') + ','
					+ COALESCE([Birth Date], '') + ','
					+ COALESCE([Gender], '') + ','
					+ COALESCE([Hire Date], '') + ','
					+ COALESCE([Position], '') + ','
					+ COALESCE([Job], '') + ','
					+ COALESCE([Department], '') + ','
					+ COALESCE([Custom Field 1], '') + ','
					+ COALESCE([Custom Field 2], '') + ','
					+ COALESCE([Custom Field 3], '') + ','
					+ COALESCE([X], '') + ','
					+ COALESCE([Mask Brand], '') + ','
					+ COALESCE([Mask Model], '') + ','
					+ COALESCE([Mask Type], '') + ','
					+ COALESCE([Mask Size], '') + ','
					+ COALESCE([Final Fit Factor], '') + ','
					+ COALESCE([Fit Test Result], '') + ','
					+ COALESCE([Test Date ], '') AS LINE
			INTO #TMP_CDF_CURRENT
			FROM
			(
				SELECT  P.SECOND_ID		AS [Personnel ID]
						, P.FIRST_NAME	AS [First Name]
						, P.LAST_NAME	AS [Last Name]
						, ''			AS [Middle Initial]
						, CONVERT(VARCHAR(10), P.BIRTH_DATE, 101) AS [Birth Date]
						, '' AS [Gender]
						, '' AS [Hire Date]
						, '' AS [Position]
						, '' AS [Job]
						, '' AS [Department]
						, '' AS [Custom Field 1]
						, '' AS [Custom Field 2]
						, '' AS [Custom Field 3]
						, '' AS [X]
						, PPE.T0 AS [Mask Brand]
						, PPE.T1 AS [Mask Model]
						, PPE.T2 AS [Mask Type]
						, PPE.L0 AS [Mask Size]
						, CONVERT(VARCHAR(10), R.QNFT_OVERALL) AS [Final Fit Factor]
						, CASE WHEN R.OVERALL_EVALUATION = 'T' THEN 'Pass' ELSE 'Failed' END AS [Fit Test Result]
						, CONVERT(VARCHAR(10), R.START_DATE, 101) AS [Test Date ]
				FROM dbo.RESPFIT R
					INNER JOIN dbo.PPE ON PPE.PPE_ID = R.PPE_ID
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.EMPLOYEE_ID
					INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
				WHERE R.ORG2_ID = @ORG2_ID
					AND B.WO_No = @WO_NO
			) X

		--=========================================================================================================
		-- Create #DataToExport
		--=========================================================================================================
		IF EXISTS (SELECT 1 FROM #TMP_CDF_CURRENT)
		BEGIN		
			INSERT INTO #DataToExport (Line)
				SELECT	'Personnel ID,First Name,Last Name,Middle Initial,Birth Date,Gender,Hire Date,Position,Job,Department'
						+ ',Custom Field 1,Custom Field 2,Custom Field 3,X,Mask Brand,Mask Model,Mask Type,Mask Size'
						+ ',Final Fit Factor,Fit Test Result,Test Date'

				UNION ALL
				SELECT	LINE
				FROM #TMP_CDF_CURRENT

			-- SELECT * FROM #DataToExport

			SELECT @Filename = 'Respiratory_' + @WO_NO + '_'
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
