declare @PARM_PERIOD varchar(31)
declare @PARM_AE	varchar(20)
DECLARE @PARM_WE	DATETIME

set @PARM_PERIOD = 'Period 1 2017'
set @PARM_AE = 'AHEADY'
SET @PARM_WE = '1/1/2017'

DECLARE @PARM_START_PERIOD	DATETIME
DECLARE @PARM_STOP_PERIOD	DATETIME

SET @PARM_START_PERIOD	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP_PERIOD	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

--==================================================================================================================================================
-- Start Backlog Start and End Dates
--==================================================================================================================================================
-- @PARM_BACKLOG_START is set to 12 months back of current planning period
DECLARE @PARM_BACKLOG_START	DATETIME
DECLARE @PARM_BACKLOG_STOP	DATETIME

SET @PARM_BACKLOG_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = 
								(SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriod(@PARM_START_PERIOD) COLLATE SQL_Latin1_General_CP1_CI_AS 
											+ ' ' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_STOP_PERIOD) - 1)))
-- @PARM_BACKLOG_STOP is set 2 months ahead of current planning period
SET @PARM_BACKLOG_STOP = (SELECT CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(MIS_Reports.dbo.uf_NAV_AccountingPeriodNext(MIS_Reports.dbo.uf_NAV_AccountingPeriodNext(@PARM_STOP_PERIOD))))))

IF OBJECT_ID('tempdb..#TBL_BACKLOG_PERIODS') IS NOT NULL
    DROP TABLE #TBL_BACKLOG_PERIODS

CREATE TABLE #TBL_BACKLOG_PERIODS
(
	PERIOD_NAME		VARCHAR(31)
	, PERIOD		INT
	, PeriodStart	DATETIME
	, PeriodStop	DATETIME
	, ROWNO			INT
)

INSERT INTO #TBL_BACKLOG_PERIODS
	SELECT	period_name
			, period_no
			, period_start
			, period_stop
			, ROW_NUMBER() OVER (ORDER BY period_start) AS ROWNO
	FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods 
	WHERE period_start >= @PARM_BACKLOG_START AND period_stop <= @PARM_BACKLOG_STOP
--==================================================================================================================================================

IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
    DROP TABLE #TBL_PLAN

CREATE TABLE #TBL_PLAN
(
	ASSIGNED_AE		VARCHAR(65)
	, OHS_ID		VARCHAR(25)
	, OHS_NAME		VARCHAR(50)
	, YR			INT
	, PERIOD		INT
	, WE			DATETIME
	, PLN_HUB_HOME	DEC(5,2)
	, PLN_HUB_AWAY	DEC(5,2)
	, PLN_ROUTED	DEC(5,2)
	, PLN_SPECIAL	DEC(5,2)
	, PLN_BILLABLE	DEC(5,2)
	, COMMENTS		VARCHAR(250)
)

IF OBJECT_ID('tempdb..#TBL_ACTUAL') IS NOT NULL
    DROP TABLE #TBL_ACTUAL

CREATE TABLE #TBL_ACTUAL
(
	ASSIGNED_AE		VARCHAR(250)
	, WO_AE			VARCHAR(250)
	, REGION_AE		VARCHAR(250)
	, OHS_ID		VARCHAR(25)
	, OHS_NAME		VARCHAR(50)
	, PERIOD		INT
	, WE			DATETIME
	, ACT_HUB_HOME	DEC(5,2)
	, ACT_HUB_AWAY	DEC(5,2)
	, ACT_ROUTED	DEC(5,2)
	, ACT_SPECIAL	DEC(5,2)
	, ACT_BILLABLE	DEC(5,2)
	, ACT_BACKLOG	DEC(5,2)
)

IF OBJECT_ID('tempdb..#TBL_DIME') IS NOT NULL
    DROP TABLE #TBL_DIME

CREATE TABLE #TBL_DIME
(
	WO_AE			VARCHAR(250)
	, OHS_ID		VARCHAR(25)
	, WE			DATETIME
	, DIME_HUB_HOME	DEC(5,2)
	, DIME_HUB_AWAY	DEC(5,2)
	, DIME_ROUTED	DEC(5,2)
	, DIME_SPECIAL	DEC(5,2)
	, DIME_BILLABLE	DEC(5,2)
)

IF OBJECT_ID('tempdb..#TBL_BLACKLOG') IS NOT NULL
    DROP TABLE #TBL_BLACKLOG

