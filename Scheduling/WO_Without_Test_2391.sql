DECLARE @PARM_Period_Start	VARCHAR(31)
DECLARE @PARM_Period_Stop	VARCHAR(31)
DECLARE @PARM_CSC			VARCHAR(65)

SET @PARM_Period_Start	= 'Period 6 2019'
SET @PARM_Period_Stop	= 'Period 6 2019'
SET @PARM_CSC			= 'RANDI.SHAW'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '5/24/2020'
SET @PARM_STOP	= '6/27/2020'


SELECT	WOH.[Account Administrator] AS CSC
		, WOH.[Service Start Date] AS Service_Start_Date
		, WOH.[Service End Date] AS Service_End_Date
		, WOH.No_ AS WO_No
		, COMP.[Company No_] AS Company_No
		, COMP.[Company Name] AS Company_Name
		, WOH.[Customer No_] AS Customer_No
		, WOH.[Customer Name] AS Customer_Name
		, C.Name AS Site_Contact_Name
		, C.[E-Mail] AS Site_Contact_Email
		, STUFF((	SELECT DISTINCT ';' + Description
					FROM dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = WOH.No_
						AND Type = 1
						AND Purpose = 'SHIFT'
					FOR XML PATH('')),1,1,''
				) AS Technician
		, WOC.Comment AS WO_Comments
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact COMP ON COMP.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Customer CUS
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
		ON CUS.No_ = WOH.[Customer No_]
	LEFT OUTER JOIN 
		(
			SELECT DISTINCT [Work Order No_] AS WO_No
			FROM dbo.[Examinetics$Work Order Line] 
			WHERE Type = 'Test'
				AND No_ = '2391'
		) WOL ON WOL.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.[Examinetics$Work Order Comment] WOC ON WOC.[Document No_] = WOH.No_
															AND WOC.Code NOT IN ('SYSTEM')
															AND WOC.Comment LIKE '%consent form received%'
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND WOH.[Account Administrator] IN (@PARM_CSC)
	AND WOH.service_type = 'AUDIO'
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'REQUESTED')
	AND WOL.WO_No IS NULL
	AND WOC.Comment IS NULL
ORDER BY WOH.[Account Administrator]
		, WOH.[Service Start Date]
