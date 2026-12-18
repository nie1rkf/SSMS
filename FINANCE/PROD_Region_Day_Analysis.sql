
DECLARE @PARM_START			DATETIME
DECLARE	@PARM_STOP			DATETIME
DECLARE	@PARM_service_type	VARCHAR(20)
DECLARE @PARM_BOOK_TYPE		VARCHAR(20)

SET @PARM_START			= '12/31/2017'
SET	@PARM_STOP			= '12/29/2018'
SET	@PARM_service_type	= 'AUDIO'
SET @PARM_BOOK_TYPE		= 'UNIT'


IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Period				INT
	, region_no			VARCHAR(20)
	, region_name		VARCHAR(30)
	, reason_code		VARCHAR(10)
	, revenue_status	VARCHAR(20)
	, new_customer		VARCHAR(20)
	, Booked_Full_Days	DEC(38,2)
	, Booked_Half_Days	DEC(38,2)
)

IF OBJECT_ID('tempdb..#TBL_REGIONS') IS NOT NULL
	DROP TABLE #TBL_REGIONS

CREATE TABLE #TBL_REGIONS
(
	Period			INT
	, region_no		VARCHAR(20)
	, region_name	VARCHAR(30)
)

IF OBJECT_ID('tempdb..#TBL_Revenue_Analysis') IS NOT NULL
	DROP TABLE #TBL_Revenue_Analysis

CREATE TABLE #TBL_Revenue_Analysis
(
	Period			INT
	, region_no		VARCHAR(20)
	, RPR_Revenue	DEC(38,2)
)

-- generate Booked Analysis
IF @PARM_BOOK_TYPE = 'UNIT'
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	Period
				, region_no
				, region_name
				, reason_code
				, revenue_status
				, new_customer
				, SUM(Booked_Full_Days) AS Booked_Full_Days
				, SUM(Booked_Half_Days) AS Booked_Half_Days
		FROM
		(
			SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
					, REG.region_no
					, REG.name AS region_name
					, WOH.No_ AS WO_No
					, WOH.[Reason Code] AS reason_code
					, S.WO_Status AS revenue_status
					, WOH.[New Customer] AS new_customer
					--, CASE WHEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 1.0) > 0	THEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 1.0)		ELSE 0 END AS Booked_Full_Days
					, CASE WHEN COALESCE(F.Booked_Full_Days, 0) > 0 THEN COALESCE(F.Booked_Full_Days, 0) ELSE 0 END AS Booked_Full_Days
					--, CASE WHEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 0.5)/2 >0	THEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 0.5)/2	ELSE 0 END AS Booked_Half_Days
					, CASE WHEN COALESCE(H.Booked_Half_Days, 0) > 0 THEN COALESCE(H.Booked_Half_Days, 0) ELSE 0 END AS Booked_Half_Days
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				LEFT OUTER JOIN	dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
				LEFT OUTER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_])) AS Booked_Full_Days
						FROM dbo.[Examinetics$Work Order Line] WOL 
						WHERE WOL.Type = 'CHARGE'
							AND CHARINDEX('DAY-', WOL.No_) = 1
						GROUP BY [Work Order No_]
					) F ON F.WO_No = WOH.No_
				LEFT OUTER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_])) * .5 AS Booked_Half_Days
						FROM dbo.[Examinetics$Work Order Line] WOL 
						WHERE WOL.Type = 'CHARGE'
							AND CHARINDEX('HDAY-', WOL.No_) = 1
						GROUP BY [Work Order No_]
					) H ON H.WO_No = WOH.No_

			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND WOH.service_type = @PARM_service_type
		) T
		GROUP BY Period
				, region_no
				, region_name
				, reason_code
				, revenue_status
				, new_customer
