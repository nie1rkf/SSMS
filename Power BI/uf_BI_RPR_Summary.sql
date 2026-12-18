
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START = (	SELECT	TOP (1) CONVERT(DATETIME, CONVERT(DATE, dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(YEAR, -3, GETDATE()))))
					FROM dbo.uv_NAV_AccountingPeriods
					WHERE period_start < GETDATE()
					ORDER BY period_start DESC)

SET @PARM_STOP = (	SELECT TOP (1) CONVERT(DATETIME, CONVERT(DATE, dbo.uf_NAV_AccountingPeriodYearStop(GETDATE())))
					FROM dbo.uv_NAV_AccountingPeriods
					WHERE period_start < GETDATE()
					ORDER BY period_start DESC)
--SELECT @PARM_START, @PARM_STOP

IF OBJECT_ID('tempdb..#TBL_BUDGET') IS NOT NULL
    DROP TABLE #TBL_BUDGET
CREATE TABLE #TBL_BUDGET
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
	, plan_type			VARCHAR(20)
	, LostAfter			DATETIME
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP
CREATE TABLE #TBL_TEMP
(
	plan_value			VARCHAR(25)
	, service_type		VARCHAR(25)
	, service_sort		INT
	, service_year		INT
	, service_period	INT
	, service_date		DATETIME
	, WO_revenue_status	VARCHAR(25)
	, reason_code		VARCHAR(10)
	, new_customer		VARCHAR(20)
	, creation_date		DATETIME
	, date_lost			DATETIME
	, RPR_revenue		DEC(30, 2)
	, WO_No				VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
    DROP TABLE #TBL_PLAN
CREATE TABLE #TBL_PLAN
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
	, plan_type			VARCHAR(20)
	, LostAfter			DATETIME
)

IF OBJECT_ID('tempdb..#TBL_NEW') IS NOT NULL
    DROP TABLE #TBL_NEW
CREATE TABLE #TBL_NEW
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
	, plan_type			VARCHAR(20)
	, LostAfter			DATETIME
)

IF OBJECT_ID('tempdb..#TBL_LOST') IS NOT NULL
    DROP TABLE #TBL_LOST
CREATE TABLE #TBL_LOST
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
	, plan_type			VARCHAR(20)
	, LostAfter			DATETIME
)

IF OBJECT_ID('tempdb..#TBL_VARIANCE') IS NOT NULL
    DROP TABLE #TBL_VARIANCE
CREATE TABLE #TBL_VARIANCE
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
	, plan_type			VARCHAR(20)
	, LostAfter			DATETIME
)

IF OBJECT_ID('tempdb..#TBL_LOSTAFTER') IS NOT NULL
    DROP TABLE #TBL_LOSTAFTER
CREATE TABLE #TBL_LOSTAFTER
(
	YR			INT
	, LOSTAFTER	DATETIME
)

INSERT INTO #TBL_LOSTAFTER
	SELECT	YEAR(dataset_timestamp) AS YR
			, MAX(CONVERT(DATETIME, CONVERT(DATE, dataset_timestamp))) AS LostAfter
	FROM dbo.NAV_Projected_WOs
	WHERE dataset_timestamp BETWEEN @PARM_START AND @PARM_STOP
	GROUP BY YEAR(dataset_timestamp)

INSERT INTO #TBL_BUDGET
	SELECT	revenue_sort
			, revenue_status
			, plan_sort
			, plan_value
			, service_sort	 
			, service_type	 
			, service_year
			, service_period
			, RPR_revenue
			, plan_type
			, NULL AS LostAfter
	FROM
	(
		SELECT	revenue_sort
				, revenue_status
				, plan_sort
				, plan_value
				, CASE Budget_Item
					WHEN 'rev_audio'		THEN 100									
					WHEN 'rev_mmp'			THEN 200								
					WHEN 'rev_ness'			THEN 300						
					WHEN 'rev_clearance'	THEN 400										
					WHEN 'rev_prosvcs'		THEN 1000									
					WHEN 'rev_dataservices' THEN 2000									
					WHEN 'rev_other'		THEN 3000									
					END AS service_sort	 
				, CASE Budget_Item
					WHEN 'rev_audio'		THEN 'AUDIO'										
					WHEN 'rev_mmp'			THEN 'MMP'										
					WHEN 'rev_ness'			THEN 'NESS'										
					WHEN 'rev_clearance'	THEN 'CLEARANCE'										
					WHEN 'rev_prosvcs'		THEN 'PROSVCS'										
					WHEN 'rev_dataservices' THEN 'DATASVCS'										
					WHEN 'rev_other'		THEN 'OTHER'										
					END AS service_type	 
				, service_year
				, service_period
				, RPR_revenue AS RPR_revenue
				, plan_type
		FROM
		(
			SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
						WHEN entry_type = 'NEW' THEN 2 
						WHEN entry_type = 'LOST' THEN 3 END			AS revenue_sort
					, entry_type									AS revenue_status
					, 1												AS plan_sort
					, 'BUDGET'										AS plan_value
					, dbo.uf_NAV_AccountingPeriodYear(month_date)	AS service_year
					, dbo.uf_NAV_AccountingPeriodNo(month_date)		AS service_period
					, rev_audio		
					, rev_mmp			
					, rev_ness			
					, rev_clearance	
					, rev_dataservices	
					, rev_prosvcs		
					, rev_other
					, plan_type
			FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW
			WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		) T
		UNPIVOT
		(
			RPR_revenue FOR Budget_Item IN 
					(rev_audio		
					, rev_mmp
					, rev_ness			
					, rev_clearance	
					, rev_dataservices
					, rev_prosvcs		
					, rev_other)
		) X
	) R

