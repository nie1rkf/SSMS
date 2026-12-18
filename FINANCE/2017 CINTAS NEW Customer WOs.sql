SELECT	WOH.[Creation Date]		AS Creation_Date
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Creation Date]) AS Period
		, WOH.No_				AS WO_No
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, S.WO_Status			AS WO_Status
		, WOH.service_type		AS Service_Type
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_Revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE YEAR([Creation Date]) = 2017
	AND [Source] = 'CINTAS'
	AND [New Customer] = 'NEW'
ORDER BY MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Creation Date])
		, WOH.[Customer Name]