CREATE TABLE #TBL_BLACKLOG
(
	OHS_ID			VARCHAR(20)
	, BACKLOG_DAYS	DEC(5,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ASSIGNED_AE			VARCHAR(250)
	, WO_AE				VARCHAR(250)
	, REGION_AE			VARCHAR(250)
	, OHS_ID			VARCHAR(25)
	, OHS_NAME			VARCHAR(50)
	, PERIOD			INT
	, WE				DATETIME
	, DIME_HUB_HOME		DEC(5,2)
	, DIME_HUB_AWAY		DEC(5,2)
	, DIME_ROUTED		DEC(5,2)
	, DIME_SPECIAL		DEC(5,2)
	, DIME_BILLABLE		DEC(5,2)
	, ACT_PK			INT
	, ACT_HUB_HOME		DEC(5,2)	
	, ACT_HUB_AWAY		DEC(5,2)
	, ACT_ROUTED		DEC(5,2)
	, ACT_SPECIAL		DEC(5,2)
	, ACT_BILLABLE		DEC(5,2)
	, ACT_BACKLOG		DEC(5,2)
	, PLN_PK			INT
	, PLN_HUB_HOME		DEC(5,2)	
	, PLN_HUB_AWAY		DEC(5,2)
	, PLN_ROUTED		DEC(5,2)
	, PLN_SPECIAL		DEC(5,2)
	, PLN_BILLABLE		DEC(5,2)
	, COMMENTS			VARCHAR(800)
)

INSERT INTO #TBL_PLAN
	SELECT	DISTINCT COALESCE(T.ASSIGNED_AE, 'Z-Unassigned') AS ASSIGNED_AE
			, G.tech_no					AS OHS_ID
			, R.Name					AS OHS_NAME
			, G.Year					AS YR
			, G.Period					AS PERIOD
			, G.week_of					AS WE
			, COALESCE(G.HS_Home, 0)	AS PLN_HUB_HOME
			, COALESCE(G.HS_Away, 0)	AS PLN_HUB_AWAY
			, COALESCE(G.Routed, 0)		AS PLN_ROUTED
			, COALESCE(G.Rail, 0)		AS PLN_SPECIAL
			, COALESCE(G.HS_Home, 0) + COALESCE(G.HS_Away, 0) + COALESCE(G.Routed, 0) + COALESCE(G.Rail, 0) AS PLN_BILLABLE
			, CASE	WHEN NULLIF(T.date_stop, '1/1/1753') < CONVERT(DATE, GETDATE()) THEN 'Region stopped use in ' + CONVERT(VARCHAR(10), T.date_stop, 101) 
					WHEN T.date_start > CONVERT(DATE, GETDATE()) THEN 'Region is scheduled for use in ' + CONVERT(VARCHAR(10), T.date_start, 101)
					WHEN T.ASSIGNED_AE IS NULL THEN 'OHS is NOT assigned to any Region' END AS COMMENTS
	FROM dbo.[Examinetics$OHS_Deployment_Goals] G
		INNER JOIN dbo.Examinetics$Resource R ON R.No_ = G.tech_no
		LEFT OUTER JOIN
			(
				SELECT DISTINCT RR.target	AS OHS_ID
						, REG.owner			AS ASSIGNED_AE
						, REG.date_start	AS date_start
						, REG.date_stop		AS date_stop
				FROM dbo.Examinetics$region_rule RR
					INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = RR.region_no
															AND REG.date_start <= @PARM_START_PERIOD
															AND (NULLIF(REG.date_stop, '1/1/1753') IS NULL OR REG.date_stop > @PARM_STOP_PERIOD)
				WHERE RR.TYPE = 'PERSON'
			) T ON T.OHS_ID = G.tech_no
	WHERE G.Year = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CONVERT(DATETIME, @PARM_START_PERIOD))
		AND G.Period=  MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CONVERT(DATETIME, @PARM_START_PERIOD))
		--AND T.ASSIGNED_AE IN (@PARM_AE) -- OR COALESCE(T.ASSIGNED_AE, 'Z-Unassigned') = 'Z-Unassigned')

