--select * from dbo.BATCH where BATCH_ID = '4645580'


;with cte as
(
	select 767854						as EntityID
			, fst.TargetFlowStateID		as CurrentFlowStateID
			, fst.FlowStateID			as PreviousFlowStateID
			, fst.TransitionRuleID		as TransitionID
			, bs.Name					as BaseStateName
			, getdate()					as CreatedDateTime
	from dbo.EXMFLW_FlowStateTransitions fst 
		inner join dbo.EXMFLW_FlowStates fs 
				inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
			on fs.id = fst.TargetFlowStateID
	where fst.FlowStateID = 1347

	union all
	select	cte.EntityID
			, fst.TargetFlowStateID	as CurrentFlowStateID
			, fst.FlowStateID		as PreviousFlowStateID
			, fst.TransitionRuleID	as TransitionID
			, bs.Name				as BaseStateName
			, dateadd(MINUTE, 1, cte.CreatedDateTime) as CreatedDateTime
	from dbo.EXMFLW_FlowStateTransitions fst 
		inner join cte cte on cte.CurrentFlowStateID = fst.FlowStateID
		inner join dbo.EXMFLW_FlowStates fs 
				inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
			on fs.id = fst.TargetFlowStateID
	
) 

--select * from cte

--insert into dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID, CreatedDateTime)
select EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID, CreatedDateTime-- , BaseStateName
from cte

select * from dbo.EXMFLW_EntityStateHistory where EntityID = 767854  order by CreatedDateTime


--	update dbo.EXMFLW_EntityStateHistory
--	set CreatedDateTime = '2020-12-10 14:52:58.433'
--	where id = 16660581

--	update dbo.EXMFLW_EntityStateHistory
--	set CreatedDateTime = '2020-12-10 14:53:58.433'
--	where id = 16660582

--	update dbo.EXMFLW_EntityStateHistory
--	set CreatedDateTime = '2020-12-10 14:54:58.433'
--	where id = 16660583
