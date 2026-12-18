DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_plan	VARCHAR(12)
--DECLARE @PARM_service_type	VARCHAR(20)

SET @PARM_START = '5/25/2014'
SET @PARM_START = '12/29/2013'
SET @PARM_STOP = '12/27/2014'
SET @PARM_plan = '2014_PLAN'
--SET @PARM_service_type = 'AUDIO'

DECLARE @TBL_FINAL TABLE
(
	matrix_sort			INT
	, Category			VARCHAR(50)
	, CatOrder			INT
	, period_start		DATETIME
	, service_period	INT
	, service_year		INT
	, RPR_revenue		DEC(38,2)
	, WOL_days			DEC(38,2)
)

DECLARE @CurrPeriodStart	DATETIME
SET	@CurrPeriodStart = dbo.uf_NAV_AccountingPeriodStart(getdate())

----------------------------------------------------------------------------------------------------------------------------
-- LeveledProductivity (matrix_sort = 1)
----------------------------------------------------------------------------------------------------------------------------
INSERT INTO @TBL_FINAL
	-- PROD Days
	SELECT	1 AS matrix_sort
			, 'Leveled PROD Unit Days' AS Category
			, 1 as CatOrder
			, dbo.uf_NAV_AccountingPeriodStart(month_date) AS period_start
			, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period
			, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, 0 AS RPR_revenue
			, ops_audiounitdays AS WOL_days
	FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW BPLAN
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan 
		AND entry_type = 'PLAN'

	UNION ALL
	SELECT 1 AS matrix_sort
			, 'Leveled PROD OHS Days' AS Category
			, 2 as CatOrder
			, dbo.uf_NAV_AccountingPeriodStart(month_date) AS period_start
			, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period
			, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, 0 AS RPR_revenue
			, ops_audioOHSdays AS WOL_days
	FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW BPLAN
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

----------------------------------------------------------------------------------------------------------------------------
-- BacklogRevenueSummary & BacklogDaysSummary (matrix_sort = 2)
----------------------------------------------------------------------------------------------------------------------------
INSERT INTO @TBL_FINAL
	-- Budget for AUDIO only (2 AS matrix_sort)
	SELECT	2												AS matrix_sort
			, 'Planned'										AS Category
			, 1												AS CatOrder
			, dbo.uf_NAV_AccountingPeriodStart(month_date)	AS period_start
			, dbo.uf_NAV_AccountingPeriodNo(month_date)		AS service_period
			, dbo.uf_NAV_AccountingPeriodYear(month_date)	AS service_year
			, rev_audio										AS RPR_revenue
			, ops_audiounitdays								AS WOL_days
	FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW BPLAN
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

	UNION ALL
	--Base Revenue - ACTUAL
	SELECT	2							AS matrix_sort
			, 'Booked'					AS Category
			, 2							AS CatOrder
			, period_start				AS period_start
			, service_period			AS service_period
			, service_year				AS service_year
			, SUM(RPR_revenue)			AS RPR_revenue
			, SUM(WOL_days)				AS WOL_days
	FROM
	(
		SELECT	dbo.uf_NAV_AccountingPeriodStart(service_date) AS period_start
				, dbo.uf_NAV_AccountingPeriodYear(service_date) AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(service_date) AS service_period
				, service_date
				, WOH.[Reason Code] AS reason_code
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')	AS RPR_revenue
				, dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)								AS WOL_days
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN
				(
					SELECT	No_ AS WO_No
							, COALESCE(CASE WHEN [Service End Date] <> '1753-01-01' THEN [Service End Date] ELSE NULL END, [Service Start Date]) AS service_date
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header]
				) D ON D.WO_No = WOH.No_
		WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type = 'AUDIO'
	) T
	WHERE WO_revenue_status NOT IN ('CANCELLED', 'OPEN', 'LOST')
		AND NOT (WO_revenue_status = 'NEW' AND reason_code = 'BUDGET')
	GROUP BY period_start
			, service_period
			, service_year

	-- 'Backlog Revenue (Backlog)
	UNION ALL
	SELECT	2								AS matrix_sort
			, 'Backlog'						AS Category
			, 4								AS CatOrder
			, period_start					AS period_start
			, service_period				AS service_period
			, service_year					AS service_year
			, SUM(RPR_revenue)				AS RPR_revenue
			, SUM(WOL_days)					AS WOL_days
	FROM
	(
		SELECT	dbo.uf_NAV_AccountingPeriodStart(service_date) AS period_start
				, dbo.uf_NAV_AccountingPeriodYear(service_date) AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(service_date) AS service_period
				, service_date
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS revenue_status
				, WOH.[Reason Code] AS reason_code
				, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')	AS RPR_revenue
				, dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)								AS WOL_days
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN
				(
					SELECT	No_ AS WO_No
							, COALESCE(CASE WHEN [Service End Date] <> '1753-01-01' THEN [Service End Date] ELSE NULL END, [Service Start Date]) AS service_date
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header]
				) D ON D.WO_No = WOH.No_
		WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type = 'AUDIO'
	) RPR
	WHERE revenue_status IN ('OPEN')
	GROUP BY period_start	
			 , service_year	
			 , service_period