-- Insert anyother OHS's not assigned to the AE but performed work that week
INSERT INTO #TBL_PLAN
	SELECT	DISTINCT 'Z-Unassigned'											AS ASSIGNED_AE
			, RSE.No_ 														AS OHS_ID
			, R.Name														AS OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS YR
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS PERIOD
			, DATEADD(d, - DATEPART(dw, S.Service_Date) + 1, S.Service_Date) AS WE
			, 0																AS PLN_HUB_HOME
			, 0																AS PLN_HUB_AWAY
			, 0																AS PLN_ROUTED
			, 0																AS PLN_SPECIAL
			, 0																AS PLN_BILLABLE
			, CASE	WHEN NULLIF(RM.date_stop, '1/1/1753') < @PARM_START_PERIOD THEN 'Region stopped use in ' + CONVERT(VARCHAR(10), RM.date_stop, 101) 
					WHEN RM.date_start > @PARM_STOP_PERIOD THEN 'Region is scheduled for use in ' + CONVERT(VARCHAR(10), RM.date_start, 101)
					ELSE 'OHS is NOT assigned to any Region' END AS COMMENTS
	FROM dbo.[Examinetics$Resource Schedule Entry] RSE
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.No_
		LEFT OUTER JOIN
			(
				SELECT DISTINCT RR.target	AS OHS_ID
						, REG.date_start	AS date_start
						, REG.date_stop		AS date_stop
				FROM dbo.Examinetics$region_rule RR
					INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = RR.region_no
															AND REG.date_start <= @PARM_START_PERIOD
															AND (NULLIF(REG.date_stop, '1/1/1753') IS NULL OR REG.date_stop > @PARM_STOP_PERIOD)
				WHERE RR.TYPE = 'PERSON'
			) RM ON RM.OHS_ID = RSE.No_
	WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
		AND RSE.Type = 1
		AND RSE.No_ <> ''
		AND RSE.Purpose = 'SHIFT'
		AND WOH.service_type = 'AUDIO'
		AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED')
		--AND WOH.[Account Administrator] IN (@PARM_AE)
		AND RSE.No_ NOT IN (SELECT OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS FROM #TBL_PLAN)

  --SELECT * FROM #TBL_PLAN WHERE OHS_ID = @PARM_OHS

INSERT INTO #TBL_ACTUAL
	SELECT	NULL AS ASSIGNED_AE
			, WO_AE			
			, REGION_AE		
			, OHS_ID
			, OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WE) AS PERIOD	
			, WE
			, ACT_HUB_HOME
			, ACT_HUB_AWAY
			, ACT_ROUTED	
			, ACT_SPECIAL
			, ACT_BILLABLE
			, ACT_BACKLOG
	FROM
	(
		SELECT	P.WO_AE
				, P.REGION_AE
				, P.OHS_ID
				, P.OHS_NAME
				, P.WE
				, COALESCE(SUM([HUB_HOME]), 0) AS ACT_HUB_HOME
				, COALESCE(SUM([HUB_AWAY]), 0) AS ACT_HUB_AWAY
				, COALESCE(SUM([ROUTED]	 ), 0) AS ACT_ROUTED
				, COALESCE(SUM([SPECIAL] ), 0) AS ACT_SPECIAL
				, COALESCE(SUM([HUB_HOME]), 0) + COALESCE(SUM([HUB_AWAY]), 0) + COALESCE(SUM([ROUTED]), 0) + COALESCE(SUM([SPECIAL]), 0) AS ACT_BILLABLE
				, 0 AS ACT_BACKLOG
		FROM
		(
			SELECT	T.WO_AE
					, T.REGION_AE
					, T.REGION_TYPE
					, T.OHS_ID
					, T.OHS_NAME
					, T.WE
					, SUM(T.ACT_SHIFT) AS ACT_SHIFT
			FROM
			(
				SELECT	WOH.[Account Administrator]	AS WO_AE
						, REG.owner					AS REGION_AE
						, REG.type					AS REGION_TYPE
						, RSE.Res_no				AS OHS_ID
						, R.Name					AS OHS_NAME
						, CONVERT(DATE, DATEADD(d, - DATEPART(dw, RSE.Date) + 1, RSE.Date)) AS WE
						, RSE.Date					AS DTE
						, RSE.WO_no					AS WO_No
						, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.duration_plan), RSE.WO_no, 0) AS ACT_SHIFT
				FROM dbo.uv_SQL_RSE_SplitShifts RSE
					INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.WO_no
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
					INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
				WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
					AND RSE.Type = 1
					AND RSE.Res_no <> ''
					AND RSE.Purpose = 'SHIFT'
					AND WOH.service_type = 'AUDIO'
					AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED')
					AND WOH.[Account Administrator] IN (@PARM_AE)
				GROUP BY WOH.[Account Administrator]
						, REG.owner
						, REG.type
						, RSE.Res_no
						, R.Name
						, RSE.Date
						, RSE.WO_no
			) T
			GROUP BY T.WO_AE
					, T.REGION_AE
					, T.REGION_TYPE
					, T.OHS_ID
					, T.OHS_NAME
					, T.WE
		) S
			PIVOT
			(
				SUM(ACT_SHIFT) FOR [REGION_TYPE] IN ([HUB_HOME], [HUB_AWAY], [SPECIAL], [ROUTED])
			) P
		GROUP BY P.WO_AE
				, P.REGION_AE
				, P.OHS_ID
				, P.OHS_NAME
				, P.WE
	) F

UPDATE T
SET T.ASSIGNED_AE = A.ASSIGNED_AE
FROM #TBL_ACTUAL T
	INNER JOIN
		(
			SELECT	OHS_ID
					, WE
					, ASSIGNED_AE 
			FROM #TBL_PLAN
		) A ON A.OHS_ID = T.OHS_ID
			AND A.WE = T.WE

