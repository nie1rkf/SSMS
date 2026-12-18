SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(WOH.[Service Start Date]) AS Yr
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service Start Date]) AS Period
		, WOH.No_ AS WO_No
		, WOH.service_type AS Service_Type
		, WOH.[Customer No_] AS Customer_No
		, WOH.[Customer Name] AS Customer_Name
		, WOH.[New Customer]	AS New_Customer
		, WOH.[Account Administrator] AS CSC
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_	
WHERE service_type = 'PROSVCS'
	AND [Service Start Date] > '1/1/2020'
	AND [Account Administrator] IN ('RHOLLEY', 'APRIL.PARKER')
	AND WO_Status NOT IN ('LOST', 'CANCELED')
ORDER BY MIS_Reports.dbo.uf_NAV_AccountingPeriodYear([Service Start Date])
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo([Service Start Date])