END
ELSE
IF @PARM_BOOK_TYPE	= 'OHS'
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	Period
				, region_no
				, region_name
				, reason_code
				, revenue_status
				, new_customer
				, SUM(Booked_Full_Days) AS Booked_Full_Days
				, SUM(Booked_Half_Days) AS Booked_Half_Days
		FROM
		(
			SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
					, REG.region_no
					, REG.name AS region_name
					, WOH.No_ AS WO_No
					, WOH.[Reason Code] AS reason_code
					, S.WO_Status AS revenue_status
					, WOH.[New Customer] AS new_customer
					--, CASE WHEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 1.0) > 0	THEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 1.0)		ELSE 0 END AS Booked_Full_Days
					, CASE WHEN COALESCE(F.Booked_Full_Days, 0) + COALESCE(E.Extra_Techs, 0) > 0 THEN COALESCE(F.Booked_Full_Days, 0) + COALESCE(E.Extra_Techs, 0) ELSE 0 END AS Booked_Full_Days
					--, CASE WHEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 0.5)/2 >0	THEN dbo.uf_NAV_WOL_DayRates(WOH.No_, 0.5)/2	ELSE 0 END AS Booked_Half_Days
					, CASE WHEN COALESCE(H.Booked_Half_Days, 0) > 0 THEN COALESCE(H.Booked_Half_Days, 0) ELSE 0 END AS Booked_Half_Days
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				LEFT OUTER JOIN	dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
				LEFT OUTER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * C.OHS_day) AS Booked_Full_Days
						FROM dbo.[Examinetics$Work Order Line] WOL 
							INNER JOIN dbo.[Examinetics$Charge Code] C ON C.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
							AND C.OHS_day > 0
							AND CHARINDEX('DAY-', WOL.No_) = 1
						GROUP BY [Work Order No_]
					) F ON F.WO_No = WOH.No_
				LEFT OUTER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * C.OHS_day * .5) AS Booked_Half_Days
						FROM dbo.[Examinetics$Work Order Line] WOL 
							INNER JOIN dbo.[Examinetics$Charge Code] C ON C.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
							AND C.OHS_day > 0
							AND CHARINDEX('HDAY-', WOL.No_) = 1
						GROUP BY [Work Order No_]
					) H ON H.WO_No = WOH.No_
				LEFT OUTER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal(WOL.[Work Order No_], [Line No_]) * C.OHS_day) AS Extra_Techs
						FROM dbo.[Examinetics$Work Order Line] WOL
							INNER JOIN dbo.[Examinetics$Charge Code] C ON C.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
							AND C.OHS_day > 0
							AND CHARINDEX('TECH FEE', WOL.No_) = 1
						GROUP BY [Work Order No_]
					) E ON E.WO_No = WOH.No_
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND WOH.service_type = @PARM_service_type
		) T
		GROUP BY Period
				, region_no
				, region_name
				, reason_code
				, revenue_status
				, new_customer
END

--SELECT * FROM #TBL_TEMP WHERE revenue_status IN ('OPEN')

--generate Revenue Analysis
INSERT INTO #TBL_Revenue_Analysis
	SELECT	Period
			, region_no
			, SUM(RPR_Revenue) AS RPR_Revenue
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
				, REG.region_no
				, REG.name AS region_name
				, WOH.No_ AS WO_No
				, WOH.[Reason Code] AS reason_code
				, S.WO_Status AS revenue_status
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WO_no, 'OPEN', NULL, 'ALL') AS RPR_Revenue
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN	dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type = @PARM_service_type
	) T
	WHERE revenue_status NOT IN ('LOST','CANCELLED')
	GROUP BY Period
			, region_no

--select * from #TBL_Revenue_Analysis

-- generate Temp Table which contains all current regions by Period
INSERT INTO #TBL_REGIONS
	SELECT	A.Period_No		AS Period
			, B.region_no	AS region_no
			, B.region_name		AS region_name
	FROM
	(
		SELECT DISTINCT Period_No 
		FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
		WHERE Period_No BETWEEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START) AND MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)
	) A

	CROSS JOIN
		( 
			SELECT	R.[name] AS region_name
					, R.region_no
			FROM dbo.Examinetics$region_mgmt R
				INNER JOIN
					(
						SELECT DISTINCT region_no
						FROM #TBL_TEMP
						UNION
						SELECT DISTINCT region_no
						FROM #TBL_Revenue_Analysis
					) T ON T.region_no = R.region_no COLLATE SQL_Latin1_General_CP1_CI_AS
			--WHERE date_start <= GETDATE()
			--	AND (date_stop >= GETDATE() OR YEAR(date_stop) = 1753)
		) B
	WHERE (@PARM_service_type = 'AUDIO' AND B.region_name NOT IN ('XRAY','MMP','NESS','DATASVCS','PROSVCS'))
		OR (@PARM_service_type = 'MMP'	AND B.region_name IN ('MMP'))
		OR (@PARM_service_type = 'XRAY'	AND B.region_name IN ('XRAY'))
		OR (@PARM_service_type = 'NESS' AND B.region_name IN ('NESS'))

--SELECT * FROM #TBL_REGIONS order by region_name

