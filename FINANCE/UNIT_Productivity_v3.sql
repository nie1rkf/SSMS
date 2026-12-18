DECLARE @PARM_PERIOD	VARCHAR(31)
SET @PARM_PERIOD = 'Period 10 2018'

DECLARE @PARM_GROUPBY	VARCHAR(20)
DECLARE @PARM_CSC		VARCHAR(65)

SET @PARM_GROUPBY = 'CSC'
SET @PARM_CSC	= 'AHEADY'


DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

-- select * from MIS_Reports.dbo.uv_NAV_AccountingPeriods

IF OBJECT_ID('tempdb..#TBL_DAYS') IS NOT NULL
    DROP TABLE #TBL_DAYS

CREATE TABLE #TBL_DAYS
(
	Period				VARCHAR(25)
	, Capacity_Day		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	RES_No	VARCHAR(25)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Period			VARCHAR(25)
	, Res_No		VARCHAR(30)
	, Capacity_Day	DEC(10,2)
	, PROD_Days		DEC(10,2)
	, Revenue		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period			VARCHAR(25)
	, Res_No		VARCHAR(30)
	, RES_Name		VARCHAR(50)
	, Capacity_Day	DEC(10,2)
	, PROD_Days		DEC(10,2)
	, Revenue		DEC(10,2)
)

--============================================================================================================
-- Create CTE with all the dates within the parameter date range
--============================================================================================================
;WITH CTE
AS
(
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(CONVERT(DATETIME, @PARM_START)) AS Period
			, MIS_Reports.dbo.uf_NAV_DateDays(CONVERT(DATETIME, @PARM_START), CONVERT(DATETIME, @PARM_START), 'FULL') AS Capacity_Day
			, CONVERT(DATETIME, @PARM_START) AS Service_Date

	UNION ALL
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(DATEADD(DAY, 1, Service_Date)) AS Period
			, MIS_Reports.dbo.uf_NAV_DateDays(DATEADD(DAY, 1, Service_Date), DATEADD(DAY, 1, Service_Date), 'FULL') AS Capacity_Day
			, DATEADD(DAY, 1, Service_Date) AS Service_Date
    FROM CTE
    WHERE Service_Date < @PARM_STOP
)

INSERT INTO #TBL_DAYS (Period, Capacity_Day)
	SELECT	Period
			, SUM(Capacity_Day) AS Capacity_Day
	FROM CTE
	GROUP BY Period
OPTION (MAXRECURSION 1000)

--SELECT * FROM #TBL_DAYS
--============================================================================================================
-- Create temp table with all the Fixed Assets (UNITS) with in the parameter date range
--============================================================================================================
INSERT INTO #TBL_RES_NO
	SELECT No_ AS RES_No
	FROM dbo.[Examinetics$Fixed Asset]
	WHERE Inactive = 0
		AND Blocked = 0
		AND [Resource Type] = 2
		AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT', 'MMP-UNIT')

--============================================================================================================
-- Insert BOOKED WO's from Navision
--============================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	X.Period
			, X.Res_no
			, D.Capacity_Day
			, SUM(X.PROD_Days) AS PROD_Days
			, SUM(X.Revenue) AS Revenue
	FROM
	(
		SELECT	DISTINCT MIS_Reports.dbo.uf_NAV_AccountingPeriod(RSE.Date) AS Period
				, RSE.No_ AS Res_no
				, MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(RSE.[Work Order No_], 'UNIT') AS PROD_Days
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(RSE.[Work Order No_], 1, 0) AS Revenue
		FROM #TBL_RES_NO FA
			LEFT OUTER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.No_ = FA.RES_No COLLATE Latin1_General_100_CI_AS
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					ON WOH.No_ = RSE.[Work Order No_]
			LEFT OUTER JOIN dbo.[Examinetics$Resource] R ON R.No_ = RSE.No_
		WHERE Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND RSE.Type = 2
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'SHIFT'
			AND	WOH.service_type = 'AUDIO'
			AND WOH.NUT_program = 0
	) X
		INNER JOIN #TBL_DAYS D ON D.Period = X.Period
	GROUP BY X.Period
			, X.Res_no
			, D.Capacity_Day

select * from #TBL_TEMP ORDER BY Res_No
/*
--============================================================================================================
-- Create #TBL_FINAL table
--============================================================================================================
INSERT INTO #TBL_FINAL
	SELECT	Period
			, Res_No
			, RES_Name
			, MIS_Reports.dbo.uf_NAV_DateDays(Service_Date, Service_Date, 'FULL') AS Capacity_Day
			, PROD_Days
			, CONVERT(INT, ROUND(COALESCE(Unit_DayRevenue, 0), 0)) AS Unit_DayRevenue
	FROM #TBL_TEMP

SELECT	Period
		, Res_No				
		, RES_Name			
		, Service_Date
		, SUM(Capacity_Day)		AS Capacity_Day	
		, SUM(PROD_Days)		AS PROD_Days	
		, SUM(Unit_DayRevenue)	AS Unit_DayRevenue
FROM
(
	SELECT	T.Period
			, T.Res_No				
			, T.RES_Name			
			, T.Service_Date
			, T.Capacity_Day
			, T.PROD_Days		
			, T.Unit_DayRevenue	
	FROM #TBL_FINAL T
	--where CSC_Owner = 'Not Assigned'
) X
GROUP BY Period
		, Res_No				
		, RES_Name			
		, Service_Date
ORDER BY Service_Date
		, RES_no

--ORDER BY CSC_User
--		, Service_Date
--		, RES_no
*/