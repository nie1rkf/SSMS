DECLARE @PARM_CLIENTID	VARCHAR(12)

SET @PARM_CLIENTID	= '102050'

SELECT	C.[Company No_]								AS Company_No
		, C.[Company Name]							AS Company_Name
		, C.No_										AS Customer_No
		, C.Name									AS Customer_Name
		, C.City									AS Customer_City
		, C.County									AS Customer_State
		, C.[Post Code]								AS Customer_ZipCode
		, CUST.[Site Contact No_]					AS Site_Contact_No
		, CON.SiteCoord_Name						AS SiteCoord_Name
		, CON.SiteCoord_Address						AS SiteCoord_Address
		, CON.SiteCoord_CSZ							AS SiteCoord_CSZ
		, CON.SiteCoord_phone						AS SiteCoord_phone
		, CON.SiteCoord_email						AS SiteCoord_email
FROM dbo.[Examinetics$Contact] C
	INNER JOIN dbo.[Examinetics$Customer] CUST ON CUST.No_ = C.No_
	LEFT OUTER JOIN
		(
			SELECT	C1.No_					AS Contact_No 
					, CASE	WHEN S.Description <> '' 
						THEN S.Description + ' ' + C1.[Name] 
						ELSE C1.[Name] END	AS SiteCoord_Name
					, C1.Address			AS SiteCoord_Address
					, COALESCE(C1.[City], 0) + ', ' + COALESCE(C1.[County], 0) + ' ' + COALESCE([Post Code], 0) AS SiteCoord_CSZ 
					, C1.[Phone No_]		AS SiteCoord_phone
					, C1.[E-Mail]			AS SiteCoord_email
			FROM EXAM_PROD.dbo.Examinetics$Contact C1
				LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Salutation S ON S.Code = C1.[Salutation Code]
		) CON ON CON.Contact_No = CUST.[Site Contact No_]
where C.[Company No_] = @PARM_CLIENTID
	AND C.Inactive = 0

