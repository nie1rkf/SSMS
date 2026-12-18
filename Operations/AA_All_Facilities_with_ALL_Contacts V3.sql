DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_ALTERNATE	INT
SET @PARM_CLIENTID	= '111355'
SET @PARM_ALTERNATE = 1


IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Parent_Customer_No	VARCHAR(20)
	, Parent_Customer_Name	VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, Customer_Address		VARCHAR(50)
	, Customer_City			VARCHAR(30)
	, Customer_State		VARCHAR(30)
	, Customer_Zip			VARCHAR(20)
	, SetCode				VARCHAR(30)
	, Sort					INT
	, Label					VARCHAR(20)
	, Alternate				INT
	, Contact_No			VARCHAR(20)
	, Contact_Name			VARCHAR(30)
	, Contact_Address		VARCHAR(800)
	, Contact_Info			VARCHAR(800)

)

INSERT INTO #TBL_FINAL
	SELECT	C.[Company No_]	AS Company_No
			, C.[Company Name]	AS Company_Name
			, H.Parent_Customer_No
			, H.Parent_Customer_Name
			, C.No_				AS Customer_No
			, C.[Name]			AS Customer_Name
			, C.[Address]		AS Customer_Address
			, C.[City]			AS Customer_City
			, C.[County]		AS Customer_State
			, C.[Post Code]		AS Customer_Zip
			, C.[set_code]		AS SetCode
			, OS.option_index	AS Sort
			, CASE	WHEN OS.abbreviation = 'Site' AND CUS.[Site Contact No_] = AC.contact_no			THEN OS.abbreviation + ' Coordinator'
					WHEN OS.abbreviation = 'Site' AND CUS.[Site Contact No_] <> AC.contact_no			THEN 'Alt-Site Coord'
					WHEN OS.abbreviation = 'Bill-To' AND CUS.[Billing Contact No_] <> AC.contact_no		THEN 'Alt-Bill-To'
					WHEN OS.abbreviation = 'Report-To' AND CUS.[Report-To Contact No_] <> AC.contact_no	THEN 'Alt-Report-To' ELSE OS.abbreviation END AS Label

			, CASE	WHEN AC.type = 'SITE'		AND CUS.[Site Contact No_] = AC.contact_no THEN 0 
					WHEN AC.type = 'BILL-TO'	AND CUS.[Billing Contact No_] = AC.contact_no THEN 0 
					WHEN AC.type = 'REPORT-TO'	AND CUS.[Report-To Contact No_] = AC.contact_no THEN 0 ELSE 1 END  AS Alternate

			, AC.contact_no AS Contact_No
			, C1.[Name] AS Contact_Name
			, C1.Address + CASE WHEN NULLIF(C1.[Address 2], '') IS NOT NULL THEN CHAR(10) + C1.[Address 2] ELSE '' END 
				+ CHAR(10) + COALESCE(NULLIF(C1.City, ''), '') + COALESCE(', ' + NULLIF(C1.County, ''), '') + COALESCE(' ' + NULLIF(C1.[Post Code], ''), '') AS Contact_Address
			, LTRIM(RTRIM(COALESCE(NULLIF(C1.[E-Mail], '') + CHAR(10), '')))
				+ LTRIM(COALESCE('Phone: ' + NULLIF(C1.[Phone No_], '') + COALESCE(CASE WHEN NULLIF(C1.[Extension No_], '') IS NOT NULL THEN ' X' + C1.[Extension No_] END, ''), ''))
				+ COALESCE(CHAR(10) + 'Mobile: ' + NULLIF(C1.[Mobile Phone No_], ''), '') AS Contact_Info
	FROM dbo.Examinetics$Contact C
		INNER JOIN dbo.[Examinetics$Additional Contacts] AC 
				INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = AC.customer_no
				INNER JOIN dbo.[Examinetics$Option_Settings] OS ON OS.setting = AC.type
															AND OS.type = 'CONTACT_TYPE'
				INNER JOIN dbo.Examinetics$Contact C1 ON C1.No_ = AC.contact_no  
												AND C1.Inactive = 0
			ON AC.customer_no = C.No_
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

	UNION ALL
	SELECT	C.[Company No_]	AS Company_No
			, C.[Company Name]	AS Company_Name
			, H.Parent_Customer_No
			, H.Parent_Customer_Name
			, C.No_				AS Customer_No
			, C.[Name]			AS Customer_Name
			, C.[Address]		AS Customer_Address
			, C.[City]			AS Customer_City
			, C.[County]		AS Customer_State
			, C.[Post Code]		AS Customer_Zip
			, C.[set_code]		AS SetCode
			, OS.option_index	AS Sort
			, SCP.ContactType	AS Label
			, CASE	WHEN SCP.ContactType = 'OnDemand-Alt' THEN 1 ELSE 0 END AS Alternate
			, SCP.contact_no AS Contact_No
			, C1.[Name] AS Contact_Name
			, C1.Address + CASE WHEN NULLIF(C1.[Address 2], '') IS NOT NULL THEN CHAR(10) + C1.[Address 2] ELSE '' END 
				+ CHAR(10) + COALESCE(NULLIF(C1.City, ''), '') + COALESCE(', ' + NULLIF(C1.County, ''), '') + COALESCE(' ' + NULLIF(C1.[Post Code], ''), '') AS Contact_Address
			, LTRIM(RTRIM(COALESCE(NULLIF(C1.[E-Mail], '') + CHAR(10), '')))
				+ LTRIM(COALESCE('Phone: ' + NULLIF(C1.[Phone No_], '') + COALESCE(CASE WHEN NULLIF(C1.[Extension No_], '') IS NOT NULL THEN ' X' + C1.[Extension No_] END, ''), ''))
				+ COALESCE(CHAR(10) + 'Mobile: ' + NULLIF(C1.[Mobile Phone No_], ''), '') AS Contact_Info
	FROM
	(
		SELECT Customer_No
				, CASE ContactType
					WHEN 'Program Contact No_'		 THEN 'OnDemand'
					WHEN 'Program Contact 2 No_'	 THEN 'OnDemand-Alt'
					WHEN 'Ship-to Contact No_'		 THEN 'OnDemand Ship-To' END AS ContactType
				, Contact_No
		FROM
		(
			SELECT	A.Customer_No
					, A.[Program Contact No_]
					, A.[Program Contact 2 No_]
					, A.[Ship-to Contact No_]
			FROM [dbo].[Examinetics$EXM_SaluxCustomerProgram] A
				INNER JOIN
					(
						SELECT Customer_No
								, MAX(No_) AS MAX_No
						FROM [dbo].[Examinetics$EXM_SaluxCustomerProgram]
						GROUP BY Customer_No
					) M ON M.Customer_No = A.Customer_No
						AND M.MAX_No = A.No_
		) T
		UNPIVOT
		(
			Contact_No FOR ContactType IN ([Program Contact No_], [Program Contact 2 No_], [Ship-to Contact No_])
		) UP
		WHERE NULLIF(Contact_No, '') IS NOT NULL
	) SCP
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = SCP.Customer_No
		INNER JOIN dbo.[Examinetics$Option_Settings] OS ON OS.type = 'CONTACT_TYPE'
												AND OS.setting = 'ON DEMAND'
		INNER JOIN dbo.Examinetics$Contact C1 ON C1.No_ = SCP.Contact_No

		INNER JOIN
			(
				SELECT	EX2.ORG_ID		AS Parent_Customer_No
						, EX2.ORG_NAME	AS Parent_Customer_Name
						, EX1.ORG_ID	AS Customer_No
						, EX1.ORG_NAME	AS Customer_Name
				FROM DATAPIPE_PROD.[dbo].[EXM_CustomerHierarchy3] EX1
					INNER JOIN DATAPIPE_PROD.[dbo].[EXM_CustomerHierarchy3] EX2 ON EX2.ORG_ID = EX1.NAVISION_PARENT_ORG_ID
			) H ON H.Customer_No =  SCP.Customer_No COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE C.[Company No_] = @PARM_CLIENTID
		AND C.[Type] = 2 
		AND C.Inactive = 0

	UNION ALL
	-- Contacts set only on the Customer card (Site / Billing / Report-To) with no matching Additional Contacts row
	SELECT	C.[Company No_]	AS Company_No
			, C.[Company Name]	AS Company_Name
			, H.Parent_Customer_No
			, H.Parent_Customer_Name
			, C.No_				AS Customer_No
			, C.[Name]			AS Customer_Name
			, C.[Address]		AS Customer_Address
			, C.[City]			AS Customer_City
			, C.[County]		AS Customer_State
			, C.[Post Code]		AS Customer_Zip
			, C.[set_code]		AS SetCode
			, OS.option_index	AS Sort
			, CASE WHEN OS.abbreviation = 'Site' THEN OS.abbreviation + ' Coordinator' ELSE OS.abbreviation END AS Label
			, 0					AS Alternate
			, CC.Contact_No		AS Contact_No
			, C1.[Name] AS Contact_Name
			, C1.Address + CASE WHEN NULLIF(C1.[Address 2], '') IS NOT NULL THEN CHAR(10) + C1.[Address 2] ELSE '' END 
				+ CHAR(10) + COALESCE(NULLIF(C1.City, ''), '') + COALESCE(', ' + NULLIF(C1.County, ''), '') + COALESCE(' ' + NULLIF(C1.[Post Code], ''), '') AS Contact_Address
			, LTRIM(RTRIM(COALESCE(NULLIF(C1.[E-Mail], '') + CHAR(10), '')))
				+ LTRIM(COALESCE('Phone: ' + NULLIF(C1.[Phone No_], '') + COALESCE(CASE WHEN NULLIF(C1.[Extension No_], '') IS NOT NULL THEN ' X' + C1.[Extension No_] END, ''), ''))
				+ COALESCE(CHAR(10) + 'Mobile: ' + NULLIF(C1.[Mobile Phone No_], ''), '') AS Contact_Info
	FROM dbo.Examinetics$Contact C
		INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
		CROSS APPLY
			(
				VALUES	('SITE',		CUS.[Site Contact No_])
						, ('BILL-TO',	CUS.[Billing Contact No_])
						, ('REPORT-TO',	CUS.[Report-To Contact No_])
			) CC (ContactType, Contact_No)
		INNER JOIN dbo.[Examinetics$Option_Settings] OS ON OS.setting = CC.ContactType
													AND OS.type = 'CONTACT_TYPE'
		INNER JOIN dbo.Examinetics$Contact C1 ON C1.No_ = CC.Contact_No
										AND C1.Inactive = 0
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
		AND NULLIF(CC.Contact_No, '') IS NOT NULL
		AND NOT EXISTS
			(
				SELECT 1
				FROM dbo.[Examinetics$Additional Contacts] A
				WHERE A.customer_no = C.No_
					AND A.contact_no = CC.Contact_No
					AND A.type = CC.ContactType
			)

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
		, Sort				
		, Label				
		, Alternate			
		, Contact_No		
		, Contact_Name		
		, Contact_Address	
		, Contact_Info		
FROM #TBL_FINAL
WHERE Customer_No NOT IN (SELECT DISTINCT Parent_Customer_No FROM #TBL_FINAL)
	AND ((Alternate = 0 AND @PARM_ALTERNATE = 0) -- Do not include Alternates
		OR @PARM_ALTERNATE = 1) -- Include all
ORDER BY CASE WHEN Parent_Customer_No = Company_No THEN '00_NO_PARENT' ELSE Parent_Customer_Name END
		, Customer_Name
		, Sort
		, Alternate
