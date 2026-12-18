SELECT	WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, STUFF((SELECT DISTINCT CHAR(10) + No_
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE [Work Order No_] = WOH.No_
						AND Type = 2
						AND Purpose = 'SHIFT'
					FOR XML PATH('')),1,1,'') AS Unit
		, STUFF((SELECT DISTINCT CHAR(10) + Description
					FROM dbo.[Examinetics$Resource Schedule Entry]
					WHERE [Work Order No_] = WOH.No_
						AND Type = 1
						AND Purpose = 'SHIFT'
					FOR XML PATH('')),1,1,'') AS Tech
		, C.[Company Name] as Company_Name
		, WOH.[Customer No_] as Customer_No
		, WOH.[Customer Name] as Customer_Name
		, WOH.[Service City]	AS City
		, WOH.[Service State]	AS State
		, WOH.[Service Start Date]
		, WOH.[Service End Date]
		, WOH.service_type AS Service_Type
		, S.WO_Status
		, OHS.Shifts_Assigned
		, OHS.ResourcesPerShift
		, WOL.WOL_OHS_Days AS OHS_DAYS
		, OHS.DurationHrs AS OHS_Hours
		, CASE WHEN WOH.sser = 1 THEN 'Yes' ELSE 'No' END AS SSER_CheckBox
		, W.Type AS WO_Line_Type
		, W.[Line No_] AS WO_Line_No
		, W.Description AS WO_Line_Desc
		, W.flowrate	AS FlowRate
		, CONVERT(INT, W.[No_ Scheduled])	AS Qty_Scheduled
		, CONVERT(INT, W.[No_ Serviced])	AS  Qty_Serviced
		, CONVERT(INT, REV.Total_Revenue)	AS Total_Revenue
from dbo.[Examinetics$Work Order Header] woh
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] W ON W.[Work Order No_] = WOH.No_
												AND W.Type = 'PANEL'
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, SUM(DurationHrs) AS DurationHrs
					, SUM(Shifts_Assigned) AS Shifts_Assigned
					, MAX(ResourcesPerShift) AS ResourcesPerShift
			FROM
			(
				SELECT [Work Order No_] AS WO_No
						, Date
						, [Start Time] AS Start_Time
						, [Stop Time] AS Stop_Time
						, CONVERT(DEC(10,2), (DATEDIFF(MINUTE, Date + [Start Time]
										, CASE WHEN [Stop Time] < [Start Time] THEN DATEADD(DAY, 1, Date) ELSE Date END + [Stop Time])) * 1.0 / 60, 2) AS DurationHrs
						, COUNT(Date) AS Shifts_Assigned
						, COUNT(DISTINCT No_) AS ResourcesPerShift
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 1
					AND Purpose = 'SHIFT'
				GROUP BY [Work Order No_]
						, Date
						, [Start Time]
						, [Stop Time]
			) T
			GROUP BY WO_No
		) OHS ON OHS.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.uv_WO_Revenue REV ON REV.WO_No = WOH.No_
	-- WOL_OHS_Days & WOL_Unit_Days
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))		AS WOL_Unit_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))			AS WOL_OHS_Days
					, CONVERT(DEC(10,1), SUM(WOL_Salux_Devices))	AS WOL_Salux_Devices
			FROM
			(
				SELECT	WO_No
						, CASE	WHEN ((WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') AND CHARINDEX('NUT', WOL_Item) = 0)
								THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END AS WOL_Unit_Days
						, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR CHARINDEX('TECH FEE', WOL_Item) > 0 OR WOL_Item LIKE 'COVID TECH%') 
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
						, CASE WHEN WOL_Item LIKE 'SALUX RENTAL TIER%' THEN WOL_BestLineItemTotal ELSE 0 END AS WOL_Salux_Devices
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
							, CHARGE.days	AS Charge_Unit_day
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE S.WO_Status <> 'LOST'
						AND WOL.Type = 'CHARGE'
						AND (WOL.No_ LIKE '%DAY-%' OR WOL.No_ = 'XRAY MOBILE' OR CHARINDEX('TECH FEE', WOL.No_) > 0 OR WOL.No_ LIKE 'COVID%' OR WOL.No_ LIKE 'SALUX%')
				) T
			) B	
			GROUP BY B.WO_No
		) WOL ON WOL.WO_No = WOH.No_
		
where YEAR(WOH.[Service Start Date]) = 2025
	and woh.service_type in ('AUDIO', 'AUDIO NT', 'SSO')
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	--AND WOH.No_ = '307721'
	AND WOH.No_ <> '324647'
ORDER BY WOH.[Service Start Date]


