DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_WE		DATETIME
DECLARE @PARM_AE		NVARCHAR(800)
DECLARE @PARM_OHS		VARCHAR(25)

SET @PARM_PERIOD	= 'PERIOD 9 2015'
SET @PARM_WE		= '8/23/2015'
SET @PARM_AE		= 'AHEADY'
SET @PARM_OHS		= '101003'

DECLARE @PARM_START_PERIOD	DATETIME
DECLARE @PARM_STOP_PERIOD	DATETIME

SET @PARM_START_PERIOD	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP_PERIOD	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

IF OBJECT_ID('tempdb..#TBL_REGIONS') IS NOT NULL
    DROP TABLE #TBL_REGIONS

CREATE TABLE #TBL_REGIONS
(
	ASSIGNED_AE			VARCHAR(250)
	, ASSIGNED_REGION	VARCHAR(30)
	, PRIMARY_REGION	INT
	, OHS_ID			VARCHAR(25)
	, OHS_NAME			VARCHAR(50)
	, PERIOD			INT
	, WE				DATETIME
	, DATE_START		DATETIME
	, DATE_STOP			DATETIME
)

IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
    DROP TABLE #TBL_PLAN

CREATE TABLE #TBL_PLAN
(
	ASSIGNED_AE			VARCHAR(65)
	, ASSIGNED_REGION	VARCHAR(30)
	, OHS_ID			VARCHAR(25)
	, OHS_NAME			VARCHAR(50)
	, PERIOD			INT
	, WE				DATETIME
	, PLN_HUB_HOME		DEC(5,2)
	, PLN_HUB_AWAY		DEC(5,2)
	, PLN_ROUTED		DEC(5,2)
	, PLN_SPECIAL		DEC(5,2)
	, PLN_BILLABLE		DEC(5,2)
	, COMMENTS			VARCHAR(250)
)

IF OBJECT_ID('tempdb..#TBL_ACTUAL') IS NOT NULL
    DROP TABLE #TBL_ACTUAL

