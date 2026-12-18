select *
from EXMFLW_Entities
where Batch_ID in (

select BATCH_ID
from BATCH
where CONVERT(datetime, convert(date, Date_Created)) between '10/1/2016' and GETDATE()
	and Company_No = '102457'
	and Source_Detail = 'CHS Data Imported'
	and DESCRIPTION = 'audio')
order by CreatedDateTime

select E.BATCH_ID, E.ID, E.Table_Ref, FS.BaseWorkflowID, FS.BaseStateID, FS.ProcessingSegmentID , esh.CurrentFlowStateID, FST.TargetFlowStateID, esh.CreatedDateTime, esh.CreatedName, BS.Name
from EXMFLW_Entities e
	inner join EXMFLW_EntityStateHistory esh on esh.EntityID = e.ID
	INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
										AND FS.Deleted = 0
	INNER JOIN dbo.EXMFLW_FlowStateTransitions FST ON FST.FlowStateID = FS.ID
	INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
										AND BS.Deleted = 0

where e.ID in (266455, 266462)
order by esh.EntityID, esh.id


select fs.ID
		, fs.BaseWorkflowID
		, fs.BaseStateID
		, fs.ProcessingSegmentID
		, BS.Name
from dbo.EXMFLW_FlowStates fs
	INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
										AND BS.Deleted = 0
where BaseWorkflowID = 28



