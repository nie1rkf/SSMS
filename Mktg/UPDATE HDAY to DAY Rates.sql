
--select MIS_Reports.dbo.uf_NAV_Contract_ForDate('260011', '5/7/2022')
--select * from dbo.Examinetics$Contact where No_ = '240812'


update w
set No_ = x.DayCharge
	, Price = x.DayPrice
	, Amount = x.DayPrice * x.WOL_BestLineItemTotal
--select x.*
from dbo.[Examinetics$Work Order Line] w
inner join
(
	select	wol.[Work Order No_] as WO_No, wol.[Customer No_], woh.[Service Start Date], wol.Type, wol.No_ as wol_no
			, MIS_Reports.dbo.uf_NAV_Contract_ForDate(wol.[Customer No_], woh.[Service Start Date]) as contract_no
			, CTR1.contract_type
			, (SELECT start_date FROM dbo.Examinetics$Contract WHERE contract_no COLLATE Latin1_General_100_CI_AS = CTR.Contract_No) as start_date
			, (SELECT end_date FROM dbo.Examinetics$Contract WHERE contract_no COLLATE Latin1_General_100_CI_AS = CTR.Contract_No) as end_date

			, wol.Price, wol.[No_ Scheduled]
			, (SELECT product_no FROM dbo.Examinetics$Pricing WHERE contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS AND product_no = 'DAY- 4M / 1 OHS') AS DayCharge
			, (SELECT price FROM dbo.Examinetics$Pricing WHERE contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS AND product_no = 'DAY- 4M / 1 OHS') AS DayPrice
			, b.WOL_BestLineItemTotal
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order Line] wol ON wol.[Work Order No_] = woh.No_
													and wol.no_ = 'HDAY- 4M / 1 OHS'
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts2022 CTR 
				INNER JOIN dbo.Examinetics$Contract CTR1 ON CTR1.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		left outer join dbo.Examinetics$Pricing p on p.contract_no = CTR.Contract_No collate Latin1_General_100_CI_AS
													and p.product_no = wol.no_
		inner join
			(
				SELECT	WOH.No_ AS WO_No
						, wol.Type as WOL_Type
						, wol.No_ as WOL_No
						, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
														CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] ELSE WOL.[No_ Completed] END END END
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
			) b on b.WO_No = wol.[Work Order No_]
				and b.WOL_No = wol.no_
				and b.WOL_Type = wol.Type
	where year(s.Service_Date) = 2022

) x on x.WO_No = w.[Work Order No_]
where w.no_ = x.wol_no
and [Service Start Date] between start_date and end_date
and x.DayCharge is not null
and x.DayPrice > 0


