DECLARE @PARM_WO	VARCHAR(20)
SET @PARM_WO = '309005'

SELECT	CompInfo.No_				AS Company_ContactNo
		, CompInfo.Name				AS Company_ContactName
		, CompInfo.Address			AS Company_Address1
		, CompInfo.[Address 2]		AS Company_Address2
		, CompInfo.City				AS Company_City
		, CompInfo.County			AS Company_State
		, CompInfo.[Post Code]		AS Company_Zip

		, FacInfo.[No_]				AS Facility_No
		, FacInfo.Name				AS Facility_Name
		, FacInfo.Address			AS Facility_Address
		, FacInfo.[Address 2]		AS Facility_Address2
		, FacInfo.City				AS Facility_City
		, FacInfo.County			AS Facility_State
		, FacInfo.[Post Code]		AS Facility_Zip
		, FacInfo.[set_code]		AS Facility_SetCode

		, CoInfo.[Site Contact No_]																		AS Company_SiteCoord_No
		, ISNULL(Nav_Reports.dbo.NAV_ContactName(CoInfo.[Site Contact No_], 10), 'Facility Address')	AS Company_SiteCoord_Name
		, Nav_Reports.dbo.NAV_ContactAddress(CoInfo.[Site Contact No_], 6)								AS Company_SiteCoord_phone
		, Nav_Reports.dbo.NAV_ContactAddress(CoInfo.[Site Contact No_], 11)								AS Company_SiteCoord_mobile
		, Nav_Reports.dbo.NAV_ContactAddress(CoInfo.[Site Contact No_], 7)								AS Company_SiteCoord_email
		, Nav_Reports.dbo.NAV_ContactAddress(CoInfo.[Site Contact No_], 20)								AS Company_SiteCoord_fax

		, CustInfo.[Site Contact No_]																	AS Facility_SiteCoord_No
		, ISNULL(Nav_Reports.dbo.NAV_ContactName(CustInfo.[Site Contact No_], 10), 'Facility Address')	AS Facility_SiteCoord_Name
		, Nav_Reports.dbo.NAV_ContactAddress(CustInfo.[Site Contact No_], 6)							AS Facility_SiteCoord_phone
		, Nav_Reports.dbo.NAV_ContactAddress(CustInfo.[Site Contact No_], 11)							AS Facility_SiteCoord_mobile
		, Nav_Reports.dbo.NAV_ContactAddress(CustInfo.[Site Contact No_], 7)							AS Facility_SiteCoord_email
		, Nav_Reports.dbo.NAV_ContactAddress(CustInfo.[Site Contact No_], 20)							AS Facility_SiteCoord_fax

		, WOH.No_	AS WO_No
		, CONVERT(VARCHAR(10), WOH.[Service Start Date], 101) + ' To ' + CONVERT(VARCHAR(10), WOH.[Service End Date], 101)	AS Service_Dates
		, UN.UNIT_No

FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact FacInfo ON FacInfo.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Contact CompInfo ON CompInfo.No_ = FacInfo.[Company No_]
	INNER JOIN dbo.Examinetics$Customer CustInfo ON CustInfo.No_ = FacInfo.[No_]
	INNER JOIN dbo.Examinetics$Customer CoInfo ON CoInfo.No_ = FacInfo.[Company No_]
	LEFT OUTER JOIN
		(
			SELECT	[Work Order No_] AS WO_No
					,  No_	AS UNIT_No
					, MIN([Line No_]) AS Line_No
			FROM dbo.[Examinetics$Resource Schedule Entry]
			WHERE Type = 2
			GROUP BY [Work Order No_]
					,  No_
		) UN ON UN.WO_No = WOH.No_
WHERE WOH.No_ = @PARM_WO
	

SELECT * FROM dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = '316062'
select * FROM dbo.[Examinetics$Work Order Header] where No_ = '316062'

