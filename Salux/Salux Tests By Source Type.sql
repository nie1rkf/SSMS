select b.Source_Type
		, month(Record_Date) as Mth
		, count(*) CT
from dbo.EXM_OnDemandService a
	inner join dbo.BATCH b on b.BATCH_ID = a.BatchID
group by b.Source_Type
		, month(Record_Date)
