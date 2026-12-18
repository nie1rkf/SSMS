--select *
--from dbo.exm_orginfo
--where company = ''

select *
from dbo.BATCH
where batch_id = '4905063'

select	b.WO_No
		, woh.service_type
		--, e.Batch_ID
		--, bs.ID
		--, bs.Name
		, sum(case when bs.ID = 16 then 1 else 0 end) as [Routed to Audiology Review]
		, sum(case when bs.ID = 3 then 1 else 0 end) as [Completed]
from dbo.EXMFLW_Entities e
	inner join dbo.EXMFLW_EntityStateHistory esh on esh.EntityID = e.ID
			inner join dbo.EXMFLW_FlowStates fs
				inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
		on fs.id = esh.CurrentFlowStateID
	inner join dbo.batch b on b.batch_id = e.batch_id
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh on woh.no_ = b.WO_No collate Latin1_General_100_CI_AS
												and woh.service_type not in ('mmp', 'xray')
												and woh.service_type in ('AUDIO', 'AUDIO NT')
where year(e.CreatedDateTime) = 2024
and EntityTypeID = 2
--and b.wo_no = '655252'
group by b.WO_No
		, woh.service_type
		--, e.Batch_ID



