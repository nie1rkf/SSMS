USE [DataPipe_PROD]
	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
		DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID							INT IDENTITY(1,1) NOT NULL
		, WO_No						VARCHAR(20)
		, Source_Type				VARCHAR(20)
		, Source_Detail				VARCHAR(100)
		, Description				VARCHAR(50)
		, FirstTestDate				DATETIME
		, LastTestDate				DATETIME
		, BATCH_ID					VARCHAR(20)
		, MMP_Total_Participants	INT
		, ILOX_Tests_Expected		INT
		, ILOX_Tests_Imported		INT
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_ILOX') IS NOT NULL
	DROP TABLE #TMP_NEW_ILOX

	CREATE TABLE #TMP_NEW_ILOX
	(
		ID				INT IDENTITY(1,1) NOT NULL
		, EMPLOYEE_ID	VARCHAR(25) 
		, TEST_DATE		DATETIME 
		, TEST_TIME		DATETIME 
		, MOD_USR_NAME	VARCHAR(20) 
		, MOD_DATE_TIME DATETIME 
		, ORG1_ID		VARCHAR(12) 
		, ORG2_ID		VARCHAR(12) 
		, ORG9_ID		VARCHAR(12)
		, BATCH_ID		VARCHAR(20)
	)

	DECLARE @Date_DefaultTime	DATETIME
	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Personnel's ORG2_ID
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID
	DECLARE @VAR_Source_Detail	VARCHAR(100)-- Source_Detail
	DECLARE @VAR_Description	VARCHAR(50)	-- Description

	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_CurrentUser	= 'PHS_Feed'				-- Default MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'				-- Default ORG1ID
	SET @VAR_ORG2_ID		= '100813'					-- Default ORG2_ID
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_Source_Detail	= 'PHS'
	SET @VAR_Description	= 'PHS Vendor For Martin Marietta'

	DECLARE @PARM_LOGID INT

	INSERT INTO dbo.EXMCDF_DataImportLog_MartinMarietta_XRAY(LoadedDate, SourceFileName, RecordCount)
		VALUES (GETDATE(), 'Manually Created', 10)

	SET @PARM_LOGID = (SELECT MAX(ID) FROM dbo.EXMCDF_DataImportLog_MartinMarietta_XRAY)

	--INSERT INTO dbo.EXMCDF_DataImport_MartinMarietta_XRAY(LOG_ID, LoadedDate, WO_No, ORG2_ID, ORG9_ID, EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, TEST_DATE, TEST_TIME)
		--SELECT	@PARM_LOGID, GETDATE(), WO_No, ORG2_ID, ORG9_ID, EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, TEST_DATE, '1900-01-01 00:00:00.000'
		--FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO
		--WHERE WO_No = '603992'
		
	INSERT INTO dbo.EXMCDF_DataImport_MartinMarietta_XRAY(LOG_ID, LoadedDate, WO_No, ORG2_ID, ORG9_ID, EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, TEST_DATE, TEST_TIME, XRAY_REF)
		values (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '17676909', '940673', 'ADAMS', 'JEREMY', '07/25/1985', '01/13/2022', '1900-01-01 00:00:00.000', '83116761')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '17766107', '942595', 'BROWN', 'STEPHEN', '05/11/1973', '01/13/2022', '1900-01-01 00:00:00.000', '83116762')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '17689536', '940804', 'FLYNT', 'KYLE', '07/22/1978', '01/13/2022', '1900-01-01 00:00:00.000', '83116763')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '17541562', '938307', 'FORBES', 'STEVEN', '06/28/1966', '01/13/2022', '1900-01-01 00:00:00.000', '83116763')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '3140956', '555025', 'FREEMAN', 'CURTIS', '08/12/1979', '01/13/2022', '1900-01-01 00:00:00.000', '83116763')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '19189226', '977360', 'HICKS JR', 'JAMES', '02/21/1968', '01/13/2022', '1900-01-01 00:00:00.000', '83116763')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '19032454', '973327', 'MARTIN', 'COREY', '10/26/1974', '01/13/2022', '1900-01-01 00:00:00.000', '83116764')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '14709010', '703497', 'MOORE', 'RICK', '07/14/1960', '01/13/2022', '1900-01-01 00:00:00.000', '83116765')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '18782800', '967092', 'WAITS', 'JUSTIN', '11/26/1992', '01/13/2022', '1900-01-01 00:00:00.000', '83116766')
		, (@PARM_LOGID, GETDATE(), '505136', '100813', '21311', '17499980', '936838', 'WALKER', 'CHARLES', '05/11/1974', '01/13/2022', '1900-01-01 00:00:00.000', '83116766')

	

	/*
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM14' WHERE EMPLOYEE_ID = '3140943'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM04' WHERE EMPLOYEE_ID = '17346349'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM05' WHERE EMPLOYEE_ID = '17470397'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM09' WHERE EMPLOYEE_ID = '18253758'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM06' WHERE EMPLOYEE_ID = '17470458'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM08' WHERE EMPLOYEE_ID = '18157218'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM02' WHERE EMPLOYEE_ID = '17290539'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM12' WHERE EMPLOYEE_ID = '19318914'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM07' WHERE EMPLOYEE_ID = '19318913'
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY SET XRAY_REF = 'MARTINM01' WHERE EMPLOYEE_ID = '16392779'
	*/
	
	--=======================================================================================================================================================
	-- Batch Creation
	--=======================================================================================================================================================
	SET @VAR_WO_No = (SELECT TOP 1 WO_No FROM dbo.EXMCDF_DataImport_MartinMarietta_XRAY WHERE LOG_ID = @PARM_LOGID)
		
	PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_Batch_Creation (WO_No, Source_Type, Source_Detail, Description, FirstTestDate, LastTestDate, MMP_Total_Participants, ILOX_Tests_Expected, ILOX_Tests_Imported)
		SELECT	@VAR_WO_No			AS WO_No
				,'3RD_PARTY'		AS Source_Type
				, @VAR_Source_Detail AS Source_Detail
				, @VAR_Description	AS Description
				, M.FirstTestDate	AS FirstTestDate
				, M.LastTestDate	AS LastTestDate
				, COUNT(DISTINCT EMPLOYEE_ID)	AS MMP_Total_Participants
				, COUNT(EMPLOYEE_ID)			AS ILOX_Tests_Expected	
				, COUNT(EMPLOYEE_ID)			AS ILOX_Tests_Imported	
		FROM dbo.EXMCDF_DataImport_MartinMarietta_XRAY T
			INNER JOIN
				(
					SELECT LOG_ID
							, MIN(TEST_DATE) AS FirstTestDate
							, MAX(TEST_DATE) AS LastTestDate
					FROM dbo.EXMCDF_DataImport_MartinMarietta_XRAY
					GROUP BY LOG_ID
				) M ON M.LOG_ID = T.LOG_ID
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.BATCH_ID IS NULL
		GROUP BY  M.FirstTestDate
				, M.LastTestDate

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_Batch_Creation)
		BEGIN
			BEGIN TRANSACTION
		
			DECLARE @BatchCount				INT 
			DECLARE @BatchCurrentNumberOUT	INT
			DECLARE @BatchNewSerialNumberLow INT
			SET @BatchCount = (SELECT COUNT(*) from #TMP_Batch_Creation)

			EXEC dbo.up_EXM_GetSerialNumber 'BATCH', @BatchCount, @BatchCurrentNumberOUT OUTPUT

			IF @BatchCurrentNumberOUT <= 0 
			BEGIN
				PRINT 'ERROR: Could not acquire new IDs for new batch.' 
				RETURN
			END

			SET @BatchNewSerialNumberLow = @BatchCurrentNumberOUT - (@BatchCount - 1)

			UPDATE #TMP_Batch_Creation
			SET BATCH_ID = @BatchNewSerialNumberLow + (ID-1)

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
									, MMP_Total_Participants, ILOX_Tests_Expected, ILOX_Tests_Imported, ILOX_Date_Imported, ILOX_Name_Importer)
				SELECT	BATCH_ID					AS BATCH_ID
						, @VAR_CurrentUser			AS MOD_USR_NAME
						, GETDATE()					AS MOD_DATE_TIME
						, Description				AS DESCRIPTION
						, WO_No						AS WO_No
						, Source_Type				AS Source_Type
						, @VAR_Source_Detail		AS Source_Detail
						, @VAR_ORG2_ID				AS Company_No
						, FirstTestDate				AS Start
						, LastTestDate				AS Stop
						, 0							AS Historical
						, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
						, MMP_Total_Participants	AS MMP_Total_Participants
						, ILOX_Tests_Expected		AS ILOX_Tests_Expected	
						, ILOX_Tests_Imported		AS ILOX_Tests_Imported	
						, GETDATE()					AS ILOX_Date_Imported		
						, @VAR_CurrentUser			AS ILOX_Name_Importer		
				FROM #TMP_Batch_Creation
			COMMIT

			UPDATE dbo.EXMCDF_DataImport_MartinMarietta_XRAY
			SET	BATCH_ID = @BatchNewSerialNumberLow
			WHERE LOG_ID = @PARM_LOGID
		END
		
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================
		-- Insert into ILOX table
		--=======================================================================================================================================================
		PRINT 'Start Insert into ILOX table ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO	#TMP_NEW_ILOX (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, BATCH_ID)
			SELECT	EMPLOYEE_ID
					, TEST_DATE
					, TEST_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
					, GETDATE()			AS MOD_DATE_TIME
					, @VAR_ORG1_ID		AS ORG1_ID
					, ORG2_ID
					, ORG9_ID
					, BATCH_ID
			FROM dbo.EXMCDF_DataImport_MartinMarietta_XRAY
			WHERE LOG_ID = @PARM_LOGID

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_ILOX)
		BEGIN
			BEGIN TRANSACTION

			INSERT INTO dbo.ILOX (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, BATCH_ID)
				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, BATCH_ID
				FROM #TMP_NEW_ILOX
	
			COMMIT
		
			--=======================================================================================================================================================
			-- Update showing records were added
			--=======================================================================================================================================================
			UPDATE B
			SET	B.ProcessedDate = GETDATE()
				, B.ProcessedStatus = COALESCE(B.ProcessedStatus, 0) + 2
			FROM #TMP_NEW_ILOX T
				INNER JOIN dbo.EXMCDF_DataImport_MartinMarietta_XRAY B ON B.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND B.TEST_DATE = T.TEST_DATE
													AND B.TEST_TIME = T.TEST_TIME
													AND B.LOG_ID = @PARM_LOGID
		END
		--=======================================================================================================================================================
		-- End inserting into Hearing table
		--=======================================================================================================================================================
