DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_GROUPBY	VARCHAR(20)

SET @PARM_START	= '2/28/2021'
SET @PARM_STOP	= '4/3/2021'
SET @PARM_GROUPBY = 'SUPERVISOR'

SELECT	Sup_ID
		, Sup_Name
		, Res_No
		, Res_Name
		, Resource_Group
		, Tech_Rank
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WeekOf) AS Period_No
		, WeekOf
		, SUM(Duration) AS Duration
		, CASE WHEN @PARM_GROUPBY = 'SUPERVISOR' THEN Sup_Name END AS GROUPBY
FROM
(
	SELECT	COALESCE(SUP.No_, '999999') AS Sup_ID
			, COALESCE(SUP.[Last Name] + ', ' + SUP.[First Name], 'Not Assigned') AS Sup_Name
			, RSE.No_ AS Res_No
			, RSE.Description AS Res_Name
			, R.[Resource Group No_] AS Resource_Group
			, R.[rank] AS Tech_Rank
			, DATEADD(DAY, 1 - DATEPART(WEEKDAY, RSE.Date), RSE.Date) AS WeekOf
			, MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.start_actual, RSE.stop_actual) AS Duration
	FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Resource R ON R.No_ = RSE.No_
		LEFT OUTER JOIN dbo.Examinetics$Employee E
				LEFT OUTER JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
			ON E.No_ = R.No_
	WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
		AND RSE.Type = 1
) X
GROUP BY Sup_ID
		, Sup_Name
		, Res_No
		, Res_Name
		, Resource_Group
		, Tech_Rank
		, WeekOf
ORDER BY CASE WHEN @PARM_GROUPBY = 'SUPERVISOR' THEN Sup_Name END
		, Res_Name
		, WeekOf