
DECLARE @PARM_CLIENTID		VARCHAR(20)
DECLARE @PARM_Service_Type	VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID		= '112936'
SET @PARM_Service_Type	= 'AUDIO'
SET @PARM_START			= '1/1/2016'
SET @PARM_STOP			= '12/31/2016'


SELECT	DISTINCT MONTH(S.Service_Start_Date) AS Month_No
		, DATENAME(MONTH, S.Service_Start_Date) AS MTH
		, WOH.No_						AS WO_No
		, CASE	WHEN S.WO_Status IN ('LOST')				THEN 'LOST'
				WHEN S.WO_Status IN ('CANCELLED')			THEN 'CANCELLED'
				WHEN S.WO_Status IN ('SCHEDULED', 'BOOKED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP SCHEDULED' ELSE 'SCHEDULED' END
				WHEN S.WO_Status IN ('SERVICED', 'CLOSED')	THEN CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP TESTING COMPLETED' ELSE 'TESTING COMPLETED'  END
															ELSE CASE WHEN WOH.variance = 'MAKEUP' THEN 'MAKEUP NOT SCHEDULED' ELSE 'NOT SCHEDULED'  END END AS WO_Status
		, WOH.[Account Administrator]	AS AA
		, WOH.[Customer No_]			AS Cust_No
		, C.Name						AS Customer_Name
		, C.set_code					AS Set_Code
		, C.City						AS Customer_City
		, C.County						AS Customer_State
		, C.[Post Code]					AS Customer_ZipCode
		, COALESCE(C1.Name, 'N/A')		AS Customer_SiteContact
		, COALESCE(C1.[Phone No_], 'N/A')	AS Customer_SitePhone
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, RSE.Group_Heading_Sort
		, RSE.Group_Heading
		, RSE.Screening_Date
		, RSE.Screening_Start
		, RSE.Screening_Stop
		, RSE.break_notes	AS Break_Notes
		, RSE.OHS_NAME
		, WOL.No_Scheduled
		, WOL.WOL_Panel
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN .dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$Customer CUS 
		LEFT OUTER JOIN dbo.Examinetics$Contact C1 ON C1.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
	-- Resource Scheduling Calendar
	LEFT OUTER JOIN 
		(
			SELECT	[Work Order No_]		AS WO_No
					, 1						AS Group_Heading_Sort
					, 'Date/Time/Break'	AS Group_Heading
					, Date As Screening_Date
					, CONVERT(VARCHAR(5), screening_start, 108) AS Screening_Start
					, CONVERT(VARCHAR(5), screening_stop, 108) AS Screening_Stop
					, break_notes	AS Break_Notes
					, STUFF((	SELECT LTRIM(RTRIM(', ' + LTRIM(RTRIM(Description))))
								FROM dbo.[Examinetics$Resource Schedule Entry]
								WHERE [Work Order No_] = T.[Work Order No_] 
									AND Type = T.Type
									AND No_ <> ''
									AND Purpose = T.Purpose
									AND Date = T.Date	
									AND Screening_Start = T.Screening_Start
									AND Screening_Stop = T.Screening_Stop
								ORDER BY No_
								FOR XML PATH('')),1,1,''
							) AS OHS_NAME
			FROM dbo.[Examinetics$Resource Schedule Entry] T 
			WHERE T.Type = 1
				AND T.Purpose = 'SHIFT'
		) RSE ON RSE.WO_No = WOH.No_

	-- Work Order Line Descriptions
	LEFT OUTER JOIN
		(
			SELECT	[Work Order No_]		AS WO_No
					, CONVERT(INT, SUM([No_ Scheduled]))	AS No_Scheduled
					, STUFF((	SELECT LTRIM(RTRIM(', ' + LTRIM(RTRIM(Description))))
								FROM dbo.[Examinetics$Work Order Line]
								WHERE [Work Order No_] = T.[Work Order No_] 
									AND Type IN ('PANEL', 'TEST')
								ORDER BY Description
								FOR XML PATH('')),1,1,''
							) AS WOL_Panel
			FROM dbo.[Examinetics$Work Order Line] T
			GROUP BY [Work Order No_]
		) WOL ON WOL.WO_No = WOH.No_

WHERE C.[Company No_] = @PARM_CLIENTID
	AND WOH.service_type In (@PARM_Service_Type)
	AND S.WO_Status <> 'LOST'
	AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
ORDER BY MONTH(S.Service_Start_Date)
		, C.Name
		, RSE.Screening_Date