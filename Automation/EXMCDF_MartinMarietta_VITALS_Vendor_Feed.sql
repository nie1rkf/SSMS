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
-- Description:	Stored procedure to process Martin Marietta VITALS tests from Vendors
-- ======================================================================================================================

CREATE PROCEDURE [dbo].[up_EXMCDF_MartinMarietta_VITALS_Vendor_Feed]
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
		, MMP_Total_Participants		INT
		, Clinic_Visit_Tests_Expected	INT
		, Clinic_Visit_Tests_Imported	INT
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_CVISIT') IS NOT NULL
	DROP TABLE #TMP_NEW_CVISIT

	CREATE TABLE #TMP_NEW_CVISIT
	(
		ID				INT IDENTITY(1,1) NOT NULL
		, EMPLOYEE_ID	VARCHAR(25) 
		, VISIT_DATE	DATETIME 
		, VISIT_TIME	DATETIME 
		, MOD_USR_NAME	VARCHAR(20) 
		, MOD_DATE_TIME DATETIME
		, OCC_VISIT		CHAR(1)
		, ORG1_ID		VARCHAR(12) 
		, ORG2_ID		VARCHAR(12) 
		, ORG9_ID		VARCHAR(12) 
		, WEIGHT		DEC(5,1)
		, WEIGHT_UNIT_ID VARCHAR(12) 
		, HEIGHT		DEC(5,1)
		, HEIGHT_UNIT_ID VARCHAR(12)
		, MASTER_FORM_ID	VARCHAR(12)
		, DOUBLE_CHECKED	CHAR(1)
		, REVIEW_LOCK		CHAR(1)
		, BATCH_ID		VARCHAR(20)
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_CVISVITAL') IS NOT NULL
	DROP TABLE #TMP_NEW_CVISVITAL

	CREATE TABLE #TMP_NEW_CVISVITAL
	(
		ID					INT IDENTITY(1,1) NOT NULL
		, EMPLOYEE_ID		VARCHAR(25)
		, VISIT_DATE		DATETIME
		, VISIT_TIME		DATETIME
		, VITAL_TIME		DATETIME
		, MOD_USR_NAME		VARCHAR(20)
		, MOD_DATE_TIME		DATETIME
		, PULSE				INT
		, BP_LEFT_SYSTOLIC	INT
		, BP_LEFT_DIASTOLIC	INT
		, BP_RIGHT_SYSTOLIC	INT
		, BP_RIGHT_DIASTOLIC INT
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_EXMFLOWS'))
	DROP TABLE #TBL_EXMFLOWS;

	CREATE TABLE #TBL_EXMFLOWS
	(
		Sort					INT
		, EntityID				INT
		, CurrentFlowStateID	INT
		, PreviousFlowStateID	INT
		, TransitionID			INT
		, BaseStateName			VARCHAR(100)
	)

	--=======================================================================================================================================================
	-- Update fields as needed
	--=======================================================================================================================================================
	UPDATE T
	SET T.ProcessedDate		= CASE WHEN P.EMPLOYEE_ID IS NULL THEN GETDATE() END
		, T.ProcessedStatus = CASE WHEN P.EMPLOYEE_ID IS NULL THEN COALESCE(T.ProcessedStatus, 0) + 64 END
		, T.ORG9_ID			= (SELECT [Customer No_] FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ COLLATE Latin1_General_100_CI_AS = T.WO_No)
		, T.LAST_NAME		= NULLIF(RTRIM(LTRIM(T.LAST_NAME)),'')
		, T.FIRST_NAME		= NULLIF(RTRIM(LTRIM(T.FIRST_NAME)),'')
		, T.GENDER			= CASE WHEN P.EMPLOYEE_ID IS NOT NULL THEN P.GENDER END
		, T.TEST_TIME		= CONVERT(DATETIME, CONVERT(VARCHAR(5), CONVERT(TIME, T.TEST_TIME)))
		, T.PULSE			= NULLIF(T.PULSE, 0)
		, T.BP_LEFT_SYSTOLIC	= NULLIF(T.BP_LEFT_SYSTOLIC, 0)
		, T.BP_LEFT_DIASTOLIC	= NULLIF(T.BP_LEFT_DIASTOLIC, 0)
		, T.BP_RIGHT_SYSTOLIC	= NULLIF(T.BP_RIGHT_SYSTOLIC, 0)
		, T.BP_RIGHT_DIASTOLIC	= NULLIF(T.BP_RIGHT_DIASTOLIC, 0)
	FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
										AND P.SECOND_ID = T.SECOND_ID
										AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE T.LOG_ID = @PARM_LOGID

	UPDATE T
	SET T.ORG9_ID = CASE WHEN P.EMPLOYEE_ID IS NOT NULL AND T.ORG9_ID <> T.ORG9_ID THEN P.ORG9_ID ELSE T.ORG9_ID END
	FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
										AND P.SECOND_ID = T.SECOND_ID
										AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE LOG_ID = @PARM_LOGID
	--=======================================================================================================================================================
	-- Update Test time if NULL
	--=======================================================================================================================================================
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_VITALS
	SET	TEST_TIME = @Date_DefaultTime
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(RTRIM(LTRIM(TEST_TIME)),'') IS NULL

	--=======================================================================================================================================================
	-- Update EffortNumber 
	--=======================================================================================================================================================
	UPDATE T
	SET	T.EffortNumber	= R.EffortNumber
	FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS T
		INNER JOIN
			(
				SELECT	LOG_ID
						, SECOND_ID
						, Test_Date
						, Test_Time
						, ROW_NUMBER() OVER (PARTITION BY SECOND_ID ORDER BY Test_Date, Test_Time) AS EffortNumber
				FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS
				WHERE LOG_ID = @PARM_LOGID
			) R ON R.LOG_ID = T.LOG_ID
				AND R.SECOND_ID = T.SECOND_ID
				AND R.Test_Date = T.Test_Date
				AND R.Test_Time = T.Test_Time
	WHERE T.LOG_ID = @PARM_LOGID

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
		FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS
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
		FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS T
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
	SET @VAR_WO_No = (SELECT TOP 1 WO_No FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS WHERE LOG_ID = @PARM_LOGID)
		
	PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_Batch_Creation (WO_No, Source_Type, Source_Detail, Description, FirstTestDate, LastTestDate, MMP_Total_Participants, Clinic_Visit_Tests_Expected, Clinic_Visit_Tests_Imported)
		SELECT	@VAR_WO_No			AS WO_No
				,'3RD_PARTY'		AS Source_Type
				, @VAR_Source_Detail AS Source_Detail
				, @VAR_Description	AS Description
				, M.FirstTestDate	AS FirstTestDate
				, M.LastTestDate	AS LastTestDate
				, COUNT(DISTINCT EMPLOYEE_ID) AS MMP_Total_Participants
				, COUNT(EMPLOYEE_ID)	AS Clinic_Visit_Tests_Expected	
				, COUNT(EMPLOYEE_ID)	AS Clinic_Visit_Tests_Imported	
		FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS T
			INNER JOIN
				(
					SELECT LOG_ID
							, MIN(TEST_DATE) AS FirstTestDate
							, MAX(TEST_DATE) AS LastTestDate
					FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS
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
								, MMP_Total_Participants, Clinic_Visit_Tests_Expected, Clinic_Visit_Tests_Imported, Clinic_Visit_Date_Imported, Clinic_Visit_Name_Importer, Clinic_Visit_Date_QC_Completed)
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
					, MMP_Total_Participants		AS MMP_Total_Participants
					, Clinic_Visit_Tests_Expected	AS Clinic_Visit_Tests_Expected	
					, Clinic_Visit_Tests_Imported	AS Clinic_Visit_Tests_Imported	
					, GETDATE()						AS Clinic_Visit_Date_Imported		
					, @VAR_CurrentUser				AS Clinic_Visit_Name_Importer		
					, GETDATE()						AS Clinic_Visit_Date_QC_Completed
			FROM #TMP_Batch_Creation
		COMMIT

		UPDATE dbo.EXMCDF_DataImport_MartinMarietta_VITALS
		SET	BATCH_ID = @BatchNewSerialNumberLow
		WHERE LOG_ID = @PARM_LOGID
	END
	--=======================================================================================================================================================
	-- End Batch Creation
	--=======================================================================================================================================================
	-- Insert into Vitals tables
	--=======================================================================================================================================================
	PRINT 'Start Insert into CVISIT table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO	#TMP_NEW_CVISIT (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, OCC_VISIT, ORG1_ID, ORG2_ID, ORG9_ID
								, WEIGHT, WEIGHT_UNIT_ID, HEIGHT, HEIGHT_UNIT_ID, MASTER_FORM_ID, DOUBLE_CHECKED, REVIEW_LOCK, BATCH_ID)
		SELECT	EMPLOYEE_ID
				, TEST_DATE			AS VISIT_DATE
				, TEST_TIME			AS VISIT_TIME
				, @VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, 'T'				AS OCC_VISIT
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID
				, ORG9_ID
				, WEIGHT			AS WEIGHT
				, 'lb.'				AS WEIGHT_UNIT_ID
				, HEIGHT			AS HEIGHT
				, 'in.'				AS HEIGHT_UNIT_ID
				, 'ClinicVisit'		AS MASTER_FORM_ID
				, 'F'				AS DOUBLE_CHECKED
				, 'F'				AS REVIEW_LOCK
				, BATCH_ID			AS BATCH_ID
		FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS
		WHERE LOG_ID = @PARM_LOGID

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_CVISIT)
	BEGIN
		BEGIN TRANSACTION

		INSERT INTO dbo.CVISIT (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, OCC_VISIT, ORG1_ID, ORG2_ID, ORG9_ID
								, WEIGHT, WEIGHT_UNIT_ID, HEIGHT, HEIGHT_UNIT_ID, MASTER_FORM_ID, DOUBLE_CHECKED, REVIEW_LOCK, BATCH_ID)
			SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, OCC_VISIT, ORG1_ID, ORG2_ID, ORG9_ID
					, WEIGHT, WEIGHT_UNIT_ID, HEIGHT, HEIGHT_UNIT_ID, MASTER_FORM_ID, DOUBLE_CHECKED, REVIEW_LOCK, BATCH_ID
			FROM #TMP_NEW_CVISIT
	
		COMMIT
	END

	PRINT 'Start Insert into CVISVITAL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO	#TMP_NEW_CVISVITAL (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME
									, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC)
		SELECT	EMPLOYEE_ID
				, Test_Date			AS VISIT_DATE
				, Test_Time			AS VISIT_TIME
				, DATEADD(SECOND, EffortNumber - 1, Test_Time) AS VITAL_TIME
				, @VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, PULSE					AS PULSE
				, BP_LEFT_SYSTOLIC		AS BP_LEFT_SYSTOLIC
				, BP_LEFT_DIASTOLIC		AS BP_LEFT_DIASTOLIC
				, BP_RIGHT_SYSTOLIC		AS BP_RIGHT_SYSTOLIC
				, BP_RIGHT_DIASTOLIC	AS BP_RIGHT_DIASTOLIC
		FROM dbo.EXMCDF_DataImport_MartinMarietta_VITALS
		WHERE LOG_ID = @PARM_LOGID

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_CVISVITAL)
	BEGIN
		BEGIN TRANSACTION

		INSERT INTO	dbo.CVISVITAL (EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME
									, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC)
			SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME
					, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC
			FROM #TMP_NEW_CVISVITAL

		COMMIT
	END

	--=======================================================================================================================================================
	-- Update showing records were added
	--=======================================================================================================================================================
	UPDATE B
	SET	B.ProcessedDate = GETDATE()
		, B.ProcessedStatus = COALESCE(B.ProcessedStatus, 0) + 2
	FROM #TMP_NEW_CVISIT T
		INNER JOIN dbo.EXMCDF_DataImport_MartinMarietta_VITALS B ON B.EMPLOYEE_ID = T.EMPLOYEE_ID
											AND B.TEST_DATE = T.VISIT_DATE
											AND B.TEST_TIME = T.VISIT_TIME
											AND B.LOG_ID = @PARM_LOGID
	--=======================================================================================================================================================
	-- End inserting into Vitals table
	--=======================================================================================================================================================
	--=======================================================================================================================================================
	--	Adds Vitals Workflow entries to show sent to WFLW-COMPL
	--=======================================================================================================================================================
	EXEC dbo.up_EXMFLW_Transition_CreatedToPendingInitialAssignmentDCP
		
	WAITFOR DELAY '00:00:05:00'

	DECLARE @VAR_BATCHID	VARCHAR (20)
	DECLARE @VAR_EntityID				INT
	DECLARE @VAR_CurrentFlowStateID		INT
	DECLARE @VAR_PreviousFlowStateID	INT
	DECLARE @VAR_BASE_TransitionID		INT

	SET @VAR_BATCHID = (SELECT DISTINCT BATCH_ID FROM #TMP_Batch_Creation)

	--===================================================================================================
	UPDATE dbo.EXMFLW_EntityQueues 
	SET AssignmentApproved = 'Yes'
	WHERE EntityID in (SELECT ID FROM dbo.EXMFLW_Entities WHERE Batch_ID = @VAR_BATCHID) 
		AND QueueID = 1
	--===================================================================================================

	;WITH CTE AS
	(
		SELECT	1							AS Sort
				, E.ID						AS EntityID
				, E.BaseWorkflowID			AS BaseWorkflowID
				, FST.TargetFlowStateID		AS CurrentFlowStateID
				, FST.FlowStateID			AS PreviousFlowStateID
				, FST.TransitionRuleID		AS TransitionID
				, BS.Name					AS BaseStateName
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.EXMFLW_FlowStateTransitions FST ON FST.FlowStateID = E.CurrentFlowStateID
			INNER JOIN dbo.EXMFLW_FlowStates FS 
					INNER JOIN dbo.EXMFLW_BaseStates BS on BS.ID = FS.BaseStateID
				ON FS.ID = FST.TargetFlowStateID
		WHERE E.Batch_ID = @VAR_BATCHID
			AND E.Table_Ref <> 'BATCH'

		UNION ALL
		SELECT	Sort + 1				AS Sort
				, CTE.EntityID			AS EntityID
				, CTE.BaseWorkflowID	AS BaseWorkflowID
				, FST.TargetFlowStateID AS CurrentFlowStateID
				, FST.FlowStateID		AS PreviousFlowStateID
				, FST.TransitionRuleID	AS TransitionID
				, BS.Name				AS BaseStateName
		FROM CTE
			INNER JOIN dbo.EXMFLW_FlowStateTransitions FST ON FST.FlowStateID = CTE.CurrentFlowStateID
			INNER JOIN dbo.EXMFLW_FlowStates FS 
					INNER JOIN dbo.EXMFLW_BaseStates BS on BS.ID = FS.BaseStateID
				ON FS.ID = FST.TargetFlowStateID
		WHERE FST.TargetFlowStateID NOT IN (937)
	) 

	INSERT INTO #TBL_EXMFLOWS
		SELECT	Sort
				, EntityID
				, CurrentFlowStateID
				, PreviousFlowStateID
				, TransitionID
				, BaseStateName
		FROM CTE

	--===================================================================================================================
	DECLARE Cursor_RFFLOW CURSOR FOR
		SELECT	EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID
		FROM #TBL_EXMFLOWS
		ORDER BY SORT

		OPEN Cursor_RFFLOW
		FETCH NEXT
		FROM Cursor_RFFLOW
		INTO @VAR_EntityID, @VAR_CurrentFlowStateID, @VAR_PreviousFlowStateID, @VAR_BASE_TransitionID

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN

		INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID)
			SELECT DISTINCT ESH.EntityID, @VAR_CurrentFlowStateID, @VAR_PreviousFlowStateID, @VAR_BASE_TransitionID
			FROM dbo.EXMFLW_EntityStateHistory ESH
			WHERE EntityID = @VAR_EntityID

			WAITFOR DELAY '00:00:00:50'

			-- fetch next record
			FETCH NEXT
			FROM Cursor_RFFLOW
			INTO @VAR_EntityID, @VAR_CurrentFlowStateID, @VAR_PreviousFlowStateID, @VAR_BASE_TransitionID
		END

	-- Release cursor
	CLOSE Cursor_RFFLOW
	DEALLOCATE Cursor_RFFLOW
END
GO
