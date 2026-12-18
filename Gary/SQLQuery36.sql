SELECT	LY.Customer_No
		, LY.Customer_Name
		, LY.[2019_WO_No]
		, LY.[2019_Service_Date]
		, LY.[2019_Service_Type]
		, LY.[2019_WO_Status]
		, TY.[2020_WO_No]
		, TY.[2020_Service_Date]
		, TY.[2020_Service_Type]
		, TY.[2020_WO_Status]
FROM
(
	SELECT	WOH.[Customer No_] AS Customer_No
			, WOH.[Customer Name] AS Customer_Name
			, WOH.No_ AS [2019_WO_No]
			, S.Service_Date AS [2019_Service_Date]
			, WOH.service_type AS [2019_Service_Type]
			, S.WO_Status		AS [2019_WO_Status]
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE C.[Company No_] = '100813'
		AND YEAR(S.Service_Date) = 2019
		AND WOH.service_type NOT IN ('DATASVCS', 'PROSVCS')
		AND S.WO_Status NOT IN ('LOST')
) LY
	LEFT OUTER JOIN 
		(
			SELECT	WOH.[Customer No_] AS Customer_No
					, WOH.[Customer Name] AS Customer_Name
					, WOH.No_ AS [2020_WO_No]
					, S.Service_Date AS [2020_Service_Date]
					, WOH.service_type AS [2020_Service_Type]
					, S.WO_Status		AS [2020_WO_Status]
					, WOH.[Prior Work Order No_] AS Prior_WO_No
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			WHERE YEAR(S.Service_Date) = 2020
				AND WOH.service_type NOT IN ('DATASVCS')
		) TY ON TY.Prior_WO_No = LY.[2019_WO_No]
--where ly.Customer_No = '156557'
ORDER BY LY.Customer_Name
		, LY.[2019_Service_Date]