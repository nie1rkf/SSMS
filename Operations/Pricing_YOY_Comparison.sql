
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)

SET @PARM_START	= '12/27/2020'
SET @PARM_STOP	= '5/29/2021'
SET @PARM_OPEN	= 'BOOKED'
SET @PARM_SALESCODE = NULL

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	  Company_No	VARCHAR(30)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(30)
	, Customer_Name	VARCHAR(50)
	, Customer_CreateDate	DATETIME
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, SalesPerson	VARCHAR(10)
	, New_Customer	VARCHAR(20)
	, PREV_PREV_Contract_No	VARCHAR(20)
	, PREV_Contract_No	VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, Contract_Type	VARCHAR(20)
	, Expire_Date	DATETIME
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, Service_Date	DATETIME
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Revenue		INT
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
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

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	  Company_No	VARCHAR(30)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(30)
	, Customer_Name	VARCHAR(50)
	, Customer_CreateDate	DATETIME
	, SalesPerson	VARCHAR(10)
	, New_Customer	VARCHAR(20)
	, PREV_PREV_Contract_No	VARCHAR(20)
	, PREV_Contract_No	VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, Contract_Type	VARCHAR(20)
	, Expire_Date	DATETIME
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Date	DATETIME
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Revenue		INT
	, WOL_Price_Category VARCHAR(50)
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

--=============================================================================================================================
-- Get the current WO's in the date range selected
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, C.creation_date		AS Customer_CreateDate
			, WOH.No_				AS WO_No
			, S.WO_Status			AS WO_Status
			, C.[Salesperson Code]	AS SalesPerson
			, WOH.[New Customer]	AS New_Customer
			, CASE	WHEN NULLIF(CC1.prior_contract_no, '') IS NULL 
					THEN CASE WHEN S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear - 1 
					THEN CASE WHEN CTR.Contract_No = 'DEFAULT' THEN '999999' ELSE CTR.Contract_No END END 
					ELSE NULLIF(CC1.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_PREV_Contract_No
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear
					THEN CASE WHEN CTR.Contract_No = 'DEFAULT' THEN '999999' ELSE CTR.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_Contract_No
			, CTR.Contract_No		AS Contract_No
			, CC.contract_type		AS Contract_Type
			, CC.end_date			AS Expire_Date
			, 1						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, CONVERT(VARCHAR(10), D.AccountingPeriodYear) AS Yr_Label
			, S.Service_Date		AS Service_Date
			, OHS.OHS_Days			AS OHS_Days
			, OHS.OHS_HDays			AS OHS_HDays
			, OHS.Tech_Days			AS Tech_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')) AS Revenue
			, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' ELSE WOL.No_ END AS WOL_No
			, CONVERT(INT, CASE WHEN WOL.No_ = 'TECH FEE' THEN P.price ELSE WOL.Price END)	AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
				INNER JOIN dbo.Examinetics$Contract CC ON CC.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
						LEFT OUTER JOIN dbo.Examinetics$Contract CC1 ON CC1.contract_no = CC.prior_contract_no
			ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'CHARGE'
													AND WOL.Price > 0
													AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'SCANNING'
																		, 'WEEKEND UPCHARGE', 'SHIPPING & HANDLING', 'OTHER', 'MINIMUM')
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.Contract_No
											AND P.product_no = WOL.No_
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_HDays)))	AS OHS_HDays
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_Tech_Days)))	AS Tech_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'COTTON DUST') --, 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
			OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
			OR @PARM_OPEN IS NULL)
		AND C.[Company No_] NOT IN ('100000')
		--AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)
		--AND WOH.No_ = '576968'
		AND CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' ELSE WOL.No_ END = 'TECH FEE'

	--SELECT SUM(Data_Values) FROM #TBL_TEMP WHERE WO_No = '563891'

INSERT INTO #TBL_PREV
	SELECT	DISTINCT T.Customer_No
			, COALESCE(WL.[Work Order No_], 'N/A') AS PREV_WO_No
			, YEAR(DATEADD(YEAR, -1, GETDATE())) AS Yr
			, COALESCE(WL.No_, P.product_no) AS PREV_WOL_Item
			, CONVERT(INT, CASE WHEN WL.No_ = 'TECH FEE' THEN P.price ELSE COALESCE(WL.Price, P.price) END) AS PREV_Price
	FROM #TBL_TEMP T
		LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WL 
				INNER JOIN
					(
						SELECT WOH.[Customer No_] AS Customer_No
								, WOH.No_ AS WO_No
								, ROW_NUMBER() OVER (PARTITION BY WOH.[Customer No_], YEAR(WOH.[Service Start Date]) ORDER BY WOH.[Service Start Date]  DESC) AS ROW_No
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						WHERE WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
							AND S.WO_Status = 'CLOSED'
							AND YEAR(WOH.[Service Start Date]) = YEAR(DATEADD(YEAR, -1, GETDATE()))
					) M ON M.Customer_No = WL.[Customer No_]
						AND M.WO_No = WL.[Work Order No_]
						AND M.ROW_No = 1
			ON WL.[Customer No_] = T.Customer_No COLLATE Latin1_General_100_CI_AS
				AND WL.No_ = T.WOL_No COLLATE Latin1_General_100_CI_AS
				AND WL.Type = 'CHARGE'
				AND WL.Price > 0
				AND WL.No_ NOT IN ('DISCOUNT', 'CANCEL', 'OT RATE', 'PHYSICIAN FEE', 'SCANNING'
									, 'WEEKEND UPCHARGE', 'SHIPPING & HANDLING', 'OTHER', 'MINIMUM'
									, 'SAFETY SANI FUEL', 'EQUIPMENT')

		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = T.PREV_Contract_No COLLATE Latin1_General_100_CI_AS
											AND P.product_no = T.WOL_No COLLATE Latin1_General_100_CI_AS
	WHERE T.WOL_No NOT IN ('SAFETY SANI FUEL', 'EQUIPMENT')

