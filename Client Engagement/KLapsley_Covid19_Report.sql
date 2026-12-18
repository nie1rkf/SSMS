SELECT	Company_No
		, Company_Name
		--, Customer_No
		--, Customer_Name
		, Yr
		, Mon
		, Description
		, COUNT(WO_No) AS WO_CT
		, SUM(Revenue)	AS Revenue
FROM
(
	SELECT	C.[Company No_]			AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.No_				AS WO_No
			, YEAR(S.Service_Date)	AS Yr
			, MONTH(S.Service_Date) AS Mon
			, WOL.Description		AS Description
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.Type = 'TEST'
													AND WOL.No_ IN ('2075', '2077', '2078', '2079')
	WHERE service_type = 'COVID'
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
) X
GROUP BY Company_No
		, Company_Name
		--, Customer_No
		--, Customer_Name
		, Yr
		, Mon
		, Description
ORDER BY Company_Name
		--, Customer_Name
		, Yr
		, Mon