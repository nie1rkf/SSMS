SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.No_				AS WO_No
		, S.WO_Status
		, S.Service_Date
		, WOH.[Account Administrator] AS CSC
		, WOH.service_type
		, WOL.No_				AS Charge 
		, CONVERT(INT, WOL.[No_ Scheduled])	AS No_Scheduled
		, COALESCE(CONVERT(INT, CONVERT(INT, WOL.Price)), 0)	AS Price
		, CTR.contract_no		AS Contract_No
		, CTR.contract_type		AS Contract_Type
		, CTR.end_date			AS Expiration_Date
		, COALESCE(CONVERT(INT, P.price), 0) AS Contract_Price
		, CASE WHEN COALESCE(CONVERT(INT, WOL.Price), 0) <> COALESCE(CONVERT(INT, P.price), 0) 
				OR WOL.No_ IS NULL THEN '***' END AS Error
--update wol
--set WOL.Price = P.price
--	, wol.Amount = p.price * WOL.[No_ Scheduled]

FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'CHARGE'
													AND WOL.No_ = 'SAFETY SANI FUEL'
	INNER JOIN MIS_Reports.dbo.Tableau_DimContracts D
			INNER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = D.Contract_No COLLATE Latin1_General_100_CI_AS
		ON D.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = D.Contract_No collate Latin1_General_100_CI_AS
											AND P.product_no = 'SAFETY SANI FUEL'
WHERE YEAR(S.Service_Date) = 2022
	--AND WOH.[New Customer] = 'EXISTING'
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
	AND WOH.[Customer No_] NOT IN ('100000', '100001')
	--and CASE WHEN COALESCE(CONVERT(INT, WOL.Price), 0) <> COALESCE(CONVERT(INT, P.price), 0) /* OR WOL.No_ IS NULL*/ THEN '***' END is not null
	and WOL.No_ IS NULL
	--and COALESCE(CONVERT(INT, P.price), 0) > 0
	and ctr.contract_no <> 'DEFAULT'
ORDER BY S.Service_Date

--select * from dbo.Examinetics$Contract where contract_no = '133430'
--select * from dbo.Examinetics$Contract where customer_no = '112614'

--select * from dbo.Examinetics$Pricing where contract_no = '146046'