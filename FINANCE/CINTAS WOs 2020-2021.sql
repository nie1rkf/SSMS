SELECT	WOH.[Customer No_]		AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.[Service Address]	AS Service_Address
		, WOH.[Service City]	AS Service_City
		, WOH.[Service State]	AS Service_State
		, WOH.[Service Post Code] AS Service_Zip
		, WOH.No_				AS WO_No
		, WOH.[Service Start Date]	AS Service_Date
		, S.WO_Status
		, WOL.No_
		, WOL1.WOL_OHS_Days
from dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = woh.No_
													AND WOL.Type = 'CHARGE'
													AND CHARINDEX('DAY-', WOL.No_) > 0
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
			FROM
			(
				SELECT	WO_No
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
				) T
			) B	
			GROUP BY B.WO_No
		) WOL1 ON WOL1.WO_No = WOH.No_
where WOH.Source = 'CINTAS'
	AND YEAR(S.Service_Date) IN (2020, 2021)
	AND (S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') 
		OR (S.WO_Status IN ('BOOKED', 'SCHEDULED', 'COMMUNICATED') AND S.Service_Date >= '11/23/2020'))
	AND WOH.service_type = 'AUDIO'



--CINTAS Booked P12		