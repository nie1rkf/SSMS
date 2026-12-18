DECLARE @PARM_ContractNum	VARCHAR(20)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ContractView	INT

SET @PARM_ContractNum	= '154495'
--SET @PARM_ContractNum	= '136960'
--SET @PARM_FACILITYID	= '278635'
SET @PARM_ContractView	= 0	-- Contract & TC Only
SET @PARM_ContractView	= 1	-- Contract & Performa & TC
--SET @PARM_ContractView	= 2	-- Performa Only
/*
--========================================================================================================================
-- MIS_Contract
--========================================================================================================================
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
			, ('KCHICK', 'Kim Chick', 'Commercial Excellence and West Coast Manager', '913.323.2454', '469.438.3920', 'kim.chick@examinetics.com')
			, ('BBLACK', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '', 'jason.prichard@examinetics.com')
			, ('JPRICHARD', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '', 'jason.prichard@examinetics.com')
			, ('CDOERSTE', 'Clay Doerste', 'Regional Sales Manager', '913.748.2098', '913.205.4144', 'clay.doerste@examinetics.com')
			, ('SGAY', 'Stephen Gay', 'National Sales Manager', '913.748.2055', '267.210.4362', 'stephen.gay@examinetics.com')
			--, ('BBLACK', 'Brian Black', 'National Sales Manager', '913.748.2070', 'brian.black@examinetics.com')

SELECT	C.[Company No_]		AS Company_No
		, C.[Company Name]	AS Company_Name
		, CTR.customer_no	AS Customer_No
		, C.Name			AS Customer_Name
		, NULLIF(C.Address, '')	AS Customer_Address
		, NULLIF(C.City + ', ' + C.County + ' ' + C.[Post Code], ', ') AS Customer_CSZ
		, CON.Name			AS Contact_Name
		, CASE	WHEN CON.Name IS NULL THEN 'Company Site Contact'
				WHEN CON.Name IS NOT NULL AND CHARINDEX(' ', CON.Name) - 1 > 1 THEN LEFT(CON.Name, CHARINDEX(' ', CON.Name) - 1) ELSE CON.Name END AS Contact_FirstName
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
FROM dbo.Examinetics$Contract CTR
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
									AND C.Inactive = 0
	INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CTR.customer_no
	LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
	LEFT OUTER JOIN #TBL_SALES S ON S.Salesperson = CTR.salesperson COLLATE Latin1_General_100_CI_AS
WHERE CTR.contract_no = @PARM_ContractNum
*/
/*
--========================================================================================================================
-- MIS_Contract_Details
--========================================================================================================================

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
	, Contract_Year			VARCHAR(20)
	, SortOrderPath			VARCHAR(20)
	, ItemSortOrder			VARCHAR(20)
	, ParentGroup			VARCHAR(20)
	, PrintHeading			VARCHAR(128)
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

DECLARE @PARM_Header DEC(10,3)
DECLARE @PARM_ParentGroup DEC(10,3)
DECLARE @PARM_Lines DEC(10,3)
DECLARE @PARM_Footer DEC(10,3)

SET @PARM_Header = 2.750
SET @PARM_ParentGroup = .300
SET @PARM_Lines = .175
SET @PARM_Footer = 1.250

select * from dbo.EXM_ContractItemPrintGroupData

SELECT *
FROM #TBL_TEMP T
	CROSS JOIN
		(
			SELECT	@PARM_Header AS Header
					, (COUNT(DISTINCT ParentGroup) * @PARM_ParentGroup) as Groups
					, (MAX(ROW_No) * @PARM_Lines) AS Lines
					, @PARM_Footer AS Footer
					, MAX(ROW_No) + (COUNT(DISTINCT ParentGroup) * 2) AS MAX_ROW_No
					, CONVERT(VARCHAR(10) , 
						CASE WHEN @PARM_Header + (COUNT(DISTINCT ParentGroup) * @PARM_ParentGroup) + (MAX(ROW_No) * @PARM_Lines) + @PARM_Footer > 10.25 
							--THEN 10.25 - (@PARM_Header + (1 * @PARM_ParentGroup) + (((MAX(ROW_No) + COUNT(DISTINCT ParentGroup)) - 32) * @PARM_Lines) + @PARM_Footer) 
							THEN 20.50 - ((@PARM_Header * 2) + (COUNT(DISTINCT ParentGroup) * @PARM_ParentGroup) + (MAX(ROW_No) * @PARM_Lines) + @PARM_Footer)
							ELSE 10.25 - (@PARM_Header + (COUNT(DISTINCT ParentGroup) * @PARM_ParentGroup) + (MAX(ROW_No) * @PARM_Lines) + @PARM_Footer) END) + ' in' AS Chart_Size
			FROM #TBL_TEMP
		) T1
ORDER BY SortOrderPath
		, ItemSortOrder
		, Description*/
