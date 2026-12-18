SELECT	WOH.No_ AS WO_No
		, dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Yr
		, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) As Period
		, S.Service_Date
		, S.WO_Status
		, WOH.[Account Administrator] AS AA
		, RR.name AS Region_Name
		, WOH.region_no AS Region_No
		, RR.type AS Region_Type
		, SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS RPR_revenue
		, SUM(dbo.uf_NAV_WOL_TotalDayRates(WOH.No_))		AS 'Unit_Days'
		, SUM(dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_))	AS 'OHS_Days'
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.Examinetics$region_mgmt RR ON RR.region_no = WOH.region_no
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S  ON S.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN '6/28/2015' AND '12/28/2016'
	AND service_type = 'AUDIO'
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'SERVICED', 'SCHEDULED')
GROUP BY WOH.No_
		 , S.Service_Date
		 , S.WO_Status
		 , WOH.[Account Administrator]
		 , RR.name
		 , WOH.region_no
		 , RR.type
ORDER BY Yr
		, Period