INSERT INTO @TBL_FINAL
	SELECT	2									AS matrix_sort
			, 'Variance'						AS Category
			, 3									AS CatOrder
			, A.period_start					AS period_start	
			, A.service_period					AS service_period
			, A.service_year					AS service_year
			, -(A.RPR_revenue - B.RPR_revenue)	AS RPR_revenue
			, -(A.WOL_days - B.WOL_days)		AS WOL_days
	FROM @TBL_FINAL A
		INNER JOIN @TBL_FINAL B ON B.matrix_sort = A.matrix_sort
								AND B.service_period = A.service_period
								AND B.service_year = A.service_year
								AND B.CatOrder = 2
	WHERE A.matrix_sort = 2
		AND A.CatOrder = 1 

INSERT INTO @TBL_FINAL
	SELECT	2						AS matrix_sort
			, 'Cummulative'			AS Category
			, 8						AS CatOrder
			, A.period_start		AS period_start
			, A.service_period		AS service_period
			, A.service_year		AS service_year
			, CASE WHEN A.period_start >= @CurrPeriodStart THEN COALESCE(A.RPR_revenue, 0) + COALESCE(B.RPR_revenue, 0)
				ELSE COALESCE(B.RPR_revenue, 0) END AS RPR_revenue
			, CASE WHEN A.period_start >= @CurrPeriodStart THEN COALESCE(A.WOL_days, 0) + COALESCE(B.WOL_days, 0)
				ELSE COALESCE(B.WOL_days, 0) END AS WOL_days
	FROM @TBL_FINAL A
		LEFT OUTER JOIN @TBL_FINAL B ON B.matrix_sort = A.matrix_sort
										AND B.service_period = A.service_period
										AND B.service_year = A.service_year
										AND B.CatOrder = 4
	WHERE A.matrix_sort = 2
		AND A.CatOrder = 3

;WITH CTE AS
(
	SELECT	matrix_sort
			, Category
			, CatOrder
			, period_start
			, service_period
			, service_year
			, RPR_revenue
			, WOL_days
	FROM @TBL_FINAL
	WHERE matrix_sort = 2
		AND CatOrder = 8
		AND service_period = dbo.uf_NAV_AccountingPeriodNo(@PARM_START)

	UNION ALL
	SELECT	T.matrix_sort
			, T.Category
			, T.CatOrder
			, T.period_start
			, T.service_period
			, T.service_year
			, CTE.RPR_revenue + T.RPR_revenue AS RPR_revenue
			, CTE.WOL_days + T.WOL_days AS WOL_days
	FROM CTE
		INNER JOIN @TBL_FINAL T ON T.matrix_sort = CTE.matrix_sort
								AND T.CatOrder = CTE.CatOrder
								AND T.service_year = CTE.service_year
								AND T.service_period = CTE.service_period + 1
)

UPDATE T
SET T.RPR_revenue = CTE.RPR_revenue
	, T.WOL_days = CTE.WOL_days
FROM @TBL_FINAL T
	INNER JOIN CTE ON CTE.matrix_sort = T.matrix_sort
					AND CTE.CatOrder = T.CatOrder
					AND CTE.service_year = T.service_year
					AND CTE.service_period = T.service_period

