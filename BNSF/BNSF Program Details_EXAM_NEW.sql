DECLARE @PARM_CLIENTID AS VARCHAR(12)
DECLARE @PARM_Division AS VARCHAR(2000)
DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_CLIENTID = '102457'
--SET @PARM_CLIENTID = '102457'
SET @PARM_START = '1/1/2008'
SET @PARM_STOP = '12/31/2013'

--select * from dbo.uf_NAV_CompanyProgramDetail(@PARM_CLIENTID, @PARM_START, @PARM_STOP)


SELECT	WO_No
		, service_start
		, service_end
		, YEAR(COALESCE(service_end, service_start)) AS YR
		, RPR_revenue
		, Comp_no
		, Company
		, Cust_no
		, Customer
		, parent_contact
		, parent_name
		, SUM(unit_days) AS total_unitdays
		, SUM(OHS_days * unit_days) AS total_OHSdays
		, MAX(base_charge) AS base_charge
FROM
(
	SELECT	WO_No
			, service_start
			, service_end
			, RPR_revenue
			, Comp_no
			, Company
			, Cust_no
			, Customer
			, parent_contact
			, dbo.uf_NAV_ContactInfo(parent_contact, 10) AS parent_name
			, CAST(CASE WHEN service_type <> 'DATASVCS' THEN unit_days ELSE thirdparty_days END AS int) AS unit_days
			, CAST(OHS_days AS int) AS OHS_days
			, CAST(CASE WHEN service_type <> 'DATASVCS' THEN base_charge ELSE thirdparty_days * thirdparty_charge END AS int) AS base_charge
FROM
(
	SELECT	WOH.No_ AS WO_No
			, WOH.[Service Start Date] AS service_start
			, WOH.[Service End Date] AS service_end
			, WOH.service_type
			, dbo.uf_NAV_WO_RevenueStatus(WOH.No_) AS RPR_revenue
			, CO.[Company No_] AS Comp_no
			, CO.[Company Name] AS Company
			, WOH.[Customer No_] AS Cust_no
			, WOH.[Customer Name] AS Customer
			, CASE WHEN ISNULL(CO.[Facility No_], '') <> '' THEN CO.[Facility No_] ELSE CO.[Company No_] END AS parent_contact
			, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) ELSE NULL END AS unit_days
			, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN dbo.uf_NAV_WOL_TotalOHSReq(WOH.No_) ELSE NULL END AS OHS_days
			, CASE WHEN WOL.[Type] = 'CHARGE' THEN WOL.[Amount] ELSE NULL END AS base_charge
			, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE ISNULL(DATEPART(day, WOH.[Service End Date] - WOH.[Service Start Date]), 1) END AS thirdparty_days
			, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE (SELECT TOP (1) price FROM EXAM_PROD.dbo.Examinetics$PRICING WHERE (contract_no = dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_],  COALESCE(WOH.[Service End Date], WOH.[Service Start Date]))) AND (type = 'CHARGE') AND (LEFT(product_no, 3) IN ('DAY','HDA')) ORDER BY line_no) END AS thirdparty_charge
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact CO ON Co.No_ = WOH.[Customer No_]
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] CC ON  WOL.[Type] = 'CHARGE' 
																	AND WOL.No_ = CC.Code
		WHERE	CO.[Company No_] = @PARM_CLIENTID
				AND WOH.[Service Start Date] >= @PARM_START AND WOH.[Service End Date] <= @PARM_STOP
				AND WOH.service_type IN ('AUDIO','MMP','DATASVCS')
				AND dbo.uf_NAV_WO_RevenueStatus(WOH.No_) IN ('SERVICED','ACTUAL')
				AND WOL.[Billing Option] = 'BILLABLE'
				AND WOL.[Type] IN ('CHARGE', 'PANEL', 'TEST')
				AND (WOL.[No_ Completed] > 0 OR WOL.[No_ Serviced] > 0)
		) AS WOD
) AS WOF
--where wo_no = '213587'
GROUP BY WO_No
		, service_start
		, service_end
		, RPR_revenue
		, Comp_no
		, Company, Cust_no
		, Customer
		, parent_contact
		, parent_name