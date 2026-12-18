SELECT	C.No_			AS Customer_No
		, C.Name		AS Customer_Name
		, C.Client_Code	AS BU
		, WOH.No_		AS WO_No
		, WOH.service_type
FROM dbo.Examinetics$Contact C
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.[Customer No_] = C.No_
WHERE C.[Company No_] = '100813'
	AND C.Inactive = 0
	--AND WOH.[Service Start Date] >= '12/28/2014' AND WOH.[Service End Date] <= '12/26/2015'
	AND WOH.[Service Start Date] >= '12/27/2015' AND WOH.[Service End Date] <= '12/31/2016'
ORDER BY C.Name