SELECT * 
FROM @TBL_FINAL
ORDER BY matrix_sort
		, CatOrder
		, service_year
		, service_period
/*
----------------------------------------------------------------------------------------------------------------------------
-- BacklogDaysSummary (matrix_sort = 3)
----------------------------------------------------------------------------------------------------------------------------
INSERT INTO @TBL_FINAL
	--Unit Days - plan
	SELECT	3												AS matrix_sort
			, 'Planned Days (Reforecast)'					AS Category
			, 1												AS CatOrder
			, dbo.uf_NAV_AccountingPeriodStart(month_date)	AS period_start
			, dbo.uf_NAV_AccountingPeriodNo(month_date)		AS service_period
			, dbo.uf_NAV_AccountingPeriodYear(month_date)	AS service_year
			, 0												AS RPR_revenue
			, ops_audiounitdays								AS WOL_days
	--INTO	#temp1
	FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW BPLAN
	WHERE month_date BETWEEN @PARM_start AND @PARM_stop
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

	UNION ALL
	-- Unit Days - Actual
	SELECT	3								AS matrix_sort
			, 'Booked Days (Prod Summary)'	AS Category
			, 2								AS CatOrder
			, period_start					AS period_start
			, service_period				AS service_period
			, service_year					AS service_year
			, 0								AS RPR_revenue
			, SUM(WOL_days)					AS WOL_days
	--INTO	#temp2
	FROM
	(
		SELECT dbo.uf_NAV_AccountingPeriodStart(COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date]))) AS period_start
				, dbo.uf_NAV_AccountingPeriodYear(COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date]))) AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date]))) AS service_period
				, COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date])) AS service_date
				, WOH.[Reason Code] AS reason_code
				, CASE WHEN (WOH.Lost <> 0)		THEN 'LOST'
					WHEN (WOH.Closed <> 0)		THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0)	THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0)	THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS WOL_days
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		WHERE WOH.service_type = 'AUDIO'
	) T
	WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
		AND WO_revenue_status NOT IN ('CANCELLED', 'OPEN', 'LOST')
		AND NOT (WO_revenue_status = 'NEW' AND reason_code = 'BUDGET')
	GROUP BY period_start	
			 , service_period
			 , service_year	

	-- Backlog Days
	UNION ALL
	SELECT	3					AS matrix_sort
			, 'Backlog Days'	AS Category
			, 4					AS CatOrder
			, period_start		AS period_start
			, service_period	AS service_period
			, service_year		AS service_year
			, 0					AS RPR_revenue
			, SUM(WOL_days)		AS WOL_days
	FROM
	(
		SELECT	dbo.uf_NAV_AccountingPeriodStart(COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date]))) AS period_start
				, dbo.uf_NAV_AccountingPeriodYear(COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date]))) AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date]))) AS service_period
				, COALESCE(dbo.uf_NAV_DateClean([Service End Date]), dbo.uf_NAV_DateClean([Service Start Date])) AS service_date		
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS revenue_status
				, WOH.[Reason Code] AS reason_code
				, dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS WOL_days
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		WHERE WOH.service_type = 'AUDIO'
	) RPR
	WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
		AND revenue_status IN ('OPEN')
	GROUP BY period_start	
			 , service_year	
			 , service_period

-- Variance
INSERT INTO @TBL_FINAL
	SELECT	3								AS matrix_sort
			, 'Variance'					AS Category
			, 3								AS CatOrder
			, A.period_start				AS period_start	
			, A.service_period				AS service_period
			, A.service_year				AS service_year
			, 0								AS RPR_revenue
			, -(A.WOL_days - B.WOL_days)	AS WOL_days
	FROM @TBL_FINAL A
		INNER JOIN @TBL_FINAL B ON B.matrix_sort = A.matrix_sort
								AND B.service_period = A.service_period
								AND B.service_year = A.service_year
								AND B.CatOrder = 2
	WHERE A.matrix_sort = 3
		AND A.CatOrder = 1 

-- Cummulative Backlog 
INSERT INTO @TBL_FINAL
	SELECT	3							AS matrix_sort
			, 'Cummulative Backlog '	AS Category
			, 8							AS CatOrder
			, A.period_start			AS period_start
			, A.service_period			AS service_period
			, A.service_year			AS service_year
			, 0							AS RPR_revenue
			, CASE WHEN A.period_start >= @CurrPeriodStart THEN COALESCE(A.WOL_days, 0) + COALESCE(B.WOL_days, 0)
				ELSE B.WOL_days END AS WOL_days
	FROM @TBL_FINAL A
		LEFT OUTER JOIN @TBL_FINAL B ON B.matrix_sort = A.matrix_sort
										AND B.service_period = A.service_period
										AND B.service_year = A.service_year
										AND B.CatOrder = 4
	WHERE A.matrix_sort = 3
		AND A.CatOrder = 3

;WITH CTE AS
(
	SELECT	matrix_sort
			, Category
			, CatOrder
			, period_start
			, service_period
			, service_year
			, WOL_days
	FROM @TBL_FINAL
	WHERE matrix_sort = 3
		AND CatOrder = 8
		AND service_period = dbo.uf_NAV_AccountingPeriodNo(@PARM_START)

	UNION ALL
	SELECT	T.matrix_sort
			, T.Category
			, T.CatOrder
			, T.period_start
			, T.service_period
			, T.service_year
			, CTE.WOL_days + T.WOL_days AS WOL_days
	FROM CTE
		INNER JOIN @TBL_FINAL T ON T.matrix_sort = CTE.matrix_sort
								AND T.CatOrder = CTE.CatOrder
								AND T.service_year = CTE.service_year
								AND T.service_period = CTE.service_period + 1
)

UPDATE T
SET T.WOL_days = CTE.WOL_days
FROM @TBL_FINAL T
	INNER JOIN CTE ON CTE.matrix_sort = T.matrix_sort
					AND CTE.CatOrder = T.CatOrder
					AND CTE.service_year = T.service_year
					AND CTE.service_period = T.service_period


SELECT * FROM @TBL_FINAL --WHERE matrix_sort = 3


select	'Cummulative Backlog' as Category,
		7 as CatOrder,
		a.period_start,
		a.service_period,
		a.service_year,
		(case when a.period_start >= @CurrPeriodStart THEN
			(case when a.days is null THEN 0 else a.days end
				+ case when b.days is null THEN 0 else b.days end)
		ELSE b.days END) as days
--				+ case when c.days is null THEN 0 else c.days end
--				+ case when d.days is null THEN 0 else d.days end) as days
INTO	#temp_cumm
from	#temp_var a
		left outer join #temp3 b on a.service_period = b.service_period AND a.service_year = b.service_year
--		left outer join #temp4 c on a.service_period = c.service_period AND a.service_year = c.service_year
--		left outer join #temp5 d on a.service_period = d.service_period AND a.service_year = d.service_year

INSERT	#temp_final
SELECT	*
FROM	#temp_cumm

DECLARE
	@category		varchar(50),
	@CatOrder		int,
	@period_start	datetime,
	@service_period	int,
	@service_year	int,
	@days			float,
	@prev_cumm		float

DECLARE Cumm_cursor CURSOR
FOR	SELECT * from #temp_final WHERE CatOrder = 7 ORDER BY service_year, service_period
OPEN Cumm_cursor
FETCH NEXT FROM Cumm_cursor 
INTO	@category,
		@CatOrder,
		@period_start,
		@service_period,
		@service_year,
		@days
WHILE @@FETCH_STATUS = 0
BEGIN
	SET @prev_cumm =(SELECT days
					 FROM	#temp_final
					 WHERE	service_period = @service_period - 1
							AND service_year = @service_year
							AND CatOrder = 7)
	UPDATE #temp_final
	SET		days = days + (CASE when @prev_cumm is null THEN 0 ELSE @prev_cumm END)
	WHERE	service_period = @service_period
			AND service_year = service_year
			AND CatOrder = 7

	FETCH NEXT FROM Cumm_cursor 
	INTO	@category,
			@CatOrder,
			@period_start,
			@service_period,
			@service_year,
			@days
END
CLOSE Cumm_cursor;
DEALLOCATE Cumm_cursor;

--------------

select * from #temp_final
*/