INSERT INTO #TBL_ACTUAL
	SELECT	P.ASSIGNED_AE
			, P.ASSIGNED_AE
			, P.ASSIGNED_AE
			, P.OHS_ID
			, P.OHS_NAME
			, P.PERIOD
			, P.WE
			, 0 AS ACT_HUB_HOME
			, 0 AS ACT_HUB_AWAY
			, 0 AS ACT_ROUTED
			, 0 AS ACT_SPECIAL
			, 0 AS ACT_BILLABLE
			, 0 AS ACT_BACKLOG
	FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_ACTUAL T ON T.OHS_ID = P.OHS_ID
									AND T.WE = P.WE
	WHERE T.OHS_ID IS NULL

--SELECT * FROM #TBL_ACTUAL  WHERE OHS_ID = @PARM_OHS ORDER BY WE

--==================================================================================================================================================
-- Create the #TBL_BLACKLOG table
--==================================================================================================================================================
INSERT INTO #TBL_BLACKLOG
	SELECT	X.OHS_ID
			, SUM(X.BACKLOG_DAYS) AS BACKLOG_DAYS
	FROM
	(
		SELECT	T.OHS_ID
				, A.PERIOD				-- Percentages of the OHS days applied to the Periods
				, CASE	WHEN ROWNO <= 11	THEN BACKLOG_DAYS * 1.0		-- Previous 11 periods
						WHEN ROWNO = 12		THEN BACKLOG_DAYS * 0.9		-- Current Period
						WHEN ROWNO = 13		THEN BACKLOG_DAYS * 0.8		-- Next Period
						WHEN ROWNO = 14		THEN BACKLOG_DAYS * 0.4		-- Next Period 2 months out
						WHEN ROWNO = 15		THEN BACKLOG_DAYS * 0.05	-- Next Period 3 months out
						END AS BACKLOG_DAYS
		FROM
		(
			SELECT	RR.target AS OHS_ID
					, CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(WOH.[Service Start Date]))) AS PeriodStop
					, SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)) AS BACKLOG_DAYS
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				LEFT OUTER JOIN	dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
															AND REG.date_start <= @PARM_START_PERIOD
															AND (NULLIF(REG.date_stop, '1/1/1753') IS NULL OR REG.date_stop > @PARM_STOP_PERIOD)
				LEFT OUTER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = REG.region_no
															AND RR.type = 'PERSON'
															AND RR.target <> ''
			WHERE WOH.[Service Start Date] BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
				AND WOH.service_type = 'AUDIO'
				AND S.WO_Status IN ('OPEN')
				AND RR.target IS NOT NULL
			GROUP BY RR.target
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service Start Date])
					, CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(WOH.[Service Start Date])))
		) T
			INNER JOIN #TBL_BACKLOG_PERIODS A ON A.PeriodStop = T.PeriodStop
	) X
	GROUP BY X.OHS_ID

--=========================================================================================================================================
-- Dime part of the report
--=========================================================================================================================================
INSERT INTO #TBL_DIME					
	SELECT	P.WO_AE																	
			, P.OHS_ID																
			, P.WE																	
			, COALESCE([HUB_HOME], 0) AS DIME_HUB_HOME								
			, COALESCE([HUB_AWAY], 0) AS DIME_HUB_AWAY								
			, COALESCE([ROUTED]	 , 0) AS DIME_ROUTED									
			, COALESCE([SPECIAL] , 0) AS DIME_SPECIAL								
			, COALESCE([HUB_HOME], 0) + COALESCE([HUB_AWAY], 0) + COALESCE([ROUTED], 0) + COALESCE([SPECIAL], 0) AS DIME_BILLABLE
	FROM
	(
		SELECT	WOH.[Account Administrator]	AS WO_AE
				, REG.type					AS REGION_TYPE
				, D.OHS_ID					AS OHS_ID
				, CONVERT(DATE, DATEADD(d, - DATEPART(dw, S.Service_Date) + 1, S.Service_Date)) AS WE
				, D.ACT_SHIFT
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
			INNER JOIN 
				(
					SELECT	WO_No
							, OHS_ID
							, SUM(ACT_SHIFT) AS ACT_SHIFT
					FROM
					(
						SELECT	DISTINCT T.TaskNo AS WO_No
								, DR.ResourceNo AS OHS_ID
								, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(A.[PlanningQty], T.TaskNo, 0) AS ACT_SHIFT
								, A.[Body]
								, A.[Start]
						FROM DIME_SCHEDULER.dbo.Task T
							INNER JOIN DIME_SCHEDULER.dbo.Appointment A ON A.TaskId = T.id
							INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
							INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentId = A.AppointmentID
							INNER JOIN DIME_SCHEDULER.dbo.Resource DR ON DR.ResourceId = AR.ResourceId
																AND DR.ResourceTypeId = 1
						WHERE C.CategoryName IN ('OPEN', 'PROPOSED', 'BOOKED')
					) X
					GROUP BY WO_No
							, OHS_ID
				) D ON D.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
			AND WOH.service_type = 'AUDIO'
			-- AND WOH.[Account Administrator] IN (@PARM_AE)
	) S
		PIVOT
		(
			SUM(ACT_SHIFT) FOR [REGION_TYPE] IN ([HUB_HOME], [HUB_AWAY], [SPECIAL], [ROUTED])
		) P


