DECLARE @PARM_YR	INT
SET @PARM_YR = 2017

SELECT	WOH.No_ AS WO_No                  
		, dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Yr                  
		, dbo.uf_NAV_AccountingPeriodNo(S.service_date) As Period                  
		, S.service_date                 
		, WOH.service_type 
		, S.WO_Status                  
		, WOH.[Account Administrator] AS CSC                  
		, R.name AS Region_name                  
		, R.region_no AS Region_No
		, R.type AS Region_Type                  
		, C.[Company No_] AS Company_No
		, C.[Company Name] AS Company_Name
		, C.No_ AS Customer_No
		, C.Name AS Customer_Name
		, WOH.[Service City] AS City
		, WOH.[Service State] AS State
		, WOH.[Service Post Code] AS Zip
		, SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS RPR_revenue                  
		, SUM(dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)) AS Unit_Days                  
		, SUM(dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)) AS OHS_Days  
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt R ON R.region_no = WOH.region_no
WHERE YEAR(S.Service_Date) = @PARM_YR
GROUP BY WOH.No_
		, dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)
		, dbo.uf_NAV_AccountingPeriodNo(S.service_date)
		, S.service_date                 
		, WOH.service_type 
		, S.WO_Status                  
		, WOH.[Account Administrator]
		, R.name
		, R.region_no
		, R.type
		, C.[Company No_]
		, C.[Company Name]
		, C.No_
		, C.Name
		, WOH.[Service City]
		, WOH.[Service State]
		, WOH.[Service Post Code]
