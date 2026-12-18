
	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
		DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID								INT IDENTITY(1,1) NOT NULL
		, WO_No							VARCHAR(20) NOT NULL
		, Description					VARCHAR(50) NULL
		, Source_Type					VARCHAR(20) NULL
		, Source_Detail					VARCHAR(100) NULL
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
		)
/*
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_NEW_QUESTIONNAIRE'))
	DROP TABLE #TMP_NEW_QUESTIONNAIRE;

	CREATE TABLE #TMP_NEW_QUESTIONNAIRE
	(
		[EMPLOYEE_ID] [varchar](25)
		, [APPLY_DATE] [datetime]
		, [APPLY_TIME] [datetime]
		, [BATCH_ID] [varchar](20)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_NEW_QUESASK'))
	DROP TABLE #TBL_NEW_QUESASK;

	CREATE TABLE #TBL_NEW_QUESASK
	(

		[QUESTIONNAIRE_ID] [varchar](12) NOT NULL,
		[APPLY_DATE] [datetime] NOT NULL,
		[APPLY_TIME] [datetime] NOT NULL,
		[EMPLOYEE_ID] [varchar](25) NOT NULL,
		[ORDER_L1] [smallint] NOT NULL,
		[ORDER_L2] [smallint] NOT NULL,
		[ORDER_L3] [smallint] NOT NULL,
		[ORDER_L4] [smallint] NOT NULL,
		[ORDER_L5] [smallint] NOT NULL,
		[ORDER_L6] [smallint] NOT NULL,
		[QUESTION_ID] [varchar](12) NOT NULL,
		[ANSWER] [varchar](1000) NULL
	)
*/
	--DECLARE @Date_DefaultTime	DATETIME
	--DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Personnel's ORG2_ID
	DECLARE	@VAR_ORG9_ID		VARCHAR(12)	-- Personnel's ORG2_ID
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	--DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID
	DECLARE @VAR_Description	VARCHAR(20)
	DECLARE @VAR_Source_Type	VARCHAR(20)
	DECLARE @VAR_Source_Detail	VARCHAR(100)
	DECLARE @VAR_Hearing_Total_Participants	INT
	DECLARE @VAR_Hearing_Tests_Expected		INT

	SET @VAR_ORG1_ID		= 'EXAMINETICS'
	SET @VAR_ORG2_ID		= '164681'
	SET @VAR_ORG9_ID		= '330979'
	SET	@VAR_WO_No			= '770853'
	SET @VAR_ServiceStart	= '4/23/2026'
	SET @VAR_ServiceEnd		= '4/23/2026'
	SET @VAR_Description	= 'Historical - FFZ-MESA-AZ'
	SET @VAR_Source_Type	= 'CLIENT'
	SET @VAR_Source_Detail	= 'Historical'
	SET @VAR_Hearing_Total_Participants = 51
	SET @VAR_Hearing_Tests_Expected		= 51
		--=======================================================================================================================================================
		-- Batch Creation
		--=======================================================================================================================================================
		PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO #TMP_Batch_Creation (WO_No, Description, Source_Type, Source_Detail, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
			SELECT	@VAR_WO_No				AS WO_No
					, @VAR_Description		AS Description
					, @VAR_Source_Type		AS Source_Type
					, @VAR_Source_Detail	AS Source_Detail
					, @VAR_ServiceStart		AS FirstTestDate
					, @VAR_ServiceEnd		AS LastTestDate
					, @VAR_Hearing_Total_Participants	AS Hearing_Total_Participants
					, @VAR_Hearing_Tests_Expected	AS Hearing_Tests_Expected	
					, @VAR_Hearing_Tests_Expected	AS Hearing_Tests_Imported	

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
			SET @VAR_BATCH_ID = @BatchNewSerialNumberLow

			UPDATE #TMP_Batch_Creation
			SET BATCH_ID = @VAR_BATCH_ID

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
									, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Questionnaire_Tests_Expected
									, Questionnaire_Tests_Imported, Questionnaire_Date_Imported, Questionnaire_Name_Importer)
				SELECT	BATCH_ID						AS BATCH_ID
						, SYSTEM_USER					AS MOD_USR_NAME
						, GETDATE()						AS MOD_DATE_TIME
						, Description					AS DESCRIPTION
						, WO_No							AS WO_No
						, Source_Type					AS Source_Type
						, Source_Detail					AS Source_Detail
						, @VAR_ORG2_ID					AS Company_No
						, FirstTestDate					AS Start
						, LastTestDate					AS Stop
						, 0								AS Historical
						, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
						, @VAR_Hearing_Total_Participants	AS Hearing_Total_Participants
						, @VAR_Hearing_Tests_Expected		AS Hearing_Tests_Expected	
						, @VAR_Hearing_Tests_Expected		AS Hearing_Tests_Imported	
						, GETDATE()							AS Hearing_Date_Imported		
						, @VAR_Description					AS Hearing_Name_Importer
						, @VAR_Hearing_Total_Participants	AS Questionnaire_Tests_Expected
						, @VAR_Hearing_Tests_Expected		AS Questionnaire_Tests_Imported
						, GETDATE()							AS Questionnaire_Date_Imported
						, @VAR_Description					AS Questionnaire_Name_Importer
				FROM #TMP_Batch_Creation
			COMMIT
		END
		
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================
		-- Insert into Hearing table
		--=======================================================================================================================================================
		PRINT 'Start Insert into Hearing table ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO	#TMP_NEW_HEARING(EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_TYPE, NOISE_EXPOSURE
									, RIGHT_1KHZRT, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ
									, LEFT_500HZ, LEFT_1KHZ	, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ)
			VALUES	('24233392', '1/9/2026', '03:00', 'A', 999, 10, 5, 10, 10, 5, 20, 15, 10, 15, 10, 10, 5, 10, 10, 15)
				, ('24134993', '1/9/2026', '03:00', 'A', 999, 10, 10, 10, 10, 10, 15, 10, 5, 5, 10, 5, 5, 15, 15, 5)
				, ('24135012', '1/9/2026', '03:00', 'A', 999, 5, 5, 5, 10, 10, 10, 10, 10, 5, 5, 5, 10, 10, 5, 5)
				, ('24233393', '1/9/2026', '03:00', 'A', 999, 5, 5, 10, 15, 10, 20, 5, 5, 10, 5, 5, 5, 10, 5, 10)
				, ('24134925', '1/9/2026', '03:00', 'A', 999, 10, 10, 5, 5, 10, 15, 15, 10, 10, 10, 15, 10, 15, 20, 10)
				, ('24233394', '1/9/2026', '03:00', 'A', 999, 10, 20, 25, 25, 30, 30, 20, 5, 10, 5, 5, 5, 5, 10, 10)
				, ('24233395', '1/9/2026', '03:00', 'A', 999, 10, 5, 15, 10, 15, 5, 10, 15, 15, 10, 10, 10, 10, 5, 15)
				, ('24233396', '1/9/2026', '03:00', 'A', 999, 15, 5, 15, 10, 10, 5, 5, 5, 15, 10, 5, 10, 15, 5, 15)
				, ('24233397', '1/9/2026', '03:00', 'A', 999, 5, 10, 5, 10, 15, 15, 10, 10, 10, 15, 10, 5, 15, 15, 10)
				, ('24233398', '1/9/2026', '03:00', 'A', 999, 15, 5, 10, 15, 10, 5, 5, 10, 10, 15, 15, 5, 5, 15, 10)
				, ('24233399', '1/9/2026', '03:00', 'A', 999, 10, 10, 15, 10, 5, 20, 10, 10, 10, 5, 5, 5, 5, 5, 10)
				, ('24233400', '1/9/2026', '03:00', 'A', 999, 10, 5, 5, 15, 15, 10, 10, 10, 10, 10, 5, 15, 15, 15, 10)
				, ('24233401', '1/9/2026', '03:00', 'A', 999, 10, 15, 15, 30, 25, 35, 20, 15, 20, 20, 30, 35, 25, 20, 20)
				, ('24233402', '1/9/2026', '03:00', 'A', 999, 10, 10, 10, 5, 10, 15, 15, 10, 10, 15, 10, 10, 10, 15, 10)
				, ('24233403', '1/9/2026', '03:00', 'A', 999, 10, 20, 15, 25, 25, 30, 20, 10, 10, 15, 15, 10, 10, 15, 10)
				, ('24233404', '1/9/2026', '03:00', 'A', 999, 10, 10, 5, 10, 10, 20, 15, 15, 5, 15, 15, 15, 15, 10, 5)
				, ('24233405', '1/9/2026', '03:00', 'A', 999, 10, 10, 15, 5, 15, 5, 5, 15, 10, 5, 15, 5, 5, 10, 10)
				, ('24233406', '1/9/2026', '03:00', 'A', 999, 10, 15, 10, 15, 15, 20, 10, 5, 5, 10, 5, 10, 15, 5, 5)
				, ('24233407', '1/9/2026', '03:00', 'A', 999, 10, 10, 5, 5, 10, 10, 5, 10, 10, 10, 10, 10, 15, 20, 10)
				, ('24233408', '1/9/2026', '03:00', 'A', 999, 5, 10, 15, 5, 15, 15, 15, 5, 10, 15, 5, 15, 15, 20, 10)
				, ('24233409', '1/9/2026', '03:00', 'A', 999, 15, 10, 10, 15, 10, 10, 10, 10, 10, 10, 10, 5, 10, 10, 10)
				, ('24233410', '1/9/2026', '03:00', 'A', 999, 20, 15, 20, 30, 25, 30, 25, 10, 15, 25, 30, 35, 30, 25, 15)
				, ('24233411', '1/9/2026', '03:00', 'A', 999, 10, 10, 10, 10, 10, 20, 15, 10, 10, 10, 5, 15, 10, 5, 10)
				, ('24233412', '1/9/2026', '03:00', 'A', 999, 10, 5, 15, 5, 10, 10, 10, 10, 15, 10, 15, 10, 10, 5, 15)
				, ('24233413', '1/9/2026', '03:00', 'A', 999, 5, 10, 10, 5, 10, 10, 5, 10, 10, 10, 5, 10, 15, 5, 10)
				, ('24233414', '1/9/2026', '03:00', 'A', 999, 10, 10, 10, 10, 10, 15, 5, 5, 5, 15, 10, 10, 10, 15, 5)
				, ('24233415', '1/9/2026', '03:00', 'A', 999, 10, 5, 10, 5, 10, 10, 15, 5, 10, 10, 15, 20, 15, 10, 10)
				, ('24037419', '1/9/2026', '03:00', 'A', 999, 5, 5, 15, 15, 20, 10, 15, 10, 5, 10, 15, 10, 20, 10, 5)
				, ('24233416', '1/9/2026', '03:00', 'A', 999, 10, 10, 10, 15, 10, 10, 15, 10, 15, 15, 15, 10, 20, 5, 15)
				, ('24233417', '1/9/2026', '03:00', 'A', 999, 10, 15, 10, 5, 5, 15, 10, 15, 15, 15, 5, 5, 10, 10, 15)
				, ('24233418', '1/9/2026', '03:00', 'A', 999, 10, 10, 10, 10, 5, 10, 5, 10, 10, 15, 5, 20, 20, 5, 10)
				, ('24233419', '1/9/2026', '03:00', 'A', 999, 10, 10, 10, 15, 10, 15, 5, 5, 10, 10, 5, 15, 15, 15, 10)
				, ('24233420', '1/9/2026', '03:00', 'A', 999, 10, 10, 5, 10, 5, 10, 15, 5, 10, 10, 10, 15, 20, 20, 10)
				, ('24233421', '1/9/2026', '03:00', 'A', 999, 5, 10, 15, 10, 5, 10, 20, 10, 10, 15, 10, 10, 10, 10, 10)
				, ('24233422', '1/9/2026', '03:00', 'A', 999, 5, 10, 5, 5, 5, 5, 5, 10, 10, 10, 15, 20, 10, 5, 10)
				, ('24233423', '1/9/2026', '03:00', 'A', 999, 15, 10, 15, 10, 20, 15, 15, 10, 15, 15, 15, 20, 15, 15, 15)
				, ('24233424', '1/9/2026', '03:00', 'A', 999, 5, 10, 5, 10, 10, 5, 15, 10, 10, 5, 15, 5, 5, 15, 10)
				, ('20435283', '1/9/2026', '03:00', 'A', 999, 5, 10, 10, 15, 5, 10, 10, 10, 10, 10, 10, 5, 10, 10, 10)
				, ('20361303', '1/9/2026', '03:00', 'A', 999, 10, 10, 15, 15, 15, 10, 10, 5, 10, 10, 5, 10, 10, 10, 10)
				, ('24233425', '1/9/2026', '03:00', 'A', 999, 15, 5, 5, 5, 15, 10, 5, 10, 10, 10, 10, 5, 10, 5, 10)
				, ('24233426', '1/9/2026', '03:00', 'A', 999, 10, 10, 5, 10, 10, 15, 15, 10, 5, 15, 5, 10, 10, 15, 5)
				, ('24233427', '1/9/2026', '03:00', 'A', 999, 5, 15, 5, 10, 5, 15, 5, 5, 10, 15, 5, 10, 20, 15, 10)
				, ('24233428', '1/9/2026', '03:00', 'A', 999, 10, 5, 10, 15, 5, 10, 20, 10, 10, 10, 10, 5, 10, 5, 10)
				, ('24233429', '1/9/2026', '03:00', 'A', 999, 15, 5, 15, 5, 10, 20, 20, 10, 10, 5, 15, 15, 10, 10, 10)
				, ('24233430', '1/9/2026', '03:00', 'A', 999, 5, 15, 10, 10, 10, 20, 10, 5, 10, 10, 15, 5, 20, 15, 10)
				, ('24233431', '1/9/2026', '03:00', 'A', 999, 15, 10, 10, 10, 15, 10, 15, 15, 15, 5, 10, 15, 10, 5, 15)
				, ('24233432', '1/9/2026', '03:00', 'A', 999, 5, 10, 5, 10, 5, 20, 20, 5, 10, 10, 10, 5, 15, 20, 10)
				, ('24036948', '1/9/2026', '03:00', 'A', 999, 10, 5, 5, 15, 10, 20, 5, 10, 15, 10, 5, 15, 20, 10, 15)
				, ('24233433', '1/9/2026', '03:00', 'A', 999, 5, 15, 10, 10, 10, 15, 15, 10, 10, 15, 15, 15, 10, 5, 10)
				, ('24233434', '1/9/2026', '03:00', 'A', 999, 10, 10, 15, 5, 5, 10, 15, 10, 10, 10, 10, 5, 20, 15, 10)
				, ('24233435', '1/9/2026', '03:00', 'A', 999, 10, 5, 15, 5, 10, 15, 5, 10, 15, 10, 15, 10, 15, 5, 15)


			UPDATE #TMP_NEW_HEARING
			SET BATCH_ID = @VAR_BATCH_ID


		IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_HEARING)
		BEGIN
			BEGIN TRANSACTION

			INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
										, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
										, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID)
				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), 'EXAMINETICS', @VAR_ORG2_ID, @VAR_ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
						, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
						, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID
				FROM #TMP_NEW_HEARING
	
			COMMIT
		END

