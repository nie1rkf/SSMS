
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE	@PARM_GROUPBY	VARCHAR(20)
DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_UNIT_OHS	VARCHAR(20)

SET @PARM_PERIOD	= 'PERIOD 10 2020'
SET	@PARM_GROUPBY	= 'REGION'
SET @PARM_CSC		= 'ALYSIA.MOORE'
SET @PARM_UNIT_OHS	= 'UNIT'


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
											+ ' ' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START_PERIOD) - 1)))
-- @PARM_BACKLOG_STOP is set 2 months ahead of current planning period
SET @PARM_BACKLOG_STOP = COALESCE((SELECT CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(MIS_Reports.dbo.uf_NAV_AccountingPeriodNext(MIS_Reports.dbo.uf_NAV_AccountingPeriodNext(@PARM_STOP_PERIOD)))))), DATEADD(MONTH, 2, EOMONTH(@PARM_STOP_PERIOD)))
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
/*
IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	COLUMN_SORT				INT
	, PERIOD				INT
	, CSC					VARCHAR(65)
	, Region_No				VARCHAR(20)
	, Region_Name			VARCHAR(30)
	--, Region_Tech			VARCHAR(50)
	, Service_State			VARCHAR(10)
	, UNIT_Days				DEC(10,2)
	, ADJ_BACKLOG_UNIT_Days	DEC(10,2)
	, OHS_Days				DEC(10,2)
	, ADJ_BACKLOG_OHS_Days	DEC(10,2)
)
*/
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Period					INT
	, CSC					VARCHAR(65)
	, Region_No				VARCHAR(20)
	, Service_State			VARCHAR(10)
	, WO_No					VARCHAR(20)
	, Unit_Days				DEC(10,2)
	, ADJ_BACKLOG_UNIT_Days	DEC(10,2)
	, OHS_Days				DEC(10,2)
	, ADJ_BACKLOG_OHS_Days	DEC(10,2)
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
				WHERE holiday BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
				GROUP BY D.AccountingPeriodYear
						, D.AccountingPeriodNumber
			) C ON C.YR = X.Yr
				AND C.Period = X.Period

--	select * from #TBL_BACKLOG_PERIODS

--INSERT INTO #TBL_TEMP
	SELECT	T.Yr
			, T.Period
			, T.CSC			
			, T.Region_No		
			, T.Service_State	
			, T.WO_No			
			, COALESCE(WOL.WOL_Unit_Days, 0) AS Unit_Days
			, CASE	WHEN A.ROWNO <= 13	THEN COALESCE(WOL.WOL_Unit_Days, 0) * .9
					WHEN A.ROWNO = 14	THEN COALESCE(WOL.WOL_Unit_Days, 0) * .25
					WHEN A.ROWNO = 15	THEN COALESCE(WOL.WOL_Unit_Days, 0) * .10 END AS ADJ_BACKLOG_UNIT_Days
			, COALESCE(WOL.WOL_OHS_Days, 0)	AS OHS_Days
			, CASE	WHEN A.ROWNO <= 13	THEN COALESCE(WOL.WOL_OHS_Days, 0) * .9
					WHEN A.ROWNO = 14	THEN COALESCE(WOL.WOL_OHS_Days, 0) * .25
					WHEN A.ROWNO = 15	THEN COALESCE(WOL.WOL_OHS_Days, 0) * .10 END AS ADJ_BACKLOG_OHS_Days
	FROM
	(
		SELECT	D.AccountingPeriodYear			AS Yr
				, D.AccountingPeriodNumber		AS Period
				, WOH.[Account Administrator]	AS CSC
				, WOH.region_no					AS Region_No
				, WOH.[Service State]			AS Service_State
				, WOH.No_						AS WO_No
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
			AND WOH.service_type = 'AUDIO'
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND WOH.[Account Administrator] IN (@PARM_CSC)

		UNION ALL
		SELECT	D.AccountingPeriodYear			AS Yr
				, D.AccountingPeriodNumber		AS Period
				, WOH.[Account Administrator]	AS CSC
				, WOH.region_no					AS Region_No
				, WOH.[Service State]			AS Service_State
				, WOH.No_						AS WO_No
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		WHERE S.Service_Date BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
			AND WOH.service_type = 'AUDIO'
			AND S.WO_Status NOT IN ('SCHEDULED', 'SERVICED', 'CLOSED', 'CANCELLED', 'LOST', 'BOOKED')
			AND WOH.[Account Administrator] IN (@PARM_CSC)
	) T
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, S.WO_Status
								, WOL.Type AS WOL_Type
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
							AND  WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) WOL ON WOL.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN #TBL_BACKLOG_PERIODS A ON A.Yr = T.Yr
											AND A.Period = T.Period


