--SELECT CASE WHEN WOH.sser = 1 AND (SELECT DISTINCT 1 FROM dbo.[Examinetics$Work Order Comment] WHERE [Document No_] = WOH.No_ AND inactive = 0 AND code IN ('SSER')) = 1 THEN 'X' END AS SS
--		, *
SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.No_				AS WO_No
		, S.Service_Start_Date	AS Service_Start_Date
		, S.Service_End_Date	AS Service_End_Date
		, WOL1.WOL_OHS_Days		AS WOL_OHS_Days
		, CASE	WHEN WOH.service_type IN ('AUDIO', 'COTTON DUST')
				THEN CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'), 2))
				ELSE CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 2)) END AS RPR_Revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	-- WOL_OHS_Days & WOL_Unit_Days
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
						, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, S.WO_Status
							, WOL.Type AS WOL_Type
							, WOL.No_ AS WOL_Item
							, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
												CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
													ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
															CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																ELSE WOL.[No_ Completed] END END END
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
					WHERE WOL.Type = 'CHARGE'
						AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
				) T
			) B	
			GROUP BY B.WO_No
		) WOL1 ON WOL1.WO_No = WOH.No_

WHERE YEAR(S.Service_Date) = 2019
	AND CASE WHEN WOH.sser = 1 AND (SELECT DISTINCT 1 FROM dbo.[Examinetics$Work Order Comment] WHERE [Document No_] = WOH.No_ AND inactive = 0 AND code IN ('SSER')) = 1 THEN 'X' END = 'X'
	AND WOH.service_type = 'AUDIO'
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
ORDER BY C.[Company Name]
		, WOH.[Customer Name]