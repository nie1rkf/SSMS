SELECT	[Work Order No_] AS WO_No
		, Class AS Resouce_Group
		, No_ AS OHS_ID
		, Description AS OHS_Name
		, Date
		, Purpose
FROM dbo.[Examinetics$Resource Schedule Entry]
WHERE [Work Order No_] = 'NON-WO TIME'
	AND YEAR(DATE) = 2016
	AND Purpose = 'HOLIDAY'
	AND Date > GETDATE()
ORDER BY Date
		, Description