/*
--INSERT INTO #TBL_TEMP
	SELECT	1 AS SORT
			, Period
			, CSC
			, Region_No
			, Region_Name
			--, Region_Tech
			, Service_State
			, SUM(UNIT_Days) AS UNIT_Days
			, NULL AS ADJ_BACKLOG_UNIT_Days
			, SUM(OHS_Days) AS OHS_Days
			, NULL AS ADJ_BACKLOG_OHS_Days
	FROM
	(
		SELECT	D.AccountingPeriodNumber AS Period
				, WOH.[Account Administrator]	AS CSC
				, WOH.region_no					AS Region_No
				, REPLACE(REPLACE(RM.name, '.HH', ''), '.HA', '')	AS Region_Name
				--, RES.Name						AS Region_Tech
				, WOH.[Service State]			AS Service_State
				, COALESCE(WOL.WOL_Unit_Days, 0) AS Unit_Days
				, COALESCE(WOL.WOL_OHS_Days, 0)	AS OHS_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			INNER JOIN dbo.Examinetics$region_mgmt RM
			--		LEFT OUTER JOIN dbo.Examinetics$region_rule RR 
			--				INNER JOIN dbo.[Examinetics$Resource] RES ON RES.No_ = RR.target
			--			ON RR.region_no = RM.region_no
			--			AND RR.type = 'PERSON'
				ON RM.region_no = WOH.region_no
				AND RM.date_start <= @PARM_START_PERIOD
				AND (RM.date_stop <= @PARM_STOP_PERIOD OR NULLIF(RM.date_stop, '17530101') IS NULL)
			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
							, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
					FROM
					(
						SELECT	WO_No
								, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
								, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
										THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, S.WO_Status
									, WOL.Type AS WOL_Type
									, WOL.No_ AS WOL_Item
									, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													 CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																	CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																		ELSE WOL.[No_ Completed] END END END
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
									, CHARGE.OHS_day AS Charge_OHS_day
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
							WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
								AND  WOL.Type = 'CHARGE'
						) T
					) B	
					GROUP BY B.WO_No
				) WOL ON WOL.WO_No = WOH.No_		
		WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
			AND WOH.service_type = 'AUDIO'
			AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
			AND WOH.[Account Administrator] IN (@PARM_CSC)
	) X
	GROUP BY Period
			, CSC
			, Region_No
			, Region_Name
			--, Region_Tech
			, Service_State

--INSERT INTO #TBL_TEMP
	SELECT	COLUMN_SORT
			, PERIOD
			, CSC
			, Region_No
			, Region_Name
			--, Region_Tech
			, Service_State
			, SUM(UNIT_Days) 				AS UNIT_Days
			, SUM(ADJ_BACKLOG_UNIT_Days)	AS ADJ_BACKLOG_UNIT_Days
			, SUM(OHS_Days)					AS OHS_Days
			, SUM(ADJ_BACKLOG_OHS_Days)		AS ADJ_BACKLOG_OHS_Days
	FROM
	(
		SELECT	CASE	WHEN A.ROWNO <= 13	THEN 2
						WHEN A.ROWNO = 14	THEN 3
						WHEN A.ROWNO = 15	THEN 4 END AS COLUMN_SORT
				, CASE WHEN A.ROWNO <= 13 
					THEN (SELECT PERIOD FROM #TBL_BACKLOG_PERIODS WHERE ROWNO = 13)
					ELSE A.PERIOD END AS PERIOD
				, T.CSC
				, T.Region_No
				, T.Region_Name
				--, T.Region_Tech
				, T.Service_State
				, T.UNIT_Days
				, CASE	WHEN ROWNO <= 13	THEN T.UNIT_Days * .9
						WHEN ROWNO = 14		THEN T.UNIT_Days * .25
						WHEN ROWNO = 15		THEN T.UNIT_Days * .10 END AS ADJ_BACKLOG_UNIT_Days
				, OHS_Days
				, CASE	WHEN ROWNO <= 13	THEN T.OHS_Days * .9
						WHEN ROWNO = 14		THEN T.OHS_Days * .25
						WHEN ROWNO = 15		THEN T.OHS_Days * .10 END AS ADJ_BACKLOG_OHS_Days
		FROM
		(
			SELECT	CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(S.Service_Date))) AS PeriodStop
					, WOH.No_ AS WO_No
					, WOH.[Account Administrator]	AS CSC
					, WOH.region_no					AS Region_No
					, REPLACE(REPLACE(RM.name, '.HH', ''), '.HA', '')	AS Region_Name
					--, RES.Name						AS Region_Tech
					, WOH.[Service State]			AS Service_State
					, COALESCE(WOL.WOL_Unit_Days, 0) AS Unit_Days
					, COALESCE(WOL.WOL_OHS_Days, 0)	AS  OHS_Days
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN dbo.Examinetics$region_mgmt RM
				--		LEFT OUTER JOIN dbo.Examinetics$region_rule RR 
				--				INNER JOIN dbo.[Examinetics$Resource] RES ON RES.No_ = RR.target
				--			ON RR.region_no = RM.region_no
				--			AND RR.type = 'PERSON'
					ON RM.region_no = WOH.region_no
					AND RM.date_start <= @PARM_START_PERIOD
					AND (RM.date_stop <= @PARM_STOP_PERIOD OR NULLIF(RM.date_stop, '17530101') IS NULL)

				-- WOL_OHS_Days & WOL_Unit_Days
				LEFT OUTER JOIN
					(
						SELECT	WO_No
								, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
								, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
						FROM
						(
							SELECT	WO_No
									, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
											THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
									, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND WOL_Type = 'CHARGE' AND (WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%') 
											THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
							FROM
							(
								SELECT	WOH.No_ AS WO_No
										, S.WO_Status
										, WOL.Type AS WOL_Type
										, WOL.No_ AS WOL_Item
										, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
														 CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
																ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																		CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																			ELSE WOL.[No_ Completed] END END END
														, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
																WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
																WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
																WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
																WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
										, CHARGE.OHS_day AS Charge_OHS_day
								FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
									INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
									INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
									LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
								WHERE S.Service_Date BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
									AND  WOL.Type = 'CHARGE'
							) T
						) B	
						GROUP BY B.WO_No
					) WOL ON WOL.WO_No = WOH.No_		
			WHERE S.Service_Date BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
				AND WOH.service_type = 'AUDIO'
				AND S.WO_Status NOT IN ('SCHEDULED', 'SERVICED', 'CLOSED', 'CANCELLED', 'LOST', 'BOOKED')
				AND WOH.[Account Administrator] IN (@PARM_CSC)
		) T
			INNER JOIN #TBL_BACKLOG_PERIODS A ON A.PeriodStop = T.PeriodStop
	) X
	where Region_Name = '8_MAN_CALIFORNIA'
	GROUP BY COLUMN_SORT
			, PERIOD
			, CSC
			, Region_No
			, Region_Name
			--, Region_Tech
			, Service_State

*/
/*
--SELECT * FROM #TBL_TEMP
SELECT	CSC
		, COLUMN_SORT					
		, PERIOD
		, Period_Label
		, GROUP1
		, GROUP2
		, UNIT_OHS_Days
		, ADJ_BACKLOG_UNIT_OHS_Days
		, UNIT_Days
		, OHS_Days
		, ADJ_BACKLOG_UNIT_Days
		, ADJ_BACKLOG_OHS_Days
		, WKS
		, DYS
FROM
(
	SELECT	T.CSC
			, T.COLUMN_SORT					
			, T.PERIOD
			, CASE COLUMN_SORT
				WHEN 1 THEN CASE WHEN PERIOD = 1 THEN 'P1' ELSE 'P1-P' + CONVERT(VARCHAR, PERIOD - 1) END + CHAR(10) + '100%'
				WHEN 2 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '90%'
				WHEN 3 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '25%'
				WHEN 4 THEN 'P' + CONVERT(VARCHAR, PERIOD) + CHAR(10) + '5%' END AS Period_Label
				
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN T.Region_Name
				WHEN 'STATE' THEN T.Service_State END AS GROUP1
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN T.Service_State
				WHEN 'STATE' THEN T.Region_Name END AS GROUP2
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN '1.15in'
				WHEN 'STATE' THEN '.35in' END AS GROUP1_SIZE
			, CASE @PARM_GROUPBY
				WHEN 'REGION' THEN '.35in'
				WHEN 'STATE' THEN '1.15in' END AS GROUP2_SIZE

			, CASE WHEN @PARM_UNIT_OHS = 'UNIT' THEN T.UNIT_Days ELSE T.OHS_Days END AS UNIT_OHS_Days
			, CASE WHEN @PARM_UNIT_OHS = 'UNIT' THEN T.ADJ_BACKLOG_UNIT_Days ELSE T.ADJ_BACKLOG_OHS_Days END AS ADJ_BACKLOG_UNIT_OHS_Days
			, T.UNIT_Days
			, T.OHS_Days
			, T.ADJ_BACKLOG_UNIT_Days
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
	--WHERE T.CSC = 'ALYSIA.MOORE'
	--AND CASE @PARM_GROUPBY
	--			WHEN 'REGION' THEN T.Region_Name
	--			WHEN 'STATE' THEN T.Service_State END = '8_MAN_CALIFORNIA'
) X
ORDER BY CSC
		, COLUMN_SORT
		, GROUP1
		, GROUP2
*/