	DECLARE @PARM_Period_Start	VARCHAR(31)
	DECLARE @PARM_Period_Stop	VARCHAR(31)
	SET @PARM_Period_Start	= (SELECT TOP 1 AccountingPeriodName FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodStartDate >= DATEADD(MONTH, -7, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	SET @PARM_Period_Stop	= (SELECT TOP 1 AccountingPeriodName FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodStopDate >= DATEADD(MONTH, 10, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))

	DECLARE @PARM_START	DATETIME
	DECLARE @PARM_STOP	DATETIME
	SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_Period_Start)
	SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = COALESCE(@PARM_Period_Stop, 'Period 12 2023'))


SELECT T1.Tech_No
		, T1.Tech_NAME
		, T1.Resource_Group
		, T1.[State]
		, T1.Employment_Date
		, T1.DTE
		, X1.Purpose
		, X1.Purpose_Label
		, X1.Duration_Hrs
		, X1.PROD_Days
		, X1.Overnight
FROM
(
	SELECT	T.Tech_No
			, T.Tech_NAME
			, T.Resource_Group
			, T.[State]
			, T.Employment_Date
			, D.FullDate AS DTE
	FROM dbo.uv_BI_OHS_Techs T
		CROSS JOIN dbo.Tableau_DimDate D
	WHERE D.FullDate BETWEEN @PARM_START AND @PARM_STOP
		AND CHARINDEX('OHS_AUDIO', T.Resource_Group) > 0
) T1
		LEFT OUTER JOIN
			(
				SELECT	RSE_No
						, DTE
						, Purpose
						, CASE WHEN Purpose = 'SHIFT' THEN 'S' ELSE 'D' END AS Purpose_Label
						, SUM(Duration_Hrs) AS Duration_Hrs
						, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 1.0 ELSE 0.0 END AS PROD_Days 
						, SUM(Overnight) AS Overnight
				FROM
				(
					SELECT	RSE.No_ AS RSE_No
							, RSE.[Date] AS DTE
							, RSE.[Work Order No_] AS WO_No
							, RSE.Purpose
							, dbo.uf_NAV_TimeClean(RSE.[Start Time])	AS Start_Time
							, dbo.uf_NAV_TimeClean(RSE.[Stop Time])		AS Stop_Time
							, CONVERT(DEC(10,2), dbo.uf_NAV_TimeDuration(RSE.[Start Time], RSE.[Stop Time])) AS Duration_Hrs
							, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Screening_Hrs
							, CASE WHEN dbo.uf_NAV_TimeClean(RSE.[Start Time]) IS NOT NULL AND dbo.uf_NAV_TimeClean(RSE.[Start Time]) >= dbo.uf_NAV_TimeClean(RSE.[Stop Time]) AND NOT(DATEPART(HOUR, dbo.uf_NAV_TimeClean(RSE.[Stop Time])) = 0 AND DATEPART(MINUTE, dbo.uf_NAV_TimeClean(RSE.[Stop Time])) = 0) THEN - 1 ELSE 0 END AS Overnight
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
																	AND WOH.service_type = 'AUDIO'
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
						AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
						AND RSE.Purpose IN ('DRIVE', 'SHIFT', 'TRAVEL')
						AND RSE.Type = 1
						AND RSE.No_ <> ''
				) A
				GROUP BY RSE_No
						, DTE
						, Purpose

				UNION ALL
				-- Time Off Days
				SELECT	RSE.No_ AS RSE_No
						, RSE.[Date] AS DTE
						, RSE.Purpose
						, LEFT(RSE.Purpose, 1) AS Purpose_Label
						, CONVERT(DEC(10,2), 8) AS Duration_Hrs
						, CONVERT(DEC(10,1), 1) AS PROD_Days
						, 0 AS Overnight
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
					INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
																AND OS.type = 'RESSCHED_TYPE'
																AND OS.productive_time = 0
				WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
					AND RSE.Type = 1
					AND RSE.No_ <> ''
					AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
					AND DATEPART(WEEKDAY, [Date]) NOT IN (1, 7)

				-- 'TRAINING'
				UNION ALL
				SELECT	RSE.No_ AS RSE_No
						, RSE.[Date] AS DTE
						, 'TRAINING' AS Purpose
						, 'T' AS Purpose_Label
						, CONVERT(DEC(10,2), 8) AS Duration_Hrs
						, CONVERT(DEC(10,1), 1) AS PROD_Days
						, 0 AS Overnight
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
					AND RSE.Type = 1
					AND RSE.No_ <> ''
					AND RSE.Purpose = 'TRAINING'

				-- 'HOLIDAY' and 'PROD_OFF_PTO' 
				UNION ALL
				SELECT	T.Tech_No COLLATE Latin1_General_100_CI_AS AS RSE_No 
						, H.holiday AS DTE
						, CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END AS Purpose
						, CASE WHEN H.field = 0 THEN 'H' ELSE 'P' END AS Purpose_Label
						, CONVERT(DEC(10,2), 8) AS Duration_Hrs
						, CONVERT(DEC(10,1), 1) AS PROD_Days
						, 0 AS Overnight
				FROM dbo.uv_BI_OHS_Techs T
					INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
																		AND H.holiday BETWEEN @PARM_START AND @PARM_STOP
				WHERE T.Employment_Date <= H.holiday
	) X1 ON X1.RSE_No = T1.Tech_No
		AND X1.DTE = T1.DTE