USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_DemographicFeed_Upload_112936]    Script Date: 1/18/2022 8:12:53 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 1/18/2022
-- Description:	Stored procedure to process Martin Marietta AUDIO tests from Vendors
-- ======================================================================================================================

CREATE PROCEDURE [dbo].[up_EXMCDF_MartinMarietta_AUDIO_Vendor_Feed]
	@PARM_LOGID	INT
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @PARM_LOGID INT
	--SET @PARM_LOGID = 4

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

	DECLARE @ToolkitRulesRunAdministrator	VARCHAR(100)
	SET @ToolkitRulesRunAdministrator = 'ingrid.sinclair'	
	--=======================================================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= New hearing tests added to DataPipe
	-- 4		=										
	-- 8		=										
	-- 16		=										
	-- 32		=										
	-- 64		= New Employee added to Personnel Table	
	-- 128		=										
	-- 256		=										
	-- 512		=										
	-- 1024		=										
	-- >= 16384	= Do not reuse - records manually set
	--=======================================================================================================================================================

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_NEW_PERSONNEL'))
DROP TABLE #TMP_NEW_PERSONNEL;

CREATE TABLE #TMP_NEW_PERSONNEL 
(	[ID]				INT IDENTITY(1,1) NOT NULL
	, MOD_USR_NAME		VARCHAR(20)		
	, MOD_DATE_TIME		DATETIME
	, EMPLOYEE_ID		VARCHAR(25)
	, SECOND_ID			VARCHAR(25)
	, LAST_NAME			VARCHAR(30)
	, FIRST_NAME		VARCHAR(30)
	, BIRTH_DATE		DATETIME
	, GENDER			VARCHAR(6)
	, EMPLOYMENT_STATUS	VARCHAR(12)
	, MARITAL_STATUS	VARCHAR(10)
	, ESTAB_NUM			CHAR(1)
	, EMPLOYEE_TYPE		VARCHAR(12)
	, ORG1_ID			VARCHAR(12)
	, ORG2_ID			VARCHAR(12)
	, ORG9_ID			VARCHAR(12)
)

	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
		DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID								INT IDENTITY(1,1) NOT NULL
		, WO_No							VARCHAR(20)
		, Source_Type					VARCHAR(20)
		, Source_Detail					VARCHAR(100)
		, Description					VARCHAR(50)
		, FirstTestDate					DATETIME
		, LastTestDate					DATETIME
		, BATCH_ID						VARCHAR(20)
		, Hearing_Total_Participants	INT
		, Hearing_Tests_Expected		INT
		, Hearing_Tests_Imported		INT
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
		, D1			DATETIME
		, T0			VARCHAR(200)
		, T1			VARCHAR(200)
	)

	--=======================================================================================================================================================
	-- Update fields as needed
	--=======================================================================================================================================================
	UPDATE T
	SET T.ProcessedDate		= CASE WHEN P.EMPLOYEE_ID IS NULL THEN GETDATE() END
		, T.ProcessedStatus = CASE WHEN P.EMPLOYEE_ID IS NULL THEN COALESCE(T.ProcessedStatus, 0) + 64 END
		, T.ORG9_ID			= (SELECT [Customer No_] FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ COLLATE Latin1_General_100_CI_AS = T.WO_No)
		, T.GENDER			= CASE WHEN P.EMPLOYEE_ID IS NOT NULL THEN P.GENDER END
		, T.TEST_TIME		= CONVERT(DATETIME, CONVERT(VARCHAR(5), CONVERT(TIME, TEST_TIME)))
		, T.TEST_TYPE		= 'A'
		, T.RIGHT_1KHZRT	= T.RIGHT_1KHZ
		, T.LAST_NAME		= NULLIF(RTRIM(LTRIM(T.LAST_NAME)),'')
		, T.FIRST_NAME		= NULLIF(RTRIM(LTRIM(T.FIRST_NAME)),'')
		, T.Audiometer_Make	= NULLIF(RTRIM(LTRIM(T.Audiometer_Make)),'')
		, T.Audiometer_Model = NULLIF(RTRIM(LTRIM(T.Audiometer_Model)),'')
		, T.Audiometer_SN	= NULLIF(RTRIM(LTRIM(T.Audiometer_SN)),'')
		, T.Tester			= NULLIF(RTRIM(LTRIM(T.Tester)),'')
	FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
										AND P.SECOND_ID = T.SECOND_ID
										AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE LOG_ID = @PARM_LOGID

	UPDATE T
	SET T.ORG9_ID = CASE WHEN P.EMPLOYEE_ID IS NOT NULL AND T.ORG9_ID <> T.ORG9_ID THEN P.ORG9_ID ELSE T.ORG9_ID END
	FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
										AND P.SECOND_ID = T.SECOND_ID
										AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE LOG_ID = @PARM_LOGID

	--=======================================================================================================================================================
	-- Update Test time if NULL
	--=======================================================================================================================================================
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_AUDIO
	SET	TEST_TIME = @Date_DefaultTime
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(RTRIM(LTRIM(TEST_TIME)),'') IS NULL

	--=======================================================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================
	--PRINT 'Start Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
									, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS, MARITAL_STATUS
									, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	DISTINCT @VAR_CurrentUser AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, SECOND_ID			AS SECOND_ID
				, LAST_NAME			AS LAST_NAME
				, FIRST_NAME		AS FIRST_NAME
				, BIRTH_DATE		AS BIRTH_DATE
				, 'Male'			AS GENDER
				, 'Active'			AS EMPLOYMENT_STATUS
				, 'Yes'				AS MARITAL_STATUS
				, '9'				AS ESTAB_NUM
				, 'Employee'		AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID			AS ORG2_ID
				, ORG9_ID			AS ORG9_ID
		FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus, 0) & 64 = 64

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_PERSONNEL)
	BEGIN
		BEGIN TRANSACTION 

		DECLARE @Count				INT
		DECLARE @CurrentNumberOUT	INT
		DECLARE @NewSerialNumberLow INT

		SET @Count = (SELECT COUNT(*) FROM #TMP_NEW_PERSONNEL)

		EXEC dbo.up_EXM_GetSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT output

		IF @CurrentNumberOUT <= 0 
		BEGIN
			--PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

		SET @NewSerialNumberLow = @CurrentNumberOUT - (@Count - 1)

		UPDATE #TMP_NEW_PERSONNEL 
		SET EMPLOYEE_ID = @NewSerialNumberLow + (ID - 1)

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
									, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS, MARITAL_STATUS
									, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
				, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS, MARITAL_STATUS
				, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
		FROM #TMP_NEW_PERSONNEL

		UPDATE T
		SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
			, T.GENDER = P.GENDER
		FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO T
			INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.ORG9_ID = T.ORG9_ID
									AND P.SECOND_ID = T.SECOND_ID
									AND P.BIRTH_DATE = T.BIRTH_DATE
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus, 0) & 64 = 64

		--	ROLLBACK 
			COMMIT 
	END

	--=======================================================================================================================================================
	-- Batch Creation
	--=======================================================================================================================================================
	SET @VAR_WO_No = (SELECT TOP 1 WO_No FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO WHERE LOG_ID = @PARM_LOGID)
		
	PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_Batch_Creation (WO_No, Source_Type, Source_Detail, Description, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
		SELECT	@VAR_WO_No			AS WO_No
				,'3RD_PARTY'		AS Source_Type
				, @VAR_Source_Detail AS Source_Detail
				, @VAR_Description	AS Description
				, M.FirstTestDate	AS FirstTestDate
				, M.LastTestDate	AS LastTestDate
				, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
				, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
				, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported	
		FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO T
			INNER JOIN
				(
					SELECT LOG_ID
							, MIN(TEST_DATE) AS FirstTestDate
							, MAX(TEST_DATE) AS LastTestDate
					FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO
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
									, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Date_QC_Completed
									, Hearing_Date_Proofed, Hearing_Tests_Proofed, Hearing_Name_Proofer)
				SELECT	BATCH_ID						AS BATCH_ID
						, @VAR_CurrentUser				AS MOD_USR_NAME
						, GETDATE()						AS MOD_DATE_TIME
						, Description					AS DESCRIPTION
						, WO_No							AS WO_No
						, Source_Type					AS Source_Type
						, @VAR_Source_Detail			AS Source_Detail
						, @VAR_ORG2_ID					AS Company_No
						, FirstTestDate					AS Start
						, LastTestDate					AS Stop
						, 0								AS Historical
						, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
						, Hearing_Total_Participants	AS Hearing_Total_Participants
						, Hearing_Tests_Expected		AS Hearing_Tests_Expected	
						, Hearing_Tests_Imported		AS Hearing_Tests_Imported	
						, GETDATE()						AS Hearing_Date_Imported		
						, @VAR_CurrentUser				AS Hearing_Name_Importer		
						, GETDATE()						AS Hearing_Date_QC_Completed
						, GETDATE()						AS Hearing_Date_Proofed
						, Hearing_Tests_Imported		AS Hearing_Tests_Proofed
						, @VAR_CurrentUser				AS Hearing_Name_Proofer
				FROM #TMP_Batch_Creation
			COMMIT

			UPDATE dbo.EXMCDF_DataImport_MartinMarietta_AUDIO
			SET	BATCH_ID = @BatchNewSerialNumberLow
			WHERE LOG_ID = @PARM_LOGID
		END
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================
		-- Insert into Hearing table
		--=======================================================================================================================================================
		PRINT 'Start Insert into Hearing table ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO	#TMP_NEW_HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
										, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
										, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID, D1, T0, T1)
			SELECT	EMPLOYEE_ID
					, TEST_DATE
					, TEST_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
					, GETDATE()			AS MOD_DATE_TIME
					, @VAR_ORG1_ID		AS ORG1_ID
					, ORG2_ID
					, ORG9_ID
					, TEST_TYPE
					,'999'				AS NOISE_EXPOSURE
					, LEFT_500HZ		AS LEFT_500HZ
					, LEFT_1KHZ			AS LEFT_1KHZ
					, LEFT_2KHZ			AS LEFT_2KHZ
					, LEFT_3KHZ			AS LEFT_3KHZ
					, LEFT_4KHZ			AS LEFT_4KHZ
					, LEFT_6KHZ			AS LEFT_6KHZ
					, LEFT_8KHZ			AS LEFT_8KHZ
					, RIGHT_500HZ		AS RIGHT_500HZ
					, RIGHT_1KHZ		AS RIGHT_1KHZ
					, RIGHT_2KHZ		AS RIGHT_2KHZ
					, RIGHT_3KHZ		AS RIGHT_3KHZ
					, RIGHT_4KHZ		AS RIGHT_4KHZ
					, RIGHT_6KHZ		AS RIGHT_6KHZ
					, RIGHT_8KHZ		AS RIGHT_8KHZ
					, RIGHT_1KHZRT		AS RIGHT_1KHZRT
					, BATCH_ID			AS BATCH_ID
					, Calibration_Date	AS D1
					, Audiometer_Make + '|' + Audiometer_Model + '|' + Audiometer_SN AS T0
					, Tester			AS T1
			FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO
			WHERE LOG_ID = @PARM_LOGID

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_HEARING)
		BEGIN
			BEGIN TRANSACTION

			INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
										, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
										, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID, D1, T0, T1)
				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
						, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
						, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID, D1, T0, T1
				FROM #TMP_NEW_HEARING
	
			COMMIT
		
			--=======================================================================================================================================================
			-- Update showing records were added
			--=======================================================================================================================================================
			UPDATE B
			SET	B.ProcessedDate = GETDATE()
				, B.ProcessedStatus = COALESCE(B.ProcessedStatus, 0) + 2
			FROM #TMP_NEW_HEARING T
				INNER JOIN dbo.EXMCDF_DataImport_MartinMarietta_AUDIO B ON B.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND B.TEST_DATE = T.TEST_DATE
													AND B.TEST_TIME = T.TEST_TIME
													AND B.LOG_ID = @PARM_LOGID
		END
		--=======================================================================================================================================================
		-- End inserting into Hearing table
		--=======================================================================================================================================================
		--=======================================================================================================================================================
		--	Adds Hearing Workflow entries to show sent to RTE-AUDIO-REVIEW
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

				EXEC dbo.up_EXM_Portal_Batch_WorkFlow @VAR_BATCHID

				-- fetch next record
				FETCH NEXT
				FROM Cursor_HYDRAFLOW
				INTO @VAR_BATCHID
			END

		-- Release cursor
		CLOSE Cursor_HYDRAFLOW
		DEALLOCATE Cursor_HYDRAFLOW

		--=======================================================================================================================================================
		-- Update WO line information
		--=======================================================================================================================================================
		DECLARE @VAR_CurrentDate	DATETIME
		SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

		UPDATE WOL
		SET [No_ Serviced] = M.AUDIO_CT
			, invoice_ready = M.AUDIO_CT
			, [No_ Completed] = M.AUDIO_CT
			, [Date Completed] = @VAR_CurrentDate
			, Price = CASE WHEN (M.AUDIO_CT * 1.0) * 5.95 >= 165 THEN CONVERT(DEC(10,2), ROUND((165 * 1.0) / M.AUDIO_CT, 2)) ELSE 5.95 END
			, Amount = CASE WHEN (M.AUDIO_CT * 1.0) * 5.95 >= 165 THEN 165 ELSE CONVERT(DEC(10,2), ROUND((M.AUDIO_CT * 1.0) * 5.95, 2)) END
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
			INNER JOIN
				(
					SELECT WO_No
							, COUNT(EMPLOYEE_ID) AS AUDIO_CT
					FROM dbo.EXMCDF_DataImport_MartinMarietta_AUDIO
					WHERE LOG_ID = @PARM_LOGID
					GROUP BY WO_No
				) M ON M.WO_No = WOL.[Work Order No_] COLLATE Latin1_General_100_CI_AS
		WHERE WOL.Type = 'PANEL'
			AND WOL.No_ = '00200'
END
GO