--SELECT * FROM dbo.EXM_ContractItemPrintGroupData WHERE type = 'CHARGE' ORDER BY product_no

--========================================================================================================================
-- XM_Facilities
--========================================================================================================================
DECLARE @PARM_START_YR INT
DECLARE @PARM_STOP_YR INT

SET @PARM_START_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)
SET @PARM_STOP_YR = (SELECT YEAR(end_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)
select @PARM_START_YR, @PARM_STOP_YR

IF @PARM_ContractView = 0
BEGIN
	SELECT	DISTINCT Contract_No
			, Customer_No
			, Customer_Name
			, Customer_Label
	FROM
	(
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CUS.ORG_ID = CUS1.No_ COLLATE Latin1_General_100_CI_AS
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
									LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
							ON C.No_ = CUS.No_
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type IN ('TC-C', 'TC-L', 'TC-M')
					--	AND NULLIF(CON.[E-Mail], '') IS NOT NULL
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		WHERE CUS.INACTIVE = 0
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

		UNION ALL
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CUS.ORG_ID = CUS1.No_ COLLATE Latin1_General_100_CI_AS
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
									LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
							ON C.No_ = CUS.No_
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type IN ('CLIENT CONTRACT')
						--AND NULLIF(CON.[E-Mail], '') IS NOT NULL
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		WHERE CUS.INACTIVE = 0
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

		UNION ALL
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CON.No_ = CUS1.No_
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
									LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
							ON C.No_ = CUS.No_
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type = 'TC-D'
						AND NULLIF(CON.[E-Mail], '') IS NOT NULL
				) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
		WHERE CUS.INACTIVE = 0
			AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL

		UNION ALL
		SELECT	DISTINCT X.Contract_No
				, CUS.ORG_ID AS Customer_No
				, CUS.ORG_NAME AS Customer_Name
				, CUS.ORG_NAME + CASE WHEN CUS.ORG_ID = '' THEN '' ELSE ' (' + CUS.ORG_ID + ')' END AS Customer_Label
		FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
			INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS1
						LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON1 ON CON1.No_ = CUS1.[Site Contact No_]
				ON CON.No_ = CUS1.No_
			INNER JOIN
				(
					SELECT	CTR.customer_no		AS Contract_Parent_No 
							, C.Name			AS Contract_Parent_Name
							, CTR.contract_no	AS Contract_No
					FROM dbo.Examinetics$Contract CTR
						INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					WHERE CTR.contract_no = @PARM_ContractNum
						AND CTR.contract_type IN ('TC-D-L', 'TC-C-L')
				) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
		WHERE CUS.INACTIVE = 0
			AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
			--AND NULLIF(CON1.[E-Mail], '') IS NOT NULL
	) T
	ORDER BY Customer_Label
