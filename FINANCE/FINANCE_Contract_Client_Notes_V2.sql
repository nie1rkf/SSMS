IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PRODUCT_SORT'))
DROP TABLE #TBL_PRODUCT_SORT;

CREATE TABLE #TBL_PRODUCT_SORT
(
	Product_Sort	INT
	, Product_No	VARCHAR(30)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CTE'))
DROP TABLE #TBL_CTE;

CREATE TABLE #TBL_CTE
(
	Yr	INT
)

IF EXISTS (	SELECT * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U') 
				AND O.id = object_id(N'tempdb..#TBL_REVENUE'))
DROP TABLE #TBL_REVENUE;

CREATE TABLE #TBL_REVENUE
(
	Customer_No VARCHAR(12)
	, [4] INT
	, [3] INT
	, [2] INT
	, [1] INT
	, [0] INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(30)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(50)
	, Contact_Name			VARCHAR(50)
	, Contact_Phone			VARCHAR(30)
	, Contact_Email			VARCHAR(80)
	, Contract_No			VARCHAR(20)
	, Prior_Contract_No		VARCHAR(20)
	, Current_Pricing_Start	DATETIME
	, Current_Pricing_End	DATETIME
	, Contract_Next_Yr		VARCHAR(20)
	, End_Date_Next_Yr		DATETIME
	, Pricing_Change_Target	DATETIME
	, Contract_Type			VARCHAR(20)
	, Price_Increase		VARCHAR(20)
	, Contract_Status		VARCHAR(20)
	, Special_Invoicing		INT
	, Salesperson			VARCHAR(30)
	, FinanceNote			VARCHAR(8000)
	, SalesNote				VARCHAR(8000)
	, Yr					INT
	, Product_Sort			INT
	, Product_No			VARCHAR(30)
	, Contract_Price		DEC(10,2)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Customers'))
DROP TABLE #TBL_Customers;

CREATE TABLE #TBL_Customers
(
	Customer_No	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_HIERARCHY'))
DROP TABLE #TBL_HIERARCHY;

CREATE TABLE #TBL_HIERARCHY
(
	HIERARCHY	VARCHAR(100)
	, [0]		INT
	, [1]		INT
	, [2]		INT
	, [3]		INT
	, [4]		INT
)

INSERT INTO #TBL_PRODUCT_SORT
	VALUES
	 (1, 'DAY- 4M / 1 OHS')
	, (2, 'DAY- 4M / 2 OHS')
	, (3, 'DAY- 4M / 3 OHS')
	, (4, 'HDAY- 4M / 1 OHS')
	, (5, 'HDAY- 4M / 3 OHS')
	, (6, 'DAY- 8M / 1 OHS')
	, (7, 'DAY- MMP / 4 OHS')
	, (8, 'DAY- MMP / 5 OHS')
	, (9, 'DAY- 4SALUX / CONF')
	, (10, 'DAY- 4SALUX / UNIT')
	, (11, 'DAY- 6SALUX / CONF')
	, (12, 'DAY- 8SALUX / CONF')
	, (13, 'DAY- 8SALUX / UNIT')
	, (14, 'XRAY MOBILE')
	, (15, 'PHYSICIAN FEE')
	, (16, 'PLHCP')
	, (17, 'SAFETY SANI FUEL')
	, (18, 'SURCHARGE ROUTED')
	, (19, 'TECH FEE')
	, (20, 'TECH FEE SERVICE')
	, (21, '00024')
	, (22, 'SALUX RENTAL TIER 1')
	, (23, 'SALUX RENTAL TIER 2')
	, (24, 'SALUX RENTAL TIER 3')
	, (25, 'SALUX RENTAL TIER 4')
	, (26, 'SALUX RENTAL TIER 5')
	, (27, 'SALUX RENTAL TIER 6')
	, (28, 'SALUX TIER 200')
	, (29, 'SALUX TIER 400')
	, (30, 'SALUX RENTAL DVC T1')
	, (31, 'SALUX RENTAL DVC T2')
	, (32, 'SALUX RENTAL DVC T3')
	, (33, 'SALUX RENTAL DVC T4')
	, (34, 'SALUX RENTAL DVC T5')
	, (35, 'SALUX ADDL LOC  T1')
	, (36, 'SALUX ADDL LOC  T2')
	, (37, 'SALUX ADDL LOC  T3')
	, (38, 'SALUX ADDL LOC  T4')
	, (39, 'SALUX ADDL LOC  T5')
	, (40, 'SALUX ADDL LOC  T6')
	, (41, 'SALUX ADDL LOC T200')
	, (42, 'SALUX ADDL LOC T400')

--==========================================================================================================
-- Create Revenue for the last five years dynamically
--==========================================================================================================
DECLARE @YrColumns VARCHAR(8000)
DECLARE @SQLquery VARCHAR(MAX)

;WITH CTE
AS
(
	
	SELECT YEAR(GETDATE()) AS Yr

	UNION ALL
	SELECT Yr - 1 AS Yr
	FROM CTE
	WHERE Yr - 1 > YEAR(GETDATE()) - 5
)

INSERT INTO #TBL_CTE
	SELECT Yr FROM CTE

SET @YrColumns = STUFF((SELECT DISTINCT ',' + QUOTENAME(Yr) 
						FROM #TBL_CTE
						FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'),1,1,'')

SET @SQLquery = 'SELECT	Customer_No, ' + @YrColumns
				+ ' FROM
					(
						SELECT	WOH.[Customer No_] AS Customer_No
								, YEAR(S.Service_Start_Date) AS Yr
								, CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) AS RPR_Revenue		
						FROM dbo.[Examinetics$Work Order Header] WOH
							INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_ 
						WHERE S.Service_Date > ''1/1/2019''
							AND S.WO_Status NOT IN (''CANCELLED'', ''LOST'', ''OPEN'', ''VERBAL'', ''REQUESTED'')
							AND WOH.[Customer No_]  NOT IN (''100000'', ''100001'', ''100011'', ''100012'', ''100026'', ''100031'', ''100032'')
						GROUP BY WOH.[Customer No_]
								, YEAR(S.Service_Start_Date)
					) X 
					PIVOT (SUM(RPR_Revenue) FOR Yr IN (' + @YrColumns + ')) P'

INSERT INTO #TBL_REVENUE
	EXECUTE (@SQLquery)

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, CTR.customer_no		AS Customer_No
			, C.Name				AS Customer_Name
			, CON.Name				AS Contact_Name
			, CON.[Phone No_]		AS Contact_Phone
			, CON.[E-Mail]			AS Contact_Email
			, CTR.contract_no		AS Contract_No
			, NULLIF(CTR.prior_contract_no, '')	AS Prior_Contract_No
			, CTR.start_date		AS Current_Pricing_Start
			, CTR.end_date			AS Current_Pricing_End
			, CTRNEW.contract_no	AS Contract_Next_Yr
			, CTRNEW.end_date		AS End_Date_Next_Yr
			, NULLIF(CTR.pricing_change_target_date, '17530101') AS Pricing_Change_Target
			, CTR.contract_type		AS Contract_Type
			, CTR.price_increase	AS Price_Increase
			, CTR.contract_status	AS Contract_Status
			, CUST.special_invoicing AS Special_Invoicing
			, CTR.salesperson		AS Salesperson
			, COM.Comment			AS FinanceNote
			, SALES.Comment			AS SalesNote
			, YEAR(GETDATE())		AS Yr
			, S.Product_Sort		AS Product_Sort
			, CASE	WHEN P.product_no = '00024'
					THEN 'RespCLR-Online'
					ELSE P.product_no END AS Product_No
			, CONVERT(DEC(10, 2), P.price) AS Contract_Price
	FROM dbo.Examinetics$Contract CTR
		LEFT OUTER JOIN dbo.Examinetics$Contract CTRNEW ON CTRNEW.prior_contract_no = CTR.contract_no
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
		INNER JOIN dbo.Examinetics$Customer CUST 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact con on CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = CTR.customer_no
		INNER JOIN dbo.Examinetics$Pricing P 
				INNER JOIN #TBL_PRODUCT_SORT S ON S.Product_No = P.product_no COLLATE Latin1_General_100_CI_AS
			ON P.contract_no = CTR.contract_no
				AND P.product_no IN ('DAY- 4M / 1 OHS', 'DAY- 4M / 2 OHS', 'DAY- 4M / 3 OHS'
									/*, 'DAY- 6M / 1 OHS', 'DAY- 6M/ 2 OHS'*/
									, 'DAY- 8M / 1 OHS'/*, 'DAY- 8M / 2 OHS', 'DAY- 8M / 3 OHS'*/
									, 'HDAY- 4M / 1 OHS'/*, 'HDAY- 4M / 2 OHS'*/, 'HDAY- 4M / 3 OHS'
									/*, 'HDAY- 6M / 1 OHS'*/
									/*, 'HDAY- 8M / 1 OHS', 'HDAY- 8M / 2 OHS', 'HDAY- 8M / 3 OHS'*/
									/*, 'DAY- MMP / 3 OHS'*/, 'DAY- MMP / 4 OHS', 'DAY- MMP / 5 OHS'/*, 'DAY- MMP / 6 OHS'*/
									/*, 'HDAY- MMP / 3 OHS', 'HDAY- MMP / 4 OHS', 'HDAY- MMP / 5 OHS', 'HDAY- MMP / 6 OHS'*/
									, 'XRAY MOBILE'/*, 'XRAY MOBILE-HALF DAY'*/
									, 'PHYSICIAN FEE', 'PLHCP', 'SAFETY SANI FUEL', 'TECH FEE'
									, 'DAY- 4SALUX / CONF', 'DAY- 4SALUX / UNIT', 'DAY- 6SALUX / CONF'/*, 'DAY - 6SALUX / UNIT'*/, 'DAY- 8SALUX / CONF', 'DAY- 8SALUX / UNIT'
									/*, 'HDAY - 4SALUX / UNIT'*/
									, 'TECH FEE SERVICE', 'SURCHARGE ROUTED'
									, 'SALUX RENTAL TIER 1', 'SALUX RENTAL TIER 2', 'SALUX RENTAL TIER 3', 'SALUX RENTAL TIER 4', 'SALUX RENTAL TIER 5', 'SALUX RENTAL TIER 6'
									, 'SALUX TIER 200', 'SALUX TIER 400'
									, 'SALUX RENTAL DVC T1', 'SALUX RENTAL DVC T2', 'SALUX RENTAL DVC T3', 'SALUX RENTAL DVC T4', 'SALUX RENTAL DVC T5'
									, 'SALUX ADDL LOC  T1', 'SALUX ADDL LOC  T2', 'SALUX ADDL LOC  T3', 'SALUX ADDL LOC  T4', 'SALUX ADDL LOC  T5', 'SALUX ADDL LOC  T6'
									, 'SALUX ADDL LOC T200', 'SALUX ADDL LOC T400'/*, 'SALUX ADDL LOC T999'*/
									, '00024')
		LEFT OUTER JOIN dbo.[Examinetics$Comment Line] COM
				INNER JOIN
					(
						SELECT	No_ AS Customer_No
								, MAX(Date) AS MAX_DTE
						FROM dbo.[Examinetics$Comment Line]
						WHERE Role = 'FINANCE'
						GROUP BY No_
					) M ON M.Customer_No = COM.No_ 
						AND M.MAX_DTE = COM.Date 
			ON COM.No_ = CTR.customer_no COLLATE Latin1_General_100_CI_AS
				AND COM.Role = 'FINANCE'
		LEFT OUTER JOIN dbo.[Examinetics$Comment Line] SALES
				INNER JOIN
					(
						SELECT	No_ AS Customer_No
								, MAX(Date) AS MAX_DTE
						FROM dbo.[Examinetics$Comment Line]
						WHERE Role = 'SALES'
						GROUP BY No_
					) M1 ON M1.Customer_No = SALES.No_ 
						AND M1.MAX_DTE = SALES.Date 
			ON SALES.No_ = CTR.customer_no COLLATE Latin1_General_100_CI_AS
				AND SALES.Role = 'SALES'
	WHERE CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN CTR.start_date AND CTR.end_date
		AND C.[Company No_]	<> '100000'

INSERT INTO #TBL_TEMP
	SELECT	T.Company_No				
			, T.Company_Name			
			, T.Customer_No			
			, T.Customer_Name			
			, T.Contact_Name			
			, T.Contact_Phone			
			, T.Contact_Email			
			, T.Contract_No
			, T.prior_contract_no
			, T.Current_Pricing_Start	
			, T.Current_Pricing_End	
			, T.Contract_Next_Yr
			, T.End_Date_Next_Yr
			, T.Pricing_Change_Target	
			, T.Contract_Type			
			, T.Price_Increase		
			, T.Contract_Status		
			, T.Special_Invoicing		
			, T.Salesperson			
			, T.FinanceNote			
			, T.SalesNote				
			, T.Yr - 1 AS Yr
			, T.Product_Sort
			, T.Product_No		
			, CONVERT(DEC(10, 2), COALESCE(P.price, 0)) AS Contract_Price
	FROM #TBL_TEMP T
		INNER JOIN dbo.Examinetics$Pricing P ON P.contract_no = T.prior_contract_no COLLATE Latin1_General_100_CI_AS
												AND P.product_no = T.Product_No COLLATE Latin1_General_100_CI_AS
	WHERE T.Yr = YEAR(GETDATE())			

INSERT INTO #TBL_TEMP
	SELECT	Company_No				
			, Company_Name			
			, Customer_No			
			, Customer_Name			
			, Contact_Name			
			, Contact_Phone			
			, Contact_Email			
			, Contract_No
			, Prior_Contract_No
			, Current_Pricing_Start	
			, Current_Pricing_End	
			, Contract_Next_Yr
			, End_Date_Next_Yr
			, Pricing_Change_Target	
			, Contract_Type			
			, Price_Increase		
			, Contract_Status		
			, Special_Invoicing		
			, Salesperson			
			, FinanceNote			
			, SalesNote				
			, Yr + 1 AS Yr
			, Product_Sort
			, Product_No			
			, NULL AS Contract_Price		
	FROM #TBL_TEMP
	WHERE Yr = YEAR(GETDATE())

INSERT INTO #TBL_Customers
	SELECT DISTINCT Customer_No
	FROM #TBL_TEMP

INSERT INTO #TBL_HIERARCHY
	SELECT	T.HIERARCHY
			, R.[0]
			, R.[1]
			, R.[2]
			, R.[3]
			, R.[4]
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL T
		INNER JOIN #TBL_REVENUE R ON R.Customer_No = T.ORG_ID

SELECT	T.Company_No			
		, T.Company_Name		
		, T.Customer_No		
		, T.Customer_Name		
		, T.Contact_Name		
		, T.Contact_Phone		
		, T.Contact_Email		
		, T.Contract_No		
		, T.Prior_Contract_No	
		, T.Current_Pricing_Start
		, T.Current_Pricing_End
		, T.Contract_Next_Yr
		, T.End_Date_Next_Yr
		, T.Pricing_Change_Target
		, T.Contract_Type		
		, T.Price_Increase	
		, T.Contract_Status	
		, T.Special_Invoicing	
		, T.Salesperson		
		, T.FinanceNote		
		, T.SalesNote	
		, X1.[0]
		, X1.[1]
		, X1.[2]
		, X1.[3]
		, X1.[4]
		, T.Yr
		, T.Product_Sort
		, T.Product_No		
		, T.Contract_Price	
FROM #TBL_TEMP T
	LEFT OUTER JOIN
		(
			SELECT	T.Customer_No
					, SUM(H.[0]) AS [0]
					, SUM(H.[1]) AS [1]
					, SUM(H.[2]) AS [2]
					, SUM(H.[3]) AS [3]
					, SUM(H.[4]) AS [4]
			FROM #TBL_Customers T
				INNER JOIN #TBL_HIERARCHY H ON  H.HIERARCHY LIKE '%' + T.Customer_No  + '%'
			GROUP BY T.Customer_No
		) X1 ON X1.Customer_No = T.Customer_No
