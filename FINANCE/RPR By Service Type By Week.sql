DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '3/1/2020'
SET @PARM_STOP	= '3/20/2020'

SELECT	C.[Company No_]				AS [Client No]
		, C.[Company Name]			AS [Client Name]
		, WOH.[Customer No_]		AS [Customer No]
		, WOH.[Customer Name]		AS [Customer Name]
		, WOH.No_					AS WO_No
		, MIS_Reports.dbo.uf_NAV_AccountingPeriod(S.Service_Date) COLLATE Latin1_General_100_CI_AS + ' ' + CONVERT(VARCHAR(4), YEAR(S.Service_Date)) AS Period
		, DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) AS WeekOf
		, S.WO_Status				AS [WO Status]
		, CASE WHEN COV.WO_No IS NOT NULL THEN 'COVID' ELSE WOH.service_type END AS Service_Type
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, CASE WHEN S.WO_Status IN ('BOOKED', 'CLOSED', 'SCHEDULED', 'SERVICED') THEN 1 ELSE 2 END AS RPR_GROUPING
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT DISTINCT [Work Order No_] AS WO_No
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
			WHERE Type = 'CHARGE'
				AND No_ LIKE '%COVID%'
		) COV ON COV.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
ORDER BY S.Service_Date

