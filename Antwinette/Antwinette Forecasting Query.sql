SELECT  N.WO_No 
		, dbo.uf_NAV_AccountingPeriodYear(N.Service_Date) AS Yr                  
		, dbo.uf_NAV_AccountingPeriodNo(N.service_date) As Period                  
		, N.service_date
		, N.service_type                  
		, S.WO_Status                  
		, N.AA                  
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
FROM dbo.uf_NAV_RPR_WOs('01/01/2017','12/31/2017') N          
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S  ON S.WO_No = N.WO_no  
WHERE N.service_type = 'AUDIO'
GROUP BY  N.WO_No                  
		, dbo.uf_NAV_AccountingPeriodYear(N.Service_Date)                  
		, dbo.uf_NAV_AccountingPeriodNo(N.service_date)                  
		, N.service_type                  
		, N.service_date                  
		, S.WO_Status                  
		, AA                  
		, Region_name                  
		, region_no                  
		, region_type                  
		, Comp_no                  
		, Company                  
		, Cust_no                  
		, Customer                  
		, City                  
		, State                  
		, Zip