
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_PLAN		VARCHAR(20)
DECLARE @PARM_SERVICES	VARCHAR(20)
DECLARE @PARM_LOSTAFTER	DATETIME

SET @PARM_START = '1/1/2017'
SET @PARM_STOP = '12/30/2017'
SET @PARM_PLAN = '2017_PLAN'
SET @PARM_SERVICES = 'AUDIO'
SET @PARM_LOSTAFTER = '10/12/2016'


IF OBJECT_ID('tempdb..#TBL_BUDGET') IS NOT NULL
    DROP TABLE #TBL_BUDGET

CREATE TABLE #TBL_BUDGET
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(20)
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Service_Date		DATETIME
	, WO_No				VARCHAR(20)
	, WO_Status			VARCHAR(25)
	, Reason_Code		VARCHAR(10)
	, New_Customer		VARCHAR(20)
	, Date_Lost			DATETIME
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_BOOKED') IS NOT NULL
    DROP TABLE #TBL_BOOKED

CREATE TABLE #TBL_BOOKED
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_REQUESTED') IS NOT NULL
    DROP TABLE #TBL_REQUESTED

CREATE TABLE #TBL_REQUESTED
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_SHORTFALL') IS NOT NULL
    DROP TABLE #TBL_SHORTFALL

CREATE TABLE #TBL_SHORTFALL
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_BACKLOG') IS NOT NULL
    DROP TABLE #TBL_BACKLOG

CREATE TABLE #TBL_BACKLOG
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_VARIANCE') IS NOT NULL
    DROP TABLE #TBL_VARIANCE

CREATE TABLE #TBL_VARIANCE
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_LOST') IS NOT NULL
    DROP TABLE #TBL_LOST

CREATE TABLE #TBL_LOST
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Revenue_Sort		INT
	, Revenue_Type		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Sort		INT
	, Service_Type		VARCHAR(25)
	, Plan_Type			VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

INSERT INTO #TBL_BUDGET
	SELECT	1 AS Revenue_Sort
			, 'BUDGET' AS Revenue_Type
			, Service_Year
			, Service_Period
			, CASE Service_Type
				WHEN 'AUDIO' THEN 100
				WHEN 'MMP' THEN 200 
				WHEN 'XRAY' THEN 200 END AS Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_Revenue
	FROM
	(
		SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date)	AS Service_Year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date)		AS Service_Period
				, entry_type AS Plan_Type
				, SUM(rev_audio) AS AUDIO	
				, SUM(rev_mmp) AS MMP			
		FROM dbo.Examinetics$EXM_Budget_NEW
		WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
			AND plan_type = @PARM_PLAN
			AND entry_type <> 'NEW'
		GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date)
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date)
				, entry_type
	) T
	UNPIVOT
	(
		RPR_Revenue FOR Service_Type IN ([AUDIO], [MMP])
	) X

--SELECT * FROM #TBL_BUDGET WHERE Service_Period = 3

INSERT INTO #TBL_TEMP
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Service_Year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Service_Period
			, CASE Service_Type
				WHEN 'AUDIO' THEN 100
				WHEN 'MMP' THEN 200 
				WHEN 'XRAY' THEN 200 END AS Service_Sort
			, WOH.service_type AS Service_Type
			, S.Service_Date
			, WOH.No_ AS WO_No
			, S.WO_Status
			, WOH.[Reason Code] AS Reason_Code
			, WOH.[New Customer]
			, CASE WHEN WOH.date_lost IS NOT NULL AND WOH.date_lost <> 1753 THEN WOH.date_lost END AS Date_Lost
			, CASE	WHEN WOH.Service_Type = 'AUDIO' 
					THEN ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON'), 0)
					ELSE ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 0) END AS RPR_revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND Service_Type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED')

--	select * from #TBL_TEMP where Service_Period = 1 AND WO_Status = 'LOST' and Service_Type = 'audio'

INSERT INTO #TBL_BOOKED
	SELECT	2 AS Revenue_Sort
			, 'BOOKED' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type
			, 'PLAN' AS Plan_Type
			, SUM(COALESCE(T.RPR_revenue, 0)) AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_TEMP T ON T.Service_Year = B.Service_Year
								AND T.Service_Period = B.Service_Period
								AND T.Service_Sort = B.Service_Sort
								AND T.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST')
	WHERE B.Plan_Type = 'PLAN'
	GROUP BY B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type

