
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_PLAN		VARCHAR(20)

SET @PARM_START = '1/1/2017'
SET @PARM_STOP	= '1/28/2017'
SET @PARM_PLAN	= '2017_PLAN'


DECLARE @PARM_PERIOD INT
SET @PARM_PERIOD = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START)

IF OBJECT_ID('tempdb..#TBL_TARGETS') IS NOT NULL
	DROP TABLE #TBL_TARGETS

CREATE TABLE #TBL_TARGETS
(
	AA				VARCHAR(65)
	, PERIOD		INT
	, UNIT_TARGET	DEC(7,1)
)

IF OBJECT_ID('tempdb..#TBL_UNIT_INFO') IS NOT NULL
	DROP TABLE #TBL_UNIT_INFO

CREATE TABLE #TBL_UNIT_INFO
(
	PERIOD				INT
	, PERIOD_NAME		VARCHAR(30)
	, AA				VARCHAR(65)
	, UNIT_Target		DEC(7,1)
	, UNIT_Days_Booked	DEC(10,1)
	, UNIT_PCT_Complete	DEC(20,4)
	, UNIT_Remain_Book	DEC(7,1)
	, REV_Remaining		DEC(30,2)
	, REV_Booked		DEC(30,2)
	, RPR_Backlog_Carry	DEC(30,2)
	, PLN_REV_GOAL		DEC(38,2)
	, PLN_UNIT_DAYS		DEC(38,2)
	, PLN_OHS_DAYS		DEC(38,2)
)

IF OBJECT_ID('tempdb..#TBL_BACKLOG') IS NOT NULL
	DROP TABLE #TBL_BACKLOG

CREATE TABLE #TBL_BACKLOG
(
	AA						VARCHAR(65)
	, RPR_Backlog_Period	DEC(30,2)
	, Backlog_Unit_Days		DEC(7,1)
)

IF OBJECT_ID('tempdb..#TBL_CAP_DAYS') IS NOT NULL
	DROP TABLE #TBL_CAP_DAYS

CREATE TABLE #TBL_CAP_DAYS
(
	AA				VARCHAR(65)
	, RES_no		VARCHAR(20)
	, WE			DATETIME
	, Work_Days		INT
	, Capacity_Days	INT
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	AA				VARCHAR(65)
	, RES_no		VARCHAR(20)
	, WE			DATETIME
	, Work_Days		INT
	, Capacity_Days	INT
)

INSERT INTO #TBL_TARGETS
	SELECT	'AHEADY'			, @PARM_PERIOD, 66.0
	UNION ALL
	SELECT	'BILLIE.WIGGS'		, @PARM_PERIOD, 69.0
	UNION ALL
	SELECT	'BPRATT'			, @PARM_PERIOD, 35.0
	UNION ALL
	SELECT	'DANIEL.VENDITTI'	, @PARM_PERIOD, 69.0
	UNION ALL
	SELECT	'DBATSON'			, @PARM_PERIOD, 95.0
	UNION ALL
	SELECT	'DENISE.FANTROY'	, @PARM_PERIOD, 31.0
	UNION ALL
	SELECT	'DOUG.DOWN'			, @PARM_PERIOD, 47.0
	UNION ALL
	SELECT	'JAMES.POWELL'		, @PARM_PERIOD, 57.0
	UNION ALL
	SELECT	'JENNIFER.PENLAND'	, @PARM_PERIOD, 50.0
	UNION ALL
	SELECT	'JORDAN.BUNCE'		, @PARM_PERIOD, 94.0
	UNION ALL
	SELECT	'LASHAUNDA.JACKSON'	, @PARM_PERIOD, 200.0
	UNION ALL
	SELECT	'MEGHAN.MURPHY'		, @PARM_PERIOD, 57.0
	UNION ALL
	SELECT	'RANDI.SHAW'		, @PARM_PERIOD, 66.0
	UNION ALL
	SELECT	'SARAH.SLEDD'		, @PARM_PERIOD, 83.0


