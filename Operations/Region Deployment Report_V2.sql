
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE	@PARM_GROUPBY	VARCHAR(20)
DECLARE @PARM_CSC		VARCHAR(800)
DECLARE @PARM_UNIT_OHS	VARCHAR(20)
DECLARE @PARM_WARNING	INT


SET @PARM_PERIOD	= 'PERIOD 1 2024'
SET	@PARM_GROUPBY	= 'REGION'
SET @PARM_CSC		= 'ALYSIA.MOORE'
SET @PARM_UNIT_OHS	= 'OHS'
SET @PARM_WARNING = 1

DECLARE @PARM_YR			INT
DECLARE @PARM_PERIOD_NO		INT

DECLARE @PARM_START_PERIOD	DATETIME
DECLARE @PARM_STOP_PERIOD	DATETIME

SET @PARM_YR			= (SELECT TOP 1 AccountingPeriodYear FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_PERIOD_NO		= (SELECT TOP 1 AccountingPeriodNumber FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_START_PERIOD	= (SELECT TOP 1 AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_STOP_PERIOD	= (SELECT TOP 1 AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)

--SELECT  @PARM_YR, @PARM_PERIOD_NO, @PARM_START_PERIOD, @PARM_STOP_PERIOD
--==================================================================================================================================================
-- Start Backlog Start and End Dates
--==================================================================================================================================================
-- @PARM_BACKLOG_START is set to 12 months back of current planning period
DECLARE @PARM_PERIOD_LY	VARCHAR(31)
DECLARE @PARM_BACKLOG_START	DATETIME
DECLARE @PARM_BACKLOG_STOP	DATETIME

SET @PARM_PERIOD_LY = (SELECT 'PERIOD ' + CONVERT(VARCHAR(2),@PARM_PERIOD_NO) + ' ' + CONVERT(VARCHAR(4), @PARM_YR - 1))

SET @PARM_BACKLOG_START = (SELECT TOP 1 AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD_LY)

-- @PARM_BACKLOG_STOP is set 2 months ahead of current planning period
SET @PARM_BACKLOG_STOP = (SELECT TOP 1 AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = 'PERIOD ' + CONVERT(VARCHAR(2),@PARM_PERIOD_NO + 2)+ ' ' + CONVERT(VARCHAR(4), @PARM_YR))
--select @PARM_BACKLOG_START, @PARM_BACKLOG_STOP

--==================================================================================================================================================
-- Create the #TBL_BLACKLOG table
--==================================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_BACKLOG_PERIODS') IS NOT NULL
    DROP TABLE #TBL_BACKLOG_PERIODS

CREATE TABLE #TBL_BACKLOG_PERIODS
(
	Period_Name		VARCHAR(31)
	, Yr			INT
	, Period		INT
	, PeriodStart	DATETIME
	, PeriodStop	DATETIME
	, WKS			INT
	, DYS			INT
	, ROWNO			INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Column_Sort	INT
	, Yr		INT
	, Period		INT
	, CSC		VARCHAR(65)
	, Region_No	VARCHAR(20)
	, Service_State	VARCHAR(10)
	, WO_No		VARCHAR(20)
	, Unit_Days	DEC(10,1)
	, Backlog_Unit_Days	DEC(10,1)
	, OHS_Days	DEC(10,1)
	, Backlog_OHS_Days	DEC(10,1)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_REGION'))
DROP TABLE #TBL_REGION;

CREATE TABLE #TBL_REGION
(
	Region_No		VARCHAR(20)
	, Region_Name	VARCHAR(30)
	, Region_Tech	VARCHAR(50)
	--, Tech_CT		INT
)

INSERT INTO #TBL_BACKLOG_PERIODS
	SELECT	X.Period_Name	
			, X.Yr
			, X.Period		
			, X.PeriodStart	
			, X.PeriodStop	
			, DATEDIFF(WEEK, X.PeriodStart, X.PeriodStop) + 1 - CASE WHEN C.CT > 1 THEN C.CT / 5 ELSE 0 END AS WKS
			, Nav_Reports.dbo.NAV_GetWorkingDays(X.PeriodStart, X.PeriodStop) AS DYS
			, ROW_NUMBER() OVER (ORDER BY X.PeriodStart) AS ROWNO
	FROM
	(
		SELECT	DISTINCT AccountingPeriodYear AS Yr
				, AccountingPeriodName		AS Period_Name	
				, AccountingPeriodNumber	AS Period		
				, AccountingPeriodStartDate	AS PeriodStart	
				, AccountingPeriodStopDate	AS PeriodStop	
		FROM MIS_Reports.dbo.Tableau_DimDate
		WHERE AccountingPeriodStartDate >= @PARM_BACKLOG_START 
			AND AccountingPeriodStopDate <= @PARM_BACKLOG_STOP
	) X
		LEFT OUTER JOIN
			(	
				SELECT	D.AccountingPeriodYear AS YR
						, D.AccountingPeriodNumber AS Period
						, COUNT(*) AS CT
				FROM dbo.Examinetics$EXM_Holidays H
					INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = H.holiday
				WHERE H.holiday BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
				GROUP BY D.AccountingPeriodYear
						, D.AccountingPeriodNumber
			) C ON C.YR = X.Yr
				AND C.Period = X.Period

	--select * from #TBL_BACKLOG_PERIODS

INSERT INTO #TBL_TEMP
	SELECT	CASE WHEN T.BOOKED_WO_Status = 1 THEN 0
				WHEN A.ROWNO <= 12	THEN 1
				WHEN A.ROWNO = 13	THEN 2
				WHEN A.ROWNO = 14	THEN 3
				WHEN A.ROWNO = 15	THEN 4 END AS Column_Sort
			, T.Yr
			, CASE WHEN A.ROWNO <= 13 THEN (SELECT Period FROM #TBL_BACKLOG_PERIODS WHERE ROWNO = 13) ELSE T.Period END AS Period
			, T.CSC			
			, T.Region_No		
			, T.Service_State	
			, T.WO_No			
			, CASE WHEN T.BOOKED_WO_Status = 1 THEN ROUND(COALESCE(WOL.WOL_Unit_Days, 0), 1) ELSE 0 END AS Unit_Days
			, CASE	WHEN T.BOOKED_WO_Status = 1 THEN 0
					WHEN A.ROWNO <= 12	THEN ROUND(COALESCE(WOL.WOL_Unit_Days, 0), 1) * 1.0
					WHEN A.ROWNO = 13	THEN ROUND(COALESCE(WOL.WOL_Unit_Days, 0), 1) * .9
					WHEN A.ROWNO = 14	THEN ROUND(COALESCE(WOL.WOL_Unit_Days, 0), 1) * .25
					WHEN A.ROWNO = 15	THEN ROUND(COALESCE(WOL.WOL_Unit_Days, 0), 1) * .10 END AS Backlog_Unit_Days

			, CASE WHEN T.BOOKED_WO_Status = 1 THEN COALESCE(WOL.WOL_OHS_Days, 0) ELSE 0 END AS OHS_Days
			, CASE	WHEN T.BOOKED_WO_Status = 1 THEN 0
					WHEN A.ROWNO <= 12	THEN ROUND(COALESCE(WOL.WOL_OHS_Days, 0), 1) * 1.0
					WHEN A.ROWNO = 13	THEN ROUND(COALESCE(WOL.WOL_OHS_Days, 0), 1) * .9
					WHEN A.ROWNO = 14	THEN ROUND(COALESCE(WOL.WOL_OHS_Days, 0), 1) * .25
					WHEN A.ROWNO = 15	THEN ROUND(COALESCE(WOL.WOL_OHS_Days, 0), 1) * .10 END AS Backlog_OHS_Days
	FROM
	(
		SELECT	D.AccountingPeriodYear			AS Yr
				, D.AccountingPeriodNumber		AS Period
				, WOH.[Account Administrator]	AS CSC
				, WOH.region_no					AS Region_No
				, WOH.[Service State]			AS Service_State
				, WOH.No_						AS WO_No
				, 1								AS BOOKED_WO_Status
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
			AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND WOH.[Account Administrator] IN (@PARM_CSC)
			AND ((NULLIF(WOH.warning_reason, '') IS NULL AND @PARM_WARNING = 0) OR @PARM_WARNING = 1)

		UNION ALL
		SELECT	D.AccountingPeriodYear			AS Yr
				, D.AccountingPeriodNumber		AS Period
				, WOH.[Account Administrator]	AS CSC
				, WOH.region_no					AS Region_No
				, WOH.[Service State]			AS Service_State
				, WOH.No_						AS WO_No
				, 0								AS BOOKED_WO_Status
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		WHERE S.Service_Date BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
			AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
			AND S.WO_Status NOT IN ('SCHEDULED', 'SERVICED', 'CLOSED', 'CANCELLED', 'LOST', 'BOOKED')
			AND WOH.[Account Administrator] IN (@PARM_CSC)
				AND ((NULLIF(WOH.warning_reason, '') IS NULL AND @PARM_WARNING = 0) OR @PARM_WARNING = 1)
	) T
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN dbo.uv_WOL_OHS_Unit_Days WOL ON WOL.WO_No = T.WO_No
		INNER JOIN #TBL_BACKLOG_PERIODS A ON A.Yr = T.Yr
										AND A.Period = T.Period

INSERT INTO #TBL_REGION
	SELECT	DISTINCT T.Region_No
			 , REPLACE(REPLACE(REPLACE(REPLACE(RM.name, '.HH', ''), '.HA', ''), ' - HH', ''), ' - HA', '') AS Region_Name
			, RES.Name	AS Region_Tech
			--, CASE WHEN RES.Name IS NOT NULL THEN 1 ELSE 0 END AS Tech_CT
	FROM #TBL_TEMP T
		INNER JOIN dbo.Examinetics$region_mgmt RM
				LEFT OUTER JOIN dbo.Examinetics$region_rule RR 
						INNER JOIN dbo.[Examinetics$Resource] RES ON RES.No_ = RR.target
															AND RES.Blocked = 0
					ON RR.region_no = RM.region_no
					AND RR.type = 'PERSON'
			ON RM.region_no = T.Region_No COLLATE Latin1_General_100_CI_AS
			AND RM.date_start <= @PARM_START_PERIOD
			AND (RM.date_stop <= @PARM_STOP_PERIOD OR NULLIF(RM.date_stop, '17530101') IS NULL)

--select * from #TBL_REGION

SELECT	X.CSC
		, ROW_NUMBER() OVER (PARTITION BY X.Region_Name ORDER BY X.Region_Name) AS ROW_No
		, X.Column_Sort					
		, X.Period
		, X.Period_Label
		, X.Service_State
		, X.Region_Name
		, STUFF((SELECT DISTINCT CHAR(10) + Region_Tech
				FROM #TBL_REGION 
				WHERE Region_Name = X.Region_Name 
				FOR XML PATH('')),1,1,'') AS Region_Tech
		, R.Tech_CT
		, X.GROUP1
		, X.GROUP2
		, X.GROUP1_SIZE
		, X.GROUP2_SIZE
		, X.Unit_Days
		, X.OHS_Days
		, X.UNIT_OHS_Days
		, X.Backlog_UNIT_OHS_Days
		, X.WKS
		, X.DYS
FROM
(
	SELECT	T.CSC
			, T.Column_Sort					
			, T.Period
			, CASE T.Column_Sort
				WHEN 1 THEN CASE WHEN PERIOD = 1 THEN 'P1' ELSE 'P1-P' + CONVERT(VARCHAR, PERIOD - 1) END + CHAR(10) + '100%'
				WHEN 2 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '90%'
				WHEN 3 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '25%'
				WHEN 4 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '10%' END AS Period_Label
			, T.Service_State
			, RG.Region_Name
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN RG.Region_Name
				WHEN 'STATE' THEN T.Service_State END AS GROUP1
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN T.Service_State
				WHEN 'STATE' THEN RG.Region_Name END AS GROUP2
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN '1.15in'
				WHEN 'STATE' THEN '.35in' END AS GROUP1_SIZE
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN '.35in'
				WHEN 'STATE' THEN '1.15in' END AS GROUP2_SIZE
			, SUM(T.Unit_Days) AS Unit_Days
			, SUM(T.OHS_Days) AS OHS_Days
			, SUM(CASE WHEN @PARM_UNIT_OHS = 'UNIT' THEN T.Unit_Days ELSE T.OHS_Days END) AS UNIT_OHS_Days
			, SUM(CASE WHEN @PARM_UNIT_OHS = 'UNIT' THEN T.Backlog_Unit_Days ELSE T.Backlog_OHS_Days END) AS Backlog_UNIT_OHS_Days
			, P.WKS
			, P.DYS
	FROM #TBL_TEMP T
		INNER JOIN 
			(
				SELECT  DISTINCT Region_No
						, Region_Name
				FROM #TBL_REGION
			) RG ON RG.Region_No = T.Region_No
		CROSS JOIN 
			(
				SELECT WKS, DYS
				FROM #TBL_BACKLOG_PERIODS 
				WHERE ROWNO = 13
			) P
	GROUP BY T.CSC
			, T.Column_Sort					
			, T.Period
			, CASE T.Column_Sort
				WHEN 1 THEN CASE WHEN PERIOD = 1 THEN 'P1' ELSE 'P1-P' + CONVERT(VARCHAR, PERIOD - 1) END + CHAR(10) + '100%'
				WHEN 2 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '90%'
				WHEN 3 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '25%'
				WHEN 4 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '10%' END
			, T.Service_State
			, RG.Region_Name
			, P.WKS
			, P.DYS
) X
	INNER JOIN
		(
			SELECT	Region_Name
					, COUNT(DISTINCT Region_Tech) AS Tech_CT
			FROM #TBL_REGION
			GROUP BY Region_Name
		) R ON R.Region_Name = X.Region_Name
ORDER BY CSC
		, COLUMN_SORT
		, GROUP1
		, GROUP2


