DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_Plan	VARCHAR(20)
DECLARE @PARM_AA	VARCHAR(65)

SET @PARM_START	= '10/25/2015'
SET @PARM_STOP	= '11/21/2015'
SET @PARM_Plan	= 'PLAN'
SET @PARM_AA	= 'ALL'

SELECT	*
FROM
(
	SELECT	RES_no
			, RES_no AS RES_Name
			, service_date
			, LEFT(CONVERT(VARCHAR(20), service_date, 1), 5 ) AS datestr
			, service_week
			, DATEADD(d, - (DATEPART(WEEKDAY, service_date) -1), service_date) AS firstday
			, CASE	WHEN @PARM_Plan = 'PLAN' THEN PROD_Hours_plan
					WHEN @PARM_Plan = 'ACTUAL' THEN PROD_Hours_actual 
					ELSE COALESCE(PROD_Hours_actual, PROD_Hours_plan) END AS PROD_Hours
			, CASE	WHEN @PARM_Plan = 'PLAN' THEN NonPROD_Hours_plan
					WHEN @PARM_Plan = 'ACTUAL' THEN NonPROD_Hours_actual 
					ELSE COALESCE(NonPROD_Hours_actual, NonPROD_Hours_plan) END AS NonPROD_Hours
			, CASE	WHEN @PARM_Plan = 'PLAN' THEN PROD_Hours_plan + NonPROD_Hours_plan 
					WHEN @PARM_Plan = 'ACTUAL' THEN PROD_Hours_actual + NonPROD_Hours_actual 
					ELSE COALESCE(PROD_Hours_plan + NonPROD_Hours_plan, PROD_Hours_actual + NonPROD_Hours_actual) END AS Total_Hours
			, CASE	WHEN @PARM_Plan = 'PLAN' THEN PROD_Days_plan
					WHEN @PARM_Plan = 'ACTUAL' THEN PROD_Days_actual 
					ELSE COALESCE(PROD_Days_actual, PROD_Days_plan) END AS PROD_Days
			, CASE	WHEN @PARM_Plan = 'PLAN' THEN CAP_Days_plan
					WHEN @PARM_Plan = 'ACTUAL' THEN CAP_Days_actual 
					ELSE COALESCE(CAP_Days_actual, CAP_Days_plan) END AS CAP_Days
			, CASE	WHEN (service_weekday NOT BETWEEN 2 AND 6) THEN 0.0
					WHEN @PARM_Plan = 'PLAN' THEN NonCAP_Hours_plan
					WHEN @PARM_Plan = 'ACTUAL' THEN NonCAP_Hours_actual
					ELSE COALESCE(NonCAP_Hours_actual, NonCAP_Hours_plan) END AS NonCAP_Hours
			, CASE	WHEN (service_weekday NOT BETWEEN 2 AND 6) THEN 0.0
					WHEN @PARM_Plan = 'PLAN' THEN NonCAP_Days_plan
					WHEN @PARM_Plan = 'ACTUAL' THEN NonCAP_Days_actual
					ELSE COALESCE(NonCAP_Days_actual, NonCAP_Days_plan) END AS NonCAP_Days
			, dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date), DATEADD(d, 6, DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date)), 'FULL') AS workdays
			, dbo.uf_NAV_DateDays(service_date, service_date, 'FULL') AS Capacity_day
			, dbo.uf_NAV_RSE_Revenue(RES_no, NULL, service_date, service_date) AS Unit_DayRevenue
			, COALESCE(dbo.uf_NAV_RSE_AA(NULL, RES_no, service_date), '' ) AS week_AA
			, NULL AS region_name
			, NULL AS region_productivity
			, 0 AS Unit_count

	FROM	dbo.uv_NAV_RSE_Productive_Hours
	WHERE	(service_date BETWEEN @PARM_START AND @PARM_STOP)
		AND (RES_Type = 'UNIT')

	UNION ALL
	SELECT	FA.RES_no
			, FA.RES_no AS RES_name
			, DT.service_date
			, LEFT( CONVERT(varchar(20), DT.service_date, 1), 5 ) AS datestr
			, DT.service_week
			, DATEADD(day, - (DATEPART(weekday, DT.service_date) - 1), DT.service_date) AS firstday
			, NULL AS PROD_Hours
			, NULL AS NonPROD_Hours
			, NULL AS Total_Hours
			, NULL AS PROD_Days
			, NULL AS CAP_Days
			, NULL AS NonCAP_Hours
			, NULL AS NonCAP_Days
			, dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(weekday, DT.service_date) -1), DT.service_date), DATEADD(d, 6, DATEADD(d, - (DATEPART(weekday, DT.service_date) -1), DT.service_date)), 'FULL') AS workdays
			, NULL AS Capacity_day
			, NULL AS Unit_DayRevenue
			, COALESCE( dbo.uf_NAV_RSE_AA(NULL, FA.RES_no, DT.service_date), '' ) AS week_AA
			, dbo.uf_NAV_RSE_Region(NULL, FA.RES_no, DT.service_date, 'NAME') AS region_name
			, CONVERT(DEC(10,2), dbo.uf_NAV_RSE_Region(NULL, FA.RES_no, DT.service_date, 'PROD')) AS region_productivity
			, 1 AS Unit_count

	FROM
	(
		SELECT	No_ AS RES_no
--				, Description
--				, unit_type
--				, [Resource Group No_]
		FROM EXAM_PROD.dbo.[Examinetics$Fixed Asset]
		WHERE Blocked = 0
			AND Inactive = 0
			AND [Resource Type] = 2
			AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT')
	) AS FA
		CROSS JOIN
		(
			SELECT	DATEADD(week, date_index - { fn WEEK(@PARM_START) }
					, @PARM_START) AS service_date, date_index AS service_week
			FROM	dbo.Date_Index
			WHERE	date_index BETWEEN { fn WEEK(@PARM_START) } AND { fn WEEK(@PARM_STOP) } 
		) AS DT
	) AS UNIT_PROD
WHERE (@PARM_AA = 'ALL' OR week_AA = @PARM_AA)
ORDER BY week_AA
		, RES_no
		, service_date
