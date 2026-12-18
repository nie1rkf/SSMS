SELECT	CASE WHEN ProcessedStatus & 1024 = 1024 THEN 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END AS CATEGORY
		, T.ClientCode
		, C.Inactive
		, C.No_ AS NAVISION_Cust_No
		, C.Name AS NAVISION_Cust_Name
		, T.Location_Description
		, T.Location_Address
		, T.Location_City
		, T.Location_State
		, T.Location_Postal_Code
		, T.DOT_Van_Location
		, T.DOT_Van_Description
		, C.Inactive
		, C.No_ AS NAVISION_Cust_No
		, C.Name AS NAVISION_Cust_Name
		, COUNT(*) AS EMP_CT
FROM dbo.EXM_EMPLOYEE_FEED_100692 T
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.Client_Code = T.ClientCode COLLATE SQL_Latin1_General_CP1_CI_AS
													and c.Inactive = 0
WHERE LOG_ID = (SELECT MAX(LOG_ID) from dbo.EXM_EMPLOYEE_FEED_100692)
	AND (ProcessedStatus & 1024 = 1024 OR ProcessedStatus & 32 = 32)
GROUP BY 
		CASE WHEN ProcessedStatus & 1024 = 1024 THEN 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, ClientCode
		, C.Inactive
		, C.No_
		, C.Name
		, T.Location_Description
		, T.Location_Address
		, T.Location_City
		, T.Location_State
		, T.Location_Postal_Code
		, T.DOT_Van_Location
		, T.DOT_Van_Description
ORDER BY COUNT(*) DESC

