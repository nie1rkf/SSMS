/*
SELECT	YR
		, Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, Site_Contact
		, Site_Contact_First_name
		, Site_Contact_Address
		, Site_Contact_City
		, Site_Contact_State
		, Site_Contact_ZipCode
		, Site_Contact_CSZ
		, Site_Contact_Country
		, Site_Contact_Email
		, Net_Terms
		, Contract_No
		, Contract_Type
FROM
(
	SELECT	DISTINCT YEAR(S.Service_Date) AS YR
			, C.[Company No_]		AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, CON.Name				AS Site_Contact
			, CASE WHEN CHARINDEX(' ', CON.Name) = 0 THEN CON.Name ELSE LEFT(CON.Name, CHARINDEX(' ', CON.Name) - 1) END AS Site_Contact_First_name
			, CON.Address			AS Site_Contact_Address
			, CON.City				AS Site_Contact_City
			, CON.County			AS Site_Contact_State
			, CON.[Post Code]		AS Site_Contact_ZipCode
			, CON.City 
				+ CASE WHEN NULLIF(CON.County, '') IS NULL THEN '' ELSE ', ' + CON.County END
				+ CASE WHEN NULLIF(CON.[Post Code], '') IS NULL THEN '' ELSE + ' ' + CON.[Post Code] END AS Site_Contact_CSZ
			, CON.[Country_Region Code] AS Site_Contact_Country
			, CON.[E-Mail]			AS Site_Contact_Email
			, CUST.[Payment Terms Code] AS Net_Terms
			, CC.Contract_No		AS Contract_No
			, CONT.contract_type	AS Contract_Type
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
											AND COALESCE(NULLIF(C.Source, ''), 'EXAMINETICS') IN ('EXAMINETICS', 'ENVIROMED', 'IHI', 'OTG')
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
		INNER JOIN dbo.[Examinetics$Customer] CUST
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts CC 
				INNER JOIN dbo.Examinetics$Contract CONT ON CONT.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	WHERE YEAR(S.Service_Date) = YEAR(DATEADD(YEAR, 1, GETDATE()))-- AND D.AccountingPeriodQuarter = 1))
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'CLOSED')
		AND CONT.contract_type <> 'CLIENT CONTRACT'
		AND C.[Company No_] NOT IN ('100010', '100000')

	UNION ALL
	SELECT	DISTINCT YEAR(S.Service_Date) AS YR
			, C.[Company No_] AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, CON.Name				AS Site_Contact
			, CASE WHEN CHARINDEX(' ', CON.Name) = 0 THEN CON.Name ELSE LEFT(CON.Name, CHARINDEX(' ', CON.Name) - 1) END AS Site_Contact_First_name
			, CON.Address			AS Site_Contact_Address
			, CON.City				AS Site_Contact_City
			, CON.County			AS Site_Contact_State
			, CON.[Post Code]		AS Site_Contact_ZipCode
			, CON.City 
				+ CASE WHEN NULLIF(CON.County, '') IS NULL THEN '' ELSE ', ' + CON.County END
				+ CASE WHEN NULLIF(CON.[Post Code], '') IS NULL THEN '' ELSE + ' ' + CON.[Post Code] END AS Site_Contact_CSZ
			, CON.[Country_Region Code] AS Site_Contact_Country
			, CON.[E-Mail]			AS Site_Contact_Email
			, CUST.[Payment Terms Code] AS Net_Terms
			, CC.Contract_No		AS Contract_No
			, CONT.contract_type	AS Contract_Type
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
											--AND COALESCE(NULLIF(C.Source, ''), 'EXAMINETICS') IN ('EXAMINETICS', 'ENVIROMED', 'IHI', 'OTG')
		INNER JOIN dbo.[Examinetics$Customer] CUST
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts CC 
				INNER JOIN dbo.Examinetics$Contract CONT ON CONT.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	WHERE S.WO_Status = 'OPEN'
		AND YEAR(S.Service_Date) = YEAR(DATEADD(YEAR, 0, GETDATE()))
 		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND C.[Company No_] NOT IN ('100010', '100000')
		AND CONT.contract_type <> 'CLIENT CONTRACT'
) X
WHERE Site_Contact_Email <> ''
and Net_Terms <> 'NET 30'

--and Customer_No in (
-- '150292' 
--, '244170'
--, '231103'
--, '238828'
--, '226690'
--, '260002'
--, '240471'
--, '251609'
--, '159596'
--)
ORDER BY Site_Contact
*/
-- 2021
-- 8393 Total WO's that are Service Types of AUDIO, MMP, XRAY
-- 7291 distinct Customers
-- Subtract 351 Sources not in EXAMINETICS, ENVIROMED, IHI, OTG (6940)
-- Subtract 2383 CLIENT CONTRACT Customers (4557)
-- Subtract 98 WO Status of CANCELLED, LOST, or CLOSED
-- Net Total of 4459

