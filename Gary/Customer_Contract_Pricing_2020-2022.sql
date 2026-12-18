DECLARE @PARM_YR	INT
SET @PARM_YR = 2024

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Products'))
DROP TABLE #TBL_Products;

CREATE TABLE #TBL_Products
(
	Product_Sort	INT
	, Product_No	VARCHAR(30)
	, Active		INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Yr					INT
	, Company_No		VARCHAR(20)
	, Company_name		VARCHAR(50)
	, Customer_No		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, Sales_Person		VARCHAR(50)
	, Contact_Name		VARCHAR(50)
	, Contact_Phone		VARCHAR(50)
	, Contact_Email		VARCHAR(256)
	, Inactive			INT
	, Contract_No		VARCHAR(20)
	, Prior_Contract_No VARCHAR(20)
	, Contract_Type		VARCHAR(20)
	, Contract_Status	VARCHAR(20)
	, Product_Sort		INT
	, Yr_Product_No		VARCHAR(100)
	, Product_No		VARCHAR(50)
	, Price				INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Yr					INT
	, Company_No		VARCHAR(20)
	, Company_name		VARCHAR(50)
	, Customer_No		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, Sales_Person		VARCHAR(50)
	, Contact_Name		VARCHAR(50)
	, Contact_Phone		VARCHAR(50)
	, Contact_Email		VARCHAR(256)
	, Inactive			INT
	, Contract_No		VARCHAR(20)
	, Contract_Type		VARCHAR(20)
	, Contract_Status	VARCHAR(20)
	, Product_Sort		INT
	, Yr_Product_No		VARCHAR(100)
	, Product_No		VARCHAR(50)
	, Price				INT
)

INSERT INTO #TBL_Products
VALUES
  (1, 'HDAY- 4M / 1 OHS', 1)
, (2, 'HDAY- 4M / 2 OHS', 0)
, (3, 'HDAY- 4M / 3 OHS', 1)
, (4, 'HDAY- 6M / 1 OHS', 0)
, (5, 'HDAY- 8M / 1 OHS', 0)
, (6, 'HDAY- 8M / 2 OHS', 0)
, (7, 'HDAY- 8M / 3 OHS', 0)
, (8, 'DAY- 4M / 1 OHS', 1)
, (9, 'DAY- 4M / 2 OHS', 1)
, (10, 'DAY- 4M / 3 OHS', 1)
, (11, 'DAY- 6M / 1 OHS', 0)
, (12, 'DAY- 6M/ 2 OHS', 0)
, (13, 'DAY- 8M / 1 OHS', 1)
, (14, 'DAY- 8M / 2 OHS', 0)
, (15, 'DAY- 8M / 3 OHS', 0)
, (16, 'HDAY- MMP / 3 OHS', 0)
, (17, 'HDAY- MMP / 4 OHS', 1)
, (18, 'HDAY- MMP / 5 OHS', 1)
, (19, 'DAY- MMP / 3 OHS', 1)
, (20, 'DAY- MMP / 4 OHS', 1)
, (21, 'DAY- MMP / 5 OHS', 1)
, (22, 'XRAY MOBILE', 1)
, (23, 'XRAY MOBILE-HALF DAY', 1)
, (24, 'HDAY - 4SALUX / UNIT', 0)
, (25, 'DAY - 4SALUX / CONF', 1)
, (26, 'DAY - 4SALUX / UNIT', 1)
, (27, 'DAY - 6SALUX / CONF', 1)
, (28, 'DAY - 6SALUX / UNIT', 0)
, (29, 'DAY - 8SALUX / CONF', 1)
, (30, 'DAY - 8SALUX / UNIT', 1)
, (31, 'SALUX RENTAL TIER 1', 1)
, (32, 'SALUX RENTAL TIER 2', 1)
, (33, 'SALUX RENTAL TIER 3', 1)
, (34, 'SALUX RENTAL TIER 4', 1)
, (35, 'SALUX RENTAL TIER 5', 1)
, (36, 'SALUX RENTAL TIER 6', 1)
, (37, 'SALUX ADDL LOC  T1', 1)
, (38, 'SALUX ADDL LOC  T2', 1)
, (39, 'SALUX ADDL LOC  T3', 1)
, (40, 'SALUX ADDL LOC  T4', 1)
, (41, 'SALUX ADDL LOC  T5', 1)
, (42, 'SALUX ADDL LOC  T6', 1)
, (43, 'PHYSICIAN FEE', 1)
, (44, '00024', 1)
, (45, 'PLHCP', 0)
, (46, 'SAFETY SANI FUEL', 1)
, (47, 'SURCHARGE ROUTED', 1)
, (48, 'TECH FEE', 1)
, (49, 'TECH FEE SERVICE', 1)

