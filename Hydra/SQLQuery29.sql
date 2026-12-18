DECLARE @PARM_WO VARCHAR(20)
SET @PARM_WO = '532148'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No					VARCHAR(20)
	, Batch_ID				VARCHAR(20)
	, Entitity_ID			INT
	, CurrentBaseStateID	INT
	, BaseStateName			VARCHAR(100)
	, DisplayName			VARCHAR(100)
	, BaseWorkflowID		INT
	, CurrentFlowStateID	INT
)

INSERT INTO #TBL_TEMP
	SELECT	B.WO_No
			, E.Batch_ID
			, E.ID AS Entitity_ID
			, E.CurrentBaseStateID
			, BS.Name AS BaseStateName
			, UA.DisplayName
			, E.BaseWorkflowID
			, E.CurrentFlowStateID
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B on B.BATCH_ID = E.Batch_ID
		INNER JOIN dbo.EXMFLW_BaseStates bs on bs.id = e.CurrentBaseStateID
		INNER JOIN dbo.EXMFLW_UserAccounts ua on ua.id = e.CurrentOwnerID
	WHERE B.WO_No = @PARM_WO
		AND E.CurrentBaseStateID = 28
		AND E.BaseWorkflowID <> 15

SELECT * FROM #TBL_TEMP

;WITH CTE
AS
(
	SELECT	T.Entitity_ID				AS EntityID
			, FST.TargetFlowStateID		AS CurrentFlowStateID
			, FST.FlowStateID			AS PreviousFlowStateID
			, FST.TransitionRuleID		AS TransitionID
			, BS.Name					AS BaseStateName
	FROM #TBL_TEMP T
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST 
		INNER JOIN dbo.EXMFLW_FlowStates FS 
				INNER JOIN dbo.EXMFLW_BaseStates BS on BS.id = FS.BaseStateID
			ON FS.id = FST.TargetFlowStateID
		ON FST.FlowStateID = T.CurrentFlowStateID

	UNION ALL
	SELECT	T.EntityID			AS EntityID
			, FST.TargetFlowStateID	AS CurrentFlowStateID
			, FST.FlowStateID		AS PreviousFlowStateID
			, FST.TransitionRuleID	AS TransitionID
			, BS.Name				AS BaseStateName
	FROM CTE T
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST
		INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS on BS.id = FS.BaseStateID
			ON FS.id = FST.TargetFlowStateID
		ON FST.FlowStateID = T.CurrentFlowStateID
	
) 

--select * from cte

INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID)
	SELECT EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID
	FROM CTE

-- Batch Entity
TRUNCATE TABLE #TBL_TEMP

INSERT INTO #TBL_TEMP
	SELECT	B.WO_No
			, E.Batch_ID
			, E.ID AS Entitity_ID
			, E.CurrentBaseStateID
			, BS.Name AS BaseStateName
			, UA.DisplayName
			, E.BaseWorkflowID
			, E.CurrentFlowStateID
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B on B.BATCH_ID = E.Batch_ID
		INNER JOIN dbo.EXMFLW_BaseStates bs on bs.id = e.CurrentBaseStateID
		INNER JOIN dbo.EXMFLW_UserAccounts ua on ua.id = e.CurrentOwnerID
	WHERE B.WO_No = @PARM_WO
		AND E.CurrentBaseStateID = 28
		AND E.BaseWorkflowID = 15

SELECT * FROM #TBL_TEMP

;WITH CTE
AS
(
	SELECT	T.Entitity_ID				AS EntityID
			, FST.TargetFlowStateID		AS CurrentFlowStateID
			, FST.FlowStateID			AS PreviousFlowStateID
			, FST.TransitionRuleID		AS TransitionID
			, BS.Name					AS BaseStateName
	FROM #TBL_TEMP T
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST 
		INNER JOIN dbo.EXMFLW_FlowStates FS 
				INNER JOIN dbo.EXMFLW_BaseStates BS on BS.id = FS.BaseStateID
			ON FS.id = FST.TargetFlowStateID
		ON FST.FlowStateID = T.CurrentFlowStateID

	UNION ALL
	SELECT	T.EntityID			AS EntityID
			, FST.TargetFlowStateID	AS CurrentFlowStateID
			, FST.FlowStateID		AS PreviousFlowStateID
			, FST.TransitionRuleID	AS TransitionID
			, BS.Name				AS BaseStateName
	FROM CTE T
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST
		INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS on BS.id = FS.BaseStateID
			ON FS.id = FST.TargetFlowStateID
		ON FST.FlowStateID = T.CurrentFlowStateID
	
) 

select * from cte

--INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID)
--	SELECT EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID
--	FROM CTE