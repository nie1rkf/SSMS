
declare @PARM_start		datetime
declare @PARM_stop		datetime
declare @PARM_plan		varchar(20)
declare @PARM_services	varchar(20)
declare @PARM_lostafter	datetime
declare @PARM_region	varchar(25)
declare @PARM_company	varchar(25)

--set @PARM_start		= '12/30/2012'
--set @PARM_stop		= '12/28/2013'
set @PARM_start		= '12/29/2013'
set @PARM_stop		= '12/27/2014'
--set @PARM_start		= '12/28/2014'
--set @PARM_stop		= '12/26/2015'
--set @PARM_plan		= '2013_Q3_REFORECAST'
set @PARM_plan		= '2014_Q3REFORECAST'
--set @PARM_plan		= '2015_Q2FORECAST'
set @PARM_services	= 'ALL'
--set @PARM_lostafter = '11/24/2012'
set @PARM_lostafter = '10/10/2013'
--set @PARM_lostafter = '11/20/2015'
--set @PARM_region	= 'REGION_TYPE'
--set @PARM_company = '102457'


DECLARE @TBL_TEMP TABLE
(
	plan_value			VARCHAR(25)
	, service_type		VARCHAR(25)
	, service_sort		INT
	, service_date		DATETIME
	, service_week		INT
	, service_period	INT
	, service_year		INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
	, WO_no				VARCHAR(20)
	, Comp_no			VARCHAR(20)
	, Company			VARCHAR(30)
	, new_customer		VARCHAR(20)
	, region_no			VARCHAR(20)
	, region_name		VARCHAR(30)
	, region_type		VARCHAR(20)
	, city				VARCHAR(30)
	, state				VARCHAR(10)
	, reason_code		VARCHAR(10)
	, creation_date		DATETIME
	, date_lost			DATETIME
	, report_segment	VARCHAR(50)
)

DECLARE @TBL_BASE TABLE
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_type		VARCHAR(25)
	, service_sort		INT
	, service_date		DATETIME
	, service_week		INT
	, service_period	INT
	, service_year		INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
	, WO_no				VARCHAR(20)
	, Comp_no			VARCHAR(20)
	, Company			VARCHAR(30)
	, new_customer		VARCHAR(20)
	, region_no			VARCHAR(20)
	, region_name		VARCHAR(30)
	, region_type		VARCHAR(20)
	, city				VARCHAR(30)
	, state				VARCHAR(10)
	, reason_code		VARCHAR(10)
	, report_segment	VARCHAR(50)
)

DECLARE @TBL_NEW TABLE
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_type		VARCHAR(25)
	, service_sort		INT
	, service_date		DATETIME
	, service_week		INT
	, service_period	INT
	, service_year		INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
	, WO_no				VARCHAR(20)
	, Comp_no			VARCHAR(20)
	, Company			VARCHAR(30)
	, new_customer		VARCHAR(20)
	, region_no			VARCHAR(20)
	, region_name		VARCHAR(30)
	, region_type		VARCHAR(20)
	, city				VARCHAR(30)
	, state				VARCHAR(10)
	, reason_code		VARCHAR(10)
	, report_segment	VARCHAR(50)
)
DECLARE @TBL_LOST TABLE
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_type		VARCHAR(25)
	, service_sort		INT
	, service_date		DATETIME
	, service_week		INT
	, service_period	INT
	, service_year		INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
	, WO_no				VARCHAR(20)
	, Comp_no			VARCHAR(20)
	, Company			VARCHAR(30)
	, new_customer		VARCHAR(20)
	, region_no			VARCHAR(20)
	, region_name		VARCHAR(30)
	, region_type		VARCHAR(20)
	, city				VARCHAR(30)
	, state				VARCHAR(10)
	, reason_code		VARCHAR(10)
	, report_segment	VARCHAR(50)
)

