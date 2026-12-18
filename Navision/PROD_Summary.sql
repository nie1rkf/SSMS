declare @PARM_start as datetime
declare @PARM_stop as datetime
declare @PARM_plan as varchar(20)
declare @PARM_service as varchar(20)
--declare @PARM_lostafter as datetime
--declare @PARM_region as varchar(25)
--declare @PARM_company as varchar(25)

set @PARM_start = '4/3/2016'
set @PARM_stop = '4/30/2016'
--set @PARM_start = '1/25/2015'
--set @PARM_stop = '2/21/2015'

set @PARM_plan = '2016_PLAN'
set @PARM_service = 'AUDIO'
--set @PARM_lostafter = '10/10/2013'
--set @PARM_region = 'REGION_TYPE'

DECLARE @TBL_BUDGET TABLE
(
	TABLIX_SEGMENT		VARCHAR(20)
	, TABLIX_SORT		INT
	, plan_value			VARCHAR(20)
	, plan_sort			INT
	, report_segment	VARCHAR(20)
	, service_type		VARCHAR(20)
	, service_sort		INT
	, service_period	INT
	, service_year		INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

DECLARE @TBL_PLAN TABLE
(
	TABLIX_SEGMENT		VARCHAR(20)
	, TABLIX_SORT		INT
	, plan_value			VARCHAR(20)
	, plan_sort			INT
	, report_segment	VARCHAR(20)
	, service_type		VARCHAR(20)
	, service_sort		INT
	, service_period	INT
	, service_year		INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

DECLARE @TBL_ACTUAL TABLE
(
	TABLIX_SEGMENT		VARCHAR(20)
	, TABLIX_SORT		INT
	, plan_value			VARCHAR(20)
	, plan_sort			INT
	, report_segment	VARCHAR(20)
	, service_type		VARCHAR(20)
	, service_sort		INT
	, service_period	INT
	, service_year		INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

DECLARE @TBL_VARIANCE TABLE
(
	TABLIX_SEGMENT		VARCHAR(20)
	, TABLIX_SORT		INT
	, plan_value			VARCHAR(20)
	, plan_sort			INT
	, report_segment	VARCHAR(20)
	, service_type		VARCHAR(20)
	, service_sort		INT
	, service_period	INT
	, service_year		INT
	, RPR_revenue		DEC(10,2)
	, WOL_Days			DEC(10,4)
	, COST_WOL_Days		DEC(10,2)
)

-- Unit Budget Information
IF 'AUDIO' IN (@PARM_service)
BEGIN
	INSERT INTO @TBL_BUDGET
		SELECT	'UNIT' AS TABLIX_SEGMENT
				, 1 AS TABLIX_SORT
				, 'Budget' AS plan_value
				, 1 AS plan_sort
				, 'Budget' AS report_segment
				, 'AUDIO' AS service_type
				, 100 AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
				, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
				, rev_audio AS RPR_revenue
				, ops_audiounitdays AS WOL_Days
				, CASE WHEN ops_audiounitdays = 0 THEN 0 ELSE rev_audio / ops_audiounitdays END AS COST_WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW B
		WHERE month_date BETWEEN @PARM_start AND @PARM_stop
			AND plan_type = @PARM_plan
			AND entry_type = 'PLAN'
END

IF 'MMP' IN (@PARM_service) OR 'XRAY' IN (@PARM_service)
BEGIN
	INSERT INTO @TBL_BUDGET
		SELECT	'UNIT' AS TABLIX_SEGMENT
				, 1 AS TABLIX_SORT
				, 'Budget' AS plan_value
				, 1 AS plan_sort
				, 'Budget' AS report_segment
				, 'MMP' AS service_type
				, 200 AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
				, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
				, rev_mmp AS RPR_revenue
				, ops_mmpunitdays AS WOL_Days
				, CASE WHEN ops_mmpunitdays = 0 THEN 0 ELSE rev_mmp / ops_mmpunitdays END AS COST_WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW B
		WHERE month_date BETWEEN @PARM_start AND @PARM_stop
			AND plan_type = @PARM_plan
			AND entry_type = 'PLAN'
END

-- OHS Budget Information
INSERT INTO @TBL_BUDGET
	SELECT	TABLIX_SEGMENT	
			, TABLIX_SORT	
			, plan_value	
			, plan_sort		
			, report_segment
			, service_type	
			, service_sort	
			, service_period
			, service_year	
			, RPR_revenue	
			, WOL_Days
			, COST_WOL_Days
	FROM
	(
		SELECT	'OHS' AS TABLIX_SEGMENT
				, 2 AS TABLIX_SORT
				, 'Budget' AS plan_value
				, 1 AS plan_sort
				, 'HUB_HOME' AS report_segment
				, 'AUDIO' AS service_type
				, 100 AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
				, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
				, month_date
				, plan_type
				, entry_type
				, rev_audio AS RPR_revenue
				, budg_audio_HH AS WOL_Days
				, CASE WHEN budg_audio_HH = 0 THEN 0 ELSE rev_audio / budg_audio_HH END AS COST_WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW B

		UNION ALL
		SELECT	'OHS' AS TABLIX_SEGMENT
				, 2 AS TABLIX_SORT
				, 'Budget' AS plan_value
				, 1 AS plan_sort
				, 'HUB_AWAY' AS report_segment
				, 'AUDIO' AS service_type
				, 100 AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
				, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
				, month_date
				, plan_type
				, entry_type
				, rev_audio AS RPR_revenue
				, budg_audio_HA AS WOL_Days
				, CASE WHEN budg_audio_HA = 0 THEN 0 ELSE rev_audio / budg_audio_HA END AS COST_WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW B

		UNION ALL
		SELECT	'OHS' AS TABLIX_SEGMENT
				, 2 AS TABLIX_SORT
				, 'Budget' AS plan_value
				, 1 AS plan_sort
				, 'ROUTED' AS report_segment
				, 'AUDIO' AS service_type
				, 100 AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
				, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
				, month_date
				, plan_type
				, entry_type
				, rev_audio AS RPR_revenue
				, budg_audio_Routed AS WOL_Days
				, CASE WHEN budg_audio_Routed = 0 THEN 0 ELSE rev_audio / budg_audio_Routed END AS COST_WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW B

		UNION ALL
		SELECT	'OHS' AS TABLIX_SEGMENT
				, 2 AS TABLIX_SORT
				, 'Budget' AS plan_value
				, 1 AS plan_sort
				, 'SPECIAL' AS report_segment
				, 'AUDIO' AS service_type
				, 100 AS service_sort
				, dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
				, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
				, month_date
				, plan_type
				, entry_type
				, rev_audio AS RPR_revenue
				, budg_audio_Rail AS WOL_Days
				, CASE WHEN budg_audio_Rail = 0 THEN 0 ELSE rev_audio / budg_audio_Rail END AS COST_WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW B
	) T
	WHERE month_date BETWEEN @PARM_start AND @PARM_stop
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

-- OHS Budget Information Totals
INSERT INTO @TBL_BUDGET
	SELECT	TABLIX_SEGMENT
			, TABLIX_SORT
			, plan_value
			, plan_sort
			, 'TOTAL' AS report_segment
			, service_type
			, service_sort
			, service_period
			, service_year
			, AVG(RPR_revenue) AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, CASE WHEN SUM(WOL_days) = 0 THEN 0 ELSE AVG(RPR_revenue) / SUM(WOL_days) END AS COST_WOL_Days
	FROM @TBL_BUDGET
	WHERE TABLIX_SORT = 2
	GROUP BY TABLIX_SEGMENT
			, TABLIX_SORT
			, plan_value
			, plan_sort
			, service_type
			, service_sort
			, service_period
			, service_year

-- OHS Budget Percent Business Information
INSERT INTO @TBL_BUDGET
	SELECT	S.TABLIX_SEGMENT
			, 3 AS TABLIX_SORT
			, S.plan_value
			, S.plan_sort
			, S.report_segment
			, S.service_type
			, S.service_sort
			, S.service_period
			, S.service_year
			, 0 AS RPR_revenue
			, CASE WHEN T.WOL_days = 0 THEN 0 ELSE S.WOL_days / T.WOL_days END AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_BUDGET S
		INNER JOIN @TBL_BUDGET T ON T.TABLIX_SORT = S.TABLIX_SORT
								AND T.plan_sort = S.plan_sort
								AND T.service_sort = S.service_sort
								AND T.service_period = S.service_period
								AND T.service_year = S.service_year
								AND T.report_segment = 'TOTAL'
	WHERE S.TABLIX_SORT = 2

--SELECT * FROM @TBL_BUDGET S

-- OHS Plan Information
INSERT INTO @TBL_PLAN
	SELECT	'OHS' AS TABLIX_SEGMENT
			, 2 AS TABLIX_SORT
			, 'Plan' AS plan_value
			, 2 AS plan_sort
			, P.report_segment
			, 'AUDIO' AS service_type
			, 100 AS service_sort
			, P.service_period
			, P.service_year	
			, B.RPR_revenue	
			, SUM(P.WOL_Days) AS WOL_Days
			, CASE WHEN SUM(P.WOL_Days) = 0 THEN 0 ELSE B.RPR_revenue / SUM(P.WOL_Days) END AS COST_WOL_Days
	FROM
	(
		SELECT 'HUB_HOME' AS report_segment
				, Period AS service_period 
				, [Year] AS service_year
				, HS_Home AS WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$OHS_Deployment_Goals

		UNION ALL
		SELECT 'HUB_AWAY' AS report_segment
				, Period AS service_period 
				, [Year] AS service_year
				, HS_Away AS WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$OHS_Deployment_Goals

		UNION ALL
		SELECT	'ROUTED' AS report_segment
				, Period AS service_period 
				, [Year] AS service_year
				, Routed AS WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$OHS_Deployment_Goals

		UNION ALL
		SELECT	'SPECIAL' AS report_segment
				, Period AS service_period 
				, [Year] AS service_year
				, Rail AS WOL_Days
		FROM EXAM_PROD.dbo.Examinetics$OHS_Deployment_Goals

	) P
		INNER JOIN
			(
				SELECT	dbo.uf_NAV_AccountingPeriodNo(month_date) AS service_period 
						, dbo.uf_NAV_AccountingPeriodYear(month_date) AS service_year
						, rev_audio AS RPR_revenue
				FROM EXAM_PROD.dbo.Examinetics$EXM_Budget_NEW B
				WHERE month_date BETWEEN @PARM_start AND @PARM_stop
					AND plan_type = @PARM_plan
					AND entry_type = 'PLAN'
			) B ON B.service_period = P.service_period
				AND B.service_year = P.service_year
	WHERE P.service_period BETWEEN dbo.uf_NAV_AccountingPeriodNo(@PARM_start) AND dbo.uf_NAV_AccountingPeriodNo(@PARM_stop)
		AND P.service_year BETWEEN dbo.uf_NAV_AccountingPeriodYear(@PARM_start) AND dbo.uf_NAV_AccountingPeriodYear(@PARM_stop)
	GROUP BY P.report_segment
			, P.service_period
			, P.service_year
			, B.RPR_revenue	

-- OHS Plan Information Totals
INSERT INTO @TBL_PLAN
	SELECT	TABLIX_SEGMENT
			, TABLIX_SORT
			, plan_value
			, plan_sort
			, 'TOTAL' AS report_segment
			, service_type
			, service_sort
			, service_period
			, service_year
			, AVG(RPR_revenue) AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, CASE WHEN SUM(WOL_days) = 0 THEN 0 ELSE AVG(RPR_revenue) / SUM(WOL_days) END AS COST_WOL_Days
	FROM @TBL_PLAN
	GROUP BY TABLIX_SEGMENT
			, TABLIX_SORT
			, plan_value
			, plan_sort
			, service_type
			, service_sort
			, service_period
			, service_year

INSERT INTO @TBL_PLAN
	SELECT	DISTINCT B.TABLIX_SEGMENT
			, B.TABLIX_SORT
			, 'Plan' AS plan_value
			, 2 AS plan_sort
			, B.report_segment
			, B.service_type
			, B.service_sort
			, B.service_period
			, B.service_year
			, 0 AS RPR_revenue
			, 0 AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_BUDGET B
		LEFT OUTER JOIN @TBL_PLAN P ON P.TABLIX_SORT = B.TABLIX_SORT
									AND P.report_segment = B.report_segment
									AND P.service_period = B.service_period
									AND P.service_sort = B.service_sort
	WHERE B.TABLIX_SORT = 2
		AND P.TABLIX_SORT IS NULL

-- OHS Planned Percent Business Information
INSERT INTO @TBL_PLAN
	SELECT	S.TABLIX_SEGMENT
			, 3 AS TABLIX_SORT
			, S.plan_value
			, S.plan_sort
			, S.report_segment
			, S.service_type
			, S.service_sort
			, S.service_period
			, S.service_year
			, 0 AS RPR_revenue
			, CASE WHEN T.WOL_days = 0 THEN 0 ELSE S.WOL_days / T.WOL_days END AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_PLAN S
		INNER JOIN @TBL_PLAN T ON T.TABLIX_SORT = S.TABLIX_SORT
								AND T.plan_sort = S.plan_sort
								AND T.service_sort = S.service_sort
								AND T.service_period = S.service_period
								AND T.service_year = S.service_year
								AND T.report_segment = 'TOTAL'
	WHERE S.TABLIX_SORT = 2

 --SELECT * FROM @TBL_PLAN

-- Unit Actual Information
INSERT INTO @TBL_ACTUAL
	SELECT	'UNIT' AS TABLIX_SEGMENT
			, 1 AS TABLIX_SORT
			, 'Actual' AS plan_value
			, 2 AS plan_sort
			, report_segment
			, service_type
			, service_sort
			, service_period
			, service_year
			, SUM(RPR_revenue) AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, CASE WHEN SUM(WOL_days) = 0 THEN 0 ELSE SUM(RPR_revenue) / SUM(WOL_days) END AS COST_WOL_Days
	FROM
	(
		SELECT	RR.Type AS report_segment
				, WOH.service_type
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 200 END AS service_sort
				, dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) as service_year
				, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
				, S.Service_Date AS service_date
				, S.WO_Status AS WO_revenue_status
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				, dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS WOL_days
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN	EXAM_PROD.dbo.Examinetics$Contact C ON C.No_  = WOH.[Customer No_]
			INNER JOIN	EXAM_PROD.dbo.Examinetics$region_mgmt RR ON RR.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_start AND @PARM_stop
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND WOH.service_type IN (@PARM_service)
	) T
	GROUP BY report_segment 
			, service_type
			, service_sort
			, service_period
			, service_year

-- OHS Actual Information
INSERT INTO @TBL_ACTUAL
	SELECT	'OHS' AS TABLIX_SEGMENT
			, 2 AS TABLIX_SORT
			, 'Actual' AS plan_value
			, 3 AS plan_sort
			, report_segment
			, service_type
			, service_sort
			, service_period
			, service_year
			, SUM(RPR_revenue) AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, CASE WHEN SUM(WOL_days) = 0 THEN 0 ELSE SUM(RPR_revenue) / SUM(WOL_days) END AS COST_WOL_Days
	FROM
	(
		SELECT	RR.Type AS report_segment
				, WOH.service_type
				, CASE	WHEN WOH.service_type = 'AUDIO' THEN 100
						WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 200 END AS service_sort
				, dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) as service_year
				, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
				, S.Service_Date AS service_date
				, S.WO_Status AS WO_revenue_status
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				, dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS WOL_days
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_  = WOH.[Customer No_]
			INNER JOIN EXAM_PROD.dbo.Examinetics$region_mgmt RR ON RR.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_start AND @PARM_stop
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND WOH.service_type IN (@PARM_service)
	) T
	GROUP BY report_segment 
			, service_type
			, service_sort
			, service_period
			, service_year

--SELECT * FROM @TBL_ACTUAL WHERE service_period = 5

-- Unit Actual Information Totals
INSERT INTO @TBL_ACTUAL
	SELECT	TABLIX_SEGMENT
			, TABLIX_SORT
			, plan_value
			, plan_sort
			, 'TOTAL' AS report_segment
			, service_type
			, service_sort
			, service_period
			, service_year
			, SUM(RPR_revenue) AS RPR_revenue
			, SUM(WOL_days) AS WOL_days
			, CASE WHEN SUM(WOL_days) = 0 THEN 0 ELSE SUM(RPR_revenue) / SUM(WOL_days) END AS COST_WOL_Days
	FROM @TBL_ACTUAL
	GROUP BY TABLIX_SEGMENT
			, TABLIX_SORT
			, plan_value
			, plan_sort
			, service_type
			, service_sort
			, service_period
			, service_year

INSERT INTO @TBL_ACTUAL
	SELECT	DISTINCT B.TABLIX_SEGMENT
			, B.TABLIX_SORT
			, 'Actual' AS plan_value
			, 3 AS plan_sort
			, B.report_segment
			, B.service_type
			, B.service_sort
			, B.service_period
			, B.service_year
			, 0 AS RPR_revenue
			, 0 AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_BUDGET B
		LEFT OUTER JOIN @TBL_ACTUAL A ON A.TABLIX_SORT = B.TABLIX_SORT
									AND A.report_segment = B.report_segment
									AND A.service_period = B.service_period
									AND A.service_sort = B.service_sort
	WHERE B.TABLIX_SORT = 2
		AND A.TABLIX_SORT IS NULL

-- OHS Planned Percent Business Information
INSERT INTO @TBL_ACTUAL
	SELECT	S.TABLIX_SEGMENT
			, 3 AS TABLIX_SORT
			, S.plan_value
			, S.plan_sort
			, S.report_segment
			, S.service_type
			, S.service_sort
			, S.service_period
			, S.service_year
			, 0 AS RPR_revenue
			, CASE WHEN T.WOL_days = 0 THEN 0 ELSE S.WOL_days / T.WOL_days END AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_ACTUAL S
		INNER JOIN @TBL_ACTUAL T ON T.TABLIX_SORT = S.TABLIX_SORT
								AND T.plan_sort = S.plan_sort
								AND T.service_sort = S.service_sort
								AND T.service_period = S.service_period
								AND T.service_year = S.service_year
								AND T.report_segment = 'TOTAL'
	WHERE S.TABLIX_SORT = 2

--select * from @TBL_ACTUAL

-- Append Variance information for UNIT
INSERT INTO @TBL_VARIANCE
	SELECT	B.TABLIX_SEGMENT
			, B.TABLIX_SORT
			, 'Variance' AS plan_value
			, 4  AS plan_sort
			, 'Variance' AS report_segment
			, B.service_type
			, B.service_sort
			, B.service_period
			, B.service_year
			, CASE WHEN COALESCE(SUM(A.WOL_days), 0) = 0 OR COALESCE(SUM(B.WOL_days), 0) = 0 THEN 0 
				ELSE CONVERT(DEC(10,2), (SUM(A.RPR_revenue) / SUM(A.WOL_days)) -  (SUM(B.RPR_revenue) / SUM(B.WOL_days))) END AS RPR_revenue
			, CASE WHEN COALESCE(SUM(A.WOL_days), 0) = 0 THEN 0 ELSE SUM(A.WOL_days) - SUM(B.WOL_days) END AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_BUDGET B
		LEFT OUTER JOIN 
			(
				SELECT	TABLIX_SORT
						, service_sort
						, service_period
						, service_year
						, SUM(RPR_revenue) AS RPR_revenue
						, SUM(WOL_days) AS WOL_days
				FROM @TBL_ACTUAL
				WHERE report_segment <> 'TOTAL'
				GROUP BY TABLIX_SORT
						, service_sort
						, service_period
						, service_year
			)  A ON A.TABLIX_SORT = B.TABLIX_SORT
				AND A.service_sort = B.service_sort
				AND A.service_period = B.service_period
				AND A.service_year = B.service_year
	WHERE B.TABLIX_SORT = 1
	GROUP BY B.TABLIX_SEGMENT
			, B.TABLIX_SORT
			, B.service_type
			, B.service_sort
			, B.service_period
			, B.service_year

-- Append Variance information for OHS Days Bud vs. Act
INSERT INTO @TBL_VARIANCE
	SELECT	B.TABLIX_SEGMENT
			, B.TABLIX_SORT
			, 'Bud vs. Act' AS plan_value
			, 4  AS plan_sort
			, B.report_segment
			, B.service_type
			, B.service_sort
			, B.service_period
			, B.service_year
			, CASE WHEN COALESCE(A.WOL_days, 0) = 0 OR COALESCE(B.WOL_days, 0) = 0 THEN 0 
				ELSE CONVERT(DEC(10,2), (A.RPR_revenue / A.WOL_days) -  (B.RPR_revenue / B.WOL_days)) END AS RPR_revenue
			, CASE WHEN COALESCE(A.WOL_days, 0) = 0 THEN 0 ELSE A.WOL_days - B.WOL_days END AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_BUDGET B
		LEFT OUTER JOIN 
			(
				SELECT	TABLIX_SORT
						, report_segment
						, service_sort
						, service_period
						, service_year
						, RPR_revenue
						, WOL_days
				FROM @TBL_ACTUAL
			)  A ON A.TABLIX_SORT = B.TABLIX_SORT
				AND A.report_segment = B.report_segment
				AND A.service_sort = B.service_sort
				AND A.service_period = B.service_period
				AND A.service_year = B.service_year
	WHERE B.TABLIX_SORT IN (2, 3)

-- Append Variance information for OHS Days Plan vs. Act
INSERT INTO @TBL_VARIANCE
	SELECT	P.TABLIX_SEGMENT
			, P.TABLIX_SORT
			, 'Plan vs. Act' AS plan_value
			, 5  AS plan_sort
			, P.report_segment
			, P.service_type
			, P.service_sort
			, P.service_period
			, P.service_year
			, CASE WHEN A.WOL_days = 0 OR P.WOL_days = 0 THEN 0 
				ELSE (A.RPR_revenue / A.WOL_days) -  (P.RPR_revenue / P.WOL_days) END AS RPR_revenue
			, A.WOL_days - P.WOL_days AS WOL_days
			, 0 AS COST_WOL_Days
	FROM @TBL_PLAN P
		LEFT OUTER JOIN 
			(
				SELECT	TABLIX_SORT
						, report_segment
						, service_sort
						, service_period
						, service_year
						, RPR_revenue
						, WOL_days
				FROM @TBL_ACTUAL
			)  A ON A.TABLIX_SORT = P.TABLIX_SORT
				AND A.report_segment = P.report_segment
				AND A.service_sort = P.service_sort
				AND A.service_period = P.service_period
				AND A.service_year = P.service_year
	WHERE P.TABLIX_SORT IN (2, 3)

--select *
--from
--(
SELECT * FROM @TBL_BUDGET
UNION ALL
SELECT * FROM @TBL_PLAN
UNION ALL
SELECT * FROM @TBL_ACTUAL
UNION ALL
SELECT * FROM @TBL_VARIANCE
--) t
--where TABLIX_SEGMENT = 'UNIT'
ORDER BY TABLIX_SORT
		, plan_sort
		, service_period

