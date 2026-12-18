	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.[Account Administrator]	AS CSC
			, WOH.No_				AS WO_No
			, CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 and woh.Cancelled = 0 and woh.Lost = 0 THEN 'REPORTED' ELSE S.WO_Status END as WO_Status
			, D.AccountingPeriodNumber AS Period_No
			, D.AccountingPeriodName AS Period
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, STUFF((	SELECT DISTINCT CHAR(10) + LEFT(CONVERT(VARCHAR(10), Date, 101), 5) + ' ' + CONVERT(VARCHAR(5), [Start Time], 114) + '-' + CONVERT(VARCHAR(5), [Stop Time], 114)
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
						WHERE [Work Order No_] = WOH.No_
							AND Type = 1
							AND Purpose = 'SHIFT'
							AND No_ <> ''
						ORDER BY CHAR(10) + LEFT(CONVERT(VARCHAR(10), Date, 101), 5) + ' ' + CONVERT(VARCHAR(5), [Start Time], 114) + '-' + CONVERT(VARCHAR(5), [Stop Time], 114)
						FOR XML PATH('')),1,1,'') AS Test_Date_Times

			, STUFF((	SELECT DISTINCT CHAR(10) + LEFT(CONVERT(VARCHAR(10), Date, 101), 5) + ' ' + CONVERT(VARCHAR(5), COALESCE(MIS_Reports.dbo.uf_NAV_TimeDecimal(break_time), 0), 114)
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
						WHERE [Work Order No_] = WOH.No_
							AND Type = 1
							AND Purpose = 'SHIFT'
							AND No_ <> ''
						ORDER BY CHAR(10) + LEFT(CONVERT(VARCHAR(10), Date, 101), 5) + ' ' + CONVERT(VARCHAR(5), COALESCE(MIS_Reports.dbo.uf_NAV_TimeDecimal(break_time), 0), 114)
						FOR XML PATH('')),1,1,'') AS Break_Hrs

			, CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
						CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
							ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
									CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
										ELSE WOL.[No_ Completed] END END END
					, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
							WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
							WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
							WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
							WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS OT_Charge_Count
			, CONVERT(INT, WOL.Price)	AS OT_Contract_Price
			, CONVERT(INT, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
						CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
							ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
									CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
										ELSE WOL.[No_ Completed] END END END
					, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
							WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
							WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
							WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
							WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) * WOL.Price) AS Total_Billed

	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
	WHERE year(s.Service_Date) = 2022
		AND CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 and woh.Cancelled = 0 and woh.Lost = 0 THEN 'REPORTED' ELSE S.WO_Status END NOT IN ('CANCELLED', 'LOST', 'OPEN')
		AND WOL.Type = 'CHARGE'
		AND WOL.No_	 = 'OT Rate'
		--AND WOH.No_ = '613495'