--	SELECT SUM(PREV_Price) FROM #TBL_PREV

INSERT INTO #TBL_FINAL
	SELECT	Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, Customer_CreateDate
			, SalesPerson
			, New_Customer
			, PREV_PREV_Contract_No
			, PREV_Contract_No
			, Contract_No
			, Contract_Type
			, Expire_Date
			, Yr_Sort
			, Yr
			, Yr_Label
			, WO_No
			, WO_Status
			, Service_Date
			, OHS_Days
			, OHS_HDays
			, Tech_Days
			, Revenue
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, WOL_No
			, AVG(Data_Values) AS Data_Values
	FROM #TBL_TEMP
	GROUP BY Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, Customer_CreateDate
			, SalesPerson
			, New_Customer
			, PREV_PREV_Contract_No
			, PREV_Contract_No
			, Contract_No
			, Contract_Type
			, Expire_Date
			, Yr_Sort
			, Yr
			, Yr_Label
			, WO_No
			, WO_Status
			, Service_Date
			, OHS_Days
			, OHS_HDays
			, Tech_Days
			, Revenue
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END
			, WOL_No

--SELECT SUM(Data_Values) FROM #TBL_FINAL

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Expire_Date
			, 2 AS Yr_Sort
			, P.Yr
			, CONVERT(VARCHAR(10), P.Yr) AS Yr_Label
			, T.WO_No
			, T.WO_Status
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', P.PREV_WOL_Item) > 0 OR P.PREV_WOL_Item = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, P.PREV_WOL_Item AS WOL_No
			, CASE	WHEN T.WOL_No = 'TECH FEE' AND P.PREV_WOL_Item = 'TECH FEE' AND T.Company_No = '110338' THEN T.Data_Values ELSE	CONVERT(INT, COALESCE(P.PREV_Price, 0)) END AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_PREV P ON P.Customer_No = T.Customer_No
								AND P.PREV_WOL_Item = T.WOL_No
	WHERE P.PREV_WOL_Item IS NOT NULL

--SELECT SUM(Data_Values) FROM #TBL_FINAL

INSERT INTO #TBL_FINAL	
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Expire_Date
			, 2 AS Yr_Sort
			, COALESCE(L.Yr, LH.Yr)  AS Yr
			, CONVERT(VARCHAR(2), RIGHT(T.Yr, 2)) + '''v' + CONVERT(VARCHAR(2), RIGHT(COALESCE(L.Yr, LH.Yr), 2)) + '''' AS Yr_Label
			, T.WO_No
			, T.WO_Status
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Revenue
			, 'Daily Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, COALESCE(T.Data_Values - COALESCE(L.Data_Values, LH.Data_Values), 0) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.WO_No = T.WO_No
							AND L.WOL_No = T.WOL_No
							AND L.Yr_Sort = 2
		LEFT OUTER JOIN #TBL_FINAL LH ON LH.WO_No = T.WO_No
							AND (LH.WOL_No = 'HDAY- 4M / 1 OHS' AND  T.WOL_No = 'DAY- 4M / 1 OHS')
							AND LH.Yr_Sort = 2
	WHERE T.Yr_Sort = 1
		AND (L.WOL_No IS NOT NULL OR LH.WOL_No IS NOT NULL)

	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.Customer_CreateDate
			, T.SalesPerson
			, T.New_Customer
			, T.PREV_PREV_Contract_No
			, T.PREV_Contract_No
			, T.Contract_No
			, T.Contract_Type
			, T.Expire_Date
			, 2 AS Yr_Sort
			, COALESCE(L.Yr, LH.Yr)  AS Yr
			, CONVERT(VARCHAR(2), RIGHT(T.Yr, 2)) + '''v' + CONVERT(VARCHAR(2), RIGHT(COALESCE(L.Yr, LH.Yr), 2)) + '''' AS Yr_Label
			, T.WO_No
			, T.WO_Status
			, T.Service_Date
			, T.OHS_Days
			, T.OHS_HDays
			, T.Tech_Days
			, T.Revenue
			, 'Total Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, CASE	WHEN LEFT(T.WOL_No, 3) = 'DAY' THEN COALESCE(T.Data_Values * T.OHS_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.OHS_Days, 0)
					WHEN CHARINDEX('TECH', T.WOL_No) > 0 THEN COALESCE(T.Data_Values * T.Tech_Days, 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Days, 0)
					WHEN LEFT(T.WOL_No, 3) = 'HDAY' THEN COALESCE(T.Data_Values * (T.OHS_HDays * 2), 0) - COALESCE(COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_HDays * 2), 0)
					ELSE COALESCE(T.Data_Values, 0) - COALESCE(L.Data_Values, LH.Data_Values, 0) END AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.WO_No = T.WO_No
							AND L.WOL_No = T.WOL_No
							AND L.Yr_Sort = 2
		LEFT OUTER JOIN #TBL_FINAL LH ON LH.WO_No = T.WO_No
							AND (LH.WOL_No = 'HDAY- 4M / 1 OHS' AND  T.WOL_No = 'DAY- 4M / 1 OHS')
							AND LH.Yr_Sort = 2
	WHERE T.Yr_Sort = 1
		AND (L.WOL_No IS NOT NULL OR LH.WOL_No IS NOT NULL)

