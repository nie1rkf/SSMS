
DECLARE @PARM_AA VARCHAR(20)
DECLARE @PARM_Plan	VARCHAR(20)
DECLARE @PARM_start DATETIME
DECLARE @PARM_stop	DATETIME

SET @PARM_start = '10/1/2017'
SET @PARM_stop = '10/28/2017'
SET @PARM_AA = 'AHEADY'
SET @PARM_Plan = 'PLAN'


SELECT	*

FROM	(

		SELECT	RES_no, MIS_Reports.dbo.uf_NAV_EmployeeInfo(RES_no, 'NAME') AS RES_Name,
				service_date, LEFT( CONVERT(varchar(20), service_date, 1), 5 ) AS datestr,
				service_week, DATEADD(d, - service_weekday -1, service_date) AS firstday,
				CASE WHEN @PARM_Plan = 'PLAN' THEN PROD_Hours_plan ELSE
					CASE WHEN @PARM_Plan = 'ACTUAL' THEN PROD_Hours_actual ELSE
						ISNULL(PROD_Hours_actual, PROD_Hours_plan) END END AS PROD_Hours,
				CASE WHEN @PARM_Plan = 'PLAN' THEN NonPROD_Hours_plan ELSE
					CASE WHEN @PARM_Plan = 'ACTUAL' THEN NonPROD_Hours_actual ELSE
						ISNULL(NonPROD_Hours_actual, NonPROD_Hours_plan) END END AS NonPROD_Hours,
				CASE WHEN @PARM_Plan = 'PLAN' THEN PROD_Hours_plan + NonPROD_Hours_plan ELSE
					CASE WHEN @PARM_Plan = 'ACTUAL' THEN PROD_Hours_actual + NonPROD_Hours_actual ELSE
						ISNULL(PROD_Hours_plan + NonPROD_Hours_plan, PROD_Hours_actual + NonPROD_Hours_actual) END END AS Total_Hours,
				CASE WHEN @PARM_Plan = 'PLAN' THEN PROD_Days_plan ELSE
					CASE WHEN @PARM_Plan = 'ACTUAL' THEN PROD_Days_actual ELSE
						ISNULL(PROD_Days_actual, PROD_Days_plan) END END AS PROD_Days,
				CASE WHEN @PARM_Plan = 'PLAN' THEN CAP_Days_plan ELSE
					CASE WHEN @PARM_Plan = 'ACTUAL' THEN CAP_Days_actual ELSE
						ISNULL(CAP_Days_actual, CAP_Days_plan) END END AS CAP_Days,
				CASE WHEN (service_weekday NOT BETWEEN 2 AND 6) THEN 0.0 ELSE
					CASE WHEN @PARM_Plan = 'PLAN' THEN NonCAP_Hours_plan ELSE
						CASE WHEN @PARM_Plan = 'ACTUAL' THEN NonCAP_Hours_actual ELSE
							ISNULL(NonCAP_Hours_actual, NonCAP_Hours_plan) END END END AS NonCAP_Hours,
				CASE WHEN (service_weekday NOT BETWEEN 2 AND 6) THEN 0.0 ELSE
					CASE WHEN @PARM_Plan = 'PLAN' THEN NonCAP_Days_plan ELSE
						CASE WHEN @PARM_Plan = 'ACTUAL' THEN NonCAP_Days_actual ELSE
							ISNULL(NonCAP_Days_actual, NonCAP_Days_plan) END END END AS NonCAP_Days,
				MIS_Reports.dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date), DATEADD(d, 6, DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date)), 'FULL') AS workdays,
				MIS_Reports.dbo.uf_NAV_DateDays(service_date, service_date, 'FULL') AS Capacity_day,
				MIS_Reports.dbo.uf_NAV_RSE_Revenue(NULL, RES_no, service_date, service_date) AS OHS_DayRevenue, 
				ISNULL(MIS_Reports.dbo.uf_NAV_RSE_AA(RES_no, NULL, service_date), 'AA' ) AS week_AA,
				NULL AS region_name,
				NULL AS region_productivity,
				0 AS OHS_count

			FROM MIS_Reports.dbo.uv_NAV_RSE_Productive_Hours
			WHERE service_date BETWEEN @PARM_start AND @PARM_stop
				AND RES_Type = 'OHS'

			UNION ALL

			SELECT	R.RES_no
					, MIS_Reports.dbo.uf_NAV_EmployeeInfo(R.RES_no, 'NAME') AS RES_name, 
					D.service_date, LEFT( CONVERT(varchar(20), service_date, 1), 5 ) AS datestr,
					D.service_week, DATEADD(day, - (DATEPART(weekday, D.service_date) - 1), D.service_date) AS firstday,
					NULL AS PROD_Hours, 
					NULL AS NonPROD_Hours, 
					NULL AS Total_Hours, 
					NULL AS PROD_Days, 
					NULL AS CAP_Days,
					NULL AS NonCAP_Hours,
					NULL AS NonCAP_Days,
					MIS_Reports.dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date), DATEADD(d, 6, DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date)), 'FULL') AS workdays,
					NULL AS Capacity_Day, 
					NULL AS OHS_DayRevenue,
					ISNULL( MIS_Reports.dbo.uf_NAV_RSE_AA(R.RES_no, NULL, D.service_date), '' ) AS week_AA,
					MIS_Reports.dbo.uf_NAV_RSE_Region(R.RES_no, NULL, D.service_date, 'NAME') AS region_name,
					CAST(MIS_Reports.dbo.uf_NAV_RSE_Region(R.RES_no, NULL, D.service_date, 'PROD') AS decimal(10,2)) AS region_productivity,
					1 AS OHS_count

			FROM
			(
				SELECT	RES.No_ AS RES_no
						, RES.Name AS RES_name
						, RES.[Resource Group No_] AS RES_group
				FROM dbo.Examinetics$Resource AS RES
					INNER JOIN dbo.Examinetics$Employee AS EMP ON RES.No_ = EMP.[Resource No_]
				WHERE EMP.Status = 0
					AND RES.Blocked = 0
					AND EMP.Blocked = 0
					AND RES.[Resource Group No_] IN ('OHS_AUDIO_FT', 'OHS_AUDIO_HOURLY', 'OHS_AUDIO_PT', 'OHS_AUDIO_ROT')
			) R
				CROSS JOIN
				(
					SELECT	DATEADD(week, date_index - {fn WEEK(@PARM_start)}, @PARM_start) AS service_date, 
							date_index AS service_week
					FROM MIS_Reports.dbo.Date_Index
					WHERE date_index BETWEEN {fn WEEK(@PARM_start)} AND {fn WEEK(@PARM_stop)}
				) D
		) AS OHS_PROD

WHERE	@PARM_AA = 'ALL' OR week_AA = @PARM_AA COLLATE SQL_Latin1_General_CP1_CI_AS