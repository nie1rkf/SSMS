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
		--INNER JOIN MIS_Reports.dbo.PMT_TempNewK_PLAN_13 NK ON NK.NewK = K.contract_no COLLATE SQL_Latin1_General_CP1_CI_AS --('TC-C', 'TC-L', 'TC-D', 'TC-D-L', 'TC-C-L')
		INNER JOIN MIS_Reports.dbo.PMT_TempNewK_PLAN_16 NK ON NK.NewK = K.contract_no COLLATE SQL_Latin1_General_CP1_CI_AS --('TC-M', 'CLIENT CONTRACT')
	WHERE K.contract_status <> 'EXPIRED'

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
			, ('MHAWK', 'Matthew Hawk', 'Sales Manager, Health & Safety Solutions', '814.512.6978', '814.512.6978', 'matthew.hawk@examinetics.com')
			, ('MPELZ', 'Mike Pelz', 'Vice President, Health & Safety Salutions', '219.427.5933', '815.370.2940', 'mike.pelz@examinetics.com')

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
				--WHERE CTR.contract_type IN ('TC-C', 'TC-L', 'TC-D', 'TC-D-L', 'TC-C-L')
			) X ON X.Contract_Parent_No = CUS.ORG_ID COLLATE Latin1_General_100_CI_AS
	WHERE CUS.INACTIVE = 0


SELECT	DISTINCT Contract_Parent_No 
		, Contract_Parent_Name
		, Contract_No
		, Contract_Parent_No	AS Customer_No
		, 0						AS Contract_View
		, 1						AS Include_LetterHead
		, Salesperson
		, '\\zebi\departments\Finance\Shared\Contracts\2026 Contract Push\CLIENT CONTRACTS & TCM' AS FilePathName
		, '2026 Examinetics TCs_' + REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Contract_Parent_Name COLLATE Latin1_General_100_CI_AS, '& ', ''), '&', ''), ',', ' '), '.', ''), '/', ''), '+', ''), '-', ' ') + '_' + Contract_Parent_No AS FileName
		--, REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Contract_Parent_Name COLLATE Latin1_General_100_CI_AS, '& ', ''), '&', ''), ',', ' '), '.', ''), '/', ''), '+', ''), '-', ' ') + ' (' + Contract_Parent_Name + ')_Contract ' + Contract_No AS FileName
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
		, 'Not Applicable' AS WO
FROM #TBL_TEMP
ORDER BY '2026 Examinetics TCs_' + REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Contract_Parent_Name COLLATE Latin1_General_100_CI_AS, '& ', ''), '&', ''), ',', ' '), '.', ''), '/', ''), '+', ''), '-', ' ') + '_' + Contract_Parent_No
