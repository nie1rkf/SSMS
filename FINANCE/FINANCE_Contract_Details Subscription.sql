--select *
--from MIS_Reports.dbo.PMT_TempNewK_20231017_plan_11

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
	SELECT K.contract_no , *
	FROM MIS_Reports.dbo.PMT_ContractMasterList K 
		INNER JOIN MIS_Reports.dbo.PMT_TempNewK_20231017_plan_11 NK ON NK.NewK = K.contract_no COLLATE SQL_Latin1_General_CP1_CI_AS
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
			, Contact_Email AS SiteToEmail
			, 'Contracts@examinetics.com;kim.chick@examinetics.com' AS CCToEmail
			--, 'kim.chick@examinetics.com' AS CCToEmail
			--, 'randy.frain@examinetics.com' AS SiteToEmail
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
				+ 'all individuals with varying technology and language backgrounds.  Two changes include QR code<br>'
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
--WHERE LEFT(Contract_Parent_Name, 1) IN ('A', 'B')				-- 655
--WHERE LEFT(Contract_Parent_Name, 1) IN ('C', 'D')				-- 703
--WHERE LEFT(Contract_Parent_Name, 1) IN ('E', 'F', 'G')		-- 582
--WHERE LEFT(Contract_Parent_Name, 1) IN ('H', 'I', 'J', 'K', 'L')	-- 662
--WHERE LEFT(Contract_Parent_Name, 1) IN ('M', 'N', 'O')		-- 629
--WHERE LEFT(Contract_Parent_Name, 1) IN ('P', 'Q', 'R')		-- 441
--WHERE LEFT(Contract_Parent_Name, 1) IN ('S', 'T')				-- 615
--WHERE LEFT(Contract_Parent_Name, 1) IN ('U', 'V', 'W', 'X', 'Y', 'Z', '3', '4', '8', '9') -- 406
ORDER BY Contract_Parent_Name