--SELECT * FROM #TBL_BUDGET

--============================================================================================
-- All Revenue except Clearances
--============================================================================================
INSERT INTO #TBL_TEMP
	SELECT	plan_value
			, service_type
			, service_sort
			, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, Service_Date)) ELSE YEAR(Service_Date) END AS service_year
			, service_period
			, Service_Date
			, WO_Status
			, reason_code
			, new_customer
			, creation_date
			, date_lost
			, RPR_revenue
			, WO_No
	FROM
	(
		SELECT	'ACTUAL' AS plan_value
				, WOH.service_type
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type = 'MMP' THEN 200
					WHEN WOH.service_type = 'NESS' THEN 300
					WHEN WOH.service_type = 'CLEARANCE' THEN 400
					WHEN WOH.service_type = 'PROSVCS' THEN 1000
					WHEN WOH.service_type = 'DATASVCS' THEN 2000
					WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
				, S.Service_Date
				, S.WO_Status
				, WOH.[Reason Code] AS reason_code
				, WOH.[New Customer] AS new_customer
				, WOH.[Creation Date] AS creation_date
				, dbo.uf_NAV_DateClean(WOH.date_lost) AS date_lost
				
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue

				-- Changed to where Clearance revenue for all service types (including MMP) is separated out WHD ticket #34732
				--, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_revenue
				, WOH.No_ AS WO_No
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED')
	) T

--============================================================================================
-- Clearances Revenue Only
--============================================================================================
INSERT INTO #TBL_TEMP
	SELECT	plan_value
			, service_type
			, service_sort
			, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END AS service_year
			, service_period
			, service_date
			, WO_Status
			, reason_code
			, new_customer
			, creation_date
			, date_lost
			, RPR_revenue
			, WO_No
	FROM
	(
		SELECT	'ACTUAL' AS plan_value
				, 'CLEARANCE' AS service_type
				, 400 AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
				, S.Service_Date
				, S.WO_Status
				, WOH.[Reason Code] AS reason_code
				, WOH.[New Customer] AS new_customer
				, WOH.[Creation Date] AS creation_date
				, dbo.uf_NAV_DateClean(WOH.date_lost) AS date_lost
				, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
			, WOH.No_ AS WO_No
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		-- Changed to where Clearance revenue for all service types (including MMP) is separated out WHD ticket #34732
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')			
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED')
	) AS WOClear

--============================================================================================
-- Plan Revenue
--============================================================================================
INSERT INTO #TBL_PLAN
	SELECT	1 as revenue_sort
			, 'PLAN' AS revenue_status
			, 2 as plan_sort
			, T.plan_value
			, T.service_sort
			, T.service_type
			, T.service_year
			, T.service_period
			, SUM(T.RPR_revenue) AS RPR_revenue
			, C.plan_type AS plan_type
			, NULL AS LostAfter
	FROM #TBL_TEMP T
		INNER JOIN 
			(
				SELECT	DISTINCT service_year
						, plan_type 
				FROM #TBL_BUDGET
			) C ON C.service_year = T.service_year
	WHERE T.WO_revenue_status NOT IN ('LOST')
		AND T.reason_code NOT IN ('BUDGET')
	GROUP BY T.plan_value
			, T.service_sort
			, T.service_type
			, T.service_year
			, T.service_period
			, C.plan_type
