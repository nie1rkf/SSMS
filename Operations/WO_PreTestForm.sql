DECLARE @PARM_WO VARCHAR(20)
SET @PARM_WO = '361147'
--SET @PARM_WO = '476484'

SELECT	DISTINCT 
		STUFF((SELECT DISTINCT '; ' + Description 
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = RSE.[Work Order No_]
					AND Type = 1
				FOR XML PATH('')),1,1,''
				) AS OHS_List
		, WOH.[Service Address] + ' ' + WOH.[Service City] + ', ' + WOH.[Service State] + ' ' + WOH.[Service Post Code] AS Customer_Address
		, STUFF((SELECT DISTINCT ',' + Description 
				FROM dbo.[Examinetics$Work Order Line]
				WHERE [Work Order No_] = RSE.[Work Order No_]
					AND Type IN ('PANEL', 'TEST')
				FOR XML PATH('')),1,1,''
				) AS Test_List
		 , CONVERT(VARCHAR(10), RSE.Date, 101) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, RSE.[Start Time])) AS Arrival_Setup
		 , CONVERT(VARCHAR(5), CONVERT(TIME, RSE.[screening_start])) AS Start_Test_Time
		 , RIGHT(CONVERT(VARCHAR(5), CONVERT(TIME, RSE.[break_time])),4) AS Break_Time
		 , CONVERT(VARCHAR(5), CONVERT(TIME, RSE.[screening_stop])) AS Finish_Time
		 , C.[Name] AS Contact_Name
		 , C.[Phone No_] AS Contact_Phone
		 , C.[Mobile Phone No_] AS Alt_Contact_Phone
FROM dbo.[Examinetics$Resource Schedule Entry] RSE
	INNER JOIN
		(
			SELECT	[Work Order No_] AS WO_No
					, MIN(Date) AS MIN_Date
			FROM dbo.[Examinetics$Resource Schedule Entry]
			GROUP BY [Work Order No_]
		) M ON M.WO_No = RSE.[Work Order No_]
			AND M.MIN_Date = RSE.Date
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN dbo.Examinetics$Customer CUS 
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
		ON WOH.No_ = RSE.[Work Order No_]
WHERE RSE.[Work Order No_] = @PARM_WO
	AND RSE.Type = 1
	AND RSE.[Purpose] = 'SHIFT'

