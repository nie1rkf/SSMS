DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_MCPI	DEC(10,3)

SET @PARM_START = '12/27/2020'
SET @PARM_STOP	= '5/29/2021'
SET @PARM_MCPI	= .045

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No					VARCHAR(30)
	, Company_Name				VARCHAR(50)
	, Customer_No				VARCHAR(30)
	, Customer_Name				VARCHAR(50)
	, Customer_Source			VARCHAR(20)
	, Salesperson				VARCHAR(20)
	, Test_Date					DATETIME
	, Service_Type				VARCHAR(20)
	, WO_No						VARCHAR(20)
	, New_Customer				VARCHAR(20)
	, Invoice_No				VARCHAR(20)
	, Posting_Date				DATETIME
	, Inv_Amount				DEC(10,2)
	, PAY_Posting_Date			DATETIME
	, PAY_Amount				DEC(10,2)
	, WOL_Type					VARCHAR(10)
	, WOL_No					VARCHAR(20)
	, WOL_Description			VARCHAR(200)
	, WOL_Quantity				DEC(10,1)
	, Current_Contract_Price	DEC(10,2)
	, Prior_Contract_Price		DEC(10,2)
	, Price_Inc					DEC(10,3)
	, Contract_No				VARCHAR(20)
	, Prior_Contract_No			VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PREV'))
DROP TABLE #TBL_PREV;

CREATE TABLE #TBL_PREV
(
	Customer_No		VARCHAR(30)
	, PREV_WO_No	VARCHAR(20)
	, Yr			INT
	, PREV_WOL_Item	VARCHAR(50)
	, PREV_Price	INT
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT C.[Company No_]	AS Company_No
			, C.[Company Name]			AS Company_Name
			, C.No_						AS Customer_No
			, C.Name					AS Customer_Name
			, WOH.Source				AS Customer_Source
			, C.[Salesperson Code]		AS Salesperson
			, S.Service_Date			AS Test_Date
			, WOH.service_type			AS Service_Type
			, WOH.No_					AS WO_No
			, WOH.[New Customer]		AS New_Customer
			, SIL.[Document No_]		AS Invoice_No
			, SIL.[Posting Date]		AS Posting_Date
			, CONVERT(DEC(10,2), SIL.Amount) AS Inv_Amount
			, B.PAY_Posting_Date		AS PAY_Posting_Date
			, B.PAY_Amount				AS PAY_Amount
			, WOL.Type					AS WOL_Type
			--, WOL.No_					AS WOL_NoRF
			--, SIL.product_no			AS product_noRF
			, CASE WHEN WOL.No_ IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' ELSE WOL.No_ END AS WOL_No
			, WOL.Description			AS WOL_Description
			, CONVERT(DEC(10,1), SIL.Quantity)	AS WOL_Quantity
			, CONVERT(DEC(10,2), WOL.Price)		AS Current_Contract_Price
			, CONVERT(DEC(10,2), COALESCE(PR.price, 0))	AS Prior_Contract_Price
			, CONVERT(DEC(10,3), ROUND(CASE WHEN COALESCE(PR.price, 0) = 0 THEN 0 ELSE (WOL.Price / COALESCE(PR.price, 0)) - 1 END, 3)) AS Price_Inc
			, CC.contract_no		AS Contract_No
			, CTR.prior_contract_no	AS Prior_Contract_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL
				INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Work Order No_] = WOL.[Work Order No_]
																AND SIL.[Document No_] = WOL.[Invoice No_]
																AND SIL.product_no = WOL.No_
				LEFT OUTER JOIN dbo.[Examinetics$Cust_ Ledger Entry] A
					LEFT OUTER JOIN 
						(
							SELECT	[Cust_ Ledger Entry No_] AS Cust_Ledger_Entry_No
									, [Customer No_] AS Customer_No
									, MAX(NULLIF([Posting Date], '17530101')) AS PAY_Posting_Date
									, CONVERT(DEC(10,2), SUM([Credit Amount])) AS PAY_Amount
							FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry]
							WHERE [Entry Type] = 2
							GROUP BY [Cust_ Ledger Entry No_]
									, [Customer No_]
						) B ON B.Cust_Ledger_Entry_No = A.[Entry No_]
					ON A.[Document No_] = WOL.[Invoice No_]
						AND A.[Customer No_] = WOL.[Customer No_]
			ON WOL.[Work Order No_] = WOH.No_
				AND WOL.Amount > 0
				AND NOT (WOL.Type = 'CHARGE' AND (WOL.No_ IN ('SAFETY SANI FUEL', 'ENERGY', 'CANCEL', 'DISCOUNT', 'EQUIPMENT'
															, 'MINIMUM', 'OT - MMP UNIT', 'OT - PLHCP', 'OT RATE', 'PHYSICIAN FEE', 'PLHCP', 'WEEKEND UPCHARGE')))
				AND NOT (WOL.Type = 'PANEL' AND (WOL.No_ IN ('00001', '00003', '00021', '11387', '11388')))
				AND WOL.Type <> 'TEST'

		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]

		-- Current Contract information
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.customer_no = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN dbo.Examinetics$Pricing PR1 ON PR1.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
												AND PR1.product_no = WOL.No_
		-- Previous Contract information
		INNER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN dbo.Examinetics$Pricing PR ON PR.contract_no = CTR.prior_contract_no
												AND PR.product_no = WOL.No_
	WHERE SIL.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND C.[Company No_] NOT IN ('100000', '111016') -- Duke
		AND WOH.[New Customer] <> 'NEW'

