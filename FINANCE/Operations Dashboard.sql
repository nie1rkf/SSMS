DECLARE @PARM_START_PERIOD	VARCHAR(31)
DECLARE @PARM_STOP_PERIOD	VARCHAR(31)
DECLARE @PARM_plan			VARCHAR(20)
DECLARE @PARM_lostafter		DATETIME
DECLARE @PARM_Services		VARCHAR(20)

SET @PARM_START_PERIOD	= 'Period 2 2017'
SET @PARM_STOP_PERIOD	= 'Period 4 2017'
SET @PARM_plan			= '2017_PLAN'
SET @PARM_LostAfter		= '10/12/2016'
SET @PARM_Services		= 'A'

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START		= (SELECT period_start FROM MIS_Reports.[dbo].[uv_NAV_AccountingPeriods] WHERE period_name = @PARM_START_PERIOD)
SET @PARM_STOP		= (SELECT period_stop FROM MIS_Reports.[dbo].[uv_NAV_AccountingPeriods] WHERE period_name = @PARM_STOP_PERIOD)
/*
--==============================================================================================================================
-- AUDIO RPR Revenue
--==============================================================================================================================
SELECT	Service_Period
		, [Budget]
		, [Actual]
FROM
(
	SELECT 	'Period ' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date))	AS Service_Period
			, 'Budget' AS Plan_Type
			, rev_audio	AS RPR_Revenue
	FROM dbo.Examinetics$EXM_Budget_NEW
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'
	
	UNION ALL
	SELECT	'Period ' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)) AS service_period
			, 'Actual' AS Plan_Type
			, SUM(MIS_Reports. dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')) AS RPR_Revenue
			--, SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND service_type = 'AUDIO'
		AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
	GROUP BY  MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)
) X
PIVOT
	(
		SUM(RPR_Revenue) FOR Plan_Type IN ([Budget], [Actual])
	) P
*/
/*
--==============================================================================================================================
-- MMP RPR Revenue
--==============================================================================================================================
SELECT	Service_Period
		, [Budget]
		, [Actual]
FROM
(
	SELECT 	'Period ' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date))	AS Service_Period
			, 'Budget' AS Plan_Type
			, rev_mmp	AS RPR_Revenue
	FROM dbo.Examinetics$EXM_Budget_NEW
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'
	
	UNION ALL
	SELECT	'Period ' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)) AS service_period
			, 'Actual' AS Plan_Type
			, SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND service_type = 'MMP'
		AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
	GROUP BY  MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)
) X
PIVOT
	(
		SUM(RPR_Revenue) FOR Plan_Type IN ([Budget], [Actual])
	) P
*/
/*
--==============================================================================================================================
-- MMP Unit OHS Days
--==============================================================================================================================
IF OBJECT_ID('tempdb..#TBL_UNIT_Budget') IS NOT NULL
	DROP TABLE #TBL_UNIT_Budget

CREATE TABLE #TBL_UNIT_Budget
(
	UNIT_No				VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, UNIT_Days			DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_MMP') IS NOT NULL
	DROP TABLE #TBL_MMP

CREATE TABLE #TBL_MMP
(
	Plan_Sort			INT
	, Plan_Value		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, UNIT_No			VARCHAR(25)
	, RPR_revenue		DEC(10,2)
	, UNIT_Days			DEC(10,2)
)

INSERT INTO #TBL_UNIT_Budget
VALUES ('Unit 02', 2017, 1, 11)
		, ('Unit 08', 2017, 1, 11)
		, ('Unit 09', 2017, 1, 10)
		, ('Unit 03', 2017, 1, 10)
		, ('Unit 02', 2017, 2, 15)
		, ('Unit 08', 2017, 2, 14)
		, ('Unit 09', 2017, 2, 14)
		, ('Unit 03', 2017, 2, 14)
		, ('Unit 02', 2017, 3, 20)
		, ('Unit 08', 2017, 3, 19)
		, ('Unit 09', 2017, 3, 19)
		, ('Unit 03', 2017, 3, 19)
		, ('Unit 02', 2017, 4, 16)
		, ('Unit 08', 2017, 4, 15)
		, ('Unit 09', 2017, 4, 15)
		, ('Unit 03', 2017, 4, 15)
		, ('Unit 02', 2017, 5, 16)
		, ('Unit 08', 2017, 5, 15)
		, ('Unit 09', 2017, 5, 15)
		, ('Unit 03', 2017, 5, 16)
		, ('Unit 02', 2017, 6, 20)
		, ('Unit 08', 2017, 6, 20)
		, ('Unit 09', 2017, 6, 20)
		, ('Unit 03', 2017, 6, 19)
		, ('Unit 02', 2017, 7, 13)
		, ('Unit 08', 2017, 7, 13)
		, ('Unit 09', 2017, 7, 13)
		, ('Unit 03', 2017, 7, 13)
		, ('Unit 02', 2017, 8, 16)
		, ('Unit 08', 2017, 8, 16)
		, ('Unit 09', 2017, 8, 16)
		, ('Unit 03', 2017, 8, 15)
		, ('Unit 02', 2017, 9, 20)
		, ('Unit 08', 2017, 9, 20)
		, ('Unit 09', 2017, 9, 20)
		, ('Unit 03', 2017, 9, 19)
		, ('Unit 02', 2017, 10, 17)
		, ('Unit 08', 2017, 10, 17)
		, ('Unit 09', 2017, 10, 17)
		, ('Unit 03', 2017, 10, 17)
		, ('Unit 02', 2017, 11, 13)
		, ('Unit 08', 2017, 11, 12)
		, ('Unit 09', 2017, 11, 12)
		, ('Unit 03', 2017, 11, 12)
		, ('Unit 02', 2017, 12, 14)
		, ('Unit 08', 2017, 12, 14)
		, ('Unit 09', 2017, 12, 13)
		, ('Unit 03', 2017, 12, 13)

--SELECT * FROM #TBL_UNIT_Budget

-- Budget MMP Unit Days

INSERT INTO #TBL_MMP
	SELECT	1 AS Plan_Sort		
			, 'Bud' AS Plan_Value	
			, Service_Year
			, Service_Period 
			, UNIT_No
			, 0 AS RPR_revenue
			, UNIT_Days
	FROM #TBL_UNIT_Budget
	WHERE Service_Period BETWEEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START) AND MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)

-- Actual MMP Unit Days
INSERT INTO #TBL_MMP
	SELECT	Plan_Sort		
			, Plan_Value	
			, Service_Year	
			, Service_Period
			, UNIT_No		
			, SUM(RPR_revenue) AS RPR_revenue	
			, SUM(UNIT_Days) AS  UNIT_Days
	FROM
	(
		SELECT	2 AS Plan_Sort
				, 'Act' AS Plan_Value
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS Service_Year
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS Service_Period
				, 'Unit ' + CONVERT(VARCHAR(2), RIGHT(RSE.UNIT_No, 2)) AS UNIT_No
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
				, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)	AS UNIT_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN 
				(
					SELECT	DISTINCT [Work Order No_] AS WO_No
							, No_ AS UNIT_No
					FROM dbo.[Examinetics$Resource Schedule Entry] 
					WHERE TYPE = 2
						AND No_ <> ''
				) RSE ON RSE.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('MMP')
	) X
GROUP BY Plan_Sort		
		, Plan_Value	
		, Service_Year	
		, Service_Period
		, UNIT_No		

-- MMP Unit Days Final Results
SELECT	Service_Period		
		, UNIT_No		
		, SUM([Bud]) AS [Bud]
		, SUM([Act]) AS [Act]
		, '#297fd5' AS Bud_COLOR
		, '#629dd1' AS Act_COLOR
FROM
(
	SELECT	Service_Period		
			, UNIT_No		
			, [Bud]
			, [Act]
	FROM
	(
		SELECT	Plan_Value	
				, 'P' + CONVERT(VARCHAR(2), Service_Period) AS Service_Period
				, UNIT_No		
				, UNIT_Days		
		FROM #TBL_MMP
	) T
	PIVOT
	(
		SUM(UNIT_Days) FOR Plan_Value IN ([Bud], [Act])
	) P
) X
GROUP BY Service_Period		
		, UNIT_No		
ORDER BY Service_Period		
		, UNIT_No		
*/

