DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '12/27/2020'
SET @PARM_STOP	= '1/30/2021'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	  Company_No	VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(20)
	, Customer_Name	VARCHAR(50)
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, SalesPerson	VARCHAR(10)
	, New_Customer	VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, Contract_Type	VARCHAR(20)
	, Expire_Date	DATETIME
	, Row_No		INT
	, Yr_Sort		INT
	, Yr			INT
	, Service_Date	DATETIME
	, OHS_Days		DEC(10,1)
	, Revenue		INT
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	  Company_No	VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(20)
	, Customer_Name	VARCHAR(50)
	, SalesPerson	VARCHAR(10)
	, New_Customer	VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, Contract_Type	VARCHAR(20)
	, Expire_Date	DATETIME
	, Yr_Sort		INT
	, Yr			INT
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Date	DATETIME
	, OHS_Days		DEC(10,1)
	, Revenue		INT
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PREV_CONTRACTS'))
DROP TABLE #TBL_PREV_CONTRACTS;

CREATE TABLE #TBL_PREV_CONTRACTS
(
	Customer_No				VARCHAR(20)
	, PREV_Yr				INT
	, PREV_Contract_No		VARCHAR(20)
	, PREV_PREV_Yr			INT
	, PREV_PREV_Contract_No	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PREV'))
DROP TABLE #TBL_PREV;

CREATE TABLE #TBL_PREV
(
	Customer_No		VARCHAR(20)
	, Yr			INT
	, Contract_No	VARCHAR(20)
	, WOL_No		VARCHAR(20)
	, Data_Values	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PREV_PREV'))
DROP TABLE #TBL_PREV_PREV;

CREATE TABLE #TBL_PREV_PREV
(
	Customer_No		VARCHAR(20)
	, Yr			INT
	, Contract_No	VARCHAR(20)
	, WOL_No		VARCHAR(20)
	, Data_Values	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..##TBL_TY'))
DROP TABLE ##TBL_TY;

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..##TBL_PREV'))
DROP TABLE ##TBL_PREV;

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..##TBL_PREV_PREV'))
DROP TABLE ##TBL_PREV_PREV;

DECLARE @cols	VARCHAR(MAX)
DECLARE @query  VARCHAR(MAX)

--=============================================================================================================================
-- Get the current WO's in the date range selected
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_				AS WO_No
			, S.WO_Status			AS WO_Status
			, C.[Salesperson Code]	AS SalesPerson
			, WOH.[New Customer]	AS New_Customer
			, CC.Contract_No		AS Contract_No
			, CTR.contract_type		AS Contract_Type
			, CTR.end_date			AS Expire_Date
			, NULL					AS Row_No
			, 1						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, S.Service_Date		AS Service_Date
			, OHS.OHS_Days			AS OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')) AS Revenue
			, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' ELSE WOL.No_ END AS WOL_No
			, CONVERT(INT, WOL.Price)	AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC 
				INNER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'CHARGE'
													AND WOL.Price > 0
													AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL')
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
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
			) OHS ON OHS.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO') --, 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL')
		--AND C.[Company No_] IN ('100692', '111016')

INSERT INTO #TBL_FINAL
	SELECT	Company_No				
			, Company_Name				
			, Customer_No				
			, Customer_Name
			, SalesPerson
			, New_Customer
			, Contract_No
			, Contract_Type
			, Expire_Date
			, Yr_Sort
			, Yr
			, WO_No
			, WO_Status
			, Service_Date
			, OHS_Days
			, Revenue
			, WOL_No
			, Data_Values
	FROM #TBL_TEMP

	--UNION ALL
	--SELECT	DISTINCT Company_No				
	--		, Company_Name				
	--		, Customer_No				
	--		, Customer_Name
	--		, SalesPerson
	--		, New_Customer
	--		, Yr_Sort
	--		, Yr
	--		, WO_No
	--		, WO_Status
	--		, Service_Date
	--		, OHS_Days
	--		, Revenue
	--		, 'Contract' AS WOL_No					
	--		, Contract_No AS Data_Values
	--FROM #TBL_TEMP T
	
	--UNION ALL
	--SELECT	DISTINCT T.Company_No				
	--		, T.Company_Name				
	--		, T.Customer_No				
	--		, T.Customer_Name
	--		, T.SalesPerson
	--		, T.New_Customer
	--		, T.Yr_Sort
	--		, T.Yr
	--		, T.WO_No
	--		, T.WO_Status
	--		, T.Service_Date
	--		, T.OHS_Days
	--		, T.Revenue
	--		, 'Ctr Type' AS WOL_No					
	--		, C.contract_type AS Data_Values
	--FROM #TBL_TEMP T
	--	INNER JOIN dbo.Examinetics$Contract C ON C.contract_no = T.Contract_No COLLATE Latin1_General_100_CI_AS

	--UNION ALL
	--SELECT	DISTINCT T.Company_No				
	--		, T.Company_Name				
	--		, T.Customer_No				
	--		, T.Customer_Name
	--		, T.SalesPerson
	--		, T.New_Customer
	--		, T.Yr_Sort
	--		, T.Yr
	--		, T.WO_No
	--		, T.WO_Status
	--		, T.Service_Date
	--		, T.OHS_Days
	--		, T.Revenue
	--		, 'Expire Date' AS WOL_No					
	--		, CONVERT(VARCHAR(10), C.end_date, 101) AS Data_Values
	--FROM #TBL_TEMP T
	--	INNER JOIN dbo.Examinetics$Contract C ON C.contract_no = T.Contract_No COLLATE Latin1_General_100_CI_AS

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.SalesPerson
			, T.New_Customer
			, T.Contract_No
			, T.Contract_Type
			, T.Expire_Date
			, 2 AS Yr_Sort
			, T.Yr - 1 AS Yr
			, T.WO_No
			, T.WO_Status
			, T.Service_Date
			, T.OHS_Days
			, T.Revenue
			, 'Contract' AS WOL_No					
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND T.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < T.Yr
					THEN CASE WHEN T.Contract_No = 'DEFAULT' THEN 999999 ELSE T.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS Data_Values
	FROM #TBL_TEMP T
		LEFT OUTER JOIN dbo.Examinetics$Contract CC ON CC.Contract_No = T.Contract_No COLLATE Latin1_General_100_CI_AS

	UNION ALL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.SalesPerson
			, T.New_Customer
			, T.Contract_No
			, T.Contract_Type
			, T.Expire_Date
			, 3 AS Yr_Sort
			, T.Yr - 2 AS Yr
			, T.WO_No
			, T.WO_Status
			, T.Service_Date
			, T.OHS_Days
			, T.Revenue
			, 'Contract' AS WOL_No					
			, CASE	WHEN NULLIF(CC1.prior_contract_no, '') IS NULL 
					THEN CASE WHEN T.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < T.Yr - 1 THEN CASE WHEN T.Contract_No = 'DEFAULT' THEN 999999 ELSE T.Contract_No END END 
					ELSE NULLIF(CC1.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_PREV_Contract_No
	FROM #TBL_TEMP T
		LEFT OUTER JOIN dbo.Examinetics$Contract CC 
				LEFT OUTER JOIN dbo.Examinetics$Contract CC1 ON CC1.contract_no = CC.prior_contract_no
			ON CC.Contract_No = T.Contract_No COLLATE Latin1_General_100_CI_AS

--SELECT * FROM #TBL_FINAL WHERE Yr_Sort IN (2,3)

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.Company_No				
			, T.Company_Name				
			, T.Customer_No				
			, T.Customer_Name
			, T.SalesPerson
			, T.New_Customer
			, T.Contract_No
			, T.Contract_Type
			, T.Expire_Date
			, T.Yr_Sort
			, T.Yr
			, T.WO_No
			, T.WO_Status
			, T.Service_Date
			, T.OHS_Days
			, T.Revenue
			, P.Product_No AS WOL_No
			, CONVERT(INT, P.Price)	AS Data_Values
	FROM #TBL_FINAL T
		INNER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CONVERT(VARCHAR(20), T.Data_Values)
										AND P.type = 'CHARGE'
										AND P.product_no IN (SELECT DISTINCT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP WHERE Yr_Sort = 1)
	WHERE T.Yr_Sort IN (2,3)
		AND T.WOL_No = 'Contract'

SELECT	Company_No				
		, Company_Name				
		, Customer_No				
		, Customer_Name
		, SalesPerson
		, New_Customer
		, Contract_No
		, Contract_Type
		, Expire_Date
		, Yr
		, WO_No
		, WO_Status
		, Service_Date
		, OHS_Days
		, Revenue
		, CASE	WHEN WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
				WHEN WOL_No LIKE 'DAY- 4%' OR WOL_No LIKE 'HDAY- 4%' THEN 2
				WHEN WOL_No LIKE 'DAY- 8%' OR WOL_No LIKE 'HDAY- 8%' THEN 3
				WHEN WOL_No LIKE 'DAY- NUT%' THEN 4
				WHEN WOL_No IN ('Days', 'Rev') THEN 9
				ELSE 5 END AS WOL_Sort
		, CASE	WHEN WOL_No = 'WEEKEND UPCHARGE' THEN 'WK UPCHARGE'
				WHEN WOL_No IN ('ENERGY', 'SAFETY SANI FUEL') THEN 'SAFETY SANI FUEL/ENERGY' 
				WHEN WOL_No IN ('EQUIPMENT', 'PORTACOUNT') THEN 'EQUIPMENT/PCT'
				WHEN  WOL_No = 'MINIMUM'			THEN 'MIN'
				WHEN  WOL_No = 'RESPIRATOR LOAN FEE' THEN 'RESP FEE'
				ELSE WOL_No END AS WOL_No
		, CASE WHEN WOL_No <> 'Contract' THEN '''$''0;(''$''0)' END AS Data_Format
		, Data_Values
FROM #TBL_FINAL
ORDER BY WOL_Sort
		, WOL_No
		, Yr DESC


/*
UPDATE T
SET T.Row_No = R.Row_No
FROM #TBL_TEMP T
	INNER JOIN
		(
			SELECT	Customer_No
					, WO_No
					, ROW_NUMBER() OVER (PARTITION BY Customer_No ORDER BY Service_Date) AS Row_No

			FROM
			(
				SELECT	DISTINCT Customer_No
						, WO_No
						, Service_Date
				FROM #TBL_TEMP
			) D 
		) R ON R.WO_No = T.WO_No

SELECT * FROM #TBL_TEMP
*/

/*
--=============================================================================================================================
-- Get all the Previous Contracts
--=============================================================================================================================
INSERT INTO #TBL_PREV_CONTRACTS
	SELECT DISTINCT T.Customer_No
			, T.Yr - 1 AS PREV_Yr
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND T.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < T.Yr
					THEN T.Contract_No ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_Contract_No
			, T.Yr - 2 AS PREV_PREV_Yr
			, CASE	WHEN NULLIF(CC1.prior_contract_no, '') IS NULL 
					THEN CASE WHEN T.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < T.Yr - 1 THEN T.Contract_No END 
					ELSE NULLIF(CC1.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_PREV_Contract_No
	FROM #TBL_TEMP T
		LEFT OUTER JOIN dbo.Examinetics$Contract CC 
				LEFT OUTER JOIN dbo.Examinetics$Contract CC1 ON CC1.contract_no = CC.prior_contract_no
			ON CC.Contract_No = T.Contract_No COLLATE Latin1_General_100_CI_AS

--=============================================================================================================================
-- Get Charge code pricing for all the Previous Contracts
--=============================================================================================================================
INSERT INTO #TBL_PREV
	SELECT	C.Customer_No
			, C.PREV_Yr AS Yr
			, C.PREV_Contract_No AS Contract_No
			, P.product_no AS WOL_No
			, '$' + CONVERT(VARCHAR(20), CONVERT(INT, P.Price))	AS Data_Values
	FROM #TBL_PREV_CONTRACTS C
		INNER JOIN dbo.Examinetics$Pricing P ON P.contract_no = C.PREV_Contract_No COLLATE Latin1_General_100_CI_AS
										AND P.type = 'CHARGE'
										AND P.product_no IN (SELECT DISTINCT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)

INSERT INTO #TBL_PREV_PREV
	SELECT	C.Customer_No
			, C.PREV_PREV_Yr AS Yr
			, C.PREV_PREV_Contract_No AS Contract_No
			, P.product_no AS WOL_No
			, '$' + CONVERT(VARCHAR(20), CONVERT(INT, P.Price))	AS Current_Values
	FROM #TBL_PREV_CONTRACTS C
		INNER JOIN dbo.Examinetics$Pricing P ON P.contract_no = C.PREV_PREV_Contract_No COLLATE Latin1_General_100_CI_AS
										AND P.type = 'CHARGE'
										AND P.product_no IN (SELECT DISTINCT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)

SELECT * FROM #TBL_PREV

SET @cols = STUFF((SELECT DISTINCT ',' + QUOTENAME(WOL_No) 
            FROM #TBL_TEMP
            FOR XML PATH(''), TYPE
            ).value('.', 'VARCHAR(MAX)'),1,1,'')

SET @query = 'SELECT Company_No	
					, Company_Name	
					, Customer_No	
					, Customer_Name	
					, WO_No			
					, SalesPerson	
					, New_Customer	
					, Contract_No	
					, Row_No		
					, Yr			
					, Service_Date
					, ' + @cols + '
			INTO ##TBL_TY
			FROM
			(
				SELECT	  Company_No	
						, Company_Name	
						, Customer_No	
						, Customer_Name	
						, WO_No			
						, SalesPerson	
						, New_Customer	
						, Contract_No	
						, Row_No		
						, Yr			
						, Service_Date	
						, WOL_No	
						, Data_Values	
				FROM #TBL_TEMP
			) X
			PIVOT (MAX(Data_Values) FOR WOL_No IN (' + @cols + ')) P'

execute(@query)

--SELECT * FROM ##TBL_TY

SET @cols = STUFF((SELECT DISTINCT ',' + QUOTENAME(WOL_No) 
            FROM #TBL_PREV
            FOR XML PATH(''), TYPE
            ).value('.', 'VARCHAR(MAX)'),1,1,'')

SET @query = 'SELECT Customer_No	
					, Contract_No	
					, Row_No		
					, Yr			
					, ' + @cols + '
			INTO ##TBL_PREV
			FROM
			(
				SELECT	Customer_No	
						, Contract_No	
						, 1 AS Row_No		
						, Yr			
						, WOL_No	
						, Data_Values	
				FROM #TBL_PREV
			) X
			PIVOT (MAX(Data_Values) FOR WOL_No IN (' + @cols + ')) P'

execute(@query)

--	SELECT * FROM ##TBL_PREV WHERE Customer_No = '269829'

SET @cols = STUFF((SELECT DISTINCT ',' + QUOTENAME(WOL_No) 
            FROM #TBL_PREV_PREV
            FOR XML PATH(''), TYPE
            ).value('.', 'VARCHAR(MAX)'),1,1,'')

SET @query = 'SELECT Customer_No	
					, Contract_No	
					, Row_No		
					, Yr			
					, ' + @cols + '
			INTO ##TBL_PREV_PREV
			FROM
			(
				SELECT	Customer_No	
						, Contract_No	
						, 1 AS Row_No		
						, Yr			
						, WOL_No	
						, Data_Values	
				FROM #TBL_PREV_PREV
			) X
			PIVOT (MAX(Data_Values) FOR WOL_No IN (' + @cols + ')) P'

execute(@query)

--SELECT * FROM ##TBL_PREV_PREV

SELECT * 
FROM ##TBL_TY A
	LEFT OUTER JOIN ##TBL_PREV B ON B.Customer_No = A.Customer_No
								AND B.Row_No = A.Row_No
	LEFT OUTER JOIN ##TBL_PREV_PREV C ON C.Customer_No = A.Customer_No
								AND C.Row_No = A.Row_No
*/