INSERT INTO #TBL_UNIT_INFO
	SELECT	T.Period
			, T.Period_Name
			, T.AA
			, A.UNIT_Target
			, T.PROD_Days_plan AS UNIT_Days_Booked
			, T.PROD_Days_plan /  A.UNIT_TARGET AS UNIT_PCT_Complete
			, CASE WHEN (A.UNIT_TARGET - T.PROD_Days_plan) <= 0 THEN 0 ELSE CONVERT(DEC(7,1), A.UNIT_TARGET - T.PROD_Days_plan) END AS UNIT_Remain_Book
			, 0 AS REV_Remaining
			, 0 AS REV_Booked
			, 0 AS RPR_Backlog_Carry
			, 0 AS PLN_REV_GOAL
			, 0 AS PLN_UNIT_DAYS
			, 0 AS PLN_OHS_DAYS
	FROM 
	(
		SELECT	Period
				, Period_Name
				, AA
				, SUM(PROD_Days_plan) AS PROD_Days_plan
				, SUM(PROD_Days_actual) AS PROD_Days_actual
		FROM
		(				
			SELECT	Period
					, Period_Name
					, WE
					, AA
					, RSE_No
					, service_date
					, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(Billable_Duration_plan), WO_no, 0) AS PROD_Days_plan
					, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(Billable_Duration_actual), WO_no, 0) AS PROD_Days_actual
			FROM
			(
				SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RSE.Date) AS Period
						, 'Period ' + CONVERT(VARCHAR(5), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RSE.Date)) + ' ' + CONVERT(VARCHAR(5), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(RSE.Date)) AS Period_Name
						, DATEADD(d, 1 - DATEPART(dw, RSE.Date), RSE.Date) AS WE
						, RSE.Date as service_date
						, WOH.No_ AS WO_no
						, RSE.No_ AS RSE_No
						, WOH.[Account Administrator] AS AA 
						, MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[Start Time], RSE.[Stop Time]) AS Billable_Duration_plan
						, MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[start_actual], RSE.[stop_actual]) AS Billable_Duration_actual
				FROM dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
					AND WOH.service_type = 'AUDIO'
					AND RSE.Purpose =  'SHIFT'
					AND WOH.Verbal <> 0 -- WO must be RPR valid
					AND SUBSTRING(RSE.No_, 1, 2) = 'UN'
			) RSE
			GROUP BY Period
					, Period_Name
					, WE
					, RSE_No
					, service_date
					, WO_no
					, AA
		) R
		GROUP BY Period
				, Period_Name
				, AA
	) T
		LEFT OUTER JOIN #TBL_TARGETS A ON A.AA = T.AA COLLATE SQL_Latin1_General_CP1_CI_AS
									AND A.PERIOD = T.PERIOD
	ORDER BY T.Period_Name
			, T.AA

 --SELECT * FROM #TBL_UNIT_INFO
 
INSERT INTO #TBL_BACKLOG
	SELECT	AA
			, SUM(RPR_revenue) AS RPR_Backlog_Period
			, SUM(Backlog_Unit_Days) AS Backlog_Unit_Days
	FROM
	(
		SELECT	WOH.[Account Administrator] AS AA 
				, WOH.No_ AS WO_No
				, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'), 0) AS RPR_revenue
				, COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0) AS Backlog_Unit_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP 
			AND WOH.service_type = 'AUDIO'
			AND S.WO_Status = 'OPEN'
	) T
	GROUP BY AA

UPDATE #TBL_UNIT_INFO
SET RPR_Backlog_Carry = (SELECT	SUM(RPR_revenue)
						FROM
						(
							SELECT	COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'), 0) AS RPR_revenue
							FROM dbo.[Examinetics$Work Order Header] WOH
								INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							WHERE WOH.[Service Start Date] BETWEEN DATEADD(d, -90, @PARM_START) AND DATEADD(d, -1, @PARM_START) 
								AND WOH.service_type = 'AUDIO'
								AND S.WO_Status = 'OPEN'
						) T)