-- 2020
-- 4010 Total WO's that are Service Types of AUDIO, MMP, XRAY
-- 3631 distinct Customers
-- Subtract 338 Sources not in EXAMINETICS, ENVIROMED, IHI, OTG (3293)
-- Subtract 620 CLIENT CONTRACT Customers (2673)
-- Net Total of 2673

-- Combined total distinct Customers 7132


--================================================================================================================================
-- Code for the Data Driven Subscription
--================================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Salesperson_Code		VARCHAR(10) COLLATE Latin1_General_100_CI_AS
	, Salesperson_Name		VARCHAR(50) COLLATE Latin1_General_100_CI_AS
	, Salesperson_Title		VARCHAR(50) COLLATE Latin1_General_100_CI_AS
	, Salesperson_Office	VARCHAR(50) COLLATE Latin1_General_100_CI_AS
	, Salesperson_Mobile	VARCHAR(50) COLLATE Latin1_General_100_CI_AS
 	, Salesperson_Email		VARCHAR(50) COLLATE Latin1_General_100_CI_AS
)

INSERT INTO #TBL_TEMP (Salesperson_Code, Salesperson_Name, Salesperson_Title, Salesperson_Office, Salesperson_Mobile, Salesperson_Email)
VALUES
  ('SGAY', 'Stephen Gay', 'National Account Manager', '913.748.2055 :office', '267.210.4362 :mobile', 'stephen.gay@examinetics.com')
, ('JOCONNOR', 'Jason O’Connor', 'Regional Sales Manager', '913.748.2078 :office', '913.424.5333 :mobile', 'jason.oconnor@examinetics.com')
, ('CDOERSTE', 'Clay Doerste', 'Regional Sales Manager', '913.748.2098 :office', '913.205.4144 :mobile', 'clay.doerste@examinetics.com')
, ('BBLACK', 'Brian Black', 'Regional Sales Manager', '913.748.2070 :office', '815.914.7702 :mobile', 'brian.black@examinetics.com')
, ('KCHICK', 'Kim Chick', 'Commercial Excellence and West Coast Manager', '913.323.2454 :office', '469.438.3920 :mobile', 'Kim.Chick@examinetics.com')
, ('MSTERRETT', 'Micheal Sterrett', 'Vice President – Sales', '913-748-2097 :office', '913-484-8752 :mobile', 'msterrett@examinetics.com')

SELECT	X.Customer_No
		, X.Customer_Name
		, X.Site_Contact
		, X.Site_Contact_Email
		, 'Kim.Chick@examinetics.com'	AS CC_Site_Contact_Email
		, 'Examinetics Terms And Conditions For ' + X.Customer_Name AS SUBJECT
		, '<html><head><style>body {font-family: Calibri;font-size: 16px;}</style></head>'
			+ '<body><table width="50%" MAX-width="800px" cellspacing="0" cellpadding="0"><tr><td>'
			+ '<p>Dear ' + X.Site_Contact + ',</p>'
			+ '<p>Please review the attached updated Examinetics Terms and Conditions, which will replace the prior Terms and Conditions in 60 days, or when we schedule your next testing. These revised Terms and Conditions have been updated to better align with several standard market practices.</p>'
			+ '<p>Most significantly, we are pleased to inform you that we have decreased our cancelation fee from 90% to 50% of the original scheduled revenue.</p>'
			+ '<p>Furthermore, to provide increased transparency, we will be providing our clients with timely notification of any Standard Price List updates. Going forward, in the event our Standard Price List changes, we will notify you with an email in the quarter preceding your annual testing anniversary date.  We have also added terms for an equipment usage fee, as well as safety, sanitation and fuel surcharges.</p>'
			+ '<p>By scheduling your next testing, you acknowledge the Terms and Conditions.</p>'
			+ '<p>We hope you welcome these accommodations as we continue to improve the experience for our clients.</p>'
			+ '<p>We also hope that you are staying healthy and safe in these trying times.</p>'
			+ '<p>All the best, your compliance testing partner,<br><br></p>'
			+ '</td></tr>'
			+ '<tr><td>'
			+ '<p>' + T.Salesperson_Name + '<br>'
			+  T.Salesperson_Title + '</p>'
			+ '</td></tr>'
			+ '<tr><td>'
			+ '<p style="font-family: Calibri;font-size: 20px;color:#00287d;"><b>examinetics</b></p>'
			+ '</td></tr>'
			+ '<tr><td>'
			+ '<p>800.946.7228: toll free<br>'
			+ T.Salesperson_Office + '<br>'
			+ T.Salesperson_Mobile + '<br>'
			+ '<a href="mailto:' + T.Salesperson_Email + '" style="color:#0050e1;"><b>' + T.Salesperson_Email + '</b></a><br>'
			+ '<a href="https://www.examinetics.com?utm_source=examinetics-internal&utm_medium=email&utm_campaign=WRECopyB" style="color:#0050e1;"><b>www.examinetics.com</b></a></p>'
			+ '</td></tr></table></body>' AS COMMENTS
			, X.contract_no
			, X.contract_type