DECLARE @TBL_BUDGET TABLE
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_type		VARCHAR(25)
	, service_sort		INT
	, service_date		DATETIME
	, service_week		INT
	, service_period	INT
	, service_year		INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
	, WO_no				VARCHAR(20)
	, Comp_no			VARCHAR(20)
	, Company			VARCHAR(30)
	, new_customer		VARCHAR(20)
	, region_no			VARCHAR(20)
	, region_name		VARCHAR(30)
	, region_type		VARCHAR(20)
	, city				VARCHAR(30)
	, state				VARCHAR(10)
	, reason_code		VARCHAR(10)
	, report_segment	VARCHAR(50)
)

DECLARE @TBL_VARIANCE TABLE
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, service_type		VARCHAR(25)
	, service_sort		INT
	, service_date		DATETIME
	, service_week		INT
	, service_period	INT
	, service_year		INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
	, WO_no				VARCHAR(20)
	, Comp_no			VARCHAR(20)
	, Company			VARCHAR(30)
	, new_customer		VARCHAR(20)
	, region_no			VARCHAR(20)
	, region_name		VARCHAR(30)
	, region_type		VARCHAR(20)
	, city				VARCHAR(30)
	, state				VARCHAR(10)
	, reason_code		VARCHAR(10)
	, report_segment	VARCHAR(50)
)

