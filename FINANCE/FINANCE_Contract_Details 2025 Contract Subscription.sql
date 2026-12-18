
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
		INNER JOIN MIS_Reports.dbo.PMT_TempNewK_PLAN_12 NK ON NK.NewK = K.contract_no COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE K.contract_status <> 'EXPIRED'
	--AND K.Contract_No NOT IN ('161780', '161614', '161933', '161772', '161942', '161996', '159000', '159691', '161833'
	--						, '159692', '159693', '159694', '161552', '159429', '162002', '159696', '158905', '159697', '159698')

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
			, ('KCHICK', 'Kim Chick', 'Manager, Commercial Excellence', '913-748-2454', '469-438-3920', 'kim.chick@examinetics.com')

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
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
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
				FROM EXM_NAVISION.dbo.Examinetics$Contract CTR
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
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
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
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
				FROM EXM_NAVISION.dbo.Examinetics$Contract CTR
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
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
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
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
				FROM EXM_NAVISION.dbo.Examinetics$Contract CTR
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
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
			, Contact_Email AS SiteToEmail
			, CompanyEmail AS CCToEmail
			, 'kim.chick@examinetics.com;contracts.pricepush@examinetics.com' AS BccToEmail
			--, 'randy.frain@examinetics.com' AS BccToEmail
			, CompanyEmail AS ReplyToEmail
			, Subject_Header
			--=================================================================================================================================
			, '<!DOCTYPE html><html><head>'
				+ '<style>p {font-family:Calibri,serif;font-size:16px;}'
				+ 'rf {font-family:Calibri,serif;font-size:16px;color:#002096;}'
				+ 'table, tr, td {border: 1px solid black;border-collapse: collapse;padding-left: 10px;font-family:Calibri,serif;font-size:14px;}</style></head><body>'
				+ '<p>Dear ' + Contact_Name + ',</p>'
				
				+ '<p>Thank you for being a valued Examinetics client. We know you have a choice of providers, and we are grateful that you<br>'
				+ 'trust us with your employees’ health & safety.</p>'
				+ '<p>As we come to the end of the year, we want to send a recap of this year and mention some new announcements. We listen<br>'
				+ 'to your input as we strive to innovate and deliver the service you need.</p>'
				+ '<p><b>New Services:</b>  Examinetics recently purchased a business called 1Source, which manages a national network of 6,500 occupational<br>'
				+ 'health clinics to provide pre-employment physicals, drug & alcohol and compliance testing, and injury management. We are in<br>'
				+ 'process of integrating these services with our legacy offering to provide every site the choice of using any service across<br>'
				+ 'any of the 3 delivery methods - On-Site with a technician, Near-Site using the clinic network, or On-Demand with our<br>'
				+ 'self-administered platforms like Salux™ or online questionnaires. No matter which method you choose, the protocols are the same,<br>'
				+ 'and all data is stored in our online data management platform. We expect to offer all services to our clients in the first half of 2025.</p> '
				+ '<p><b>Conference Room Testing:</b>  Due to the portable nature of our Salux tablet-based audiometer, our technicians can administer<br>'
				+ 'hearing testing in a conference room if you have a quiet room at your site (in addition to still offering Mobile Unit testing).<br>'
				+ 'With this option, you can now test 6 or 8 employees at a time since you’re not confined to the space on a mobile unit. Ask your<br>'
				+ 'Scheduler about conference room testing.</p>'
				+ '<p>Speaking of Salux, September marked the two-year anniversary of the launch. We have 2,000 clients subscribed for On-Demand<br>'
				+ 'self-administered testing. This year we have added several new features and languages. With On-Demand testing, you can test<br>'
				+ 'employees who missed from the mobile unit, perform retests instead of sending employees to clinics, and test new hires any time.<br>'
				+ 'On-Demand testing satisfies all aspects of the OSHA requirements; all you need is a quiet room and wi-fi access.<br>'
				+ 'Choose between 2- or 4-week rental options or annual subscriptions. Pricing for a 2-week rental starts as low as $1,245.</p>'
				+ '<p><b>Digital WREs:</b>  We are pleased to announce that we will soon release a digital alternative to administering a<br>'
				+ 'Work-Related Evaluation (WRE). Instead of printing and scanning documents, both the participant and the safety proctor<br>'
				+ 'fill out their forms online (computer or smart phone) and submit them directly to our audiologists.  For clients who subscribe<br>'
				+ 'to Salux for On-Demand testing, the participant will be able to fill out the WRE on the tablet immediately following a confirmed<br>'
				+ 'standard threshold shift. This technology is in “beta” testing and will be available soon.</p>'
				+ '<p><b>Automated Data Uploads:</b>  We will be rolling out technology improvements to data management in early 2025. This upgrade<br>'
				+ 'eliminates many back-end processes for data transfer, increases the speed & access to hearing testing records, and improves<br>'
				+ 'data security. Per our clients’ requests, we will be moving away from binders of test records to digital access of testing results<br>'
				+ 'shortly following the onsite visit. After testing, simply visit the client portal to access complete test records. There you will<br>'
				+ 'have your test results and follow up tasks to view or download, as well as request a printed copy for your compliance library.</p>'
				+ '<p>Attached are your 2025 Terms & Conditions which include a list of our services and 2025 pricing.</p>'
				+ '<p>We look forward to serving you next year.</p>' AS Comments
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
			AND NULLIF(CON.[E-Mail], '') IS NOT NULL -- 883
			--AND NULLIF(CON.[E-Mail], '') IS NULL -- 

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
			AND NULLIF(CON.[E-Mail], '') IS NOT NULL  -- 3810
			--AND NULLIF(CON.[E-Mail], '') IS NULL  -- 
	) X
