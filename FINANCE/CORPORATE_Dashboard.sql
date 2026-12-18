DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_plan		VARCHAR(20)
DECLARE @PARM_lostafter	DATETIME

SET @PARM_START		= '5/28/2017'
SET @PARM_STOP		= '7/1/2017'
SET @PARM_plan		= '2017_PLAN'
SET @PARM_lostafter = '10/12/2016'
/*
IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
    DROP TABLE #TBL_PLAN
CREATE TABLE #TBL_PLAN
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP
CREATE TABLE #TBL_TEMP
(
	service_sort			INT
	, service_type			VARCHAR(25)
	, service_year			INT
	, service_period		INT
	, Service_Date			DATETIME
	, reason_code			VARCHAR(10)
	, WO_revenue_status		VARCHAR(20)
	, new_customer			VARCHAR(20)
	, creation_date			DATETIME
	, date_lost				DATETIME
	, RPR_revenue			DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_BASE') IS NOT NULL
    DROP TABLE #TBL_BASE
CREATE TABLE #TBL_BASE
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_VARIANCE') IS NOT NULL
    DROP TABLE #TBL_VARIANCE
CREATE TABLE #TBL_VARIANCE
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_BACKLOG') IS NOT NULL
    DROP TABLE #TBL_BACKLOG
CREATE TABLE #TBL_BACKLOG
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	--, new_customer		VARCHAR(20)
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL
CREATE TABLE #TBL_FINAL
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

DECLARE @PARM_FLAG	INT

SET @PARM_FLAG = CASE WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP) THEN 0
					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) <> MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP) THEN 1 END

DECLARE	@PARM_STARTPERIOD		INT
DECLARE	@PARM_STOPPERIOD		INT
DECLARE	@PARM_STARTYEAR			INT
DECLARE	@PARM_STOPYEAR			INT
DECLARE @PARM_STARTYEARPERIOD	DATETIME
DECLARE @PARM_STOPYEARPERIOD	DATETIME
DECLARE @PARM_plan1				VARCHAR(20)
DECLARE @PARM_plan2				VARCHAR(20)

SET @PARM_STARTPERIOD	= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START)
SET @PARM_STARTYEAR		= MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START)
SET @PARM_STOPPERIOD	= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)
SET @PARM_STOPYEAR		= MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP)

SET @PARM_STARTYEARPERIOD = (	SELECT	TOP 1 period_start  AS WE
								FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
								WHERE CONVERT(INT, RIGHT(period_name, 4)) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START)
								ORDER BY period_start
							) 
SET @PARM_STOPYEARPERIOD = (	SELECT	TOP 1 period_stop  AS WE
								FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
								WHERE CONVERT(INT, RIGHT(period_name, 4)) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP)
								ORDER BY period_stop DESC
							) 

IF @PARM_FLAG = 1 -- Used if crossing years for the report
BEGIN
	SET @PARM_plan1			=	(	SELECT	TOP 1 B.plan_type
									FROM dbo.Examinetics$EXM_Budget_NEW B 
										INNER JOIN  MIS_Reports.dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
									WHERE B.entry_type = 'PLAN' 
										AND CONVERT(INT, RIGHT(period_name, 4)) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STARTYEARPERIOD)
										AND period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOPYEARPERIOD)
									ORDER BY B.plan_type DESC
								)
	SET @PARM_plan2			=	(	SELECT	TOP 1 B.plan_type
									FROM dbo.Examinetics$EXM_Budget_NEW B 
										INNER JOIN  MIS_Reports.dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
									WHERE B.entry_type = 'PLAN' 
										AND CONVERT(INT, RIGHT(period_name, 4)) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOPYEARPERIOD)
										AND period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOPYEARPERIOD)
									ORDER BY B.plan_type DESC
								)
END
ELSE
BEGIN
	SET @PARM_plan1 = @PARM_plan
	SET @PARM_plan2 = NULL
END
	
-------------------------------------------------------------------------------------------------------------------
-- Create RPR Summary Information
-------------------------------------------------------------------------------------------------------------------
-- Budget Review for PLAN, NEW and LOST
INSERT INTO #TBL_PLAN
	-- AUDIO plan/new/lost data
	SELECT	1 as matrix_sort
			, CASE WHEN entry_type = 'PLAN' THEN 1 
				WHEN entry_type = 'NEW' THEN 2 
				WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
			, entry_type AS revenue_status
			, 1 as plan_sort
			, 'Budget' AS plan_value
			, 100 AS service_sort
			, 'AUDIO' AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period
			, rev_audio AS RPR_revenue
	FROM dbo.Examinetics$EXM_Budget_NEW
	WHERE month_date BETWEEN @PARM_STARTYEARPERIOD AND @PARM_STOPYEARPERIOD
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		AND entry_type IN ('PLAN', 'NEW', 'LOST')

	UNION ALL
	-- MMP plan/new/lost data
	SELECT	1 as matrix_sort
			, CASE WHEN entry_type = 'PLAN' THEN 1 
				WHEN entry_type = 'NEW' THEN 2 
				WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
			, entry_type AS revenue_status
			, 1 as plan_sort
			, 'Budget' AS plan_value
			, 200 AS service_sort
			, 'MMP'	AS service_type	
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period
			, rev_mmp AS RPR_revenue
	FROM dbo.Examinetics$EXM_Budget_NEW
	WHERE month_date BETWEEN @PARM_STARTYEARPERIOD AND @PARM_STOPYEARPERIOD
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		AND entry_type IN ('PLAN', 'NEW', 'LOST')

	UNION ALL
	-- ALL plan/new/lost data
	SELECT	1 as matrix_sort
			, CASE WHEN entry_type = 'PLAN' THEN 1 
				WHEN entry_type = 'NEW' THEN 2 
				WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
			, entry_type AS revenue_status
			, 1 as plan_sort
			, 'Budget' AS plan_value
			, 900 AS service_sort
			, 'ALL'	AS service_type	
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period
			, (rev_audio + rev_mmp + rev_ness + rev_clearance + rev_prosvcs + rev_dataservices + rev_other) AS RPR_revenue
	FROM dbo.Examinetics$EXM_Budget_NEW
	WHERE month_date BETWEEN @PARM_STARTYEARPERIOD AND @PARM_STOPYEARPERIOD
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		AND entry_type IN ('PLAN', 'NEW', 'LOST')

--SELECT * FROM #TBL_PLAN WHERE  service_year = 2017 and service_period = 5 and revenue_sort = 1

-- Create TEMP table with all Work Orders and Revenue
INSERT INTO #TBL_TEMP
	SELECT	CASE WHEN WOH.service_type = 'AUDIO' THEN 100
				WHEN WOH.service_type = 'MMP' THEN 200 END		AS service_sort
			, WOH.service_type									AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS service_period
			, S.Service_Date									AS Service_Date
			, WOH.[Reason Code]									AS reason_code
			, S.WO_Status										AS WO_revenue_status
			, WOH.[New Customer]								AS new_customer
			, WOH.[Creation Date]								AS creation_date
			, MIS_Reports.dbo.uf_NAV_DateClean(WOH.date_lost)				AS date_lost
			, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
				ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE Service_Date BETWEEN @PARM_STARTYEARPERIOD AND @PARM_STOPYEARPERIOD
		AND S.WO_Status NOT IN ('CANCELLED', 'VERBAL', 'REQUESTED')
		AND WOH.service_type IN ('AUDIO', 'MMP')

	UNION ALL
	SELECT	900													AS service_sort
			, 'ALL'												AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS service_period
			, S.Service_Date									AS Service_Date
			, WOH.[Reason Code]									AS reason_code
			, S.WO_Status										AS WO_revenue_status
			, WOH.[New Customer]								AS new_customer
			, WOH.[Creation Date]								AS creation_date
			, MIS_Reports.dbo.uf_NAV_DateClean(WOH.date_lost)				AS date_lost
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)			AS RPR_revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE Service_Date BETWEEN @PARM_STARTYEARPERIOD AND @PARM_STOPYEARPERIOD
		AND S.WO_Status NOT IN ('CANCELLED', 'VERBAL', 'REQUESTED')

-- Base Revenue
INSERT INTO #TBL_BASE
	SELECT	1 as matrix_sort
			, 1 as revenue_sort
			, 'PLAN' AS revenue_status
			, 2 as plan_sort
			, 'Actual' AS plan_value	
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE WO_revenue_status NOT IN ('OPEN', 'LOST')
		AND reason_code NOT IN ('BUDGET')
		and service_type = 'audio'
		AND service_period = 6
	GROUP BY service_sort
			, service_type
			, service_year
			, service_period

	-- NEW Revenue
	UNION ALL
	SELECT	1 as matrix_sort
			, 2 as revenue_sort
			, 'NEW' AS revenue_status
			, 2 as plan_sort
			, 'Actual' AS plan_value
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE creation_date >= DATEADD(yy, -2, service_date)
		--AND (creation_date >= @PARM_lostafter OR @PARM_lostafter IS NULL)  -- Changed to New Revenue Snapshot - RKF- 1/2/2014
		AND WO_revenue_status NOT IN ('OPEN', 'LOST')
		AND new_customer IN ('NEW')
	GROUP BY service_sort
			, service_type
			, service_year
			, service_period

-- LOST Revenue
	UNION ALL
	SELECT	1 as matrix_sort
			, 3 as revenue_sort
			, 'LOST' AS revenue_status
			, 2 as plan_sort
			, 'Actual' AS plan_value
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(- RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE (date_lost >= @PARM_lostafter OR @PARM_lostafter IS NULL)   -- Changed to Lost Revenue Snapshot - RKF- 1/2/2014
		AND WO_revenue_status IN ('LOST')
		AND new_customer NOT IN ('NEW')
		AND reason_code COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT * FROM MIS_Reports.dbo.uv_NAV_CON_Variance)
	GROUP BY service_sort
			, service_type
			, service_year
			, service_period

-- BACKLOG Revenue Existing Business
	UNION ALL
	SELECT	1 as matrix_sort
			, 1 as revenue_sort
			, 'PLAN' AS revenue_status
			, 10 as plan_sort
			, 'Backlog' AS plan_value
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(- RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE WO_revenue_status IN ('OPEN')
	GROUP BY service_sort
			, service_type
			, service_year
			, service_period

-- BACKLOG Revenue NEW Business
	UNION ALL
	SELECT	1 AS matrix_sort
			, 2 AS revenue_sort
			, 'NEW' AS revenue_status
			, 10 AS plan_sort
			, 'Backlog' AS plan_value
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(- RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE WO_revenue_status IN ('OPEN')
		AND new_customer = 'NEW'
	GROUP BY service_sort
			, service_type
			, service_year
			, service_period

--select  * from #TBL_BASE WHERE  service_year = 2014 and service_period = 11 and revenue_sort = 1

--  Append any entries where Actual was NULL
INSERT INTO #TBL_BASE
	SELECT	P.matrix_sort		
 			, P.revenue_sort	
 			, P.revenue_status
 			, 2 AS plan_sort		
 			, 'Actual' AS plan_value	
 			, P.service_sort	
 			, P.service_type	
 			, P.service_year	
 			, P.service_period
			, 0 AS RPR_revenue
	 FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_BASE B ON B.matrix_sort		= P.matrix_sort
									AND B.revenue_sort		= P.revenue_sort
									AND B.service_sort		= P.service_sort
									AND B.service_year		= P.service_year
									AND B.service_period	= P.service_period
									AND B.plan_sort			= 2
	WHERE B.RPR_revenue IS NULL

INSERT INTO #TBL_BASE
	SELECT	P.matrix_sort		
 			, P.revenue_sort	
 			, P.revenue_status
 			, 10 AS plan_sort		
 			, 'Backlog' AS plan_value	
 			, P.service_sort	
 			, P.service_type	
 			, P.service_year	
 			, P.service_period
			, 0 AS RPR_revenue
	 FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_BASE B ON B.matrix_sort		= P.matrix_sort
									AND B.revenue_sort		= P.revenue_sort
									AND B.service_sort		= P.service_sort
									AND B.service_year		= P.service_year
									AND B.service_period	= P.service_period
									AND B.plan_sort			= 10
	WHERE B.RPR_revenue IS NULL

--SELECT * FROM #TBL_BASE

INSERT INTO #TBL_VARIANCE
	SELECT	P.matrix_sort
			, P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'Variance' AS plan_value
			, P.service_sort
			, P.service_type
			, P.service_year
			, P.service_period
			, CASE WHEN P.revenue_sort = 3 THEN P.RPR_revenue - COALESCE(B.RPR_revenue, 0) ELSE COALESCE(B.RPR_revenue, 0) - P.RPR_revenue END AS RPR_revenue
	FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_BASE B ON B.matrix_sort		= P.matrix_sort
									AND B.revenue_sort		= P.revenue_sort
									AND B.service_sort		= P.service_sort
									AND B.service_year		= P.service_year
									AND B.service_period	= P.service_period
									and B.plan_sort			= 2

 --SELECT * FROM #TBL_VARIANCE where service_year = 2014 and service_period = 11 and revenue_sort = 1 order by service_sort

-------------------------------------------------------------------------------------------------------------------
-- Insert Revenue information for the Date Range criteria selected
-------------------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_FINAL
	SELECT *
	FROM
	(
		SELECT * FROM #TBL_BASE

		UNION ALL
		SELECT * FROM #TBL_PLAN
		
		UNION ALL
		SELECT * FROM #TBL_VARIANCE
		
		UNION ALL
		SELECT * FROM #TBL_BACKLOG
	) T

--SELECT * FROM #TBL_FINAL
---------------------------------------------------------------------------------------------------------------
-- Create Running Total Information
-- All Variances Running Totals
;WITH CTE AS
(
	SELECT	2 AS  matrix_sort
			, revenue_sort	
  			, revenue_status
  			, plan_sort		
  			, plan_value	
  			, service_sort	
  			, service_type
			, service_year	
  			, service_period
			, RPR_revenue
			, CONVERT(DEC(38, 2), RPR_revenue) AS RunningTotal
    FROM #TBL_FINAL
    WHERE service_period = 1
		AND plan_sort = 9 -- Variances

	UNION ALL
	SELECT	2 AS matrix_sort
			, T.revenue_sort	
  			, T.revenue_status
  			, T.plan_sort		
  			, T.plan_value	
  			, T.service_sort	
  			, T.service_type
			, T.service_year
  			, T.service_period
			, T.RPR_revenue
			, CTE.RunningTotal + CONVERT(DEC(38, 2), T.RPR_revenue) AS RunningTotal
	FROM CTE 
		INNER JOIN #TBL_FINAL T ON T.revenue_sort = CTE.revenue_sort
								AND T.plan_sort = CTE.plan_sort
								AND T.service_sort = CTE.service_sort
								AND T.service_year = CTE.service_year
								AND T.service_period = CTE.service_period + 1
)

INSERT INTO #TBL_FINAL
	SELECT	matrix_sort
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year
			, service_period
			, SUM(RunningTotal) AS RPR_revenue
	FROM CTE
	GROUP BY matrix_sort
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year
			, service_period

-- Audio Backlog Running Totals
;WITH CTE AS
(
	SELECT	2 AS  matrix_sort
			, revenue_sort	
  			, revenue_status
  			, plan_sort		
  			, plan_value	
  			, service_sort	
  			, service_type
			, service_year
  			, service_period
			, RPR_revenue
			, CONVERT(DEC(38, 2), RPR_revenue) AS RunningTotal
    FROM #TBL_FINAL
    WHERE service_period = 1 --@PARM_STARTAUDIO
		AND service_sort = 100
		AND plan_sort = 10

	UNION ALL
	SELECT	2 AS matrix_sort
			, T.revenue_sort	
  			, T.revenue_status
  			, T.plan_sort		
  			, T.plan_value	
  			, T.service_sort	
  			, T.service_type
			, T.service_year
  			, T.service_period
			, T.RPR_revenue
			, CTE.RunningTotal + CONVERT(DEC(38, 2), T.RPR_revenue) AS RunningTotal
	FROM CTE 
		INNER JOIN #TBL_FINAL T ON T.revenue_sort = CTE.revenue_sort
								AND T.plan_sort = CTE.plan_sort
								AND T.service_sort = CTE.service_sort
								AND T.service_year = CTE.service_year
								AND T.service_period = CTE.service_period + 1
)

INSERT INTO #TBL_FINAL
	SELECT	matrix_sort
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year
			, service_period
			, SUM(RunningTotal) AS RPR_revenue
	FROM CTE
	GROUP BY matrix_sort
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year
			, service_period

-- MMP Backlog Running Totals
;WITH CTE AS
(
	SELECT	2 AS  matrix_sort
			, revenue_sort	
  			, revenue_status
  			, plan_sort		
  			, plan_value	
  			, service_sort	
  			, service_type
			, service_year
  			, service_period
			, RPR_revenue
			, convert(dec(38, 2), RPR_revenue) AS RunningTotal
    FROM #TBL_FINAL
    WHERE service_period = 1 --@PARM_STARTMMP
		AND service_sort = 200
		AND plan_sort = 10

	UNION ALL
	SELECT	2 AS matrix_sort
			, T.revenue_sort	
  			, T.revenue_status
  			, T.plan_sort		
  			, T.plan_value	
  			, T.service_sort	
  			, T.service_type
			, T.service_year	
  			, T.service_period
			, T.RPR_revenue
			, CTE.RunningTotal + CONVERT(DEC(38, 2), T.RPR_revenue) AS RunningTotal
	FROM CTE 
		INNER JOIN #TBL_FINAL T ON T.revenue_sort = CTE.revenue_sort
								AND T.plan_sort = CTE.plan_sort
								AND T.service_sort = CTE.service_sort
								AND T.service_year = CTE.service_year
								AND T.service_period = CTE.service_period + 1
)
INSERT INTO #TBL_FINAL
	SELECT	matrix_sort
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year
			, service_period
			, SUM(RunningTotal) AS RPR_revenue
	FROM CTE
	GROUP BY matrix_sort
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort
			, service_year
			, service_type	
			, service_period

-- Insert Variance Budget vs. Plan/New - Backlog as NET values
INSERT INTO #TBL_FINAL
	SELECT	A.matrix_sort		
			, A.revenue_sort	
			, A.revenue_status
			, 11 AS plan_sort		
			, 'Net' AS plan_value	
			, A.service_sort	
			, A.service_type
			, A.service_year	
			, A.service_period
			, COALESCE(B.RPR_revenue, 0) + A.RPR_revenue AS RPR_revenue
	FROM #TBL_FINAL A
		INNER JOIN #TBL_FINAL B ON B.matrix_sort = A.matrix_sort
								AND B.revenue_sort = A.revenue_sort
								AND B.service_sort = A.service_sort
								AND B.service_year = A.service_year
								AND B.service_period = A.service_period
								AND B.plan_sort = 10
	WHERE A.matrix_sort = 2
		AND A.plan_sort = 9

INSERT INTO #TBL_FINAL
	SELECT	A.matrix_sort		
			, 4 AS revenue_sort	
			, 'NEW' + CHAR(10)+ 'Vs.' + CHAR(10) + 'LOST' AS revenue_status
			, A.plan_sort		
			, A.plan_value	
			, A.service_sort	
			, A.service_type
			, A.service_year	
			, A.service_period
			, COALESCE(B.RPR_revenue, 0) + A.RPR_revenue AS RPR_revenue
	FROM #TBL_FINAL A
		INNER JOIN #TBL_FINAL B ON B.matrix_sort = A.matrix_sort
								AND B.service_sort = A.service_sort
								AND B.service_year = A.service_year
								AND B.service_period = A.service_period
								AND B.revenue_sort = 3
	WHERE A.matrix_sort = 2
		AND A.revenue_sort = 2
		AND A.plan_sort = 9

UPDATE A
SET A.RPR_revenue = B.RPR_revenue
FROM #TBL_FINAL A
	INNER JOIN #TBL_FINAL B ON  B.revenue_sort		= A.revenue_sort	
							AND B.plan_sort			= A.plan_sort		
							AND B.service_sort		= A.service_sort	
							AND B.service_year		= A.service_year	
							AND B.service_period	= A.service_period
							AND B.matrix_sort		= 2
WHERE A.matrix_sort = 1
	AND A.plan_sort = 10
	AND A.service_year = @PARM_STARTYEAR
	AND A.service_period = @PARM_STARTPERIOD

IF @PARM_FLAG = 0
BEGIN
	SELECT	matrix_sort		
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year	
			, service_period
			, RPR_revenue
	FROM #TBL_FINAL
	WHERE service_period BETWEEN @PARM_STARTPERIOD AND @PARM_STOPPERIOD

	-- Shortage through Period 12
	UNION ALL
	SELECT	3 AS matrix_sort		
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year	
			, service_period
			, RPR_revenue
	FROM #TBL_FINAL
	WHERE matrix_sort = 2
		AND revenue_sort = 1
		AND service_period = 12
	ORDER BY matrix_sort
			, revenue_sort	
			, plan_sort		
			, service_sort
			, service_year
			, service_period
END
ELSE
IF @PARM_FLAG = 1
BEGIN
	SELECT	matrix_sort		
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year	
			, service_period
			, RPR_revenue
	FROM #TBL_FINAL
	WHERE (service_year = @PARM_STARTYEAR AND service_period >= @PARM_STARTPERIOD)
		OR (service_year = @PARM_STOPYEAR AND service_period <= @PARM_STOPPERIOD)

	-- Shortage through Period 12
	UNION ALL
	SELECT	3 AS matrix_sort		
			, revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type
			, service_year	
			, service_period
			, RPR_revenue
	FROM #TBL_FINAL
	WHERE matrix_sort = 2
		AND revenue_sort = 1
		AND service_period = 12
	ORDER BY matrix_sort
			, revenue_sort	
			, plan_sort		
			, service_sort
			, service_year
			, service_period
END
*/
/*
------------------------------------------------------------------------------------------------------------------------
-- MIS_TechExceptions
------------------------------------------------------------------------------------------------------------------------
SELECT	CASE	WHEN ORDINAL = 50	THEN 'MultiTech'
				WHEN ORDINAL = 70	THEN 'OHS Vacant'
				WHEN ORDINAL = 80	THEN 'Revenue Push'
				WHEN ORDINAL = 100	THEN 'Tech Specialty' END AS COL_HEADING
		, ORDINAL
		, service_period
		, SUM(WO_DURATION) AS WO_DURATION
FROM
(
	SELECT	DISTINCT RM.OWNER								AS AE
			, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
			, WOH.No_										AS WO_No
			, SCH.No_										AS EMPLOYEE_ID
			, CASE WHEN OS.abbreviation = '' THEN 'No Reason' ELSE OS.abbreviation END AS COL_HEADING
			, CASE WHEN OS.option_index = '' THEN 599 ELSE OS.option_index END AS ORDINAL
			, COALESCE(D.WO_DURATION, 0)					AS WO_DURATION
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Option_Settings] OS ON OS.setting = WOH.tech_assign_reason_code
														AND type = 'TECHREASON'
		INNER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = WOH.region_no
		INNER JOIN dbo.[Examinetics$Resource Schedule Entry] SCH ON SCH.[Work Order No_] = WOH.No_
		LEFT OUTER JOIN 
			(
				SELECT	DISTINCT RR.region_no AS REG_NUM
						, RM.type AS TYPE
						, target AS EMPLOYEE_ID
				FROM dbo.Examinetics$region_rule RR
					INNER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = RR.region_no
					INNER JOIN dbo.[Examinetics$Resource] RES ON RES.No_ = RR.target
				WHERE RR.type = 'PERSON'
					AND RM.type IN ('HUB_HOME', 'HUB_AWAY')
					AND (DATE_STOP >= @PARM_STOP OR DATE_STOP = '1/1/1753')
			) V ON V.REG_NUM = WOH.region_no
				AND V.EMPLOYEE_ID = SCH.No_
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT WOH.No_ AS WO_No
						, WOH.region_no AS WO_REG_NUM
						, SCH.No_ AS WO_EMPLOYEE_ID
						, WOH.tech_assign_reason_code AS REASON_CODE
						, WOH.tech_assign_override AS OVER_RIDE
						, DATEDIFF(d, [Service Start Date], [Service End Date]) + 1 AS WO_DURATION
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.[Examinetics$region_mgmt] RM ON RM.region_no = WOH.region_no
					INNER JOIN dbo.[Examinetics$Resource Schedule Entry] SCH ON SCH.[Work Order No_] = WOH.No_
				WHERE SCH.No_ <> ''
					AND RM.type IN ('HUB_HOME', 'HUB_AWAY')
					AND SCH.TYPE = 1
					AND WOH.tech_assign_override = 1
			) D ON D.WO_No = WOH.No_
				AND D.WO_REG_NUM = WOH.region_no
				AND D.WO_EMPLOYEE_ID = SCH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND SCH.No_ <> ''
		AND SCH.TYPE = '1'
		AND WOH.tech_assign_override = 1
		AND V.EMPLOYEE_ID IS NULL
) T
WHERE ORDINAL IN (50, 70, 80, 100)
GROUP BY COL_HEADING
		, ORDINAL
		, service_period
*/