INSERT INTO @TBL_TEMP
	SELECT	plan_value			
			, service_type		
			, service_sort		
			, service_date		
			, service_week		
			, service_period
			, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END AS service_year
			, WO_Status	
			, COALESCE(RPR_revenue, 0) AS RPR_revenue		
			, WO_no				
			, Comp_no			
			, Company			
			, new_customer		
			, region_no			
			, region_name		
			, region_type		
			, city				
			, state				
			, reason_code		
			, creation_date	
			, date_lost	
			, report_segment	
	FROM
	(
		SELECT	'ACTUAL' AS plan_value
				, WOH.service_type
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 200
					WHEN WOH.service_type = 'NESS' THEN 300
					WHEN WOH.service_type = 'CLEARANCE' THEN 400
					WHEN WOH.service_type = 'PROSVCS' THEN 1000
					WHEN WOH.service_type = 'DATASVCS' THEN 2000
					WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
				, S.Service_Date
				, DATEPART( wk, S.Service_Date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
				, S.WO_Status

				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue

				-- Changed to where Clearance revenue for all service types (including MMP) is separated out WHD ticket #34732
				-- , dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_revenue
				, WOH.No_ AS WO_no
				, CON.[Company No_] AS Comp_no 
				, CON.[Company Name] AS Company
				, WOH.[New Customer] AS new_customer
				, WOH.region_no AS region_no
				, REG.name AS region_name
				, REG.type AS region_type
				, WOH.[Service City] AS city
				, WOH.[Service State] AS state
				, WOH.[Reason Code] AS reason_code
				, WOH.[Creation Date] AS creation_date
 				, NULLIF(WOH.date_lost, '1/1/1753') AS date_lost
				, REG.type AS report_segment
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
			LEFT OUTER JOIN	EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND (WOH.service_type IN (@PARM_services) OR 'ALL' IN (@PARM_services))
			AND (@PARM_company IS NULL OR CON.[Company No_] = @PARM_company)
			AND  S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED')
			--AND S.WO_Status = 'LOST'
	) T
	
IF 'CLEARANCE' in (@PARM_services)
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	plan_value
				, service_type
				, service_sort
				, service_date
				, service_week
				, service_period
				, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END AS service_year
				, WO_Status
				, COALESCE(RPR_revenue, 0) AS RPR_revenue
				, WO_no
				, Comp_no 
				, Company
				, new_customer
				, region_no
				, region_name
				, region_type
				, city
				, state
				, reason_code
				, creation_date
				, date_lost
				, report_segment

			FROM
			(
				SELECT	'ACTUAL'		AS plan_value
						, 'CLEARANCE'	AS service_type
						, 400			AS service_sort
						, S.Service_Date
						, DATEPART( wk, S.Service_Date) AS service_week
						, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
						, S.WO_Status
						, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
						, WOH.No_ AS WO_no
						, CON.[Company No_] AS Comp_no 
						, CON.[Company Name] AS Company
						, WOH.[New Customer] AS new_customer
						, WOH.region_no AS region_no
						, REG.name AS region_name
						, REG.type AS region_type
						, WOH.[Service City] AS city
						, WOH.[Service State] AS state
						, WOH.[Reason Code] AS reason_code
						, WOH.[Creation Date] AS creation_date
 						, NULLIF(WOH.date_lost, '1/1/1753') AS date_lost
						, REG.type AS report_segment
				FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
					LEFT OUTER JOIN	EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
				WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
					AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
					AND (@PARM_company IS NULL OR CON.[Company No_] = @PARM_company)
					AND  S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED')
					--AND S.WO_Status = 'LOST'

				-- Changed to where Clearance revenue for all service types (including MMP) is separated out WHD ticket #34732
				--WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				--	AND (@PARM_company IS NULL OR CON.[Company No_] = @PARM_company)
				--	AND  S.WO_Status NOT IN ('CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED')
		) AS WOClear
END

--SELECT * FROM @TBL_TEMP

-- Base Revenue
INSERT INTO @TBL_BASE
	SELECT	1 as revenue_sort
			, 'PLAN' AS revenue_status
			, 2 as plan_sort
			, plan_value
			, service_type
			, service_sort
			, service_date
			, service_week
			, service_period
			, service_year
			, WO_revenue_status
			, RPR_revenue
			, WO_no
			, Comp_no 
			, Company
			, new_customer
			, region_no
			, region_name
			, region_type
			, city
			, state
			, reason_code
			, report_segment
	FROM @TBL_TEMP
	WHERE WO_revenue_status NOT IN ('LOST')
		AND NOT (WO_revenue_status = 'NEW' AND reason_code = 'BUDGET')

-- SELECT * FROM @TBL_BASE --WHERE WO_NO = '304331'

-- MIS New Revenue
INSERT INTO @TBL_NEW
	SELECT	2 as revenue_sort
			, 'NEW' AS revenue_status
			, 2 as plan_sort
			, plan_value
			, service_type
			, service_sort
			, service_date
			, service_week
			, service_period
			, service_year
			, WO_revenue_status
			, RPR_revenue
			, WO_no
			, Comp_no 
			, Company
			, new_customer
			, region_no
			, region_name
			, region_type
			, city
			, state
			, reason_code
			, report_segment
	FROM @TBL_TEMP
	WHERE creation_date >= DATEADD(yy, -2, service_date) -- Changed to Eliminated the Revenue Snapshot and find Facilties that had no service conducted the previous 2 years- RKF- 1/29/2014
		--AND (creation_date >= @PARM_lostafter OR @PARM_lostafter IS NULL)  -- Changed to New Revenue Snapshot - RKF- 1/2/2014
		AND WO_revenue_status NOT IN ('LOST')
		AND new_customer = 'NEW'

--SELECT * FROM @TBL_NEW

-- LOST Revenue
INSERT INTO @TBL_LOST
	SELECT	3 as revenue_sort
			, 'LOST' AS revenue_status
			, 2 as plan_sort
			, plan_value
			, service_type
			, service_sort
			, service_date
			, service_week
			, service_period
			, service_year
			, WO_revenue_status
			, ( - RPR_revenue) AS RPR_revenue
			, WO_no
			, Comp_no 
			, Company
			, new_customer
			, region_no
			, region_name
			, region_type
			, city
			, state
			, reason_code
			, report_segment
	FROM @TBL_TEMP
	WHERE (date_lost >= @PARM_lostafter OR @PARM_lostafter IS NULL)   -- Changed to Lost Revenue Snapshot - RKF- 1/2/2014
		AND WO_revenue_status = 'LOST'
		AND new_customer <> 'NEW'
		AND reason_code COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT * FROM dbo.uv_NAV_CON_Variance)

--SELECT * FROM @TBL_LOST

