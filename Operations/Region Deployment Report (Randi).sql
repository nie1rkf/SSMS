
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE	@PARM_GROUPBY	VARCHAR(20)
DECLARE @PARM_AE		NVARCHAR(800)

SET @PARM_PERIOD	= 'PERIOD 9 2016'
SET	@PARM_GROUPBY	= 'STATE'
SET @PARM_AE		= 'AHEADY'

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

--==================================================================================================================================================
-- Create the #TBL_BLACKLOG table
--==================================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	COLUMN_SORT				INT
	, PERIOD				INT
	, AE					VARCHAR(65)
	, Region_No				VARCHAR(20)
	, Region_Name			VARCHAR(30)
	, Service_State			VARCHAR(10)
	, UNIT_Days				DEC(10,2)
	, ADJ_BACKLOG_UNIT_Days	DEC(10,2)
	, OHS_Days				DEC(10,2)
	, ADJ_BACKLOG_OHS_Days	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_BACKLOG_PERIODS') IS NOT NULL
    DROP TABLE #TBL_BACKLOG_PERIODS

CREATE TABLE #TBL_BACKLOG_PERIODS
(
	PERIOD_NAME		VARCHAR(31)
	, PERIOD		INT
	, PeriodStart	DATETIME
	, PeriodStop	DATETIME
	, WKS			INT
	, DYS			INT
	, ROWNO			INT
)

--select * from #TBL_BACKLOG_PERIODS

INSERT INTO #TBL_TEMP
	SELECT	1 AS SORT
			, Period
			, AE
			, Region_No
			, Region_Name
			, Service_State
			, SUM(UNIT_Days) AS UNIT_Days
			, NULL AS ADJ_BACKLOG_UNIT_Days
			, SUM(OHS_Days) AS OHS_Days
			, NULL AS ADJ_BACKLOG_OHS_Days
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
				, WOH.[Account Administrator]	AS AE
				, WOH.region_no					AS Region_No
				, RM.name						AS Region_Name
				, WOH.[Service State]			AS Service_State
				, WOH.No_						AS WO_No
				, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS UNIT_Days
				, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS OHS_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
			AND WOH.service_type = 'AUDIO'
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND WOH.[Account Administrator] IN (@PARM_AE) OR 'ALL' IN (@PARM_AE)
	) X
	GROUP BY Period
			, AE
			, Region_No
			, Region_Name
			, Service_State

INSERT INTO #TBL_BACKLOG_PERIODS
	SELECT	A.period_name		AS PERIOD_NAME		
			, A.period_no		AS PERIOD		
			, A.period_start	AS PeriodStart	
			, A.period_stop		AS PeriodStop	
			, DATEDIFF(WEEK, A.period_start, A.period_stop) + 1 - CASE WHEN C.CT > 1 THEN C.CT / 5 ELSE 0 END AS WKS
			, Nav_Reports.dbo.NAV_GetWorkingDays(A.period_start, A.period_stop) AS DYS
			, ROW_NUMBER() OVER (ORDER BY A.period_start) AS ROWNO
	FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods A
		LEFT OUTER JOIN
			(	
				SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(holiday) AS YR
						, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(holiday) AS Period
						, COUNT(*) AS CT
				FROM dbo.Examinetics$EXM_Holidays
				WHERE holiday BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
				GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(holiday)
						, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(holiday)
			) C ON C.YR = CONVERT(INT, RIGHT(A.period_name, 4))
				AND C.Period = A.period_no
	WHERE period_start >= @PARM_BACKLOG_START AND period_stop <= @PARM_BACKLOG_STOP

INSERT INTO #TBL_TEMP
	SELECT	COLUMN_SORT
			, PERIOD
			, AE
			, Region_No
			, Region_Name
			, Service_State
			, SUM(UNIT_Days) 				AS UNIT_Days
			, SUM(ADJ_BACKLOG_UNIT_Days)	AS ADJ_BACKLOG_UNIT_Days
			, SUM(OHS_Days)					AS OHS_Days
			, SUM(ADJ_BACKLOG_OHS_Days)		AS ADJ_BACKLOG_OHS_Days
	FROM
	(
		SELECT	CASE	WHEN ROWNO <= 13	THEN 2
						WHEN ROWNO = 14		THEN 3
						WHEN ROWNO = 15		THEN 4 END AS COLUMN_SORT
				, CASE WHEN ROWNO <= 13 
					THEN (SELECT PERIOD FROM #TBL_BACKLOG_PERIODS WHERE ROWNO = 13)
					ELSE A.PERIOD END AS PERIOD
				, T.AE
				, T.Region_No
				, T.Region_Name
				, T.Service_State
				, T.UNIT_Days
				, CASE	WHEN ROWNO <= 13	THEN T.UNIT_Days * .9
						WHEN ROWNO = 14		THEN T.UNIT_Days * .25
						WHEN ROWNO = 15		THEN T.UNIT_Days * .05 END AS ADJ_BACKLOG_UNIT_Days
				, OHS_Days
				, CASE	WHEN ROWNO <= 13	THEN T.OHS_Days * .9
						WHEN ROWNO = 14		THEN T.OHS_Days * .25
						WHEN ROWNO = 15		THEN T.OHS_Days * .05 END AS ADJ_BACKLOG_OHS_Days
		FROM
		(
			SELECT	CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(S.Service_Date))) AS PeriodStop
					, WOH.[Account Administrator]	AS AE
					, WOH.region_no					AS Region_No
					, RM.name						AS Region_Name
					, WOH.[Service State]			AS Service_State
					, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS UNIT_Days
					, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS OHS_Days
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
			WHERE S.Service_Date BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
				AND WOH.service_type = 'AUDIO'
				AND S.WO_Status NOT IN ('SCHEDULED', 'SERVICED', 'CLOSED', 'CANCELLED', 'LOST', 'BOOKED')
				AND WOH.[Account Administrator] IN (@PARM_AE)
		) T
			INNER JOIN #TBL_BACKLOG_PERIODS A ON A.PeriodStop = T.PeriodStop
	) X
	GROUP BY COLUMN_SORT
			, PERIOD
			, AE
			, Region_No
			, Region_Name
			, Service_State

--SELECT * FROM #TBL_TEMP

SELECT	T.AE
		, T.COLUMN_SORT					
		, T.PERIOD				
		, CASE @PARM_GROUPBY
			WHEN 'REGION' THEN T.Region_Name
			WHEN 'STATE' THEN T.Service_State END AS GROUP1
		, CASE @PARM_GROUPBY
			WHEN 'REGION' THEN T.Service_State
			WHEN 'STATE' THEN T.Region_Name END AS GROUP2
		, T.UNIT_Days				
		, T.ADJ_BACKLOG_UNIT_Days	
		, T.OHS_Days				
		, T.ADJ_BACKLOG_OHS_Days
		, P.WKS
		, P.DYS
FROM #TBL_TEMP T
	CROSS JOIN 
		(
			SELECT WKS, DYS
			FROM #TBL_BACKLOG_PERIODS 
			WHERE ROWNO = 13
		) P
ORDER BY T.AE
		, T.COLUMN_SORT
		, CASE @PARM_GROUPBY
			WHEN 'REGION' THEN T.Region_Name
			WHEN 'STATE' THEN T.Service_State END
		, CASE @PARM_GROUPBY
			WHEN 'REGION' THEN T.Service_State
			WHEN 'STATE' THEN T.Region_Name END