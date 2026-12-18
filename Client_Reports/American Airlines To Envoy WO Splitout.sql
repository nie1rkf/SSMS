DECLARE @PARM_AA_WO VARCHAR(20)
DECLARE @PARM_AA_BATCH VARCHAR(20)
DECLARE @PARM_ENVOY_BATCH VARCHAR(20)
DECLARE @PARM_LOGID INT

SET @PARM_AA_WO = '745385'
--SET @PARM_LOGID = 30

	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
		DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID								INT IDENTITY(1,1) NOT NULL
		, WO_No							VARCHAR(20) NOT NULL
		, FirstTestDate					DATETIME NULL
		, LastTestDate					DATETIME NULL
		, BATCH_ID						VARCHAR(20) NULL
		, Hearing_Total_Participants	INT NULL
		, Hearing_Tests_Expected		INT NULL
		, Hearing_Tests_Imported		INT NULL
	)


SELECT @PARM_AA_BATCH = BATCH_ID
FROM dbo.BATCH WHERE WO_No = @PARM_AA_WO
SELECT @PARM_AA_BATCH

SELECT DISTINCT @PARM_LOGID = LOG_ID
FROM dbo.EXMCDF_DataImport_AmericanAirlines
WHERE BATCH_ID = @PARM_AA_BATCH


SELECT count(*) ct
FROM dbo.EXMCDF_DataImport_AmericanAirlines
WHERE BATCH_ID = @PARM_AA_BATCH
	AND ProcessedStatus & 128 = 128
	AND COMPANY IN ('Envoy', 'EA00')

