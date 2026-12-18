select *
--delete
from dbo.EXMFLW_EntityStateHistory
where EntityID in (
select e.id--, *
from dbo.EXMFLW_Entities e
	inner join dbo.BATCH b on b.BATCH_ID = e.Batch_ID
where b.WO_No = '484335')
--and b.BATCH_ID in ('4659591'))
	and CreatedName = 'SystemMaintenance'
--and id in (15555176, 15554877, 15550777)

order by id desc

--select * from dbo.EXMFLW_UserAccounts
--select * from dbo.EXMFLW_BaseStates
select e.* 
from EXMFLW_Entities e
	inner join BATCH b on b.BATCH_ID = e.Batch_ID
 where WO_No = '518804'