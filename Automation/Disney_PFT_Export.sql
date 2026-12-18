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

		--=========================================================================================================
		-- Create #DataToExport
		--=========================================================================================================
		INSERT INTO #DataToExport (Line)
			SELECT	COALESCE(A, '') + ','
					+ COALESCE(B, '') + ','
					+ COALESCE(C, '') + ','
					+ COALESCE(D, '') + ','
					+ COALESCE(E, '') + ','
					+ COALESCE(F, '') + ','
					+ COALESCE(G, '') + ','
					+ COALESCE(H, '') + ','
					+ COALESCE(I, '') + ','
					+ COALESCE(J, '') + ','
					+ COALESCE(K, '') + ','
					+ COALESCE(L, '') + ','
					+ COALESCE(M, '') + ','
					+ COALESCE(N, '') + ','
					+ COALESCE(O, '') + ','
					+ COALESCE(P, '') + ','
					+ COALESCE(Q, '') + ','
					+ COALESCE(R, '') + ','
					+ COALESCE(S, '') + ','
					+ COALESCE(T, '') + ','
					+ COALESCE(U, '') + ','
					+ COALESCE(V, '') + ','
					+ COALESCE(W, '') + ','
					+ COALESCE(X, '') + ','
					+ COALESCE(Y, '') + ','
					+ COALESCE(Z, '') + ','
					+ COALESCE(AA, '') + ','
					+ COALESCE(AB, '') + ','
					+ COALESCE(AC, '') + ','
					+ COALESCE(AD, '') + ','
					+ COALESCE(AE, '') + ','
					+ COALESCE(AF, '') + ','
					+ COALESCE(AG, '') + ','
					+ COALESCE(AH, '') + ','
					+ COALESCE(AI, '') + ','
					+ COALESCE(AJ, '') + ','
					+ COALESCE(AK, '') + ','
					+ COALESCE(AL, '') + ','
					+ COALESCE(AM, '') + ','
					+ COALESCE(AN, '') + ','
					+ COALESCE(AO, '') + ','
					+ COALESCE(AP, '') + ','
					+ COALESCE(AQ, '') + ','
					+ COALESCE(AR, '') + ','
					+ COALESCE([AS], '') + ','
					+ COALESCE(AT, '') + ','
					+ COALESCE(AU, '') + ','
					+ COALESCE(AV, '') + ','
					+ COALESCE(AW, '') + ','
					+ COALESCE(AX, '') + ','
					+ COALESCE(AY, '') + ','
					+ COALESCE(AZ, '') + ','
					+ COALESCE(BA, '') + ','
					+ COALESCE(BB, '') + ','
					+ COALESCE(BC, '') + ','
					+ COALESCE(BD, '') + ','
					+ COALESCE(BE, '') + ','
					+ COALESCE(BF, '') + ','
					+ COALESCE(BG, '') + ','
					+ COALESCE(BH, '') + ','
					+ COALESCE(BI, '') + ','
					+ COALESCE(BJ, '') + ','
					+ COALESCE(BK, '') + ','
					+ COALESCE(BL, '') + ','
					+ COALESCE(BM, '') + ','
					+ COALESCE(BN, '') + ','
					+ COALESCE(BO, '') + ','
					+ COALESCE(BP, '') + ','
					+ COALESCE(BQ, '') + ','
					+ COALESCE(BR, '') + ','
					+ COALESCE(BS, '') + ','
					+ COALESCE(BT, '') + ','
					+ COALESCE(BU, '') + ','
					+ COALESCE(BV, '') + ','
					+ COALESCE(BW, '') AS LINE
			FROM
			(
				SELECT	DISTINCT P.SECOND_ID							AS A
						, '"' + P.LAST_NAME + ', ' + P.FIRST_NAME + '"'	AS B
						, CASE WHEN S.EFFORT_NUM = 'S' THEN 'SPEB' ELSE 'SPES' END AS C
						, '' AS D
						, '' AS E
						, '' AS F
						, '' AS G
						, '' AS H
						, '' AS I
						, '' AS J
						, '' AS K
						, '' AS L
						, '' AS M
						, '' AS N
						, '' AS O
						, '' AS P
						, '' AS Q
						, '' AS R
						, '' AS S
						, '' AS T
						, '' AS U
						, '' AS V
						, '' AS W
						, 'Examinetics' AS X
						, '' AS Y
						, '' AS Z
						, '' AS AA
						, '' AS AB
						, '' AS AC
						, '' AS AD
						, '' AS AE
						, '' AS AF
						, '' AS AG
						, CONVERT(VARCHAR(10), SY.TEST_DATE, 101) AS AH
						, CONVERT(VARCHAR(5), SY.TEST_TIME, 108) AS AI
						, 'externalprovider' AS AJ
						, CONVERT(VARCHAR(1), S.EFFORT_NUM) AS AK
						, '' AS AL
						, CONVERT(VARCHAR(10), CONVERT(DEC(10,2), SY.HEIGHT * 2.54)) AS AM	-- HEIGHT (cm)
						, CONVERT(VARCHAR(10), CONVERT(DEC(10,2), CV.WEIGHT	* 0.453592)) AS AN	-- Weight (kg)
						, CASE WHEN P.GENDER = 'Female' THEN 'F' ELSE 'M' END AS AO
						, CASE P.RACE WHEN 'Black' THEN 'R3' ELSE 'RS' END AS AP
						, CONVERT(VARCHAR(10), P.BIRTH_DATE, 101) AS AQ
						, 'NHANESIII' AS AR
						, '' AS [AS]
						, '' AS AT
						, '' AS AU
						, CONVERT(VARCHAR(5), CONVERT(INT, S.FVC * 1000)) AS AV
						, '' AS AW
						, CONVERT(VARCHAR(5), CONVERT(INT, S.FEV_1 * 1000)) AS AX
						, '' AS AY
						, '' AS AZ
						, CONVERT(VARCHAR(5), CASE WHEN SP.FEF_25_75 = 0 THEN 0 ELSE ROUND(CONVERT(FLOAT, S.FEF_25_75 / SP.FEF_25_75) * 100, 1) END) AS BA
						, '' AS BB
						, '' AS BC
						, '' AS BD
						, CONVERT(VARCHAR(5), CONVERT(INT, SP.FVC * 1000)) AS BE
						, CONVERT(VARCHAR(5), CONVERT(INT, SP.FEV_1 * 1000))  AS BF
						, '' AS BG
						, CONVERT(VARCHAR(5), CASE WHEN SP.FVC = 0 THEN 0 ELSE ROUND(CONVERT(FLOAT, SP.FEV_1 / SP.FVC) * 100, 1) END) AS BH
						, '' AS BI
						, '' AS BJ
						, '' AS BK
						, '' AS BL
						, '' AS BM
						, '' AS BN
						, '' AS BO
						, '1' AS BP
						, '1' AS BQ
						, '1' AS BR
						, '1' AS BS
						, '1' AS BT
						, '1' AS BU
						, '0' AS BV
						, '0' AS BW
				FROM dbo.SPIROMETRY SY
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = SY.BATCH_ID
					INNER JOIN dbo.SPIROEFFORT S ON S.EMPLOYEE_ID = SY.EMPLOYEE_ID
												AND S.TEST_DATE = SY.TEST_DATE
												AND S.TEST_TIME = SY.TEST_TIME
												AND S.EFFORT_NUM <> 'P'
					INNER JOIN dbo.SPIROEFFORT SP ON SP.EMPLOYEE_ID = SY.EMPLOYEE_ID
												AND SP.TEST_DATE = SY.TEST_DATE
												AND SP.TEST_TIME = SY.TEST_TIME
												AND SP.EFFORT_NUM = 'P'
					INNER JOIN  dbo.CVISIT CV ON CV.EMPLOYEE_ID = SY.EMPLOYEE_ID
					INNER JOIN dbo.BATCH B1 ON B1.BATCH_ID = CV.BATCH_ID
											AND B1.WO_No = B.WO_No
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = SY.EMPLOYEE_ID
					INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
				WHERE SY.ORG2_ID = @ORG2_ID
					AND B.WO_No = @WO_NO
			) X1
			ORDER BY B, C, AK

		IF EXISTS (SELECT 1 FROM #DataToExport) 
		BEGIN


			SELECT @Filename = 'Spirometry_' + @WO_NO + '_'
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