--SELECT * FROM #TBL_FINAL

SELECT	T.Company_No				
		, T.Company_Name				
		, T.Customer_No				
		, T.Customer_Name
		, T.Customer_CreateDate
		, T.SalesPerson
		, T.New_Customer
		, T.PREV_PREV_Contract_No
		, T.PREV_Contract_No
		, T.Contract_No
		, T.Contract_Type
		, T.Expire_Date
		, T.Yr_Sort
		, T.Yr
		, T.Yr_Label
		, T.WO_No
		, T.WO_Status
		, T.Service_Date
		, T.OHS_Days
		, T.OHS_HDays
		, T.Tech_Days
		, T.OHS_Days + T.OHS_HDays + T.Tech_Days AS Total_OHS_Days
		, T.Revenue
		, CASE WHEN CHARINDEX('DAY', T.WOL_No) > 0 OR CHARINDEX('TECH FEE', T.WOL_No) > 0 THEN 'Day Rates' ELSE 'Surcharges' END AS SubCategory
		, CASE	WHEN T.WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
				WHEN T.WOL_No LIKE 'DAY- 4%' OR T.WOL_No LIKE 'HDAY- 4%' THEN 2
				WHEN T.WOL_No LIKE 'DAY- 8%' OR T.WOL_No LIKE 'HDAY- 8%' THEN 3
				WHEN T.WOL_No LIKE 'DAY- NUT%' THEN 4
				WHEN T.WOL_No = 'TECH FEE' THEN 5
				WHEN T.WOL_No IN ('Days', 'Rev') THEN 9
				ELSE 6 END AS WOL_Sort
		, CASE	WHEN T.WOL_No = 'WEEKEND UPCHARGE' THEN 'WK UPCHARGE'
				WHEN T.WOL_No IN ('ENERGY', 'SAFETY SANI FUEL') THEN 'SAFETY SANI FUEL/ENERGY' 
				WHEN T.WOL_No IN ('EQUIPMENT', 'PORTACOUNT') THEN 'EQUIPMENT/PCT'
				WHEN T.WOL_No = 'MINIMUM'			THEN 'MIN'
				WHEN T.WOL_No = 'RESPIRATOR LOAN FEE' THEN 'RESP FEE'
				ELSE T.WOL_No END AS WOL_No
		, CASE	WHEN T.WOL_Price_Category IN ('Contract Pricing', 'Pricing')	THEN 1
				WHEN T.WOL_Price_Category = 'Daily Pricing Inc'	THEN 2
				WHEN T.WOL_Price_Category = 'Total Pricing Inc'	THEN 3
				ELSE 4 END AS WOL_Price_Category_Sort
		, T.WOL_Price_Category
		, CASE WHEN T.WOL_No <> 'Contract' THEN '''$''0;(''$''0)' END AS Data_Format
		, T.Data_Values
FROM #TBL_FINAL T
WHERE ((New_Customer = 'NEW' AND Yr_Sort = 1)
	OR New_Customer = 'EXISTING')

	AND CASE	WHEN T.WOL_Price_Category IN ('Contract Pricing', 'Pricing')	THEN 1
				WHEN T.WOL_Price_Category = 'Daily Pricing Inc'	THEN 2
				WHEN T.WOL_Price_Category = 'Total Pricing Inc'	THEN 3
				ELSE 4 END = 3
ORDER BY WOL_Sort
		, WOL_Price_Category_Sort
		, T.Yr DESC