-- SELECT * FROM #TBL_DIME

INSERT INTO #TBL_FINAL
	SELECT	A.ASSIGNED_AE		
			, A.WO_AE
			, A.REGION_AE			
			, A.OHS_ID		
			, A.OHS_NAME		
			, A.PERIOD
			, A.WE
			, 0 AS DIME_HUB_HOME
			, 0 AS DIME_HUB_AWAY
			, 0 AS DIME_ROUTED	
			, 0 AS DIME_SPECIAL	
			, 0 AS DIME_BILLABLE
			, 1 AS ACT_PK			
			, A.ACT_HUB_HOME		
			, A.ACT_HUB_AWAY	
			, A.ACT_ROUTED	
			, A.ACT_SPECIAL	
			, A.ACT_BILLABLE
			, A.ACT_BACKLOG	
			, 1 AS PLN_PK			
			, P.PLN_HUB_HOME		
			, P.PLN_HUB_AWAY	
			, P.PLN_ROUTED	
			, P.PLN_SPECIAL	
			, P.PLN_BILLABLE
			, CASE	WHEN P.COMMENTS IS NULL AND A.ASSIGNED_AE <> LTRIM(RTRIM(A.REGION_AE)) THEN 'Dispatched To Region ' + LTRIM(RTRIM(A.REGION_AE))
					WHEN P.COMMENTS IS NOT NULL AND A.ASSIGNED_AE <> LTRIM(RTRIM(A.REGION_AE)) THEN P.COMMENTS + '.  Dispatched To Region ' + LTRIM(RTRIM(A.REGION_AE)) ELSE '' END AS COMMENTS
	FROM
	(
		SELECT	ASSIGNED_AE		
				, WO_AE
				, REGION_AE
				, OHS_ID		
				, OHS_NAME		
				, PERIOD		
				, WE			
				, SUM(ACT_HUB_HOME)	AS ACT_HUB_HOME		
				, SUM(ACT_HUB_AWAY)	AS ACT_HUB_AWAY	
				, SUM(ACT_ROUTED)	AS ACT_ROUTED	
				, SUM(ACT_SPECIAL)	AS ACT_SPECIAL	
				, SUM(ACT_BILLABLE)	AS ACT_BILLABLE
				, SUM(ACT_BACKLOG)	AS ACT_BACKLOG
		FROM
		(
			SELECT	ASSIGNED_AE		
					, WO_AE
					, STUFF((	SELECT DISTINCT ', ' + REGION_AE
								FROM #TBL_ACTUAL 
								WHERE OHS_ID = T1.OHS_ID
									AND WE = T1.WE
								FOR XML PATH('')),1,1,'') AS REGION_AE
					, OHS_ID		
					, OHS_NAME		
					, PERIOD		
					, WE			
					, ACT_HUB_HOME		
					, ACT_HUB_AWAY	
					, ACT_ROUTED	
					, ACT_SPECIAL	
					, ACT_BILLABLE
					, ACT_BACKLOG
			FROM #TBL_ACTUAL T1
			WHERE ASSIGNED_AE = WO_AE
		) X
			GROUP BY ASSIGNED_AE		
					, WO_AE
					, REGION_AE		
					, OHS_ID		
					, OHS_NAME		
					, PERIOD		
					, WE
		) A
			INNER JOIN #TBL_PLAN P ON P.OHS_ID = A.OHS_ID
										AND P.WE = A.WE

