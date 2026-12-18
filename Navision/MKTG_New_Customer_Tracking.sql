DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_Service	VARCHAR(20)
DECLARE @PARM_Status	VARCHAR(20)
DECLARE @PARM_CINTAS	INT			-- 0 = All Sources; 1 = Cintas Only

SET @PARM_START		= '4/1/2018'
SET @PARM_STOP		= '5/1/2018'
SET @PARM_Service	= 'AUDIO'
SET @PARM_Status	= 'OPEN'
SET @PARM_CINTAS	= 0

SELECT	WOH.[Creation Date]				AS WO_Creation_Date
		, WOH.Source
		, C.[Company No_]				AS Company_No
		, C.[Company Name]				AS Company_Name
		, WOH.[Customer No_]			AS Customer_No
		, WOH.[Customer Name]			AS Customer_Name
		, WOH.No_						AS WO_No
		, WOH.service_type				AS Service_Type
		, S.WO_Status					AS WO_Status
		, WOH.[Account Administrator]	AS AE
		, S.Service_Start_Date			AS Service_Start_Date
		, NULLIF(S.Service_End_Date, '1/1/1753')	AS Service_End_Date
		, DATEDIFF(wk, WOH.[Creation Date], S.Service_Start_Date) AS Weeks_Diff
 		, CUST.[Salesperson Code]		AS Salesperson
		, Nav_Reports.dbo.NAV_ContactName(CUST.[Site Contact No_], 10) AS SiteCoord_Name
		, Nav_Reports.dbo.NAV_ContactAddress(CUST.[Site Contact No_], 7) AS SiteCoord_email
		, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT') AS UNIT_Days
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.Examinetics$Customer CUST ON CUST.[No_] = WOH.[Customer No_]
WHERE WOH.[Creation Date] BETWEEN @PARM_START AND @PARM_STOP
	AND WOH.[New Customer] = 'NEW'
	AND ((WOH.[Source] = 'CINTAS' AND @PARM_CINTAS = 1) OR @PARM_CINTAS = 0)
	--AND S.WO_Status NOT IN ('CLOSED', 'SCHEDULED', 'SERVICED')
	AND S.WO_Status IN (@PARM_Service)
	AND DATEDIFF(WEEK, WOH.[Creation Date], S.Service_Start_Date) > 2
ORDER BY DATEDIFF(WEEK, WOH.[Creation Date], S.Service_Start_Date) DESC