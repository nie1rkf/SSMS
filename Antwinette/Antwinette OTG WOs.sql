SELECT	YEAR([Service Start Date])  AS YR
		, WOH.[Account Administrator] AS CSC
		, C.[Company No_] AS Company_No
		, C.[Company Name] AS Company_Name
		, WOH.[Customer No_] AS Customer_No
		, WOH.[Customer Name] AS Customer_Name
		, WOH.No_ AS WO_No
		, WOH.service_type
		, S.WO_Status
		, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT') AS Unit_Days
		, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'OHS') AS OHS_Days
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE YEAR([Service Start Date]) >= 2017
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	AND WOH.Source = 'OTG'
ORDER BY YEAR([Service Start Date])
		, WOH.[Account Administrator]
		, WOH.No_