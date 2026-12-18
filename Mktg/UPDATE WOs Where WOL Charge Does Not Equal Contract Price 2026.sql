SELECT	X.WO_No
		, X.Company_No
		, X.Company_Name
		, X.Customer_No
		, X.Customer_Name
		, X.Service_Type
		, X.CSC
		, x.Source
		, X.Created_Date
		, X.Date_Booked
		, X.Service_Start_Date
		, X.Service_End_Date
		, X.WO_Status
		, X.Contract_No
		, X.Contract_Type
		, X.Contract_Status
		, X.Contract_StartDate
		, X.Contract_EndDate
		, X.WOL_Type
		, X.WOL_No
		, X.WOL_Description
		, X.Billing_Option
		, X.WOL_BestLineItemTotal									
		, X.WOL_Charge_Pricing
		, X.Contract_Pricing
		, X.WOL_Charge_Amount
		, X.Contract_Charge_Amount

--UPDATE WOL1
--SET WOL1.Price = X.Contract_Pricing
--	, WOL1.Amount = X.Contract_Charge_Amount
FROM dbo.[Examinetics$Work Order Line] WOL1
	INNER JOIN
		(
			SELECT	T.WO_No
					, T.Company_No
					, T.Company_Name					
					, T.Customer_No
					, T.Customer_Name
					, T.CSC
					, T.Service_Type
					, T.Source
					, T.Created_Date
					, T.Date_Booked 
					, T.Service_Start_Date
					, T.Service_End_Date
					, T.WO_Status
					, T.Contract_No
					, T.Contract_Type
					, T.Contract_Status
					, T.Contract_StartDate
					, T.Contract_EndDate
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
						, C.[Company No_]	AS Company_No
						, C.[Company Name]	AS Company_Name
						, WOH.[Customer No_] AS Customer_No
						, WOH.[Customer Name] AS Customer_Name
						, WOH.service_type		AS Service_Type
						, WOH.[Account Administrator] AS CSC
						, WOH.[Service Start Date] AS Service_Start_Date
						, WOH.[Service End Date] AS Service_End_Date
						, WOH.Source
						, WOH.[Creation Date] AS Created_Date
						, NULLIF(WOH.date_booked, '17530101') AS Date_Booked
						, S.WO_Status
						, WOH.Contract_No
						, CTR.contract_type		AS Contract_Type
						, CTR.contract_status	AS Contract_Status
						, CTR.start_date		AS Contract_StartDate
						, CTR.end_date			AS Contract_EndDate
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
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND WOL.No_ NOT IN ('NOTE', 'DISCOUNT', 'CANCEL', 'OTHER', 'MINIMUM', 'MLP')
																--AND WOL.No_ <> 'SAFETY SANI FUEL'
																--AND WOL.[Billing Option] = 'BILLABLE'
					LEFT OUTER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
					LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = WOH.Contract_No COLLATE Latin1_General_100_CI_AS
													AND P.type = WOL.Type
													AND P.product_no = WOL.No_
				WHERE 1=1
				-- AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'AUDIO NT', 'SSO')
					AND S.Service_Date >= '1/1/2026'
					--AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'SCHEDULED', 'SERVICED')
					AND S.WO_Status IN ('SCHEDULED', 'SERVICED', 'BOOKED')
					AND P.contract_no IS NOT NULL
					--AND WOH.Source = 'CINTAS'
					AND CTR.contract_status <> 'EXPIRED'
					AND CTR.end_date > '2025-12-31'
					AND WOH.Reported = 0
			) T 
	) X ON X.WO_No = WOL1.[Work Order No_]
		AND X.WOL_Type = WOL1.Type
		AND X.WOL_No = WOL1.No_
WHERE 1=1
	AND X.WOL_Charge_Pricing <> X.Contract_Pricing
	AND X.contract_no <> 'DEFAULT'
	--and x.date_booked > '5/3/2026'
	--AND X.contract_no ='171307'
order by X.Service_Start_Date

