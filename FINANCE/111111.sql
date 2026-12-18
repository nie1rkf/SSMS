declare @PARM_PERIOD	VARCHAR(50)
set @PARM_PERIOD = 'PERIOD 11 2017'

	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME

	SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
	SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

	--==================================================================================================================================================
	-- Start Backlog Start and End Dates
	--==================================================================================================================================================
	-- @PARM_BACKLOG_START is set to 12 months back of current planning period
	DECLARE @PARM_BACKLOG_START	DATETIME
	DECLARE @PARM_BACKLOG_STOP	DATETIME

	SET @PARM_BACKLOG_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = 
									(SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriod(@PARM_START) COLLATE SQL_Latin1_General_CP1_CI_AS 
												+ ' ' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(@PARM_START) - 1)))
	SET @PARM_BACKLOG_STOP = @PARM_STOP
--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] WHERE [Work Order No_] = '409952' AND Purpose = 'SHIFT'
	SELECT	X.CSC
			, X.Period
			, ROW_NUMBER() OVER (PARTITION BY X.CSC ORDER BY X.WeekOf) AS Week_Num
			, X.WeekOf
			, X.BOOKED_WO_CT
			, X.CANCELLED_WO_CT
			, X.Unit_Days
			, X.OHS_Days
			, X.BOOKED_RPR_revenue
			, x.CANCELLED_RPR_revenue
			, COALESCE(BL.BACKLOG_Unit_Days, 0)		AS BACKLOG_Unit_Days
			, COALESCE(BL.BACKLOG_OHS_Days, 0)		AS BACKLOG_OHS_Days
			, COALESCE(BL.BACKLOG_RPR_revenue, 0)	AS BACKLOG_RPR_revenue
	FROM
	(
		SELECT	WOH.[Account Administrator] AS CSC
				, dbo.uf_NAV_AccountingPeriod(DATEADD(DAY, - (DATEPART(WEEKDAY, CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END) - 1), CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END)) AS Period
				, DATEADD(DAY, - (DATEPART(WEEKDAY, CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END) - 1), CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END) AS WeekOf
				, SUM(CASE WHEN S.WO_Status <> 'CANCELLED' THEN 1 ELSE 0 END) AS BOOKED_WO_CT
				, SUM(CASE WHEN S.WO_Status = 'CANCELLED' THEN 1 ELSE 0 END) AS CANCELLED_WO_CT
				, SUM(COALESCE(RSE.UNIT_Days, 0)) AS Unit_Days
				, SUM(COALESCE(OHS.OHS_Days, 0))	AS OHS_Days
				, SUM(CASE WHEN S.WO_Status <> 'CANCELLED' THEN dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) ELSE 0 END)	AS BOOKED_RPR_revenue
				, SUM(CASE WHEN S.WO_Status = 'CANCELLED' THEN dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) ELSE 0 END)	AS CANCELLED_RPR_revenue
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT 	WO_No
							, SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) AS UNIT_Days
					FROM
					(
						SELECT	RSE1.[Work Order No_] AS WO_No
								, RSE1.No_	AS UNIT_No
								, dbo.uf_NAV_Contract_DayHours(0.5, WOH1.[Customer No_], WOH1.[Service Start Date], 1) AS Contract_Day
								, CASE WHEN YEAR(RSE1.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE1.Date)) ELSE NULL END AS Shift_Day
								, SUM(dbo.uf_NAV_TimeDuration(RSE1.[screening_start], RSE1.[screening_stop])) AS Shift_Duration
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE1
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1 ON WOH1.No_ = RSE1.[Work Order No_]
						WHERE RSE1.Purpose = 'SHIFT'
							AND RSE1.Type = 2
							AND RSE1.No_ <> ''
							AND RSE1.Date BETWEEN @PARM_START AND @PARM_STOP
						GROUP BY RSE1.[Work Order No_]
								, RSE1.No_
								, CASE WHEN YEAR(RSE1.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE1.Date)) ELSE NULL END
								, WOH1.[Customer No_]
								, WOH1.[Service Start Date]
					) AA
					GROUP BY WO_No
				) RSE ON RSE.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT 	WO_No
							, SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) AS OHS_Days
					FROM
					(
						SELECT	OHS1.[Work Order No_] AS WO_No
								, OHS1.No_	AS UNIT_No
								, dbo.uf_NAV_Contract_DayHours(0.5, WOH1.[Customer No_], WOH1.[Service Start Date], 1) AS Contract_Day
								, CASE WHEN YEAR(OHS1.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, OHS1.Date)) ELSE NULL END AS Shift_Day
								, SUM(dbo.uf_NAV_TimeDuration(OHS1.[screening_start], OHS1.[screening_stop])) AS Shift_Duration
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] OHS1
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1 ON WOH1.No_ = OHS1.[Work Order No_]
						WHERE OHS1.Purpose = 'SHIFT'
							AND OHS1.Type = 1
							AND OHS1.No_ <> ''
							AND OHS1.Date BETWEEN @PARM_START AND @PARM_STOP
						GROUP BY OHS1.[Work Order No_]
								, OHS1.No_
								, CASE WHEN YEAR(OHS1.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, OHS1.Date)) ELSE NULL END
								, WOH1.[Customer No_]
								, WOH1.[Service Start Date]
					) BB
					GROUP BY WO_No
				) OHS ON OHS.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	U.[USER ID] AS CSC
							, E.[LAST NAME] + ', ' + E.[FIRST NAME] AS CSC_NAME
					FROM EXM_NAVISION.dbo.[Examinetics$User Setup] U
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
					WHERE U.role_primary = 'ACCT_ADMIN'
						AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
				) A ON A.CSC = WOH.[Account Administrator]
		WHERE ((S.Service_Date BETWEEN @PARM_START AND @PARM_STOP AND S.WO_Status <> 'CANCELLED')
				OR (WOH.date_cancelled BETWEEN @PARM_START AND @PARM_STOP AND S.WO_Status = 'CANCELLED'))
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'REQUESTED')
		GROUP BY WOH.[Account Administrator]
				, dbo.uf_NAV_AccountingPeriod(DATEADD(DAY, - (DATEPART(WEEKDAY, CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END) - 1), CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END))
				, DATEADD(DAY, - (DATEPART(WEEKDAY, CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END) - 1), CASE WHEN S.WO_Status <> 'CANCELLED' THEN S.Service_Date ELSE WOH.date_cancelled END)
	) X
		LEFT OUTER JOIN
			(
				SELECT	CSC
						, SUM(COALESCE(Unit_Days, 0))	AS BACKLOG_Unit_Days
						, SUM(COALESCE(OHS_Days, 0))	AS BACKLOG_OHS_Days
						, SUM(COALESCE(RPR_revenue, 0))	AS BACKLOG_RPR_revenue
				FROM
				(
					SELECT	WOH.[Account Administrator]	AS CSC
							, WOH.No_					AS WO_No
							, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)			AS Unit_Days
							, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)	AS OHS_Days
							, dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					WHERE S.Service_Date BETWEEN @PARM_BACKLOG_START AND @PARM_BACKLOG_STOP
						AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')
				) X
				GROUP BY CSC
			) BL ON BL.CSC = X.CSC
	ORDER BY X.CSC
			, X.WeekOf