--SELECT * FROM #TBL_BOOKED

INSERT INTO #TBL_REQUESTED
	SELECT	3 AS Revenue_Sort
			, 'REQUESTED' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type
			, 'PLAN' AS Plan_Type
			, SUM(COALESCE(T.RPR_revenue, 0)) AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_TEMP T ON T.Service_Year = B.Service_Year
								AND T.Service_Period = B.Service_Period
								AND T.Service_Sort = B.Service_Sort
								AND T.WO_Status IN ('REQUESTED', 'VERBAL')
	WHERE B.Plan_Type = 'PLAN'
	GROUP BY B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type

--SELECT * FROM #TBL_REQUESTED

INSERT INTO #TBL_SHORTFALL
	SELECT	4 AS Revenue_Sort
			, 'SHORT FALL' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type	
			, 'PLAN' AS Plan_Type
			, COALESCE(-B.RPR_revenue, 0) + COALESCE(X.RPR_revenue, 0) AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN 
			(
				SELECT	Service_Year
						, Service_Period
						, Service_Sort
						, SUM(RPR_revenue) AS RPR_revenue
				FROM
				(				
					SELECT	Service_Year
							, Service_Period
							, Service_Sort
							, RPR_revenue
					FROM #TBL_BOOKED

					UNION ALL
					SELECT	Service_Year
							, Service_Period
							, Service_Sort
							, RPR_revenue
					FROM #TBL_REQUESTED
				) P
				GROUP BY Service_Year
						, Service_Period
						, Service_Sort
			) X ON X.Service_Year = B.Service_Year
				AND X.Service_Period = B.Service_Period
				AND X.Service_Sort = B.Service_Sort
	WHERE B.Plan_Type = 'PLAN'

INSERT INTO #TBL_BACKLOG
	SELECT	5 AS Revenue_Sort
			, 'BL EXISTING' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type
			, 'PLAN' AS Plan_Type
			, SUM(COALESCE(T.RPR_revenue, 0)) AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_TEMP T ON T.Service_Year = B.Service_Year
								AND T.Service_Period = B.Service_Period
								AND T.Service_Sort = B.Service_Sort
								AND T.WO_Status = 'OPEN'
	WHERE B.Plan_Type = 'PLAN'
		AND T.New_Customer = 'EXISTING'
	GROUP BY B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type

	UNION ALL
	SELECT	6 AS Revenue_Sort
			, 'BL NEW' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type
			, 'PLAN' AS Plan_Type
			, SUM(COALESCE(T.RPR_revenue, 0)) AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_TEMP T ON T.Service_Year = B.Service_Year
								AND T.Service_Period = B.Service_Period
								AND T.Service_Sort = B.Service_Sort
								AND T.WO_Status = 'OPEN'
	WHERE B.Plan_Type = 'PLAN'
		AND T.New_Customer = 'NEW'
	GROUP BY B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type

	UNION ALL
	SELECT	7 AS Revenue_Sort
			, 'BACKLOG TOTAL' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type
			, 'PLAN' AS Plan_Type
			, SUM(COALESCE(T.RPR_revenue, 0)) AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_TEMP T ON T.Service_Year = B.Service_Year
								AND T.Service_Period = B.Service_Period
								AND T.Service_Sort = B.Service_Sort
								AND T.WO_Status = 'OPEN'
	WHERE B.Plan_Type = 'PLAN'
	GROUP BY B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type

INSERT INTO #TBL_LOST
	SELECT	8 AS Revenue_Sort
			, 'PROJ LOST' AS Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, 'LOST' AS Plan_Type
			, SUM(COALESCE(RPR_revenue, 0)) AS RPR_revenue
	FROM #TBL_BUDGET
	WHERE Plan_Type = 'LOST'
	GROUP BY Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
	
	UNION ALL
	SELECT	9 AS Revenue_Sort
			, 'ACT LOST (Adj)' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type
			, 'LOST' AS Plan_Type
			, SUM(COALESCE(-T.RPR_revenue, 0)) 
				-- Lost Business from SWA and Tyson that needs taken out of Actual LOST since it was not projected in the Budget
				+ CASE B.Service_Period
					WHEN 3 THEN 147340
					WHEN 4 THEN 38120
					WHEN 5 THEN 43400
					ELSE 0 END 	AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_TEMP T ON T.Service_Year = B.Service_Year
								AND T.Service_Period = B.Service_Period
								AND T.Service_Sort = B.Service_Sort
								AND T.WO_Status = 'LOST'
								AND (T.date_lost >= @PARM_LOSTAFTER OR @PARM_LOSTAFTER IS NULL)
								AND reason_code COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT * FROM MIS_Reports.dbo.uv_NAV_CON_Variance)
								AND T.New_Customer <> 'NEW'
	WHERE B.Plan_Type = 'LOST'
	GROUP BY B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type
			, T.New_Customer

