--select	No_ as WO_No
--		, S.WO_Status
--		, [Service Start Date]
--		, [Service End Date]
--		, DATEDIFF(DAY, [Service Start Date], [Service End Date]) + 1 AS DY
--		, DATEPART(WEEKDAY, [Service Start Date]) AS START_DAY
--		, DATEPART(WEEKDAY, [Service End Date]) AS START_END
--from dbo.[Examinetics$Work Order Header] WOH
--	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
--where year([Service Start Date]) = 2018
--	and service_type = 'MMP'
--	AND No_ = '377323'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WO_No		VARCHAR(20)
	, WO_Status	VARCHAR(20)
	, DTE		DATETIME
)

;WITH CTE
AS
(
	select	No_ as WO_No
			, S.WO_Status
			, [Service Start Date] AS DTE
	from dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	where year([Service Start Date]) = 2018
		and service_type = 'MMP'
		--AND No_ = '390643'

	UNION ALL
	SELECT CTE.WO_No
			, CTE.WO_Status
			, DATEADD(DAY, 1, DTE) AS DTE

	FROM CTE
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = CTE.WO_No
	WHERE DTE < WOH.[Service End Date]
)

INSERT INTO #TBL_TEMP
	SELECT * FROM CTE


IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

--SELECT	WO_No
--		, WO_Status
--		, Period_Start
--		, Service_Start_Date
--		, Period_End
--		, Service_End_Date
--		, CASE WHEN Period_Start <> Period_End THEN 'X' ELSE '' END AS Multiple_Periods
--		, WE
--FROM
--(
	--SELECT	WO_No
	--		, WO_Status
	--		, MIS_Reports.dbo.uf_NAV_AccountingPeriod(MIN(DTE)) AS Period_Start
	--		, MIN(DTE) AS Service_Start_Date
	--		, MIS_Reports.dbo.uf_NAV_AccountingPeriod(MAX(DTE)) AS Period_End
	--		, MAX(DTE) AS Service_End_Date
	--		, SUM(X) AS WE
	--		, SUM(UNIT_Days) AS UNIT_Days
	--FROM
	--(
		SELECT	T.WO_No
				, T.WO_Status
				, T.DTE
				, DATEPART(WEEKDAY, T.DTE) AS DOW
				, CASE WHEN DATEPART(WEEKDAY, T.DTE) IN (1,7) THEN 1 ELSE 0 END AS X
				, COALESCE(R.UNIT_Days, 0) AS UNIT_Days
		INTO #TBL_FINAL
		FROM #TBL_TEMP T
			LEFT OUTER JOIN
				(
						SELECT 	WO_No
								, Shift_Day
								, SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) AS UNIT_Days
						FROM
						(
							SELECT	RSE1.[Work Order No_] AS WO_No
									, MIS_Reports.dbo.uf_NAV_Contract_DayHours(0.5, WOH1.[Customer No_], WOH1.[Service Start Date], 1) AS Contract_Day
									, CASE WHEN YEAR(RSE1.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE1.Date)) ELSE NULL END AS Shift_Day
									, SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE1.[screening_start], RSE1.[screening_stop])) AS Shift_Duration
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE1
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1 ON WOH1.No_ = RSE1.[Work Order No_]
							WHERE RSE1.Purpose = 'SHIFT'
								AND RSE1.Type = 2
								AND RSE1.No_ <> ''
							GROUP BY RSE1.[Work Order No_]
									, CASE WHEN YEAR(RSE1.Date) <> 1753 THEN DATEADD(DAY, 0, DATEDIFF(DAY, 0, RSE1.Date)) ELSE NULL END
									, WOH1.[Customer No_]
									, WOH1.[Service Start Date]
						) A
						GROUP BY WO_No
								, Shift_Day
				) R ON R.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
					AND R.Shift_Day = T.DTE
	--) T
	--GROUP BY WO_No
	--		, WO_Status
	--HAVING SUM(X) > 1
--) X
--ORDER BY Service_Start_Date


SELECT	WO_No
		, WO_Status
		, Period_Start
		, Period_End
		, CASE WHEN Period_Start <> Period_End THEN 'X' ELSE '' END AS Multiple_Periods
		, Service_Start_Date
		, Service_End_Date
		, WE
		, UNIT_Days
FROM
(
	SELECT	WO_No
			, WO_Status
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(MIN(DTE)) AS Period_Start
			, MIN(DTE) AS Service_Start_Date
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(MAX(DTE)) AS Period_End
			, MAX(DTE) AS Service_End_Date
			, SUM(X) AS WE
			, SUM(UNIT_Days) AS UNIT_Days
	FROM #TBL_FINAL
	GROUP BY WO_No
			, WO_Status
	HAVING SUM(X) > 1
) X
WHERE WO_Status NOT IN ('LOST')
ORDER BY Service_Start_Date
