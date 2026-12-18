DECLARE @TBL_DESCRIPTIONS TABLE
(
	ORG9_ID			VARCHAR(12)
	, DESCRIPTION	VARCHAR(200)
)

INSERT INTO @TBL_DESCRIPTIONS
	SELECT	DISTINCT WOH.[Customer No_]
			, WOL.Description
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	WHERE Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		AND WOL.No_ IN ('1660','1690','1700','1710','1930','1940','3130','3140','5860','5870','6400','6440','6450','6460','6470','6480')
		AND [Service Start Date] BETWEEN '1/1/2012' AND GETDATE()

--SELECT * FROM @TBL_DESCRIPTIONS

SELECT	DISTINCT O2.[Company No_] AS ORG2_ID
		, O2.[Company Name] AS ORG2_NAME
		, O2.Address AS ORG2_ADDRESS
		, O2.City AS ORG2_CITY
		, O2.County AS ORG2_STATE
		, O2.[Post Code] AS ORG2_ZIPCODE
		, WOH.[Customer No_] AS ORG9_ID
		, O9.Name AS ORG9_NAME
		, O9.Address AS ORG9_ADDRESS
		, O9.City AS ORG9_CITY
		, O9.County AS ORG9_STATE
		, O9.[Post Code] AS ORG9_ZIPCODE
		, CUST.[Site Contact No_]
		, Nav_Reports.dbo.NAV_ContactName(CUST.[Site Contact No_], 10) AS SiteCoord_Name
		, Nav_Reports.dbo.NAV_ContactAddress(CUST.[Site Contact No_], 6) AS SiteCoord_phone
		, Nav_Reports.dbo.NAV_ContactAddress(CUST.[Site Contact No_], 7) AS SiteCoord_email
		, TEST_LIST
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	INNER JOIN dbo.Examinetics$Contact O9 ON O9.[No_] = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Contact O2 ON O2.[No_] = O9.[Company No_]
	LEFT OUTER JOIN dbo.Examinetics$Customer CUST ON CUST.[No_] = WOH.[Customer No_]
	INNER JOIN
		(
				SELECT DISTINCT ORG9_ID,
					STUFF(
							(	SELECT ', ' + DESCRIPTION
								FROM @TBL_DESCRIPTIONS 
								WHERE ORG9_ID = T.ORG9_ID 
								FOR XML PATH('')),1,1,''
							) AS TEST_LIST
				FROM @TBL_DESCRIPTIONS T 
		) T1 ON T1.ORG9_ID = WOH.[Customer No_]

WHERE Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND WOL.No_ IN ('1660','1690','1700','1710','1930','1940','3130','3140','5860','5870','6400','6440','6450','6460','6470','6480')
	AND [Service Start Date] BETWEEN '1/1/2012' AND GETDATE()
ORDER BY ORG2_NAME