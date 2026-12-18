DECLARE @PARM_YR INT
DECLARE @PARM_PlanType	VARCHAR(20)

SET @PARM_YR = 2019
SET @PARM_PlanType = '2019_PLAN'


SELECT	dbo.uf_NAV_AccountingPeriodYear(B.month_date) AS Period_Yr
		, dbo.uf_NAV_AccountingPeriodNo(B.month_date) AS Period_No
		, 'AUDIO' AS Service_Type
		, CONVERT(INT, B.rev_audio) AS Budget_Revenue
		, T.Act_Revenue
		, T.BL_Revenue
FROM EXM_NAVISION.dbo.Examinetics$EXM_Budget_NEW B
	INNER JOIN 
		(
			SELECT	Yr
					, Period
					, CONVERT(INT, ROUND(SUM(Act_Revenue), 0)) AS Act_Revenue
					, CONVERT(INT, ROUND(SUM(BL_Revenue), 0)) AS BL_Revenue
			FROM
			(			
				SELECT	Yr
						, Period
						, CASE WHEN WO_Status IN ('BOOKED', 'CLOSED', 'SCHEDULED', 'SERVICED') THEN RPR_revenue ELSE 0 END AS Act_Revenue
						, CASE WHEN WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN RPR_revenue ELSE 0 END AS BL_Revenue
				FROM dbo.Tableau_NAV_RPR_WOs
				WHERE Service_Type = 'AUDIO'
			) A
				GROUP BY Yr
						, Period
		) T ON T.Yr = dbo.uf_NAV_AccountingPeriodYear(B.month_date)
			AND T.Period = dbo.uf_NAV_AccountingPeriodNo(B.month_date) 
WHERE dbo.uf_NAV_AccountingPeriodYear(B.month_date) = @PARM_YR
	AND B.entry_type = 'PLAN'
	AND B.plan_type = @PARM_PlanType

UNION ALL
SELECT	dbo.uf_NAV_AccountingPeriodYear(B.month_date) AS Period_Yr
		, dbo.uf_NAV_AccountingPeriodNo(B.month_date) AS Period_No
		, 'MMP' AS Service_Type
		, CONVERT(INT, B.rev_mmp) AS Budget_Revenue
		, T.Act_Revenue
		, T.BL_Revenue
FROM EXM_NAVISION.dbo.Examinetics$EXM_Budget_NEW B
	INNER JOIN 
		(
			SELECT	Yr
					, Period
					, CONVERT(INT, ROUND(SUM(Act_Revenue), 0)) AS Act_Revenue
					, CONVERT(INT, ROUND(SUM(BL_Revenue), 0)) AS BL_Revenue
			FROM
			(			
				SELECT	Yr
						, Period
						, CASE WHEN WO_Status IN ('BOOKED', 'CLOSED', 'SCHEDULED', 'SERVICED') THEN RPR_revenue ELSE 0 END AS Act_Revenue
						, CASE WHEN WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN RPR_revenue ELSE 0 END AS BL_Revenue
				FROM dbo.Tableau_NAV_RPR_WOs
				WHERE Service_Type IN ('MMP', 'XRAY')
			) A
				GROUP BY Yr
						, Period
		) T ON T.Yr = dbo.uf_NAV_AccountingPeriodYear(B.month_date)
			AND T.Period = dbo.uf_NAV_AccountingPeriodNo(B.month_date) 
WHERE dbo.uf_NAV_AccountingPeriodYear(B.month_date) = @PARM_YR
	AND B.entry_type = 'PLAN'
	AND B.plan_type = @PARM_PlanType

--SELECT * FROM EXM_NAVISION.dbo.Examinetics$EXM_Budget_NEW
--				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
--					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
--					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
