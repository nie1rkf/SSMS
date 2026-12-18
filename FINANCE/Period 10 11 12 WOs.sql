SELECT	c.[Company No_]
		, c.[Company Name]
		, woh.[Customer No_]
		, woh.[Customer Name]
		, c.Address
		, c.City
		, c.County as State
		, c.[Post Code] as ZipCode
		, woh.no_ as WO_No
		, S.WO_Status
		, S.Service_Start_Date
		, S.Service_End_Date
		, woh.service_type
		, woh.Source
		, MIS_REPORTS.dbo.uf_NAV_RSE_TotalUnitOHSDays(woh.no_, 'UNIT') AS Unit_Days
		, MIS_REPORTS.dbo.uf_NAV_RSE_TotalUnitOHSDays(woh.no_, 'OHS') AS Unit_Days
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) as RPF_Revenue
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.uv_wo_status s on s.wo_no = woh.No_
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
where s.WO_Status not in ('cancelled', 'lost')
and woh.service_type in ('audio', 'mmp')
and s.Service_Date between '10/1/2017' and '12/30/2017'
and woh.Source in ('EXAMINETICS', 'OTG', '')

