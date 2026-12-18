SELECT	[Customer No_]
		, [Customer Name]
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(No_, 1, 0) AS RPR_Revenue
FROM dbo.[Examinetics$Work Order Header]
WHERE Source = 'CINTAS'
	AND Lost = 1
	AND YEAR([Service Start Date]) = 2017

--SELECT	C.[Company No_]
--		, C.[Company Name]
--		, WOH.[Customer No_]
--		, WOH.[Customer Name]
--		, WOH.[Service Start Date]
SELECT		distinct WOH.Source AS WO_Source
		--, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_Revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
										AND C.Inactive = 1
WHERE YEAR([Service Start Date]) = 2017
ORDER BY WOH.[Service Start Date]
		, C.[Company Name]
		, C.Name