-- Add Revenue booked values to the REV_Booked column
UPDATE #TBL_UNIT_INFO
SET REV_Booked = (
					SELECT	SUM(WOL.Amount) AS RPR_revenue
					FROM dbo.[Examinetics$Work Order Line] WOL
						INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = WOL.[Work Order No_]
					WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP 
						AND WOH.Status = 'BOOKED'
						AND WOH.service_type = 'AUDIO'
						AND NOT (WOL.[Type] = 'PANEL'	AND WOL.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
						AND NOT (WOL.[Type] = 'TEST'	AND WOL.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST'))
				)

DECLARE @UNIT_Days_Booked	DEC(10,1)
SET @UNIT_Days_Booked = (SELECT SUM(UNIT_Days_Booked) FROM #TBL_UNIT_INFO)

-- Add REV_Remaining value calculations
UPDATE #TBL_UNIT_INFO
SET REV_Remaining = REV_Booked / @UNIT_Days_Booked

--  Add values to the PLN_REV_GOAL, PLN_UNIT_DAYS and PLN_OHS_DAYS columns from the Budget
UPDATE T
SET	T.PLN_REV_GOAL = A.PLN_REV_GOAL
	, T.PLN_UNIT_DAYS = A.PLN_UNIT_DAYS
	, T.PLN_OHS_DAYS = A.PLN_OHS_DAYS
FROM #TBL_UNIT_INFO T
	INNER JOIN
		(
			SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START) AS period_no
					, rev_audio AS PLN_REV_GOAL
					, ops_audiounitdays AS PLN_UNIT_DAYS
					, ops_audioOHSdays AS PLN_OHS_DAYS
			FROM	dbo.Examinetics$EXM_Budget_NEW
			WHERE MONTH_DATE = @PARM_START
				AND entry_type = 'PLAN'
				AND plan_type = @PARM_PLAN
		) A ON A.period_no = T.PERIOD

INSERT INTO #TBL_CAP_DAYS
	SELECT	AA
			, RES_no
			, WE
			, MIN(workdays) AS Work_Days
			, SUM(Capacity_day) AS Capacity_Days
	FROM
	(
		SELECT	DISTINCT WOH.[Account Administrator] AS AA
				, RSE.No_ AS RES_no
				, DATEADD(d, 1 - DATEPART(dw, RSE.Date), RSE.Date) AS WE
				, RSE.Date AS service_date
				, 5 - COALESCE(DT.HOL_CT, 0) AS workdays
				, CASE WHEN (DATEPART(weekday, RSE.Date) IN (2,3,4,5,6)) AND H.holiday IS NULL THEN 1 ELSE 0 END AS Capacity_day
		FROM dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
			LEFT OUTER JOIN dbo.Examinetics$EXM_Holidays H ON H.holiday = RSE.Date
			LEFT OUTER JOIN
				(
					SELECT	DATEADD(d, 1 - DATEPART(dw, holiday), holiday) AS WE
							, COUNT(holiday) AS HOL_CT
					FROM dbo.Examinetics$EXM_Holidays
					WHERE holiday BETWEEN @PARM_START AND @PARM_STOP
					GROUP BY DATEADD(d, 1 - DATEPART(dw, holiday), holiday)
				) DT ON DT.WE = DATEADD(d, 1 - DATEPART(dw, RSE.Date), RSE.Date)

		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type = 'AUDIO'
			AND WOH.Verbal <> 0 -- WO must be RPR valid
			AND SUBSTRING(RSE.No_, 1, 2) = 'UN'
			AND DATEPART(weekday, RSE.Date) IN (2,3,4,5,6)
		) UNIT_PROD
	WHERE service_date between @PARM_START and @PARM_STOP
	GROUP BY AA, RES_no, WE

--SELECT * FROM #TBL_CAP_DAYS

INSERT INTO #TBL_TEMP
	SELECT	AA
			, RES_no
			, WE
			, MIN(workdays) AS Work_Days
			, SUM(Capacity_day) AS Capacity_Days
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_RSE_AA(NULL, FA.No_, DT.WE) AS AA
				, FA.No_ AS RES_no
				, DT.WE
				, MIS_Reports.dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(weekday, DT.WE) -1), DT.WE), DATEADD(d, 6, DATEADD(d, - (DATEPART(weekday, DT.WE) -1), DT.WE)), 'FULL') AS workdays
				, 0 AS Capacity_day
		FROM dbo.[Examinetics$Fixed Asset] FA
			CROSS JOIN
			(
				SELECT	DATEADD(week, date_index - DATEPART(wk, @PARM_START),  @PARM_START) AS WE
				FROM	MIS_Reports.dbo.Date_Index
				WHERE	date_index BETWEEN DATEPART(wk, @PARM_START) AND DATEPART(wk, @PARM_STOP)
			) AS DT
			WHERE FA.Blocked = 0
				AND FA.Inactive = 0
				AND FA.[Resource Type] = 2
				AND FA.[Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT')
		) AS UNIT_PROD
	GROUP BY AA, RES_no, WE

INSERT INTO #TBL_CAP_DAYS
	SELECT	T.AA
			, T.RES_no
			, T.WE
			, T.Work_Days
			, T.Capacity_Days
	FROM #TBL_TEMP T
		LEFT OUTER JOIN #TBL_CAP_DAYS C ON C.AA = T.AA
										AND C.RES_no = T.RES_no
										AND C.WE = T.WE
	WHERE C.AA IS NULL

SELECT	U.PERIOD
		, U.PERIOD_NAME				
		, U.AA				
		, U.UNIT_Target
		, U.UNIT_Days_Booked
		, U.UNIT_PCT_Complete
		, U.UNIT_Remain_Book
		, B.RPR_Backlog_Period
		, U.RPR_Backlog_Carry
		, B.Backlog_Unit_Days
		, CONVERT(DEC(30,2), U.REV_Remaining * U.UNIT_Remain_Book) AS REV_Remaining
		, CAP.CAP_Days
		, U.REV_Booked
		, U.PLN_REV_GOAL
		, U.PLN_UNIT_DAYS
		, U.PLN_OHS_DAYS
FROM #TBL_UNIT_INFO U
	LEFT OUTER JOIN #TBL_BACKLOG B ON B.AA = U.AA
	INNER JOIN
		(
			SELECT	AA
					, SUM(Work_Days) - SUM(Capacity_Days) AS Cap_Days
			FROM #TBL_CAP_DAYS
			GROUP BY AA
		) CAP ON CAP.AA = U.AA

