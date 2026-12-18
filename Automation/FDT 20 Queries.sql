declare @parm_wo	varchar(20)
 
set @parm_wo = '670592'
--set @parm_wo = '688677'
--set @parm_wo = '697779'
--set @parm_wo = '697783'
--set @parm_wo = '699084'
--set @parm_wo = '699826'
--set @parm_wo = '699958'
--set @parm_wo = '700638'

select * --distinct eCaptureUser, convert(datetime, convert(date, CreatedDateTime)) as CreatedDate, convert(time, CreatedDateTime) as CreatedTime
from DataTransferAccumulator.dbo.Manifest m
	inner join DataTransferAccumulator.dbo.Payload p on p.ID = m.PayloadID
where WorkOrder = @parm_wo
order by convert(datetime, convert(date, CreatedDateTime)), convert(time, CreatedDateTime)

select * 
from EXM_Staging.dbo.EXM_FDI_Import
where WorkOrder = @parm_wo

select distinct TEST_DATE
from dbo.hearing h
	inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
where b.WO_No = @parm_wo

select *
from EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
where [Work Order No_] = @parm_wo
	and Type = 1
	and Purpose = 'shift'
order by Date, [Start Time]
--select *
--from [vesconte\uniform].datapipe_prod.dbo.hearing h
--	inner join [vesconte\uniform].datapipe_prod.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
--where b.WO_No = @parm_wo

--select * 
--from dbo.EXM_FDI_Import
--where WorkOrder = @parm_wo


--update EXM_Staging.dbo.EXM_FDI_Import
--set Tech = 'Gary Lyons'
--where tech = 'Gary Lyons I I'

--select *
--from dbo.EXM_FDI_Import
--where WorkOrder = '667470'

--select *
--from dbo.BATCH
--where WO_No = '681758'