---------------------------------------------------------------------------------------------
-- generate the Completed Analysis
SELECT	R.Period
		, R.region_no
		, R.region_name
		, CASE WHEN BK.Booked_Days		> 0 THEN BK.Booked_Days		ELSE NULL END AS 'Booked Days'
		, CASE WHEN BK.Booked_Half		> 0 THEN BK.Booked_Half		ELSE NULL END AS 'Booked Half'
		, CASE WHEN BA.Backlog_Days		> 0 THEN BA.Backlog_Days	ELSE NULL END AS 'Backlog Days'
		, CASE WHEN BA.Backlog_Half		> 0 THEN BA.Backlog_Half	ELSE NULL END AS 'Backlog Half'
		, CASE WHEN LO.Lost_Days		> 0 THEN LO.Lost_Days		ELSE NULL END AS 'Lost Days'
		, CASE WHEN LO.Lost_Half		> 0 THEN LO.Lost_Half		ELSE NULL END AS 'Lost Half'
		, CASE WHEN CA.Cancelled_Days	> 0 THEN CA.Cancelled_Days	ELSE NULL END AS 'Cancelled Days'
		, CASE WHEN CA.Cancelled_Half	> 0 THEN CA.Cancelled_Half	ELSE NULL END AS 'Cancelled Half'
		, CASE WHEN NEW.New_Days		> 0 THEN NEW.New_Days		ELSE NULL END AS 'New Days'
		, CASE WHEN NEW.New_Half		> 0 THEN NEW.New_Half		ELSE NULL END AS 'New Half'
		, CASE WHEN RPR_Revenue			> 0 THEN RPR_Revenue		ELSE NULL END AS 'Revenue'           
FROM #TBL_REGIONS R
	LEFT OUTER JOIN	
		(
			SELECT	region_no
					, Period
					, CASE WHEN SUM(Booked_Full_Days) > 0	THEN SUM(Booked_Full_Days)	ELSE NULL	END AS Booked_Days
					, CASE WHEN SUM(Booked_Half_Days) > 0	THEN SUM(Booked_Half_Days)	ELSE NULL	END AS Booked_Half
			FROM #TBL_TEMP
			WHERE revenue_status NOT IN ('OPEN','LOST', 'CANCELLED')
			GROUP BY region_no
					, Period
		) BK ON BK.region_no = R.region_no
			AND BK.Period = R.Period
	LEFT OUTER JOIN	
		(
			SELECT	region_no
					, Period
					, CASE WHEN SUM(Booked_Full_Days) > 0	THEN SUM(Booked_Full_Days)	ELSE NULL	END AS Backlog_Days
					, CASE WHEN SUM(Booked_Half_Days) > 0	THEN SUM(Booked_Half_Days)	ELSE NULL	END AS Backlog_Half
			FROM #TBL_TEMP
			WHERE revenue_status IN ('OPEN')
			GROUP BY region_no
					, Period
		) BA ON BA.region_no = R.region_no
			AND BA.Period = R.Period
	LEFT OUTER JOIN	
		(
			SELECT	region_no
					, Period
					, CASE WHEN SUM(Booked_Full_Days) > 0	THEN SUM(Booked_Full_Days)	ELSE NULL	END AS Lost_Days
					, CASE WHEN SUM(Booked_Half_Days) > 0	THEN SUM(Booked_Half_Days)	ELSE NULL	END AS Lost_Half
			FROM #TBL_TEMP
			WHERE revenue_status IN ('LOST')
				AND reason_code COLLATE Latin1_General_CI_AS NOT IN (SELECT * FROM MIS_Reports.dbo.uv_NAV_CON_Variance)
			GROUP BY region_no
					, Period
		) LO ON LO.region_no = R.region_no
			AND LO.Period = R.Period
	LEFT OUTER JOIN	
		(
			SELECT	region_no
					, Period
					, CASE WHEN SUM(Booked_Full_Days) > 0	THEN SUM(Booked_Full_Days)	ELSE NULL	END AS Cancelled_Days
					, CASE WHEN SUM(Booked_Half_Days) > 0	THEN SUM(Booked_Half_Days)	ELSE NULL	END AS Cancelled_Half
			FROM #TBL_TEMP
			WHERE revenue_status IN ('CANCELLED')
			GROUP BY region_no
					, Period
		) CA ON CA.region_no = R.region_no
			AND CA.Period = R.Period
	LEFT OUTER JOIN	
		(
			SELECT	region_no
					, Period
					, CASE WHEN SUM(Booked_Full_Days) > 0	THEN SUM(Booked_Full_Days)	ELSE NULL	END AS New_Days
					, CASE WHEN SUM(Booked_Half_Days) > 0	THEN SUM(Booked_Half_Days)	ELSE NULL	END AS New_Half
			FROM #TBL_TEMP
			WHERE revenue_status NOT IN('LOST','CANCELLED','OPEN')
				AND new_customer = 'NEW'
			GROUP BY region_no
					, Period
		) NEW ON NEW.region_no = R.region_no
			AND NEW.Period = R.Period

	LEFT OUTER JOIN	
		(
			SELECT	Period
					, region_no
					, SUM(RPR_Revenue) AS RPR_Revenue
			FROM #TBL_Revenue_Analysis
			GROUP BY region_no
					, Period
		) RA ON RA.region_no = R.region_no
			AND RA.Period = R.Period 
ORDER BY R.region_name
		, R.Period