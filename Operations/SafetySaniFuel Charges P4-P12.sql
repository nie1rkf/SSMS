SELECT	D.AccountingPeriodName	AS Period_Name
		, C.[Company No_]		AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.No_				AS WO_No
		, S.WO_Status			AS WO_Status
		, NULLIF(WOH.date_booked, '17530101') AS Date_Booked
		, OHS.WOL_OHS_Days		AS OHS_Days
		, WOL.Description		AS Description
		, K.contract_type		AS Contract_Type
		, CONVERT(INT, L.Qty)	AS Qty
		, CONVERT(INT, P.price)	AS Contract_Price
		, CONVERT(INT, WOL.Price) AS WOL_Price
		, CONVERT(INT, P.price * L.Qty)		AS Contract_Revenue
		, CONVERT(INT, WOL.Price * L.Qty)	AS WO_Revenue
		, CONVERT(INT, (WOL.price * L.Qty) - (P.price * L.Qty)) AS WO_vs_Contract_Revenue
		, CASE WHEN (P.price * L.Qty) <> (WOL.price * L.Qty) THEN '***' END AS Price_Diff
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Contract K 
			INNER JOIN dbo.Examinetics$Pricing P ON P.contract_no = K.contract_no
										AND P.product_no = 'SAFETY SANI FUEL'
		ON K.contract_no = WOH.contract_no
	INNER JOIN dbo.uv_WO_Status s on s.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL on WOL.[Work Order No_] = WOH.No_
											AND WOL.Type = 'CHARGE'
											AND WOL.no_ = 'SAFETY SANI FUEL'
	INNER JOIN dbo.uv_WOL_OHS_Unit_Days OHS ON OHS.WO_No = WOH.No_
	INNER JOIN
	(
		SELECT	WOH.No_ AS WO_No
				, WOL.[Line No_] AS Line_No
				, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
								CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
									ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
											CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
												ELSE WOL.[No_ Completed] END END END
							, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
									WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
									WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
									WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
									WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS Qty
		FROM dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.[Billing Option] = 'BILLABLE'
													AND WOL.Type = 'CHARGE'
													AND WOL.no_ = 'SAFETY SANI FUEL'
	) L ON L.WO_No = WOL.[Work Order No_]
		AND L.Line_No = WOL.[Line No_]
WHERE 1=1
	AND WOH.[Service Start Date] BETWEEN '4/5/2026' AND '1/2/2027'
	AND S.WO_Status not in ('CANCELLED', 'LOST')
ORDER BY WOH.[Service Start Date]

--	SELECT * FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = 'Period 12 2026'