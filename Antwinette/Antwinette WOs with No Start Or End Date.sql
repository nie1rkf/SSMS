select	WOH.No_ AS WO_No
		, WOH.[Creation Date]
		, S.WO_Status
		, WOH.[Account Administrator] AS CSC
		, WOH.[Customer No_] AS Customer_No
		, WOH.[Customer Name] AS Customer_Name
		, WOH.service_type
		, WOH.[New Customer]
		, WOH.Modified_By
		, WOH.Modified_Date
		, STUFF((	SELECT ', ' + Description
					FROM dbo.[Examinetics$Work Order Line]
					WHERE [Work Order No_] = woh.No_
						AND [Billing Option] = 'BILLABLE'
					ORDER BY [Line No_]
					FOR XML PATH('')),1,1,''
				) AS WOL_List
		, CONVERT(DEC(10,2), COALESCE(SUM(WOL.Amount), 0)) AS Amount
		, STUFF((	SELECT ', ' + [Invoice No_]
			FROM dbo.[Examinetics$Work Order Line]
			WHERE [Work Order No_] = woh.No_
				AND [Billing Option] = 'BILLABLE'
			ORDER BY [Line No_]
			FOR XML PATH('')),1,1,''
		) AS Invoice_No

FROM dbo.[Examinetics$Work Order Header] WOH
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE (NULLIF(WOH.[Service Start Date], '17530101') is null
		OR NULLIF(WOH.[Service Start Date], '17530101') is null)
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
GROUP BY WOH.No_
		, WOH.[Creation Date]
		, S.WO_Status
		, WOH.[Account Administrator]
		, WOH.[Customer No_]
		, WOH.[Customer Name]
		, WOH.service_type
		, WOH.[New Customer]
		, WOH.Modified_By
		, WOH.Modified_Date
order by Modified_Date