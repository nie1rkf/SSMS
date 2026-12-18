DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '3/15/2020'
SET @PARM_STOP	= '3/21/2020'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	RES_No			VARCHAR(20)
	, RES_Name		VARCHAR(50)
	, RES_Group		VARCHAR(20)
	, Salary		VARCHAR(2)
	, RES_State		VARCHAR(30)
	, GroupBy		INT
	, WeekOf		DATETIME
	, RES_Date		DATETIME
	, DisplayDate	VARCHAR(10)
	, DteName		VARCHAR(10)
	, WO_No			VARCHAR(20)
	, Start_Time	DATETIME
	, Stop_Time		DATETIME
	, Break_Time	DEC(10,2)
	, Duration_Total DEC(10,2)
	, Purpose		VARCHAR(20)
	, [Shift]		VARCHAR(10)
	, WE			VARCHAR(2)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	RES_No			VARCHAR(20)
	, RES_Name		VARCHAR(50)
	, RES_Group		VARCHAR(20)
	, Salary		VARCHAR(2)
	, RES_State		VARCHAR(30)
	, GroupBy		INT
	, SortBy		INT
	, WeekOf		DATETIME
	, DisplayDate	VARCHAR(10)
	, DteName		VARCHAR(10)
	, RES_Date		DATETIME
	, WO_No			VARCHAR(20)
	, Duration_Total DEC(10,2)
	, Purpose		VARCHAR(20)
	, [Shift]		VARCHAR(10)
	, WE			VARCHAR(2)
)

INSERT INTO #TBL_TEMP
	SELECT	RSE.Res_no					AS RES_No
			, R.Name					AS RES_Name
			, R.[Resource Group No_]	AS RES_Group
			, CASE WHEN R.[Resource Group No_] = 'OHS_AUDIO_SNE' THEN 'X' END AS Salary
			, R.County					AS RES_State
			, 1							AS GroupBy
			, DATEADD(DAY, -DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date) AS WeekOf
			, RSE.Date					AS RES_Date
			, CONVERT(VARCHAR(2), MONTH(RSE.Date)) + '/' + CONVERT(VARCHAR(2), DAY(RSE.Date)) AS DisplayDate
			, LEFT(DATENAME(WEEKDAY, RSE.Date), 3) AS DteName
			, WOL.WO_no					AS WO_No
			, RSE.start_actual	AS Start_Time
			, RSE.stop_actual	AS Stop_Time
			, RSE.break_time	AS Break_Time
			, RSE.duration_actual - RSE.break_time AS Duration_Total
			, RSE.Purpose
			, CASE	WHEN MIS_Reports.dbo.uf_NAV_TimeClean(RSE.start_actual) = '1900-01-01 00:00'
						OR MIS_Reports.dbo.uf_NAV_TimeClean(RSE.stop_actual) = '1900-01-01 00:00'
						OR MIS_Reports.dbo.uf_NAV_TimeClean(RSE.stop_actual) >= '1900-01-01 19:00'
					THEN 'Night' ELSE 'Day' END AS [Shift]
			, CASE WHEN DATEPART(WEEKDAY, RSE.Date) IN (1, 7) THEN 'X' END AS WE
	FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts RSE 
		INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.Res_no
		INNER JOIN
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
				WHERE Type = 'CHARGE'
					AND No_ LIKE '%COVID%'
			) WOL ON WOL.WO_No = RSE.WO_No
	WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
		AND RSE.Type = 1
		AND RSE.Res_no <> ''
		--and RSE.Res_no = '101849'
		--AND RSE.No_ = '101779'

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT T.RES_No			AS RES_No
			, T.RES_Name				AS RES_Name
			, T.RES_Group				AS RES_Group
			, T.Salary					AS Salary
			, T.RES_State				AS RES_State		
			, 1							AS GroupBy		
			, DATEADD(DAY, -DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date) AS WeekOf
			, '1/1/1999'				AS RES_Date
			, NULL						AS DisplayDate
			, RSE.Purpose				AS DteName
			, RSE.[Work Order No_]		AS WO_No
			, MIS_Reports.dbo.uf_NAV_TimeClean(RSE.start_actual)	AS Start_Time
			, MIS_Reports.dbo.uf_NAV_TimeClean(RSE.stop_actual)		AS Stop_Time
			, MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.break_time)	AS Break_Time
			, MIS_Reports.dbo.uf_NAV_TimeDuration(MIS_Reports.dbo.uf_NAV_TimeClean(RSE.start_actual), MIS_Reports.dbo.uf_NAV_TimeClean(RSE.stop_actual))
					 - MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.break_time) AS Duration_Total
			, RSE.Purpose
			, CASE	WHEN MIS_Reports.dbo.uf_NAV_TimeClean(RSE.start_actual) = '1900-01-01 00:00'
						OR MIS_Reports.dbo.uf_NAV_TimeClean(RSE.stop_actual) = '1900-01-01 00:00'
						OR MIS_Reports.dbo.uf_NAV_TimeClean(RSE.stop_actual) >= '1900-01-01 19:00'
					THEN 'Night' ELSE 'Day' END AS [Shift]
			, NULL AS WE
	FROM #TBL_TEMP T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE 
				INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.No_
			ON RSE.No_ = T.RES_No COLLATE Latin1_General_100_CI_AS
				AND DATEADD(DAY, -DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date) = T.WeekOf
				AND RSE.[Work Order No_] = 'NON-WO TIME'

	UNION ALL
	SELECT	DISTINCT T.RES_No			AS RES_No
			, T.RES_Name				AS RES_Name
			, T.RES_Group				AS RES_Group
			, T.Salary					AS Salary
			, T.RES_State				AS RES_State		
			, T.GroupBy					AS GroupBy		
			, DATEADD(DAY, -DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date) AS WeekOf
			, '2/1/1999'				AS RES_Date
			, NULL						AS DisplayDate
			, 'ADMIN'					AS DteName
			, 'ADMIN TIME'				AS WO_No
			, '1900-01-01 00:00:00.000'	AS Start_Time
			, '1900-01-01 02:00:00.000'	AS Stop_Time
			, 0							AS Break_Time
			, 2							AS Duration_Total
			, 'ADMIN'					AS Purpose
			, NULL						AS [Shift]
			, NULL						AS WE
	FROM #TBL_TEMP T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE 
				INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.No_
			ON RSE.No_ = T.RES_No COLLATE Latin1_General_100_CI_AS
				AND DATEADD(DAY, -DATEPART(WEEKDAY, RSE.Date) + 1, RSE.Date) = T.WeekOf
				AND RSE.[Work Order No_] = 'NON-WO TIME'

