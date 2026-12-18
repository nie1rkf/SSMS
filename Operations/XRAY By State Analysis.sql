/*
select woh.[Service State]
		, c.[Company Name] + ' (' + c.[Company No_] as Company
		, woh.[Customer Name] + ' (' + woh.[Customer No_] as Customer
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
where woh.[Customer No_] <> '100001'
	and woh.No_ collate Latin1_General_100_CI_AS in (

select distinct b.WO_No
from DataPipe_PROD.dbo.xray x
	inner join DataPipe_PROD.dbo.BATCH b on b.batch_id = x.BATCH_ID
where test_date between dateadd(year, -1, convert(datetime, convert(date, getdate())))  and convert(datetime, convert(date, getdate()))

union all
select distinct b.WO_No
from DataPipe_PROD.dbo.ilox x
	inner join DataPipe_PROD.dbo.BATCH b on b.batch_id = x.BATCH_ID
where test_date between dateadd(year, -1, convert(datetime, convert(date, getdate())))  and convert(datetime, convert(date, getdate()))
)
order by  woh.[Service State]
		, c.[Company Name] + ' (' + c.[Company No_]
		, woh.[Customer Name] + ' (' + woh.[Customer Name]
*/

select distinct woh.[Service State]
		, rse.Description as Tech_Name
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.[Examinetics$Resource Schedule Entry] rse on rse.[Work Order No_] = woh.No_
															and rse.Type = 1
															and rse.Purpose = 'shift'
where woh.[Customer No_] <> '100001'
	and woh.No_ collate Latin1_General_100_CI_AS in (

select distinct b.WO_No
from DataPipe_PROD.dbo.xray x
	inner join DataPipe_PROD.dbo.BATCH b on b.batch_id = x.BATCH_ID
where test_date between dateadd(year, -1, convert(datetime, convert(date, getdate())))  and convert(datetime, convert(date, getdate()))

union all
select distinct b.WO_No
from DataPipe_PROD.dbo.ilox x
	inner join DataPipe_PROD.dbo.BATCH b on b.batch_id = x.BATCH_ID
where test_date between dateadd(year, -1, convert(datetime, convert(date, getdate())))  and convert(datetime, convert(date, getdate()))
)
order by  woh.[Service State]
		, rse.Description	