CREATE TABLE #TBL_ACTUAL
(
	ASSIGNED_AE			VARCHAR(250)
	, ASSIGNED_REGION	VARCHAR(30)
	, WO_AE				VARCHAR(250)
	, WO_REGION_NAME	VARCHAR(250)
	, OHS_ID			VARCHAR(25)
	, OHS_NAME			VARCHAR(50)
	, PERIOD			INT
	, WE				DATETIME
	, UNIT_No			VARCHAR(250)
	, ACT_HUB_HOME		DEC(5,2)
	, ACT_HUB_AWAY		DEC(5,2)
	, ACT_ROUTED		DEC(5,2)
	, ACT_SPECIAL		DEC(5,2)
	, ACT_BILLABLE		DEC(5,2)
	, ACT_PTO			DEC(5,2)
	, ACT_BACKLOG		DEC(5,2)
	, PROD_HUB_HOME		DEC(5,2)
	, PROD_HUB_AWAY		DEC(5,2)
	, PROD_ROUTED		DEC(5,2)
	, PROD_SPECIAL		DEC(5,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ROWNO				INT
	, ASSIGNED_AE		VARCHAR(250)
	, ASSIGNED_REGION	VARCHAR(30)
	, WO_AE				VARCHAR(250)
	, WO_REGION_NAME	VARCHAR(250)
	, OHS_ID			VARCHAR(25)
	, OHS_NAME			VARCHAR(50)
	, PERIOD			INT
	, WE				DATETIME
	, UNIT_No			VARCHAR(250)
	, ACT_HUB_HOME		DEC(5,2)
	, ACT_HUB_AWAY		DEC(5,2)
	, ACT_ROUTED		DEC(5,2)
	, ACT_SPECIAL		DEC(5,2)
	, ACT_BILLABLE		DEC(5,2)
	, ACT_CAPACITY		DEC(5,2)
	, ACT_BACKLOG		DEC(5,2)
	, PROD_HUB_HOME		DEC(5,2)
	, PROD_HUB_AWAY		DEC(5,2)
	, PROD_ROUTED		DEC(5,2)
	, PROD_SPECIAL		DEC(5,2)
	, PLN_HUB_HOME		DEC(5,2)
	, PLN_HUB_AWAY		DEC(5,2)
	, PLN_ROUTED		DEC(5,2)
	, PLN_SPECIAL		DEC(5,2)
	, PLN_BILLABLE		DEC(5,2)
	, COMMENTS			VARCHAR(250)
)
/*
-- Start by generating a table with all the WE's in a Period
;WITH WE_CTE
AS
(
	SELECT	CONVERT(DATETIME, @PARM_START_PERIOD) AS WE

	UNION ALL
	SELECT	CONVERT(DATETIME, DATEADD(d, 7, WE)) AS WE
    FROM WE_CTE
    WHERE WE < DATEADD(ww, -1, @PARM_STOP_PERIOD)
) 

INSERT INTO #TBL_REGIONS
	SELECT	DISTINCT REG.owner		AS ASSIGNED_AE
			, CASE WHEN RIGHT(REG.NAME, 3) IN ('_HH', '_HA', '.HH', '.HA') THEN LEFT(REG.name, LEN(REG.name) - 3)	ELSE REG.name END AS ASSIGNED_REGION
			, RR.target_priority	AS PRIMARY_REGION
			, RR.target				AS OHS_ID
			, R.Name				AS OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(c.WE) AS PERIOD
			, C.WE				AS WE
			, REG.date_start		AS DATE_START
			, REG.date_stop			AS DATE_STOP
	FROM dbo.Examinetics$region_rule RR
		INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = RR.region_no
												AND REG.date_start <= @PARM_START_PERIOD
												AND (NULLIF(REG.date_stop, '1/1/1753') IS NULL OR REG.date_stop > @PARM_STOP_PERIOD)
		INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RR.target
		CROSS JOIN WE_CTE C
	WHERE RR.TYPE = 'PERSON'
		AND RR.target <> ''
		AND REG.name NOT IN ('MMP', 'NESS')

--SELECT * FROM #TBL_REGIONS WHERE OHS_ID = @PARM_OHS -- WHERE ASSIGNED_AE = 'DBATSON'

-- Create #TBL_PLAN for OHS's that are in the #TBL_REGIONS table
INSERT INTO #TBL_PLAN
	SELECT	DISTINCT COALESCE(T.ASSIGNED_AE, 'Z-Unassigned')	AS ASSIGNED_AE
			, COALESCE(T.ASSIGNED_REGION, 'Z-Unassigned')		AS ASSIGNED_REGION
			, T.OHS_ID					AS OHS_ID
			, T.OHS_NAME				AS OHS_NAME
			, T.PERIOD					AS PERIOD
			, T.WE						AS WE
			, COALESCE(G.HS_Home, 0)	AS PLN_HUB_HOME
			, COALESCE(G.HS_Away, 0)	AS PLN_HUB_AWAY
			, COALESCE(G.Routed, 0)		AS PLN_ROUTED
			, COALESCE(G.Rail, 0)		AS PLN_SPECIAL
			, COALESCE(G.HS_Home, 0) + COALESCE(G.HS_Away, 0) + COALESCE(G.Routed, 0) + COALESCE(G.Rail, 0) AS PLN_BILLABLE
			, CASE WHEN T.ASSIGNED_AE IS NULL THEN 'OHS is NOT assigned to any PRIMARY Region' END AS COMMENTS
	FROM #TBL_REGIONS T
		LEFT OUTER JOIN dbo.[Examinetics$OHS_Deployment_Goals] G ON G.tech_no = T.OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS
																AND G.week_of = T.WE
																AND G.Year = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CONVERT(DATETIME, @PARM_START_PERIOD))
																AND G.Period = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CONVERT(DATETIME, @PARM_START_PERIOD))
	WHERE T.PRIMARY_REGION = 0
	
-- Insert into #TBL_PLAN for OHS's that are not in the #TBL_REGIONS table
INSERT INTO #TBL_PLAN
	SELECT	DISTINCT COALESCE(T.ASSIGNED_AE, 'Z-Unassigned')	AS ASSIGNED_AE
			, COALESCE(T.ASSIGNED_REGION, 'Z-Unassigned')		AS ASSIGNED_REGION
			, G.tech_no					AS OHS_ID
			, R.Name					AS OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(G.week_of) AS PERIOD
			, G.week_of					AS WE
			, COALESCE(G.HS_Home, 0)	AS PLN_HUB_HOME
			, COALESCE(G.HS_Away, 0)	AS PLN_HUB_AWAY
			, COALESCE(G.Routed, 0)		AS PLN_ROUTED
			, COALESCE(G.Rail, 0)		AS PLN_SPECIAL
			, COALESCE(G.HS_Home, 0) + COALESCE(G.HS_Away, 0) + COALESCE(G.Routed, 0) + COALESCE(G.Rail, 0) AS PLN_BILLABLE
			, CASE WHEN T.ASSIGNED_AE IS NULL THEN 'OHS is NOT assigned to any PRIMARY Region' END AS COMMENTS
	FROM dbo.[Examinetics$OHS_Deployment_Goals] G 
		INNER JOIN dbo.Examinetics$Resource R ON R.No_ = G.tech_no
		LEFT OUTER JOIN #TBL_REGIONS T ON T.OHS_ID = G.tech_no COLLATE SQL_Latin1_General_CP1_CI_AS
									AND T.WE = G.week_of
	WHERE G.Year = MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CONVERT(DATETIME, @PARM_START_PERIOD))
		AND G.Period = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(CONVERT(DATETIME, @PARM_START_PERIOD))
		AND T.OHS_ID IS NULL

-- Insert anyother OHS's not assigned to the AE but performed work that week
INSERT INTO #TBL_PLAN
	SELECT	DISTINCT 'Z-Unassigned'											AS ASSIGNED_AE
			, 'Z-Unassigned'												AS ASSIGNED_REGION
			, RSE.No_ 														AS OHS_ID
			, R.Name														AS OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS PERIOD
			, DATEADD(d, - DATEPART(dw, S.Service_Date) + 1, S.Service_Date) AS WE
			, 0																AS PLN_HUB_HOME
			, 0																AS PLN_HUB_AWAY
			, 0																AS PLN_ROUTED
			, 0																AS PLN_SPECIAL
			, 0																AS PLN_BILLABLE
			, CASE	WHEN NULLIF(T.DATE_STOP, '1/1/1753') < @PARM_START_PERIOD THEN 'Region stopped use in ' + CONVERT(VARCHAR(10), T.DATE_STOP, 101) 
					WHEN T.DATE_START > @PARM_STOP_PERIOD THEN 'Region is scheduled for use in ' + CONVERT(VARCHAR(10), T.DATE_START, 101)
					ELSE 'OHS is NOT assigned to any PRIMARY Region' END AS COMMENTS
	FROM dbo.[Examinetics$Resource Schedule Entry] RSE
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.No_
		LEFT OUTER JOIN #TBL_REGIONS T ON T.OHS_ID = RSE.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
									AND T.PRIMARY_REGION = 0
	WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
		AND RSE.Type = 1
		AND RSE.No_ <> ''
		AND RSE.Purpose = 'SHIFT'
		AND WOH.service_type = 'AUDIO'
		AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED')
		AND RSE.No_ NOT IN (SELECT OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS FROM #TBL_PLAN)
*/
--SELECT * FROM #TBL_PLAN  WHERE OHS_ID = @PARM_OHS --  ASSIGNED_AE = @PARM_AE ORDER BY ASSIGNED_AE, OHS_NAME
/*
INSERT INTO #TBL_ACTUAL
	SELECT	NULL	AS ASSIGNED_AE
			, NULL	AS ASSIGNED_REGION
			, P.WO_AE
			, P.WO_REGION_NAME
			, P.OHS_ID
			, P.OHS_NAME
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(P.WE) AS PERIOD	
			, P.WE
			, COALESCE(SUM([HUB_HOME]), 0)		AS ACT_HUB_HOME
			, COALESCE(SUM([HUB_AWAY]), 0)		AS ACT_HUB_AWAY
			, COALESCE(SUM([ROUTED]	 ), 0)		AS ACT_ROUTED
			, COALESCE(SUM([SPECIAL] ), 0)		AS ACT_SPECIAL
			, COALESCE(SUM([HUB_HOME]), 0) + COALESCE(SUM([HUB_AWAY]), 0) + COALESCE(SUM([ROUTED]), 0) + COALESCE(SUM([SPECIAL]), 0) AS ACT_BILLABLE
			, COALESCE(SUM([PTO]), 0)			AS ACT_PTO
			, NULL								AS ACT_BACKLOG
			, COALESCE(SUM([CAP_HUB_HOME]), 0)	AS PROD_HUB_HOME
			, COALESCE(SUM([CAP_HUB_AWAY]), 0)	AS PROD_HUB_AWAY
			, COALESCE(SUM([CAP_ROUTED]), 0)	AS PROD_ROUTED
			, COALESCE(SUM([CAP_SPECIAL]), 0)	AS PROD_SPECIAL
	FROM
	(
*/		SELECT	T.WO_AE
				, T.WO_REGION_NAME
				, T.WO_REGION_TYPE
				, 'CAP_' + T.WO_REGION_TYPE AS CAP_REGION_TYPE
				, T.OHS_ID
				, T.OHS_NAME
				, T.WE
				, T.Productivity
				, T.UNIT_No
				, SUM(T.ACT_SHIFT) AS ACT_SHIFT
		FROM
		(
			SELECT	WOH.[Account Administrator]	AS WO_AE
					, CASE WHEN RIGHT(REG.NAME, 3) IN ('_HH', '_HA', '.HH', '.HA') THEN LEFT(REG.name, LEN(REG.name) - 3)	ELSE REG.name END AS WO_REGION_NAME
					, REG.type					AS WO_REGION_TYPE
					, RSE.Res_no				AS OHS_ID
					, COALESCE(R.Name, RSE.Res_no) AS OHS_NAME
					, CONVERT(DATE, DATEADD(d, - DATEPART(dw, RSE.Date) + 1, RSE.Date)) AS WE
					, RSE.Date					AS DTE
					, RSE.WO_no					AS WO_No
					, REG.productivity			AS Productivity
					, U.UNIT_No
					, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.duration_plan), RSE.WO_no, 0) AS ACT_SHIFT
			FROM dbo.uv_SQL_RSE_SplitShifts RSE
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.WO_no
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
				INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
				--LEFT OUTER JOIN
				--	(
				--		SELECT	DISTINCT T1.WO_no	
				--				, T1.Date AS DTE
				--				, LTRIM(RTRIM(STUFF((	SELECT DISTINCT ', ' + Res_no
				--										FROM dbo.uv_SQL_RSE_SplitShifts
				--										WHERE WO_no = T1.WO_no
				--											AND Date = T1.Date
				--											AND Type = 2
				--											AND Purpose = 'SHIFT'
				--										FOR XML PATH('')),1,1,''))) AS UNIT_No
				--		FROM dbo.uv_SQL_RSE_SplitShifts T1
				--		WHERE T1.Type = 1
				--			AND Purpose = 'SHIFT'
				--	) U ON U.WO_no = RSE.WO_no
				--		AND U.DTE = RSE.Date
				LEFT OUTER JOIN	
					(
						SELECT	DISTINCT T1.Res_no AS OHS_ID
								, CONVERT(DATE, DATEADD(d, - DATEPART(dw, T1.Date) + 1, T1.Date)) AS WE
								, T1.Date
								, U.Res_no AS UNIT_No
						FROM dbo.uv_SQL_RSE_SplitShifts T1
							INNER JOIN
								(
									SELECT	WO_no
											, Res_no 
									FROM dbo.uv_SQL_RSE_SplitShifts 
									WHERE Type = 2 AND Purpose = 'SHIFT'
								) U ON U.WO_no = T1.WO_no
						WHERE T1.Type = 1
							AND Purpose = 'SHIFT'
					) U ON U.OHS_ID = RSE.Res_no
						AND U.Date = RSE.Date

			WHERE S.Service_Date BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
				AND RSE.Type = 1
				AND RSE.Res_no <> ''
				AND RSE.Purpose = 'SHIFT'
				AND WOH.service_type = 'AUDIO'
				AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED')
				and rse.Res_no = '100079' and CONVERT(DATE, DATEADD(d, - DATEPART(dw, RSE.Date) + 1, RSE.Date)) = '2015-08-30'
			GROUP BY WOH.[Account Administrator]
					, REG.name
					, REG.type
					, RSE.Res_no
					, R.Name
					, RSE.Date
					, RSE.WO_no
					, REG.productivity
					, U.UNIT_No

