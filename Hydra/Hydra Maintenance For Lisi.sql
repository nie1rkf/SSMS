	DECLARE @PARM_WO VARCHAR(20)
	SET @PARM_WO = '624475'

	select b.WO_No
			, b.Name_Owner
			, bs.Name, BS.State_Comparison_Weight
			, ua.DisplayName 
			--, e.ID, e.BaseWorkflowID, e.CurrentFlowStateID
			, e.*
	from dbo.EXMFLW_Entities e
		inner join dbo.batch b on b.batch_id = e.batch_id
		inner join dbo.EXMFLW_BaseStates bs on bs.id = e.CurrentBaseStateID
		inner join dbo.EXMFLW_UserAccounts ua on ua.id = e.CurrentOwnerID
	where b.WO_No = @PARM_WO
	--AND E.CurrentBaseStateID NOT IN (33, 34)
	--and e.CurrentOwnerID = 249
	order by Batch_ID, Table_Ref, CreatedDateTime


DECLARE @PARM_ENTITYID	INT
set @PARM_ENTITYID = 1054719

select bs.Name, eoh.*
from dbo.EXMFLW_EntityStateHistory eoh
	inner join dbo.EXMFLW_FlowStates fs
			inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
		on fs.id = eoh.CurrentFlowStateID
where EntityID in (@PARM_ENTITYID)
order by EntityID, id

select ua.DisplayName, eoh.*
from dbo.EXMFLW_EntityOwnershipHistory eoh
	inner join dbo.EXMFLW_UserAccounts ua on ua.id = eoh.OwnerUserAccountID
where EntityID in (@PARM_ENTITYID)
ORDER BY ID

DELETE
from dbo.EXMFLW_EntityStateHistory
WHERE id in (20518798
, 20518800
, 20518802
, 20518804
, 20518806
, 20518808
, 20518810
, 20518812
)

DELETE
from dbo.EXMFLW_EntityOwnershipHistory
--where EntityID in (1004171, 1008662)
WHERE id in (4586627
)