END
ELSE
IF @PARM_ContractView IN (1,2)
BEGIN
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TEMP'))
	DROP TABLE #TBL_TEMP;

	CREATE TABLE #TBL_TEMP
	(
		Contract_No			VARCHAR(20)
		, Customer_No		VARCHAR(20)
		, Customer_Name		VARCHAR(50)
		, Customer_Label	VARCHAR(100)
	)
	
	INSERT INTO #TBL_TEMP
		SELECT	DISTINCT WOH.contract_no AS Contract_No
				, WOH.[Customer No_]	AS Customer_No
				, WOH.[Customer Name]	AS Customer_Name
				, WOH.[Customer Name] + CASE WHEN WOH.[Customer No_] = '' THEN '' ELSE ' (' + WOH.[Customer No_] + ')' END AS ORG_Label
		FROM dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE WOH.contract_no = @PARM_ContractNum
			AND YEAR(WOH.[Service Start Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR
			AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL', 'BOOKED', 'COMMUNICATED', 'SCHEDULED')
		ORDER BY ORG_Label

	IF NOT EXISTS (SELECT 1 FROM #TBL_TEMP)
	BEGIN
		SELECT	C.contract_no	AS Contract_No
				, C.customer_no	AS Customer_No
				, CON.Name		AS Customer_Name
			   , 'No WO''s Are Scheduled' AS Customer_Label
		FROM dbo.Examinetics$Contract C
			INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = C.customer_no
							AND CON.Inactive = 0
		WHERE C.contract_no = @PARM_ContractNum
	END
	ELSE
	BEGIN
		SELECT	Contract_No	
				, Customer_No
				, Customer_Name
				, Customer_Label	
		FROM #TBL_TEMP
	END
END

/*
--=================================================================================================================================================
-- SubRpt_FINANCE_Contract_Performa in FINANCE_Contract_Detail report
--=================================================================================================================================================
DECLARE @PARM_CustomerNo VARCHAR(20)
SET @PARM_CustomerNo = '229934'

DECLARE @PARM_START_YR INT
DECLARE @PARM_STOP_YR INT

SET @PARM_START_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)
SET @PARM_STOP_YR = (SELECT YEAR(end_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)

DECLARE @PARM_YR INT
SET @PARM_YR = (SELECT YEAR(start_date) FROM dbo.Examinetics$Contract WHERE Contract_No = @PARM_ContractNum)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
		Customer_No				VARCHAR(30)
		, Customer_Name			VARCHAR(50)
		, CSC					VARCHAR(65)
		, CSC_Name				VARCHAR(65)
		, CSC_EMail				VARCHAR(256)
		, CSC_Phone_No			VARCHAR(50)
		, WO_No					VARCHAR(20)
		, WO_Status				VARCHAR(20)
		, Contract_Year			VARCHAR(20)
		, Service_Start_Date	VARCHAR(10)
		, WOL_Description		VARCHAR(200)
		, WOL_FlowRate			VARCHAR(20)
		, WOL_Scheduled			INT
		, WOL_Price				DEC(10,2)
		, WOL_SubTotalAmount	DEC(10,2)
		, WOL_TaxAmount			DEC(10,2)
		, WOL_TotalAmount		DEC(10,2)
)

INSERT INTO #TBL_TEMP
	SELECT	WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.[Account Administrator]	AS CSC
			, COALESCE(E.[First Name] + ' ' + E.[Last Name], AD.displayname COLLATE Latin1_General_100_CI_AS) AS CSC_Name
			, COALESCE(E.[Company E-Mail], AD.mail COLLATE Latin1_General_100_CI_AS)	AS CSC_EMail
			, COALESCE(E.[Phone No_], AD.telephoneNumber COLLATE Latin1_General_100_CI_AS)	AS CSC_Phone_No
			, WOH.No_				AS WO_No
			, S.WO_Status			AS WO_Status
			, YEAR(CTR.end_date)	AS Contract_Year
			, CONVERT(VARCHAR(10), S.Service_Start_Date, 101)	AS Service_Start_Date
			, LTRIM(RTRIM(WOL.Description))	AS WOL_Description
			, WOL.flowrate			AS WOL_FlowRate
			, CONVERT(INT, WOL.[No_ Scheduled])	AS WOL_Scheduled
			, CONVERT(DEC(10,2), WOL.Price)		AS WOL_Price
			, CONVERT(DEC(10,2), WOL.[Amount])	AS WOL_SubTotalAmount
			, CONVERT(DEC(10,2), WOL.[Billable VAT Amount])	AS WOL_TaxAmount
			, CONVERT(DEC(10,2), WOL.[Amount] +  WOL.[Billable VAT Amount]) AS WOL_TotalAmount
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.Examinetics$Contract CTR ON CTR.contract_no = WOH.contract_no
		INNER JOIN dbo.[Examinetics$User Setup] US 
			INNER JOIN NET_INFO.dbo.EXM_AD_UserObject_Distinct AD ON AD.sAMAccountName = US.[User ID] COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.Examinetics$Employee E ON E.No_ = US.employee_no
		ON US.[User ID] = WOH.[Account Administrator]
	WHERE WOH.contract_no = @PARM_ContractNum
		AND WOH.[Customer No_] IN (@PARM_CustomerNo)
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
		AND (YEAR(WOH.[Service Start Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR
			OR YEAR(WOH.[Service End Date]) BETWEEN @PARM_START_YR AND @PARM_STOP_YR)

SELECT	T.*
	, CONVERT(VARCHAR(10), 10.5 - (4.75 + (T1.CT * .30) + ((T1.WO_CT - 1) * .775))) + 'in' AS ROW_HEIGHT
FROM #TBL_TEMP T
	INNER JOIN
		(
			SELECT	Customer_No
					, COUNT(DISTINCT WO_No) AS WO_CT
					, COUNT(*) CT
			FROM #TBL_TEMP
			GROUP BY Customer_No
		) T1 ON T1.Customer_No = T.Customer_No
*/
--========================================================================================================================
-- MIS_Contract_Subscription
--========================================================================================================================

/*
--========================================================================================================================
-- Create 2022 Contracts based on 2022 WOs
--========================================================================================================================
TRUNCATE TABLE MIS_Reports.dbo.Tableau_DimContracts2022	

INSERT INTO MIS_Reports.dbo.Tableau_DimContracts2022	
	SELECT	MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], WOH.[Service Start Date]) AS Contract_No
			, WOH.[Customer No_] AS Customer_No
			, C.[Company No_]
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		WHERE D.AccountingPeriodYear = 2022
			AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')

	UNION
	SELECT	MIS_Reports.dbo.uf_NAV_Contract_ForDate(WOH.[Customer No_], DATEADD(MONTH, 3, WOH.[Service Start Date])) AS Contract_No
			, WOH.[Customer No_] AS Customer_No
			, C.[Company No_]
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		WHERE D.AccountingPeriodYear = 2021
			AND S.WO_Status IN ('OPEN')
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
*/
/*
-- 2022 Contracts With No Day Charges
select *
from
(
	select Contract_No
			, (SELECT product_no FROM dbo.Examinetics$Pricing WHERE contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS AND product_no = 'DAY- 4M / 1 OHS') AS DayCharge
			, (SELECT DISTINCT product_no FROM dbo.Examinetics$Pricing WHERE contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS AND product_no = 'TECH FEE') AS TECH_DayCharge
			, (SELECT product_no FROM dbo.Examinetics$Pricing WHERE contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS AND charindex('SANI', product_no) > 0) AS SANI_DayCharge
			, (SELECT product_no FROM dbo.Examinetics$Pricing WHERE contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS AND product_no = 'HDAY- 4M / 1 OHS') AS HDayPrice

	from
	(
		select	distinct Contract_No
		from MIS_Reports.dbo.Tableau_DimContracts2022
	) ctr
) x
where x.DayCharge is null
	and x.SANI_DayCharge is not null
)
*/
/*
--========================================================================================================================
-- Terms And Conditions Contracts For OPEN WOs Emailed
--========================================================================================================================
--==================================================================================================================================================
-- All Contract Version Subscription Mailing
--==================================================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CONTRACTS'))
DROP TABLE #TBL_CONTRACTS;

CREATE TABLE #TBL_CONTRACTS
(
	Contract_No	VARCHAR(20)
)

INSERT INTO #TBL_CONTRACTS (Contract_No)
	SELECT K.contract_no 
	FROM MIS_Reports.dbo.PMT_ContractMasterList K 
		INNER JOIN MIS_Reports.dbo.PMT_TempNewK_20230322_plan_6 NK ON NK.NewK = K.contract_no COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE K.contract_status <> 'EXPIRED'
	AND K.Contract_No NOT IN ('161780', '161614', '161933', '161772', '161942', '161996', '159000', '159691', '161833'
							, '159692', '159693', '159694', '161552', '159429', '162002', '159696', '158905', '159697', '159698')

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

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Contract_Parent_No	VARCHAR(20)
	, Contract_Parent_Name	VARCHAR(50)
	, Contract_No			VARCHAR(20)
	, Contract_Start_Date	DATETIME
	, Contract_End_Date		DATETIME
	, Contract_Type			VARCHAR(20)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Salesperson			VARCHAR(100)
)

INSERT INTO #TBL_SALES
	VALUES	('JOCONNOR', 'Jason O''Connor', 'National Sales Manager', '913.748.2078', '913.424.5333', 'joconnor@examinetics.com')
			, ('JPRICHARD', 'Jason Prichard', 'Regional Sales Manager', '913.323.2429', '', 'jason.prichard@examinetics.com')
			, ('CDOERSTE', 'Clay Doerste', 'Regional Sales Manager', '913.748.2098', '913.205.4144', 'clay.doerste@examinetics.com')
			, ('SGAY', 'Stephen Gay', 'National Sales Manager', '913.748.2055', '267.210.4362', 'stephen.gay@examinetics.com')

INSERT INTO #TBL_TEMP
	SELECT	CUS.COMPANY AS Company_No
			, CUS.COMPANY_NAME AS Company_Name
			, X.Contract_Parent_No
			, X.Contract_Parent_Name
			, X.Contract_No
			, X.Contract_Start_Date
			, X.Contract_End_Date
			, X.Contract_Type
			, CUS.ORG_ID AS Customer_No
			, CUS.ORG_NAME AS Customer_Name
			, X.Salesperson
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		INNER JOIN
			(
				SELECT	CTR.customer_no		AS Contract_Parent_No 
						, C.Name			AS Contract_Parent_Name
						, CTR.Contract_No	AS Contract_No
						, CTR.contract_type	AS Contract_Type
						, CTR.contract_status AS Contract_Status
						, CTR.start_date	AS Contract_Start_Date
						, CTR.end_date		AS Contract_End_Date
						, CTR.salesperson	AS Salesperson
				FROM dbo.Examinetics$Contract CTR
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					INNER JOIN #TBL_CONTRACTS CC ON CC.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
				--WHERE (YEAR(CTR.start_date) = 2023 OR YEAR(CTR.end_date) = 2023)
				--WHERE CTR.start_date BETWEEN '4/1/2023' AND '12/31/2023'
				--	AND CTR.contract_status <> 'EXPIRED'
				--	AND CTR.contract_type <> 'CLIENT CONTRACT'
				--	AND C.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
				WHERE CTR.contract_type IN ('TC-C', 'TC-L')
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
	WHERE CUS.INACTIVE = 0
		--AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')

INSERT INTO #TBL_TEMP
	SELECT	CUS.COMPANY AS Company_No
			, CUS.COMPANY_NAME AS Company_Name
			, X.Contract_Parent_No
			, X.Contract_Parent_Name
			, X.Contract_No
			, X.Contract_Start_Date
			, X.Contract_End_Date
			, X.Contract_Type
			, CUS.ORG_ID AS Customer_No
			, CUS.ORG_NAME AS Customer_Name
			, X.Salesperson
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		INNER JOIN
			(
				SELECT	CTR.customer_no		AS Contract_Parent_No 
						, C.Name			AS Contract_Parent_Name
						, CTR.Contract_No	AS Contract_No
						, CTR.contract_type	AS Contract_Type
						, CTR.contract_status AS Contract_Status
						, CTR.start_date	AS Contract_Start_Date
						, CTR.end_date		AS Contract_End_Date
						, CTR.salesperson	AS Salesperson
				FROM dbo.Examinetics$Contract CTR
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					INNER JOIN #TBL_CONTRACTS CC ON CC.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
				--WHERE (YEAR(CTR.start_date) = 2023 OR YEAR(CTR.end_date) = 2023)
				--WHERE CTR.start_date BETWEEN '4/1/2023' AND '12/31/2023'
				--	AND CTR.contract_status <> 'EXPIRED'
				--	AND CTR.contract_type <> 'CLIENT CONTRACT'
				--	AND C.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
				WHERE CTR.contract_type = 'TC-D'
			) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
	WHERE CUS.INACTIVE = 0
		--AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
		AND CUS.ORG_ID NOT IN (SELECT Customer_No FROM #TBL_TEMP)

INSERT INTO #TBL_TEMP
	SELECT	CUS.COMPANY AS Company_No
			, CUS.COMPANY_NAME AS Company_Name
			, X.Contract_Parent_No
			, X.Contract_Parent_Name
			, X.Contract_No
			, X.Contract_Start_Date
			, X.Contract_End_Date
			, X.Contract_Type
			, CUS.ORG_ID AS Customer_No
			, CUS.ORG_NAME AS Customer_Name
			, X.Salesperson
	FROM DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CUS
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
		INNER JOIN
			(
				SELECT	CTR.customer_no		AS Contract_Parent_No 
						, C.Name			AS Contract_Parent_Name
						, CTR.Contract_No	AS Contract_No
						, CTR.contract_type	AS Contract_Type
						, CTR.contract_status AS Contract_Status
						, CTR.start_date	AS Contract_Start_Date
						, CTR.end_date		AS Contract_End_Date
						, CTR.salesperson	AS Salesperson
				FROM dbo.Examinetics$Contract CTR
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					INNER JOIN #TBL_CONTRACTS CC ON CC.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
				--WHERE CTR.start_date BETWEEN '4/1/2023' AND '12/31/2023'
					--AND CTR.contract_status <> 'EXPIRED'
					--AND CTR.contract_type <> 'CLIENT CONTRACT'
					--AND C.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
				WHERE CTR.contract_type IN ('TC-D-L', 'TC-C-L')
			) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
	WHERE CUS.INACTIVE = 0
		--AND CON.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI')
		AND CUS.ORG_ID NOT IN (SELECT Customer_No FROM #TBL_TEMP)

	SELECT	DISTINCT ROW_NUMBER() OVER (ORDER BY Contract_Parent_Name) AS ROW_No
			, Contract_Sort
			, Contract_Parent_No		
			, Contract_Parent_Name
			, Customer_No
			, Contract_No
			, Contract_Type
			, 0				AS Contract_View
			, 1				AS Include_LetterHead
		--	, Contact_Email AS SiteToEmail
			, 'Contracts@examinetics.com;kim.chick@examinetics.com' AS CCToEmail
			, 'randy.frain@examinetics.com' AS SiteToEmail
			, CompanyEmail AS ReplyToEmail
			, Subject_Header
			--=================================================================================================================================
			, '<!DOCTYPE html><html><head>'
				+ '<style>p {font-family:Calibri,serif;font-size:16px;}'
				+ 'rf {font-family:Calibri,serif;font-size:16px;color:#002096;}'
				+ 'table, tr, td {border: 1px solid black;border-collapse: collapse;padding-left: 10px;font-family:Calibri,serif;font-size:14px;}</style></head><body>'
				+ '<p>Dear ' + Contact_Name + ',</p>'
				
				+ '<p>Thank you for being a valued Examinetics client. We know you have your choice of providers and we are<br>'
				+ 'deeply grateful that you choose to entrust us with your employees’ safety.</p>'
				+ '<p>As our customer base continues to grow, we are committed to preserving the solution and experience<br>'
				+ 'you anticipate and deserve. We have heard your feedback and wanted to make a couple of quick<br>'
				+ 'announcements as we approach 2024:</p>'
				+ '<p><b>Conference Room Testing:</b>  Due to the portable flexibility of our internally developed new technology,<br>'
				+ 'Salux, our Onsite technicians can now administer hearing testing in a conference room for those who<br>'
				+ 'are interested and have a quiet room on their premises (in addition to still offering Mobile unit testing).<br>'
				+ 'With the conference room option, since you’re not confined to the space on a mobile unit,<br>'
				+ 'you can also test 6 or 8 employees at a time in addition to the traditional 4.<br>'
				+ 'Ask your Scheduler about conference room testing at the time of scheduling.</p>'
				+ '<p><b>Quicker Onsite Participant Sign-in Process:</b>  In January of 2024, we will be introducing several improvements<br>'
				+ 'to our onsite testing process to ensure that our new Salux hearing testing technology can be easily used by<br>'
				+ 'all individuals with varying technology and language backgrounds.  Two changesinclude QR code<br>'
				+ 'scanning for simpler demographic information entry (the participant no longer needs to type in their name<br>'
				+ 'manually) and recently modified testing instructions screen translated in 12 different languages.</p>'
				+ '<p><b>On-Demand (Do-It-Yourself testing):</b>  Our Salux technology also allows you to administer hearing testing<br>'
				+ 'on a Do-It-Yourself basis, a new service we call On-Demand.  You can capture stragglers absent on<br>'
				+ 'the day the mobile unit came to your facility, administer retests instead of sending employees to clinics and<br>'
				+ 'test new hires at any time.  On-Demand satisfies all aspects of the OSHA requirements and all you need<br>'
				+ 'is a quiet room and wi-fi access.  Choose between 2 week rental options or annual subscriptions.<br>'
				+ 'Pricing for a 2 week rental starts as low as $1,195!  We now also have a 4 week rental option<br>'
				+ 'available as well – ask your sales manager for more information!</p>'
				+ '<p>Attached is your 2024 Terms & Conditions including a list of our services and 2024 pricing.</p>'
				+ '<p>We look forward to servicing you in 2024 and doing our part in helping to keep your employees healthy,<br>'
				+ 'safe and productive.</p>' 

				+ '<p>Sincerely,</p>'
				+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>' + SalesPerson_Name + '</b></span><br>'
				+ '<rf>' + SalesTitle + '</rf><br>'
				+ '<span style="font-family:Calibri,serif;font-size:24px;color:#222c7d;"><b>examinetics</b></span><br>'
				+ '<rf>' + OfficePhone + ': office</rf><br>'
				+ '<rf>' + MobilePhone + ': mobile</rf><br>'
				+ '<rf><b><a href="mailto:' + CompanyEmail + '" style="color:#002096>' + CompanyEmail + '</a></b></rf><br>'
				+ '<rf><b><a href="http://www.examinetics.com" style="color:#002096;">www.examinetics.com</a></b></rf>' AS Comments
	FROM
	(
		SELECT	DISTINCT 1 AS Contract_Sort
				, T.Company_No
				, T.Company_Name
				, T.Contract_Parent_No		
				, T.Contract_Parent_Name
				, T.Contract_Parent_No AS Customer_No
				, T.Contract_Parent_Name AS Customer_Name
				, T.Contract_No
				, T.Contract_Type
				, CON.Name	COLLATE Latin1_General_100_CI_AS	AS Contact_Name
				, CON.[E-Mail]	AS Contact_Email
				, 'Examinetics ' + T.Contract_Parent_Name + ' (' + T.Contract_Parent_No + ') Standard Price List with a Terms and Conditions' AS Subject_Header
				, S.DisplayName	AS SalesPerson_Name
				, S.SalesTitle
				, S.OfficePhone
				, S.MobilePhone
				, S.CompanyEmail
		FROM #TBL_TEMP T
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
				ON CUS.No_ = T.Contract_Parent_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN #TBL_SALES S ON S.Salesperson = T.Salesperson COLLATE Latin1_General_100_CI_AS
		WHERE T.Contract_Type IN ('TC-C', 'TC-D')
			AND NULLIF(CON.[E-Mail], '') IS NOT NULL -- 1012

		UNION ALL
		SELECT	DISTINCT 2 AS Contract_Sort
				, T.Company_No
				, T.Company_Name
				, T.Contract_Parent_No		
				, T.Contract_Parent_Name
				, T.Customer_No AS Customer_No
				, T.Customer_Name AS Customer_Name
				, T.Contract_No
				, T.Contract_Type
				, CON.Name	COLLATE Latin1_General_100_CI_AS	AS Contact_Name
				, CON.[E-Mail]	AS Contact_Email
				, 'Examinetics ' + T.Customer_Name + ' (' + T.Customer_No + ') Standard Price List with a Terms and Conditions' AS Subject_Header
				, S.DisplayName	AS SalesPerson_Name
				, S.SalesTitle
				, S.OfficePhone
				, S.MobilePhone
				, S.CompanyEmail
		FROM #TBL_TEMP T
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
				ON CUS.No_ = T.Customer_No COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN #TBL_SALES S ON S.Salesperson = T.Salesperson COLLATE Latin1_General_100_CI_AS
		WHERE T.Contract_Type IN ('TC-C-L', 'TC-D-L', 'TC-L')
			AND NULLIF(CON.[E-Mail], '') IS NOT NULL  -- 4280
	) X
WHERE LEFT(Contract_Parent_Name, 1) IN ('A', 'B')				-- 610
--WHERE LEFT(Contract_Parent_Name, 1) IN ('C', 'D')				-- 669
--WHERE LEFT(Contract_Parent_Name, 1) IN ('E', 'F', 'G', 'H')	-- 674
--WHERE LEFT(Contract_Parent_Name, 1) IN ('I', 'J', 'K', 'L')	-- 465
--WHERE LEFT(Contract_Parent_Name, 1) IN ('M', 'N', 'O')		-- 568
--WHERE LEFT(Contract_Parent_Name, 1) IN ('P', 'Q', 'R')		-- 439
--WHERE LEFT(Contract_Parent_Name, 1) IN ('S', 'T')				-- 604
--WHERE LEFT(Contract_Parent_Name, 1) IN ('U', 'V', 'W', 'X', 'Y', 'Z', '3', '4', '8', '9') -- 363
ORDER BY Contract_Parent_Name
*/
/*
--========================================================================================================================
-- Terms And Conditions Contracts For OPEN WOs saved to Zebi
--========================================================================================================================
SELECT	DISTINCT CTR1.customer_no AS Contract_Parent_No 
		, CC.Name				AS Contract_Parent_Name
		, CTR.Contract_No		AS Contract_No
		, 0						AS Contract_View
		, 'true'				AS Include_LetterHead
		, '\\zebi\departments\Finance\Shared\Contracts\March 7 2022 Pricing Increase TC' AS FilePathName
		, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(CC.Name COLLATE Latin1_General_100_CI_AS, '& ', ''), '&', ''), ',', ' '), '.', ''), '/', ''), '+', '') + ' (' + CC.No_ + ')_Contract ' + CTR.Contract_No	AS FileName
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUST ON CUST.No_ = WOH.[Customer No_]
													AND CUST.Source IN ('EXAMINETICS', '', 'OTG', 'ENVIROMED', 'IHI') -- 1562
	INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CTR1
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CC	ON CC.No_ = CTR1.customer_no
				ON CTR1.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
					AND CTR1.contract_type NOT IN ('CLIENT CONTRACT')
		ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS		
WHERE D.AccountingPeriodYear = 2022 
	AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')
	AND WOH.service_type IN ('AUDIO') --, 'MMP', 'XRAY')
*/		
		--SELECT DISTINCT Contract_No FROM #TBL_TEMP
/*
--102316 PARKER HANNIFIN
--100797 AES CORPORATION
--100953 GENON
--102010 VALASSIS COMMUNICATIONS, INC
--102134 DOW JONES & COMPANY INC
--102070 CONSTELLATION BRANDS INC
--102203 HERSHEY COMPANY
--110577 REYNOLDS PACKAGING GROUP

SELECT	CH.LinedName
		, CH.HIERARCHY
		, CH.sort
		, CH.INACTIVE
		, K.contract_type
		, CON.contract_parent
		, CON.contact_subsidiary
		, CON.Source
		, CUS.[Site Contact No_]
		, SC.name AS SiteContact
		, SC.[E-Mail] AS SCemail
		, CTU.[Contract_No]
		, CTU.[Contract_Status]
		, CTU.[FirstContactNo]
		, CTU.[ThisContactNo]
		, CTU.[Type]
		, CTU.[Facility_No]
		, CTU.[Company_No]
		, CTU.[IsContractParent]
		, CTU.[Contract_Contact]
		, CTU.[Contract_Order]
		, CTU.[Contract_Code]
		, CTU.[Path]
		, CTU.[NextContactNo]
		, CTU.[Level]
		, CTU.[Ranking]
FROM DataPipe_PROD.dbo.vw_EXM_Contact_Contract_to_Use CTU
	INNER JOIN dbo.Examinetics$Contract K ON K.contract_no = CTU.Contract_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.DataPipe_PROD.dbo.EXM_CustomerHierarchyTBL CH ON CH.org_Id = CTU.FirstContactNo COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CTU.FirstContactNo
	LEFT OUTER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = CON.No_
	LEFT OUTER JOIN dbo.Examinetics$Contact SC ON SC.No_ = CUS.[Site Contact No_]
where CTU.Company_No = '102316'
	AND CH.INACTIVE = 0 
ORDER BY CH.SORT

--  
select CH.LinedName
, CH.HIERARCHY, CH.sort
, CH.INACTIVE
, k.contract_type
, CON.contract_parent, CON.contact_subsidiary , CON.Source
, cus.[Site Contact No_], sc.name SiteContact, sc.[E-Mail] SCemail
, CTU.[Contract_No], CTU.[Contract_Status]
, CTU.[FirstContactNo], CTU.[ThisContactNo], CTU.[Type], CTU.[Facility_No], CTU.[Company_No], CTU.[IsContractParent], CTU.[Contract_Contact]
, CTU.[Contract_Order], CTU.[Contract_Code], CTU.[Path], CTU.[NextContactNo], CTU.[Level], CTU.[Ranking]
-- select distinct CON.source 
From 
datapipe_prod.dbo.vw_EXM_Contact_Contract_to_Use ctu  
join Examinetics$Contract k on k.contract_no = CTU.Contract_No collate Latin1_General_100_CI_AS
join datapipe_prod.dbo.EXM_CustomerHierarchyTBL ch on CH.org_Id = CTU.FirstContactNo collate Latin1_General_100_CI_AS
join Examinetics$Contact con on CON.no_ = CTU.FirstContactNo
left outer join Examinetics$Customer cus on CON.no_ = cus.no_
left outer join Examinetics$Contact sc on sc.no_ = cus.[Site Contact No_]
-- where CTU.Company_No = '100797' and CH.INACTIVE = 0 
where CON.type = 2 
and k.contract_type = 'TC-C' 
and CH.inactive = 0 
and CON.source in ('ENVIROMED', 'EXAMINETICS', 'IHI', 'OTG')
order by sort 

*/