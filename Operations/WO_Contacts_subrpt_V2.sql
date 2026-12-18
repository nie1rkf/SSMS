DECLARE @PARM_WO VARCHAR(20)
SET @PARM_WO = '361147'
--SET @PARM_WO = '258192'

IF OBJECT_ID('tempdb..#TBL_CONTACTS') IS NOT NULL
	DROP TABLE #TBL_CONTACTS

CREATE TABLE #TBL_CONTACTS
(
	Customer_No				VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Sort					INT
	, ContactLabel			VARCHAR(20)
	, Contact_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Use_Facility_Address	INT
	, Alternate				INT
)

INSERT INTO #TBL_CONTACTS
	SELECT	Customer_No
			, Sort
			, ContactLabel
			, Contact_No
			, Use_Facility_Address
			, Alternate
	FROM
	(
		SELECT	Customer_No
				, CASE ContactLabel
					WHEN 'Site Coordinator'	THEN 1
					WHEN 'Bill-To'			THEN 2
					WHEN 'Report-To'		THEN 3 END AS Sort
				, ContactLabel
				, Contact_No
				, 0 AS Use_Facility_Address
				, 0 AS Alternate
		FROM	
		(
			SELECT	CUS.No_	AS Customer_No
					, CUS.[Site Contact No_]		AS [Site Coordinator]
					, CUS.[Billing Contact No_]		AS [Bill-To]
					, CUS.[Report-To Contact No_]	AS [Report-To]
			FROM dbo.Examinetics$Customer CUS
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.[Customer No_] = CUS.No_
																AND WOH.No_ = @PARM_WO
		) A
		UNPIVOT(Contact_No FOR ContactLabel in ([Site Coordinator], [Bill-To], [Report-To])) P
	) T
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = T.Contact_No  
											AND C.Inactive = 0

--SELECT * FROM #TBL_CONTACTS

SELECT	WO_No
		, Customer_No
		, Sort
		, Label
		, Contact_No
		, Contact_Name + CASE WHEN use_facility_address = 1 AND LEN(Facility_Address) > 1 THEN Facility_Address ELSE Contact_Address END AS Contact_Info1
		, Contact_Info2
		, Alternate
		, inactive