/*			UNION ALL
			SELECT	COALESCE(X.WO_AE, 'Z-Unassigned')			AS WO_AE
					, COALESCE(X.WO_REGION_NAME, 'Z-Unassigned') AS WO_REGION_NAME
					, 'PTO'										AS WO_REGION_TYPE
					, X.OHS_ID									AS OHS_ID
					, X.OHS_NAME								AS OHS_NAME
					, X.WE										AS WE
					, X.DTE										AS DTE
					, X.WO_No									AS WO_No
					, 1											AS Productivity
					, SUM(X.PLN_HOLIDAY) + SUM(X.PLN_PTO) + SUM(X.PLN_LOA) + SUM(X.PLN_TRAINING) + SUM(X.PLN_ROTATION) + SUM(X.PLN_MUBD) AS ACT_SHIFT
			FROM
			(
				SELECT	DISTINCT RES.WO_AE		AS WO_AE
						, RES.WO_AE				AS WO_REGION_AE
						, RES.WO_REGION_NAME	AS WO_REGION_NAME
						, RSE.Res_no			AS OHS_ID
						, R.Name				AS OHS_NAME
						, CONVERT(DATE, DATEADD(d, - DATEPART(dw, RSE.Date) + 1, RSE.Date)) AS WE
						, RSE.Date				AS DTE
						, RSE.WO_no				AS WO_No
						, 1						AS Productivity
						, CASE WHEN RSE.Purpose IN ('HOLIDAY') THEN 1 ELSE 0 END PLN_HOLIDAY
						, CASE	WHEN RSE.Purpose IN ('PTO', 'UNSCHED_PTO', 'PROD_OFF_PTO', 'BEREAVEMENT', 'JURY', 'UTO')	THEN
								CASE WHEN RSE.Duration_Plan >= 8 THEN 1 ELSE ROUND(RSE.Duration_Plan / 8, 2) END 
								ELSE 0 END AS PLN_PTO
						, CASE	WHEN RSE.Purpose IN ('LOA') THEN 1 ELSE 0 END PLN_LOA
						, CASE	WHEN RSE.Purpose IN ('TRAINING') THEN 
								CASE WHEN RSE.Duration_Plan >= 8 THEN 1 ELSE ROUND(RSE.Duration_Plan / 8, 2) END ELSE 0 END	AS PLN_TRAINING
						, CASE	WHEN RSE.Purpose IN ('ROTATION')	THEN 1 ELSE 0 END AS PLN_ROTATION
						, CASE	WHEN RSE.Purpose IN ('MAINTENANCE') THEN
								CASE WHEN  RSE.duration_plan >= 8 THEN 1 ELSE ROUND(RSE.Duration_Plan / 8, 2) END 
								ELSE 0 END AS PLN_MUBD 
				FROM dbo.uv_SQL_RSE_SplitShifts RSE
					INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
														AND R.BLOCKED = 0
					LEFT OUTER JOIN 
						(
							SELECT	REG.owner		AS WO_AE
									, REG.region_no	AS WO_REGION_NO
									, CASE WHEN RIGHT(REG.NAME, 3) IN ('_HH', '_HA', '.HH', '.HA') THEN LEFT(REG.name, LEN(REG.name) - 3)	ELSE REG.name END AS WO_REGION_NAME
									, REG.type		AS WO_REGION_TYPE
									, RR.target		AS OHS_ID
							FROM dbo.Examinetics$region_rule RR
								INNER JOIN dbo.Examinetics$region_mgmt REG ON REG.region_no = RR.region_no
																		AND REG.date_start <= @PARM_START_PERIOD
																		AND (NULLIF(REG.date_stop, '1/1/1753') IS NULL OR REG.date_stop > @PARM_STOP_PERIOD)
							WHERE RR.type = 'PERSON'
								AND RR.target_priority = 0
						) RES ON RES.OHS_ID = RSE.Res_no
				WHERE RSE.DATE BETWEEN @PARM_START_PERIOD AND @PARM_STOP_PERIOD
					AND DATEPART(dw, RSE.Date) BETWEEN 2 AND 6
					AND RSE.Type = 1
					AND RSE.PURPOSE IN ('HOLIDAY', 'PTO', 'UNSCHED_PTO', 'PROD_OFF_PTO', 'BEREAVEMENT', 'JURY', 'LOA', 'TRAINING', 'ROTATION', 'MAINTENANCE', 'UTO')
			) X
			GROUP BY X.WO_AE
					, X.WO_REGION_NAME
					, X.OHS_ID										
					, X.OHS_NAME									
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(X.WE)
					, X.WE
					, X.DTE	
					, X.WO_No
*/		) T

		GROUP BY T.WO_AE
				, T.WO_REGION_NAME
				, T.WO_REGION_TYPE
				, T.OHS_ID
				, T.OHS_NAME
				, T.WE
				, T.Productivity
				, T.UNIT_No