INSERT INTO #TBL_FINAL
	SELECT	P.ASSIGNED_AE		AS ASSIGNED_AE	
			, P.ASSIGNED_AE		AS WO_AE
			, P.ASSIGNED_AE		AS REGION_AE	
			, P.OHS_ID			AS OHS_ID		
			, P.OHS_NAME		AS OHS_NAME
			, P.PERIOD			AS PERIOD	
			, P.WE				AS WE
			, 0					AS DIME_HUB_HOME
			, 0					AS DIME_HUB_AWAY
			, 0					AS DIME_ROUTED	
			, 0					AS DIME_SPECIAL	
			, 0					AS DIME_BILLABLE
			, 0					AS ACT_PK			
			, 0					AS ACT_HUB_HOME		
			, 0					AS ACT_HUB_AWAY	
			, 0					AS ACT_ROUTED	
			, 0					AS ACT_SPECIAL	
			, 0					AS ACT_BILLABLE	
			, 0					AS ACT_BACKLOG
			, 1					AS PLN_PK			
			, P.PLN_HUB_HOME	AS PLN_HUB_HOME	
			, P.PLN_HUB_AWAY	AS PLN_HUB_AWAY
			, P.PLN_ROUTED		AS PLN_ROUTED	
			, P.PLN_SPECIAL		AS PLN_SPECIAL	
			, P.PLN_BILLABLE	AS PLN_BILLABLE
			, NULL				AS COMMENTS
	FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_FINAL F ON F.OHS_ID = P.OHS_ID
									AND F.WE = P.WE
	WHERE  F.ASSIGNED_AE IS NULL

INSERT INTO #TBL_FINAL
	SELECT	A.ASSIGNED_AE		AS ASSIGNED_AE		
			, A.WO_AE			AS WO_AE
			, A.REGION_AE		AS REGION_AE		
			, A.OHS_ID			AS OHS_ID		
			, '*' + A.OHS_NAME	AS OHS_NAME -- Disignate OHS's that are borrowed from their Assigned AE
			, A.PERIOD			AS PERIOD	
			, A.WE				AS WE		
			, 0					AS DIME_HUB_HOME
			, 0					AS DIME_HUB_AWAY
			, 0					AS DIME_ROUTED	
			, 0					AS DIME_SPECIAL	
			, 0					AS DIME_BILLABLE
			, 1					AS ACT_PK			
			, A.ACT_HUB_HOME	AS ACT_HUB_HOME
			, A.ACT_HUB_AWAY	AS ACT_HUB_AWAY
			, A.ACT_ROUTED		AS ACT_ROUTED	
			, A.ACT_SPECIAL		AS ACT_SPECIAL	
			, A.ACT_BILLABLE	AS ACT_BILLABLE
			, A.ACT_BACKLOG		AS ACT_BACKLOG
			, 0					AS ACT_PK			
			, 0					AS PLN_HUB_HOME		
			, 0					AS PLN_HUB_AWAY	
			, 0					AS PLN_ROUTED	
			, 0					AS PLN_SPECIAL	
			, 0					AS PLN_BILLABLE
			, CASE	WHEN P.COMMENTS IS NULL THEN 'OHS Assigned To ' + A.RF + ' but Dispatched By ' + A.WO_AE
						+ CASE WHEN A.RF <> LTRIM(RTRIM(A.REGION_AE)) THEN ' and Dispatched To Region ' + LTRIM(RTRIM(A.REGION_AE)) ELSE '' END
					WHEN P.COMMENTS IS NOT NULL THEN P.COMMENTS + '.  Dispatched by ' + A.WO_AE
						+ CASE WHEN A.RF <> LTRIM(RTRIM(A.REGION_AE)) THEN ' To Region ' + LTRIM(RTRIM(A.REGION_AE)) ELSE '' END END AS COMMENTS
	FROM
	(
		SELECT	WO_AE				AS ASSIGNED_AE		
				, WO_AE				AS WO_AE			
				, REGION_AE			AS REGION_AE
				, OHS_ID			AS OHS_ID		
				, OHS_NAME			AS OHS_NAME		
				, PERIOD			AS PERIOD		
				, WE				AS WE			
				, SUM(ACT_HUB_HOME)	AS ACT_HUB_HOME		
				, SUM(ACT_HUB_AWAY)	AS ACT_HUB_AWAY	
				, SUM(ACT_ROUTED)	AS ACT_ROUTED	
				, SUM(ACT_SPECIAL)	AS ACT_SPECIAL	
				, SUM(ACT_BILLABLE)	AS ACT_BILLABLE
				, SUM(ACT_BACKLOG)	AS ACT_BACKLOG
				, RF
		FROM
		(
			SELECT	WO_AE		AS ASSIGNED_AE		
					, WO_AE		AS WO_AE			
					, STUFF((	SELECT DISTINCT ', ' + REGION_AE
								FROM #TBL_ACTUAL 
								WHERE OHS_ID = T1.OHS_ID
									AND WE = T1.WE
								FOR XML PATH('')),1,1,'') AS REGION_AE
					, OHS_ID		
					, OHS_NAME		
					, PERIOD		
					, WE			
					, ACT_HUB_HOME		
					, ACT_HUB_AWAY	
					, ACT_ROUTED	
					, ACT_SPECIAL	
					, ACT_BILLABLE
					, ACT_BACKLOG
					, ASSIGNED_AE	AS RF
			FROM #TBL_ACTUAL T1
			WHERE ASSIGNED_AE <> WO_AE
		) X
		GROUP BY  WO_AE
				, REGION_AE		
				, OHS_ID		
				, OHS_NAME		
				, PERIOD		
				, WE
				, RF
	) A
		LEFT OUTER JOIN #TBL_PLAN P ON P.OHS_ID = A.OHS_ID
									AND P.WE = A.WE

