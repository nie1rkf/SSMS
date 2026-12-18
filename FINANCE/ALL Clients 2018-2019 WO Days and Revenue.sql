			SELECT Company_No
					, Company_Name
					, SUM(COALESCE([2018], 0)) AS [2018]
					, SUM(COALESCE([2019], 0)) AS [2019]
			FROM
			(
				SELECT	Company_No
						, Company_Name
						, YR
						, CONVERT(DEC(10,2), ROUND(SUM(B.RPR_Revenue), 2)) AS RPR_Revenue
						, CONVERT(DEC(10,1), SUM(B.WOL_Unit_Days))	AS WOL_Unit_Days
				FROM
				(
					SELECT	Company_No
							, Company_Name
							, YR
							, WO_No
							, CASE	WHEN WOL_Billing_Option = 'BILLABLE' 
									THEN WOL_BestLineItemTotal * WOL_Price ELSE 0 END AS RPR_Revenue
							, CASE	WHEN WOL_Type = 'CHARGE' AND (WOL_Item LIKE 'DAY-%' OR WOL_Item LIKE 'HDAY-%' OR WOL_Item = 'XRAY MOBILE') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
					FROM
					(
						SELECT	C.[Company No_] AS Company_No
								, C.[Company Name] AS Company_Name
								, YEAR(S.Service_Date) AS YR
								, WOH.No_ AS WO_No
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
								, WOL.Price AS WOL_Price
								, WOL.[Billing Option]	AS WOL_Billing_Option
								, CASE WHEN WOL.[Invoice No_] <> '' THEN 1 ELSE 0 END AS WOL_Invoice
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE YEAR(S.Service_Date) BETWEEN 2018 AND 2019
							AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
							AND C.[Company No_] NOT IN ('100000', '100001', '100010')
					) T
				) B	
				GROUP BY B.Company_No
						, B.Company_Name
						, B.YR
			) X
				PIVOT(SUM(WOL_Unit_Days) FOR YR IN ([2018], [2019])) P
			GROUP BY Company_No
					, Company_Name
		ORDER BY Company_No