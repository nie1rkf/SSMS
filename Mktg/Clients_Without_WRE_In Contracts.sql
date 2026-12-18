select DISTINCT	woh.[Customer No_]												
		, woh.[Customer Name]											
		--, woh.No_ as WO_No											
		--, s.WO_Status											
		--, s.Service_Date
		, CTR.Contract_No
		--, P.product_no
		--, wol.Type as WOL_Type											
		--, WOL.No_ as WOL_No											
		--, wol.Description											
		--, wol.[No_ Scheduled]											
		--, wol.[No_ Serviced]											
		--, wol.invoice_ready											
		--, wol.[No_ Completed]											
		--, wol.Price											
		--, wol.Amount											
from dbo.[Examinetics$Work Order Header] woh													
	--inner join dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_												
	--												and wol.Type = 'panel'
	--												and wol.No_ in ('10847', '10848', '10849')
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]												
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR
			LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
													AND P.product_no = '5070'
		ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
where year(s.Service_Date) = 2022												
	and s.WO_Status not in ('LOST', 'cancelled')
	AND WOH.service_type = 'AUDIO'
	AND C.[Company No_] <> '100000'
	AND P.product_no IS NULL
--order by s.Service_Date, woh.[Customer Name], wol.No_													
--SELECT * FROM dbo.Examinetics$test WHERE test_no = '5070'