ORDER BY OHS_NAME, WE
/*	) S
		PIVOT
		(
			SUM(ACT_SHIFT) FOR [WO_REGION_TYPE] IN ([HUB_HOME], [HUB_AWAY], [SPECIAL], [ROUTED], [PTO])
		) P
		PIVOT
		(
			MAX(Productivity) FOR [CAP_REGION_TYPE] IN ([CAP_HUB_HOME], [CAP_HUB_AWAY], [CAP_ROUTED], [CAP_SPECIAL], [CAP_PTO])
		) P
	GROUP BY P.WO_AE
			, P.WO_REGION_NAME
			, P.OHS_ID
			, P.OHS_NAME
			, P.WE

UPDATE T
SET T.ASSIGNED_AE = A.ASSIGNED_AE
	, T.ASSIGNED_REGION = A.ASSIGNED_REGION
FROM #TBL_ACTUAL T
	INNER JOIN #TBL_PLAN A ON A.OHS_ID = T.OHS_ID
								AND A.WE = T.WE

UPDATE #TBL_ACTUAL
SET ASSIGNED_AE = 'Z-Unassigned'
	, ASSIGNED_REGION = 'Z-Unassigned'
WHERE ASSIGNED_AE IS NULL

-- Insert remaining OHS's that were not dispatched (or had any BOOKED WO's) for that week
INSERT INTO #TBL_ACTUAL
	SELECT	P.ASSIGNED_AE
			, P.ASSIGNED_REGION
			, P.ASSIGNED_AE
			, P.ASSIGNED_REGION
			, P.OHS_ID
			, P.OHS_NAME
			, P.PERIOD
			, P.WE
			, 0 AS ACT_HUB_HOME
			, 0 AS ACT_HUB_AWAY
			, 0 AS ACT_ROUTED
			, 0 AS ACT_SPECIAL
			, 0 AS ACT_BILLABLE
			, 0 AS ACT_PTO
			, NULL AS ACT_BACKLOG
			, 0 AS PROD_HUB_HOME	
			, 0 AS PROD_HUB_AWAY	
			, 0 AS PROD_ROUTED	
			, 0 AS PROD_SPECIAL	
	FROM #TBL_PLAN P
		LEFT OUTER JOIN #TBL_ACTUAL T ON T.OHS_ID = P.OHS_ID
									AND T.WE = P.WE
	WHERE T.OHS_ID IS NULL

--SELECT * FROM #TBL_ACTUAL  WHERE OHS_ID = @PARM_OHS

INSERT INTO #TBL_FINAL
	SELECT	ROW_NUMBER() OVER (PARTITION BY X.ASSIGNED_AE, X.ASSIGNED_REGION ORDER BY X.OHS_NAME) AS ROWNO
			, X.ASSIGNED_AE			
			, X.ASSIGNED_REGION	
			, X.WO_AE
			, X.WO_REGION_NAME
			, X.OHS_ID			
			, X.OHS_NAME			
			, X.PERIOD			
			, X.WE				
			, X.ACT_HUB_HOME		
			, X.ACT_HUB_AWAY		
			, X.ACT_ROUTED		
			, X.ACT_SPECIAL		
			, X.ACT_BILLABLE		
			, X.ACT_CAPACITY
			, X.ACT_BACKLOG		
			, X.PROD_HUB_HOME		
			, X.PROD_HUB_AWAY		
			, X.PROD_ROUTED		
			, X.PROD_SPECIAL
			, COALESCE(P.PLN_HUB_HOME, 0)	AS PLN_HUB_HOME	
			, COALESCE(P.PLN_HUB_AWAY, 0)	AS PLN_HUB_AWAY
			, COALESCE(P.PLN_ROUTED, 0)		AS PLN_ROUTED	
			, COALESCE(P.PLN_SPECIAL, 0)	AS PLN_SPECIAL	
			, COALESCE(P.PLN_BILLABLE, 0)	AS PLN_BILLABLE
			, COALESCE(P.COMMENTS, '')		AS COMMENTS		
	FROM
	(
		SELECT	ASSIGNED_AE			
				, ASSIGNED_REGION	
				, WO_AE
				, LTRIM(RTRIM(STUFF((	SELECT DISTINCT ', ' + WO_REGION_NAME
					FROM #TBL_ACTUAL 
					WHERE OHS_ID = T1.OHS_ID
						AND WE = T1.WE
					FOR XML PATH('')),1,1,''))) AS WO_REGION_NAME
				, OHS_ID			
				, OHS_NAME			
				, PERIOD			
				, WE				
				, SUM(ACT_HUB_HOME)		AS ACT_HUB_HOME		
				, SUM(ACT_HUB_AWAY)		AS ACT_HUB_AWAY		
				, SUM(ACT_ROUTED)		AS ACT_ROUTED		
				, SUM(ACT_SPECIAL)		AS ACT_SPECIAL		
				, SUM(ACT_BILLABLE)		AS ACT_BILLABLE		
				, 5 - SUM(ACT_PTO)		AS ACT_CAPACITY
				, SUM(ACT_BACKLOG)		AS ACT_BACKLOG		
				, MAX(PROD_HUB_HOME)	AS PROD_HUB_HOME		
				, MAX(PROD_HUB_AWAY)	AS PROD_HUB_AWAY		
				, MAX(PROD_ROUTED)		AS PROD_ROUTED		
				, MAX(PROD_SPECIAL)		AS PROD_SPECIAL		
		FROM #TBL_ACTUAL T1
		WHERE WE = @PARM_WE
			--AND OHS_ID = @PARM_OHS
		GROUP BY ASSIGNED_AE			
				, ASSIGNED_REGION	
				, WO_AE
				, OHS_ID			
				, OHS_NAME			
				, PERIOD			
				, WE				
	) X
		LEFT OUTER JOIN #TBL_PLAN P ON P.OHS_ID = X.OHS_ID
									AND P.WE = X.WE

--SELECT * FROM #TBL_FINAL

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
-- Create the #TBL_BLACKLOG table
--==================================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_BLACKLOG') IS NOT NULL
    DROP TABLE #TBL_BLACKLOG

CREATE TABLE #TBL_BLACKLOG
(
	WO_AE				VARCHAR(65)
	, WO_REGION_NAME	VARCHAR(250)
	, WE				DATETIME
	, BACKLOG_DAYS		DEC(5,2)
)

INSERT INTO #TBL_BLACKLOG
	SELECT	X.WO_AE
			, X.WO_REGION_NAME
			, X.WE
			, SUM(X.BACKLOG_DAYS) AS BACKLOG_DAYS
	FROM
	(
		SELECT	T.WO_AE
				, T.WO_REGION_NAME
				, A.PERIOD
				, @PARM_WE AS WE
				, CASE	WHEN ROWNO <= 11	THEN BACKLOG_DAYS
						WHEN ROWNO = 12		THEN BACKLOG_DAYS * .9
						WHEN ROWNO = 13		THEN BACKLOG_DAYS * .8
						WHEN ROWNO = 14		THEN BACKLOG_DAYS * .4
						WHEN ROWNO = 15		THEN BACKLOG_DAYS * .05 END AS BACKLOG_DAYS
		FROM
		(
			SELECT	REG.owner	AS WO_AE
					, CASE WHEN RIGHT(REG.name, 3) IN ('_HH', '_HA', '.HH', '.HA') THEN LEFT(REG.name, LEN(REG.name) - 3)	ELSE REG.name END AS WO_REGION_NAME
					, REG.name
					, WOH.No_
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
			GROUP BY REG.owner
					, REG.name
					, WOH.No_
					, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(WOH.[Service Start Date])
					, CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(WOH.[Service Start Date])))
		) T
			INNER JOIN #TBL_BACKLOG_PERIODS A ON A.PeriodStop = T.PeriodStop
	) X
	GROUP BY X.WO_AE
			, X.WO_REGION_NAME
			, X.WE

--select * from #TBL_BLACKLOG where WO_AE = @PARM_AE

UPDATE T
SET T.ACT_BACKLOG = B.BACKLOG_DAYS
FROM #TBL_FINAL T
	INNER JOIN #TBL_BLACKLOG B ON B.WO_AE = T.ASSIGNED_AE
							AND B.WO_REGION_NAME = T.ASSIGNED_REGION
WHERE T.ROWNO = 1
--==================================================================================================================================================

SELECT	X.*
FROM
(
-- Where the ASSIGNED_AE = WO_AE
	SELECT	'' AS PK
			, ROWNO
			, ASSIGNED_AE			
			, ASSIGNED_REGION	
			, WO_AE
			, WO_REGION_NAME
			, OHS_ID			
			, OHS_NAME			
			, PERIOD			
			, WE				
			, ACT_HUB_HOME		
			, ACT_HUB_AWAY		
			, ACT_ROUTED		
			, ACT_SPECIAL		
			, ACT_BILLABLE		
			, ACT_CAPACITY
			, ACT_BACKLOG		
			, PROD_HUB_HOME		
			, PROD_HUB_AWAY		
			, PROD_ROUTED		
			, PROD_SPECIAL
			, PLN_HUB_HOME	
			, PLN_HUB_AWAY	
			, PLN_ROUTED	
			, PLN_SPECIAL	
			, PLN_BILLABLE	
			, COMMENTS				
	FROM #TBL_FINAL
	WHERE ASSIGNED_AE = WO_AE

-- Where the ASSIGNED_AE <> WO_AE, WO_AE dispatched an OHS outside their ASSIGNED_REGION
	UNION ALL
	SELECT	'*' AS PK
			, ROWNO
			, WO_AE AS ASSIGNED_AE			
			, WO_REGION_NAME AS ASSIGNED_REGION	
			, WO_AE
			, WO_REGION_NAME
			, OHS_ID			
			, OHS_NAME			
			, PERIOD			
			, WE				
			, ACT_HUB_HOME		
			, ACT_HUB_AWAY		
			, ACT_ROUTED		
			, ACT_SPECIAL		
			, ACT_BILLABLE		
			, ACT_CAPACITY
			, ACT_BACKLOG		
			, PROD_HUB_HOME		
			, PROD_HUB_AWAY		
			, PROD_ROUTED		
			, PROD_SPECIAL
			, 0 AS PLN_HUB_HOME	
			, 0 AS PLN_HUB_AWAY	
			, 0 AS PLN_ROUTED	
			, 0 AS PLN_SPECIAL	
			, 0 AS PLN_BILLABLE	
			, CASE	WHEN NULLIF(COMMENTS, '') IS NULL AND ASSIGNED_AE <> LTRIM(RTRIM(WO_AE)) THEN 'OHS Assigned To ' + ASSIGNED_AE + ' and Dispatched To Region ' + LTRIM(RTRIM(WO_REGION_NAME))
				WHEN COMMENTS IS NOT NULL AND ASSIGNED_AE <> LTRIM(RTRIM(WO_AE)) THEN COMMENTS + '.  Dispatched To Region ' + LTRIM(RTRIM(WO_REGION_NAME)) ELSE '' END AS COMMENTS
	FROM #TBL_FINAL
	WHERE ASSIGNED_AE <> WO_AE

-- Where the ASSIGNED_AE <> WO_AE, WO_AE dispatched an OHS outside their ASSIGNED_REGION
-- Need to include the plan with the ASSIGNED_AE but no Actual work.
	UNION ALL
	SELECT	'#' AS PK
			, ROWNO
			, ASSIGNED_AE			
			, ASSIGNED_REGION	
			, WO_AE
			, WO_REGION_NAME
			, OHS_ID			
			, OHS_NAME			
			, PERIOD			
			, WE				
			, 0 AS ACT_HUB_HOME		
			, 0 AS ACT_HUB_AWAY		
			, 0 AS ACT_ROUTED		
			, 0 AS ACT_SPECIAL		
			, 0 AS ACT_BILLABLE		
			, 0 AS ACT_CAPACITY
			, ACT_BACKLOG		
			, 0 AS PROD_HUB_HOME		
			, 0 AS PROD_HUB_AWAY		
			, 0 AS PROD_ROUTED		
			, 0 AS PROD_SPECIAL
			, PLN_HUB_HOME	
			, PLN_HUB_AWAY	
			, PLN_ROUTED	
			, PLN_SPECIAL	
			, PLN_BILLABLE
			, CASE	WHEN NULLIF(COMMENTS, '') IS NULL THEN 'Dispatched By ' + WO_AE
						+ CASE WHEN ASSIGNED_AE <> LTRIM(RTRIM(WO_AE)) THEN ' to Region ' + LTRIM(RTRIM(WO_REGION_NAME)) ELSE '' END
					WHEN COMMENTS IS NOT NULL THEN COMMENTS + '.  Dispatched by ' + WO_AE
						+ CASE WHEN ASSIGNED_AE <> LTRIM(RTRIM(WO_AE)) THEN ' to Region ' + LTRIM(RTRIM(WO_REGION_NAME)) ELSE '' END END AS COMMENTS
	FROM #TBL_FINAL
	WHERE ASSIGNED_AE <> WO_AE
) X
--where OHS_ID = @PARM_OHS
ORDER BY ASSIGNED_AE
		, ASSIGNED_REGION
		, OHS_NAME
*/

DROP TABLE #TBL_REGIONS
DROP TABLE #TBL_PLAN
DROP TABLE #TBL_ACTUAL
--DROP TABLE #TBL_BACKLOG_PERIODS
--DROP TABLE #TBL_BLACKLOG
DROP TABLE #TBL_FINAL