/*
--==============================================================================================================================
-- MMP Unit Days Detail
--==============================================================================================================================
SELECT	'Act' AS Plan_Value
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS Service_Year
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS Service_Period
		, 'Unit ' + CONVERT(VARCHAR(2), RIGHT(RSE.UNIT_No, 2)) AS UNIT_No
		, WOH.No_ AS WO_No
		, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)	AS UNIT_Days
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN 
		(
			SELECT	DISTINCT [Work Order No_] AS WO_No
					, No_ AS UNIT_No
			FROM dbo.[Examinetics$Resource Schedule Entry] 
			WHERE TYPE = 2
				AND No_ <> ''
		) RSE ON RSE.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND WOH.service_type IN ('MMP')
ORDER BY MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)
		, 'Unit ' + CONVERT(VARCHAR(2), RIGHT(RSE.UNIT_No, 2))
*/
	
/*
--==============================================================================================================================
-- MMP Revenue By Unit Details
--==============================================================================================================================
SELECT	'Act' AS Plan_Value
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS Service_Year
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS Service_Period
		, S.Service_Date
		, 'Unit ' + CONVERT(VARCHAR(2), RIGHT(RSE.UNIT_No, 2)) AS UNIT_No
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN 
		(
			SELECT	DISTINCT [Work Order No_] AS WO_No
					, No_ AS UNIT_No
			FROM dbo.[Examinetics$Resource Schedule Entry] 
			WHERE TYPE = 2
				AND No_ <> ''
		) RSE ON RSE.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND WOH.service_type IN ('MMP')
ORDER BY MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)
		, S.Service_Date
		, 'Unit ' + CONVERT(VARCHAR(2), RIGHT(RSE.UNIT_No, 2)) 
*/

