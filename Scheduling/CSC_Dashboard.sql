USE [MIS_Reports]
GO

/****** Object:  StoredProcedure [dbo].[up_Tableau_NAV_RPR_WOs]    Script Date: 12/20/2018 3:08:50 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [dbo].[up_Tableau_CSC_Dashboard]
AS
	SET NOCOUNT ON;  

	DECLARE @PARM_PERIOD	VARCHAR(50)
	SET @PARM_PERIOD = 'PERIOD 12 2018'

	DECLARE @PARM_START	DATETIME
	SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

	DECLARE @PARM_BACKLOGSTART	DATETIME
	DECLARE @PARM_BACKLOGSTOP	DATETIME
	SET @PARM_BACKLOGSTART = DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_Start) - 1, 0)
	SET @PARM_BACKLOGSTOP = (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_START'))
	DROP TABLE #TBL_START;

	CREATE TABLE #TBL_START
	(
		Log_Entry			DATETIME
		, WO_No				VARCHAR(20)
		, WO_Status			VARCHAR(20)
		, Service_Date		DATETIME
		, CSC				VARCHAR(65)
		, Service_type		VARCHAR(20)
		, Date_Booked		DATETIME
		, Date_Cancelled	DATETIME
		, Date_Lost			DATETIME
		, Date_Closed		DATETIME
		, RPR_revenue		INT
		, Unit_Days			DEC(10,1)
		, OHS_days			DEC(10,1)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_PREVIOUSDAY'))
	DROP TABLE #TBL_PREVIOUSDAY;

	CREATE TABLE #TBL_PREVIOUSDAY
	(
		Log_Entry			DATETIME
		, WO_No				VARCHAR(20)
		, WO_Status			VARCHAR(20)
		, Service_Date		DATETIME
		, CSC				VARCHAR(65)
		, Service_type		VARCHAR(20)
		, Date_Booked		DATETIME
		, Date_Cancelled	DATETIME
		, Date_Lost			DATETIME
		, Date_Closed		DATETIME
		, RPR_revenue		INT
		, Unit_Days			DEC(10,1)
		, OHS_days			DEC(10,1)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_WEEKOF'))
	DROP TABLE #TBL_WEEKOF;

	CREATE TABLE #TBL_WEEKOF
	(
		Log_Entry			DATETIME
		, WO_No				VARCHAR(20)
		, WO_Status			VARCHAR(20)
		, Service_Date		DATETIME
		, CSC				VARCHAR(65)
		, Service_type		VARCHAR(20)
		, Date_Booked		DATETIME
		, Date_Cancelled	DATETIME
		, Date_Lost			DATETIME
		, Date_Closed		DATETIME
		, RPR_revenue		INT
		, Unit_Days			DEC(10,1)
		, OHS_days			DEC(10,1)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_PERIODSTART'))
	DROP TABLE #TBL_PERIODSTART;

	CREATE TABLE #TBL_PERIODSTART
	(
		Log_Entry			DATETIME
		, WO_No				VARCHAR(20)
		, WO_Status			VARCHAR(20)
		, Service_Date		DATETIME
		, CSC				VARCHAR(65)
		, Service_type		VARCHAR(20)
		, Date_Booked		DATETIME
		, Date_Cancelled	DATETIME
		, Date_Lost			DATETIME
		, Date_Closed		DATETIME
		, RPR_revenue		INT
		, Unit_Days			DEC(10,1)
		, OHS_days			DEC(10,1)
	)

	INSERT INTO #TBL_START
		SELECT	CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry))  AS Log_Entry
				, R.WO_No
				, S.WO_Status
				, R.Service_Date
				, R.AA AS CSC
				, R.Service_type
				, R.date_booked
				, R.date_cancelled
				, R.date_lost
				, R.date_closed
				, CONVERT(INT, ROUND(R.RPR_revenue, 0)) AS RPR_Revenue
				, COALESCE(R.Unit_Days, 0)	AS Unit_Days
				, COALESCE(R.OHS_days, 0)	AS OHS_days
		FROM MIS_Reports.dbo.RPR_WO_DailyLog R
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = R.WO_No COLLATE Latin1_General_CI_AS
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$User Setup] U
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
																AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
					ON U.[User ID] = R.AA COLLATE Latin1_General_100_CI_AS
						AND U.role_primary = 'ACCT_ADMIN'
						AND U.[USER ID] <> 'MTROIANO'
		WHERE CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry)) = CASE	WHEN DATEPART(WEEKDAY, GETDATE()) = 2 
																	THEN DATEADD(DAY, -3, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) 
																	ELSE DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) END
			AND R.Service_type IN ('AUDIO', 'MMP', 'XRAY')
			AND (R.Service_Date BETWEEN @PARM_START AND DATEADD(YEAR, 1, @PARM_START)
				OR (R.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP AND S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED')))

	--SELECT * FROM #TBL_START


	INSERT INTO #TBL_PREVIOUSDAY
		SELECT	CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry))  AS Log_Entry
				, R.WO_No
				, S.WO_Status
				, R.Service_Date
				, R.AA AS CSC
				, R.Service_type
				, R.date_booked
				, R.date_cancelled
				, R.date_lost
				, R.date_closed
				, CONVERT(INT, ROUND(R.RPR_revenue, 0)) AS RPR_Revenue
				, COALESCE(R.Unit_Days, 0)	AS Unit_Days
				, COALESCE(R.OHS_days, 0)	AS OHS_days
		FROM MIS_Reports.dbo.RPR_WO_DailyLog R
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = R.WO_No COLLATE Latin1_General_CI_AS
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$User Setup] U
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
																AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
					ON U.[User ID] = R.AA COLLATE Latin1_General_100_CI_AS
						AND U.role_primary = 'ACCT_ADMIN'
						AND U.[USER ID] <> 'MTROIANO'
		WHERE CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry)) = CASE	WHEN DATEPART(WEEKDAY, GETDATE()) = 2 
																	THEN DATEADD(DAY, -4, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) 
																	ELSE DATEADD(DAY, -2, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) END
			AND R.Service_type IN ('AUDIO', 'MMP', 'XRAY')
			AND (R.Service_Date BETWEEN @PARM_START AND DATEADD(YEAR, 1, @PARM_START)
				OR (R.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP AND S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED')))

	--SELECT DISTINCT Log_Entry FROM #TBL_PREVIOUSDAY

	INSERT INTO #TBL_WEEKOF
		SELECT	CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry))  AS Log_Entry
				, R.WO_No
				, S.WO_Status
				, R.Service_Date
				, R.AA AS CSC
				, R.Service_type
				, R.date_booked
				, R.date_cancelled
				, R.date_lost
				, R.date_closed
				, CONVERT(INT, ROUND(R.RPR_revenue, 0)) AS RPR_Revenue
				, COALESCE(R.Unit_Days, 0)	AS Unit_Days
				, COALESCE(R.OHS_days, 0)	AS OHS_days
		FROM MIS_Reports.dbo.RPR_WO_DailyLog R
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = R.WO_No COLLATE Latin1_General_CI_AS
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$User Setup] U
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
																AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
					ON U.[User ID] = R.AA COLLATE Latin1_General_100_CI_AS
						AND U.role_primary = 'ACCT_ADMIN'
						AND U.[USER ID] <> 'MTROIANO'
		WHERE CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry)) = CASE	WHEN DATEPART(WEEKDAY, GETDATE()) = 2 
																	THEN DATEADD(WEEK, -1, DATEADD(DAY, - DATEPART(WEEKDAY, GETDATE()) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
																	ELSE DATEADD(DAY, - DATEPART(WEEKDAY, GETDATE()) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) END
			AND R.Service_type IN ('AUDIO', 'MMP', 'XRAY')
			AND (R.Service_Date BETWEEN @PARM_START AND DATEADD(YEAR, 1, @PARM_START)
				OR (R.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP AND S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED')))

	--SELECT DISTINCT Log_Entry FROM #TBL_WEEKOF

	INSERT INTO #TBL_PERIODSTART
		SELECT	CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry))  AS Log_Entry
				, R.WO_No
				, S.WO_Status
				, R.Service_Date
				, R.AA AS CSC
				, R.Service_type
				, R.date_booked
				, R.date_cancelled
				, R.date_lost
				, R.date_closed
				, CONVERT(INT, ROUND(R.RPR_revenue, 0)) AS RPR_Revenue
				, COALESCE(R.Unit_Days, 0)	AS Unit_Days
				, COALESCE(R.OHS_days, 0)	AS OHS_days
		FROM MIS_Reports.dbo.RPR_WO_DailyLog R
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = R.WO_No COLLATE Latin1_General_CI_AS
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$User Setup] U
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
																AND (E.Blocked = 0 OR (E.Blocked = 1 AND DATEADD(DAY, 90, E.[Inactive Date]) > GETDATE()))
					ON U.[User ID] = R.AA COLLATE Latin1_General_100_CI_AS
						AND U.role_primary = 'ACCT_ADMIN'
						AND U.[USER ID] <> 'MTROIANO'
		WHERE CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry)) = @PARM_START
			AND R.Service_type IN ('AUDIO', 'MMP', 'XRAY')
			AND (R.Service_Date BETWEEN @PARM_START AND DATEADD(YEAR, 1, @PARM_START)
				OR (R.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP AND S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED')))

	--	SELECT * FROM #TBL_PERIODSTART

	/*
	SELECT	CSC
			, CATEGORY
			, WO_No
			--, [1] AS P1
			--, [2], [3], [4], [5], [6], [7], [8], [9], [10], [11], [12]
			, CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Service_Date) = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START) AND A_Booked_WOs - B_Booked_WOs = 1 
					THEN '1P' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Service_Date)) 
					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Service_Date) = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(MIS_Reports.dbo.uf_NAV_AccountingPeriodNext(@PARM_START)) AND A_Booked_WOs - B_Booked_WOs = 1 
					THEN '2P' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Service_Date)) 
					WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Service_Date) = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(MIS_Reports.dbo.uf_NAV_AccountingPeriodNext(MIS_Reports.dbo.uf_NAV_AccountingPeriodNext(@PARM_START))) AND A_Booked_WOs - B_Booked_WOs = 1 
					THEN '3P' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(Service_Date)) 
					WHEN A_Booked_WOs - B_Booked_WOs = 1 THEN '4P99'
					END  AS Service_Period
			, A_Booked_WOs
			, B_Booked_WOs
			, A_Booked_WOs - B_Booked_WOs AS Delta_Booked_WOs
			, A_Cancelled_WOs
			, B_Cancelled_WOs
			, A_Cancelled_WOs - B_Cancelled_WOs AS Delta_Cancelled_WOs
			, A_Lost_WOs
			, B_Lost_WOs
			, A_Lost_WOs - B_Lost_WOs AS Delta_Lost_WOs
			, A_BL_WOs
			, B_BL_WOs
			, A_BL_WOs - B_BL_WOs AS Delta_BL_WOs

			, A_Booked_RPR_Revenue
			, B_Booked_RPR_Revenue
			, A_Booked_RPR_Revenue - B_Booked_RPR_Revenue AS Delta_Booked_RPR_Revenue
			, A_Cancelled_RPR_Revenue
			, B_Cancelled_RPR_Revenue
			, A_Cancelled_RPR_Revenue - B_Cancelled_RPR_Revenue AS Delta_Cancelled_RPR_Revenue
			, A_Lost_RPR_Revenue
			, B_Lost_RPR_Revenue
			, A_Lost_RPR_Revenue - B_Lost_RPR_Revenue AS Delta_Lost_RPR_Revenue
			, A_BL_RPR_Revenue
			, B_BL_RPR_Revenue
			, A_BL_RPR_Revenue - B_BL_RPR_Revenue AS Delta_BL_RPR_Revenue
	FROM
	(

		SELECT	S.CSC
				, 1 AS CATEGORY_SORT
				, 'PreviousDay' AS CATEGORY
				, S.WO_No
				, S.Service_Date
				--, S.Date_Booked AS 
				--, P.Date_Booked
				, CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED') THEN 1 ELSE 0 END AS A_Booked_WOs
				, CASE WHEN P.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED') THEN 1 ELSE 0 END AS B_Booked_WOs
				--, S.Date_Cancelled
				--, P.Date_Cancelled
				, CASE WHEN S.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END AS A_Cancelled_WOs
				, CASE WHEN P.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END AS B_Cancelled_WOs
				--, S.Date_Lost
				--, P.Date_Lost
				, CASE WHEN S.WO_Status IN ('LOST') THEN 1 ELSE 0 END AS A_Lost_WOs
				, CASE WHEN P.WO_Status IN ('LOST') THEN 1 ELSE 0 END AS B_Lost_WOs
				, CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP	THEN 1 ELSE 0 END AS A_BL_WOs
				, CASE	WHEN P.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP	THEN 1 ELSE 0 END AS B_BL_WOs

				, CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN S.RPR_revenue ELSE 0 END AS A_Booked_RPR_Revenue
				, CASE WHEN P.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN P.RPR_revenue ELSE 0 END AS B_Booked_RPR_Revenue
				, CASE WHEN S.WO_Status IN ('CANCELLED') THEN S.RPR_revenue ELSE 0 END AS A_Cancelled_RPR_Revenue
				, CASE WHEN P.WO_Status IN ('CANCELLED') THEN P.RPR_revenue ELSE 0 END AS B_Cancelled_RPR_Revenue
				, CASE WHEN S.WO_Status IN ('LOST') THEN S.RPR_revenue ELSE 0 END AS A_Lost_RPR_Revenue
				, CASE WHEN P.WO_Status IN ('LOST') THEN P.RPR_revenue ELSE 0 END AS B_Lost_RPR_Revenue
				, CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP	THEN S.RPR_revenue ELSE 0 END AS A_BL_RPR_Revenue
				, CASE	WHEN P.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP	THEN P.RPR_revenue ELSE 0 END AS B_BL_RPR_Revenue
		FROM #TBL_START S
			FULL OUTER JOIN #TBL_PREVIOUSDAY P ON P.WO_No = S.WO_No
		--where CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED') THEN 1 ELSE 0 END = 1
		--	and CASE WHEN P.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED') THEN 1 ELSE 0 END = 0
	) X
	PIVOT 
	(
		COUNT(WO_No) FOR Service_Period IN ([1], [2], [3], [4], [5], [6], [7], [8], [9], [10], [11], [12])
	) P
	*/

	SELECT	CSC
			, CATEGORY_SORT
			, CATEGORY
			, A_Booked_WOs
			, B_Booked_WOs
			, A_Booked_WOs - B_Booked_WOs AS Delta_Booked_WOs
			, A_Cancelled_WOs
			, B_Cancelled_WOs
			, A_Cancelled_WOs - B_Cancelled_WOs AS Delta_Cancelled_WOs
			, A_Lost_WOs
			, B_Lost_WOs
			, A_Lost_WOs - B_Lost_WOs AS Delta_Lost_WOs
			, A_BL_WOs
			, B_BL_WOs
			, A_BL_WOs - B_BL_WOs AS Delta_BL_WOs

			, A_Booked_RPR_Revenue
			, B_Booked_RPR_Revenue
			, A_Booked_RPR_Revenue - B_Booked_RPR_Revenue AS Delta_Booked_RPR_Revenue
			, A_Cancelled_RPR_Revenue
			, B_Cancelled_RPR_Revenue
			, A_Cancelled_RPR_Revenue - B_Cancelled_RPR_Revenue AS Delta_Cancelled_RPR_Revenue
			, A_Lost_RPR_Revenue
			, B_Lost_RPR_Revenue
			, A_Lost_RPR_Revenue - B_Lost_RPR_Revenue AS Delta_Lost_RPR_Revenue
			, A_BL_RPR_Revenue
			, B_BL_RPR_Revenue
			, A_BL_RPR_Revenue - B_BL_RPR_Revenue AS Delta_BL_RPR_Revenue

	FROM
	(
		SELECT	S.CSC
				, 1 AS CATEGORY_SORT
				, 'PreviousDay' AS CATEGORY
				, SUM(CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN 1 ELSE 0 END) AS A_Booked_WOs
				, SUM(CASE WHEN P.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN 1 ELSE 0 END) AS B_Booked_WOs
				, SUM(CASE WHEN S.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END) AS A_Cancelled_WOs
				, SUM(CASE WHEN P.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END) AS B_Cancelled_WOs
				, SUM(CASE WHEN S.WO_Status IN ('LOST') THEN 1 ELSE 0 END) AS A_Lost_WOs
				, SUM(CASE WHEN P.WO_Status IN ('LOST') THEN 1 ELSE 0 END) AS B_Lost_WOs
				, SUM(CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN 1 ELSE 0 END) AS A_BL_WOs
				, SUM(CASE	WHEN P.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN 1 ELSE 0 END) AS B_BL_WOs

				, SUM(CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN S.RPR_revenue ELSE 0 END) AS A_Booked_RPR_Revenue
				, SUM(CASE WHEN P.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN P.RPR_revenue ELSE 0 END) AS B_Booked_RPR_Revenue
				, SUM(CASE WHEN S.WO_Status IN ('CANCELLED') THEN S.RPR_revenue ELSE 0 END) AS A_Cancelled_RPR_Revenue
				, SUM(CASE WHEN P.WO_Status IN ('CANCELLED') THEN P.RPR_revenue ELSE 0 END) AS B_Cancelled_RPR_Revenue
				, SUM(CASE WHEN S.WO_Status IN ('LOST') THEN S.RPR_revenue ELSE 0 END) AS A_Lost_RPR_Revenue
				, SUM(CASE WHEN P.WO_Status IN ('LOST') THEN P.RPR_revenue ELSE 0 END) AS B_Lost_RPR_Revenue
				, SUM(CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN S.RPR_revenue ELSE 0 END) AS A_BL_RPR_Revenue
				, SUM(CASE	WHEN P.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN P.RPR_revenue ELSE 0 END) AS B_BL_RPR_Revenue
		FROM #TBL_START S
			FULL OUTER JOIN #TBL_PREVIOUSDAY P ON P.WO_No = S.WO_No
		GROUP BY S.CSC

		UNION ALL
		SELECT	S.CSC
				, 2 AS CATEGORY_SORT
				, 'StartOfWeek' AS CATEGORY
				, SUM(CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN 1 ELSE 0 END) AS A_Booked_WOs
				, SUM(CASE WHEN W.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN 1 ELSE 0 END) AS B_Booked_WOs
				, SUM(CASE WHEN S.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END) AS A_Cancelled_WOs
				, SUM(CASE WHEN W.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END) AS B_Cancelled_WOs
				, SUM(CASE WHEN S.WO_Status IN ('LOST') THEN 1 ELSE 0 END) AS A_Lost_WOs
				, SUM(CASE WHEN W.WO_Status IN ('LOST') THEN 1 ELSE 0 END) AS B_Lost_WOs
				, SUM(CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN 1 ELSE 0 END) AS A_BL_WOs
				, SUM(CASE	WHEN W.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN 1 ELSE 0 END) AS B_BL_WOs

				, SUM(CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN S.RPR_revenue ELSE 0 END) AS A_Booked_RPR_Revenue
				, SUM(CASE WHEN W.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN W.RPR_revenue ELSE 0 END) AS B_Booked_RPR_Revenue
				, SUM(CASE WHEN S.WO_Status IN ('CANCELLED') THEN S.RPR_revenue ELSE 0 END) AS A_Cancelled_RPR_Revenue
				, SUM(CASE WHEN W.WO_Status IN ('CANCELLED') THEN W.RPR_revenue ELSE 0 END) AS B_Cancelled_RPR_Revenue
				, SUM(CASE WHEN S.WO_Status IN ('LOST') THEN S.RPR_revenue ELSE 0 END) AS A_Lost_RPR_Revenue
				, SUM(CASE WHEN W.WO_Status IN ('LOST') THEN W.RPR_revenue ELSE 0 END) AS B_Lost_RPR_Revenue
				, SUM(CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN S.RPR_revenue ELSE 0 END) AS A_BL_RPR_Revenue
				, SUM(CASE	WHEN W.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN W.RPR_revenue ELSE 0 END) AS B_BL_RPR_Revenue
		FROM #TBL_START S
			FULL OUTER JOIN #TBL_WEEKOF W ON W.WO_No = S.WO_No
		GROUP BY S.CSC

		UNION ALL
		SELECT	S.CSC
				, 3 AS CATEGORY_SORT
				, 'StartOfPeriod' AS CATEGORY
				, SUM(CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN 1 ELSE 0 END) AS A_Booked_WOs
				, SUM(CASE WHEN PS.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN 1 ELSE 0 END) AS B_Booked_WOs
				, SUM(CASE WHEN S.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END) AS A_Cancelled_WOs
				, SUM(CASE WHEN PS.WO_Status IN ('CANCELLED') THEN 1 ELSE 0 END) AS B_Cancelled_WOs
				, SUM(CASE WHEN S.WO_Status IN ('LOST') THEN 1 ELSE 0 END) AS A_Lost_WOs
				, SUM(CASE WHEN PS.WO_Status IN ('LOST') THEN 1 ELSE 0 END) AS B_Lost_WOs
				, SUM(CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN 1 ELSE 0 END) AS A_BL_WOs
				, SUM(CASE	WHEN PS.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN 1 ELSE 0 END) AS B_BL_WOs

				, SUM(CASE WHEN S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN S.RPR_revenue ELSE 0 END) AS A_Booked_RPR_Revenue
				, SUM(CASE WHEN PS.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST', 'CLOSED')THEN PS.RPR_revenue ELSE 0 END) AS B_Booked_RPR_Revenue
				, SUM(CASE WHEN S.WO_Status IN ('CANCELLED') THEN S.RPR_revenue ELSE 0 END) AS A_Cancelled_RPR_Revenue
				, SUM(CASE WHEN PS.WO_Status IN ('CANCELLED') THEN PS.RPR_revenue ELSE 0 END) AS B_Cancelled_RPR_Revenue
				, SUM(CASE WHEN S.WO_Status IN ('LOST') THEN S.RPR_revenue ELSE 0 END) AS A_Lost_RPR_Revenue
				, SUM(CASE WHEN PS.WO_Status IN ('LOST') THEN PS.RPR_revenue ELSE 0 END) AS B_Lost_RPR_Revenue
				, SUM(CASE	WHEN S.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN S.RPR_revenue ELSE 0 END) AS A_BL_RPR_Revenue
				, SUM(CASE	WHEN PS.WO_Status IN ('OPEN', 'VERBAL', 'REQUESTED') AND S.Service_Date BETWEEN @PARM_BACKLOGSTART AND @PARM_BACKLOGSTOP
							THEN PS.RPR_revenue ELSE 0 END) AS B_BL_RPR_Revenue
		FROM #TBL_START S
			FULL OUTER JOIN #TBL_PERIODSTART PS ON PS.WO_No = S.WO_No
		GROUP BY S.CSC
	) X
	WHERE CSC IS NOT NULL
	ORDER BY CATEGORY_SORT
			, CSC 

RETURN

GO