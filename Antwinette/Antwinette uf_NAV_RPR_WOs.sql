SELECT	N.WO_No
		, SIH.No_ AS Invoice_No
		, N.region_owner AS CSC_Region_Owner
		, dbo.uf_NAV_AccountingPeriodYear(N.Service_Date) AS Yr
		, dbo.uf_NAV_AccountingPeriodNo(N.service_date) As Period
		, N.created_date
		, N.service_date
		, N.service_type
		, S.WO_Status
		, N.AA
		, N.Source
		, N.Region_name
		, N.region_no
		, N.region_type
		, N.Comp_no
		, N.Company
		, N.Cust_no
		, N.Customer
		, N.City
		, N.State
		, N.Zip
		, SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(N.WO_no, 'OPEN', NULL, 'ALL')) AS RPR_revenue
		, SUM(dbo.uf_NAV_WOL_TotalDayRates(N.WO_no)) AS Unit_Days
		, SUM(dbo.uf_NAV_WOL_TotalOHSReq_Actual(N.WO_no)) AS OHS_Days   
FROM dbo.uf_NAV_RPR_WOs('1/1/2019','12/31/2019') N
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH on N.WO_no = WOH.no_   
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S   ON S.WO_No = N.WO_no 
	LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.[Work Order No_] = WOH.No_

GROUP BY N.WO_No
		, SIH.No_
		, N.region_owner
		, dbo.uf_NAV_AccountingPeriodYear(N.Service_Date)
		, dbo.uf_NAV_AccountingPeriodNo(N.service_date)
		, N.created_date
		, N.service_date
		, N.service_type
		, S.WO_Status
		, N.AA
		, N.Source
		, N.Region_name
		, N.region_no
		, N.region_type
		, N.Comp_no
		, N.Company
		, N.Cust_no
		, N.Customer
		, N.City
		, N.State
		, N.Zip
