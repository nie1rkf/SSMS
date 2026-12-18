/*
-- Melinda wanted Revenue, OHS and UNIT days and other details from 2018 - 2020 for all MMP & XRAY Service Types for Martin Marietta
select	c.[Company No_]
		, [Company Name]
		, woc.[Customer No_]
		, woc.[Customer Name]
		, c.regulatory_agency
		, c.City as [Service City]
		, c.County as [Service State]
		, woh.No_ as WO_No
		, YEAR(woh.[Service Start Date]) as YR
		, woh.[Service Start Date]
		, woh.[Service End Date]
		, woh.service_type
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_))	AS Unit_Days
		, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_))	AS OHS_Days
		--, A.Audio_Ct
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.[Examinetics$Work Order Customers] woc on woc.[Work Order No_] = woh.No_
	inner join dbo.Examinetics$Contact c on c.No_ = woc.[Customer No_]
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
	LEFT OUTER JOIN
		(	Select	h.ORG9_ID
					, b.WO_No
					, COUNT(*) AS Audio_Ct
			FROM DataPipe_PROD.dbo.HEARING h 
				inner join DataPipe_PROD.dbo.BATCH b on b.BATCH_ID = h.BATCH_ID 
			WHERE h.ORG2_ID = '100813'
				AND YEAR(TEST_DATE) >= 2019
			GROUP BY h.ORG9_ID
					, b.WO_No
		) A ON ORG9_ID = woc.[Customer No_] COLLATE Latin1_General_100_CI_AS
			AND A.WO_No = woh.No_ COLLATE Latin1_General_100_CI_AS
where c.[Company No_] = '100813'
	and year([Service Start Date]) between 2018 and 2020
	and s.WO_Status not in ('lost', 'cancelled')
	and woh.service_type in ('audio', 'xray', 'mmp')
*/
-- Antwinette wanted Revenue, OHS and UNIT days from 2019 - 2020 for all MMP & XRAY Service Types
select	c.[Company No_]
		, [Company Name]
		, woh.[Customer No_]
		, woh.[Customer Name]
		, c.regulatory_agency
		, c.City as [Service City]
		, c.County as [Service State]
		, woh.No_ as WO_No
		, cus.[Months to Reschedule]
		, YEAR(woh.[Service Start Date]) as YR
		, woh.[Service Start Date]
		, woh.[Service End Date]
		, woh.service_type
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_))	AS Unit_Days
		, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_))	AS OHS_Days
		--, A.Audio_Ct
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	inner join dbo.Examinetics$Customer cus on cus.No_ = woh.[Customer No_]
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
where year([Service Start Date]) between 2019 and 2020
	and s.WO_Status not in ('lost', 'cancelled')
	and woh.service_type in ('xray', 'mmp')
order by [Company Name], [Customer Name]



/*
-- Melinda wanted Revenue by Period for 2018 for Martin Marietta and Vulcan
select	[Company No_]
		, [Company Name]
		, Period
		, sum(RPR_revenue) as RPR_revenue
from
(
	select c.[Company No_]
			, c.[Company Name]
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(s.Service_Date) AS Period
			, woh.No_
			, CONVERT(decimal(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
	from dbo.[Examinetics$Work Order Header] woh
		inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
		inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
	where c.[Company No_] = '100813' -- '112936' --'100813'
		and year(s.Service_Date) = 2019
		and s.WO_Status not in ('lost', 'cancelled')
) x
group by [Company No_]
		, [Company Name]
		, Period
order by Period	
*/