select	C.[Country Code] AS Country
		, c.[County] AS State
		, SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Revenue
from EXAM_PROD.dbo.[Examinetics$Work Order Header] woh
	inner join EXAM_PROD.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
where [Service End Date] between '1/1/2015' and '12/31/2015'
GROUP BY C.[Country Code]
		, c.[County]
ORDER BY C.[Country Code]
		, c.[County]