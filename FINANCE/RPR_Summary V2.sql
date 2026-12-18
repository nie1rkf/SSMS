DECLARE @PARM_start		DATETIME
DECLARE @PARM_stop		DATETIME
DECLARE @PARM_plan		VARCHAR(20)
DECLARE @PARM_services	VARCHAR(20)
DECLARE @PARM_lostafter DATETIME

SET @PARM_start		= '2020-12-27 00:00:00.000'
SET @PARM_stop		= '2022-01-01 00:00:00.000'
SET @PARM_plan		= '2021_PLAN'
SET @PARM_services	= 'PROSVCS'
SET @PARM_lostafter = '10/29/2019'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	plan_value			VARCHAR(25)
	, WO_Source			VARCHAR(20)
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
	, Source			VARCHAR(20)
	, RPR_revenue		DEC(30, 2)
	, WO_No				VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_BASE') IS NOT NULL
    DROP TABLE #TBL_BASE

CREATE TABLE #TBL_BASE
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, WO_Source_Sort	INT
	, WO_Source			VARCHAR(20)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_NEW') IS NOT NULL
    DROP TABLE #TBL_NEW

CREATE TABLE #TBL_NEW
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, WO_Source_Sort	INT
	, WO_Source			VARCHAR(20)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_LOST') IS NOT NULL
    DROP TABLE #TBL_LOST

CREATE TABLE #TBL_LOST
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, WO_Source_Sort	INT
	, WO_Source			VARCHAR(20)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
    DROP TABLE #TBL_PLAN