------------------------------------------------------------------------------------------------------------------------
-- MIS_PROD Summary
------------------------------------------------------------------------------------------------------------------------
IF OBJECT_ID('tempdb..#TBL_BUDGET') IS NOT NULL
    DROP TABLE #TBL_BUDGET
CREATE TABLE #TBL_BUDGET
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
    DROP TABLE #TBL_PLAN
CREATE TABLE #TBL_PLAN
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_ACTUAL') IS NOT NULL
    DROP TABLE #TBL_ACTUAL
CREATE TABLE #TBL_ACTUAL
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_VARIANCE') IS NOT NULL
    DROP TABLE #TBL_VARIANCE
CREATE TABLE #TBL_VARIANCE
(
	matrix_sort			INT
	, revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

DECLARE @PARM_FLAG	INT

SET @PARM_FLAG = CASE WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP) THEN 0
					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) <> MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP) THEN 1 END

DECLARE	@PARM_STARTPERIOD		INT
DECLARE	@PARM_STOPPERIOD		INT
DECLARE	@PARM_STARTYEAR			INT
DECLARE	@PARM_STOPYEAR			INT
DECLARE @PARM_plan1				VARCHAR(20)
DECLARE @PARM_plan2				VARCHAR(20)

SET @PARM_STARTPERIOD	= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START)
SET @PARM_STARTYEAR		= MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START)
SET @PARM_STOPPERIOD	= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)
SET @PARM_STOPYEAR		= MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP)