FROM
(
	SELECT	DISTINCT WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, CON.Name				AS Site_Contact
			, CON.[E-Mail]			AS Site_Contact_Email
			, C.[Salesperson Code]	AS Salesperson_Code
			, CONT.contract_no
			, CONT.contract_type
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
											AND COALESCE(NULLIF(C.Source, ''), 'EXAMINETICS') IN ('EXAMINETICS', 'ENVIROMED', 'IHI', 'OTG')
											AND C.Inactive = 0
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
		INNER JOIN dbo.[Examinetics$Customer] CUST
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts CC 
				INNER JOIN dbo.Examinetics$Contract CONT ON CONT.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	WHERE YEAR(S.Service_Date) = YEAR(DATEADD(YEAR, 1, GETDATE()))-- AND D.AccountingPeriodQuarter = 1))
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'CLOSED')
		AND CONT.contract_type <> 'CLIENT CONTRACT'
		AND C.[Company No_] NOT IN ('100010', '100000')

	UNION ALL
	SELECT	DISTINCT WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, CON.Name				AS Site_Contact
			, CON.[E-Mail]			AS Site_Contact_Email
			, C.[Salesperson Code]	AS Salesperson_Code
			, CONT.contract_no
			, CONT.contract_type
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
											--AND COALESCE(NULLIF(C.Source, ''), 'EXAMINETICS') IN ('EXAMINETICS', 'ENVIROMED', 'IHI', 'OTG')
											AND C.Inactive = 0
		INNER JOIN dbo.[Examinetics$Customer] CUST
				LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUST.[Site Contact No_]
			ON CUST.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimContracts CC 
				INNER JOIN dbo.Examinetics$Contract CONT ON CONT.contract_no = CC.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	WHERE S.WO_Status = 'OPEN'
		AND YEAR(S.Service_Date) = YEAR(DATEADD(YEAR, 0, GETDATE()))
 		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND C.[Company No_] NOT IN ('100010', '100000')
		AND CONT.contract_type <> 'CLIENT CONTRACT'
) X
	LEFT OUTER JOIN #TBL_TEMP T ON T.Salesperson_Code = X.Salesperson_Code COLLATE Latin1_General_100_CI_AS
WHERE Site_Contact_Email <> ''
	AND T.Salesperson_Code IS NOT NULL
	--AND LEFT(Site_Contact, 1) = 'b' 
ORDER BY Site_Contact

SELECT * FROM dbo.Examinetics$Contact WHERE CHARINDEX('Vitro', Name) > 0
select * from dbo.Examinetics$Customer where [Site Contact No_] = '265991'

-- A - 418, 22 Errors
-- B - 417, 5 Errors
-- C - 559, 0 Errors
-- D - 608, 2 Errors
-- E - 193, 0 Errors
-- F - 58, 0 Errors
-- G - 182, 0 Errors
-- H - 98, 0 Errors
-- I - 30, 0 Errors
-- J - 1284, 2 Errors
-- K - 393, 0 Errors
-- L - 311, 1 Error
-- M - 619, 1 Error
-- N - 149, 0 Errors
-- O - 173, 0 Errors
-- P - 200, 1 Error
-- Q - 8, 0 Errors
-- R - 471, 2 Errors
-- S - 513, 2 Errors
-- T - 460, 1 Error
-- U - 0, 0 Errors
-- V - 72, 1 Error
-- W - 82, 0 Errors
-- X - 0, 0 Errors
-- Y - 16, 0 Errors
-- Z - 24, 0 Errors