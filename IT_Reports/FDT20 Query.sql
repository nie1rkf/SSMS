
select	COUNT(distinct [Work Order No_]) as WOs
		, count(distinct no_) as Techs
From EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] rse
where date = '7/10/2024'
	and type = 1 
	and Description <> ''
	and CHARINDEX('tech', Description) = 0
	and CHARINDEX('xray', Description) = 0
	and CHARINDEX('nurse', Description) = 0

--select distinct eCaptureUser -- WorkOrder--, eCaptureUser
select count(distinct WorkOrder)
from DataTransferAccumulator.dbo.Manifest
where WorkOrder in (
select [Work Order No_] collate Latin1_General_100_CI_AS
From EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] rse
where date = '7/10/2024'
	and type = 1 
	and Description <> ''
	and CHARINDEX('tech', Description) = 0
	and CHARINDEX('xray', Description) = 0
	and CHARINDEX('nurse', Description) = 0)


select *
from
(
	select	distinct [Work Order No_] as WO_No
	From EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] rse
	where date = '7/10/2024'
		and type = 1 
		and Description <> ''
		and CHARINDEX('tech', Description) = 0
		and CHARINDEX('xray', Description) = 0
		and CHARINDEX('nurse', Description) = 0
) r
	left outer join
		(
			select distinct WorkOrder
			from DataTransferAccumulator.dbo.Manifest
			where WorkOrder in (
			select [Work Order No_] collate Latin1_General_100_CI_AS
			From EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] rse
			where date = '7/10/2024'
				and type = 1 
				and Description <> ''
				and CHARINDEX('tech', Description) = 0
				and CHARINDEX('xray', Description) = 0
				and CHARINDEX('nurse', Description) = 0)
		) d on d.WorkOrder = r.WO_No collate Latin1_General_100_CI_AS
where d.WorkOrder is null


select Description, Type, no_, *
from EXM_NAVISION.dbo.[Examinetics$Work Order Line]
where [Work Order No_] in (
 '630816'
, '652603'
, '657009'
, '657250'
, '660519'
--, '660613' -- QNFT/QLFT
, '662587'
--, '663996' -- QNFT/QLFT
--, '667681' -- QNFT/QLFT
, '669894'
--, '685406' -- QNFT/QLFT
--, '691499' -- QNFT/QLFT
, '693662'
--, '693807' -- QNFT/QLFT
, '695053'
--, '696044' -- QNFT/QLFT
)
and Type not in ('CHARGE', 'TEST')
and not (Type = 'panel' and No_ in ('00010', '00020', '00021', '00022', '00023'))
order by [Work Order No_], [Line No_]

select *
from DataPipe_PROD.dbo.batch
where wo_no in (
'630816'
, '652603'
, '660519'
, '695053')