IF @PARM_FLAG = 1 -- Used if crossing years for the report
BEGIN
	SET @PARM_plan1			=	(	SELECT	TOP 1 B.plan_type
									FROM dbo.Examinetics$EXM_Budget_NEW B 
										INNER JOIN  MIS_Reports.dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
									WHERE B.entry_type = 'PLAN' 
										AND CONVERT(INT, RIGHT(period_name, 4)) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START)
										AND period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START)
									ORDER BY B.plan_type DESC
								)
	SET @PARM_plan2			=	(	SELECT	TOP 1 B.plan_type
									FROM dbo.Examinetics$EXM_Budget_NEW B 
										INNER JOIN  MIS_Reports.dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
									WHERE B.entry_type = 'PLAN' 
										AND CONVERT(INT, RIGHT(period_name, 4)) = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP)
										AND period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)
									ORDER BY B.plan_type DESC
								)
END
ELSE
BEGIN
	SET @PARM_plan1 = @PARM_plan
	SET @PARM_plan2 = NULL
END
/*
-- AUDIO OHS Budget Information
INSERT INTO #TBL_BUDGET
	SELECT	1 AS matrix_sort
			, 1 as revenue_sort
			, 'OHS' AS revenue_status
			, 1 AS plan_sort
			, 'Budget' AS plan_value
			, 100 AS service_sort
			, 'AUDIO' AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
			, rev_audio AS RPR_revenue
			, budg_audio_HA + budg_audio_HH + budg_audio_Routed + budg_audio_Rail AS WOL_Days
			, CASE WHEN budg_audio_HA + budg_audio_HH + budg_audio_Routed + budg_audio_Rail = 0 THEN 0 
				ELSE rev_audio / (budg_audio_HA + budg_audio_HH + budg_audio_Routed + budg_audio_Rail) END AS COST_WOL_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		--AND entry_type = 'PLAN'

	-- AUDIO Business Mix - Hub Days
	UNION ALL
	SELECT	2 AS matrix_sort
			, 1 as revenue_sort
			, 'Hub' AS revenue_status
			, 1 AS plan_sort
			, 'Budget' AS plan_value
			, 100 AS service_sort
			, 'AUDIO' AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
			, 0 AS RPR_revenue
			, budg_audio_HA + budg_audio_HH AS WOL_Days
			, 0 AS COST_WOL_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		AND entry_type = 'PLAN'

	-- AUDIO Business Mix - Away Days
	UNION ALL
	SELECT	2 AS matrix_sort
			, 2 as revenue_sort
			, 'Away' AS revenue_status
			, 1 AS plan_sort
			, 'Budget' AS plan_value
			, 100 AS service_sort
			, 'AUDIO' AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
			, 0 AS RPR_revenue
			, budg_audio_Routed + budg_audio_Rail AS WOL_Days
			, 0 AS COST_WOL_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		AND entry_type = 'PLAN'

-- AUDIO Unit Budget Information
	UNION ALL
	SELECT	1 AS matrix_sort
			, 2 as revenue_sort
			, 'UNIT' as revenue_status
			, 1 AS plan_sort
			, 'Budget' AS plan_value
			, 100 AS service_sort
			, 'AUDIO' AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
			, rev_audio AS RPR_revenue
			, ops_audiounitdays AS WOL_Days
			, CASE WHEN COALESCE(ops_audiounitdays, 0) = 0 THEN 0
				ELSE rev_audio / ops_audiounitdays END AS COST_WOL_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		AND entry_type = 'PLAN'

	-- MMP UNIT Budget Information
	UNION ALL
	SELECT	1 AS matrix_sort
			, 2 as revenue_sort
			, 'UNIT' AS revenue_status
			, 1 AS plan_sort
			, 'Budget' AS plan_value
			, 200 AS service_sort
			, 'MMP' AS service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
			, rev_mmp AS RPR_revenue
			, ops_mmpunitdays AS WOL_Days
			, CASE WHEN COALESCE(ops_mmpunitdays, 0) = 0 THEN 0
				ELSE rev_mmp / ops_mmpunitdays END AS COST_WOL_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type IN (@PARM_plan1, @PARM_plan2)
		AND entry_type = 'PLAN'

--SELECT * FROM #TBL_BUDGET ORDER BY matrix_sort, revenue_sort, service_sort, service_period


-- OHS Plan Information
INSERT INTO #TBL_PLAN
	SELECT	1					AS matrix_sort
			, 1					AS revenue_sort
			, 'OHS'				AS revenue_status
			, 2					AS plan_sort
			, 'Plan'			AS plan_value
			, 100				AS service_sort
			, 'AUDIO'			AS service_type
			, B.service_year	AS service_year
			, B.service_period	AS service_period 
			, B.RPR_revenue		AS RPR_revenue
			, COALESCE(SUM(P.HS_Home + P.HS_Away + P.Routed + P.Rail), 0) AS WOL_Days
			, CASE WHEN COALESCE(SUM(P.HS_Home + P.HS_Away + P.Routed + P.Rail), 0) = 0 THEN 0
				ELSE B.RPR_revenue / SUM(P.HS_Home + P.HS_Away + P.Routed + P.Rail) END AS COST_WOL_Days
	FROM 
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
				, rev_audio AS RPR_revenue
		FROM dbo.Examinetics$EXM_Budget_NEW B
		WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
			AND plan_type IN (@PARM_plan1, @PARM_plan2)
			AND entry_type = 'PLAN'
	) B 
		LEFT OUTER JOIN dbo.Examinetics$OHS_Deployment_Goals P ON P.Period = B.service_period
																		AND P.[Year] = B.service_year
	GROUP BY B.service_year
			, B.service_period
			, B.RPR_revenue	

-- SELECT * FROM #TBL_PLAN
*/
-- OHS Actual Information
--INSERT INTO #TBL_ACTUAL
	SELECT	1 AS matrix_sort
			, 1 as revenue_sort
			, 'OHS' AS revenue_status
			, 3 AS plan_sort
			, 'Actual' AS plan_value
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(RPR_revenue) AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, CASE WHEN SUM(WOL_days) = 0 THEN 0 ELSE SUM(RPR_revenue) / SUM(WOL_days) END AS COST_WOL_Days
	FROM
	(
		SELECT	WOH.service_type	AS service_type
				, 100				AS service_sort
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS service_period
				, S.Service_Date									AS Service_Date
				, S.WO_Status										AS WO_revenue_status
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'OHS')		AS WOL_days
				--, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)		AS WOL_days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND WOH.service_type IN ('AUDIO')
	) T
	GROUP BY service_type
			, service_sort
			, service_year
			, service_period