CREATE TABLE #TBL_PLAN
(
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, WO_Source_Sort	INT
	, WO_Source			VARCHAR(20)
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
	revenue_sort		INT
	, revenue_status	VARCHAR(25)
	, plan_sort			INT
	, plan_value		VARCHAR(25)
	, WO_Source_Sort	INT
	, WO_Source			VARCHAR(20)
	, service_sort		INT
	, service_type		VARCHAR(25)
	, service_year		INT
	, service_period	INT
	, RPR_revenue		DEC(30, 2)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_COVID_BUDGET'))
DROP TABLE #TBL_COVID_BUDGET;

CREATE TABLE #TBL_COVID_BUDGET
(
	revenue_sort		INT
	, revenue_status	VARCHAR(5)
	, service_year		INT
	, service_period	INT
	, rev_covid			DEC(30, 2)
)
--========================================================================================================
-- COVID Temporary Budget numbers for 1Q 2021
--========================================================================================================
INSERT INTO #TBL_COVID_BUDGET
	VALUES	(1, 'PLAN', 2021, 1, 950500)
			, (1, 'PLAN', 2021, 2, 780400)
			, (1, 'PLAN', 2021, 3, 950500)
			, (1, 'PLAN', 2021, 4, 50000)
			, (2, 'NEW', 2021, 1, 950500)
			, (2, 'NEW', 2021, 2, 780400)
			, (2, 'NEW', 2021, 3, 950500)
			, (2, 'NEW', 2021, 4, 50000)
--========================================================================================================

--SELECT * FROM dbo.Examinetics$Option_Settings WHERE type = 'SVCTYPE' ORDER BY option_index

INSERT INTO #TBL_TEMP
	SELECT	plan_value
			, WO_Source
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
			, Source
			, RPR_revenue
			, WO_No
	FROM
	(
		SELECT	'ACTUAL' AS plan_value
				, WOH.Source AS WO_Source
				, CASE WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 'MMP' ELSE WOH.service_type END AS service_type
				, CASE	WHEN WOH.service_type = 'AUDIO'				THEN 100
						WHEN WOH.service_type = 'COVID'				THEN 150
						WHEN WOH.service_type IN ('MMP', 'XRAY')	THEN 200
						WHEN WOH.service_type = 'NESS'				THEN 300
						WHEN WOH.service_type = 'CLEARANCE'			THEN 400
						WHEN WOH.service_type = 'COTTON DUST'		THEN 500
						WHEN WOH.service_type = 'PROSVCS'			THEN 1000
						WHEN WOH.service_type = 'DATASVCS'			THEN 2000
						WHEN WOH.service_type = 'OTHER'				THEN 3000 END AS service_sort
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
				, S.Service_Date
				, S.WO_Status
				, WOH.[Reason Code] AS reason_code
				, WOH.[New Customer] AS new_customer
				, WOH.[Creation Date] AS creation_date
				, MIS_Reports.dbo.uf_NAV_DateClean(WOH.date_lost) AS date_lost
				, WOH.Source
				, CASE WHEN WOH.service_type IN ('AUDIO', 'COVID', 'NESS','DATASVCS','F','OTHER') 
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue

				-- Changed to where Clearance revenue for all service types (including MMP) is separated out WHD ticket #34732
				--, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_revenue
				, WOH.No_ AS WO_No
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			--AND service_type in (@PARM_services)
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED')
			AND C.[Company No_] NOT IN ('100001', '100010')
	) T
		
IF 'CLEARANCE' in (@PARM_services)
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	plan_value
				, WO_Source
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
				, Source
				, RPR_revenue
				, WO_No
		FROM
		(
			SELECT	'ACTUAL' AS plan_value
					, WOH.Source AS WO_Source
					, 'CLEARANCE' AS service_type
					, 400 AS service_sort
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
					, S.Service_Date
					, S.WO_Status
					, WOH.[Reason Code] AS reason_code
					, WOH.[New Customer] AS new_customer
					, WOH.[Creation Date] AS creation_date
					, MIS_Reports.dbo.uf_NAV_DateClean(WOH.date_lost) AS date_lost
					, WOH.Source
					, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
				, WOH.No_ AS WO_No
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			-- Changed to where Clearance revenue for all service types (including MMP) is separated out WHD ticket #34732
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				--AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')			
				AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED')
				AND C.[Company No_] NOT IN ('100001', '100010')
		) AS WOClear
END

--	SELECT * FROM #TBL_TEMP WHERE WO_revenue_status <> 'LOST' AND service_period = 11 order by wo_no

--SELECT * FROM #TBL_TEMP WHERE WO_No = '544599'

-- Base Revenue
INSERT INTO #TBL_BASE
	SELECT	1 as revenue_sort
			, 'PLAN' AS revenue_status
			, 2 as plan_sort
			, plan_value
			, 1 AS WO_Source_Sort
			, 'ALL' AS WO_Source
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE WO_revenue_status NOT IN ('LOST')
		AND reason_code NOT IN ('BUDGET')
	GROUP BY plan_value
			, service_sort
			, service_type
			, service_year
			, service_period

--SELECT * FROM #TBL_BASE

-- MIS New Revenue
INSERT INTO #TBL_NEW
	SELECT	2 as revenue_sort
			, 'NEW' AS revenue_status
			, 2 as plan_sort
			, plan_value
			, CASE WO_Source
				WHEN 'ENVIROMED' THEN 2
				WHEN 'OTG' THEN 3
				ELSE 1 END AS WO_Source_Sort
			, CASE WHEN WO_Source IN ('ENVIROMED', 'OTG') THEN WO_Source ELSE 'EXAMINETICS' END AS WO_Source
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE creation_date >= DATEADD(YEAR, -2, service_date)
		AND (creation_date >= @PARM_lostafter OR @PARM_lostafter IS NULL)  -- Changed to New Revenue Snapshot - RKF- 1/2/2014
		AND WO_revenue_status NOT IN ('LOST')
		AND new_customer IN ('NEW')
	GROUP BY plan_value
			, CASE WO_Source
				WHEN 'ENVIROMED' THEN 2
				WHEN 'OTG' THEN 3
				ELSE 1 END
			, CASE WHEN WO_Source IN ('ENVIROMED', 'OTG') THEN WO_Source ELSE 'EXAMINETICS' END
			, service_sort
			, service_type
			, service_year
			, service_period

--SELECT * FROM #TBL_NEW

-- LOST Revenue
INSERT INTO #TBL_LOST
	SELECT	3 as revenue_sort
			, 'LOST' AS revenue_status
			, 2 as plan_sort
			, plan_value
			, 1 AS WO_Source_Sort
			, 'ALL' AS WO_Source
			, service_sort
			, service_type
			, service_year
			, service_period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_TEMP
	WHERE (date_lost >= @PARM_lostafter OR @PARM_lostafter IS NULL)   -- Changed to Lost Revenue Snapshot - RKF- 1/2/2014
		AND WO_revenue_status IN ('LOST')
		AND (new_customer NOT IN ('NEW') 
			-- Added criteria in 2019 not to include ENVIROMED & OTG in NEW Customer
			OR (Source IN ('ENVIROMED', 'OTG') AND service_year > 2018))
		AND reason_code COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT CODE FROM MIS_Reports.dbo.uv_NAV_CON_Variance)
	GROUP BY plan_value
			, service_sort
			, service_type
			, service_year
			, service_period

--SELECT * FROM #TBL_LOST