--SELECT * FROM #TBL_PLAN

--============================================================================================
-- New Revenue
--============================================================================================
INSERT INTO #TBL_NEW
	SELECT	2 as revenue_sort
			, 'NEW' AS revenue_status
			, 2 as plan_sort
			, T.plan_value
			, T.service_sort
			, T.service_type
			, T.service_year
			, T.service_period
			, SUM(T.RPR_revenue) AS RPR_revenue
			, C.plan_type AS plan_type
			, NULL AS LostAfter
	FROM #TBL_TEMP T
		INNER JOIN 
			(
				SELECT	DISTINCT service_year
						, plan_type 
				FROM #TBL_BUDGET
			) C ON C.service_year = T.service_year
	WHERE T.creation_date >= DATEADD(yy, -2, T.service_date)
		AND T.WO_revenue_status NOT IN ('LOST')
		AND T.new_customer IN ('NEW')
	GROUP BY T.plan_value
			, T.service_sort
			, T.service_type
			, T.service_year
			, T.service_period
			, C.plan_type

--SELECT * FROM #TBL_NEW

--============================================================================================
-- LOST Revenue
--============================================================================================
INSERT INTO #TBL_LOST
	SELECT	3 as revenue_sort
			, 'LOST' AS revenue_status
			, 2 as plan_sort
			, T.plan_value
			, T.service_sort
			, T.service_type
			, T.service_year
			, T.service_period
			, SUM(T.RPR_revenue) AS RPR_revenue
			, C.plan_type AS plan_type
			, L.LostAfter
	FROM #TBL_TEMP T
		INNER JOIN #TBL_LOSTAFTER L ON L.YR = T.service_year
									AND L.LOSTAFTER <= T.date_lost
		INNER JOIN 
			(
				SELECT	DISTINCT service_year
						, plan_type 
				FROM #TBL_BUDGET
			) C ON C.service_year = T.service_year
	WHERE T.WO_revenue_status IN ('LOST')
		AND T.new_customer NOT IN ('NEW')
		AND T.reason_code COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT * FROM dbo.uv_NAV_CON_Variance)
	GROUP BY T.plan_value
			, T.service_sort
			, T.service_type
			, T.service_year
			, T.service_period
			, L.LostAfter
			, C.plan_type

--SELECT * FROM #TBL_LOST

--============================================================================================
-- Variance Revenue
--============================================================================================
INSERT INTO #TBL_VARIANCE
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, P.service_sort
			, P.service_type	
			, P.service_year
			, P.service_period
			, COALESCE(B.RPR_revenue, 0) - P.RPR_revenue AS RPR_revenue
			, P.plan_type
			, NULL AS LostAfter
	FROM #TBL_BUDGET P
		LEFT OUTER JOIN #TBL_PLAN B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
									AND B.plan_type = P.plan_type
	WHERE P.revenue_sort = 1

	UNION ALL
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, P.service_sort
			, P.service_type	
			, P.service_year
			, P.service_period
			, COALESCE(B.RPR_revenue, 0) - P.RPR_revenue AS RPR_revenue
			, P.plan_type
			, NULL AS LostAfter
	FROM #TBL_BUDGET P
		LEFT OUTER JOIN #TBL_NEW B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
									AND B.plan_type = P.plan_type
	WHERE P.revenue_sort = 2
--		AND B.plan_sort = 2

	UNION ALL
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, P.service_sort
			, P.service_type	
			, P.service_year
			, P.service_period
			, COALESCE(B.RPR_revenue, 0) - P.RPR_revenue AS RPR_revenue
			, P.plan_type
			, NULL AS LostAfter
	FROM #TBL_BUDGET P
		LEFT OUTER JOIN #TBL_LOST B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
									AND B.plan_type = P.plan_type
	WHERE P.revenue_sort = 3
--		AND B.plan_sort = 2


	SELECT	revenue_sort	
			, revenue_status
			, plan_sort		
			, plan_value	
			, service_sort	
			, service_type	
			, service_year	
			, service_period
			, RPR_revenue	
			, plan_type		
			, LostAfter
	FROM
	(
		SELECT * FROM #TBL_PLAN
		UNION ALL
		SELECT * FROM #TBL_NEW
		UNION ALL
		SELECT * FROM #TBL_LOST
		UNION ALL
		SELECT * FROM #TBL_BUDGET
		UNION ALL
		SELECT * FROM #TBL_VARIANCE
	) T
	ORDER BY revenue_sort
			, plan_sort
			, service_sort
			, service_period
			, plan_type