UPDATE T
SET   T.DIME_HUB_HOME	= D.DIME_HUB_HOME
	, T.DIME_HUB_AWAY	= D.DIME_HUB_AWAY
	, T.DIME_ROUTED		= D.DIME_ROUTED	
	, T.DIME_SPECIAL	= D.DIME_SPECIAL
	, T.DIME_BILLABLE	= D.DIME_BILLABLE
FROM #TBL_FINAL T
	INNER JOIN #TBL_DIME D ON D.WO_AE = T.ASSIGNED_AE
						AND D.OHS_ID = T.OHS_ID
						AND D.WE = T.WE 

--SELECT * FROM  #TBL_FINAL --WHERE OHS_ID = @PARM_OHS

SELECT	F.ASSIGNED_AE		
		, F.WO_AE			
		, F.REGION_AE		
		, F.OHS_ID		
		, F.OHS_NAME		
		, F.PERIOD
		, F.WK_PK
		, F.WE			
		, F.DIME_HUB_HOME
		, F.DIME_HUB_AWAY
		, F.DIME_ROUTED	
		, F.DIME_SPECIAL	
		, F.DIME_BILLABLE
		, F.ACT_PK		
		, F.ACT_HUB_HOME	
		, F.ACT_HUB_AWAY	
		, F.ACT_ROUTED	
		, F.ACT_SPECIAL	
		, F.ACT_BILLABLE
		, COALESCE(B.ACT_BACKLOG, 0) AS ACT_BACKLOG
		, F.PLN_PK		
		, F.PLN_HUB_HOME	
		, F.PLN_HUB_AWAY	
		, F.PLN_ROUTED	
		, F.PLN_SPECIAL	
		, F.PLN_BILLABLE	
		, F.COMMENTS		
		, COALESCE(DM.MON_DIME_HUB_HOME	, 0) AS MON_DIME_HUB_HOME
		, COALESCE(DM.MON_DIME_HUB_AWAY	, 0) AS MON_DIME_HUB_AWAY
		, COALESCE(DM.MON_DIME_ROUTED	, 0) AS MON_DIME_ROUTED	
		, COALESCE(DM.MON_DIME_SPECIAL	, 0) AS MON_DIME_SPECIAL
		, COALESCE(DM.MON_DIME_BILLABLE	, 0) AS MON_DIME_BILLABLE
		, COALESCE(AM.MON_ACT_HUB_HOME	, 0) AS MON_ACT_HUB_HOME
		, COALESCE(AM.MON_ACT_HUB_AWAY	, 0) AS MON_ACT_HUB_AWAY
		, COALESCE(AM.MON_ACT_ROUTED	, 0) AS MON_ACT_ROUTED	
		, COALESCE(AM.MON_ACT_SPECIAL	, 0) AS MON_ACT_SPECIAL
		, COALESCE(AM.MON_ACT_BILLABLE	, 0) AS MON_ACT_BILLABLE
		, COALESCE(AM.MON_ACT_BACKLOG	, 0) AS MON_ACT_BACKLOG
		, COALESCE(PM.MON_PLN_HUB_HOME	, 0) AS MON_PLN_HUB_HOME
		, COALESCE(PM.MON_PLN_HUB_AWAY	, 0) AS MON_PLN_HUB_AWAY
		, COALESCE(PM.MON_PLN_ROUTED	, 0) AS MON_PLN_ROUTED	
		, COALESCE(PM.MON_PLN_SPECIAL	, 0) AS MON_PLN_SPECIAL
		, COALESCE(PM.MON_PLN_BILLABLE	, 0) AS MON_PLN_BILLABLE
		, CASE	WHEN F.PLN_BILLABLE > 0  THEN
			CASE WHEN ROUND(F.ACT_BILLABLE / F.PLN_BILLABLE, 3) <=.7 AND DATEDIFF(d, GETDATE(), F.WE) <= 30 THEN 'Red'
				 WHEN ROUND(F.ACT_BILLABLE / F.PLN_BILLABLE, 3) <=.7 THEN 'Orange' ELSE 'White' END ELSE 'White' END AS WE_BACKGROUND_COLOR
		, CASE	WHEN PM.MON_PLN_BILLABLE > 0  THEN
			CASE WHEN ROUND(AM.MON_ACT_BILLABLE / PM.MON_PLN_BILLABLE, 3) <=.7 AND DATEDIFF(d, GETDATE(), F.WE) <= 30 THEN 'Red'
				 WHEN ROUND(AM.MON_ACT_BILLABLE / PM.MON_PLN_BILLABLE, 3) <=.7 THEN 'Orange' ELSE 'White' END ELSE 'White' END AS MON_BACKGROUND_COLOR
