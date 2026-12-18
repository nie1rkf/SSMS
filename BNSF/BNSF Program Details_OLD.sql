DECLARE @PARM_CLIENTID VARCHAR(12)
DECLARE @PARM_Division VARCHAR(50)
DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME

SET @PARM_CLIENTID = '102457'
SET @PARM_START = '1/1/2013'
SET @PARM_STOP = '12/31/2013'

DECLARE @PARM_STOP_2013 DATETIME
SET @PARM_STOP_2013 = CASE WHEN @PARM_STOP > '12/31/2013' THEN '12/31/2013' ELSE @PARM_STOP END

SELECT *
FROM
(
	SELECT	WO_No
			, service_date
			, YEAR(service_date) AS service_year
			, Comp_no
			, Company
			, Cust_no
			, Customer
			, parent_contact
			, dbo.uf_NAV_ContactInfo(parent_contact, 10) AS parent_name
			, SUM(unit_days) AS total_unitdays
			, SUM(OHS_days * unit_days) AS total_OHSdays
--			, MAX(base_charge) AS MAX_base_charge
			, SUM(base_charge) AS SUM_base_charge
			, COALESCE(SUM(tests_audio), 0) 
				/* + ISNULL(SUM(tests_respclear), 0) */ 
				+ COALESCE(SUM(tests_PFT), 0) 
				+ COALESCE(SUM(tests_QNFT), 0) 
				+ COALESCE(SUM(tests_QLFT), 0) 
				+ COALESCE(SUM(tests_vision), 0) AS tests_total
			, COALESCE(SUM(total_people), 0) AS people_total
			, COALESCE(SUM(tests_audio), 0) AS tests_audio
			, COALESCE(SUM(tests_respclear), 0) AS tests_respclear
			, COALESCE(SUM(tests_PFT), 0) AS tests_PFT
			, COALESCE(SUM(tests_QNFT), 0) + COALESCE(SUM(tests_QLFT), 0) AS tests_fit
			, COALESCE(SUM(tests_vision), 0) AS tests_vision
	FROM
	(
		SELECT	WO_No
				, service_date
				, Comp_no
				, Company
				, Cust_no
				, Customer
				, parent_contact
				, COALESCE(CASE WHEN service_type <> 'DATASVCS' THEN unit_days ELSE thirdparty_days END, 0) AS unit_days
				, COALESCE(OHS_days, 0) AS OHS_days
				, COALESCE(CASE WHEN service_type <> 'DATASVCS' THEN base_charge ELSE thirdparty_days * thirdparty_charge END, 0) AS base_charge
				, CASE WHEN WOL_type = 'CHARGE' AND WOL_no = 'PARTICIPANTS'		THEN WOL_items ELSE NULL END	AS total_people
				, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00001')			THEN WOL_items ELSE NULL END	AS tests_audio
				, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00010', '00011') THEN WOL_items ELSE NULL END	AS tests_respclear
				, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00020')			THEN WOL_items ELSE NULL END 	AS tests_PFT
				, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00021')			THEN WOL_items ELSE NULL END 	AS tests_QNFT
				, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('00022')			THEN WOL_items ELSE NULL END 	AS tests_QLFT
				, CASE WHEN WOL_type = 'PANEL' AND WOL_no IN ('10072')			THEN WOL_items ELSE NULL END 	AS tests_vision
		FROM
		(
			SELECT	WOH.No_ AS WO_No
					, COALESCE(WOH.[Service End Date], WOH.[Service Start Date]) AS service_date
					, WOH.service_type
					, CO.[Company No_] AS Comp_no
					, CO.[Company Name] AS Company
					, WOH.[Customer No_] AS Cust_no
					, WOH.[Customer Name] AS Customer
					, CASE WHEN ISNULL(CO.[Facility No_], '') <> '' THEN CO.[Facility No_] ELSE CO.[Company No_] END AS parent_contact
					, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN dbo.uf_NAV_WOL_TotalDayRates( WOH.No_) ELSE NULL END AS unit_days
					, CASE WHEN WOL.[Type] = 'CHARGE' AND CC.Description LIKE '%Day%' THEN dbo.uf_NAV_WOL_TotalOHSReq( WOH.No_) ELSE 0 END AS OHS_days
					, CASE WHEN WOL.[Type] = 'CHARGE' THEN WOL.[Amount] ELSE 0 END AS base_charge
					, WOL.[Type] AS WOL_type
					, WOL.[No_] AS WOL_no
					, CONVERT(INT, CASE WHEN WOL.[No_ Completed] <> 0 THEN WOL.[No_ Completed] ELSE WOL.[No_ Serviced] END) AS WOL_items
					, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE ISNULL(DATEPART(day, WOH.[Service End Date] - WOH.[Service Start Date]), 1) END AS thirdparty_days
					, CASE WHEN WOH.service_type <> 'DATASVCS' OR WOL.[Type] <> 'CHARGE' OR WOL.[No_] <> 'PARTICIPANTS' THEN NULL ELSE (SELECT TOP (1) price FROM EXAM_PROD.dbo.Examinetics$PRICING WHERE (contract_no = dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], COALESCE(WOH.[Service End Date], WOH.[Service Start Date]))) AND (type = 'CHARGE') AND (LEFT(product_no, 3) IN ('DAY','HDA')) ORDER BY line_no) END AS thirdparty_charge
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
					LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact CO ON Co.No_ = WOH.[Customer No_]
					LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
					LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$panel AS WOP ON WOL.[Type] = 'PANEL' AND WOP.panel_no = WOL.No_
					LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] AS CC ON WOL.[Type] = 'CHARGE' AND WOL.No_ = CC.Code
				WHERE CO.[Company No_] = @PARM_CLIENTID
					AND COALESCE(WOH.[Service End Date], WOH.[Service Start Date]) BETWEEN @PARM_START AND @PARM_STOP_2013
					AND WOH.service_type IN ('AUDIO','MMP','DATASVCS')
					AND dbo.uf_NAV_WO_RevenueStatus(WOH.No_) IN ('SERVICED','ACTUAL')
					AND WOL.[Billing Option] = 'BILLABLE'
					AND WOL.[Type] IN ('CHARGE', 'PANEL', 'TEST')
					AND (WOL.[No_ Completed] > 0 OR WOL.[No_ Serviced] > 0)
			) AS WOD
	) AS WOF
	GROUP BY WO_no
			, service_date
			, Comp_no
			, Company
			, Cust_no
			, Customer
			, parent_contact
--	HAVING (SUM(total_people) > 0)
	HAVING SUM(unit_days) > 0

	UNION ALL
	SELECT	WO_no
			, service_date
			, service_year
			, Comp_no
			, Company
			, Cust_no
			, Customer
			, parent_contact
			, parent_name
			, total_unitdays
			, total_OHSdays
			, base_charge
			, tests_total
			, people_total
			, tests_audio
			, tests_respclear
			, tests_PFT
			, COALESCE(tests_QNFT, 0) + COALESCE(tests_QLFT, 0) AS tests_fit
			, tests_vision
	FROM dbo.NAV_ProgramDetail
	WHERE (Comp_no = @PARM_CLIENTID)
		AND (service_date BETWEEN @PARM_START AND @PARM_STOP_2013)
) S
WHERE Cust_no IN 
		(
			SELECT No_ 
			FROM EXAM_PROD.dbo.[Examinetics$Contact] 
			WHERE [Facility No_] IN (@PARM_Division) 
				AND [Type] <> 1
		)
	OR @PARM_Division IS NULL


