SELECT	R.No_	AS Tech_No
		, R.Name AS Tech_Name
		, R.City AS Home_City
		, R.County AS State
		, RSE.Date	AS DTE
		, RSE.[Work Order No_] AS WO_No
		, WOH.[Account Administrator] AS CSC
		, WOH.[Customer Name] AS Customer_Name
		, WOH.[Service City] AS Customer_City
		, WOH.[Service State] AS Customer_State
		, WOH.[Service Post Code] AS Customer_ZipCode
		, RM.name	AS Region_Name
		, RM.type	AS Region_Type
		, UNIT.Description
		, UNIT.No_
FROM dbo.[Examinetics$Resource Schedule Entry] RSE
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
	INNER JOIN dbo.[Examinetics$Resource] R ON R.No_ = RSE.No_
	INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
	LEFT OUTER JOIN dbo.[Examinetics$Resource Schedule Entry] UNIT ON UNIT.[Work Order No_] = RSE.[Work Order No_]
															AND UNIT.Date = RSE.Date
															AND UNIT.Type = 2
															AND UNIT.Purpose = 'SHIFT'
		
WHERE RSE.Date BETWEEN '3/27/2022' AND '4/2/2022'
	AND RSE.Type = 1
	AND RSE.Purpose = 'SHIFT'
ORDER BY R.Name
		, RSE.Date