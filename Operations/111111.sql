SELECT	WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, WOH.[Service Start Date] AS Service_Start_Date
		, S.WO_Status
		, WOH.sser
		, WOC.Code
		, WOC.Comment
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = WOH.No_ 
														AND WOC.Inactive = 0 
														AND WOC.code IN ('SSER')
WHERE YEAR(WOH.[Service Start Date]) = 2018
	AND WOH.sser = 0
	AND S.WO_Status IN ('SERVICED', 'SCHEDULED', 'BOOKED')
	--AND WOH.[Account Administrator] = 'JORDAN.BUNCE'
ORDER BY WOH.[Account Administrator]