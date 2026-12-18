DECLARE @PARM_CLIENTID	VARCHAR(12)
SET @PARM_CLIENTID	= '103984'
--SET @PARM_CLIENTID	= '110525'

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Parent_Customer_No		VARCHAR(20)
	, Parent_Customer_Name	VARCHAR(50)
	, Company_No			VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Customer_Address		VARCHAR(50)
	, Customer_City			VARCHAR(30)
	, Customer_State		VARCHAR(30)
	, Customer_Zip			VARCHAR(20)
	, SetCode				VARCHAR(30)
	, Site_Contact_No		VARCHAR(20)	
	, Billing_Contact_No	VARCHAR(20)
	, ReportTo_Contact_No	VARCHAR(20)
)

INSERT INTO #TBL_FINAL
	SELECT	H.Parent_Customer_No
			, H.Parent_Customer_Name
			, C.[Company No_]	AS Company_No
			, C.[Company Name]	AS Company_Name
			, C.No_				AS Customer_No
			, C.[Name]			AS Customer_Name
			, C.[Address]		AS Customer_Address
			, C.[City]			AS Customer_City
			, C.[County]		AS Customer_State
			, C.[Post Code]		AS Customer_Zip
			, C.[set_code]		AS SetCode
			, CUST.[Site Contact No_] AS Site_Contact_No
			, CUST.[Billing Contact No_] AS Billing_Contact_No
			, CUST.[Report-To Contact No_] AS ReportTo_Contact_No
	FROM dbo.[Examinetics$Contact] C
		INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = C.No_
		INNER JOIN
			(
				SELECT	EX2.ORG_ID		AS Parent_Customer_No
						, EX2.ORG_NAME	AS Parent_Customer_Name
						, EX1.ORG_ID	AS Customer_No
						, EX1.ORG_NAME	AS Customer_Name
				FROM DATAPIPE_PROD.[dbo].[EXM_CustomerHierarchy3] EX1
					INNER JOIN DATAPIPE_PROD.[dbo].[EXM_CustomerHierarchy3] EX2 ON EX2.ORG_ID = EX1.NAVISION_PARENT_ORG_ID
			) H ON H.Customer_No = C.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE C.[Company No_] = @PARM_CLIENTID 
		AND C.[Type] = 2 
		AND C.Inactive = 0

--	select * from #TBL_FINAL

SELECT	CASE WHEN Parent_Customer_No = Company_No THEN '00_NO_PARENT' ELSE Parent_Customer_Name END AS GroupBy
		, CASE WHEN Parent_Customer_No = Company_No THEN Company_No ELSE Parent_Customer_No END AS Parent_Customer_No
		, CASE WHEN Parent_Customer_No = Company_No THEN Company_Name ELSE Parent_Customer_Name END AS Parent_Customer_Name
		, Customer_No			
		, Customer_Name			
		, Customer_Address		
		, Customer_City			
		, Customer_State		
		, Customer_Zip			
		, SetCode				
		
		, Site_Contact_No		
		, ISNULL(NAV_reports.dbo.NAV_ContactName(Site_Contact_No, 10), '')			AS SiteCoord_Name 
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Site_Contact_No, 12), '')		AS SiteCoord_Addr 
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Site_Contact_No, 345), '')		AS SiteCoord_CSZ 
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Site_Contact_No, 6),'')			AS SiteCoord_phone
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Site_Contact_No, 7), '')		AS SiteCoord_email
		
		, Billing_Contact_No	
		, ISNULL(NAV_reports.dbo.NAV_ContactName(Billing_Contact_No, 10), '')		AS BillingCoord_Name
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Billing_Contact_No, 12), '')	AS BillingCoord_Addr 
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Billing_Contact_No, 345), '')	AS BillingCoord_CSZ 
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Billing_Contact_No, 6),'')		AS BillingCoord_phone
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(Billing_Contact_No, 7), '')		AS BillingCoord_email
		
		, ReportTo_Contact_No	
		, ISNULL(NAV_reports.dbo.NAV_ContactName(ReportTo_Contact_No, 10), '')		AS ReportCoord_Name
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(ReportTo_Contact_No, 12), '')	AS ReportCoord_Addr 
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(ReportTo_Contact_No, 345), '')	AS ReportCoord_CSZ 
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(ReportTo_Contact_No, 6),'')		AS ReportCoord_phone
		, ISNULL(NAV_reports.dbo.NAV_ContactAddress(ReportTo_Contact_No, 7), '')	AS ReportCoord_email
FROM #TBL_FINAL
WHERE Customer_No NOT IN (SELECT DISTINCT Parent_Customer_No FROM #TBL_FINAL)
	
ORDER BY CASE WHEN Parent_Customer_No = Company_No THEN '00_NO_PARENT' ELSE Parent_Customer_Name END
		, Customer_Name
