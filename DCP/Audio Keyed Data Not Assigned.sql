


SELECT WOH.No_						AS WO_No
		, C.[Company No_]			AS Company_No
		, C.[Company Name]			AS Company_Name
		, C.No_						AS Customer_No
		, C.Name					AS Customer_Name
		, WOH.[Service End Date]	AS Service_End_Date
		, WOL.Description			AS Test_Description
		, WOL.[No_ Scheduled]		AS Scheduled
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	INNER JOIN EXAM_PROD.dbo.Examinetics$panel P ON P.panel_no = WOL.No_
												AND P.panel_no = '00200'
	LEFT OUTER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE YEAR(WOH.[Service End Date]) = 2015
	AND (B.WO_No IS NULL OR B.Date_Received_DCP IS NULL)
	AND WOH.Closed = 0
	AND WOH.Lost = 0
	AND WOH.Cancelled = 0
	AND WOL.[Billing Option] = 'BILLABLE'
ORDER BY WOH.[Service End Date]
