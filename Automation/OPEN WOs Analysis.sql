select distinct woh.No_ AS WO_No, service_type, [Account Administrator], Service_Start_Date, Service_End_Date

--UPDATE WOH
--	SET Requested = 1
--		, date_requested		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
--		, Verbal = 1
--		, date_verbal		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
--		, Booked = 1
--		, date_booked		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
--		, Communicated = 1
--		, date_communicated		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
--		, Serviced		= 1
--		, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
--		, Reported			= 1
--		, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
--		, Closed			= 1
--		, date_closed	= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
--		, Status		= 'CLOSED'
--		, Modified_Date	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
--		, Modified_By	= SYSTEM_USER
--update wol
--set [No_ Scheduled] = 0
--	, [Billing Option] = 'CANCELLED'
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.uv_WO_status s on s.wo_no = woh.no_
	left outer join EXM_NAVISION.dbo.[Examinetics$Work Order line] wol on wol.[Work Order No_] = woh.No_
	left outer join
		(
			select b.wo_no
					, count(*) ct
			from dbo.exm_clearance q
				inner join dbo.batch b on b.batch_id = q.batch_id
			group by b.WO_No
		) X on x.WO_No = woh.no_ collate Latin1_General_100_CI_AS
where woh.[Service Start Date] between '12/28/2024' and '12/27/2025'
and s.WO_Status = 'OPEN'
and woh.service_type not in ('MMP', 'XRAY', 'MEDREVIEW')
and ct is null
--and woh.[Account Administrator] = 'MINDY.BIALEK'
order by s.Service_Start_Date