-- Unit Actual Information
	--UNION ALL
	SELECT	1 AS matrix_sort
			, 2 as revenue_sort
			, 'UNIT' AS revenue_status
			, 3 AS plan_sort
			, 'Actual' AS plan_value
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(RPR_revenue) AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, CASE WHEN SUM(WOL_days) = 0 THEN 0 ELSE SUM(RPR_revenue) / SUM(WOL_days) END AS COST_WOL_Days
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, WOH.service_type 
				, CASE WHEN service_type = 'AUDIO' THEN 100
					WHEN service_type = 'MMP' THEN 200 END			AS service_sort
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS service_period
				, S.Service_Date									AS Service_Date
				, S.WO_Status										AS WO_revenue_status
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT')		AS WOL_days
				--, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)	AS OLD_WOL_days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND WOH.service_type IN ('AUDIO', 'MMP')
	) T
	GROUP BY service_type
			, service_sort
			, service_year
			, service_period

/*
	-- Business Mix - Hub Days and Away Days
	UNION ALL
	SELECT	2 AS matrix_sort
			, CASE	WHEN report_segment IN ('HUB_HOME', 'HUB_AWAY') THEN 1
					WHEN report_segment IN ('ROUTED', 'SPECIAL') THEN 2 END AS revenue_sort
			, CASE	WHEN report_segment IN ('HUB_HOME', 'HUB_AWAY') THEN 'Hub' 
					WHEN report_segment IN ('ROUTED', 'SPECIAL') THEN 'Away' END AS revenue_status
			, 3 AS plan_sort
			, 'Actual' AS plan_value
			, service_sort
			, service_type
			, service_year
			, service_period
			, 0 AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, 0 AS COST_WOL_Days
	FROM
	(
		SELECT	DISTINCT RR.Type												AS report_segment
				, WOH.service_type									AS service_type
				, 100												AS service_sort
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS service_period
				, S.Service_Date									AS Service_Date
				, S.WO_Status										AS WO_revenue_status
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS WOL_days
				, WOH.No_
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN	dbo.Examinetics$region_mgmt RR ON RR.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND WOH.service_type IN ('AUDIO')
	) T
	GROUP BY service_type
			, service_sort
			, service_year
			, service_period
			, CASE	WHEN report_segment IN ('HUB_HOME', 'HUB_AWAY') THEN 1
					WHEN report_segment IN ('ROUTED', 'SPECIAL') THEN 2 END
			, CASE	WHEN report_segment IN ('HUB_HOME', 'HUB_AWAY') THEN 'Hub' 
					WHEN report_segment IN ('ROUTED', 'SPECIAL') THEN 'Away' END

-- Insert any missing periods into the #TBL_ACTUAL table
INSERT INTO #TBL_ACTUAL
	SELECT	B.matrix_sort		
			, B.revenue_sort	
			, B.revenue_status
			, 3 AS plan_sort		
			, 'Actual' AS plan_value	
			, B.service_sort	
			, B.service_type	
			, B.service_year	
			, B.service_period
			, 0 AS RPR_revenue	
			, 0 AS WOL_Days		
			, 0 AS COST_WOL_Days
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_ACTUAL A ON A.matrix_sort = B.matrix_sort
									AND A.revenue_sort = B.revenue_sort
									AND A.service_sort = B.service_sort
									AND A.service_year = B.service_year
									AND A.service_period = B.service_period
	WHERE A.RPR_revenue IS NULL

 --SELECT * FROM #TBL_ACTUAL --WHERE MATRIX_SORT = 1 AND service_period = 1

-- Append Variance information for OHS Days Bud vs. Act
INSERT INTO #TBL_VARIANCE
	SELECT	B.matrix_sort
			, B.revenue_sort
			, B.revenue_status
			, 4 AS plan_sort
			, 'Bud vs. Act' AS plan_value
			, B.service_sort
			, B.service_type
			, B.service_year
			, B.service_period
			, A.RPR_revenue - B.RPR_revenue AS RPR_revenue
			, COALESCE(A.WOL_days, 0) - B.WOL_days AS WOL_days
			, A.COST_WOL_Days - B.COST_WOL_Days AS COST_WOL_Days
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_ACTUAL A ON A.matrix_sort = B.matrix_sort
									AND A.revenue_sort = B.revenue_sort
									AND A.service_sort = B.service_sort
									AND A.service_year = B.service_year
									AND A.service_period = B.service_period
	WHERE B.matrix_sort = 1
		AND B.revenue_sort = 1

	-- Append Variance information for OHS Days Plan vs. Act
	UNION ALL
	SELECT	P.matrix_sort
			, P.revenue_sort
			, P.revenue_status
			, 5 AS plan_sort
			, 'Plan vs. Act' AS plan_value
			, P.service_sort
			, P.service_type
			, P.service_year
			, P.service_period
			, A.RPR_revenue - P.RPR_revenue AS RPR_revenue
			, COALESCE(A.WOL_days, 0) - P.WOL_days AS WOL_days
			, A.COST_WOL_Days - P.COST_WOL_Days AS COST_WOL_Days
	FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_ACTUAL A ON A.matrix_sort = P.matrix_sort
									AND A.revenue_sort = P.revenue_sort
									AND A.service_sort = P.service_sort
									AND A.service_year = P.service_year
									AND A.service_period = P.service_period
	WHERE P.matrix_sort = 1
		AND P.revenue_sort = 1

	-- Append Variance information for UNIT
	UNION ALL
	SELECT	B.matrix_sort
			, B.revenue_sort
			, B.revenue_status
			, 4 AS plan_sort
			, 'Variance' AS plan_value
			, B.service_sort
			, B.service_type
			, B.service_year
			, B.service_period
			, A.RPR_revenue - B.RPR_revenue AS RPR_revenue
			, COALESCE(A.WOL_days, 0) - B.WOL_days AS WOL_days
			, A.COST_WOL_Days - B.COST_WOL_Days AS COST_WOL_Days
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_ACTUAL A ON A.matrix_sort = B.matrix_sort
									AND A.revenue_sort = B.revenue_sort
									AND A.service_sort = B.service_sort
									AND A.service_year = B.service_year
									AND A.service_period = B.service_period
	WHERE B.matrix_sort = 1
		AND B.revenue_sort = 2

	-- Append OHS/Tech Ratio information for Budget
	UNION ALL
	SELECT	B.matrix_sort
			, 3 as revenue_sort
			, 'Ratio' AS revenue_status
			, B.plan_sort
			, B.plan_value
			, B.service_sort
			, B.service_type
			, B.service_year
			, B.service_period
			, 0 AS RPR_revenue
			, CASE WHEN COALESCE(B.WOL_days, 0) = 0 THEN 0 ELSE  B.WOL_days / B1.WOL_days END AS WOL_days
			, 0 AS COST_WOL_Days
	FROM #TBL_BUDGET B
		INNER JOIN #TBL_BUDGET B1 ON B1.matrix_sort = B.matrix_sort
								AND B1.plan_sort = B.plan_sort
								AND B1.service_sort = B.service_sort
								AND B1.service_year = B.service_year
								AND B1.service_period = B.service_period
								AND B1.revenue_sort = 2
	WHERE B.matrix_sort = 1
		AND B.revenue_sort = 1

	-- Append OHS/Tech Ratio information for Actual
	UNION ALL
	SELECT	B.matrix_sort
			, 3 as revenue_sort
			, 'Ratio' AS revenue_status
			, B.plan_sort
			, B.plan_value
			, B.service_sort
			, B.service_type
			, B.service_year
			, B.service_period
			, 0 AS RPR_revenue
			, CASE WHEN COALESCE(B.WOL_days, 0) = 0 THEN 0 ELSE  B.WOL_days / B1.WOL_days END AS WOL_days
			, 0 AS COST_WOL_Days
	FROM #TBL_ACTUAL B
		INNER JOIN #TBL_ACTUAL B1 ON B1.matrix_sort = B.matrix_sort
								AND B1.plan_sort = B.plan_sort
								AND B1.service_sort = B.service_sort
								AND B1.service_year = B.service_year
								AND B1.service_period = B.service_period
								AND B1.revenue_sort = 2
	WHERE B.matrix_sort = 1
		AND B.revenue_sort = 1

	-- Business Mix - Hub Days and Away Days Variance
	UNION ALL
	SELECT	B.matrix_sort
			, B.revenue_sort
			, B.revenue_status
			, 4 AS plan_sort
			, 'Bud vs. Act' AS plan_value
			, B.service_sort
			, B.service_type
			, B.service_year
			, B.service_period
			, A.RPR_revenue - B.RPR_revenue AS RPR_revenue
			, COALESCE(A.WOL_days, 0) - B.WOL_days AS WOL_days
			, A.COST_WOL_Days - B.COST_WOL_Days AS COST_WOL_Days
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_ACTUAL A ON A.matrix_sort = B.matrix_sort
									AND A.revenue_sort = B.revenue_sort
									AND A.service_sort = B.service_sort
									AND A.service_year = B.service_year
									AND A.service_period = B.service_period
	WHERE B.matrix_sort = 2

--select * from #TBL_VARIANCE

SELECT *
FROM
(
	SELECT * FROM #TBL_BUDGET
	UNION ALL
	SELECT * FROM #TBL_PLAN
	UNION ALL
	SELECT * FROM #TBL_ACTUAL
	UNION ALL
	SELECT * FROM #TBL_VARIANCE
) T
WHERE revenue_sort IS NOT NULL
AND revenue_status = 'UNIT'
AND service_type = 'AUDIO'
ORDER BY matrix_sort
		, revenue_sort
		, service_year
		, service_period
		, plan_sort
		, service_sort

*/


