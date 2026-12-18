		DECLARE @PARM_Period_Start	VARCHAR(31)
		DECLARE @PARM_Period_Stop	VARCHAR(31)
		SET @PARM_Period_Start	= 'Period 1 2019' 
		SET @PARM_Period_Stop	= (SELECT TOP 1 AccountingPeriodName FROM MIS_Reports.dbo.Tableau_DimDate ORDER BY FullDate DESC)
		--SELECT @PARM_Period_Start, @PARM_Period_Stop

		DECLARE @PARM_START	DATETIME
		DECLARE @PARM_STOP	DATETIME
		SET @PARM_START	= (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate	WHERE AccountingPeriodName = @PARM_Period_Start)
		SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate	WHERE AccountingPeriodName = @PARM_Period_Stop)

		SELECT	WOH.No_ AS WO_No
				, WOH.[New Customer] AS New_Customer
				, D.AccountingPeriodYear AS Yr
				, D.AccountingPeriodNumber	AS Period
				, D.WeekOf AS Weekof
				, WOH.[Creation Date] AS Created_Date
				, S.Service_Date
				, WOH.service_type AS Service_Type
				, S.WO_Status
				, REPLACE(WOH.[Account Administrator], 'TPA\', '') AS CSC
				, WOH.Source
				, RM.name AS Region_Name
				, WOH.region_no AS Region_No
				, RM.type AS Region_Type
				, C.[Company No_] AS Comp_No
				, C.[Company Name] AS Company
				, WOH.[Customer No_] AS Cust_No
				, WOH.[Customer Name] AS Customer
				, WOH.[Service City] AS City
				, WOH.[Service State] AS State
				, WOH.[Service Post Code] AS Zip
				, CASE	WHEN WOH.service_type = 'AUDIO'
						THEN CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'), 2))
						ELSE CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 2)) END AS RPR_revenue
				, RSE.RSE_Unit_Days
				, RSE.RSE_OHS_Days
				, WOL.WOL_Unit_Days
				, WOL.WOL_OHS_Days
				, WOL.WOL_OHS_HDays
				, WOL.WOL_Tech_Days
				, WOL.Tech_Service_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S 
					INNER JOIN dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
				ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
			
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
				) RSE ON RSE.WO_No = WOH.No_

			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(Unit_Days)))	AS WOL_Unit_Days
							, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(OHS_Days)))	AS WOL_OHS_Days
							, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(OHS_HDays)))	AS WOL_OHS_HDays
							, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(Tech_Days)))	AS WOL_Tech_Days
							, CONVERT(VARCHAR(20), SUM(DISTINCT Tech_Service_Days))		AS Tech_Service_Days
					FROM
					(
						SELECT	WO_No
								, CASE	WHEN CHARINDEX('DAY', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END AS Unit_Days
								, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS OHS_HDays
								, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS OHS_Days
								, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS Tech_Days
								, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR WOL_Item = 'TECH FEE' THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, WOL.No_ AS WOL_Item
									, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
												CASE WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
													 ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] ELSE WOL.[No_ Completed] END END END
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
									, CHARGE.OHS_day AS Charge_OHS_day
									, CHARGE.days	AS Charge_Unit_day
									, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Tech_Service_Days
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
							WHERE WOL.Type = 'CHARGE'
						) T
					) B	
					GROUP BY B.WO_No
				) WOL ON WOL.WO_No = WOH.No_

			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type NOT IN ('DATASVCS', 'NESS', 'OTHER', 'PROSVCS', 'SAFETY')
			AND CUS.[Credit Limit (LCY)] = 0
			AND C.[Company No_] NOT IN ('100000', '100001', '100010', '100012', '100030')
			AND WOH.No_ <> 'NON-WO TIME'
