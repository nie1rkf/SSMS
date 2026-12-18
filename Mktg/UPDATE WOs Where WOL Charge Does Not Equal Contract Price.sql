
SELECT	X.WO_No
		, X.Customer_No
		, X.Customer_Name
		, X.Contract_No
		, x.Service_Date
		, X.Service_Date
		, X.WO_Status
		, X.WOL_Type
		, X.WOL_No
		, X.WOL_Description
		, X.Billing_Option
		, X.WOL_BestLineItemTotal									
		, X.WOL_Charge_Pricing
		, X.Contract_Pricing
		, X.WOL_Charge_Amount
		, X.Contract_Charge_Amount
		--, X.Contract_Charge_Amount -  X.WOL_Charge_Amount

--SELECT distinct	X.Contract_No
--UPDATE WOL1
--SET WOL1.Price = X.Contract_Pricing
--	, WOL1.Amount = X.Contract_Charge_Amount
FROM dbo.[Examinetics$Work Order Line] WOL1
	INNER JOIN
		(
			SELECT	T.WO_No
					, T.Customer_No
					, T.Customer_Name
					, T.Contract_No
					, T.Service_Date
					, T.WO_Status
					, T.WOL_Type
					, T.WOL_No
					, T.WOL_Description
					, T.Billing_Option
					, T.WOL_BestLineItemTotal									
					, T.WOL_Charge_Pricing
					, CONVERT(DEC(10,2), CASE	WHEN T.Contract_Minimum_Pricing > T.WOL_BestLineItemTotal * T.Contract_Pricing AND T.WOL_BestLineItemTotal <> 0 
												THEN T.Contract_Minimum_Pricing / T.WOL_BestLineItemTotal ELSE T.Contract_Pricing END) AS Contract_Pricing
					, T.WOL_Charge_Amount
					, CONVERT(DEC(10,1), CASE	WHEN T.Contract_Minimum_Pricing > T.WOL_BestLineItemTotal * T.Contract_Pricing AND T.WOL_BestLineItemTotal <> 0 
												THEN T.Contract_Minimum_Pricing / T.WOL_BestLineItemTotal ELSE T.Contract_Pricing END * T.WOL_BestLineItemTotal) AS Contract_Charge_Amount
			FROM
			(
				SELECT	WOH.No_		AS WO_No
						, WOH.[Customer No_] AS Customer_No
						, WOH.[Customer Name] AS Customer_Name
						, S.Service_Date
						, WOH.Contract_No
						, S.WO_Status
						, WOL.Type	AS WOL_Type
						, WOL.No_	AS WOL_No
						, WOL.Description AS WOL_Description
						, WOL.[Billing Option] AS Billing_Option
						, CONVERT(DEC(10,1), COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
														CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																	CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																		ELSE WOL.[No_ Completed] END END END
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS WOL_BestLineItemTotal									
						, CONVERT(DEC(10,2), WOL.Price)		AS WOL_Charge_Pricing
						, CONVERT(DEC(10,2), WOL.Amount)	AS WOL_Charge_Amount
						, CONVERT(DEC(10,2), P.price)		AS Contract_Pricing
						, CONVERT(DEC(10,2), P.minimum)		AS Contract_Minimum_Pricing
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					--INNER JOIN MIS_Reports.dbo.Tableau_YOY_Contracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND WOL.No_ NOT IN ('NOTE', 'DISCOUNT', 'CANCEL', 'OTHER', 'MINIMUM', 'MLP')
																--AND WOL.[Billing Option] = 'BILLABLE'
					LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = WOH.Contract_No COLLATE Latin1_General_100_CI_AS
													AND P.type = WOL.Type
													AND P.product_no = WOL.No_
				WHERE WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'AUDIO NT', 'ON DEMAND', 'SSO')
					AND S.Service_Date >= '1/1/2026'
					--AND WOH.date_booked >= '1/1/2023'
					AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
					AND P.contract_no IS NOT NULL
			) T 
	) X ON X.WO_No = WOL1.[Work Order No_]
		AND X.WOL_Type = WOL1.Type
		AND X.WOL_No = WOL1.No_
WHERE X.WOL_Charge_Pricing <> X.Contract_Pricing
	--AND X.WOL_Charge_Pricing < X.Contract_Pricing

--select * from dbo.Examinetics$Contract where contract_no= '175474'

/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Customer_No		VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, Service_Date	DATETIME
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_] AS Customer_No
			, MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], S.Service_Date) AS Contract_No
			, S.Service_Date
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE WOH.service_type IN ('AUDIO') --, 'MMP', 'XRAY')
		AND YEAR(S.Service_Date) = 2022
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		and S.WO_Status NOT IN ('open')
		and S.Service_Date < '3/6/2022'
		--AND MONTH(S.Service_Date) = 1
				

--SELECT * FROM #TBL_TEMP WHERE Customer_No = '282696'