--select * from #TBL_TEMP where Customer_No in (select distinct Customer_No from #TBL_PREV where PREV_WOL_Item = 'HDAY- 4M / 1 OHS') order by Customer_No, WOL_No desc

INSERT INTO #TBL_PREV
	SELECT	DISTINCT T.Customer_No
			, COALESCE(WOL.WO_No, 'N/A') AS PREV_WO_No
			, YEAR(DATEADD(YEAR, -1, GETDATE())) AS Yr
			, COALESCE(WOL.WOL_No, P.product_no) AS PREV_WOL_Item
			-- Lehigh Hanson (110582) should reflect a price increase. They went from a per test charge or minimum fee to a full day rate.
			-- Full day of $1570 in 2021 (WO 568066). 2020 contract pricing for minimum fee was $885.
			, CASE	WHEN T.Company_No = '110582' AND COALESCE(WOL.WOL_No, P.product_no) = 'DAY- 4M / 1 OHS' THEN CONVERT(INT, 885)
					ELSE CONVERT(INT, CASE WHEN WOL.WOL_No = 'TECH FEE' THEN P.price ELSE COALESCE(WOL.Price, P.price) END) END AS PREV_Price
	FROM #TBL_TEMP T
		LEFT OUTER JOIN 
			(
				SELECT	WL.[Customer No_] AS Customer_No
						, WL.[Work Order No_] AS WO_No
						, M.Yr
						, CASE WHEN WL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN WL.No_ = 'TECH FEE AWAY' THEN 'TECH FEE'
								WHEN WL.No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN WL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL/ENERGY' 
								ELSE WL.No_ END AS WOL_No
						, WL.Price
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WL 
					INNER JOIN
						(
							SELECT	D.AccountingPeriodYear AS Yr
									, WOH.[Customer No_] AS Customer_No
									, WOH.No_ AS WO_No
									, ROW_NUMBER() OVER (PARTITION BY WOH.[Customer No_], YEAR(WOH.[Service Start Date]) ORDER BY WOH.[Service Start Date]  DESC, WOH.[Potential Revenue] DESC) AS ROW_No
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
							WHERE WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
								AND S.WO_Status = 'CLOSED'
								AND D.AccountingPeriodYear = YEAR(DATEADD(YEAR, -1, GETDATE()))
						) M ON M.Customer_No = WL.[Customer No_]
							AND M.WO_No = WL.[Work Order No_]
							AND M.ROW_No = 1
				WHERE WL.Type = 'CHARGE' 
					AND WL.Price > 0 		
					AND NOT (WL.Type = 'CHARGE' AND (WL.No_ IN ('SAFETY SANI FUEL', 'ENERGY', 'CANCEL', 'DISCOUNT', 'EQUIPMENT'
																, 'MINIMUM', 'OT - MMP UNIT', 'OT - PLHCP', 'OT RATE', 'PHYSICIAN FEE', 'PLHCP', 'WEEKEND UPCHARGE')))
					AND NOT (WL.Type = 'PANEL' AND (WL.No_ IN ('00001', '00003', '00021', '11387', '11388')))
					AND WL.Type <> 'TEST'
			) WOL ON WOL.Customer_No = T.Customer_No COLLATE Latin1_General_100_CI_AS
				--AND WOL.WOL_No = T.WOL_No COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = T.Prior_Contract_No COLLATE Latin1_General_100_CI_AS
															AND P.product_no = T.WOL_No COLLATE Latin1_General_100_CI_AS