--WHERE LEFT(Contract_Parent_Name, 1) IN ('A')				-- 523
--WHERE LEFT(Contract_Parent_Name, 1) IN ('C')				-- 560
--WHERE LEFT(Contract_Parent_Name, 1) IN ('B', 'D')			-- 487
--WHERE LEFT(Contract_Parent_Name, 1) IN ('E', 'F', 'G')	-- 661
--WHERE LEFT(Contract_Parent_Name, 1) IN ('H', 'I', 'J', 'K')	-- 602
--WHERE LEFT(Contract_Parent_Name, 1) IN ('L', 'M')			-- 484
--WHERE LEFT(Contract_Parent_Name, 1) IN ('N', 'O')			-- 435
--WHERE LEFT(Contract_Parent_Name, 1) IN ('P', 'Q', 'R')	-- 528
--WHERE LEFT(Contract_Parent_Name, 1) IN ('S')				-- 479
--WHERE LEFT(Contract_Parent_Name, 1) IN ('T', 'U', 'V')	-- 489
--WHERE LEFT(Contract_Parent_Name, 1) IN ('W', 'X', 'Y', 'Z', '1', '2', '3', '4', '8') -- 242
ORDER BY Contract_Parent_Name


/*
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
		INNER JOIN MIS_Reports.dbo.PMT_TempNewK_PLAN_12 NK ON NK.NewK = K.contract_no COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE K.contract_status <> 'EXPIRED'
	--AND K.Contract_No NOT IN ('161780', '161614', '161933', '161772', '161942', '161996', '159000', '159691', '161833'
	--						, '159692', '159693', '159694', '161552', '159429', '162002', '159696', '158905', '159697', '159698')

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
			, ('KCHICK', 'Kim Chick', 'Manager, Commercial Excellence', '913-748-2454', '469-438-3920', 'kim.chick@examinetics.com')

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
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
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
				FROM EXM_NAVISION.dbo.Examinetics$Contract CTR
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					INNER JOIN #TBL_CONTRACTS CC ON CC.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
				WHERE CTR.contract_type IN ('TC-C', 'TC-L')
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
	WHERE CUS.INACTIVE = 0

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
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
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
				FROM EXM_NAVISION.dbo.Examinetics$Contract CTR
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					INNER JOIN #TBL_CONTRACTS CC ON CC.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
				WHERE CTR.contract_type = 'TC-D'
			) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
	WHERE CUS.INACTIVE = 0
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
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_ = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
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
				FROM EXM_NAVISION.dbo.Examinetics$Contract CTR
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CTR.customer_no
					INNER JOIN #TBL_CONTRACTS CC ON CC.Contract_No = CTR.contract_no COLLATE Latin1_General_100_CI_AS
				WHERE CTR.contract_type IN ('TC-D-L', 'TC-C-L')
			) X ON CHARINDEX(X.Contract_Parent_No COLLATE Latin1_General_100_CI_AS, CUS.HIERARCHY) > 0
	WHERE CUS.INACTIVE = 0
		AND CUS.ORG_ID NOT IN (SELECT Customer_No FROM #TBL_TEMP)

SELECT	DISTINCT Contract_Parent_No 
		, Contract_Parent_Name
		, Contract_No
		, Contract_Parent_No	AS Customer_No
		, 0						AS Contract_View
		, 1						AS Include_LetterHead
		, '\\zebi\departments\Finance\Shared\Contracts\2025 Contract Push' AS FilePathName
		, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Contract_Parent_Name COLLATE Latin1_General_100_CI_AS, '& ', ''), '&', ''), ',', ' '), '.', ''), '/', ''), '+', ''), '-', ' '), '''', '') + '_Contract ' + Contract_No AS FileName
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
FROM #TBL_TEMP
where Contract_Parent_No = '100440'
ORDER BY REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Contract_Parent_Name COLLATE Latin1_General_100_CI_AS, '& ', ''), '&', ''), ',', ' '), '.', ''), '/', ''), '+', ''), '-', ' '), '''', '') + '_Contract ' + Contract_No

*/