IF @PARM_company IS NULL
BEGIN
	INSERT INTO @TBL_BUDGET
		-- AUDIO plan/new/lost data
		SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
					WHEN entry_type = 'NEW' THEN 2 
					WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
				, entry_type AS revenue_status
				, 1 as plan_sort
				, 'BUDGET' AS plan_value
				, 'AUDIO'	AS service_type	
				, 100 AS service_sort
				, date as service_date
				, DATEPART( wk, date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(date) AS service_period
				, dbo.uf_NAV_AccountingPeriodYear(date) AS service_year
				, 'PLAN' AS WO_revenue_status
				, (- rev_audioday) AS RPR_revenue
				, @PARM_plan AS WO_no
				, NULL AS Comp_no 
				, NULL AS Company
				, CASE WHEN (CHARINDEX('NEW', entry_type) = 0) THEN 'EXISTING' ELSE 'NEW' END AS new_customer
				, NULL AS region_no
				, NULL AS region_name
				, NULL AS region_type
				, NULL AS city
				, NULL AS state
				, NULL AS reason_code
				, NULL AS report_segment
		FROM dbo.uf_NAV_RPR_Calendar(@PARM_START, @PARM_STOP, @PARM_plan, NULL)
		WHERE ('ALL' in (@PARM_services) OR 'AUDIO' IN (@PARM_services))

		UNION ALL
		SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
					WHEN entry_type = 'NEW' THEN 2 
					WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
				, entry_type AS revenue_status
				, 1 as plan_sort
				, 'BUDGET' AS plan_value
				, 'MMP'	AS service_type	
				, 200 AS service_sort
				, date as service_date
				, DATEPART( wk, date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(date) AS service_period
				, dbo.uf_NAV_AccountingPeriodYear(date) AS service_year
				, 'PLAN' AS WO_revenue_status
				, (- rev_mmpday) AS RPR_revenue
				, @PARM_plan AS WO_no
				, NULL AS Comp_no 
				, NULL AS Company
				, CASE WHEN (CHARINDEX('NEW', entry_type) = 0) THEN 'EXISTING' ELSE 'NEW' END AS new_customer
				, NULL AS region_no
				, NULL AS region_name
				, NULL AS region_type
				, NULL AS city
				, NULL AS state
				, NULL AS reason_code
				, NULL AS report_segment
		FROM dbo.uf_NAV_RPR_Calendar(@PARM_START, @PARM_STOP, @PARM_plan, NULL)
		WHERE ('ALL' in (@PARM_services) OR 'MMP' IN (@PARM_services))

		UNION ALL
		-- NESS plan/new/lost data
		SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
					WHEN entry_type = 'NEW' THEN 2 
					WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
				, entry_type AS revenue_status
				, 1 as plan_sort
				, 'BUDGET' AS plan_value
				, 'NESS'	AS service_type	
				, 300 AS service_sort
				, date as service_date
				, DATEPART( wk, date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(date) AS service_period
				, dbo.uf_NAV_AccountingPeriodYear(date) AS service_year
				, 'PLAN' AS WO_revenue_status
				, (- rev_nessday) AS RPR_revenue
				, @PARM_plan AS WO_no
				, NULL AS Comp_no 
				, NULL AS Company
				, CASE WHEN (CHARINDEX('NEW', entry_type) = 0) THEN 'EXISTING' ELSE 'NEW' END AS new_customer
				, NULL AS region_no
				, NULL AS region_name
				, NULL AS region_type
				, NULL AS city
				, NULL AS state
				, NULL AS reason_code
				, NULL AS report_segment
		FROM dbo.uf_NAV_RPR_Calendar(@PARM_START, @PARM_STOP, @PARM_plan, NULL)
		WHERE ('ALL' in (@PARM_services) OR 'NESS' IN (@PARM_services))

		UNION ALL
		-- CLEARANCE plan/new/lost data
		SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
					WHEN entry_type = 'NEW' THEN 2 
					WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
				, entry_type AS revenue_status
				, 1 as plan_sort
				, 'BUDGET' AS plan_value
				, 'CLEARANCE'	AS service_type	
				, 400 AS service_sort
				, date as service_date
				, DATEPART( wk, date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(date) AS service_period
				, dbo.uf_NAV_AccountingPeriodYear(date) AS service_year
				, 'PLAN' AS WO_revenue_status
				, (- rev_clearanceday) AS RPR_revenue
				, @PARM_plan AS WO_no
				, NULL AS Comp_no 
				, NULL AS Company
				, CASE WHEN (CHARINDEX('NEW', entry_type) = 0) THEN 'EXISTING' ELSE 'NEW' END AS new_customer
				, NULL AS region_no
				, NULL AS region_name
				, NULL AS region_type
				, NULL AS city
				, NULL AS state
				, NULL AS reason_code
				, NULL AS report_segment
		FROM dbo.uf_NAV_RPR_Calendar(@PARM_START, @PARM_STOP, @PARM_plan, NULL)
		WHERE ('ALL' in (@PARM_services) OR 'CLEARANCE' IN (@PARM_services))

		UNION ALL
		-- PROSVCS plan/new/lost data
		SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
					WHEN entry_type = 'NEW' THEN 2 
					WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
				, entry_type AS revenue_status
				, 1 as plan_sort
				, 'BUDGET' AS plan_value
				, 'PROSVCS'	AS service_type	
				, 1000 AS service_sort
				, date as service_date
				, DATEPART( wk, date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(date) AS service_period
				, dbo.uf_NAV_AccountingPeriodYear(date) AS service_year
				, 'PLAN' AS WO_revenue_status
				, (- rev_prosvcsday) AS RPR_revenue
				, @PARM_plan AS WO_no
				, NULL AS Comp_no 
				, NULL AS Company
				, CASE WHEN (CHARINDEX('NEW', entry_type) = 0) THEN 'EXISTING' ELSE 'NEW' END AS new_customer
				, NULL AS region_no
				, NULL AS region_name
				, NULL AS region_type
				, NULL AS city
				, NULL AS state
				, NULL AS reason_code
				, NULL AS report_segment
		FROM dbo.uf_NAV_RPR_Calendar(@PARM_START, @PARM_STOP, @PARM_plan, NULL)
		WHERE ('ALL' in (@PARM_services) OR 'PROSVCS' IN (@PARM_services))

		UNION ALL
		-- DATASVCS plan/new/lost data
		SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
					WHEN entry_type = 'NEW' THEN 2 
					WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
				, entry_type AS revenue_status
				, 1 as plan_sort
				, 'BUDGET' AS plan_value
				, 'DATASVCS'	AS service_type	
				, 2000 AS service_sort
				, date as service_date
				, DATEPART( wk, date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(date) AS service_period
				, dbo.uf_NAV_AccountingPeriodYear(date) AS service_year
				, 'PLAN' AS WO_revenue_status
				, (- rev_datasvcsday) AS RPR_revenue
				, @PARM_plan AS WO_no
				, NULL AS Comp_no 
				, NULL AS Company
				, CASE WHEN (CHARINDEX('NEW', entry_type) = 0) THEN 'EXISTING' ELSE 'NEW' END AS new_customer
				, NULL AS region_no
				, NULL AS region_name
				, NULL AS region_type
				, NULL AS city
				, NULL AS state
				, NULL AS reason_code
				, NULL AS report_segment
		FROM dbo.uf_NAV_RPR_Calendar(@PARM_START, @PARM_STOP, @PARM_plan, NULL)
		WHERE ('ALL' in (@PARM_services) OR 'DATASVCS' IN (@PARM_services))

		UNION ALL
		-- OTHER plan/new/lost data
		SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
					WHEN entry_type = 'NEW' THEN 2 
					WHEN entry_type = 'LOST' THEN 3 END as revenue_sort
				, entry_type AS revenue_status
				, 1 as plan_sort
				, 'BUDGET' AS plan_value
				, 'OTHER'	AS service_type	
				, 3000 AS service_sort
				, date as service_date
				, DATEPART( wk, date) AS service_week
				, dbo.uf_NAV_AccountingPeriodNo(date) AS service_period
				, dbo.uf_NAV_AccountingPeriodYear(date) AS service_year
				, 'PLAN' AS WO_revenue_status
				, (- rev_otherday) AS RPR_revenue
				, @PARM_plan AS WO_no
				, NULL AS Comp_no 
				, NULL AS Company
				, CASE WHEN (CHARINDEX('NEW', entry_type) = 0) THEN 'EXISTING' ELSE 'NEW' END AS new_customer
				, NULL AS region_no
				, NULL AS region_name
				, NULL AS region_type
				, NULL AS city
				, NULL AS state
				, NULL AS reason_code
				, NULL AS report_segment
		FROM dbo.uf_NAV_RPR_Calendar(@PARM_START, @PARM_STOP, @PARM_plan, NULL)
		WHERE ('ALL' in (@PARM_services) OR 'OTHER' IN (@PARM_services))
END
--SELECT * FROM @TBL_PLAN WHERE revenue_sort = 1 ORDER BY service_period, service_week

INSERT INTO @TBL_VARIANCE
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, P.service_type	
			, P.service_sort
			, NULL AS service_date		
			, NULL AS service_week		
			, P.service_period	
			, P.service_year		
			, NULL AS WO_revenue_status	
			, COALESCE(B.RPR_revenue, 0) + P.RPR_revenue AS RPR_revenue
			, NULL AS WO_no				
			, NULL AS Comp_no			
			, NULL AS Company			
			, NULL AS new_customer		
			, NULL AS region_no			
			, NULL AS region_name		
			, NULL AS region_type		
			, NULL AS city				
			, NULL AS state				
			, NULL AS reason_code		
			, NULL AS report_segment	
	FROM @TBL_BUDGET P
		LEFT OUTER JOIN
			(
				SELECT	revenue_sort
						, service_sort
						, service_year
						, service_period
						, COALESCE(SUM(RPR_revenue), 0) AS RPR_revenue
				FROM @TBL_BASE 
				GROUP BY revenue_sort
						 , service_sort
						 , service_year
						 , service_period
			) B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
	WHERE P.revenue_sort = 1

	UNION ALL
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, P.service_type	
			, P.service_sort
			, NULL AS service_date		
			, NULL AS service_week		
			, P.service_period	
			, P.service_year		
			, NULL AS WO_revenue_status	
			, COALESCE(B.RPR_revenue, 0) + P.RPR_revenue AS RPR_revenue
			, NULL AS WO_no				
			, NULL AS Comp_no			
			, NULL AS Company			
			, NULL AS new_customer		
			, NULL AS region_no			
			, NULL AS region_name		
			, NULL AS region_type		
			, NULL AS city				
			, NULL AS state				
			, NULL AS reason_code		
			, NULL AS report_segment	
	FROM @TBL_BUDGET P
		LEFT OUTER JOIN
			(
				SELECT	revenue_sort
						, service_sort
						, service_year
						, service_period
						, COALESCE(SUM(RPR_revenue), 0) AS RPR_revenue
				FROM @TBL_NEW
				GROUP BY revenue_sort
						 , service_sort
						 , service_year
						 , service_period
			) B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
	WHERE P.revenue_sort = 2
--		AND B.plan_sort = 2

	UNION ALL
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, P.service_type	
			, P.service_sort
			, NULL AS service_date		
			, NULL AS service_week		
			, P.service_period	
			, P.service_year		
			, NULL AS WO_revenue_status	
			, COALESCE(B.RPR_revenue, 0) + P.RPR_revenue AS RPR_revenue
			, NULL AS WO_no				
			, NULL AS Comp_no			
			, NULL AS Company			
			, NULL AS new_customer		
			, NULL AS region_no			
			, NULL AS region_name		
			, NULL AS region_type		
			, NULL AS city				
			, NULL AS state				
			, NULL AS reason_code		
			, NULL AS report_segment	
	FROM @TBL_BUDGET P
		LEFT OUTER JOIN
			(
				SELECT	revenue_sort
						, service_sort
						, service_year
						, service_period
						, COALESCE(SUM(RPR_revenue), 0) AS RPR_revenue
				FROM @TBL_LOST
				GROUP BY revenue_sort
						 , service_sort
						 , service_year
						 , service_period
			) B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
	WHERE P.revenue_sort = 3

SELECT *
FROM
(
	SELECT * FROM @TBL_BASE
	UNION ALL
	SELECT * FROM @TBL_NEW
	UNION ALL
	SELECT * FROM @TBL_LOST
	UNION ALL
	SELECT * FROM @TBL_BUDGET
	UNION ALL
	SELECT * FROM @TBL_VARIANCE
) T
--WHERE revenue_sort = 3
ORDER BY revenue_sort, plan_sort, service_sort, service_period
