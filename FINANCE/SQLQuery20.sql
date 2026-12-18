DECLARE @PARM_ContractNum VARCHAR(20)
SET @PARM_ContractNum = '151542'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_SALES'))
DROP TABLE #TBL_SALES;

CREATE TABLE #TBL_SALES
(
	Salesperson		VARCHAR(20)
	, DisplayName	VARCHAR(100)
	, SalesTitle	VARCHAR(256)
	, OfficePhone	VARCHAR(20)
	, MobilePhone	VARCHAR(20)
	, CompanyEmail	VARCHAR(256)
)

INSERT INTO #TBL_SALES
	VALUES	('JOCONNOR', 'Jason O''Connor', 'National Sales Manager', '913.748.2078', '913.424.5333', 'joconnor@examinetics.com')
			, ('JPRICHARD', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '', 'jason.prichard@examinetics.com')
			, ('CDOERSTE', 'Clay Doerste', 'Regional Sales Manager', '913.748.2098', '913.205.4144', 'clay.doerste@examinetics.com')
			, ('SGAY', 'Stephen Gay', 'National Sales Manager', '913.748.2055', '267.210.4362', 'stephen.gay@examinetics.com')

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Customer_Address		VARCHAR(50)
	, Customer_CSZ			VARCHAR(100)
	, Contact_Name			VARCHAR(50)
	, Contact_FirstName		VARCHAR(50)
	, Contract_No			VARCHAR(20)
	, Contract_Type			VARCHAR(20)
	, Cancellation_Clause	VARCHAR(200)
	, Renewal				VARCHAR(20)
	, SalesPerson			VARCHAR(20)
	, SalesPersonName		VARCHAR(100)
	, SalesTitle			VARCHAR(256)
	, SalesOfficePhone		VARCHAR(20)
	, SalesMobilePhone		VARCHAR(20)
	, CompanyEmail			VARCHAR(256)
	, Regular_Hrs			DEC(10,2)
	, Other_Hrs				DEC(10,2)
	, Facility_PO			VARCHAR(20)
	, Pricing_Date			DATETIME
	, Expiration_Date		DATETIME
	, Payment_Terms			VARCHAR(20)
	, Contract_Year			INT
	, SortOrderPath			VARCHAR(20)
	, ItemSortOrder			VARCHAR(20)
	, ParentGroup			VARCHAR(20)
	, PrintHeading			VARCHAR(100)
	, Product_Type			VARCHAR(20)
	, Product_No			VARCHAR(20)
	, Description			VARCHAR(200)
	, Price					DEC(10,2)
	, Unit_Of_Measure		VARCHAR(20)
	, Quantity				VARCHAR(20)
	, Minium				DEC(10,2)
	, ROW_No				INT
)

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]		AS Company_No
			, C.[Company Name]	AS Company_Name
			, CTR.customer_no	AS Customer_No
			, C.Name			AS Customer_Name
			, NULLIF(C.Address, '')	AS Customer_Address
			, NULLIF(C.City + ', ' + C.County + ' ' + C.[Post Code], ', ') AS Customer_CSZ
			, CASE	WHEN CON.Name IS NULL THEN 'Company Site Contact' ELSE CON.Name END	AS Contact_Name
			, CASE	WHEN CON.Name IS NOT NULL AND CHARINDEX(' ', CON.Name) - 1 > 1 THEN LEFT(CON.Name, CHARINDEX(' ', CON.Name) - 1) ELSE CON.Name END AS Contact_FirstName
			, CTR.contract_no	AS Contract_No
			, CTR.contract_type	AS Contract_Type
			, CTR.cancellation_clause	AS Cancellation_Clause
			, COALESCE(NULLIF(CTR.renewal, ''), 'N/A') 	AS Renewal
			, CTR.salesperson	AS SalesPerson
			, S.DisplayName		AS SalesPersonName
			, S.SalesTitle		AS SalesTitle
			, S.OfficePhone		AS SalesOfficePhone
			, S.MobilePhone		AS SalesMobilePhone
			, S.CompanyEmail	AS CompanyEmail
			, CTR.regular_hrs	AS Regular_Hrs
			, CTR.half_day		AS Other_Hrs
			, CTR.facility_po	AS Facility_PO
			, CTR.pricing_date	AS Pricing_Date
			, CTR.end_date		AS Expiration_Date
			, CUST.[Payment Terms Code]	AS Payment_Terms
			, CASE WHEN YEAR(CTR.start_date) <> YEAR(CTR.end_date) THEN 'Multi Year' ELSE CONVERT(VARCHAR(4), YEAR(CTR.end_date)) END AS Contract_Year
			, PG.SortOrderPath
			, PG.ItemSortOrder
			, COALESCE(PG.Parent, 0) AS ParentGroup
			, PG.PrintHeading		AS PrintHeading
			, PR.type				AS Product_Type
			, PR.product_no			AS Product_No
			, LTRIM(RTRIM(CASE PR.type
				WHEN 'PANEL' THEN P.description
				WHEN 'TEST' THEN T.name 
				WHEN 'CHARGE' THEN PR.product_no
				END))				AS Description
			, CONVERT(DEC(10,2), PR.price) AS Price
			, CC.[Unit of Measure] AS Unit_Of_Measure
			, CASE	WHEN PR.type IN ('PANEL', 'TEST') THEN  'Per Test'
					WHEN PR.type = 'CHARGE' and CC.[unit of measure] <> '' THEN 'Per ' + [unit of measure]
					ELSE NULL END	AS Quantity
			, CONVERT(DEC(10,2), PR.minimum)	AS Minium
			, ROW_NUMBER() OVER (ORDER BY PG.SortOrderPath, PG.ItemSortOrder) AS ROW_No
	FROM dbo.Examinetics$Contract CTR
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
										AND C.Inactive = 0
		INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
		LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
		LEFT OUTER JOIN #TBL_SALES S ON S.Salesperson = CTR.salesperson COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.Examinetics$Pricing PR ON PR.contract_no = CTR.contract_no
		LEFT OUTER JOIN dbo.EXM_ContractItemPrintGroupData PG ON PG.Type = PR.type
						AND PG.Product_no = PR.product_no
		LEFT OUTER JOIN dbo.[Examinetics$Charge Code] CC ON CC.Code = PR.product_no
		LEFT OUTER JOIN dbo.Examinetics$panel P ON P.panel_no = PR.product_no
		LEFT OUTER JOIN dbo.Examinetics$test T ON T.test_no = PR.product_no
	WHERE CTR.contract_no = @PARM_ContractNum
	ORDER BY PG.SortOrderPath
			, PG.ItemSortOrder


SELECT *
FROM #TBL_TEMP T
	CROSS JOIN
		(
			SELECT	CONVERT(VARCHAR(10) , 
						CASE WHEN 3.3 /*Header*/  + (COUNT(DISTINCT ParentGroup) * .3) /*Groups*/ + (MAX(ROW_No) * .175) /*Lines*/ + 1.25 /*Footer*/ > 10.25 
							THEN 10.5 - (3.3 /*Header*/  + (1 * .3) /*Groups*/ + ((MAX(ROW_No) - 32) * .175) /*Lines*/ + 1.25 /*Footer*/) 
							ELSE 10.25 - 3.3 /*Header*/  + (COUNT(DISTINCT ParentGroup) * .3) /*Groups*/ + (MAX(ROW_No) * .175) /*Lines*/ + 1.25 /*Footer*/ END) AS Chart_Size
			FROM #TBL_TEMP
		) T1
		