--select * from #TBL_PREV --where Customer_No in (select distinct Customer_No from #TBL_PREV where PREV_WOL_Item = 'HDAY- 4M / 1 OHS') order by Customer_No, PREV_WOL_Item desc
SELECT	Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, Customer_Source
		, Salesperson
		, Test_Date
		, Service_Type
		, WO_No
		, New_Customer
		, Invoice_No
		, Posting_Date
		, Inv_Amount
		, PAY_Posting_Date
		, PAY_Amount
		, WOL_Type
		, WOL_No
		, WOL_Description
		, WOL_Quantity
		, Current_Contract_Price
		, Prior_Contract_Price
		, Price_Inc
		, Price_w_MCPI
		, Price_Inc_Above_MCPI
		, CONVERT(DEC(10,2), CASE WHEN Price_Inc_Above_MCPI <= 0 THEN 0 ELSE ROUND(Price_Inc_Above_MCPI * WOL_Quantity, 2) END) AS Commissionable_Amt
		, CONVERT(DEC(10,2), CASE WHEN Price_Inc_Above_MCPI <= 0 THEN 0 ELSE ROUND((Price_Inc_Above_MCPI * WOL_Quantity) * .25, 2) END)  AS Sales_Commission
		, Contract_No
		, Prior_Contract_No
FROM
(
	SELECT	T.Company_No				
			, T.Company_Name			
			, T.Customer_No			
			, T.Customer_Name
			, T.Customer_Source
			, T.Salesperson			
			, T.Test_Date				
			, T.Service_Type			
			, T.WO_No					
			, T.New_Customer			
			, T.Invoice_No			
			, T.Posting_Date			
			, T.Inv_Amount			
			, T.PAY_Posting_Date		
			, T.PAY_Amount			
			, T.WOL_Type				
			, T.WOL_No				
			, T.WOL_Description		
			, T.WOL_Quantity			
			, T.Current_Contract_Price
			, COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price) AS Prior_Contract_Price
			, CONVERT(DEC(10,3), ROUND(CASE WHEN COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price, 0) = 0 THEN 0 ELSE (T.Current_Contract_Price / COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price)) - 1 END, 3)) AS Price_Inc
			, CONVERT(DEC(10,2), ROUND(COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price, 0) + (COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price, 0) * @PARM_MCPI), 0)) AS Price_w_MCPI
			, CONVERT(DEC(10,2), CASE WHEN COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price, 0) = 0 THEN 0 ELSE T.Current_Contract_Price - ROUND(COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price, 0) + (COALESCE(P.PREV_Price, P1.PREV_Price, T.Prior_Contract_Price, 0) * @PARM_MCPI), 0) END) AS Price_Inc_Above_MCPI
			, T.Contract_No			
			, T.Prior_Contract_No
	FROM #TBL_TEMP T
		LEFT OUTER JOIN #TBL_PREV P ON P.Customer_No = T.Customer_No
								AND P.PREV_WOL_Item = T.WOL_No
		LEFT OUTER JOIN #TBL_PREV P1 ON P1.Customer_No = T.Customer_No
								AND (P1.PREV_WOL_Item = 'HDAY- 4M / 1 OHS' AND  T.WOL_No = 'DAY- 4M / 1 OHS')
) R
ORDER BY Company_Name
		, Customer_Name
		, WO_No