/*
------------------------------------------------------------------------------------------------------------------------
-- MIS_Per_Diem
------------------------------------------------------------------------------------------------------------------------
DECLARE @PARM_FLAG			INT
DECLARE @PARM_LODGE_COST	INT
DECLARE @PARM_FLIGHT_COST	INT
DECLARE @PARM_RENTAL_COST	INT

SET @PARM_LODGE_COST = 68	-- Per Pam - 4/11/2014
SET @PARM_FLIGHT_COST = 250	-- Per Melinda - 4/15/2014 for now until the Travel Cost report is looked into more
SET @PARM_RENTAL_COST = 60	-- Per Pam - 4/11/2014

DECLARE @TBL_PERDIEM TABLE
(
	matrix_sort			INT
	, plan_sort			INT	
	, plan_value		VARCHAR(20)
	, PER_DIEM_SORT		INT
	, PER_DIEM_ITEM		VARCHAR(20)
	, service_year		INT
	, service_period	INT
	, PER_DIEM_VALUE	DEC(10,2)
)

DECLARE @TBL_COST TABLE
(
	service_year		INT
	, service_period	INT
	, plan_sort			INT
	, plan_value		VARCHAR(20)
	, Cost				DEC(10,2)
)

SET @PARM_FLAG = CASE WHEN dbo.uf_NAV_AccountingPeriodYear(@PARM_START) = dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP) THEN 0
					WHEN dbo.uf_NAV_AccountingPeriodYear(@PARM_START) <> dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP) THEN 1 END

DECLARE @PARM_plan1				VARCHAR(20)
DECLARE @PARM_plan2				VARCHAR(20)

IF @PARM_FLAG = 1 -- Used if crossing years for the report
BEGIN
	SET @PARM_plan1			=	(	SELECT	TOP 1 B.plan_type
									FROM dbo.Examinetics$EXM_Budget_NEW B 
										INNER JOIN  dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
									WHERE B.entry_type = 'PLAN' 
										AND CONVERT(INT, RIGHT(period_name, 4)) = dbo.uf_NAV_AccountingPeriodYear(@PARM_START)
										AND period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START)
									ORDER BY B.plan_type DESC
								)
	SET @PARM_plan2			=	(	SELECT	TOP 1 B.plan_type
									FROM dbo.Examinetics$EXM_Budget_NEW B 
										INNER JOIN  dbo.uv_NAV_AccountingPeriods P ON P.period_start = B.month_date
									WHERE B.entry_type = 'PLAN' 
										AND CONVERT(INT, RIGHT(period_name, 4)) = dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP)
										AND period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)
									ORDER BY B.plan_type DESC
								)
END
ELSE
BEGIN
	SET @PARM_plan1 = @PARM_plan
	SET @PARM_plan2 = NULL
END

INSERT INTO @TBL_PERDIEM
	-- Budget Information
	SELECT	matrix_sort		
			, plan_sort		
			, plan_value	
			, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 100
					WHEN PER_DIEM_ITEM = 'LODGING'			THEN 200
					WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 300
					WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 400 END AS PER_DIEM_SORT
			, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 'Per Diem'
					WHEN PER_DIEM_ITEM = 'LODGING'			THEN 'Lodging'
					WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 'Flight'
					WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 'Rental' END AS PER_DIEM_ITEM
			, service_year	
			, service_period
			, PER_DIEM_VALUE
	FROM
	(
		SELECT  1 AS matrix_sort
				, 1 AS plan_sort		
				, 'Budget' AS plan_value
				, dbo.uf_NAV_AccountingPeriodYear(month_date)	AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(month_date)		AS service_period
				, CONVERT(DEC(10,1), budg_audio_per_diems)		AS PER_DIEM_DAYS			
				, CONVERT(DEC(10,1), budg_audio_lodging)		AS LODGING			
				, CONVERT(DEC(10,1), budg_audio_flight_wchg)	AS FLIGHT			
				, CONVERT(DEC(10,1), budg_audio_car_rentals)	AS RENTAL_CAR
		FROM dbo.Examinetics$EXM_Budget_NEW B
		WHERE plan_type IN (@PARM_plan1, @PARM_plan2)
			AND entry_type = 'PLAN'
			AND month_date BETWEEN @PARM_START AND @PARM_STOP
	) T
		UNPIVOT
			(
				PER_DIEM_VALUE FOR PER_DIEM_ITEM IN ([PER_DIEM_DAYS], [LODGING], [FLIGHT], [RENTAL_CAR])
			) P
	---- Examinetics Planned Information
	--UNION ALL
	--SELECT	matrix_sort		
	--		, plan_sort		
	--		, plan_value	
	--		, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 100
	--				WHEN PER_DIEM_ITEM = 'LODGING'			THEN 200
	--				WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 300
	--				WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 400 END AS PER_DIEM_SORT
	--		, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 'Per Diem'
	--				WHEN PER_DIEM_ITEM = 'LODGING'			THEN 'Lodging'
	--				WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 'Flight'
	--				WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 'Rental' END AS PER_DIEM_ITEM
	--		, service_year	
	--		, service_period
	--		, PER_DIEM_VALUE
	--FROM
	--(
	--	SELECT  1 AS matrix_sort
	--			, 2 AS plan_sort			
	--			, 'XM Plan' AS plan_value
	--			, dbo.uf_NAV_AccountingPeriodYear(month_date)	AS service_year
	--			, dbo.uf_NAV_AccountingPeriodNo(month_date)		AS service_period
	--			, CONVERT(DEC(10,1), plan_audio_per_diems)		AS PER_DIEM_DAYS			
	--			, CONVERT(DEC(10,1), plan_audio_lodging)		AS LODGING			
	--			, CONVERT(DEC(10,1), plan_audio_flights)		AS FLIGHT			
	--			, CONVERT(DEC(10,1), plan_audio_car_rentals)	AS RENTAL_CAR
	--	FROM dbo.Examinetics$EXM_Budget_NEW B
	--	WHERE plan_type IN (@PARM_plan1, @PARM_plan2)
	--		AND entry_type = 'PLAN'
	--		AND month_date BETWEEN @PARM_START AND @PARM_STOP
	--) T
	--	UNPIVOT
	--		(
	--			PER_DIEM_VALUE FOR PER_DIEM_ITEM IN ([PER_DIEM_DAYS], [LODGING], [FLIGHT], [RENTAL_CAR])
	--		) P

	---- OHS Planning Information
	--UNION ALL
	--SELECT	matrix_sort		
	--		, plan_sort		
	--		, plan_value	
	--		, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 100
	--				WHEN PER_DIEM_ITEM = 'LODGING'			THEN 200
	--				WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 300
	--				WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 400 END AS PER_DIEM_SORT
	--		, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 'Per Diem'
	--				WHEN PER_DIEM_ITEM = 'LODGING'			THEN 'Lodging'
	--				WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 'Flight'
	--				WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 'Rental' END AS PER_DIEM_ITEM
	--		, service_year	
	--		, service_period
	--		, PER_DIEM_VALUE
	--FROM
	--(
	--	SELECT	1 AS matrix_sort
	--			, 3 AS plan_sort
	--			, 'AE Plan' + CHAR(10) + '30 Days Out' AS plan_value
	--			, dbo.uf_NAV_AccountingPeriodYear(P.date) AS service_year
	--			, dbo.uf_NAV_AccountingPeriodNo(P.date) AS service_period
	--			, CONVERT(DEC(10,1), (((SUM(P.breakfast) * 5) + (SUM(P.lunch) * 7) + (SUM(P.dinner) * 14))* 1.0) / 26) AS PER_DIEM_DAYS
	--			, CONVERT(DEC(10,1), SUM(P.lodging))	AS LODGING
	--			, CONVERT(DEC(10,1), T.PLAN_AIRFARE)	AS FLIGHT
	--			, CONVERT(DEC(10,1), T.PLAN_RENTAL_CAR)	AS RENTAL_CAR
	--	FROM dbo.[Examinetics$Per Diem] P
	--		LEFT OUTER JOIN
	--		(	--  TRAVEL information WITH FLIGHT
	--			SELECT	service_period
	--					, SUM(PLAN_AIRFARE) AS PLAN_AIRFARE
	--					, SUM(PLAN_RENTAL_CAR) AS PLAN_RENTAL_CAR
	--			FROM
	--			(
	--				SELECT	dbo.uf_NAV_AccountingPeriodNo(week) AS service_period
	--						, CASE WHEN needs_airfare > 0 AND (one_way > 0 OR round_trip > 0) THEN COALESCE(one_way, 0) + COALESCE(round_trip * 2, 0) ELSE 0 END AS PLAN_AIRFARE
	--						, needs_car	* rental_days AS PLAN_RENTAL_CAR
	--				FROM dbo.[Examinetics$travel]
	--				WHERE week BETWEEN @PARM_START AND @PARM_STOP 
	--			) A
	--			GROUP BY service_period
	--		) T ON T.service_period = dbo.uf_NAV_AccountingPeriodNo(P.date)
	--	WHERE P.date BETWEEN @PARM_START AND @PARM_STOP 
	--	GROUP BY dbo.uf_NAV_AccountingPeriodYear(P.date)
	--			, dbo.uf_NAV_AccountingPeriodNo(P.date)
	--			, T.PLAN_AIRFARE
	--			, T.PLAN_RENTAL_CAR
	--) T
	--	UNPIVOT
	--		(
	--			PER_DIEM_VALUE FOR PER_DIEM_ITEM IN ([PER_DIEM_DAYS], [LODGING], [FLIGHT], [RENTAL_CAR])
	--		) P

	-- Actual Information
	UNION ALL
	SELECT	matrix_sort		
			, plan_sort		
			, plan_value	
			, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 100
					WHEN PER_DIEM_ITEM = 'LODGING'			THEN 200
					WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 300
					WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 400 END AS PER_DIEM_SORT
			, CASE	WHEN PER_DIEM_ITEM = 'PER_DIEM_DAYS'	THEN 'Per Diem'
					WHEN PER_DIEM_ITEM = 'LODGING'			THEN 'Lodging'
					WHEN PER_DIEM_ITEM = 'FLIGHT'			THEN 'Flight'
					WHEN PER_DIEM_ITEM = 'RENTAL_CAR'		THEN 'Rental' END AS PER_DIEM_ITEM
			, service_year	
			, service_period
			, PER_DIEM_VALUE
	FROM
	(
		SELECT	1 AS matrix_sort
				, 4 AS plan_sort
				, 'Actual' AS plan_value
				, dbo.uf_NAV_AccountingPeriodYear(P.date) AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(P.date) AS service_period
				, CONVERT(DEC(10,1), (((SUM(P.breakfast_actual) * 5) + (SUM(P.lunch_actual) * 7) + (SUM(P.dinner_actual) * 14))* 1.0) / 26) AS PER_DIEM_DAYS
				, CONVERT(DEC(10,1), SUM(P.lodging_actual))	AS LODGING
				, CONVERT(DEC(10,1), T.ACT_AIRFARE)			AS FLIGHT
				, CONVERT(DEC(10,1), T.ACT_RENTAL_CAR)		AS RENTAL_CAR
		FROM dbo.[Examinetics$Per Diem] P
			LEFT OUTER JOIN
			(	--  TRAVEL information WITH FLIGHT
				SELECT	service_period
						, SUM(ACT_AIRFARE) AS ACT_AIRFARE
						, SUM(ACT_RENTAL_CAR) AS ACT_RENTAL_CAR
				FROM
				(
					SELECT	dbo.uf_NAV_AccountingPeriodNo(week) AS service_period
							, CASE WHEN one_way > 0 OR round_trip > 0 THEN COALESCE(one_way, 0) + COALESCE(round_trip * 2, 0) ELSE 0 END AS ACT_AIRFARE
							, rental_days AS ACT_RENTAL_CAR
					FROM dbo.[Examinetics$travel]
					WHERE week BETWEEN @PARM_START AND @PARM_STOP 
				) A
				GROUP BY service_period
			) T ON T.service_period = dbo.uf_NAV_AccountingPeriodNo(P.date)
		WHERE P.date BETWEEN @PARM_START AND @PARM_STOP 
		GROUP BY dbo.uf_NAV_AccountingPeriodYear(P.date)
				, dbo.uf_NAV_AccountingPeriodNo(P.date)
				, T.ACT_AIRFARE
				, T.ACT_RENTAL_CAR
	) T
		UNPIVOT
			(
				PER_DIEM_VALUE FOR PER_DIEM_ITEM IN ([PER_DIEM_DAYS], [LODGING], [FLIGHT], [RENTAL_CAR])
			) P

------------------------------------------------------------------------------------------
-- Travel Costs
------------------------------------------------------------------------------------------
/*
-- Using @PARM_LODGE_COST = 68 instead of follow query
INSERT INTO @TBL_COST
	SELECT	service_year
			, service_period
			, 1 as plan_sort
			, 'LODGING' as plan_value
			, CASE WHEN COALESCE(COUNT(WO_No), 0) = 0 THEN 0 ELSE SUM(ST_Per_Diem) / COUNT(WO_No) END AS Cost
	FROM
	(
		SELECT	dbo.uf_NAV_AccountingPeriodYear(COALESCE(CASE WHEN WOH.[Service End Date] <> '1753-01-01' THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(CASE WHEN WOH.[Service End Date] <> '1753-01-01' THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) AS service_period
				, COALESCE(CASE WHEN WOH.[Service End Date] <> '1753-01-01' THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS service_date
				, WOH.service_type
				, WOH.[Service State] AS ST
				, WOH.No_ AS WO_No
				, S.[Per_Diem] AS ST_Per_Diem
				, WOH.[Reason Code] AS reason_code
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
		FROM dbo.[Examinetics$Work Order Header] WOH
			LEFT OUTER JOIN dbo.[Examinetics$State_PerDiem] S ON S.[State] = WOH.[Service State]
	) T
	WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
		AND WO_revenue_status NOT IN ('CANCELLED', 'OPEN', 'LOST')
		AND NOT (WO_revenue_status = 'NEW' AND reason_code = 'BUDGET')
		AND service_type in ('AUDIO','MMP')
	GROUP BY service_year
			, service_period

*/
/*
	-- 4/15/2014 - Hold off using the code below until the Travel Costs are looked into more closely
	-- Flight Actuals
INSERT INTO @TBL_COST
	SELECT	service_year
			, service_period
			, 2			as plan_sort
			, 'FLIGHT'	as plan_value
			, SUM(Cost)	AS Cost
	FROM
	(
		SELECT	dbo.uf_NAV_AccountingPeriodYear(T.start_date)	AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(T.start_date)	AS service_period
				, T.Dept_Code									AS Dept_Code
				, T.start_date									AS service_date
				, T.type										AS Type
				, T.Cost										AS Cost
		FROM dbo.[Examinetics$travel_reservations] T
			LEFT OUTER JOIN dbo.[Examinetics$Option_Settings] OS1 ON OS1.type = 'TRIP_PURPOSE'
																		AND OS1.setting = T.Trip_Purpose
		WHERE OS1.alert_count = 0
			AND T.Exchange_Ticket_Amt = 0
			AND T.cancelled = 0

	-- Period Totals for Changes
		UNION ALL
		SELECT	dbo.uf_NAV_AccountingPeriodYear(T.start_date)	AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(T.start_date)	AS service_period
				, T.Dept_Code									AS Dept_Code
				, T.start_date									AS service_date
				, T.type										AS Type
				, T.Cost										AS Cost
		FROM dbo.[Examinetics$travel_reservations] T
			INNER JOIN dbo.[Examinetics$Option_Settings] OS1 ON OS1.type = 'TRIP_PURPOSE'
																	AND OS1.setting = T.Trip_Purpose
		WHERE OS1.alert_count = 1
			AND T.cancelled = 0

	-- Period Totals for Cancelled
		UNION ALL
		SELECT	dbo.uf_NAV_AccountingPeriodYear(T.start_date)	AS service_year
				, dbo.uf_NAV_AccountingPeriodNo(T.start_date)	AS service_period
				, T.Dept_Code									AS Dept_Code
				, T.start_date									AS service_date
				, T.type										AS Type
				, T.Cost										AS Cost
		FROM dbo.[Examinetics$travel_reservations] T
		WHERE T.cancelled = 1

	) A
	WHERE A.type = 'FLIGHT'
		AND A.service_date BETWEEN @PARM_START AND @PARM_STOP 
		AND A.Dept_Code IN ('AD')
	GROUP BY service_period			
			, service_year
*/
--SELECT * FROM @TBL_COST