SELECT count(*) ct
FROM dbo.EXMCDF_DataImport_AmericanAirlines
WHERE BATCH_ID = @PARM_AA_BATCH
	AND ProcessedStatus & 128 = 128
	AND COMPANY NOT IN ('Envoy', 'EA00')

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Default MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID
	DECLARE @Date_DefaultTime	DATETIME
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @VAR_CurrentUser	= 'AA_Feed'	
	SET @VAR_ORG1_ID		= 'EXAMINETICS'
	SET @VAR_ORG2_ID		= '164579'	
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'

	DECLARE @ToolkitRulesRunAdministrator	VARCHAR(100)
	SET @ToolkitRulesRunAdministrator = 'AudioBusinessRuleService'

	-- Used at line 1089
	DECLARE @DCP_NameOwner	VARCHAR(20)
	SET @DCP_NameOwner = 'tthompson'

	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	DECLARE @VAR_ORG9_ID					VARCHAR(12)
	DECLARE @VAR_ORG9_NAME					VARCHAR(50)
	DECLARE @VAR_FirstTestDate				DATETIME
	DECLARE @VAR_LastTestDate				DATETIME
	DECLARE @VAR_Hearing_Total_Participants	INT
	DECLARE @VAR_Hearing_Tests_Expected		INT
	DECLARE @VAR_Hearing_Tests_Imported		INT

	DECLARE Cursor_WO cursor FOR
		SELECT	CASE WHEN COMPANY IN ('American Airlines', 'PSA') THEN '298824'
					WHEN COMPANY IN ('Envoy', 'EA00') THEN '308516' END  AS ORG9_ID
				, CASE WHEN COMPANY IN ('American Airlines', 'PSA') THEN 'American Airlines'
					WHEN COMPANY IN ('Envoy', 'EA00') THEN 'Envoy' END  AS ORG9_NAME
				, MIN(TEST_DATE)	AS FirstTestDate
				, MAX(TEST_DATE)	AS LastTestDate
				, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
				, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
				, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported	
		FROM dbo.EXMCDF_DataImport_AmericanAirlines
		WHERE LOG_ID = @PARM_LOGID
			AND ProcessedStatus & 128 = 128
			AND COMPANY IN ('Envoy', 'EA00')
		GROUP BY CASE WHEN COMPANY IN ('American Airlines', 'PSA') THEN '298824'
					WHEN COMPANY IN ('Envoy', 'EA00') THEN '308516' END
				, CASE WHEN COMPANY IN ('American Airlines', 'PSA') THEN 'American Airlines'
					WHEN COMPANY IN ('Envoy', 'EA00') THEN 'Envoy' END
		HAVING COUNT(DISTINCT EMPLOYEE_ID) > 0

		OPEN Cursor_WO
		FETCH NEXT
		FROM Cursor_WO
		INTO @VAR_ORG9_ID, @VAR_ORG9_NAME, @VAR_FirstTestDate, @VAR_LastTestDate, @VAR_Hearing_Total_Participants, @VAR_Hearing_Tests_Expected, @VAR_Hearing_Tests_Imported

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN

			-- dbo.[Examinetics$Work Order Header]
			Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
			-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
			EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, 'SVCDATAIMPORT', @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '', @WO_No = @VAR_WO_No OUTPUT

			--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

			-- dbo.[Examinetics$Work Order Customers]
			Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
			EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 

			--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

			-- dbo.[Examinetics$Work Order Line]
			Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
			EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '5036', @VAR_Hearing_Tests_Expected

			UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line] SET [No_ Completed] = @VAR_Hearing_Tests_Expected WHERE [Work Order No_] = @VAR_WO_No
			UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line] SET Description = 'Premise Health Submitted Data' WHERE [Work Order No_] = @VAR_WO_No AND Type = 'TEST' AND No_ = '5036'

			--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No
			--=========================================================================================================
			-- END Create WO in Navision
			--=========================================================================================================
			--=======================================================================================================================================================
			-- Batch Creation
			--=======================================================================================================================================================
			PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
			INSERT INTO #TMP_Batch_Creation (WO_No, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
				VALUES(@VAR_WO_No, @VAR_FirstTestDate, @VAR_LastTestDate, @VAR_Hearing_Total_Participants, @VAR_Hearing_Tests_Expected, @VAR_Hearing_Tests_Imported)
			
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
										, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Date_QC_Completed
										, Hearing_Date_Proofed, Hearing_Tests_Proofed, Hearing_Name_Proofer, Name_Owner)
					SELECT	BATCH_ID						AS BATCH_ID
							, @VAR_CurrentUser				AS MOD_USR_NAME
							, GETDATE()						AS MOD_DATE_TIME
							, @VAR_ORG9_NAME + ' Tests from ' 
								+ CONVERT(VARCHAR(10), FirstTestDate, 101) + ' to ' 
								+ CONVERT(VARCHAR(10), LastTestDate, 101) AS DESCRIPTION
							, WO_No							AS WO_No
							,'CLIENT'						AS Source_Type
							, 'PremiseHealth'				AS Source_Detail
							, @VAR_ORG2_ID					AS Company_No
							, FirstTestDate					AS Start
							, LastTestDate					AS Stop
							, 0								AS Historical
							, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
							, Hearing_Total_Participants	AS Hearing_Total_Participants
							, Hearing_Tests_Expected		AS Hearing_Tests_Expected	
							, Hearing_Tests_Imported		AS Hearing_Tests_Imported	
							, GETDATE()						AS Hearing_Date_Imported		
							, 'AutoUnitAudioImport'			AS Hearing_Name_Importer		
							, GETDATE()						AS Hearing_Date_QC_Completed
							, GETDATE()						AS Hearing_Date_Proofed
							, Hearing_Tests_Imported		AS Hearing_Tests_Proofed
							, 'AutoUnitAudioImport'			AS Hearing_Name_Proofer
							, @DCP_NameOwner				AS Name_Owner
					FROM #TMP_Batch_Creation
				COMMIT
			END

			SELECT @PARM_ENVOY_BATCH = BATCH_ID FROM #TMP_Batch_Creation

			UPDATE dbo.EXMCDF_DataImport_AmericanAirlines
			SET	BATCH_ID = @PARM_ENVOY_BATCH
			WHERE LOG_ID = @PARM_LOGID
				AND ProcessedStatus & 128 = 128
				AND CASE WHEN COMPANY IN ('American Airlines', 'PSA') THEN 'American Airlines'
							WHEN COMPANY IN ('Envoy', 'EA00') THEN 'Envoy' END = @VAR_ORG9_NAME
			--=======================================================================================================================================================
			-- End Batch Creation
			--=======================================================================================================================================================

			-- fetch next record
			FETCH NEXT
			FROM Cursor_WO
			INTO @VAR_ORG9_ID, @VAR_ORG9_NAME, @VAR_FirstTestDate, @VAR_LastTestDate, @VAR_Hearing_Total_Participants, @VAR_Hearing_Tests_Expected, @VAR_Hearing_Tests_Imported
		END

		-- Release cursor
		CLOSE Cursor_WO
		DEALLOCATE Cursor_WO


		update dbo.HEARING
		set MOD_DATE_TIME = GETDATE()
			, MOD_USR_NAME = SYSTEM_USER
			, BATCH_ID = @PARM_ENVOY_BATCH
		where EMPLOYEE_ID IN (SELECT EMPLOYEE_ID FROM dbo.EXMCDF_DataImport_AmericanAirlines WHERE BATCH_ID = @PARM_ENVOY_BATCH AND ProcessedStatus & 128 = 128)
			AND BATCH_ID = @PARM_AA_BATCH

		SELECT @VAR_WO_No, @PARM_ENVOY_BATCH

		EXEC dbo.up_EXM_Portal_Batch_WorkFlow @PARM_ENVOY_BATCH, 1 -- Push to Completed in Hydra

		SELECT * FROM dbo.BATCH WHERE BATCH_ID = @PARM_ENVOY_BATCH
		SELECT count(*) ct FROM dbo.HEARING WHERE BATCH_ID = @PARM_ENVOY_BATCH
		SELECT count(*) ct FROM dbo.HEARING WHERE BATCH_ID = @PARM_AA_BATCH

/*
AA		Envoy
736540	748225
737323	748227
737935	748228
740028	748229
740029	748230
740634	748281
741234	748282
743313	748283
743912	748284
745385	748286
746270	748285
*/
