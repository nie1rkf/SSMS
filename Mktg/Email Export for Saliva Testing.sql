

SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, C.[Salesperson Code]	AS SalesPerson
		, CON.Name				AS Contact_Name
		, CON.[E-Mail]			AS Contact_Email
		, WOH.No_				AS WO_No
		, M.MAX_Scheduled		AS Scheduled
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Customer CUS 
			LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CUS.[Site Contact No_]
		ON CUS.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN
		(
			SELECT [Work Order No_] AS WO_No
					, MAX([No_ Scheduled]) AS MAX_Scheduled
			FROM dbo.[Examinetics$Work Order Line]
			GROUP BY [Work Order No_]
			HAVING MAX([No_ Scheduled]) >= 100
		) M ON M.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												AND WOL.No_ = '2079'
WHERE YEAR(S.Service_Date) = 2020
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'REQUESTED')
	AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
	AND WOL.[Work Order No_] IS NULL

