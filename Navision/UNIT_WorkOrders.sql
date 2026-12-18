
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '3/20/2020'
SET @PARM_STOP = '4/1/2020'


SELECT	WOH.[Primary Unit No_]
		, CASE WHEN WOH.[Primary Unit No_] IS NOT NULL AND WOH.[Primary Unit No_] <> '' THEN WOH.[Primary Unit No_] 
			WHEN (WOH.[Primary Unit No_] IS NULL OR WOH.[Primary Unit No_] = '') AND WOH.NUT_Program = 1 THEN 'NUT' 
			ELSE '' END AS UNIT_No
		, CON.set_code AS [Set Code] 
		, WOH.No_ AS WO_No
		, CASE WHEN WOH.[Source] <> 'EXAMINETICS' THEN WOH.[Source] ELSE 'EXAM' END  AS SOURCE
		, CON.[Company No_] AS COMP_No
		, CON.[Company Name] AS COMP_Name
		, WOH.[Customer No_] AS CUST_No
		, CON.Name  AS CUST_Name
		, WOH.[Service Address] AS Address
		, WOH.[Service City] AS City
		, WOH.[Service State] AS State
		, WOH.[Service Post Code] AS Zip
		, WOH.[Service Start Date]
		, WOH.[Service End Date]
		, COALESCE(WOL.Amount, 0) AS WO_Amount
		, Nav_Reports.dbo.NAV_ContactName(CUST.[Site Contact No_], 10)  +   ', ' COLLATE SQL_Latin1_General_CP1_CI_AS + 
			Nav_Reports.dbo.NAV_ContactAddress(CUST.[Site Contact No_], 6) +  ', ' COLLATE SQL_Latin1_General_CP1_CI_AS + 
			Nav_Reports.dbo.NAV_ContactAddress(CUST.[Site Contact No_], 7) AS SiteCoord_Name_Phone_Email
		, CASE WHEN Service_Type	= 'AUDIO'		THEN 'A'
			WHEN  Service_Type IN ('MMP', 'XRAY')	THEN 'M'
			WHEN  Service_Type		= 'DATASVCS'	THEN 'D'
			WHEN  Service_Type		= 'PROSVCS'		THEN 'P'
			WHEN  Service_Type		= 'OTHER'		THEN 'O' END AS WO_Type 
		, CASE WHEN WO.WO_No IS NOT NULL THEN 'Yes' END AS COVID
		, WOH.[Account Administrator] AS AA
		, Nav_Reports.dbo.NAV_WO_OHS(WOH.No_, NULL, 1) AS OHS
		, Nav_Reports.dbo.NAV_WO_Units(WOH.No_, NULL) AS Multiple_Units
		, S.WO_Status
		, WOH.Cancelled
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = CON.No_
	INNER JOIN
		(
			SELECT	[Work Order No_] AS WO_No
					, CONVERT(DEC(38, 2), SUM(Amount)) AS Amount
			FROM dbo.[Examinetics$Work Order Line]
			GROUP BY [Work Order No_]
		) WOL ON WOL.WO_No = WOH.No_
	LEFT OUTER JOIN 
		(
			SELECT	DISTINCT [Work Order No_] AS WO_No
			FROM dbo.[Examinetics$Work Order Line] 
			WHERE Description LIKE 'COVID%'
		) WO ON WO.WO_No = WOH.No_
WHERE (WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
	OR WOH.[Service Start Date] < @PARM_START AND WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP)
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
ORDER BY WOH.[Primary Unit No_], [Service Start Date]