/*
--==============================================================================================================================
-- AUDIO OHS Days
--==============================================================================================================================
IF OBJECT_ID('tempdb..#TBL_AUDIO') IS NOT NULL
    DROP TABLE #TBL_AUDIO

CREATE TABLE #TBL_AUDIO
(
	Region_Sort			INT
	, Region_Type		VARCHAR(25)
	, Plan_Sort			INT
	, Plan_Value		VARCHAR(25)
	, Service_Year		INT
	, Service_Period	INT
	, OHS_Days			DEC(10,4)
)

-- Budget OHS Days
INSERT INTO #TBL_AUDIO
	SELECT	2 AS Region_Sort
			, 'HH' AS Region_Type
			, 1 AS Plan_Sort
			, 'Budget' AS Plan_Value
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS Service_Year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS Service_Period 
			, budg_audio_HH AS OHS_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

	-- AUDIO - Hub Away Days
	UNION ALL
	SELECT	3 AS Region_Sort
			, 'HA' AS Region_Type
			, 1 AS Plan_Sort
			, 'Budget' AS Plan_Value
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS Service_Year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS Service_Period 
			, budg_audio_HA AS OHS_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

	-- AUDIO - Routed Days
	UNION ALL
	SELECT	4 AS Region_Sort
			, 'RT' AS Region_Type
			, 1 AS Plan_Sort
			, 'Budget' AS Plan_Value
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS Service_Year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS Service_Period 
			, budg_audio_Routed AS OHS_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

	-- AUDIO - Special Days
	UNION ALL
	SELECT	5 AS Region_Sort
			, 'SP' AS Region_Type
			, 1 AS Plan_Sort
			, 'Budget' AS Plan_Value
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS Service_Year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS Service_Period 
			, budg_audio_Rail AS OHS_Days
	FROM dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_plan
		AND entry_type = 'PLAN'

-- Actual OHS Days
INSERT INTO #TBL_AUDIO
	SELECT	Region_Sort		
			, Region_Type	
			, Plan_Sort		
			, Plan_Value	
			, Service_Year	
			, Service_Period
			, SUM(OHS_Days) AS OHS_Days
	FROM
	(
		SELECT	CASE RM.type
					WHEN 'HUB_HOME'	THEN 2
					WHEN 'HUB_AWAY' THEN 3
					WHEN 'ROUTED'	THEN 4
					WHEN 'SPECIAL'	THEN 5 END AS Region_Sort
				, CASE RM.type
					WHEN 'HUB_HOME'	THEN 'HH'
					WHEN 'HUB_AWAY' THEN 'HA'
					WHEN 'ROUTED'	THEN 'RT'
					WHEN 'SPECIAL'	THEN 'SP' END AS Region_Type
			, 2 AS Plan_Sort
			, 'Actual' AS Plan_Value
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)	AS Service_Year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)		AS Service_Period
			, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)		AS OHS_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('AUDIO')
	) T
	GROUP BY Region_Sort		
			, Region_Type	
			, Plan_Sort		
			, Plan_Value	
			, Service_Year	
			, Service_Period

SELECT	Service_Period
		, Plan_Value
		, SUM([HH]) AS [HH]
		, SUM([HA]) AS [HA]
		, SUM([RT]) AS [RT]
		, SUM([SP]) AS [SP]
		, '#629dd1' AS HH_COLOR
		, '#297fd5' AS HA_COLOR
		, 'ORANGE'	AS RT_COLOR
		, '#7f8fa9'	AS SP_COLOR

FROM
(
	SELECT	Service_Period
			, Plan_Value
			, Plan_Sort
			, COALESCE([HH], 0) AS [HH]
			, COALESCE([HA], 0) AS [HA]
			, COALESCE([RT], 0) AS [RT]
			, COALESCE([SP], 0) AS [SP]

	FROM
	(
		SELECT	'Period ' + CONVERT(VARCHAR(2), Service_Period) AS Service_Period
				, Region_Type
				, Plan_Sort	
				, Plan_Value	
				, OHS_Days		
		FROM #TBL_AUDIO
	) T
	PIVOT
	(
		SUM(OHS_Days) FOR Region_Type IN ([HH], [HA], [RT], [SP])
	) P
) X
GROUP BY Service_Period
		, Plan_Sort
		, Plan_Value
ORDER BY Service_Period
		, Plan_Sort
*/
/*
--==============================================================================================================================
-- CSC Booked Unit Days
--==============================================================================================================================
IF OBJECT_ID('tempdb..#TBL_COLOR') IS NOT NULL
	DROP TABLE #TBL_COLOR

CREATE TABLE #TBL_COLOR
(
	ROW_No			INT
	, SERIES_COLOR	VARCHAR(10)
)

INSERT INTO #TBL_COLOR
	VALUES (1, '#297fd5')
			, (2, '#629dd1')
			, (3, '#5080ac')
			, (4, '#68758b')
			, (5, '#3c538d')
			, (6, '#49858f')
			, (7, '#817683')
			, (8,  '#297fd5')
			, (9,  '#629dd1')
			, (10, '#5080ac')
			, (11, '#68758b')
			, (12, '#3c538d')
			, (13, '#49858f')
			, (14, '#817683')
			, (15, '#297fd5')
			, (16, '#629dd1')
			, (17, '#5080ac')
			, (18, '#68758b')
			, (19, '#3c538d')
			, (20, '#49858f')
			, (21, '#817683')

IF OBJECT_ID('tempdb..#TBL_CSC_BOOKED') IS NOT NULL
	DROP TABLE #TBL_CSC_BOOKED

CREATE TABLE #TBL_CSC_BOOKED
(
	ROW_No		INT
	, CSC		VARCHAR(65)
	, CSC_NAME	VARCHAR(50)
	, UNIT_Days	INT
	, TOTAL		INT
)

INSERT INTO #TBL_CSC_BOOKED (ROW_No, CSC, CSC_NAME, UNIT_Days)
	SELECT	ROW_NUMBER() OVER (ORDER BY CSC) AS ROW_No
			, CSC
			, CASE WHEN CHARINDEX('.', CSC) > 0 
				THEN LEFT(CSC, 1) + RIGHT(CSC, LEN(CSC) - CHARINDEX('.', CSC))
				ELSE CSC END AS CSC_NAME
			, SUM(UNIT_Days) AS UNIT_Days

	FROM
	(
		SELECT	WOH.[Account Administrator] AS CSC
				, WOH.No_ AS WO_No
				, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)	AS UNIT_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	DISTINCT owner AS CSC
					FROM dbo.Examinetics$region_mgmt
					WHERE date_start <= CONVERT(DATE, GETDATE())
						AND NULLIF(date_stop, '1/1/1753') IS NULL
				) C ON C.CSC = WOH.[Account Administrator]
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('AUDIO')
	) X
	GROUP BY CSC

UPDATE #TBL_CSC_BOOKED
SET TOTAL = T.TOTAL
FROM 
(
	SELECT SUM(UNIT_Days) AS TOTAL
	FROM #TBL_CSC_BOOKED
) T

SELECT	T.ROW_No		
		, T.CSC		
		, T.CSC_NAME	
		, T.UNIT_Days	
		, T.TOTAL		
		, C.SERIES_COLOR
FROM #TBL_CSC_BOOKED T
	INNER JOIN #TBL_COLOR C ON C.ROW_No = T.ROW_No
ORDER BY T.ROW_No
*/
/*
--==============================================================================================================================
-- OHS Deployement Summary
--==============================================================================================================================
IF OBJECT_ID('tempdb..#TBL_DTES') IS NOT NULL
	DROP TABLE #TBL_DTES

CREATE TABLE #TBL_DTES
(
	Period			INT
	, DTE			DATETIME
	, Period_Days	INT
)

IF OBJECT_ID('tempdb..#TBL_RSE') IS NOT NULL
    DROP TABLE #TBL_RSE

CREATE TABLE #TBL_RSE
(
	Period				INT
	, OHS_ID			VARCHAR(20)
	, Employment_Date	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_PROD_Days') IS NOT NULL
    DROP TABLE #TBL_PROD_Days

CREATE TABLE #TBL_PROD_Days
(
	Period		INT
	, OHS_ID	VARCHAR(20)
	, PROD_Days	DEC(10,1)
)

IF OBJECT_ID('tempdb..#TBL_NON_PROD_Days') IS NOT NULL
    DROP TABLE #TBL_NON_PROD_Days

CREATE TABLE #TBL_NON_PROD_Days
(
	Period			INT
	, OHS_ID		VARCHAR(20)
	--, Purpose		VARCHAR(30)
	, NON_PROD_Days	DEC(10,1)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ROW_NO		INT
	, Period	INT
	, UTIL_TYPE	VARCHAR(20)
	, OHS_DAYS	DEC(10,1)
)

--============================================================================================================
-- Create CTE with all the dates within the parameter date range
--============================================================================================================
;WITH CTE
AS
(
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START) AS Period
			, CONVERT(DATETIME, CONVERT(DATE, @PARM_START)) AS DTE
			, CASE WHEN DATEPART(dw, @PARM_START) IN (1, 7) THEN 0 ELSE 1 END AS Period_Days

	UNION ALL
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(DAY, 1, DTE)) AS Period
			, CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, 1, DTE))) AS DTE
			, CASE WHEN DATEPART(dw, DATEADD(DAY, 1, DTE)) IN (1, 7) THEN 0 ELSE 1 END AS Period_Days
    FROM CTE
    WHERE DTE < @PARM_STOP
)

INSERT INTO #TBL_DTES
	SELECT	Period
			, DTE
			, Period_Days
	FROM CTE

--	SELECT * FROM #TBL_DTES

INSERT INTO #TBL_RSE
	SELECT	DISTINCT D.Period
			, R.OHS_ID
			, R.Employment_Date
	FROM
	(
		SELECT	No_ AS OHS_ID
				, [Employment Date] AS Employment_Date
		FROM dbo.[Examinetics$Resource]
		WHERE Blocked = 0
			AND placeholder = 0
			AND Name NOT LIKE 'Nurse_%'
			AND CHARINDEX('AUDIO', [Resource Group No_]) > 0
			AND [Resource Group No_] <> 'OHS_AUDIO_PT'
	) R
		CROSS JOIN #TBL_DTES D
	WHERE R.Employment_Date <= D.DTE

	--SELECT * FROM #TBL_RSE ORDER BY Employment_Date DESC

INSERT INTO #TBL_PROD_Days
	SELECT	Period
			, OHS_ID
			, SUM(PROD_Days) AS PROD_Days
	FROM
	(
		SELECT	Period
				, DTE
				, OHS_ID
				, WO_No
				, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
					CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= HalfDay_Contract THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS PROD_Days 
		FROM
		(
			SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RSE.[Date]) AS Period
					, RSE.No_ AS OHS_ID
					, RSE.[Date] AS DTE
					, RSE.[Work Order No_] AS WO_No
					, MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]) AS Screening_Hrs
					, MIS_Reports.dbo.uf_NAV_Contract_DayHours(0.5, WOH.[Customer No_], WOH.[Service Start Date], 1) AS HalfDay_Contract
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RSE.[Work Order No_]
				INNER JOIN
					(
						SELECT DISTINCT OHS_ID
						FROM #TBL_RSE
					) R ON R.OHS_ID = RSE.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				AND RSE.Purpose = 'SHIFT'
		) A
		GROUP BY Period
				, DTE
				, OHS_ID
				, WO_No
				, HalfDay_Contract
	) B
	GROUP BY Period
			, OHS_ID

--	SELECT * FROM #TBL_PROD_Days WHERE Period = 4

INSERT INTO #TBL_NON_PROD_Days
	SELECT	Period
			, OHS_ID
			--, Purpose
			, SUM(NON_PROD_Days) AS NON_PROD_Days
	FROM
	(
		 --All PTO
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RSE.[Date]) AS Period
				, T.OHS_ID
				, RSE.Purpose
				, 1 AS NON_PROD_Days
		FROM #TBL_RSE T
			INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.No_ = T.OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS
																	AND RSE.Type = 1
																	AND RSE.No_ <> ''
																	AND MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RSE.[Date]) = T.Period
																	AND RSE.Date BETWEEN @PARM_START AND @PARM_STOP
																	AND DATEPART(dw, RSE.[Date]) NOT IN (1, 7)
			INNER JOIN dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
														AND OS.type = 'RESSCHED_TYPE'
														AND OS.productive_time = 0
														AND OS.paid_time = 1

		UNION ALL
		 --Training Days
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RSE.[Date]) AS Period
				, RSE.No_ COLLATE SQL_Latin1_General_CP1_CI_AS	AS OHS_ID 
				, RSE.Purpose
				, COUNT(DISTINCT RSE.[Date]) AS NON_PROD_Days
		FROM dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN
				(
					SELECT	DISTINCT Period
							, OHS_ID
							, Employment_Date
					FROM #TBL_RSE
				) R ON R.OHS_ID = RSE.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
					AND R.Period <= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RSE.[Date])
		WHERE Date BETWEEN @PARM_START AND @PARM_STOP
			AND Purpose = 'TRAINING'
		GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriodNo([Date])
				, No_
				, Purpose

		UNION ALL
		-- Holiday Days
		SELECT	T.Period
				, T.OHS_ID
				, H.Purpose
				, SUM(H.NON_PROD_Days) AS NON_PROD_Days
		FROM #TBL_RSE T
			CROSS JOIN
				(
					SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo([Date]) AS Period
							, Date AS DTE
							, Purpose
							, 1 AS NON_PROD_Days
					FROM dbo.uv_SQL_RSE_SplitShifts
					WHERE Res_no IN ('HOLIDAY', 'PROD_OFF_PTO')
						AND Date BETWEEN @PARM_START AND @PARM_STOP
				) H
		WHERE T.Period = H.Period
		GROUP BY T.Period
				, T.OHS_ID
				, H.Purpose
	) T1
	GROUP BY Period
			, OHS_ID
			--, Purpose

--	SELECT OHS_ID, SUM(NON_PROD_Days) AS CT  FROM #TBL_NON_PROD_Days GROUP BY OHS_ID

INSERT INTO #TBL_FINAL
	SELECT	ROW_NO
			, Period
			, UTIL_TYPE
			, OHS_DAYS
	FROM
	(
		SELECT	ROW_NUMBER() OVER (ORDER BY X.Period) AS ROW_NO
				, X.Period
				, CONVERT(DEC(10,1), COUNT(X.OHS_ID) * D.Period_Days) AS Total_Days
				, CONVERT(DEC(10,1), SUM(COALESCE(P.PROD_Days, 0))) AS Prod
				, CONVERT(DEC(10,1), SUM(COALESCE(P1.NON_PROD_Days, 0))) AS Time_Off
				, CONVERT(DEC(10,1), (COUNT(X.OHS_ID) * D.Period_Days) - (SUM(COALESCE(P.PROD_Days, 0)) + SUM(COALESCE(P1.NON_PROD_Days, 0)))) AS Avail

		FROM #TBL_RSE X
			INNER JOIN 
				(
					SELECT	Period
							, SUM(Period_Days) AS Period_Days
					FROM #TBL_DTES
					GROUP BY Period
				) D ON D.Period = X.Period
			LEFT OUTER JOIN #TBL_PROD_Days P ON P.OHS_ID = X.OHS_ID
											AND P.Period = X.Period 
			LEFT OUTER JOIN #TBL_NON_PROD_Days P1 ON P1.OHS_ID = X.OHS_ID
											AND P1.Period = X.Period 
		GROUP BY X.Period
				, D.Period_Days
	) T
	UNPIVOT
		(
			OHS_DAYS FOR UTIL_TYPE IN (Prod, Time_Off, Avail)
		) P

SELECT	A.ROW_NO
		, A.Period
		, A.UTIL_TYPE
		, A.OHS_DAYS
		, CONVERT(DEC(10,2), ROUND(A.OHS_DAYS / B.OHS_DAYS, 2)) AS PCT
		, CASE A.UTIL_TYPE
			WHEN 'Prod' THEN '#629dd1'
			WHEN 'Time_Off' THEN '#297fd5'
			WHEN 'Avail' THEN '#7f8fa9' END AS SERIES_COLOR
FROM #TBL_FINAL A
	INNER JOIN
		(
			SELECT ROW_NO
					, Period
					, SUM(OHS_DAYS) AS OHS_DAYS
			FROM #TBL_FINAL
			GROUP BY ROW_NO
					, Period
		) B ON B.ROW_NO = A.ROW_NO
			AND B.Period = A.Period
ORDER BY A.ROW_NO
		, A.Period
*/
--============================================================================================================
-- RPR Backlog
--============================================================================================================
SELECT	Service_Year
		, Service_Period
		, Service_Sort
		, Service_Type
		, RPR_revenue
FROM
(
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Service_Year
			--, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Service_Period
			, CASE WHEN S.Service_Date BETWEEN DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_START), 0)) AND DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_STOP) + 1, -1))
				THEN CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)) ELSE 'P' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)) END AS Service_Period
			, CASE WOH.service_type
				WHEN 'AUDIO' THEN 100
				WHEN 'MMP' THEN 200 END AS Service_Sort
			, WOH.service_type				AS Service_Type
			, CASE	WHEN WOH.Service_Type = 'AUDIO' 
					THEN CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')), 0))
					ELSE CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) END AS RPR_revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_  = WOH.[Customer No_]
		LEFT OUTER JOIN	dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
	WHERE WOH.service_type IN ('AUDIO', 'MMP')
		AND (S.Service_Date BETWEEN DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_START), 0)) AND DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_STOP) + 1, -1))
			OR S.Service_Date BETWEEN @PARM_START AND @PARM_STOP)
		AND S.WO_Status = 'OPEN'
	GROUP BY WOH.service_type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)
			, CASE WHEN S.Service_Date BETWEEN DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_START), 0)) AND DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_STOP) + 1, -1))
				THEN CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)) ELSE 'P' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)) END
) X
ORDER BY Service_Year
		, Service_Period
		, Service_Sort