USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 1/18/2022
-- Description:	Stored procedure to process Martin Marietta PFT tests from Vendors
-- ======================================================================================================================

CREATE PROCEDURE [dbo].[up_EXMCDF_MartinMarietta_PFT_Vendor_Feed]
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
		, Spirometry_Tests_Expected	INT
		, Spirometry_Tests_Imported	INT
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_SPIROMETRY') IS NOT NULL
	DROP TABLE #TMP_NEW_SPIROMETRY

	CREATE TABLE #TMP_NEW_SPIROMETRY
	(
		ID					INT IDENTITY(1,1) NOT NULL
		, EMPLOYEE_ID		VARCHAR(25) 
		, TEST_DATE			DATETIME 
		, TEST_TIME			DATETIME 
		, MOD_USR_NAME		VARCHAR(20) 
		, MOD_DATE_TIME		DATETIME
		, WEIGHT			DEC(5,1)
		, WEIGHT_UNIT_ID	VARCHAR(12) 
		, HEIGHT			DEC(5,1)
		, HEIGHT_UNIT_ID	VARCHAR(12)
		, PREDICT_METHOD	VARCHAR(10)
		, ORG1_ID			VARCHAR(12) 
		, ORG2_ID			VARCHAR(12) 
		, ORG9_ID			VARCHAR(12) 
		, MASTER_FORM_ID	VARCHAR(12)
		, DOUBLE_CHECKED	CHAR(1)
		, REVIEW_LOCK		CHAR(1)
		, BATCH_ID			VARCHAR(20)
		, N0				DEC(8,3)
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_SPIROEFFORT') IS NOT NULL
	DROP TABLE #TMP_NEW_SPIROEFFORT

	CREATE TABLE #TMP_NEW_SPIROEFFORT
	(
		ID				INT IDENTITY(1,1) NOT NULL
		, EMPLOYEE_ID	VARCHAR(25)
		, TEST_DATE		DATETIME
		, TEST_TIME		DATETIME
		, EFFORT_NUM	CHAR(1)
		, MOD_USR_NAME	VARCHAR(25)
		, MOD_DATE_TIME	VARCHAR(25)
		, FVC			DEC(5,2)
		, FEF_75_85		DEC(5,2)
		, FEV_P5		DEC(5,2)
		, FEF_25		DEC(5,2)
		, FIF_25		DEC(5,2)
		, FEV_1			DEC(5,2)
		, FEF_50		DEC(5,2)
		, FIF_50		DEC(5,2)
		, FEV_2			DEC(5,2)
		, FEF_75		DEC(5,2)
		, FIF_75		DEC(5,2)
		, FEV_3			DEC(5,2)
		, FET			DEC(5,2)
		, FIVC			DEC(5,2)
		, PIFR			DEC(5,2)
		, PEFR			DEC(5,2)
		, FEF_25_75		DEC(5,2)
		, FIF_25_75		DEC(5,2)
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
	FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
										AND P.SECOND_ID = T.SECOND_ID
										AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE T.LOG_ID = @PARM_LOGID

	UPDATE T
	SET T.ORG9_ID = CASE WHEN P.EMPLOYEE_ID IS NOT NULL AND T.ORG9_ID <> T.ORG9_ID THEN P.ORG9_ID ELSE T.ORG9_ID END
	FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
										AND P.SECOND_ID = T.SECOND_ID
										AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE LOG_ID = @PARM_LOGID

	--=======================================================================================================================================================
	-- Update Test time if NULL
	--=======================================================================================================================================================
	UPDATE dbo.EXMCDF_DataImport_MartinMarietta_PFT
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
		FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT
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
		FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT T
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
	SET @VAR_WO_No = (SELECT TOP 1 WO_No FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT WHERE LOG_ID = @PARM_LOGID)
		
	PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_Batch_Creation (WO_No, Source_Type, Source_Detail, Description, FirstTestDate, LastTestDate, MMP_Total_Participants, Spirometry_Tests_Expected, Spirometry_Tests_Imported)
		SELECT	@VAR_WO_No			AS WO_No
				,'3RD_PARTY'		AS Source_Type
				, @VAR_Source_Detail AS Source_Detail
				, @VAR_Description	AS Description
				, M.FirstTestDate	AS FirstTestDate
				, M.LastTestDate	AS LastTestDate
				, COUNT(DISTINCT EMPLOYEE_ID) AS MMP_Total_Participants
				, COUNT(EMPLOYEE_ID)	AS Spirometry_Tests_Expected	
				, COUNT(EMPLOYEE_ID)	AS Spirometry_Tests_Imported	
		FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT T
			INNER JOIN
				(
					SELECT LOG_ID
							, MIN(TEST_DATE) AS FirstTestDate
							, MAX(TEST_DATE) AS LastTestDate
					FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT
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
								, MMP_Total_Participants, Spirometry_Tests_Expected, Spirometry_Tests_Imported, Spirometry_Date_Imported, Spirometry_Name_Importer, Spirometry_Date_QC_Completed)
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
					, Spirometry_Tests_Expected		AS Spirometry_Tests_Expected	
					, Spirometry_Tests_Imported		AS Spirometry_Tests_Imported	
					, GETDATE()						AS Spirometry_Date_Imported		
					, @VAR_CurrentUser				AS Spirometry_Name_Importer		
					, GETDATE()						AS Spirometry_Date_QC_Completed
			FROM #TMP_Batch_Creation
		COMMIT

		UPDATE dbo.EXMCDF_DataImport_MartinMarietta_PFT
		SET	BATCH_ID = @BatchNewSerialNumberLow
		WHERE LOG_ID = @PARM_LOGID
	END
	--=======================================================================================================================================================
	-- End Batch Creation
	--=======================================================================================================================================================
	-- Insert into Spirometry tables
	--=======================================================================================================================================================
	PRINT 'Start Insert into SPIROMETRY table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO	#TMP_NEW_SPIROMETRY (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD
									, ORG1_ID, ORG2_ID, ORG9_ID, MASTER_FORM_ID, DOUBLE_CHECKED, REVIEW_LOCK, BATCH_ID, N0)
		SELECT	DISTINCT EMPLOYEE_ID
				, TEST_DATE			AS TEST_DATE
				, TEST_TIME			AS TEST_TIME
				, @VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, WEIGHT			AS WEIGHT
				, 'lb.'				AS WEIGHT_UNIT_ID
				, HEIGHT			AS HEIGHT
				, 'in.'				AS HEIGHT_UNIT_ID
				, PREDICT_METHOD	AS PREDICT_METHOD
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID			AS ORG2_ID
				, ORG9_ID			AS ORG9_ID
				, 'Spirometry'		AS MASTER_FORM_ID
				, 'F'				AS DOUBLE_CHECKED
				, 'F'				AS REVIEW_LOCK
				, BATCH_ID			AS BATCH_ID
				, 0					AS N0
		FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT A
		WHERE LOG_ID = @PARM_LOGID
			AND EffortNumber = 1

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_SPIROMETRY)
	BEGIN
		BEGIN TRANSACTION

		INSERT INTO dbo.SPIROMETRY (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD
									, ORG1_ID, ORG2_ID, ORG9_ID, MASTER_FORM_ID, DOUBLE_CHECKED, REVIEW_LOCK, BATCH_ID, N0)
			SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD
					, ORG1_ID, ORG2_ID, ORG9_ID, MASTER_FORM_ID, DOUBLE_CHECKED, REVIEW_LOCK, BATCH_ID, N0
			FROM #TMP_NEW_SPIROMETRY
	
		COMMIT
	END

	PRINT 'Start Insert into SPIROEFFORT table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO	#TMP_NEW_SPIROEFFORT (EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, FVC, FEF_75_85, FEV_P5, FEF_25		
										, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, PIFR, PEFR, FEF_25_75, FIF_25_75)
		SELECT	A.EMPLOYEE_ID
				, A.Test_Date
				, M.Test_Time
				, A.EffortNumber		AS EFFORT_NUM
				, @VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, A.FVC
				, A.FEF_75_85
				, A.FEV_P5
				, A.FEF_25
				, A.FIF_25
				, A.FEV_1
				, A.FEF_50
				, A.FIF_50
				, A.FEV_2
				, A.FEF_75
				, A.FIF_75
				, A.FEV_3
				, A.FET
				, A.FIVC
				, A.PIFR
				, A.PEFR
				, A.FEF_25_75
				, CONVERT(DEC(5,2), A.FIF_25_75) AS FIF_25_75
		FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT A
			INNER JOIN
				(
					SELECT	EMPLOYEE_ID
							, Test_Time
					FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT
					WHERE EffortNumber = 1
				) M ON M.EMPLOYEE_ID = A.EMPLOYEE_ID
		WHERE LOG_ID = @PARM_LOGID

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_SPIROEFFORT)
	BEGIN
		BEGIN TRANSACTION

		INSERT INTO	dbo.SPIROEFFORT (EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, FVC, FEF_75_85, FEV_P5, FEF_25		
									, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, PIFR, PEFR, FEF_25_75, FIF_25_75)
			SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, FVC, FEF_75_85, FEV_P5, FEF_25		
					, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, PIFR, PEFR, FEF_25_75, FIF_25_75
			
			FROM #TMP_NEW_SPIROEFFORT

		COMMIT
	END

	--=======================================================================================================================================================
	-- Update showing records were added
	--=======================================================================================================================================================
	UPDATE B
	SET	B.ProcessedDate = GETDATE()
		, B.ProcessedStatus = COALESCE(B.ProcessedStatus, 0) + 2
	FROM #TMP_NEW_SPIROMETRY T
		INNER JOIN dbo.EXMCDF_DataImport_MartinMarietta_PFT B ON B.EMPLOYEE_ID = T.EMPLOYEE_ID
											AND B.TEST_DATE = T.TEST_DATE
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
		WHERE FST.TargetFlowStateID NOT IN (1093)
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

	--=======================================================================================================================================================
	-- Update WO line information
	--=======================================================================================================================================================
	DECLARE @VAR_CurrentDate	DATETIME
	SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	UPDATE WOL
	SET [No_ Serviced] = M.PFT_CT
		, invoice_ready = M.PFT_CT
		, [No_ Completed] = M.PFT_CT
		, [Date Completed] = @VAR_CurrentDate
		, Price = CASE WHEN (M.PFT_CT * 1.0) * 5.95 >= 165 THEN CONVERT(DEC(10,2), ROUND((165 * 1.0) / M.PFT_CT, 2)) ELSE 5.95 END
		, Amount = CASE WHEN (M.PFT_CT * 1.0) * 5.95 >= 165 THEN 165 ELSE CONVERT(DEC(10,2), ROUND((M.PFT_CT * 1.0) * 5.95, 2)) END
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
		INNER JOIN
			(
				SELECT WO_No
						, COUNT(DISTINCT EMPLOYEE_ID) AS PFT_CT
				FROM dbo.EXMCDF_DataImport_MartinMarietta_PFT
				WHERE LOG_ID = @PARM_LOGID
				GROUP BY WO_No
			) M ON M.WO_No = WOL.[Work Order No_] COLLATE Latin1_General_100_CI_AS
	WHERE WOL.Type = 'PANEL'
		AND WOL.No_ = '00203'

END
GO