FROM
(
	SELECT	A.ASSIGNED_AE		
			, A.WO_AE			
			, A.REGION_AE		
			, A.OHS_ID		
			, A.OHS_NAME		
			, A.PERIOD
			, CASE WHEN A.WE = WE.MIN_WE THEN 1 ELSE 0 END AS WK_PK
			, A.WE			
			, A.DIME_HUB_HOME
			, A.DIME_HUB_AWAY
			, A.DIME_ROUTED	
			, A.DIME_SPECIAL	
			, A.DIME_BILLABLE
			, A.ACT_PK		
			, A.ACT_HUB_HOME	
			, A.ACT_HUB_AWAY	
			, A.ACT_ROUTED	
			, A.ACT_SPECIAL	
			, A.ACT_BILLABLE
			, A.ACT_BACKLOG	
			, A.PLN_PK		
			, A.PLN_HUB_HOME	
			, A.PLN_HUB_AWAY	
			, A.PLN_ROUTED	
			, A.PLN_SPECIAL	
			, A.PLN_BILLABLE	
			, A.COMMENTS		
	FROM #TBL_FINAL A
		LEFT OUTER JOIN
			(
				SELECT MIN(WE) AS MIN_WE
				FROM #TBL_FINAL
				WHERE WE IN (@PARM_WE)
				--WHERE WE IN (SELECT WE FROM @TBL_WE)
			) WE ON WE.MIN_WE = A.WE
	) F
	LEFT OUTER JOIN
		(
			SELECT	OHS_ID
					, 1	AS WK_PK
					, BACKLOG_DAYS AS ACT_BACKLOG
			FROM #TBL_BLACKLOG
		) B ON B.OHS_ID = F.OHS_ID
			--AND B.WK_PK = F.WK_PK
	LEFT OUTER JOIN
		(
			SELECT	OHS_ID
					, 1						AS WK_PK
					, SUM(DIME_HUB_HOME)	AS MON_DIME_HUB_HOME		
					, SUM(DIME_HUB_AWAY)	AS MON_DIME_HUB_AWAY	
					, SUM(DIME_ROUTED)		AS MON_DIME_ROUTED	
					, SUM(DIME_SPECIAL)		AS MON_DIME_SPECIAL	
					, SUM(DIME_BILLABLE)	AS MON_DIME_BILLABLE
			FROM #TBL_DIME
			GROUP BY OHS_ID
		) DM ON DM.OHS_ID = F.OHS_ID
			AND DM.WK_PK = F.WK_PK
	LEFT OUTER JOIN
		(
			SELECT	OHS_ID
					, 1					AS WK_PK
					, 1					AS ACT_PK	
					, SUM(ACT_HUB_HOME)	AS MON_ACT_HUB_HOME		
					, SUM(ACT_HUB_AWAY)	AS MON_ACT_HUB_AWAY	
					, SUM(ACT_ROUTED)	AS MON_ACT_ROUTED	
					, SUM(ACT_SPECIAL)	AS MON_ACT_SPECIAL	
					, SUM(ACT_BILLABLE)	AS MON_ACT_BILLABLE
					, SUM(ACT_BACKLOG)	AS MON_ACT_BACKLOG
			FROM #TBL_ACTUAL
			GROUP BY OHS_ID
		) AM ON AM.OHS_ID = F.OHS_ID
			AND AM.WK_PK = F.WK_PK
			AND AM.ACT_PK = F.ACT_PK
	LEFT OUTER JOIN
		(
			SELECT	OHS_ID		
					, 1					AS WK_PK
					, 1					AS PLN_PK	
					, SUM(PLN_HUB_HOME)	AS MON_PLN_HUB_HOME		
					, SUM(PLN_HUB_AWAY)	AS MON_PLN_HUB_AWAY	
					, SUM(PLN_ROUTED)	AS MON_PLN_ROUTED	
					, SUM(PLN_SPECIAL)	AS MON_PLN_SPECIAL	
					, SUM(PLN_BILLABLE)	AS MON_PLN_BILLABLE
			FROM #TBL_PLAN
				GROUP BY OHS_ID
		) PM ON PM.OHS_ID = F.OHS_ID
			AND PM.WK_PK = F.WK_PK
			AND PM.PLN_PK = F.PLN_PK
WHERE WE IN (@PARM_WE)
ORDER BY ASSIGNED_AE
		, WE
		, OHS_NAME

