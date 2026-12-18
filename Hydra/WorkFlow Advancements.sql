IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WOs'))
DROP TABLE #TBL_WOs;

CREATE TABLE #TBL_WOs
(
	ID		INT IDENTITY(1,1)
	, WO_No	VARCHAR(20)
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
	, Table_Ref				VARCHAR(128)
)

DECLARE @WO					VARCHAR(20)
DECLARE @ID					INT
DECLARE @ENTITYID			INT
DECLARE @CurrentFlowStateID	INT
DECLARE @BaseWorkflowID		INT

DECLARE @VAR_CurrentFlowStateID		INT
DECLARE @VAR_PreviousFlowStateID	INT
DECLARE @VAR_BASE_TransitionID		INT
DECLARE @VAR_BaseWorkflowID			INT
DECLARE @Table_Ref					VARCHAR(128)

INSERT INTO #TBL_WOs (WO_No)
VALUES 
 ('795521')
	
DECLARE Cursor_WO cursor FOR
	SELECT WO_No
	FROM #TBL_WOs
	ORDER BY ID

	OPEN Cursor_WO
	FETCH NEXT
	FROM Cursor_WO
	INTO @WO

	WHILE (@@FETCH_STATUS = 0)
	BEGIN

	DECLARE Cursor_FLOW cursor FOR
		SELECT ID, CurrentFlowStateID, BaseWorkflowID, Table_Ref
		FROM dbo.EXMFLW_Entities 
		WHERE Batch_ID IN (SELECT Batch_ID FROM dbo.BATCH WHERE WO_No = @WO)
			AND Table_Ref <> 'BATCH'
		--	and CurrentBaseStateID IN (28, 80) -- Pending Mailing (Mailroom)
			AND CurrentBaseStateID NOT IN (33, 34) -- 3
			--and CurrentBaseStateID = 66

		OPEN Cursor_FLOW
		FETCH NEXT
		FROM Cursor_FLOW
		INTO @ENTITYID, @CurrentFlowStateID, @BaseWorkflowID, @Table_Ref

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN

			;WITH CTE AS
			(
				SELECT	1							AS Sort
						, @ENTITYID					AS EntityID
						, @BaseWorkflowID			AS BaseWorkflowID
						, FST.TargetFlowStateID		AS CurrentFlowStateID
						, FST.FlowStateID			AS PreviousFlowStateID
						, FST.TransitionRuleID		AS TransitionID
						, BS.Name					AS BaseStateName
						, @Table_Ref				AS Table_Ref
				FROM EXMFLW_FlowStateTransitions fst 
					inner join dbo.EXMFLW_FlowStates fs 
							inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
						on fs.id = fst.TargetFlowStateID
				WHERE fst.FlowStateID = @CurrentFlowStateID
					AND fst.TargetFlowStateID NOT IN (1290, 1295)

				UNION ALL
				SELECT	Sort + 1				AS Sort
						, CTE.EntityID			AS EntityID
						, CTE.BaseWorkflowID	AS BaseWorkflowID
						, FST.TargetFlowStateID AS CurrentFlowStateID
						, FST.FlowStateID		AS PreviousFlowStateID
						, FST.TransitionRuleID	AS TransitionID
						, BS.Name				AS BaseStateName
						, @Table_Ref			AS Table_Ref
				FROM dbo.EXMFLW_FlowStateTransitions fst 
					inner join cte cte on cte.CurrentFlowStateID = fst.FlowStateID
					inner join dbo.EXMFLW_FlowStates fs 
							inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
						ON fs.id = fst.TargetFlowStateID
				WHERE fst.TargetFlowStateID NOT IN (1290, 1295, 1039, 1093, 937)
			--WHERE (FST.TargetFlowStateID IN (1320, 1321, 1322, 1323, 1324, 1325, 1326) AND CTE.BaseWorkflowID = 27) -- Routed to Audiology Review
			) 

			INSERT INTO #TBL_EXMFLOWS
				SELECT	Sort
						, EntityID
						, CurrentFlowStateID
						, PreviousFlowStateID
						, TransitionID
						, BaseStateName
						, Table_Ref
				FROM CTE

				--select * from  #TBL_EXMFLOWS

			--===================================================================================================================
				DECLARE Cursor_RFFLOW CURSOR FOR
					SELECT CurrentFlowStateID, PreviousFlowStateID, TransitionID
					FROM #TBL_EXMFLOWS
					WHERE CHARINDEX('clearance', BaseStateName) = 0
					ORDER BY SORT

					OPEN Cursor_RFFLOW
					FETCH NEXT
					FROM Cursor_RFFLOW
					INTO @VAR_CurrentFlowStateID, @VAR_PreviousFlowStateID, @VAR_BASE_TransitionID

					-- Loop until no more records fetched
					WHILE (@@FETCH_STATUS = 0)
					BEGIN

					INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID)
						SELECT DISTINCT ESH.EntityID, @VAR_CurrentFlowStateID, @VAR_PreviousFlowStateID, @VAR_BASE_TransitionID
						FROM dbo.EXMFLW_EntityStateHistory ESH
						WHERE EntityID = @ENTITYID

						WAITFOR DELAY '00:00:00:50'

						-- fetch next record
						FETCH NEXT
						FROM Cursor_RFFLOW
						INTO @VAR_CurrentFlowStateID, @VAR_PreviousFlowStateID, @VAR_BASE_TransitionID
					END

				-- Release cursor
				CLOSE Cursor_RFFLOW
				DEALLOCATE Cursor_RFFLOW

			DELETE FROM #TBL_EXMFLOWS

			-- fetch next record
			FETCH NEXT
			FROM Cursor_FLOW
			INTO @ENTITYID, @CurrentFlowStateID, @BaseWorkflowID, @Table_Ref

		END

	-- Release cursor
	CLOSE Cursor_FLOW
	DEALLOCATE Cursor_FLOW

	PRINT @WO
	-- fetch next record
	FETCH NEXT
	FROM Cursor_WO
	INTO @WO
END

-- Release cursor
CLOSE Cursor_WO
DEALLOCATE Cursor_WO

--select * from #TBL_EXMFLOWS

--select * from dbo.EXMFLW_EntityStateHistory where EntityID = @ENTITYID ORDER BY ID
/*

	DECLARE Cursor_FLOW cursor FOR
		SELECT ID
		FROM dbo.EXMFLW_EntityStateHistory
		WHERE EntityID = @ENTITYID 
			AND CreatedName = 'TPA\rfrain'
		ORDER BY ID

		OPEN Cursor_FLOW
		FETCH NEXT
		FROM Cursor_FLOW
		INTO @ID

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN

			UPDATE dbo.EXMFLW_EntityStateHistory
			SET CreatedDateTime = GETDATE()
			WHERE ID = @ID

			WAITFOR DELAY '00:00:00:50'

			-- fetch next record
			FETCH NEXT
			FROM Cursor_FLOW
			INTO @ID
		END

	-- Release cursor
	CLOSE Cursor_FLOW
	DEALLOCATE Cursor_FLOW
*/

/*
update EXM_NAVISION.dbo.examinetics$customer
set [Credit Limit (LCY)] = .01
where no_ = '295007'
update EXM_NAVISION.dbo.examinetics$customer
set [Credit Limit (LCY)] = 0
where no_ = '295007'

*/