INSERT INTO #TBL_FINAL
	SELECT	Res_No
			, Res_Name
			, Res_Group
			, Salary
			, RES_State
			, GroupBy
			, ROW_NUMBER() OVER (PARTITION BY Res_No, WeekOf ORDER BY Res_Date) AS SortBy
			, WeekOf
			, DisplayDate
			, DteName
			, Res_Date
			, WO_No
			, SUM(Duration_Total) AS Duration_Total
			, Purpose
			, [Shift]
			, WE
	FROM #TBL_TEMP
	GROUP BY Res_No
			, Res_Name
			, Res_Group
			, Salary
			, RES_State		
			, GroupBy	
			, WO_No
			, WeekOf
			, DisplayDate
			, DteName
			, Res_Date
			, Purpose
			, [Shift]
			, WE

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.Res_No
			, T.Res_Name
			, T.Res_Group
			, T.Salary
			, T.RES_State
			, T.GroupBy
			, M.SortBy	
			, T.WeekOf
			, NULL AS DisplayDate
			, 'Tot' AS DteName
			, M.Res_Date AS Res_Date
			, NULL AS WO_No
			, M.Duration_Total
			, 'TOTAL' AS Purpose
			, NULL AS [Shift]
			, NULL AS WE
	FROM #TBL_FINAL T
		INNER JOIN
			(
				SELECT	RES_No
						, WeekOf
						, MAX(SortBy) + 1 AS SortBy
						, DATEADD(SECOND, 1, MAX(Res_Date)) AS Res_Date
						, SUM(Duration_Total) AS Duration_Total
				FROM #TBL_FINAL
				GROUP BY RES_No
						, WeekOf
			) M ON M.RES_No = T.RES_No
				AND M.WeekOf = T.WeekOf

INSERT INTO #TBL_FINAL			
	SELECT	Res_No
			, Res_Name
			, Res_Group
			, Salary
			, RES_State
			, 2			AS GroupBy	
			, SortBy + 1 AS SortBy -- 10
			, WeekOf
			, NULL		AS DisplayDate
			, 'Reg'		AS DteName
			, NULL		AS Res_Date
			, NULL		AS WO_No
			, CASE WHEN Duration_Total > 40 THEN 40 ELSE Duration_Total END Duration_Total
			, 'REGULAR' AS Purpose
			, NULL		AS [Shift]
			, NULL		AS WE
	FROM #TBL_FINAL
	WHERE Purpose = 'TOTAL'

	UNION ALL
	SELECT	Res_No
			, Res_Name
			, Res_Group
			, Salary
			, RES_State
			, 2			AS GroupBy	
			, SortBy + 2 AS SortBy -- 11
			, WeekOf
			, NULL		AS DisplayDate
			, 'OT'		AS DteName
			, NULL		AS Res_Date
			, NULL		AS WO_No
			, CASE WHEN Duration_Total > 40 THEN Duration_Total - 40 ELSE 0 END Duration_Total
			, 'OVERTIME' AS Purpose
			, NULL		AS [Shift]
			, NULL		AS WE
	FROM #TBL_FINAL
	WHERE Purpose = 'TOTAL'

INSERT INTO #TBL_FINAL
	SELECT	T.Res_No
			, T.Res_Name
			, T.Res_Group
			, T.Salary
			, T.RES_State
			, 2			AS GroupBy	
			, M.SortBy
			, T.WeekOf
			, NULL		AS DisplayDate
			, 'DOT'		AS DteName
			, NULL		AS Res_Date
			, NULL		AS WO_No
			, SUM(T.Duration_Total) AS Duration_Total
			, 'DOT' AS Purpose
			, NULL		AS [Shift]
			, NULL		AS WE
	FROM #TBL_FINAL T
		INNER JOIN
			(
				SELECT	RES_No
						, WeekOf
						, MAX(SortBy) + 1 AS SortBy
				FROM #TBL_FINAL
				GROUP BY RES_No
						, WeekOf
			) M ON M.RES_No = T.RES_No
				AND M.WeekOf = T.WeekOf
	WHERE Purpose = 'SHIFT'
		AND DATEPART(WEEKDAY, Res_Date) IN (1, 7)
	GROUP BY T.Res_No
			, T.Res_Name
			, T.Res_Group
			, T.Salary
			, T.RES_State
			, M.SortBy
			, T.WeekOf

SELECT * FROM #TBL_FINAL
--WHERE RES_No = '101539'
ORDER BY Res_Name
		, GroupBy
		, SortBy
