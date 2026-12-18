SELECT	WOH.WO_No
		, WOH.CSC
		, S.WO_Status
		, C.[Company No_]
		, C.[Company Name]
		, WOH.[Cust No]
		, WOH.[Customer Name]
		, WOL.Type AS WOL_Type
		, WOL.No_ AS WOL_No
		, WOL.Description
		, WOL.[No_ Scheduled]
		, WOL.[No_ Serviced]
		, WOL.[No_ Completed]
		, WOL.[Invoice No_]
FROM dbo.uv_WO_Header WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.WO_No
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Cust No]
	INNER JOIN dbo.uv_WO_Line WOL ON WOL.[Work Order No_] = WOH.WO_No
								AND WOL.Type = 'TEST'
								AND WOL.No_ = '5031'
								AND CHARINDEX('Dump', WOL.Description) > 0
	
where WOH.CSC = 'LISI.JOHNSON'