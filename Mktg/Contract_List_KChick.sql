select	Contract_No
		, Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, Contract_Type
		, source
		, Contract_Status
		, Start_Date
		, End_Date
		, Renewal
		, Price_Increase
		, Cancellation_Clause
		, [Payment Terms Code]
		, Inactive
		--, WOL_No
		--, No_Completed
		, Price
		, Last_Test_Date
		, sum(coalesce([DAY- 4M / 1 OHS], 0))	as [DAY- 4M / 1 OHS]
		, sum(coalesce([DAY- 4M / 2 OHS], 0))	as [DAY- 4M / 2 OHS]
		, sum(coalesce([DAY- 4M / 3 OHS], 0))	as [DAY- 4M / 3 OHS]
		, sum(coalesce([DAY- 6M / 1 OHS], 0))	as [DAY- 6M / 1 OHS]
		, sum(coalesce([DAY- 8M / 1 OHS], 0))	as [DAY- 8M / 1 OHS]
		, sum(coalesce([DAY- 8M / 2 OHS], 0))	as [DAY- 8M / 2 OHS]
		, sum(coalesce([HDAY- 4M / 1 OHS], 0))	as [HDAY- 4M / 1 OHS]
		, sum(coalesce([HDAY- 4M / 2 OHS], 0))	as [HDAY- 4M / 2 OHS]
		, sum(coalesce([HDAY- 4M / 3 OHS], 0))	as [HDAY- 4M / 3 OHS]
		, sum(coalesce([HDAY- 6M / 1 OHS], 0))	as [HDAY- 6M / 1 OHS]
		, sum(coalesce([HDAY- 8M / 1 OHS], 0))	as [HDAY- 8M / 1 OHS]
		, sum(coalesce([QDAY-4M / 1 OHS], 0))	as [QDAY-4M / 1 OHS]
		, sum(coalesce([DAY- NUT], 0))			as [DAY- NUT]
		, sum(coalesce([TECH FEE], 0))			as [TECH FEE]
from
(
	select	con.Contract_No
			, cc.[Company No_] as Company_No
			, cc.[Company Name] as Company_Name
			, con.Customer_No
			, cus.Name	as Customer_Name
			, c.contract_type as Contract_Type
			, cus.source
			, c.contract_status as Contract_Status
			, c.start_date	as Start_Date
			, c.end_date	as End_Date
			, c.renewal		AS Renewal
			, c.price_increase	as Price_Increase
			, c.cancellation_clause	as Cancellation_Clause
			, CUS.Inactive
			, CUS.[Payment Terms Code]
			, woh1.WOL_No
			, woh1.No_Completed
			, coalesce(p.Price, 0) as Price
			, m.MAX_Service_End_Date as Last_Test_Date
--select distinct woh1.WOL_No
	from MIS_Reports.dbo.Tableau_DimContracts con
		inner join dbo.Examinetics$Customer cus 
				inner join dbo.Examinetics$Contact cc on cc.No_ = cus.No_
													and cc.Type = 2
			on cus.No_ = con.Customer_No collate Latin1_General_100_CI_AS
		inner join dbo.Examinetics$Contract c on c.contract_no = con.Contract_No collate Latin1_General_100_CI_AS
		left outer join
			(
				select [Customer No_] as Customer_No
						, max([Service End Date]) as MAX_Service_End_Date
				from dbo.[Examinetics$Work Order Header]
				where year([Service End Date]) <= 2020
				group by [Customer No_]
			) M ON M.Customer_No = con.Customer_No collate Latin1_General_100_CI_AS
		left outer join 
			(
				select	woh.[Customer No_] as Customer_No
						, wol.No_ as WOL_No
						, convert(int, sum(wol.[No_ Completed])) as No_Completed
				from dbo.[Examinetics$Work Order Header] woh 
					inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
					inner join dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
																	and wol.Type = 'charge'
																	and wol.No_ not in ('ENERGY', 'EQUIPMENT', 'DISCOUNT', 'DISCOUNT RC', 'MINIMUM', 'NOTE'
																						, 'CANCEL', 'CHARGE', 'OT RATE', 'OTHER', 'PLHCP', 'RESPIRATOR LOAN FEE'
																						, 'SHIPPING & HANDLING', 'TECH FEE FIT', 'DISCOUNT_RC', 'NURSE FEE'
																						, 'PHYSICIAN FEE', 'SETUP', 'WEEKEND UPCHARGE', 'XRAY MOBILE', 'DAY- MMP / 3 OHS')
				where s.WO_Status not in ('lost', 'cancelled')
					and year(s.Service_Date) = 2015
					and woh.service_type = 'audio'
				group by woh.[Customer No_]
						, wol.No_ 
			) woh1 on woh1.Customer_No = con.Customer_No collate Latin1_General_100_CI_AS
			
		left outer join 
			(
				select contract_no
						, product_no
						, convert(int, max(price)) as Price
				from dbo.Examinetics$Pricing
				where type = 'CHARGE'
				group by  contract_no
						, product_no
			) p on p.contract_no = con.Contract_No collate Latin1_General_100_CI_AS
				and p.product_no = woh1.WOL_No
		--where con.Customer_No = '255801'

) x
pivot (sum(x.No_Completed) for x.WOL_No in ([DAY- 4M / 1 OHS], [DAY- 4M / 2 OHS], [DAY- 4M / 3 OHS] ,[DAY- 6M / 1 OHS], [DAY- 8M / 1 OHS], [DAY- 8M / 2 OHS]
											, [HDAY- 4M / 1 OHS] ,[HDAY- 4M / 2 OHS], [HDAY- 4M / 3 OHS], [HDAY- 6M / 1 OHS], [HDAY- 8M / 1 OHS], [QDAY-4M / 1 OHS]
											, [DAY- NUT], [TECH FEE])) p
group by Contract_No
		, Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, Contract_Type
		, source
		, Contract_Status
		, Start_Date
		, End_Date
		, Renewal
		, Price_Increase
		, Cancellation_Clause
		, Inactive
		, [Payment Terms Code]
		--, WOL_No
		--, No_Completed
		, Price
		, Last_Test_Date

--group by con.Contract_No
--		, con.Customer_No
--having count(product_no) > 1

--select * from dbo.Examinetics$Pricing where type = 'CHARGE' AND product_no LIKE 'DAY- 4M%' and contract_no = '130067'