INSERT INTO @TBL_PERDIEM
	-- Budget
	SELECT	2 AS matrix_sort
			, 1 AS plan_sort
			, P.plan_value
			, P.PER_DIEM_SORT
			, P.PER_DIEM_ITEM
			, P.service_year
			, P.service_period
			, CASE	WHEN P.PER_DIEM_SORT = 100 THEN P.PER_DIEM_VALUE * 26 
					WHEN P.PER_DIEM_SORT = 200 THEN P.PER_DIEM_VALUE * @PARM_LODGE_COST
					WHEN P.PER_DIEM_SORT = 300 THEN P.PER_DIEM_VALUE * B.Flight_Avg_Cost
					WHEN P.PER_DIEM_SORT = 400 THEN P.PER_DIEM_VALUE * @PARM_RENTAL_COST
					END AS PER_DIEM_VALUE
	FROM @TBL_PERDIEM P
		LEFT OUTER JOIN 
			(
				SELECT	dbo.uf_NAV_AccountingPeriodYear(month_date)	AS service_year
						, dbo.uf_NAV_AccountingPeriodNo(month_date)	AS service_period
						, budg_audio_avg_flight						AS Flight_Avg_Cost
				FROM dbo.Examinetics$EXM_Budget_NEW
				WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
					AND plan_type IN (@PARM_plan1, @PARM_plan2)
					AND entry_type = 'PLAN'
			) B ON B.service_year = P.service_year
				AND B.service_period = P.service_period
		LEFT OUTER JOIN @TBL_COST L ON L.service_year = P.service_year
							AND L.service_period = P.service_period
							AND L.plan_sort = 1
	WHERE P.plan_sort = 1

	-- Actual
	UNION ALL
	SELECT	2 AS matrix_sort
			, 4 AS plan_sort
			, P.plan_value
			, P.PER_DIEM_SORT
			, P.PER_DIEM_ITEM
			, P.service_year
			, P.service_period
			, CASE	WHEN P.PER_DIEM_SORT = 100 THEN P.PER_DIEM_VALUE * 26 
					WHEN P.PER_DIEM_SORT = 200 THEN P.PER_DIEM_VALUE * @PARM_LODGE_COST
					WHEN P.PER_DIEM_SORT = 300 THEN P.PER_DIEM_VALUE * @PARM_FLIGHT_COST
					--WHEN P.PER_DIEM_SORT = 300 THEN COALESCE(F.Cost, 0)
					WHEN P.PER_DIEM_SORT = 400 THEN P.PER_DIEM_VALUE * @PARM_RENTAL_COST 
					END AS PER_DIEM_VALUE
	FROM @TBL_PERDIEM P
		LEFT OUTER JOIN @TBL_COST F ON F.service_year = P.service_year
							AND F.service_period = P.service_period
							AND F.plan_sort = 2
	WHERE P.plan_sort = 4