--======================================================================================================
-- Insert this Years pricing
--======================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	@PARM_YR				AS Yr
			, C.[Company No_]		AS Company_No
			, C.[Company Name]		AS Company_name
			, C.No_					AS Customer_No
			, C.Name				AS Customer_Name
			, C.[Salesperson Code]	AS Sales_Person
			, CON.Name				AS Contact_Name
			, CON.[Phone No_]		AS Contact_Phone
			, CON.[E-Mail]			AS Contact_Email
			, c.Inactive			AS Inactive
			, C1.contract_no		AS Contract_No
			, C1.prior_contract_no	AS Prior_Contract_No
			, C1.contract_type		AS Contract_Type
			, C1.contract_status	AS Contract_Status
			, T.Product_Sort		AS Product_Sort
			, CONVERT(VARCHAR(4), @PARM_YR) + '_' + P.product_no AS Yr_Product_No
			, P.product_no			AS Product_No
			, CONVERT(INT, MAX(P.Price)) AS Price
	FROM EXM_NAVISION.dbo.Examinetics$Contact C
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = C.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract C1 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P 
						INNER JOIN #TBL_Products T ON T.Product_No = P.product_no COLLATE Latin1_General_100_CI_AS
												AND T.Active = 1
					ON P.contract_no = C1.contract_no
						and (P.type = 'CHARGE' OR (P.Type = 'TEST' AND P.Price > 0 AND P.product_no = '1810'))
			ON C1.customer_no = C.No_
	WHERE (YEAR(C1.start_date) = @PARM_YR OR YEAR(C1.END_date) = @PARM_YR)
		AND C1.contract_status = 'ACTIVE'
		AND C.[Company No_] <> '100000'
		AND C.Inactive = 0
		and c.[Company No_] = '103410'
	GROUP BY C.[Company No_]		
			, C.[Company Name]		
			, C.No_					
			, C.Name				
			, C.[Salesperson Code]	
			, CON.Name				
			, CON.[Phone No_]		
			, CON.[E-Mail]			
			, C.Inactive
			, C1.contract_no	
			, C1.prior_contract_no
			, C1.contract_type
			, c1.contract_status
			, T.Product_Sort
			, P.product_no

--select * from #TBL_TEMP

--======================================================================================================
-- Insert next Years pricing
--======================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	T.Yr + 1 AS Yr					
			, T.Company_No		
			, T.Company_name		
			, T.Customer_No		
			, T.Customer_Name		
			, T.Sales_Person		
			, T.Contact_Name		
			, T.Contact_Phone		
			, T.Contact_Email		
			, T.Inactive			
			, T.Contract_No		
			, T.Prior_Contract_No 
			, T.Contract_Type		
			, T.Contract_Status	
			, T.Product_Sort
			, REPLACE(T.Yr_Product_No, CONVERT(VARCHAR(4), @PARM_YR), CONVERT(VARCHAR(4), @PARM_YR + 1)) AS Yr_Product_No
			, T.Product_No		
			, CONVERT(INT, PMT.New_Price) AS Price
	FROM #TBL_TEMP T
		LEFT OUTER JOIN
			(
				SELECT	P.contract_no	AS Contract_No
							, P.product_no AS Product_No
							, P.New_Price
				FROM MIS_Reports.dbo.PMT_ResultReview P
					INNER JOIN
						(
							SELECT	contract_no
									, product_no
									, MAX(New_Price) AS MAX_New_Price
							FROM MIS_Reports.dbo.PMT_ResultReview
							GROUP BY contract_no
									, product_no
						) M ON M.contract_no = P.contract_no
							AND M.product_no = P.product_no
							AND M.MAX_New_Price = P.New_Price
				WHERE LogID = (SELECT MAX(ID) FROM  MIS_Reports.dbo.PMT_ReviewLog WHERE isLatest = 1)
					AND Product_Type = 'CHARGE'
			) PMT ON PMT.contract_no = T.Contract_No
				AND PMT.Product_No = T.Product_No