FROM
(
	SELECT	WOH.No_						AS WO_No
			, WOH.[Customer No_] AS Customer_No
			, AC.Use_Facility_Address
			, CUS.Address + CASE WHEN NULLIF(CUS.[Address 2], '') IS NOT NULL THEN CHAR(10) + CUS.[Address 2] ELSE '' END 
				+ CHAR(10) + COALESCE(NULLIF(CUS.City, ''), '') + COALESCE(', ' + NULLIF(CUS.County, ''), '') + COALESCE(' ' + NULLIF(CUS.[Post Code], ''), '') AS Facility_Address
			, AC.Sort
			, AC.ContactLabel AS Label
			, AC.contact_no AS Contact_No
			, CASE WHEN S.Description <> '' THEN S.Description + ' ' + C.[Name] ELSE C.[Name] END AS Contact_Name
			, CHAR(10) + C.Address + CASE WHEN NULLIF(C.[Address 2], '') IS NOT NULL THEN CHAR(10) + C.[Address 2] ELSE '' END 
				+ CHAR(10) + COALESCE(NULLIF(C.City, ''), '') + COALESCE(', ' + NULLIF(C.County, ''), '') + COALESCE(' ' + NULLIF(C.[Post Code], ''), '') AS Contact_Address
			, LTRIM(RTRIM(COALESCE(NULLIF(C.[E-Mail], '') + CHAR(10), '')))
				+ LTRIM(COALESCE('Phone: ' + NULLIF(C.[Phone No_], '') + COALESCE(CASE WHEN NULLIF(C.[Extension No_], '') IS NOT NULL THEN ' X' + C.[Extension No_] END, '') + CHAR(10), ''))
				+ COALESCE('Mobile: ' + NULLIF(C.[Mobile Phone No_], ''), '') AS Contact_Info2
			, AC.Alternate
			, C.inactive
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN
			(
				SELECT	Customer_No				
						, Sort					
						, ContactLabel			
						, Contact_No			
						, Use_Facility_Address	
						, Alternate				
				FROM #TBL_CONTACTS

				UNION
				SELECT	A.customer_no	AS Customer_No
						, CASE A.[TYPE]
							WHEN 'SITE'		THEN 1
							WHEN 'BILL-TO'	THEN 2
							WHEN 'REPORT-TO' THEN 3 END AS Sort
						, CASE A.[TYPE]
							WHEN 'SITE'		THEN 'Alt-Site Coord'
							WHEN 'BILL-TO'	THEN 'Alt-Bill-To'
							WHEN 'REPORT-TO' THEN 'Alt-Report-To' END AS ContactLabel
						, contact_no			AS Contact_No
						, use_facility_address	AS Use_Facility_Address
						, 1 AS Alternate
				FROM dbo.[Examinetics$Work Order Header] WOH1
					INNER JOIN dbo.[Examinetics$Additional Contacts] A ON A.customer_no = WOH1.[Customer No_]
				WHERE WOH1.No_ = @PARM_WO
					AND contact_no <> ''
					AND contact_no NOT IN (SELECT Contact_No FROM #TBL_CONTACTS)
			) AC ON AC.Customer_No = WOH.[Customer No_]
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = AC.contact_no  
		LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C.[Salutation Code]
	WHERE WOH.No_ = @PARM_WO
		AND C.inactive = 0
) T
ORDER BY T.Sort
		, T.Alternate



SELECT      WO_No
            , Sort
            , Label
            , Contact_No
            , Contact_Name + CASE WHEN use_facility_address = 1 AND LEN(Facility_Address) > 1 THEN Facility_Address ELSE Contact_Address END AS Contact_Info1
            , Contact_Info2
            , Alternate
            , inactive
FROM
(
      SELECT      WOH.No_                                   AS WO_No
                  , AC.use_facility_address
                  , CUS.Address + CASE WHEN NULLIF(CUS.[Address 2], '') IS NOT NULL THEN CHAR(10) + CUS.[Address 2] ELSE '' END 
                        + CHAR(10) + COALESCE(NULLIF(CUS.City, ''), '') + COALESCE(', ' + NULLIF(CUS.County, ''), '') + COALESCE(' ' + NULLIF(CUS.[Post Code], ''), '') AS Facility_Address
                  , OS.option_index AS Sort
                  , CASE      WHEN OS.abbreviation = 'Site'       AND (CUS.[Site Contact No_] = AC.contact_no               or ac.source = 'P') THEN OS.abbreviation + ' Coordinator'
                              WHEN OS.abbreviation = 'Site'       AND (CUS.[Site Contact No_] <> AC.contact_no        or ac.source = 'A') THEN 'Alt-Site Coord'
                              WHEN OS.abbreviation = 'Bill-To'    AND (CUS.[Billing Contact No_] <> AC.contact_no         or ac.source = 'A') THEN 'Alt-Bill-To'
                              WHEN OS.abbreviation = 'Report-To'  AND (CUS.[Report-To Contact No_] <> AC.contact_no   or ac.source = 'A') THEN 'Alt-Report-To' ELSE OS.abbreviation END AS Label
                  , AC.contact_no AS Contact_No
                  , CASE WHEN S.Description <> '' THEN S.Description + ' ' + C.[Name] ELSE C.[Name] END AS Contact_Name
                  , CHAR(10) + C.Address + CASE WHEN NULLIF(C.[Address 2], '') IS NOT NULL THEN CHAR(10) + C.[Address 2] ELSE '' END 
                        + CHAR(10) + COALESCE(NULLIF(C.City, ''), '') + COALESCE(', ' + NULLIF(C.County, ''), '') + COALESCE(' ' + NULLIF(C.[Post Code], ''), '') AS Contact_Address
                  , LTRIM(RTRIM(COALESCE(NULLIF(C.[E-Mail], '') + CHAR(10), '')))
                        + LTRIM(COALESCE('Phone: ' + NULLIF(C.[Phone No_], '') + COALESCE(CASE WHEN NULLIF(C.[Extension No_], '') IS NOT NULL THEN ' X' + C.[Extension No_] END, '') + CHAR(10), ''))
                        + COALESCE('Mobile: ' + NULLIF(C.[Mobile Phone No_], ''), '') AS Contact_Info2
                  , CASE      WHEN OS.abbreviation = 'Site' AND (CUS.[Site Contact No_] = AC.contact_no or ac.source = 'P') THEN 0 
                              WHEN OS.abbreviation = 'Bill-To' AND CUS.[Billing Contact No_] = AC.contact_no THEN 0 
                              WHEN OS.abbreviation = 'Report-To' AND CUS.[Report-To Contact No_] = AC.contact_no THEN 0 ELSE 1 END  AS Alternate
                  , C.inactive
      FROM dbo.[Examinetics$Work Order Header] WOH
            INNER JOIN 
            (
                  select [Customer No_] as 'CUSTOMER_NO', 'SITE' as type, cusi.[Site Contact No_] 'contact_no', 0 as use_facility_address, 'P' as Source
                        from dbo.[Examinetics$Work Order Header] woh2 
                        join Examinetics$Customer cusi on woh2.[Customer No_] = cusi.no_ 
                        join Examinetics$Contact coni on coni.no_ = cusi.[Site Contact No_] 
                        where woh2.no_ = @PARM_WO
                        and cusi.[Site Contact No_] <> ''
                        and coni.Inactive = 0                     --and cusi.[Site Contact No_] 
                  union all
                  select [Customer No_], 'BILL-TO' as type, cusi.[Billing Contact No_] , 0 as use_facility_address, 'P' as Source
                        from dbo.[Examinetics$Work Order Header] woh2 
                        join Examinetics$Customer cusi on woh2.[Customer No_] = cusi.no_ 
                        join Examinetics$Contact coni on coni.no_ = cusi.[Billing Contact No_] 
                        where woh2.no_ = @PARM_WO
                        and cusi.[Billing Contact No_] <> ''
                        and coni.Inactive = 0
                  union all 
                  select [Customer No_], 'REPORT-TO' as type, cusi.[Report-To Contact No_] , 0 as use_facility_address, 'P' as Source
                        from dbo.[Examinetics$Work Order Header] woh2 
                        join Examinetics$Customer cusi on woh2.[Customer No_] = cusi.no_ 
                        join Examinetics$Contact coni on coni.no_ = cusi.[Report-To Contact No_] 
                        where woh2.no_ = @PARM_WO
                        and cusi.[Report-To Contact No_] <> ''
                        and coni.Inactive = 0

                  UNION all 

                  select distinct   aci.customer_no, aci.type, aci.contact_no  , aci.use_facility_address  , 'Alt' as Source
                        from dbo.[Examinetics$Additional Contacts] ACI 
                        join dbo.[Examinetics$Work Order Header] woh2 on woh2.[Customer No_] = aci.customer_no
                        join Examinetics$Contact coni on coni.no_ = aci.contact_no 
                        left outer join Examinetics$Customer cs on cs.no_ = aci.[customer_no] and cs.[Site Contact No_] = aci.contact_no and aci.type = 'SITE'
                        left outer join Examinetics$Customer cb on cb.no_ = aci.[customer_no] and cb.[Billing Contact No_] = aci.contact_no and aci.type = 'BILL-TO'
                        left outer join Examinetics$Customer cr on cr.no_ = aci.[customer_no] and cr.[Report-To Contact No_] = aci.contact_no and aci.type = 'REPORT-TO'
                        where woh2.no_ = @PARM_WO
                        and aci.contact_no <> ''
                        and coni.Inactive = 0 
                        and cs.no_ is null
                        and cb.no_ is null
                        and cr.no_ is null 

            ) AC ON AC.customer_no = WOH.[Customer No_]
            INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = AC.customer_no
            INNER JOIN dbo.[Examinetics$Option_Settings] OS ON OS.setting = AC.type
                                                                                    AND OS.type = 'CONTACT_TYPE'
            INNER JOIN dbo.Examinetics$Contact C ON C.No_ = AC.contact_no  
            LEFT OUTER JOIN dbo.Examinetics$Salutation S ON S.Code = C.[Salutation Code]
      WHERE  C.inactive = 0
            AND WOH.No_ = @PARM_WO
) T
