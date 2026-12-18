DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_PLAN		VARCHAR(20)
DECLARE @PARM_LostAfter	DATETIME
DECLARE @PARM_Services	VARCHAR(20)

SET @PARM_START		= '2/26/2017'
SET @PARM_STOP		= '4/1/2017'
SET @PARM_plan		= '2017_PLAN'
SET @PARM_LostAfter = '10/12/2016'
SET @PARM_Services	= 'AUDIO'

IF OBJECT_ID('tempdb..#TBL_DTE') IS NOT NULL
    DROP TABLE #TBL_DTE

CREATE TABLE #TBL_DTE
(
	Revenue_Sort	INT
	, Service_Date	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
    DROP TABLE #TBL_PLAN

CREATE TABLE #TBL_PLAN
(
	Revenue_Status		VARCHAR(25)
	, Service_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Revenue_Status	VARCHAR(25)
	, Service_Type	VARCHAR(25)
	, Service_Date	DATETIME
	, RPR_revenue	DEC(30, 2)
)


;WITH CTE
AS
(
	SELECT	@PARM_START AS Service_Date
	UNION ALL
	SELECT	DATEADD(DAY, 1, Service_Date) AS Service_Date
	FROM CTE
	WHERE DATEADD(DAY, 1, Service_Date) <= @PARM_STOP
)

INSERT INTO #TBL_DTE
	SELECT	C.Revenue_Sort
			, CTE.Service_Date 
	FROM CTE
		CROSS JOIN
			(
				SELECT 1 AS Revenue_Sort
				UNION ALL
				SELECT 2 AS Revenue_Sort
				UNION ALL
				SELECT 3 AS Revenue_Sort
			) C

 --select * from #TBL_DTE

INSERT INTO #TBL_PLAN
	SELECT	Revenue_Status
			, Service_Type	 
			, Service_Year
			, Service_Period
			, RPR_Revenue
	FROM
	(
		SELECT	Revenue_Status
				, CASE Budget_Item
					WHEN 'rev_audio'		THEN 'AUDIO'										
					WHEN 'rev_mmp'			THEN 'MMP'										
					WHEN 'rev_ness'			THEN 'NESS'										
					WHEN 'rev_clearance'	THEN 'CLEARANCE'										
					WHEN 'rev_prosvcs'		THEN 'PROSVCS'										
					WHEN 'rev_dataservices' THEN 'DATASVCS'										
					WHEN 'rev_other'		THEN 'OTHER'										
					END AS Service_Type	 
				, Service_Year
				, Service_Period
				, RPR_revenue AS RPR_Revenue
		FROM
		(
			SELECT 	entry_type	AS Revenue_Status
					, 'BUDGET'	AS Plan_Value
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date)	AS Service_Year
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date)		AS Service_Period
					, rev_audio		
					, rev_mmp			
					, rev_ness			
					, rev_clearance	
					, rev_dataservices	
					, rev_prosvcs		
					, rev_other		
			FROM dbo.Examinetics$EXM_Budget_NEW
			WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
				AND plan_type = @PARM_PLAN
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
	WHERE ('ALL' in (@PARM_Services) OR service_type in (@PARM_Services))

--select * from #TBL_PLAN

INSERT INTO #TBL_TEMP
	SELECT	CASE D.Revenue_Sort
				WHEN 1 THEN 'PLAN'
				WHEN 2 THEN 'NEW'
				WHEN 3 THEN 'LOST' END AS Revenue_Status
			, CASE	WHEN 'AUDIO' IN (@PARM_services)	THEN 'AUDIO'
					WHEN 'MMP' IN (@PARM_services)		THEN 'MMP'
					WHEN 'NESS' IN (@PARM_services)		THEN 'NESS'
					WHEN 'CLEARANCE' IN (@PARM_services) THEN 'CLEARANCE'
					WHEN 'PROSVCS' IN (@PARM_services)	THEN 'PROSVCS'
					WHEN 'DATASVCS' IN (@PARM_services) THEN 'DATASVCS'
					WHEN 'OTHER' IN (@PARM_services)	THEN 'OTHER' END AS Service_Type
			, D.Service_Date
			, COALESCE(CASE WHEN D.revenue_sort = 3 THEN SUM(- X.RPR_revenue) ELSE SUM(X.RPR_revenue) END, 0) AS RPR_revenue
	FROM #TBL_DTE D
		LEFT OUTER JOIN 
			(
				SELECT	CASE WHEN S.WO_Status = 'LOST' THEN 3
							WHEN WOH.[New Customer] = 'NEW' THEN 2
							ELSE 1 END AS revenue_sort
						, WOH.service_type AS Service_Type
						, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS service_year
						, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
						, S.Service_Date
						, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
							THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
							ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
					AND service_type in (@PARM_services)
					AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED')
			) X ON X.revenue_sort = D.revenue_sort
				AND X.Service_Date = D.Service_Date
	GROUP BY D.revenue_sort	
			, X.service_type	
			, X.service_year	
			, X.service_period
			, D.Service_Date

--SELECT * FROM #TBL_PLAN

--SELECT * FROM #TBL_TEMP where Revenue_Status = 'plan' ORDER BY Service_Date

SELECT	T.Service_Type	
		, T.Revenue_Status
		, T.Service_Date	
		, SUM(T.RPR_revenue) OVER (PARTITION BY T.Revenue_Status ORDER BY T.Service_Date) AS RPR_revenue
		, P.RPR_revenue AS Budget
FROM #TBL_TEMP T
	INNER JOIN #TBL_PLAN P ON P.Revenue_Status = T.Revenue_Status
	
ORDER BY T.Revenue_Status DESC
		, T.Service_Date 

