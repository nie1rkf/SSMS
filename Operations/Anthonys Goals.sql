
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE	@PARM_GROUPBY	VARCHAR(20)
DECLARE @PARM_AE		VARCHAR(800)

SET @PARM_PERIOD	= 'PERIOD 11 2017'
SET	@PARM_GROUPBY	= 'REGION'
--SET @PARM_AE		= 'RANDI.SHAW'
SET @PARM_AE		= 'ALL'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

--==================================================================================================================================================
-- Start Backlog Start and End Dates
--==================================================================================================================================================
-- @PARM_START_BACKLOG is set to 12 months back of current planning period
DECLARE @PARM_START_BACKLOG	DATETIME

SET @PARM_START_BACKLOG = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = 
								(SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriod(@PARM_START) COLLATE SQL_Latin1_General_CP1_CI_AS 
											+ ' ' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) - 1)))

--==================================================================================================================================================
-- Create the #TBL_BLACKLOG table
--==================================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_GOALS') IS NOT NULL
    DROP TABLE #TBL_GOALS

CREATE TABLE #TBL_GOALS
(
	CSC						VARCHAR(65)
	, UNIT_Days_BOOKED		DEC(10,2)
	, OHS_Days_BOOKED		DEC(10,2)
	, RPR_Revenue_BOOKED	DEC(10,2)
	, UNIT_Days_BACKLOG		DEC(10,2)
	, OHS_Days_BACKLOG		DEC(10,2)
	, RPR_Revenue_BACKLOG	DEC(10,2)
	, Unit_Goal				DEC(10,2)
	, OHS_Goal				DEC(10,2)
	, Revenue_Goal			DEC(10,2)
)

INSERT INTO #TBL_GOALS
	SELECT	A.CSC
			, A.UNIT_Days_BOOKED
			, A.OHS_Days_BOOKED
			, A.RPR_Revenue_BOOKED
			, B.UNIT_Days_BACKLOG
			, B.OHS_Days_BACKLOG
			, B.RPR_Revenue_BACKLOG
			, (B.UNIT_Days_BACKLOG * .8) +  A.UNIT_Days_BOOKED AS Unit_Goal
			, (B.OHS_Days_BACKLOG * .8) +  A.OHS_Days_BOOKED AS OHS_Goal
			, (B.RPR_Revenue_BACKLOG * .8) +  A.RPR_Revenue_BOOKED AS Revenue_Goal
	FROM
	(
		SELECT	WOH.[Account Administrator]	AS CSC
				, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0))		AS UNIT_Days_BOOKED
				, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_), 0))	AS OHS_Days_BOOKED
				, SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))					AS RPR_Revenue_BOOKED
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type = 'AUDIO'
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
		GROUP BY WOH.[Account Administrator]
	) A
		LEFT OUTER JOIN
			(
				SELECT	WOH.[Account Administrator]	AS CSC
						, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0)) AS UNIT_Days_BACKLOG
						, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_), 0)) AS OHS_Days_BACKLOG
						, SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))	AS RPR_Revenue_BACKLOG
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE S.Service_Date BETWEEN @PARM_START_BACKLOG AND @PARM_STOP 
					AND S.WO_Status NOT IN ('SCHEDULED', 'SERVICED', 'CLOSED', 'CANCELLED', 'LOST', 'BOOKED')
				GROUP BY WOH.[Account Administrator]
			) B ON B.CSC = A.CSC

SELECT * FROM #TBL_GOALS