--------------------------------------------------------------------------
-- Variances
INSERT INTO @TBL_PERDIEM
	-- Budget vs. Actual
	SELECT	A.matrix_sort		
			, 5 AS plan_sort		
			, 'Bud vs Act' AS plan_value
			, A.PER_DIEM_SORT
			, A.PER_DIEM_ITEM
			, A.service_year	
			, A.service_period
			, B.PER_DIEM_VALUE - A.PER_DIEM_VALUE AS PER_DIEM_VALUE
	FROM @TBL_PERDIEM A
		LEFT OUTER JOIN @TBL_PERDIEM B ON B.matrix_sort = A.matrix_sort
									AND B.service_year = A.service_year
									AND B.service_period = A.service_period
									AND B.PER_DIEM_SORT = A.PER_DIEM_SORT
									AND B.plan_sort = 4 -- Actual
	WHERE A.plan_sort = 1 -- Budget

	---- XM Plan vs. Actual
	--UNION ALL
	--SELECT	A.matrix_sort		
	--		, 6 AS plan_sort		
	--		, 'XM Pln vs Act' AS plan_value	
	--		, A.PER_DIEM_SORT
	--		, A.PER_DIEM_ITEM
	--		, A.service_year	
	--		, A.service_period
	--		, B.PER_DIEM_VALUE - A.PER_DIEM_VALUE AS PER_DIEM_VALUE
	--FROM @TBL_PERDIEM A
	--	LEFT OUTER JOIN @TBL_PERDIEM B ON B.matrix_sort = A.matrix_sort
	--								AND B.service_year = A.service_year
	--								AND B.service_period = A.service_period
	--								AND B.PER_DIEM_SORT = A.PER_DIEM_SORT
	--								AND B.plan_sort = 4 -- Actual
	--WHERE A.plan_sort = 2 -- XM Plan

	---- AE Plan vs. Actual
	--UNION ALL
	--SELECT	A.matrix_sort		
	--		, 7 AS plan_sort		
	--		, 'AE Pln vs Act' AS plan_value	
	--		, A.PER_DIEM_SORT
	--		, A.PER_DIEM_ITEM
	--		, A.service_year	
	--		, A.service_period
	--		, B.PER_DIEM_VALUE - A.PER_DIEM_VALUE AS PER_DIEM_VALUE
	--FROM @TBL_PERDIEM A
	--	LEFT OUTER JOIN @TBL_PERDIEM B ON B.matrix_sort = A.matrix_sort
	--								AND B.service_year = A.service_year
	--								AND B.service_period = A.service_period
	--								AND B.PER_DIEM_SORT = A.PER_DIEM_SORT
	--								AND B.plan_sort = 4 -- Actual
	--WHERE A.plan_sort = 3 -- AE Plan