INSERT INTO dbo.EXMDTK_BusinessRuleBatchLog (Employee_ID, Table_Ref, Batch_ID, User_ID, Status_Code)
SELECT EMPLOYEE_ID, 'HEARING', @VAR_BATCH_ID, 'AudioBusinessRuleService', 'PENDING'
FROM #TMP_NEW_HEARING

SELECT * FROM #TMP_NEW_HEARING


/*
INSERT INTO #TMP_NEW_QUESTIONNAIRE([EMPLOYEE_ID], [APPLY_DATE], [APPLY_TIME])
VALUES 


	UPDATE #TMP_NEW_QUESTIONNAIRE
	SET BATCH_ID = @VAR_BATCH_ID

	SELECT * FROM #TMP_NEW_QUESTIONNAIRE

	INSERT INTO dbo.QUESTIONNAIRE([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [MOD_USR_NAME], [MOD_DATE_TIME], [ORG1_ID], [ORG2_ID], [ORG9_ID], [VERSION_DATE], [BATCH_ID], [T0])
	SELECT	'AUDIO_003', APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, SYSTEM_USER, GETDATE(),'EXAMINETICS', '112666', '247279', '2020-04-15 14:20:23.683', BATCH_ID, 'ACCEPTED'
	FROM #TMP_NEW_QUESTIONNAIRE

	INSERT INTO #TBL_NEW_QUESASK([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], [QUESTION_ID], [ANSWER])
	VALUES 

SELECT * FROM #TBL_NEW_QUESASK
	INSERT INTO dbo.QUESASK([QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], MOD_USR_NAME, MOD_DATE_TIME, [QUESTION_ID], [ANSWER])
	SELECT [QUESTIONNAIRE_ID], [APPLY_DATE], [APPLY_TIME], [EMPLOYEE_ID], [ORDER_L1], [ORDER_L2], [ORDER_L3], [ORDER_L4], [ORDER_L5], [ORDER_L6], SYSTEM_USER, GETDATE(), [QUESTION_ID], [ANSWER]
	FROM #TBL_NEW_QUESASK


	SELECT *
	FROM dbo.QUESASK Q
		INNER JOIN #TBL_NEW_QUESASK T ON T.EMPLOYEE_ID = Q.EMPLOYEE_ID
									AND T.APPLY_DATE = Q.APPLY_DATE
									AND T.APPLY_TIME = Q.APPLY_TIME

*/