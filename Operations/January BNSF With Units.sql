SELECT	[Customer No_]				AS Customer_No
		, [Customer Name]			AS Customer_Name
		, WOH.[Service Address]		AS Customer_Address
		, WOH.[Service City]		AS Customer_City
		, WOH.[Service State]		AS Customer_State
		, WOH.[Service Post Code]	AS Customer_Zip
		, WOH.No_					AS WO_No
		, S.Service_Date
		, WOL.Unit
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN
		(
			SELECT	DISTINCT [Work Order No_] AS WO_No
					, No_			AS Unit
			FROM dbo.[Examinetics$Resource Schedule Entry]
			WHERE Type = 2
		) WOL on WOL.WO_No = WOH.No_ 
WHERE C.[Company No_] = '102457'
	AND S.Service_Date BETWEEN '1/1/2016' AND '1/31/2016'
