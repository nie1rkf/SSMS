SELECT	DISTINCT RSE.[Shift Code]	AS Shift_ID
		, CONVERT(VARCHAR(10), RSE.Date, 101) AS Shift_Date
		, RSE.[Start Time]			AS Shift_Start 
		, RSE.[Stop Time]			AS Shift_End
		, RSE.Duration				AS Duration
		, RSE.[Screening_Start]		AS Screen_Start 
		, RSE.[Screening_Stop]		AS Screen_End
		, RSE.break_notes			AS Break_Notes
		, RSE.purpose				AS Travel 
		, RSE.Mileage				AS Miles
		--, COALESCE(WOL.flowrate, '') AS flowrate
		, RSE.break_time			AS Break_Time 
		, WOH.[Final Screening Times TBD] AS timesTBD
FROM dbo.[Examinetics$Resource Schedule Entry] RSE
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
	--LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = RSE.[Work Order No_] 
	--												AND WOL.[Shift Code] = RSE.[Shift Code]
WHERE RSE.[Work Order No_] = '347323'
ORDER BY RSE.Date
		, RSE.[Start Time]

SELECT * FROM dbo.[Examinetics$Resource Schedule Entry] WHERE [Work Order No_] = '347323'

SELECT * FROM dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = '347323'