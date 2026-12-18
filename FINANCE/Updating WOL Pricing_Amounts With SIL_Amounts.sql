select	wol.[Work Order No_] as WO_No
		, s.Service_Date
		, woh.date_booked
		, wol.Type
		, wol.no_
		, wol.Description
		, convert(int, wol.[No_ Completed]) as No_Completed
		, ctr.Contract_No
		, convert(dec(10,2), p.price) as Current_Contract_Price
		, convert(dec(10,2), p1.price) as Previous_Contract_Price
		, convert(dec(10,2), p1.price * wol.[No_ Completed]) as Previous_Contract_Amount
		, convert(dec(10,2), wol.Price) as WOL_Price
		, WOL_Amount
		, wol.[Invoice No_]
		, sil.product_no
		, sil.SIL_Amount

--begin transaction
--update wol
--set wol.Price = p1.price
--	, wol.Amount = SIL_Amount
--SELECT WOL.*
from dbo.[Examinetics$Work Order Line] wol
	inner join dbo.[Examinetics$Work Order Header] woh on woh.No_ = wol.[Work Order No_]
	inner join dbo.uv_WO_Status s on s.WO_No = wol.[Work Order No_]
	INNER JOIN 
		(
			SELECT [Work Order No_] AS WO_No
					, No_ AS WOL_No
					, Type AS WOL_Type
					, Description
					, [Invoice No_] AS Invoice_No
					, convert(dec(10,2), SUM(Amount)) AS WOL_Amount
			FROM dbo.[Examinetics$Work Order Line]
			WHERE [Billing Option] = 'BILLABLE'
			--AND [Work Order No_] = '605694'
			GROUP BY [Work Order No_]
					, No_
					, Type
					, Description
					, [Invoice No_]
		) W ON W.WO_No = WOL.[Work Order No_]
			AND W.WOL_Type = WOL.Type
			AND W.WOL_No = WOL.No_
			AND W.Description = WOL.Description
	inner join 
		(
			select	[Work Order No_] as WO_No
					, [Bill-to Customer No_] AS Customer_No
					, product_no AS Product_No
					, Description
					, [Document No_] AS Invoice_No
					, convert(dec(10,2), SUM(Amount)) AS SIL_Amount
			from dbo.[Examinetics$Sales Invoice Line]
			GROUP BY [Work Order No_]
					, [Bill-to Customer No_]
					, product_no
					, Description
					, [Document No_]
		) sil on sil.WO_No = wol.[Work Order No_]
			and sil.Customer_No = wol.[Customer No_]
			and sil.Product_No = wol.no_
			AND SIL.Description = WOL.Description
			and sil.Invoice_No = wol.[Invoice No_]
	inner join MIS_Reports.dbo.Tableau_DimContracts ctr on ctr.Customer_No = wol.[Customer No_] collate Latin1_General_100_CI_AS
			inner join dbo.Examinetics$Contract c on c.contract_no = ctr.Contract_No collate Latin1_General_100_CI_AS
					inner join dbo.Examinetics$Pricing p on p.contract_no = c.contract_no
														and p.product_no = wol.no_
			inner join dbo.Examinetics$Contract c1 on c1.contract_no = c.prior_contract_no
					inner join dbo.Examinetics$Pricing p1 on p1.contract_no = c1.contract_no
													and p1.product_no = wol.no_
	
where year(s.Service_Start_Date) = 2022
	and wol.[Billing Option] = 'BILLABLE'
	--and not (wol.Type = 'PANEL' and wol.No_ ='00200')
	--and not (wol.Type = 'TEST' and wol.No_ ='5033')
	--and WOL_Amount <> SIL_Amount
	--and convert(dec(10,2), p1.price * wol.[No_ Completed]) = sil.Amount
	--and woh.date_booked < '3/6/2022'
and wol.[Work Order No_] = '593333'

-- rollback
-- commit

--select * from dbo.[Examinetics$Sales Invoice Line]  where [Work Order No_] = '605694'