-- Current Work Orders Cancelled with Cancel Charges and not Closed or Lost

SELECT	WOH.[No_]
		, CONVERT(DATE, WOH.[Creation Date])							AS Creation_Date
		, CONVERT(DATE, NULLIF(WOH.[Service Start Date], '17530101'))	AS StartDate
		, CONVERT(DATE, NULLIF(WOH.[Service END Date], '17530101'))		AS EndDate
		, CONVERT(DATE, WOH.date_cancelled)								AS Date_Cancelled
		, WOH.[Reason Code]												AS Reason_Code
		, CONVERT(INT, Amount)											AS CancellationBillableTotal 
		, Lines															AS Lines
		, WOH.[Status]													AS WO_Status
		, WOH.[Account Administrator]									AS CSC
		, C.[Company No_]												AS Company_No
		, C.[Company Name]												AS Company_Name
		, WOH.[Customer No_]											AS Facility_No
		, WOH.[Customer Name]											AS Facility_Name
		, '$' + RIGHT(REPLICATE(15, ' ') + CONVERT(VARCHAR(15), CONVERT(MONEY, WOH.[Potential Revenue]), 101), 15) AS Potential_Revenue
		, COALESCE('[' + NULLIF(WOH.[Prior Work Order No_], '') + ']', '')  AS [Prior Work Order No_]
		, (	SELECT '[' + No_ + ']' 
			FROM [Examinetics$Work Order Header] WOH2 
			WHERE WOH2.[Prior Work Order No_] = WOH.no_  
			ORDER BY WOH2.No_ FOR XML PATH(''))							AS IsPriorWoFor
		, WOH.[Source]													AS Source
		, WOH.[service_type]											AS Service_Type
FROM dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN
		(
			SELECT	[Work Order No_] AS WO_No
					, SUM(CASE WHEN [Billing Option] = 'Billable' THEN  Amount ELSE 0 END) Amount 
					, (	SELECT '[' + LTRIM(RTRIM(WL2.Description)) + ']' AS "data()" 
						FROM dbo.[Examinetics$Work Order Line] WL2 
						WHERE WL2.[Work Order No_] = WOL.[Work Order No_] 
							AND WL2.Type = 'CHARGE' 
							AND WL2.No_ = 'CANCEL' 
						ORDER BY WL2.[Line No_] 
						FOR XML PATH('')) AS Lines
			FROM dbo.[Examinetics$Work Order Line] WOL
			WHERE Type = 'CHARGE'
				AND No_ = 'CANCEL' 
			GROUP BY [Work Order No_] 
		) CANCELLINE ON CANCELLINE.WO_No = WOH.no_ 
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
WHERE WOH.Closed + WOH.Lost = 0 
	AND (WOH.date_cancelled >= DATEADD(MONTH, -6, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) 
		  OR WOH.[Service Start Date] >= DATEADD(MONTH, -6, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		  OR DATEPART(YEAR, WOH.date_cancelled) = DATEPART(YEAR, GETDATE()) 
		  OR DATEPART(YEAR, WOH.[Service Start Date]) = DATEPART(YEAR, GETDATE())
	)
ORDER BY NULLIF(WOH.[Service Start Date], '17530101') DESC