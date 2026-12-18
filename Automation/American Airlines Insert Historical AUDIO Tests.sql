--SELECT ORG9_ID, BATCH_ID, COUNT(DISTINCT EMPLOYEE_ID) CT
--FROM dbo.EXMCDF_DataImport_AmericanAirlines
--WHERE LOG_ID = 3
--	AND ProcessedStatus & 128 = 128
--	AND BATCH_ID IS NULL
--GROUP BY ORG9_ID, BATCH_ID
--ORDER BY COUNT(DISTINCT EMPLOYEE_ID)




	DECLARE @PARM_LOGID	INT
	SET @PARM_LOGID	= 3

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Default MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID
	DECLARE	@VAR_ORG9_ID		VARCHAR(12)	-- Default ORG9_ID
	DECLARE @Date_DefaultTime	DATETIME
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @VAR_CurrentUser	= 'AA_Feed'	
	SET @VAR_ORG1_ID		= 'EXAMINETICS'
	SET @VAR_ORG2_ID		= '164579'	
	SET @VAR_ORG9_ID		= '298824'	
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'

	DECLARE @ToolkitRulesRunAdministrator	VARCHAR(100)
	SET @ToolkitRulesRunAdministrator = 'AudioBusinessRuleService'

	-- Used at line 1030
	DECLARE @DCP_NameOwner	VARCHAR(20)
	SET @DCP_NameOwner = 'tthompson'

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

	IF OBJECT_ID('tempdb..#TMP_NEW_HEARING') IS NOT NULL
		DROP TABLE #TMP_NEW_HEARING

		CREATE TABLE #TMP_NEW_HEARING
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
			, TEST_TYPE		VARCHAR(10) 
			, NOISE_EXPOSURE DEC(5,1) 
			, TEST_NOTES	TEXT 
			, LEFT_500HZ	SMALLINT 
			, LEFT_1KHZ		SMALLINT 
			, LEFT_2KHZ		SMALLINT 
			, LEFT_3KHZ		SMALLINT 
			, LEFT_4KHZ		SMALLINT 
			, LEFT_6KHZ		SMALLINT 
			, LEFT_8KHZ		SMALLINT 
			, RIGHT_500HZ	SMALLINT 
			, RIGHT_1KHZ	SMALLINT 
			, RIGHT_2KHZ	SMALLINT 
			, RIGHT_3KHZ	SMALLINT 
			, RIGHT_4KHZ	SMALLINT 
			, RIGHT_6KHZ	SMALLINT 
			, RIGHT_8KHZ	SMALLINT 
			, RIGHT_1KHZRT	SMALLINT 
			, BATCH_ID		VARCHAR(20) 
			, T0			VARCHAR(200) 
			, T1			VARCHAR(200) 
			, D1			DATETIME
			, Left_10dB_Baseline	VARCHAR(10) 
			, Left_25dB_Baseline	VARCHAR(10) 
			, Right_10dB_Baseline	VARCHAR(10) 
			, Right_25dB_Baseline	VARCHAR(10) 
			, Profile_State			VARCHAR(10) 
		)

	--=========================================================================================================
	-- Insert new HEARING records
	--=========================================================================================================
	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	PRINT 'Start Create WO in Navision ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @VAR_CT AS INT
	SET @VAR_CT = (	SELECT COUNT(*) 
					FROM dbo.EXMCDF_DataImport_AmericanAirlines T 
					WHERE LOG_ID = @PARM_LOGID
							AND COALESCE(ProcessedStatus, 0) & 128 = 128
							AND ORG9_ID = @VAR_ORG9_ID) -- Include only ProcessedStatus of 128
	IF @VAR_CT > 0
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
		EXEC dbo.up_EXM_WorkorderLineInsert_Misc @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'NOTE', 'Historical Audio Data From Premise', @VAR_CT

		-- Update dbo.[Examinetics$Work Order Line] with No Completed
		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
		SET Price = 0
			, Amount = 0
			, [No_ Completed] = @VAR_CT
		WHERE [Work Order No_] = @VAR_WO_No
			AND Type = 'CHARGE'
			AND No_ = 'NOTE'
		
		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No

		-- Update dbo.[Examinetics$Work Order Header] to CLOSED the WO
		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
		SET Closed = 1
			, date_closed = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
			, Status = 'CLOSED'
		WHERE No_ = @VAR_WO_No

		--SELECT @VAR_WO_No
		--=========================================================================================================
		-- END Create WO in Navision
		--=========================================================================================================
		--=======================================================================================================================================================
		-- Batch Creation
		--=======================================================================================================================================================
		PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO #TMP_Batch_Creation (WO_No, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
			SELECT	@VAR_WO_No			AS WO_No
					, MIN(TEST_DATE)	AS FirstTestDate
					, MAX(TEST_DATE)	AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported	
			FROM dbo.EXMCDF_DataImport_AmericanAirlines
			WHERE LOG_ID = @PARM_LOGID
				AND ProcessedStatus & 128 = 128
				AND ORG9_ID = @VAR_ORG9_ID

		SELECT * FROM #TMP_Batch_Creation WHERE WO_No = @VAR_WO_No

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
						, 'Tests from ' + CONVERT(VARCHAR(10), FirstTestDate, 101) + ' to ' 
							+ CONVERT(VARCHAR(10), LastTestDate, 101) AS DESCRIPTION
						, WO_No							AS WO_No
						,'CLIENT'						AS Source_Type
						, @VAR_CurrentUser				AS Source_Detail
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

		UPDATE dbo.EXMCDF_DataImport_AmericanAirlines
		SET	BATCH_ID = (SELECT DISTINCT BATCH_ID FROM #TMP_Batch_Creation)
		WHERE LOG_ID = @PARM_LOGID
			AND ProcessedStatus & 128 = 128
			AND ORG9_ID = @VAR_ORG9_ID

		SELECT * FROM dbo.BATCH WHERE WO_No = @VAR_WO_No
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================
		-- Insert into Hearing tables
		--=======================================================================================================================================================
		PRINT 'Start Insert into Hearing table ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO	#TMP_NEW_HEARING
			SELECT	A.EMPLOYEE_ID		AS EMPLOYEE_ID
					, A.TEST_DATE		AS TEST_DATE
					, A.TEST_TIME_DT	AS TEST_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
					, GETDATE()			AS MOD_DATE_TIME
					, @VAR_ORG1_ID		AS ORG1_ID
					, A.ORG2_ID			AS ORG2_ID
					, A.ORG9_ID			AS ORG9_ID
					, CASE WHEN M.MIN_TEST_DATETIME IS NOT NULL THEN 'B' ELSE 'A' END AS TEST_TYPE
					,'999'				AS NOISE_EXPOSURE
					,'Audiometer: ' + AUDIOMETER AS TEST_NOTES
					, A.LEFT_500HZ		AS LEFT_500HZ
					, A.LEFT_1KHZ		AS LEFT_1KHZ
					, A.LEFT_2KHZ		AS LEFT_2KHZ
					, A.LEFT_3KHZ		AS LEFT_3KHZ
					, A.LEFT_4KHZ		AS LEFT_4KHZ
					, A.LEFT_6KHZ		AS LEFT_6KHZ
					, A.LEFT_8KHZ		AS LEFT_8KHZ
					, A.RIGHT_500HZ		AS RIGHT_500HZ
					, A.RIGHT_1KHZ		AS RIGHT_1KHZ
					, A.RIGHT_2KHZ		AS RIGHT_2KHZ
					, A.RIGHT_3KHZ		AS RIGHT_3KHZ
					, A.RIGHT_4KHZ		AS RIGHT_4KHZ
					, A.RIGHT_6KHZ		AS RIGHT_6KHZ
					, A.RIGHT_8KHZ		AS RIGHT_8KHZ
					, A.RIGHT_1KHZ		AS RIGHT_1KHZRT
					, A.BATCH_ID		AS BATCH_ID
					, A.AUDIOMETER		AS T0
					, A.CAOHC			AS T1
					, A.AUDCALDATE		AS D1
					, A.Left_10dB_Baseline	 AS Left_10dB_Baseline
					, A.Left_25dB_Baseline	 AS Left_25dB_Baseline
					, A.Right_10dB_Baseline	 AS Right_10dB_Baseline
					, A.Right_25dB_Baseline	 AS Right_25dB_Baseline
					, A.Profile_State		 AS Profile_State
			FROM dbo.EXMCDF_DataImport_AmericanAirlines A
				LEFT OUTER JOIN
					(
						SELECT EMPLOYEE_ID
								, MIN(TEST_DATE + TEST_TIME_DT) AS MIN_TEST_DATETIME
						FROM dbo.EXMCDF_DataImport_AmericanAirlines
						GROUP BY EMPLOYEE_ID
					) M on  M.EMPLOYEE_ID = A.EMPLOYEE_ID
						AND M.MIN_TEST_DATETIME = A.TEST_DATE + A.TEST_TIME_DT
			WHERE LOG_ID = @PARM_LOGID
				AND ProcessedStatus & 128 = 128
				AND ORG9_ID = @VAR_ORG9_ID

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_HEARING)
		BEGIN
			BEGIN TRANSACTION

			INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE, TEST_NOTES
										, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
										, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID, T0, T1, D1)
				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE, TEST_NOTES
						, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
						, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID, T0, T1, D1
				FROM #TMP_NEW_HEARING
	
				INSERT INTO dbo.EXM_HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, Test_Year
											, Left_10dB_Baseline, Left_25dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline_Age_Corr
											, Left_10dB_BL_Revision_Date, Left_25dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date_Age_Corr
											, Left_10dB_BL_Revision_Name, Left_25dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name_Age_Corr
											, Left_10dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason_Age_Corr
											, Right_10dB_Baseline, Right_25dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline_Age_Corr
											, Right_10dB_BL_Revision_Date, Right_25dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date_Age_Corr
											, Right_10dB_BL_Revision_Name, Right_25dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name_Age_Corr
											, Right_10dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason_Age_Corr
											, Profile_State)
					SELECT	EMPLOYEE_ID
							, TEST_DATE
							, TEST_TIME
							, MOD_USR_NAME
							, MOD_DATE_TIME
							, YEAR(TEST_DATE) AS Test_Year
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_10dB_Baseline
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_25dB_Baseline
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_10dB_Baseline_Age_Corr
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_25dB_Baseline_Age_Corr
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_10dB_BL_Revision_Date
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_25dB_BL_Revision_Date
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_10dB_BL_Revision_Date_Age_Corr
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_25dB_BL_Revision_Date_Age_Corr
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_10dB_BL_Revision_Name
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_25dB_BL_Revision_Name
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_10dB_BL_Revision_Name_Age_Corr
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_25dB_BL_Revision_Name_Age_Corr
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_10dB_BL_Revision_Reason
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_25dB_BL_Revision_Reason
							, CASE WHEN Left_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_10dB_BL_Revision_Reason_Age_Corr
							, CASE WHEN Left_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Left_25dB_BL_Revision_Reason_Age_Corr
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_10dB_Baseline
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_25dB_Baseline
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_10dB_Baseline_Age_Corr
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_25dB_Baseline_Age_Corr
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_10dB_BL_Revision_Date
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_25dB_BL_Revision_Date
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_10dB_BL_Revision_Date_Age_Corr
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_25dB_BL_Revision_Date_Age_Corr
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_10dB_BL_Revision_Name
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_25dB_BL_Revision_Name
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_10dB_BL_Revision_Name_Age_Corr
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_25dB_BL_Revision_Name_Age_Corr
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_10dB_BL_Revision_Reason
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_25dB_BL_Revision_Reason
							, CASE WHEN Right_10dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_10dB_BL_Revision_Reason_Age_Corr
							, CASE WHEN Right_25dB_Baseline = 'Y'	THEN 'Previous Vendor' END AS Right_25dB_BL_Revision_Reason_Age_Corr
							, Profile_State									AS Profile_State
					FROM #TMP_NEW_HEARING
			COMMIT

		--=======================================================================================================================================================
		--	Adds Hearing Workflow entries to show sent to Completed
		--=======================================================================================================================================================
		EXEC dbo.up_EXMFLW_Transition_CreatedToPendingInitialAssignmentDCP
		
		WAITFOR DELAY '00:00:05:00'
			DECLARE @VAR_BATCHID	VARCHAR (20)
		
			DECLARE Cursor_HYDRAFLOW cursor FOR
				SELECT DISTINCT BATCH_ID
				FROM #TMP_Batch_Creation

				OPEN Cursor_HYDRAFLOW
				FETCH NEXT
				FROM Cursor_HYDRAFLOW
				INTO @VAR_BATCHID

				-- Loop until no more records fetched
				WHILE (@@FETCH_STATUS = 0)
				BEGIN

					EXEC dbo.up_EXM_Portal_Batch_WorkFlow @VAR_BATCHID, 1

					-- fetch next record
					FETCH NEXT
					FROM Cursor_HYDRAFLOW
					INTO @VAR_BATCHID
				END

			-- Release cursor
			CLOSE Cursor_HYDRAFLOW
			DEALLOCATE Cursor_HYDRAFLOW
		END
	END
		--=======================================================================================================================================================
		-- End inserting into Hearing table
		--=======================================================================================================================================================

