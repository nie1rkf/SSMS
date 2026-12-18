
DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_STATUS	VARCHAR(20)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_CSC		= 'ALYSIA.MOORE'
SET @PARM_STATUS	= 'BOOKED'
SET @PARM_START		= '5/24/2020'
SET @PARM_STOP		= '6/27/2020'

SELECT	X.*
		, WOL.WOL_Unit_Days
		, WOL.WOL_OHS_Days
		, RSE.RSE_OHS_Days
		, RSE.RSE_UNIT_Days
FROM
(
	SELECT	WOH.[Account Administrator]	AS CSC
			, C.[Company No_]			AS Company_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Service Address]		AS Customer_Address
			, WOH.[Service City]		AS Customer_City
			, WOH.[Service State]		AS Customer_State
			, WOH.[Service Post Code]	AS Customer_Zip
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, WOH.No_					AS WO_No
			, CASE	WHEN WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN 'OPEN'
					WHEN WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED') THEN 'BOOKED'
					ELSE WO_Status END AS WO_Status
			, WOH.service_type			AS Service_Type
			, REG.name					AS Region_Name
			, WOH.Source				AS WOH_Source
			-- Add Previous WO_No
			, (	SELECT MAX([Service End Date]) 
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
				WHERE WOH1.[Customer No_] = WOH.[Customer No_]
					AND WOH1.[Service Start Date] < WOH.[Service Start Date]
					AND WOH1.variance <> 'MAKEUP'
					AND WOH1.service_type IN ('AUDIO', 'MMP', 'XRAY', 'COTTON DUST')
					AND S1.WO_Status = 'CLOSED') AS Previous_Service_Date
			, WOH_CON.[Name]			AS SiteContact
			, WOH_CON.[Phone No_]		AS SiteContact_Phone
			, WOH_CON.[E-Mail]			AS SiteContact_Email
			--, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_))				AS WOL_Unit_Days
			--, CONVERT(DEC(10,1), COALESCE(MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT'), 0))	AS RSE_Unit_Days
			--, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_))		AS WOL_OHS_Days
			--, CONVERT(DEC(10,1), COALESCE(MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'OHS'), 0))	AS RSE_OHS_Days
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))			AS RPR_revenue
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] WOH_CUST 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact WOH_CON ON WOH_CON.No_ = WOH_CUST.[Site Contact No_]
			ON WOH_CUST.No_ = WOH.[Customer No_]
	WHERE WOH.[Account Administrator] IN (@PARM_CSC)
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'COTTON DUST')
) X
	-- RSE_OHS_Days & RSE_UNIT_Days
	LEFT OUTER JOIN
		(
			SELECT 	WO_No
					, CONVERT(DEC(10,1), SUM(RSE_OHS_Days))		AS RSE_OHS_Days
					, CONVERT(DEC(10,1), SUM(RSE_UNIT_Days))	AS RSE_UNIT_Days
			FROM
			(
				SELECT	WO_No
						, CASE WHEN RSE_Type = 1 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_OHS_Days
						, CASE WHEN RSE_Type = 2 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_UNIT_Days
				FROM
				(
					SELECT	RSE.[Work Order No_] AS WO_No
							, RSE.Type AS RSE_Type
							, RSE.No_ AS RSE_No
							, NULLIF(RSE.Date, '1/1/1753') AS Shift_Day
							, CC.HDAY_Hrs AS Contract_Day
							, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Shift_Duration
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	ON WOH.No_ = RSE.[Work Order No_]
																				AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'COTTON DUST')
						INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
					WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
						AND RSE.Purpose = 'SHIFT'
						AND RSE.No_ <> ''
					GROUP BY RSE.[Work Order No_]
						, RSE.Type
						, RSE.No_
						, RSE.Date
						, CC.HDAY_Hrs
				) A
				GROUP BY WO_No
						, RSE_Type
			) B
			GROUP BY B.WO_No
		) RSE ON RSE.WO_No = X.WO_No

	-- WOL_OHS_Days & WOL_Unit_Days
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
						, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, S.WO_Status
							, WOL.Type AS WOL_Type
							, WOL.No_ AS WOL_Item
							, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
												ELSE WOL.[No_ Completed] END 
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
							, CHARGE.OHS_day AS Charge_OHS_day
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
						AND  WOL.Type = 'CHARGE'
				) T
			) B	
			GROUP BY B.WO_No
		) WOL ON WOL.WO_No = X.WO_No
WHERE X.WO_Status IN (@PARM_STATUS)
ORDER BY X.Service_Start_Date