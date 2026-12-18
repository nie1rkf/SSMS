SELECT	COMP.[Company No_] AS Company_No
		, COMP.[Company Name] AS Company_Name
		, WOH.[Customer No_] AS Customer_No
		, WOH.[Customer Name] AS Customer_Name
			, CUS.Address + CASE WHEN NULLIF(CUS.[Address 2], '') IS NOT NULL THEN CHAR(10) + CUS.[Address 2] ELSE '' END 
				+ CHAR(10) + COALESCE(NULLIF(CUS.City, ''), '') + COALESCE(', ' + NULLIF(CUS.County, ''), '') + COALESCE(' ' + NULLIF(CUS.[Post Code], ''), '') AS Facility_Address
			, CASE	WHEN OS.abbreviation = 'Site'		AND CUS.[Site Contact No_] = AC.contact_no			THEN OS.abbreviation + ' Coordinator'
					WHEN OS.abbreviation = 'Site'		AND CUS.[Site Contact No_] <> AC.contact_no			THEN 'Alt-Site Coord'
					WHEN OS.abbreviation = 'Bill-To'	AND CUS.[Billing Contact No_] <> AC.contact_no		THEN 'Alt-Bill-To'
					WHEN OS.abbreviation = 'Report-To'	AND CUS.[Report-To Contact No_] <> AC.contact_no	THEN 'Alt-Report-To' ELSE OS.abbreviation END AS Label
			, AC.contact_no AS Contact_No
			, C.[Name] AS Contact_Name
			, LTRIM(RTRIM(COALESCE(NULLIF(C.[E-Mail], ''), ''))) AS Contact_Email
			, CASE	WHEN OS.abbreviation = 'Site'		AND CUS.[Site Contact No_] = AC.contact_no		THEN 0 
					WHEN OS.abbreviation = 'Bill-To'	AND CUS.[Billing Contact No_] = AC.contact_no	THEN 0 
					WHEN OS.abbreviation = 'Report-To'	AND CUS.[Report-To Contact No_] = AC.contact_no THEN 0 ELSE 1 END  AS Alternate
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Additional Contacts] AC ON AC.customer_no = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = AC.customer_no
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Option_Settings] OS ON OS.setting = AC.type
													AND OS.type = 'CONTACT_TYPE'
													AND OS.option_index = 3
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = AC.contact_no  
													AND C.inactive = 0
WHERE COMP.[Company No_] = '104320'
	AND YEAR(WOH.[Service Start Date]) = 2022
	AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
	--AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST', 'CANCELLED')