SELECT	X.WO_No
		, X.Customer_No
		, X.Customer_Name
		, X.Contract_No
		, x.Service_Date
		, X.WO_Status
		, X.WOL_Type
		, X.WOL_No
		, X.WOL_Description
		, X.Billing_Option
		, X.WOL_BestLineItemTotal									
		, X.WOL_Charge_Pricing
		, X.Contract_Pricing
		, X.WOL_Charge_Amount
		, X.Contract_Charge_Amount
			, X.Invoice_No
			, X.Posting_Date
			, X.SIH_Description
			, X.SIH_Price
--UPDATE WOL1
--SET WOL1.Price = X.Contract_Pricing
--	, WOL1.Amount = X.Contract_Charge_Amount
SELECT DISTINCT WOL1.[Work Order No_]
		, X.WOL_Description
		, X.Invoice_No
		, X.WOL_Charge_Pricing 
		, X.SIH_Price
FROM dbo.[Examinetics$Work Order Line] WOL1
	INNER JOIN
		(
			SELECT	T.WO_No
					, T.Customer_No
					, T.Customer_Name
					, T.Contract_No
					, T.Service_Date
					, T.WO_Status
					, T.WOL_Type
					, T.WOL_No
					, T.WOL_Description
					, T.Billing_Option
					, T.WOL_BestLineItemTotal									
					, T.WOL_Charge_Pricing
					, CONVERT(DEC(10,2), CASE	WHEN T.Contract_Minimum_Pricing > T.WOL_BestLineItemTotal * T.Contract_Pricing AND T.WOL_BestLineItemTotal <> 0 
												THEN T.Contract_Minimum_Pricing / T.WOL_BestLineItemTotal ELSE T.Contract_Pricing END) AS Contract_Pricing
					, T.WOL_Charge_Amount
					, CONVERT(DEC(10,1), CASE	WHEN T.Contract_Minimum_Pricing > T.WOL_BestLineItemTotal * T.Contract_Pricing AND T.WOL_BestLineItemTotal <> 0 
												THEN T.Contract_Minimum_Pricing / T.WOL_BestLineItemTotal ELSE T.Contract_Pricing END * T.WOL_BestLineItemTotal) AS Contract_Charge_Amount
			, T.Invoice_No
			, T.Posting_Date
			, T.SIH_Description
			, T.SIH_Price
			FROM
			(
				SELECT	WOH.No_		AS WO_No
						, WOH.[Customer No_] AS Customer_No
						, WOH.[Customer Name] AS Customer_Name
						, S.Service_Date
						, CC.Contract_No
						, S.WO_Status
						, WOL.Type	AS WOL_Type
						, WOL.No_	AS WOL_No
						, WOL.Description AS WOL_Description
						, WOL.[Billing Option] AS Billing_Option
						, CONVERT(DEC(10,1), COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
														CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																	CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																		ELSE WOL.[No_ Completed] END END END
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS WOL_BestLineItemTotal									
						, CONVERT(DEC(10,2), WOL.Price)		AS WOL_Charge_Pricing
						, CONVERT(DEC(10,2), WOL.Amount)	AS WOL_Charge_Amount
						, CONVERT(DEC(10,2), P.price)		AS Contract_Pricing
						, CONVERT(DEC(10,2), P.minimum)		AS Contract_Minimum_Pricing

						, SIH.[Document No_] AS Invoice_No
						, SIH.[Posting Date] AS Posting_Date
						, SIH.Description	AS SIH_Description
						, SIH.[Unit Price]	AS SIH_Price
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					inner join #TBL_TEMP CC on cc.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
											AND CC.Service_Date = S.Service_Date
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND WOL.No_ NOT IN ('NOTE', 'DISCOUNT', 'CANCEL', 'OTHER', 'MINIMUM', 'MLP')
																AND WOL.[Billing Option] = 'BILLABLE'
					LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
													AND P.type = WOL.Type
													AND P.product_no = WOL.No_
					left outer join dbo.[Examinetics$Sales Invoice Line] SIH ON SIH.[Work Order No_] = WOL.[Work Order No_]
																			AND SIH.[Work Order Line No_] = WOL.[Line No_]
																		
				WHERE WOH.service_type IN ('AUDIO') --, 'MMP', 'XRAY')
					AND YEAR(S.Service_Date) = 2022
					AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
					and S.WO_Status NOT IN ('open')
					AND P.contract_no IS NOT NULL
					and S.Service_Date < '3/6/2022'
					and SIH.[Posting Date] >= '3/6/2022'
					
			) T 
	) X ON X.WO_No = WOL1.[Work Order No_]
		AND X.WOL_Type = WOL1.Type
		AND X.WOL_No = WOL1.No_
--WHERE X.WO_No = '576604'
--WHERE X.WOL_Charge_Pricing <> X.Contract_Pricing
WHERE X.WOL_Charge_Pricing <> X.SIH_Price
*/


