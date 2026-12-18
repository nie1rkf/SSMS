IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Company_No				VARCHAR(20)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(20)
	, Customer_Name			VARCHAR(50)
	, WO_No					VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, UNIT_Days				DEC(10,2)
	, RPR_revenue			DEC(10,2)
	, Prior_WO_No			VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_ AS WO_No
			, S.WO_Status 
			, S.Service_Start_Date
			, S.Service_End_Date
			, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT') AS UNIT_Days
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
			, WOH.[Prior Work Order No_] AS Prior_WO_No
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE service_type = 'MMP'
		AND YEAR(S.Service_Date) = 2017
		--AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

--SELECT * FROM #TBL_TEMP
-- 2017 To NEXT Testing
SELECT	T.Company_No			AS [2017_Company_No]
		, T.Company_Name		AS [2017_Company_Name]
		, T.Customer_No			AS [2017_Customer_No]
		, T.Customer_Name		AS [2017_Customer_Name]
		, T.WO_No				AS [2017_WO_No]	
		, T.WO_Status			AS [2017_WO_Status]
		, T.Service_Start_Date	AS [2017_Service_Start_Date]
		, T.Service_End_Date	AS [2017_Service_End_Date]
		, T.UNIT_Days			AS [2017_UNIT_Days]
		, T.RPR_revenue			AS [2017_RPR_revenue]
		, C.[Company No_]		AS NEXT_Company_No
		, C.[Company Name]		AS NEXT_Company_Name
		, WOH.[Customer No_]	AS NEXT_Customer_No
		, WOH.[Customer Name]	AS NEXT_Customer_Name
		, WOH.No_				AS NEXT_WO_No
		, S.WO_Status			AS NEXT_WO_Status
		, S.Service_Start_Date	AS NEXT_Service_Start_Date
		, S.Service_End_Date	AS NEXT_Service_End_Date
		, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT') AS NEXT_UNIT_Days
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS NEXT_RPR_revenue
		
FROM #TBL_TEMP T
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		ON T.WO_No = WOH.[Prior Work Order No_] COLLATE Latin1_General_100_CI_AS


-- 2018 With No 2017 Testing
SELECT	T.Company_No			AS [2018_Company_No]
		, T.Company_Name		AS [2018_Company_Name]
		, T.Customer_No			AS [2018_Customer_No]
		, T.Customer_Name		AS [2018_Customer_Name]
		, T.WO_No				AS [2018_WO_No]	
		, T.WO_Status			AS [2018_WO_Status]
		, T.Service_Start_Date	AS [2018_Service_Start_Date]
		, T.Service_End_Date	AS [2018_Service_End_Date]
		, T.UNIT_Days			AS [2018_UNIT_Days]
		, T.RPR_revenue			AS [2018_RPR_revenue]
		, C.[Company No_]		AS LAST_Company_No
		, C.[Company Name]		AS LAST_Company_Name
		, WOH.[Customer No_]	AS LAST_Customer_No
		, WOH.[Customer Name]	AS LAST_Customer_Name
		, WOH.No_				AS LAST_WO_No
		, S.WO_Status			AS LAST_WO_Status
		, S.Service_Start_Date	AS LAST_Service_Start_Date
		, S.Service_End_Date	AS LAST_Service_End_Date
		, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT') AS LAST_UNIT_Days
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS LAST_RPR_revenue
		
FROM #TBL_TEMP T
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		ON T.Prior_WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
WHERE (YEAR(S.Service_Start_Date) <> 2017 OR S.Service_Start_Date IS NULL)

