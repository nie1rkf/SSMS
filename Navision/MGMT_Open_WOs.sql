
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '1/1/2020'
SET @PARM_STOP = DATEADD(MONTH, 3, GETDATE())


SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(WOH.[Service Start Date]) AS PERIOD
		, WOH.No_ AS WO_No
		, S.WO_Status
		, WOH.[Account Administrator] AS AE
		, WOH.[Service Start Date] AS SERVICE_START_DATE
		, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS WO_days
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
		, CON.[Company No_] AS ORG2_ID
		, CON.[Company Name] AS ORG2_NAME
		, WOH.[Customer No_] AS ORG9_ID
		, WOH.[Customer Name] AS ORG9_NAME
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
WHERE WOH.[Service Start Date] BETWEEN  @PARM_START AND @PARM_STOP
	AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
	AND S.WO_Status IN ('OPEN','REQUESTED', 'VERBAL')
	AND CON.[Company No_] NOT IN ('100010')
ORDER BY WOH.[Service Start Date] 
		, WOH.[Account Administrator]