INSERT INTO #TBL_PLAN
	SELECT	revenue_sort
			, revenue_status
			, plan_sort
			, plan_value
			, 1 AS WO_Source_Sort
			, 'ALL' AS WO_Source
			, service_sort	 
			, service_type	 
			, service_year
			, service_period
			, RPR_revenue
	FROM
	(
		SELECT	revenue_sort
				, revenue_status
				, plan_sort
				, plan_value
				, CASE Budget_Item
					WHEN 'rev_audio'		THEN 100
					WHEN 'rev_covid'		THEN 150
					WHEN 'rev_mmp'			THEN 200								
					WHEN 'rev_ness'			THEN 300						
					WHEN 'rev_clearance'	THEN 400										
					WHEN 'rev_prosvcs'		THEN 1000									
					WHEN 'rev_dataservices' THEN 2000									
					WHEN 'rev_other'		THEN 3000									
					END AS service_sort	 
				, CASE Budget_Item
					WHEN 'rev_audio'		THEN 'AUDIO'
					WHEN 'rev_covid'		THEN 'COVID'										
					WHEN 'rev_mmp'			THEN 'MMP'										
					WHEN 'rev_ness'			THEN 'NESS'										
					WHEN 'rev_clearance'	THEN 'CLEARANCE'										
					WHEN 'rev_prosvcs'		THEN 'PROSVCS'										
					WHEN 'rev_dataservices' THEN 'DATASVCS'										
					WHEN 'rev_other'		THEN 'OTHER'										
					END AS service_type	 
				, service_year
				, service_period
				, (- RPR_revenue) AS RPR_revenue
		FROM
		(
			SELECT	CASE WHEN entry_type = 'PLAN' THEN 1 
						WHEN entry_type = 'NEW' THEN 2 
						WHEN entry_type = 'LOST' THEN 3 END			AS revenue_sort
					, entry_type									AS revenue_status
					, 1												AS plan_sort
					, 'BUDGET'										AS plan_value
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date)	AS service_year
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date)		AS service_period
					, rev_audio
					, CONVERT(DEC(38, 20), 0) AS rev_covid
					, rev_mmp			
					, rev_ness			
					, rev_clearance	
					, rev_dataservices	
					, rev_prosvcs		
					, rev_other		
			FROM dbo.Examinetics$EXM_Budget_NEW
			WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
				AND plan_type = @PARM_plan
		) T
		UNPIVOT
		(
			RPR_revenue FOR Budget_Item IN 
					(rev_audio
					, rev_covid		
					, rev_mmp
					, rev_ness			
					, rev_clearance	
					, rev_dataservices
					, rev_prosvcs		
					, rev_other)
		) X
	) R
	--WHERE service_type in (@PARM_services)

UPDATE P
SET P.RPR_revenue = (- C.rev_covid)
FROM #TBL_PLAN P
	INNER JOIN #TBL_COVID_BUDGET C ON C.revenue_sort = P.revenue_sort
								AND C.revenue_status = P.revenue_status
								AND C.service_year = P.service_year
								AND C.service_period = P.service_period
WHERE P.service_type = 'COVID'

--	SELECT * FROM #TBL_PLAN

INSERT INTO #TBL_VARIANCE
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, 1 AS WO_Source_Sort
			, 'ALL' AS WO_Source
			, P.service_sort
			, P.service_type	
			, P.service_year
			, P.service_period
			, COALESCE(B.RPR_revenue, 0) + P.RPR_revenue AS RPR_revenue
	FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_BASE B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
	WHERE P.revenue_sort = 1

	UNION ALL
	SELECT	P.revenue_sort
			, P.revenue_status
			, 9 as plan_sort
			, 'VARIANCE' AS plan_value
			, 1 AS WO_Source_Sort
			, 'ALL' AS WO_Source
			, P.service_sort
			, P.service_type	
			, P.service_year
			, P.service_period
			, COALESCE(B.RPR_revenue, 0) + P.RPR_revenue AS RPR_revenue
	FROM #TBL_PLAN P
		LEFT OUTER JOIN 
			(
				SELECT	revenue_sort
						, service_sort
						, service_year
						, service_period
						, SUM(RPR_revenue) AS RPR_revenue
				FROM #TBL_NEW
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
			, 1 AS WO_Source_Sort
			, 'ALL' AS WO_Source
			, P.service_sort
			, P.service_type	
			, P.service_year
			, P.service_period
			, (COALESCE(B.RPR_revenue, 0) - P.RPR_revenue) * -1 AS RPR_revenue
	FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_LOST B ON B.revenue_sort = P.revenue_sort
									AND B.service_sort = P.service_sort
									AND B.service_year = P.service_year
									AND B.service_period = P.service_period
	WHERE P.revenue_sort = 3
--		AND B.plan_sort = 2

SELECT *
FROM
(
	SELECT * FROM #TBL_BASE
	UNION ALL
	SELECT * FROM #TBL_NEW
	UNION ALL
	SELECT * FROM #TBL_LOST
	UNION ALL
	SELECT * FROM #TBL_PLAN
	UNION ALL
	SELECT * FROM #TBL_VARIANCE
) T
where service_period = 9
ORDER BY revenue_sort
		, plan_sort
		, WO_Source_Sort
		, service_sort
		, service_period