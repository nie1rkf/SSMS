select	Yr
		, [Company No_]
		, [Company Name]
		, sum(Clear_Ct) AS Clear_Ct
		, sum(Clearance_Revenue) AS Clearance_Revenue
from
(
	select	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(woh.[Service Start Date]) as Yr
			, c.[Company No_]
			, c.[Company Name]
			, woh.No_ AS WO_No
			, count(coalesce(cl.Employee_ID,0)) as Clear_Ct
			--, woh.service_type
			, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) as Clearance_Revenue
			--, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) as RPR_Revenue
	from dbo.[Examinetics$Work Order Header] woh
		inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
		inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
		left outer join DataPipe_PROD.dbo.BATCH b on b.WO_No = woh.no_ collate Latin1_General_100_CI_AS
			inner join DataPipe_PROD.dbo.EXM_Clearance cl on cl.Batch_ID = b.BATCH_ID
	where woh.[Service Start Date] >= '12/31/2017'
		--[Service Start Date] >= '2019-12-29'
		--and [Service End Date] <= '2020-12-26'
		and s.WO_Status not in ('lost', 'cancelled', 'open')
	group by MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(woh.[Service Start Date])
			, c.[Company No_]
			, c.[Company Name]
			, woh.No_
			, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0)
) x
where Clearance_Revenue > 0 
GROUP BY Yr
		, [Company No_]
		, [Company Name]
ORDER BY Yr
		, [Company Name]


