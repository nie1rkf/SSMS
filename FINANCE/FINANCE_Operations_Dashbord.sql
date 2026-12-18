DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_PLAN	VARCHAR(20)
SET @PARM_START	= '5/28/2017'
SET @PARM_STOP	= '8/26/2017'
SET @PARM_PLAN	= '2017_PLAN'

--============================================================================================================
-- RPR Backlog
--============================================================================================================
IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Service_Year			INT
	, Service_Period_Sort	INT
	, Service_Period		VARCHAR(4)
	, Service_Sort			INT
	, Service_Type			VARCHAR(20)
	, RPR_revenue			INT
)

INSERT INTO #TBL_TEMP
	SELECT	Service_Year
			, ROW_NUMBER() OVER (PARTITION BY Service_Sort ORDER BY Service_Period DESC) AS Service_Period_Sort
			, Service_Period
			, Service_Sort
			, Service_Type
			, RPR_revenue
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Service_Year
				, CASE WHEN S.Service_Date BETWEEN DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_START), 0)) AND DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_STOP) + 1, -1))
					THEN CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)) ELSE 'P' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)) END AS Service_Period
				, CASE WOH.service_type
					WHEN 'AUDIO' THEN 100
					WHEN 'MMP' THEN 200 END AS Service_Sort
				, WOH.service_type				AS Service_Type
				, CASE	WHEN WOH.Service_Type = 'AUDIO' 
						THEN CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')), 0))
						ELSE CONVERT(INT, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)), 0)) END AS RPR_revenue
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact CON ON CON.No_  = WOH.[Customer No_]
			LEFT OUTER JOIN	EXM_NAVISION.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		WHERE WOH.service_type IN ('AUDIO', 'MMP')
			AND (S.Service_Date BETWEEN DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_START), 0)) AND DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_STOP) + 1, -1))
				OR S.Service_Date BETWEEN @PARM_START AND @PARM_STOP)
			AND S.WO_Status = 'OPEN'
		GROUP BY WOH.service_type
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)
				, CASE WHEN S.Service_Date BETWEEN DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_START), 0)) AND DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_STOP) + 1, -1))
					THEN CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)) ELSE 'P' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)) END
	) X

IF NOT EXISTS (SELECT 1 FROM #TBL_TEMP WHERE Service_Sort = 200)
BEGIN
	INSERT INTO #TBL_TEMP	
		SELECT	Service_Year
				, ROW_NUMBER() OVER (ORDER BY Service_Period DESC) AS Service_Period_Sort
				, Service_Period
				, 200	AS Service_Sort
				, 'MMP'	AS Service_Period
				, .5		AS RPR_revenue
		FROM #TBL_TEMP
		WHERE CONVERT(VARCHAR(4), Service_Year) <> CONVERT(VARCHAR(4), Service_Period)
END

SELECT *
FROM #TBL_TEMP
ORDER BY Service_Sort
		, Service_Period_Sort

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
	FROM EXM_NAVISION.dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_PLAN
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
	FROM EXM_NAVISION.dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_PLAN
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
	FROM EXM_NAVISION.dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_PLAN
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
	FROM EXM_NAVISION.dbo.Examinetics$EXM_Budget_NEW B
	WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
		AND plan_type = @PARM_PLAN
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
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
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
		, 'ORANGE' AS RT_COLOR
		, '#7f8fa9' AS SP_COLOR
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
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN 
				(
					SELECT	DISTINCT [Work Order No_] AS WO_No
							, No_ AS UNIT_No
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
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