--======================================================================================================
-- Insert last Years pricing
--======================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	X.Yr
			, X.Company_No
			, X.Company_name
			, X.Customer_No
			, X.Customer_Name
			, X.Sales_Person	
			, X.Contact_Name	
			, X.Contact_Phone
			, X.Contact_Email
			, X.Inactive
			, X.Contract_No
			, X.Prior_Contract_No
			, X.Contract_Type
			, X.Contract_Status
			, x.Product_Sort
			, CONVERT(VARCHAR(4), X.Yr) + '_' + X.Product_No AS Yr_Product_No
			, X.Product_No
			, X.Price
	FROM
	(
		SELECT	@PARM_YR - 1			AS Yr		
				, C.[Company No_]		AS Company_No
				, C.[Company Name]		AS Company_name
				, C.No_					AS Customer_No
				, C.Name				AS Customer_Name
				, C.[Salesperson Code]	AS Sales_Person
				, CON.Name				AS Contact_Name
				, CON.[Phone No_]		AS Contact_Phone
				, CON.[E-Mail]			AS Contact_Email
				, C.Inactive			AS Inactive
				, C1.contract_no		AS Contract_No
				, C1.prior_contract_no	AS Prior_Contract_No
				, C1.contract_type		AS Contract_Type
				, C1.contract_status	AS Contract_Status
				, TP.Product_Sort		AS Product_Sort
				, CASE WHEN P.product_no in ('TECH FEE', 'TECH FEE AWAY', 'TECH FEE HOME') then 'TECH FEE' 
						WHEN P.product_no in ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
						WHEN P.product_no in ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
						WHEN P.product_no in ('ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
						ELSE P.product_no END AS Product_no
				, CONVERT(INT, MAX(P.Price)) AS Price
		FROM EXM_NAVISION.dbo.Examinetics$Contact c
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact con on CON.No_ = CUS.[Site Contact No_]
				ON CUS.No_ = C.No_
			INNER JOIN #TBL_TEMP T 
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract C1 
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P 
						INNER JOIN #TBL_Products TP ON TP.Product_No = P.product_no COLLATE Latin1_General_100_CI_AS
												AND TP.Active = 1
					ON P.contract_no = C1.contract_no
						and (P.type = 'CHARGE' OR (P.Type = 'TEST' AND P.Price > 0 AND P.product_no = '1810'))
					ON C1.contract_no = T.Prior_Contract_No COLLATE Latin1_General_100_CI_AS
				ON T.Customer_No = c.No_ COLLATE Latin1_General_100_CI_AS
					AND T.Yr = @PARM_YR
		GROUP BY C.[Company No_]		
				, C.[Company Name]		
				, C.No_					
				, C.Name				
				, C.[Salesperson Code]	
				, CON.Name				
				, CON.[Phone No_]		
				, CON.[E-Mail]			
				, C.Inactive
				, C1.contract_no
				, C1.prior_contract_no 
				, C1.contract_type
				, C1.contract_status
				, TP.Product_Sort
				, CASE	WHEN P.product_no in ('TECH FEE', 'TECH FEE AWAY', 'TECH FEE HOME') then 'TECH FEE' 
						WHEN P.product_no in ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
						WHEN P.product_no in ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
						WHEN P.product_no in ('ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
						ELSE P.product_no END
	) X
	WHERE X.Product_No IN (SELECT Product_No COLLATE Latin1_General_100_CI_AS FROM #TBL_Products WHERE Active = 1)	

--======================================================================================================
-- Insert TWO AGO Years pricing
--======================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	X.Yr
			, X.Company_No
			, X.Company_name
			, X.Customer_No
			, X.Customer_Name
			, X.Sales_Person	
			, X.Contact_Name	
			, X.Contact_Phone
			, X.Contact_Email
			, X.Inactive
			, X.Contract_No
			, X.Prior_Contract_No
			, X.Contract_Type
			, X.Contract_Status
			, X.Product_Sort
			, CONVERT(VARCHAR(4), X.Yr) + '_' + X.Product_No AS Yr_Product_No
			, X.Product_No
			, X.Price
	FROM
	(
		SELECT	@PARM_YR - 2			AS Yr
				, C.[Company No_]		AS Company_No
				, C.[Company Name]		AS Company_name
				, C.No_					AS Customer_No
				, C.Name				AS Customer_Name
				, C.[Salesperson Code]	AS Sales_Person
				, CON.Name				AS Contact_Name
				, CON.[Phone No_]		AS Contact_Phone
				, CON.[E-Mail]			AS Contact_Email
				, C.Inactive			AS Inactive
				, C1.contract_no		AS Contract_No
				, C1.prior_contract_no	AS Prior_Contract_No
				, C1.contract_type		AS Contract_Type
				, C1.contract_status	AS Contract_Status
				, TP.Product_Sort		AS Product_Sort
				, CASE WHEN P.product_no in ('TECH FEE', 'TECH FEE AWAY', 'TECH FEE HOME') then 'TECH FEE' 
						WHEN P.product_no in ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
						WHEN P.product_no in ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
						WHEN P.product_no in ('ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
						ELSE P.product_no END AS Product_No
				, CONVERT(INT, MAX(P.Price)) AS Price
		FROM EXM_NAVISION.dbo.Examinetics$Contact C
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact con on CON.No_ = CUS.[Site Contact No_]
				on CUS.No_ = C.No_
			INNER JOIN #TBL_TEMP T 
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract C1 
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Pricing p 
								INNER JOIN #TBL_Products TP ON TP.Product_No = P.product_no COLLATE Latin1_General_100_CI_AS
															AND TP.Active = 1
							ON P.contract_no = C1.contract_no
								AND (P.type = 'CHARGE' OR (P.Type = 'TEST' AND P.Price > 0 AND P.product_no = '1810'))
					ON C1.contract_no = T.Prior_Contract_No COLLATE Latin1_General_100_CI_AS
				ON T.Customer_No = c.No_ COLLATE Latin1_General_100_CI_AS
					AND T.Yr = @PARM_YR - 1
		GROUP BY C.[Company No_]		
				, C.[Company Name]		
				, C.No_					
				, C.Name				
				, C.[Salesperson Code]	
				, CON.Name				
				, CON.[Phone No_]		
				, CON.[E-Mail]			
				, C.Inactive
				, C1.contract_no
				, C1.prior_contract_no
				, C1.contract_type
				, c1.contract_status
				, TP.Product_Sort
				, CASE	WHEN P.product_no in ('TECH FEE', 'TECH FEE AWAY', 'TECH FEE HOME') then 'TECH FEE' 
						WHEN P.product_no in ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
						WHEN P.product_no in ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
						WHEN P.product_no in ('ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
						ELSE P.product_no END
	) X
	WHERE X.Product_No IN (SELECT Product_No COLLATE Latin1_General_100_CI_AS FROM #TBL_Products WHERE Active = 1)	

INSERT INTO #TBL_FINAL
	SELECT	T.Yr				
			, T.Company_No	
			, T.Company_name	
			, T.Customer_No	
			, T.Customer_Name	
			, T.Sales_Person	
			, T.Contact_Name	
			, T.Contact_Phone	
			, T.Contact_Email	
			, T.Inactive		
			, T.Contract_No	
			, T.Contract_Type
			, T.Contract_Status
			, T.Product_Sort
			, T.Yr_Product_No	
			, T.Product_No	
			, T.Price
	FROM #TBL_TEMP T
		INNER JOIN
			(
				SELECT	Company_No
						, Customer_No
						, MAX(Contract_No) AS MAX_Contract_No
				FROM #TBL_TEMP
				GROUP BY Company_No
						, Customer_No
			) M ON M.Company_No = T.Company_No
				AND M.Customer_No = T.Customer_No
				AND M.MAX_Contract_No = T.Contract_No
--select distinct Yr_Product_No from #TBL_FINAL where Yr = 2022
/*
SELECT	Company_No
		, Company_name
		, Customer_No
		, Customer_Name
		, Sales_Person	
		, Contact_Name	
		, Contact_Phone
		, Contact_Email
		, Contract_No
		, Contract_Type
		, Contract_Status
		, [2023_DAY- 4M / 1 OHS]
		, [2022_DAY- 4M / 1 OHS]
		, [2021_DAY- 4M / 1 OHS]
		, [2020_DAY- 4M / 1 OHS]

		, [2023_DAY- 8M / 1 OHS]
		, [2022_DAY- 8M / 1 OHS]
		, [2021_DAY- 8M / 1 OHS]
		, [2020_DAY- 8M / 1 OHS]
		, [2023_DAY- MMP / 3 OHS]
		, [2022_DAY- MMP / 3 OHS]
		, [2021_DAY- MMP / 3 OHS]
		, [2020_DAY- MMP / 3 OHS]
		, [2023_DAY- MMP / 4 OHS]
		, [2022_DAY- MMP / 4 OHS]
		, [2021_DAY- MMP / 4 OHS]
		, [2020_DAY- MMP / 4 OHS]
		, [2023_DAY- MMP / 5 OHS]
		, [2022_DAY- MMP / 5 OHS]
		, [2021_DAY- MMP / 5 OHS]
		, [2020_DAY- MMP / 5 OHS]
		--, [2023_DAY- MMP / 6 OHS]
		--, [2022_DAY- MMP / 6 OHS]
		--, [2021_DAY- MMP / 6 OHS]
		--, [2020_DAY- MMP / 6 OHS]
		, [2023_HDAY- 4M / 1 OHS]
		, [2022_HDAY- 4M / 1 OHS]
		, [2021_HDAY- 4M / 1 OHS]
		, [2020_HDAY- 4M / 1 OHS]
		, [2023_HDAY- 8M / 1 OHS]
		, [2022_HDAY- 8M / 1 OHS]
		, [2021_HDAY- 8M / 1 OHS]
		, [2020_HDAY- 8M / 1 OHS]
		--, [2023_HDAY- MMP / 3 OHS]
		--, [2022_HDAY- MMP / 3 OHS]
		--, [2021_HDAY- MMP / 3 OHS]
		--, [2020_HDAY- MMP / 3 OHS]
		, [2023_HDAY- MMP / 5 OHS]
		, [2022_HDAY- MMP / 5 OHS]
		, [2021_HDAY- MMP / 5 OHS]
		, [2020_HDAY- MMP / 5 OHS]
		--, [2023_HDAY- MMP / 6 OHS]
		--, [2022_HDAY- MMP / 6 OHS]
		--, [2021_HDAY- MMP / 6 OHS]
		--, [2020_HDAY- MMP / 6 OHS]
		, [2023_PHYSICIAN FEE]
		, [2022_PHYSICIAN FEE]
		, [2021_PHYSICIAN FEE]
		, [2020_PHYSICIAN FEE]
		, [2023_SAFETY SANI FUEL]
		, [2022_SAFETY SANI FUEL]
		, [2021_SAFETY SANI FUEL]
		, [2020_SAFETY SANI FUEL]
		, [2023_TECH FEE]
		, [2022_TECH FEE]
		, [2021_TECH FEE]
		, [2020_TECH FEE]
		, [2023_XRAY MOBILE]
		, [2022_XRAY MOBILE]
		, [2021_XRAY MOBILE]
		, [2020_XRAY MOBILE]
FROM
(

	SELECT	DISTINCT T.Company_No
			, T.Company_name
			, T.Customer_No
			, T.Customer_Name
			, T.Sales_Person	
			, T.Contact_Name	
			, T.Contact_Phone
			, T.Contact_Email
			, T.Contract_No
			, T.Contract_Type
			, T.Contract_Status
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_DAY- 4M / 1 OHS') AS [2023_DAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_DAY- 4M / 1 OHS') AS [2022_DAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_DAY- 4M / 1 OHS') AS [2021_DAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_DAY- 4M / 1 OHS') AS [2020_DAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_DAY- 8M / 1 OHS') AS [2023_DAY- 8M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_DAY- 8M / 1 OHS') AS [2022_DAY- 8M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_DAY- 8M / 1 OHS') AS [2021_DAY- 8M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_DAY- 8M / 1 OHS') AS [2020_DAY- 8M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_DAY- MMP / 3 OHS') AS [2023_DAY- MMP / 3 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_DAY- MMP / 3 OHS') AS [2022_DAY- MMP / 3 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_DAY- MMP / 3 OHS') AS [2021_DAY- MMP / 3 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_DAY- MMP / 3 OHS') AS [2020_DAY- MMP / 3 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_DAY- MMP / 4 OHS') AS [2023_DAY- MMP / 4 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_DAY- MMP / 4 OHS') AS [2022_DAY- MMP / 4 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_DAY- MMP / 4 OHS') AS [2021_DAY- MMP / 4 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_DAY- MMP / 4 OHS') AS [2020_DAY- MMP / 4 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_DAY- MMP / 5 OHS') AS [2023_DAY- MMP / 5 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_DAY- MMP / 5 OHS') AS [2022_DAY- MMP / 5 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_DAY- MMP / 5 OHS') AS [2021_DAY- MMP / 5 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_DAY- MMP / 5 OHS') AS [2020_DAY- MMP / 5 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_DAY- MMP / 6 OHS') AS [2023_DAY- MMP / 6 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_DAY- MMP / 6 OHS') AS [2022_DAY- MMP / 6 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_DAY- MMP / 6 OHS') AS [2021_DAY- MMP / 6 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_DAY- MMP / 6 OHS') AS [2020_DAY- MMP / 6 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_HDAY- 4M / 1 OHS') AS [2023_HDAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_HDAY- 4M / 1 OHS') AS [2022_HDAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_HDAY- 4M / 1 OHS') AS [2021_HDAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_HDAY- 4M / 1 OHS') AS [2020_HDAY- 4M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_HDAY- 8M / 1 OHS') AS [2023_HDAY- 8M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_HDAY- 8M / 1 OHS') AS [2022_HDAY- 8M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_HDAY- 8M / 1 OHS') AS [2021_HDAY- 8M / 1 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_HDAY- 8M / 1 OHS') AS [2020_HDAY- 8M / 1 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_HDAY- MMP / 3 OHS') AS [2023_HDAY- MMP / 3 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_HDAY- MMP / 3 OHS') AS [2022_HDAY- MMP / 3 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_HDAY- MMP / 3 OHS') AS [2021_HDAY- MMP / 3 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_HDAY- MMP / 3 OHS') AS [2020_HDAY- MMP / 3 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_HDAY- MMP / 5 OHS') AS [2023_HDAY- MMP / 5 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_HDAY- MMP / 5 OHS') AS [2022_HDAY- MMP / 5 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_HDAY- MMP / 5 OHS') AS [2021_HDAY- MMP / 5 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_HDAY- MMP / 5 OHS') AS [2020_HDAY- MMP / 5 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_HDAY- MMP / 6 OHS') AS [2023_HDAY- MMP / 6 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_HDAY- MMP / 6 OHS') AS [2022_HDAY- MMP / 6 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_HDAY- MMP / 6 OHS') AS [2021_HDAY- MMP / 6 OHS]
			--, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_HDAY- MMP / 6 OHS') AS [2020_HDAY- MMP / 6 OHS]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_PHYSICIAN FEE')		AS [2023_PHYSICIAN FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_PHYSICIAN FEE')		AS [2022_PHYSICIAN FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_PHYSICIAN FEE')		AS [2021_PHYSICIAN FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_PHYSICIAN FEE')		AS [2020_PHYSICIAN FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_SAFETY SANI FUEL')	AS [2023_SAFETY SANI FUEL]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_SAFETY SANI FUEL')	AS [2022_SAFETY SANI FUEL]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_SAFETY SANI FUEL')	AS [2021_SAFETY SANI FUEL]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_SAFETY SANI FUEL')	AS [2020_SAFETY SANI FUEL]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_TECH FEE')			AS [2023_TECH FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_TECH FEE')			AS [2022_TECH FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_TECH FEE')			AS [2021_TECH FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_TECH FEE')			AS [2020_TECH FEE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2023_XRAY MOBILE')			AS [2023_XRAY MOBILE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2022_XRAY MOBILE')			AS [2022_XRAY MOBILE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2021_XRAY MOBILE')			AS [2021_XRAY MOBILE]
			, (SELECT CONVERT(VARCHAR(10), Price) FROM #TBL_FINAL WHERE Customer_No = T.Customer_No AND Yr_Product_No = '2020_XRAY MOBILE')			AS [2020_XRAY MOBILE]
	FROM #TBL_FINAL T
	WHERE T.Yr = @PARM_YR
--) X
--ORDER BY Company_name, Customer_Name
*/

/*
select	Company_No
		, Company_name
		, Customer_No
		, Customer_Name
		, Sales_Person	
		, Contact_Name	
		, Contact_Phone
		, Contact_Email
		, Yr
		, Contract_No
		, Contract_Type
		--, MAX([2022_DAY- 4M / 1 OHS]	) AS [2022_DAY- 4M / 1 OHS]
		--, MAX([2021_DAY- 4M / 1 OHS]	) AS [2021_DAY- 4M / 1 OHS]
		--, MAX([2020_DAY- 4M / 1 OHS]	) AS [2020_DAY- 4M / 1 OHS]
		--, MAX([2022_DAY- 8M / 1 OHS]	) AS [2022_DAY- 8M / 1 OHS]
		--, MAX([2021_DAY- 8M / 1 OHS]	) AS [2021_DAY- 8M / 1 OHS]
		--, MAX([2020_DAY- 8M / 1 OHS]	) AS [2020_DAY- 8M / 1 OHS]
		--, MAX([2022_DAY- MMP / 3 OHS]	) AS [2022_DAY- MMP / 3 OHS]
		--, MAX([2021_DAY- MMP / 3 OHS]	) AS [2021_DAY- MMP / 3 OHS]
		--, MAX([2020_DAY- MMP / 3 OHS]	) AS [2020_DAY- MMP / 3 OHS]
		--, MAX([2022_DAY- MMP / 4 OHS]	) AS [2022_DAY- MMP / 4 OHS]
		--, MAX([2021_DAY- MMP / 4 OHS]	) AS [2021_DAY- MMP / 4 OHS]
		--, MAX([2020_DAY- MMP / 4 OHS]	) AS [2020_DAY- MMP / 4 OHS]
		--, MAX([2022_DAY- MMP / 5 OHS]	) AS [2022_DAY- MMP / 5 OHS]
		--, MAX([2021_DAY- MMP / 5 OHS]	) AS [2021_DAY- MMP / 5 OHS]
		--, MAX([2020_DAY- MMP / 5 OHS]	) AS [2020_DAY- MMP / 5 OHS]
		--, MAX([2022_DAY- MMP / 6 OHS]	) AS [2022_DAY- MMP / 6 OHS]
		--, MAX([2021_DAY- MMP / 6 OHS]	) AS [2021_DAY- MMP / 6 OHS]
		--, MAX([2020_DAY- MMP / 6 OHS]	) AS [2020_DAY- MMP / 6 OHS]
		--, MAX([2022_HDAY- 4M / 1 OHS]	) AS [2022_HDAY- 4M / 1 OHS]
		--, MAX([2021_HDAY- 4M / 1 OHS]	) AS [2021_HDAY- 4M / 1 OHS]
		--, MAX([2020_HDAY- 4M / 1 OHS]	) AS [2020_HDAY- 4M / 1 OHS]
		--, MAX([2022_HDAY- 8M / 1 OHS]	) AS [2022_HDAY- 8M / 1 OHS]
		--, MAX([2021_HDAY- 8M / 1 OHS]	) AS [2021_HDAY- 8M / 1 OHS]
		--, MAX([2020_HDAY- 8M / 1 OHS]	) AS [2020_HDAY- 8M / 1 OHS]
		--, MAX([2022_HDAY- MMP / 3 OHS]	) AS [2022_HDAY- MMP / 3 OHS]
		--, MAX([2021_HDAY- MMP / 3 OHS]	) AS [2021_HDAY- MMP / 3 OHS]
		--, MAX([2020_HDAY- MMP / 3 OHS]	) AS [2020_HDAY- MMP / 3 OHS]
		--, MAX([2022_HDAY- MMP / 5 OHS]	) AS [2022_HDAY- MMP / 5 OHS]
		--, MAX([2021_HDAY- MMP / 5 OHS]	) AS [2021_HDAY- MMP / 5 OHS]
		--, MAX([2020_HDAY- MMP / 5 OHS]	) AS [2020_HDAY- MMP / 5 OHS]
		--, MAX([2022_HDAY- MMP / 6 OHS]	) AS [2022_HDAY- MMP / 6 OHS]
		--, MAX([2021_HDAY- MMP / 6 OHS]	) AS [2021_HDAY- MMP / 6 OHS]
		--, MAX([2020_HDAY- MMP / 6 OHS]	) AS [2020_HDAY- MMP / 6 OHS]
		--, MAX([2022_PHYSICIAN FEE]		) AS [2022_PHYSICIAN FEE]
		--, MAX([2021_PHYSICIAN FEE]		) AS [2021_PHYSICIAN FEE]
		--, MAX([2020_PHYSICIAN FEE]		) AS [2020_PHYSICIAN FEE]
		--, MAX([2022_SAFETY SANI FUEL]	) AS [2022_SAFETY SANI FUEL]
		--, MAX([2021_SAFETY SANI FUEL]	) AS [2021_SAFETY SANI FUEL]
		--, MAX([2020_SAFETY SANI FUEL]	) AS [2020_SAFETY SANI FUEL]
		--, MAX([2022_TECH FEE]			) AS [2022_TECH FEE]
		--, MAX([2021_TECH FEE]			) AS [2021_TECH FEE]
		--, MAX([2020_TECH FEE]			) AS [2020_TECH FEE]
		--, MAX([2022_XRAY MOBILE]		) AS [2022_XRAY MOBILE]
		--, MAX([2021_XRAY MOBILE]		) AS [2021_XRAY MOBILE]
		--, MAX([2020_XRAY MOBILE]		) AS [2020_XRAY MOBILE]
FROM #TBL_FINAL T
--PIVOT(SUM(Price) FOR Yr_Product_No IN (SELECT DISTINCT '[' + Yr_Product_No + ']' FROM #TBL_FINAL)) p
GROUP BY Company_No
		, Company_name
		, Customer_No
		, Customer_Name
		, Sales_Person	
		, Contact_Name	
		, Contact_Phone
		, Contact_Email
		, Yr
		, Contract_No
		, Contract_Type

order by Company_name, Customer_Name, Yr desc
*/

DECLARE @idList varchar(max)
SET @idList  = (SELECT STUFF((SELECT ',' + '[' + CONVERT(VARCHAR(4), C.Yr) + '_' + A.Product_No + ']'
					FROM #TBL_Products A
						CROSS JOIN
							(
								SELECT DISTINCT Yr
								FROM #TBL_TEMP
							) C
					ORDER BY A.Product_Sort, C.Yr DESC
					FOR XML PATH('')),1,1,'')) 

--select @idList

DECLARE @sqlToRun varchar(MAX)
SET @sqlToRun = 'SELECT	*
FROM
(
	SELECT	Company_No
			, Company_name
			, Customer_No
			, Customer_Name
			, Sales_Person	
			, Contact_Name	
			, Contact_Phone
			, Contact_Email
			, Contract_No
			, Contract_Type
			, Yr_Product_No
			, Price
	FROM #TBL_FINAL
) SRC
PIVOT(SUM(Price) FOR Yr_Product_No IN (' + @idList + ')) PVT
ORDER BY Company_name, Customer_Name'

EXEC (@sqlToRun)