-- Append the Ratio between Per Diem and Lodging
INSERT INTO @TBL_PERDIEM			
	SELECT	P.matrix_sort		
			, 6 AS plan_sort		
			, 'Ratio' AS plan_value	
			, P.plan_sort AS PER_DIEM_SORT	
			, P.plan_value AS PER_DIEM_ITEM	
			, P.service_year	
			, P.service_period
			, CASE WHEN L.PER_DIEM_VALUE = 0 THEN 0 ELSE P.PER_DIEM_VALUE / L.PER_DIEM_VALUE END AS PER_DIEM_VALUE
	FROM @TBL_PERDIEM P
		INNER JOIN @TBL_PERDIEM L ON L.matrix_sort = P.matrix_sort
									AND L.service_year = P.service_year
									AND L.service_period = P.service_period
									AND L.plan_sort = P.plan_sort
									AND L.PER_DIEM_SORT = 200
	WHERE P.matrix_sort = 1
		AND P.PER_DIEM_SORT = 100
		AND P.plan_sort IN (1, 4)

SELECT * 
FROM @TBL_PERDIEM
order by matrix_sort
		, plan_sort
		, PER_DIEM_SORT
		, service_year
		, service_period
*/
/*
------------------------------------------------------------------------------------------------------------------------
-- MIS_RespClr and WRE's
------------------------------------------------------------------------------------------------------------------------
DECLARE @TBL_EXAM TABLE
(
	service_year		INT
	, service_period	INT
	, Company_No		VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, WO_No				VARCHAR(20)
	, RPR_revenue		DEC(38,2)
)

DECLARE @TBL_QUEST TABLE
(
	CATEGORY_Sort		INT			-- 1 = Online, 2 = Scanned, 3 = Other, 4 = Unavailable
	, CATEGORY			VARCHAR(20)
	, Questionnaire_ID	VARCHAR(100)
	, WO_No				VARCHAR(12)
	, Questionnaire_CT	INT		
)

DECLARE @TBL_FINAL TABLE
(
	CATEGORY_Sort		INT
	, CATEGORY			VARCHAR(20)
	, service_year		INT
	, service_period	INT
	, CT				INT		
	, RPR_revenue		DEC(38,2)
)

INSERT INTO @TBL_EXAM
	SELECT	service_year
			, service_period
			, Company_No
			, Customer_No
			, WO_No
			, SUM(RPR_revenue) AS RPR_revenue
	FROM
	(
		SELECT	service_year
				, service_period
				, Company_No
				, Customer_No
				, WO_No
				, RPR_revenue
		FROM
		(
			SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
					, S.Service_Date								AS service_date
					, C.[Company No_]								AS Company_No
					, WOH.[Customer No_]							AS Customer_No
					, WOH.No_										AS WO_No
					, S.WO_Status									AS WO_revenue_status
					, WOL.RPR_revenue								AS RPR_revenue
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, DESCRIPTION
								, COALESCE(SUM(Amount),0) AS RPR_revenue
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Invoice No_] <> ''
							AND (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item COLLATE Latin1_General_100_CI_AS FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
							  OR ([Type] = 'TEST'  AND [No_] IN (SELECT clearance_item COLLATE Latin1_General_100_CI_AS FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
						GROUP BY [Work Order No_]
								, DESCRIPTION
					) WOL ON WOL.WO_No = WOH.No_
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
				AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
		) AS WOClear

		UNION ALL
		SELECT	service_year
				, service_period
				, Company_No
				, Customer_No
				, WO_No
				, RPR_revenue
		FROM
		(
			SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
					, S.Service_Date								AS service_date
					, C.[Company No_]								AS Company_No
					, WOH.[Customer No_]							AS Customer_No
					, WOH.No_										AS WO_No
					, S.WO_Status									AS WO_revenue_status
					, WOL.RPR_revenue								AS RPR_revenue
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, DESCRIPTION
								, COALESCE(SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price), 0) AS RPR_revenue
						FROM dbo.[Examinetics$Work Order Line] AS WOL
						WHERE [Billing Option] IN ('BILLABLE')
							AND [Invoice No_] = ''
							AND (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item COLLATE Latin1_General_100_CI_AS FROM MIS_Reports.	dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
							  OR ([Type] = 'TEST'  AND [No_] IN (SELECT clearance_item COLLATE Latin1_General_100_CI_AS FROM MIS_Reports.	dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
						GROUP BY [Work Order No_]
								, DESCRIPTION
					) WOL ON WOL.WO_No = WOH.No_
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
				AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
		) AS WOClear
	) T
	GROUP BY service_year
			, service_period
			, Company_No
			, Customer_No
			, WO_No
	HAVING SUM(RPR_revenue) > 0

--select * from @TBL_EXAM

INSERT INTO @TBL_QUEST
	SELECT	CASE WHEN Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004') THEN 2
				WHEN Q.Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009') THEN 1 END AS CATEGORY_Sort
			, CASE WHEN Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004') THEN 'Scanned'
				WHEN Q.Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009') THEN 'Online' END AS CATEGORY
			, Q.Questionnaire_ID
			, B.WO_No 
			, COUNT(Q.EMPLOYEE_ID) AS Questionnaire_CT 
	FROM DataPipe_PROD.dbo.QUESTIONNAIRE Q
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = Q.BATCH_ID
		INNER JOIN @TBL_EXAM E ON E.WO_No = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE Q.ORG2_ID NOT IN ('100000','100001','100754','111307')
		AND Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','RESPCLR_007','RESPCLR_008','RESPCLR_009','OCHEALTH_002','HEALTH_004')
	GROUP BY CASE WHEN Q.Questionnaire_ID IN ('RESPCLR_005','RESPCLR_006','OCHEALTH_002','HEALTH_004') THEN 'Scanned'
				WHEN Q.Questionnaire_ID IN ('RESPCLR_007','RESPCLR_008','RESPCLR_009') THEN 'Online' END
			, Q.Questionnaire_ID
			, B.WO_No
			, E.WO_No 

--SELECT * FROM @TBL_QUEST

INSERT INTO @TBL_FINAL
	SELECT	Q.CATEGORY_Sort
			, Q.CATEGORY			
			, E.service_year	
			, E.service_period
			, SUM(Q.Questionnaire_CT) AS CT
			, SUM(E.RPR_revenue) AS RPR_revenue
	FROM @TBL_EXAM E
		INNER JOIN @TBL_QUEST Q ON Q.WO_No = E.WO_No
	GROUP BY Q.CATEGORY_Sort
			, Q.CATEGORY		
			, E.service_year
			, E.service_period
				
INSERT INTO @TBL_FINAL
	SELECT	3 AS CATEGORY_Sort
			, 'WRE' AS CATEGORY
			, service_year
			, service_period
			, SUM(WOL_Sched) AS CT
			, SUM(WOL_Amount) AS RPR_revenue
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS service_year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
				, S.Service_Date								AS service_date
				, WOL.No_										AS WOL_No
				, WOL.[No_ Scheduled]							AS WOL_Sched
				, WOL.Amount									AS WOL_Amount
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] =  WOH.[No_]
		WHERE WOH.[Status] <> 'LOST'
			AND WOL.No_ IN ('5070', '5075')
	) T
	WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
	GROUP BY service_year
			, service_period

select * from @TBL_FINAL
*/