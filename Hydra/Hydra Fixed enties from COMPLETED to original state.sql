		DECLARE @PARM_WO VARCHAR(20)
		SET @PARM_WO = '713374'



--select * --bs.id, bs.Name, fs.BaseWorkflowID, fs.BaseStateID, eoh.*
delete
from dbo.EXMFLW_EntityStateHistory
	--inner join dbo.EXMFLW_FlowStates fs
	--		inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
	--	on fs.id = eoh.CurrentFlowStateID
where EntityID in (
select e.ID
FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
WHERE B.WO_No = @PARM_WO)
and CreatedName = 'TPA\rfrain'
--and convert(datetime, convert(date, CreatedDateTime)) = '12/19/2025'