INSERT INTO #TBL_LOST
	SELECT	10 AS Revenue_Sort
			, 'VAR LOST' AS Revenue_Type
			, A.Service_Year
			, A.Service_Period
			, A.Service_Sort
			, A.Service_Type
			, A.Plan_Type
			, B.RPR_revenue - A.RPR_revenue AS RPR_revenue
	FROM #TBL_LOST A
		INNER JOIN #TBL_LOST B ON B.Service_Year = A.Service_Year
							AND B.Service_Period = A.Service_Period
							AND B.Service_Sort = A.Service_Sort
							AND B.Revenue_Sort = 6
	WHERE A.Revenue_Sort = 7

INSERT INTO #TBL_VARIANCE
	SELECT	11 AS Revenue_Sort
			, 'SHORT\BL\LOST' AS Revenue_Type
			, B.Service_Year
			, B.Service_Period
			, B.Service_Sort
			, B.Service_Type	
			, 'PLAN' AS Plan_Type
			, COALESCE(B.RPR_revenue, 0) + COALESCE(L.RPR_revenue, 0) + COALESCE(X.RPR_revenue, 0) AS RPR_revenue
	FROM #TBL_SHORTFALL B
		INNER JOIN 
			(
				SELECT	Service_Year
						, Service_Period
						, Service_Sort
						, SUM(RPR_revenue) AS RPR_revenue
				FROM #TBL_LOST
				WHERE Revenue_Sort = 8
				GROUP BY Service_Year
						, Service_Period
						, Service_Sort
			) L ON L.Service_Year = B.Service_Year
				AND L.Service_Period = B.Service_Period
				AND L.Service_Sort = B.Service_Sort
		LEFT OUTER JOIN 
			(
				SELECT	Service_Year
						, Service_Period
						, Service_Sort
						, SUM(RPR_revenue) AS RPR_revenue
				FROM #TBL_BACKLOG
				GROUP BY Service_Year
						, Service_Period
						, Service_Sort
			) X ON X.Service_Year = B.Service_Year
				AND X.Service_Period = B.Service_Period
				AND X.Service_Sort = B.Service_Sort
	WHERE B.Plan_Type = 'PLAN'

INSERT INTO #TBL_FINAL
	SELECT	Revenue_Sort
			, Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_revenue
	FROM #TBL_BUDGET
	WHERE Plan_Type = 'PLAN'

	UNION ALL
	SELECT	Revenue_Sort
			, Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_revenue
	FROM #TBL_BOOKED

	UNION ALL
	SELECT	Revenue_Sort
			, Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_revenue
	FROM #TBL_REQUESTED

	UNION ALL
	SELECT	Revenue_Sort
			, Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_revenue
	FROM #TBL_SHORTFALL

	UNION ALL
	SELECT	Revenue_Sort
			, Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_revenue
	FROM #TBL_BACKLOG

	UNION ALL
	SELECT	Revenue_Sort
			, Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_revenue
	FROM #TBL_VARIANCE

	UNION ALL
	SELECT	Revenue_Sort
			, Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, RPR_revenue
	FROM #TBL_LOST

	UNION ALL
	SELECT	12 AS Revenue_Sort
			, 'CUML SHORT\BL\LOST' AS Revenue_Type
			, Service_Year
			, Service_Period
			, Service_Sort
			, Service_Type
			, Plan_Type
			, SUM(RPR_revenue) OVER (PARTITION BY Service_Sort ORDER BY Service_Period) AS RPR_revenue
	FROM #TBL_VARIANCE

SELECT * FROM #TBL_FINAL