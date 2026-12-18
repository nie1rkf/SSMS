
SELECT B.Customer_No
		, B.Customer_Name
		, B.WO_No
		, B.WO_Status
		, B.Service_End_Date
		, B.service_type
		, C.Customer_No
		, C.Customer_Name
		, C.WO_No
		, C.WO_Status
		, C.Service_End_Date
		, C.service_type

FROM
(
	SELECT WOC.[Customer No_]	Customer_No
			, WOC.[Customer Name]	Customer_Name
			, WOH.No_ AS WO_No
			, S.WO_Status
			, WOH.[Service End Date] AS Service_End_Date
			, WOH.service_type
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE C.[Company No_] = '100813'
		AND YEAR(WOH.[Service End Date]) = 2017 --BETWEEN 2014 AND 2016
		AND WOH.service_type IN ('AUDIO', 'MMP')
		--AND WOC.[Customer No_] IN (152862, 152870, 152873, 152880)
) B
	LEFT OUTER JOIN
		(
			SELECT Customer_No
					, Customer_Name
					, WO_No
					, WO_Status
					, Service_End_Date
					, P_WO_No
					, service_type
			FROM
			(
				SELECT WOC.[Customer No_]		Customer_No
						, WOC.[Customer Name]	Customer_Name
						, WOH.No_			AS WO_No	
						, S.WO_Status
						, WOH.[Prior Work Order No_] AS P_WO_No
						, WOH.[Service End Date] AS Service_End_Date
						, WOH.service_type
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				WHERE C.[Company No_] = '100813'
					AND YEAR(WOH.[Service End Date]) = 2017
					AND WOH.service_type IN ('AUDIO', 'MMP')
			) A
		) C ON C.P_WO_No = B.WO_No
			AND C.Customer_No = B.Customer_No
WHERE C.Customer_No IS NOT NULL
ORDER BY B.Customer_Name

SELECT * FROM dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = '306735'

				SELECT WOH.[Customer No_]		Customer_No
						, WOH.[Customer Name]	Customer_Name
						, WOH.No_			AS WO_No	
						, S.WO_Status
						, WOH.[Prior Work Order No_] AS P_WO_No
						, WOH.[Service End Date] AS Service_End_Date
			, WOH.service_type
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				WHERE C.[Company No_] = '100813'
					AND YEAR(WOH.[Service End Date]) = 2016
					AND WOH.service_type IN ('AUDIO', 'MMP')
					AND WOH.[Customer No_] IN (152862, 152870, 152873, 152880)


						SELECT WOH.[Customer No_]	Customer_No
			, WOH.[Customer Name]	Customer_Name
			, WOH.No_ AS WO_No
			, S.WO_Status
			, WOH.[Service End Date] AS Service_End_Date
			, WOH.service_type
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	WHERE C.[Company No_] = '100813'
		--AND YEAR(WOH.[Service End Date]) = 2016
					AND WOH.No_ = '338176'


				SELECT WOH.[Customer No_]		Customer_No
						, WOH.[Customer Name]	Customer_Name
						, WOH.No_			AS WO_No	
						, S.WO_Status
						, WOH.[Prior Work Order No_] AS P_WO_No
						, WOH.[Service End Date] AS Service_End_Date
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
				WHERE C.[Company No_] = '100813'
					AND YEAR(WOH.[Service End Date]) = 2017
					AND WOH.service_type IN ('AUDIO', 'MMP')
					AND WOH.[Prior Work Order No_] = ''
