--TRUNCATE TABLE MIS_Reports.dbo.Tableau_DailyLog

INSERT INTO MIS_Reports.dbo.Tableau_DailyLog
	SELECT	LOG_ENTRY
			, CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) AS LOG_DATE
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(S.Service_Date) AS Period_Name
			, DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Date) + 1, S.Service_Date) AS Weekof
			, WO.service_type
			, WO.WO_no
			, CASE	WHEN WO.service_type = 'AUDIO'
					THEN CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WO.WO_no, 'OPEN', NULL, 'NON'), 2))
					ELSE CONVERT(DEC(10,2), ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WO.WO_no, 1, 0), 2)) END AS RPR_Revenue
			, Unit_days AS Unit_Days
			, OHS_days AS OHS_Days
	FROM MIS_Reports.dbo.RPR_WO_DailyLog WO
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WO.WO_no COLLATE Latin1_General_100_CI_AS
	WHERE CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) BETWEEN '10/27/2019' AND '12/28/2019'
		AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
		AND WO.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.Service_Date BETWEEN '10/27/2019' AND '12/28/2019'
		AND LOG_ENTRY NOT IN (SELECT DISTINCT LOG_ENTRY FROM MIS_Reports.dbo.Tableau_DailyLog)
