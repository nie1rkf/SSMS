--select * from dbo.EXMFLW_Entities where Batch_ID = '4650960'


DECLARE @PARM_ENTITY	INT
SET @PARM_ENTITY = 870227

delete from dbo.EXMFLW_EntityStateHistory		where EntityID in (select id from dbo.EXMFLW_Entities	where id in (@PARM_ENTITY))
delete from dbo.EXMFLW_EntityPriorityHistory	where EntityID in (select id from dbo.EXMFLW_Entities	where id in (@PARM_ENTITY))
delete from dbo.EXMFLW_EntityQueues				where EntityID in (select id from dbo.EXMFLW_Entities	where id in (@PARM_ENTITY))
delete from dbo.EXMFLW_EntityStateHistory		where EntityID in (select id from dbo.EXMFLW_Entities	where id in (@PARM_ENTITY))
delete from dbo.EXMFLW_EntityOwnershipHistory	where EntityID in (select id from dbo.EXMFLW_Entities	where id in (@PARM_ENTITY))
delete from dbo.EXMFLW_Entities																			where id in (@PARM_ENTITY)

