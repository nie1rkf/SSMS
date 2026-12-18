USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

create PROCEDURE [dbo].[up_EXM_Portal_BatchMerge]
		@PARM_BATCHBASE		VARCHAR(25),		-- base BATCH into which other batch will be merged
		@PARM_BATCHMERGE	VARCHAR(25),		-- BATCH whose exams will be merged into base BATCH
		@PARM_REPORT		VARCHAR(25) = NULL	-- non-NULL = report results
AS
-- =====================================================================================================================
-- Author:		RKF
-- Create date: 1/20/2020
--
-- Moves all Portal tests from a given batch into a the base batch.
-- =====================================================================================================================
BEGIN
	SET	NOCOUNT ON
/*
	DECLARE	@PARM_BATCHBASE		VARCHAR(20)
	DECLARE	@PARM_BATCHMERGE	VARCHAR(20)
	DECLARE	@PARM_REPORT		VARCHAR(20)

	SET	@PARM_BATCHBASE		= '4670029'
	SET @PARM_BATCHMERGE	= '4670030'
	set @PARM_REPORT		= 'y'
*/
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#temp_STATUS'))
	DROP TABLE #temp_STATUS;

	CREATE TABLE #temp_STATUS
	(
		ID				INT
		, STATUS		VARCHAR(20)
		, BATCH_ID		VARCHAR(20)
		, EMP_CT		INT
		, HEARING		INT
		, QUESTIONNAIRE	INT
		, RESPFIT		INT
	)

	DECLARE @VAR_MODUSER		VARCHAR(25)
	DECLARE	@VAR_MODDATETIME	DATETIME
	DECLARE @EMP_CT				INT
	DECLARE @TEST_CT			INT
	DECLARE @TEST_REVIEWED_CT	INT
	DECLARE @MERGE_ID			INT

	SET @VAR_MODUSER		= 'Portal_BatchMerge'
	SET @VAR_MODDATETIME	= GETDATE()
	
	--============================================================================================================================================
	-- LOG the values in the two batches
	IF @PARM_REPORT IS NOT NULL
	BEGIN
		INSERT	#temp_STATUS
			SELECT	1 AS ID
					, 'BASE BATCH Prior'	AS STATUS
					, B.BATCH_ID
					, COUNT(Internal_ID)	AS EMP_CT
					, SUM(HEARING)			AS HEARING
					, SUM(QUESTIONNAIRE)	AS QUESTIONNAIRE
					, SUM(RESPFIT)			AS RESPFIT
			FROM dbo.BATCH AS B
				INNER JOIN dbo.uf_EXM_BatchParticipantTests(NULL, @PARM_BATCHBASE, NULL) AS P ON B.BATCH_ID = P.BATCH_ID
			WHERE B.BATCH_ID = @PARM_BATCHBASE
		GROUP BY	B.BATCH_ID

		INSERT	#temp_STATUS
			SELECT	2, 'BASE MERGE Prior'	AS STATUS
					, B.BATCH_ID
					, COUNT(Internal_ID)	AS EMP_CT
					, SUM(HEARING)			AS HEARING
					, SUM(QUESTIONNAIRE)	AS QUESTIONNAIRE
					, SUM(RESPFIT)			AS RESPFIT
			FROM dbo.BATCH AS B
				INNER JOIN dbo.uf_EXM_BatchParticipantTests(NULL, @PARM_BATCHMERGE, NULL) AS P ON B.BATCH_ID = P.BATCH_ID
			WHERE B.BATCH_ID = @PARM_BATCHMERGE
			GROUP BY	B.BATCH_ID
	END

	--============================================================================================================================================
	-- Step through each MERGE and TEST TYPE table and UPDATE the BATCH_ID to the new BATCH_ID
	--============================================================================================================================================
	-- Log Merge Started
	PRINT 'INSERT INTO dbo.EXM_MERGE_LOG - ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.EXM_MERGE_LOG (MERGE_TYPE, IS_COMPLETE, MOD_USR_NAME, MOD_USR_DATE, HostName)
		VALUES ('Batch Merge', 0, @VAR_MODUSER, @VAR_MODDATETIME, HOST_NAME())

	SET @MERGE_ID = SCOPE_IDENTITY()

	-- Insert entry into EXM_BATCH_MERGE_LOG table
	PRINT 'INSERT INTO dbo.EXM_BATCH_MERGE_LOG - ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.EXM_BATCH_MERGE_LOG (MERGE_ID, BATCH_ID_FROM, BATCH_ID_TO, MOD_USR_NAME, MOD_DATE_TIME, DELETE_SOURCE_BATCH)
		VALUES (@MERGE_ID, @PARM_BATCHMERGE, @PARM_BATCHBASE, @VAR_MODUSER, @VAR_MODDATETIME, 1)
	
	-- HEARING-series tables
	SELECT	@EMP_CT		= COUNT(DISTINCT EMPLOYEE_ID)
			, @TEST_CT	= COUNT(EMPLOYEE_ID)
			, @TEST_REVIEWED_CT	 = (SELECT SUM(COALESCE(Hearing_Tests_Reviewed, 0)) FROM dbo.BATCH WHERE BATCH_ID IN (@PARM_BATCHBASE, @PARM_BATCHMERGE))
	FROM dbo.HEARING
	WHERE BATCH_ID IN (@PARM_BATCHBASE, @PARM_BATCHMERGE)

	IF @TEST_CT > 0
	BEGIN
		PRINT 'UPDATE dbo.HEARING - ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO dbo.EXM_BATCH_TABLE_MERGE_LOG (MERGE_ID, TABLE_NAME, ROW_COUNT)
			VALUES (@MERGE_ID, 'HEARING', (SELECT COUNT(EMPLOYEE_ID) FROM dbo.HEARING WHERE BATCH_ID = @PARM_BATCHMERGE))

		UPDATE dbo.HEARING
		SET	MOD_USR_NAME = @VAR_MODUSER
			, MOD_DATE_TIME = @VAR_MODDATETIME
			, BATCH_ID = @PARM_BATCHBASE
		WHERE BATCH_ID = @PARM_BATCHMERGE

		UPDATE dbo.BATCH
		SET MOD_USR_NAME = @VAR_MODUSER
			, MOD_DATE_TIME = @VAR_MODDATETIME
			, Hearing_Total_Participants = @EMP_CT
			, Hearing_Tests_Expected = @TEST_CT
			, Hearing_Tests_Imported = @TEST_CT
			, Hearing_Tests_Reviewed = @TEST_REVIEWED_CT
		WHERE BATCH_ID = @PARM_BATCHBASE
	END

	-- QUESTIONNAIRE-series tables
	SELECT	@TEST_CT = COUNT(EMPLOYEE_ID)
	FROM dbo.QUESTIONNAIRE
	WHERE BATCH_ID IN (@PARM_BATCHBASE, @PARM_BATCHMERGE)

	IF @TEST_CT > 0
	BEGIN
		PRINT 'UPDATE dbo.QUESTIONNAIRE - ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO dbo.EXM_BATCH_TABLE_MERGE_LOG (MERGE_ID, TABLE_NAME, ROW_COUNT)
			VALUES (@MERGE_ID, 'QUESTIONNAIRE', (SELECT COUNT(EMPLOYEE_ID) FROM dbo.QUESTIONNAIRE WHERE BATCH_ID = @PARM_BATCHMERGE))

		UPDATE	dbo.QUESTIONNAIRE
		SET	MOD_USR_NAME = @VAR_MODUSER
			, MOD_DATE_TIME = @VAR_MODDATETIME
			, BATCH_ID = @PARM_BATCHBASE
		WHERE	BATCH_ID = @PARM_BATCHMERGE

		UPDATE dbo.BATCH
		SET MOD_USR_NAME = @VAR_MODUSER
			, MOD_DATE_TIME = @VAR_MODDATETIME
			, Questionnaire_Tests_Expected = @TEST_CT
			, Questionnaire_Tests_Imported = @TEST_CT
		WHERE BATCH_ID = @PARM_BATCHBASE
	END

	-- RESPFIT-series tables
	SELECT	@EMP_CT = COUNT(DISTINCT EMPLOYEE_ID)
			, @TEST_CT = COUNT(EMPLOYEE_ID)
	FROM dbo.RESPFIT
	WHERE BATCH_ID IN (@PARM_BATCHBASE, @PARM_BATCHMERGE)

	IF @TEST_CT > 0
	BEGIN
		PRINT 'UPDATE dbo.RESPFIT - ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO dbo.EXM_BATCH_TABLE_MERGE_LOG (MERGE_ID, TABLE_NAME, ROW_COUNT)
			VALUES (@MERGE_ID, 'RESPFIT', (SELECT COUNT(EMPLOYEE_ID) FROM dbo.RESPFIT WHERE BATCH_ID = @PARM_BATCHMERGE))

		UPDATE dbo.RESPFIT
		SET	MOD_USR_NAME = @VAR_MODUSER
			, MOD_DATE_TIME = @VAR_MODDATETIME
			, BATCH_ID = @PARM_BATCHBASE
		WHERE	BATCH_ID = @PARM_BATCHMERGE

		UPDATE dbo.BATCH
		SET MOD_USR_NAME = @VAR_MODUSER
			, MOD_DATE_TIME = @VAR_MODDATETIME
			, MMP_Total_Participants = @EMP_CT
			, RespFit_Tests_Expected = @TEST_CT
			, RespFit_Tests_Imported = @TEST_CT
		WHERE BATCH_ID = @PARM_BATCHBASE
	END

	--============================================================================================================================================
	-- DELETE the batche from the XMReportPortal_PROD.dbo.SavedBatchID and XMReportPortal_PROD.dbo.SavedBatchIDFitTest tables
	-- These shouldn't be available during the time of execution . . . but just in case
	--============================================================================================================================================
	PRINT 'DELETE BatchID from XMReportPortal_PROD tables - ' + CONVERT(VARCHAR(27), GETDATE())
	DELETE FROM XMReportPortal_PROD.dbo.SavedBatchID WHERE BatchID = @PARM_BATCHMERGE
	DELETE FROM XMReportPortal_PROD.dbo.SavedBatchIDFitTest WHERE BatchID = @PARM_BATCHMERGE
	
	--============================================================================================================================================
	-- UPDATE Entity Entries bases on HydraBatchMergeProgress code
	--============================================================================================================================================
	-- Log & Merge state change for the batch entities
	INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, Notes_Comments)
		SELECT	E.ID
				, FS.ID AS CurrentFlowStateID
				, E.CurrentFlowStateID AS PreviousFlowStateID
				, 'Merged into batch ' + @PARM_BATCHBASE AS Note_Comments
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.BaseWorkflowID = E.BaseWorkflowID
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
											AND BS.Abbreviation = 'WFLW_MERGED'
		WHERE E.Batch_ID = @PARM_BATCHMERGE
			AND E.Table_Ref <> 'BATCH'

	-- Update the AssignmentApproved column for the DCP intial assignment queue
	UPDATE EQ
	SET AssignmentApproved = 'Merged'
	FROM dbo.EXMFLW_EntityQueues EQ
		INNER JOIN dbo.EXMFLW_Entities E ON E.ID = EQ.EntityID
	WHERE E.Batch_ID = @PARM_BATCHBASE

	-- Regress entities that have advacnced beyond Assigned for Reprocessing back to that state to progress with the new entities
	INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, Notes_Comments)
		SELECT	E.ID AS EntityID
				, Y.CutoffFlowStateID AS CurrentFlowStateID
				, E.CurrentFlowStateID AS PreviousFlowStateID
				, 'Reprocess required due to batch merge' As Note_Comments
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = E.CurrentFlowStateID
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
			INNER JOIN
				(
					SELECT	FS.ID AS CutoffFlowStateID
							, FS.BaseWorkflowID
							, BS.State_Comparison_Weight
					FROM dbo.EXMFLW_BaseStates BS
						INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.BaseStateID = BS.ID
						INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
					WHERE BS.Abbreviation = 'ASGN-REPROCESS-DCP'
				) Y ON Y.BaseWorkflowID = E.BaseWorkflowID
		WHERE E.Batch_ID = @PARM_BATCHBASE
			AND E.Table_Ref <> 'BATCH'
			AND BS.State_Comparison_Weight > Y.State_Comparison_Weight

	--============================================================================================================================================
	-- Delete the old batch if requested
	PRINT 'DELETE BatchID from dbo.BATCH table - ' + CONVERT(VARCHAR(27), GETDATE())
	DELETE FROM dbo.BATCH WHERE BATCH_ID = @PARM_BATCHMERGE

	--============================================================================================================================================
	--  UPDATE Entity Entries DONE
	--============================================================================================================================================
	-- Update Log Merge IS_COMPLETE
	UPDATE dbo.EXM_MERGE_LOG
	SET IS_COMPLETE = 1
	WHERE MERGE_ID = @MERGE_ID

	--============================================================================================================================================
	-- LOG the values from the final batch
	IF @PARM_REPORT IS NOT NULL
	BEGIN
		INSERT	#temp_STATUS
		SELECT	3, 'BASE BATCH Final'	AS STATUS
				, B.BATCH_ID
				, COUNT(Internal_ID)	AS EMP_CT
				, SUM(HEARING)			AS HEARING
				, SUM(QUESTIONNAIRE)	AS QUESTIONNAIRE
				, SUM(RESPFIT)			AS RESPFIT
		FROM dbo.BATCH AS B
			INNER JOIN dbo.uf_EXM_BatchParticipantTests(NULL, @PARM_BATCHBASE, NULL) AS P ON B.BATCH_ID = P.BATCH_ID
		WHERE B.BATCH_ID = @PARM_BATCHBASE
		GROUP BY B.BATCH_ID

		SELECT *
		FROM #temp_STATUS
		ORDER BY ID
	END

END

GO


