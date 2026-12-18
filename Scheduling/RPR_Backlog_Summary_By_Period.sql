
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SERVICE	VARCHAR(20)

SET @PARM_START = '1/1/2017'
SET @PARM_STOP = '12/30/2017'
SET @PARM_SERVICE = 'AUDIO'

SELECT	CASE WHEN WO_Status IN ('OPEN', 'VERBAL, REQUESTED') THEN 1 ELSE 2 END AS SCHEDULED_SORT
		, CASE WHEN WO_Status IN ('OPEN', 'VERBAL, REQUESTED') THEN 'Open' ELSE 'Booked' END AS SCHEDULED
		, Report_Segment
		, Service_Sort
		, Service_Type
		, Service_Year
		, Service_Period
		, New_Customer
		, COALESCE(COUNT(WO_No), 0)		AS WO_No
		, CONVERT(DEC(10,1), COALESCE(SUM(RPR_Revenue), 0)) AS RPR_revenue
		, CONVERT(DEC(10,1), COALESCE(SUM(UNIT_Days), 0))	AS UNIT_Days
		, CONVERT(DEC(10,1), COALESCE(SUM(OHS_Days), 0))	AS OHS_Days
		--, CASE WHEN COALESCE(SUM(UNIT_days), 0) = 0	THEN 0 ELSE CONVERT(DEC(10,2), SUM(RPR_revenue) / SUM(UNIT_days))	END AS COST_UNIT_Days
		--, CASE WHEN COALESCE(SUM(OHS_days), 0) = 0	THEN 0 ELSE CONVERT(DEC(10,2), SUM(RPR_revenue) / SUM(OHS_days))	END AS COST_OHS_Days
FROM
(
	SELECT	RR.Type				AS Report_Segment
			, WOH.service_type	AS Service_Type
			, CASE	WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 200 END AS Service_Sort
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Service_Period
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Service_Year
			, S.Service_Date	AS Service_Date
			, S.WO_Status		AS WO_Status
			, WOH.No_			AS WO_No
			, [New Customer]	AS New_Customer
			, CASE WHEN WOH.service_type <> 'MMP'
				THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
				ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_Revenue
			, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)			AS UNIT_Days
			, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)	AS OHS_Days
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN	dbo.Examinetics$Contact C 
				INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
			ON C.No_  = WOH.[Customer No_]
		INNER JOIN	dbo.Examinetics$region_mgmt RR ON RR.region_no = WOH.region_no
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.service_type IN (@PARM_SERVICE)
		AND CUS.[Credit Limit (LCY)] = 0
) T
GROUP BY WO_Status
		, Report_Segment 
		, Service_Type
		, Service_Sort
		, Service_Year
		, Service_Period
		, New_Customer
ORDER BY SCHEDULED_SORT
		, SERVICE_PERIOD