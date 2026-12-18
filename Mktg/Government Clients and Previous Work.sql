
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	NAISC_Code			VARCHAR(20)
	, NAISC_Description	VARCHAR(150)
	, Company_No		VARCHAR(20)
	, Company_Name		VARCHAR(50)
	, Customer_No		VARCHAR(20)
	, Customer_Name		VARCHAR(50)
	, Customer_Address	VARCHAR(50)
	, Customer_City		VARCHAR(30)
	, Customer_State	VARCHAR(30)
	, Postal_Code		VARCHAR(20)
	, Site_Contact_Name	VARCHAR(50)
	, Site_Contact_Phone VARCHAR(50)
	, Site_Contact_Email VARCHAR(256)
	, Inactive			VARCHAR(5)
)

INSERT INTO #TBL_TEMP
	SELECT	C.NAISC_code			AS NAISC_Code
			, N.Description			AS NAISC_Description
			, CUS.company_no		AS Company_No
			, C.[Company Name]		AS Company_Name
			, CUS.No_				AS Customer_No
			, CUS.Name				AS Customer_Name
			, CUS.Address			AS Customer_Address
			, CUS.City				AS Customer_City
			, CUS.County			AS Customer_State
			, CUS.[Post Code]		AS Postal_Code
			, CON.Name				AS Site_Contact_Name
			, CON.[Phone No_]		AS Site_Contact_Phone
			, CON.[E-Mail]			AS Site_Contact_Email
			, CASE WHEN CUS.Inactive = 0 THEN 'No' ELSE 'Yes' END	AS Inactive
	FROM dbo.Examinetics$Customer CUS
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CUS.No_
		LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
		INNER JOIN dbo.Examinetics$NAICS_Codes N on N.Code = C.NAISC_code
	WHERE LEFT(N.Code, 2) = 92
		AND C.Type = 2

SELECT	DISTINCT T.NAISC_Code			
		, T.NAISC_Description	
		, T.Company_No		
		, T.Company_Name		
		, T.Customer_No		
		, T.Customer_Name		
		, T.Customer_Address	
		, T.Customer_City		
		, T.Customer_State	
		, T.Postal_Code
		, T.Site_Contact_Name	
		, T.Site_Contact_Phone
		, T.Site_Contact_Email
		, T.Inactive		
		, WOH.No_	AS WO_No
		, S.Service_Date
		, WOH.service_type AS Service_Type
		, S.WO_Status
		, (SELECT SUM(COALESCE(NULLIF([No_ Completed], 0), NULLIF([No_ Serviced], 0), NULLIF([No_ Scheduled], 0))) FROM dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = WOH.No_ AND Type IN ('Panel', 'Test')) AS No_Completed
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS Revenue
		, STUFF((	SELECT DISTINCT ';' + LTRIM(RTRIM(Description))
					FROM dbo.[Examinetics$Work Order Line]
					WHERE [Work Order No_] = WOH.No_
						AND Type IN ('Panel', 'Test')
					FOR XML PATH('')),1,1,''
				) AS Service_Descriptions
FROM #TBL_TEMP T
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		ON WOH.[Customer No_] = T.Customer_No COLLATE Latin1_General_100_CI_AS

WHERE NAISC_Code = '928110'
ORDER BY T.Company_Name
		, T.Customer_Name
		, S.Service_Date