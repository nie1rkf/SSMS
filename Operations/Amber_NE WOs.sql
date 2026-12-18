select	woh.No_ AS WO_No
		, woH.[Account Administrator] AS CSC
		, WOH.[Customer No_] AS Customer_No
		, WOH.[Customer Name] AS Customer_Name
		, WOH.[Service Start Date]
		, S.WO_Status
		, WOH.[Service Address]
		, WOH.[Service City]
		, WOH.[Service State]
		, WOH.[Service Post Code]
		, WOL.WOL_Unit_Days
		, WOL.WOL_OHS_Days
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.uv_WO_Status s on s.wo_no = woh.No_
				-- WOL_OHS_Days & WOL_Unit_Days
			inner JOIN
				(
					SELECT	WO_No
							, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
							, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
					FROM
					(
						SELECT	WO_No
								, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE 'DAY-%' OR WOL_Item LIKE 'HDAY-%' OR WOL_Item = 'XRAY MOBILE') 
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
								, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE 'DAY-%' OR WOL_Item LIKE 'HDAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE')) 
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
							WHERE WOL.Type = 'CHARGE'
						) T
					) B	
					GROUP BY B.WO_No
				) WOL ON WOL.WO_No = WOH.No_
where year(s.Service_Date) = 2020
	and woh.service_type = 'audio'
	and woh.[Service State] = 'ne'
	and s.WO_Status not in ('lost', 'cancelled')
	--and woh.[Account Administrator] = 'TEAM EAST'
ORDER BY s.Service_Date
