--==============================================================================================================================================================
-- EXAM_PROD
--==============================================================================================================================================================

DECLARE @PARM_PERIOD		VARCHAR(31)
SET @PARM_PERIOD = 'Period 8 2020'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
--SELECT  @PARM_START, @PARM_STOP	

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_Techs'))
	DROP TABLE #TBL_Techs;

	CREATE TABLE #TBL_Techs
	(
		RSE_No				VARCHAR(20)
		, RSE_NAME			VARCHAR(50)
		, Resource_Group	VARCHAR(20)
		, Employment_Date	DATETIME
		, Termination_Date	DATETIME
		, Blocked			INT
		, City				VARCHAR(30)
		, ST				VARCHAR(30)
		, WeekOf			DATETIME
		, DTE				DATETIME
		, Plan_ProductionDays	DEC(10,1)
		, Placeholder		INT
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_ProdDays'))
	DROP TABLE #TBL_ProdDays;

	CREATE TABLE #TBL_ProdDays
	(
		RSE_No			VARCHAR(20)
		, WO_No			VARCHAR(20)
		, DTE			DATETIME
		, Purpose		VARCHAR(20)
		, Purpose_Label	VARCHAR(2)
		, Duration_Hrs	DEC(10,2)
		, Prod_Days		DEC(10,1)
		, Unit_No		VARCHAR(20)
		, CSC			VARCHAR(65)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TimeOff'))
	DROP TABLE #TBL_TimeOff;

	CREATE TABLE #TBL_TimeOff
	(
		RSE_No			VARCHAR(20)
		, DTE			DATETIME
		, Purpose		VARCHAR(20)
		, Purpose_Label	VARCHAR(1)
		, TimeOff_Days	DEC(10,1)
	)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	RSE_No				VARCHAR(20)
	, RSE_NAME			VARCHAR(50)
	, Resource_Group	VARCHAR(20)
	, City				VARCHAR(30)
	, ST				VARCHAR(30)
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, WeekOf			DATETIME
	, DTE				DATETIME
	, WO_No				VARCHAR(20)
	, WO_ROWNo			INT
	, Purpose			VARCHAR(20)
	, Purpose_Label		VARCHAR(2)
	, Duration_Hrs		DEC(10,2)
	, Plan_ProductionDays DEC(10,1)
	, Prod_Days			DEC(10,1)
	, TimeOff_Days		DEC(10,1)
	, Total_Days		DEC(10,1)
	, DisplayLabel		VARCHAR(20)
	, DurationLabel		VARCHAR(20)
	, Unit_No			VARCHAR(20)
	, CSC				VARCHAR(65)
)

INSERT INTO #TBL_Techs
	SELECT	T.RSE_No
			, T.RSE_NAME
			, T.Resource_Group
			, T.Employment_Date
			, T.Termination_Date
			, T.Blocked
			, T.City
			, T.ST
			, D.WeekOf
			, D.FullDate AS DTE
			, D.ProductionDays AS Plan_ProductionDays
			, Placeholder
	FROM
	(
		SELECT	DISTINCT COALESCE(E.No_, R.No_)	COLLATE SQL_Latin1_General_CP1_CI_AS AS RSE_No 
				, COALESCE(E.[Last Name] + CASE WHEN E.[First Name] = '' THEN '' ELSE ', ' + E.[First Name] END, R.Name) + CASE WHEN E.Blocked = 1 THEN ' (Term)' ELSE '' END AS RSE_NAME
				, R.[Resource Group No_] AS Resource_Group
				, COALESCE(NULLIF(E.[Employment Date], '17530101'), '19000101') AS Employment_Date
				, NULLIF(E.[Termination Date], '17530101') AS Termination_Date
				, COALESCE(E.blocked, R.blocked) AS Blocked
				, NULLIF(E.City, '') AS City
				, NULLIF(E.County, '') AS ST
				, R.placeholder AS Placeholder
		FROM EXM_NAVISION.dbo.Examinetics$Employee E
			FULL OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R ON R.No_ = E.No_
			INNER JOIN
				(
					SELECT 	No_	AS OHS_ID
							, DATEADD(DAY, 1 - DATEPART(WEEKDAY, [Date]), [Date]) AS WeekOf
							, SUM(MIS_Reports.dbo.uf_NAV_TimeDuration([start_Actual], [stop_Actual])) AS Duration_Total
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] A
					WHERE Date BETWEEN @PARM_START AND @PARM_STOP
						AND Type = 1
						AND No_ <> ''
					GROUP BY No_
							, DATEADD(DAY, 1 - DATEPART(WEEKDAY, [Date]), [Date])
				) S ON S.OHS_ID = R.No_
		WHERE R.Type = 0
			AND R.[Resource Group No_] NOT IN ('OHS_EXTRA', 'MMP_XRAY_TEMP')
			AND (COALESCE(E.blocked, R.blocked) = 0 OR (COALESCE(E.blocked, R.blocked) = 1 AND COALESCE(S.Duration_Total, 0) > 0))
			AND (E.[Termination Date] <= @PARM_STOP
				OR NULLIF(E.[Termination Date], '1/1/1753') IS NULL)
	) T
	CROSS JOIN MIS_Reports.dbo.Tableau_DimDate D
		WHERE D.FullDate BETWEEN @PARM_START AND @PARM_STOP

--SELECT * FROM #TBL_Techs
select * from #TBL_ProdDays
	INSERT INTO #TBL_ProdDays
		SELECT	RSE_No
				, WO_No
				, DTE
				, Purpose
				, CASE Purpose
					WHEN 'SHIFT' THEN 'S' 
					WHEN 'TRAVEL' THEN 'TV' 
					WHEN 'DRIVE' THEN 'D' END AS Purpose_Label
				, SUM(Duration_Actual) AS Duration_Hrs
				, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
					CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= HalfDay_Contract THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS PROD_Days 
				, Unit_No
				, CSC
		FROM
		(
			SELECT	DISTINCT RSE.No_ AS RSE_No
					, RSE.[Date] AS DTE
					, NULLIF(RSE.[Work Order No_], 'NON-WO TIME') AS WO_No
					, RSE.Purpose
					-- Duration Hours
					, CASE	WHEN  NULLIF(RSE.[start_Actual], '1/1/1753') IS NOT NULL AND NULLIF(RSE.[stop_Actual], '1/1/1753') IS NOT NULL
							THEN CONVERT(DEC(38, 2), 
								CASE	WHEN RSE.[start_Actual] < RSE.[stop_Actual]
										THEN DATEDIFF(SECOND, RSE.[start_Actual], RSE.[stop_Actual])/ 3600.00
										ELSE DATEDIFF(SECOND, RSE.[start_Actual], DATEADD(DAY, 1, RSE.[stop_Actual]))/ 3600.00 END) 
							ELSE NULL END
					-- Break Hours
						- CASE	WHEN NULLIF(RSE.break_time, '1/1/1753') IS NULL OR (DATEPART(HOUR, RSE.break_time) = 0 AND DATEPART(MINUTE, RSE.break_time) = 0) 
								THEN 0 
								ELSE CONVERT(DEC(38, 2)
									, DATEPART(HOUR, CONVERT(DATETIME, CONVERT(TIME, RSE.break_time))) + ((DATEPART(MINUTE, CONVERT(DATETIME, CONVERT(TIME, RSE.break_time))) * 1.0) / 60)) END AS Duration_Actual

					, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0) AS Screening_Hrs
					, CASE WHEN COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0) > 0 THEN CC.HDAY_Hrs ELSE 0 END AS HalfDay_Contract
					--, COALESCE(U.Unit_No, '') AS Unit_No
					, STUFF((SELECT	DISTINCT CHAR(10) + No_ 
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
							WHERE [Work Order No_] = WOH.No_
								AND [Date] = RSE.[Date]
								AND Purpose = 'SHIFT'
								AND Type = 2
								AND No_ <> ''
							FOR XML PATH('')),1,1,'') AS Unit_No
					, CASE WHEN WOH.No_ = 'NON-WO TIME' OR RSE.Purpose <> 'SHIFT' THEN '' ELSE WOH.[Account Administrator] END AS CSC
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
				LEFT OUTER JOIN 
					(
						SELECT	DISTINCT [Work Order No_] AS WO_No
								, [Date] AS DTE
								, Purpose
								, No_ AS Unit_No
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
						WHERE Purpose = 'SHIFT'
							AND Type = 2
							AND No_ <> ''
					) U ON U.WO_No = RSE.[Work Order No_]
							AND U.DTE = RSE.[Date]
							AND U.Purpose = RSE.Purpose
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
				--AND RSE.Purpose IN ('SHIFT', 'TRAVEL', 'DRIVE')
				AND RSE.Type = 1
				AND RSE.No_ <> ''
		) A
		GROUP BY RSE_No
				, WO_No
				, DTE
				, Purpose
				, HalfDay_Contract
				, Unit_No
				, CSC

--============================================================================================================================================
	INSERT INTO #TBL_TimeOff
		-- Time Off Days
		SELECT	RSE.No_ AS RSE_No
				, RSE.[Date] AS DTE
				, RSE.Purpose
				, LEFT(RSE.Purpose, 1) AS TO_Label
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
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
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'TRAINING'

		-- 'HOLIDAY' and 'PROD_OFF_PTO' 
		UNION ALL
		SELECT	T.RSE_No AS RSE_No
				, H.holiday AS DTE
				, CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END AS Purpose
				, CASE WHEN H.field = 0 THEN 'H' ELSE 'P' END AS Purpose_Label
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM 
		(
			SELECT DISTINCT RSE_No
					, Employment_Date
			FROM #TBL_Techs
		) T
			INNER JOIN EXM_NAVISION.dbo.Examinetics$EXM_Holidays H ON (H.field = 0  OR (H.name LIKE '%Prod Off%' AND field = 1)) 
																AND H.holiday BETWEEN @PARM_START AND @PARM_STOP
		WHERE T.Employment_Date <= H.holiday

	INSERT INTO #TBL_TimeOff
		-- ROTATION Days
		SELECT	DISTINCT RSE.No_ AS RSE_No
				, D.FullDate
				, RSE.Purpose
				, 'R' AS Purpose_Label
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN 		
				(
					SELECT DISTINCT RSE_No
							, Employment_Date
					FROM #TBL_Techs
				) T ON T.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
			FULL OUTER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.WeekOf = RSE.Date
											AND D.DayNumberOfWeek NOT IN (1, 7)
			LEFT OUTER JOIN #TBL_TimeOff A ON A.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										AND A.DTE = D.FullDate
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'ROTATION'
			AND A.DTE IS NULL

INSERT INTO #TBL_FINAL
	SELECT	T.RSE_No
			, T.RSE_NAME
			, T.Resource_Group
			, T.City
			, T.ST
			, T.Employment_Date
			, T.Termination_Date
			, T.Blocked
			, T.WeekOf
			, T.DTE
			, S.WO_No
			, CASE WHEN S.WO_No IS NOT NULL THEN ROW_NUMBER() OVER (PARTITION BY S.RSE_No, S.WO_No ORDER BY S.DTE) END AS WO_ROWNo
			, CASE	WHEN O.Purpose_Label = 'R' AND COALESCE(S.Prod_Days, 0) > 0 THEN 'ROTSHIFT' 
					WHEN T.DTE>= T.Termination_Date AND COALESCE(O.Purpose, S.Purpose) IS NULL THEN 'TERM'
					ELSE COALESCE(O.Purpose, S.Purpose) END AS Purpose

			, CASE	WHEN (T.DTE < T.Employment_Date OR T.DTE>= T.Termination_Date) AND COALESCE(O.Purpose, S.Purpose) IS NULL THEN 'X' 
					ELSE COALESCE(O.Purpose_Label, S.Purpose_Label, '') END AS Purpose_Label

			, COALESCE(S.Duration_Hrs, 0) AS Duration_Hrs
			, CASE WHEN S.Purpose NOT IN ('DRIVE') THEN T.Plan_ProductionDays ELSE 0 END AS Plan_ProductionDays
			, COALESCE(S.Prod_Days, 0) AS Prod_Days
			, COALESCE(O.TimeOff_Days, 0) AS TimeOff_Days
			, CASE WHEN O.Purpose_Label = 'R' AND COALESCE(S.Prod_Days, 0) > 0 THEN COALESCE(S.Prod_Days, 0) ELSE COALESCE(S.Prod_Days, 0) + COALESCE(O.TimeOff_Days, 0) END AS Total_Days
				
			, CASE	WHEN T.DTE < T.Employment_Date OR T.DTE>= T.Termination_Date THEN 'X'
					WHEN O.Purpose_Label = 'R' AND COALESCE(S.Prod_Days, 0) > 0 THEN 'R/' + CONVERT(VARCHAR(5), S.Prod_Days) 
					WHEN S.Purpose_Label IN ('S') THEN CONVERT(VARCHAR(5), S.Prod_Days) 
					ELSE COALESCE(O.Purpose_Label, S.Purpose_Label) END AS DisplayLabel
				
			, CASE	WHEN T.DTE < T.Employment_Date THEN 'X'
					WHEN S.Purpose_Label IN ('D', 'S') THEN CONVERT(VARCHAR(3), CONVERT(INT, ROUND(S.Duration_Hrs, 0)))
					ELSE O.Purpose_Label END AS DurationLabel
			, S.Unit_No
			, S.CSC
	FROM #TBL_Techs T
		LEFT OUTER JOIN #TBL_ProdDays S ON S.RSE_No = T.RSE_No
									AND S.DTE = T.DTE
		LEFT OUTER JOIN #TBL_TimeOff O ON O.RSE_No = T.RSE_No
									AND O.DTE = T.DTE


--SELECT * FROM #TBL_ProdDays WHERE RSE_No = '101891' ORDER BY DTE

--SELECT * FROM #TBL_FINAL WHERE RSE_No = '101891' ORDER BY DTE

SELECT	T.RSE_No				
		, T.RSE_NAME			
		, T.Resource_Group	
		, T.City				
		, T.ST				
		, T.Employment_Date	
		, T.Termination_Date	
		, T.WeekOf			
		, T.DTE
		, T.WO_No
		, T.WO_ROWNo
		, T.Purpose			
		, T.Purpose_Label		
		, T.Plan_ProductionDays
		, T.Prod_Days			
		, T.TimeOff_Days		
		, T.Total_Days		
		, T.DisplayLabel
		, COALESCE(REV.WO_Revenue, 0) AS WO_Revenue
		, STUFF((	SELECT DISTINCT CHAR(10) + Unit_No
					FROM #TBL_FINAL 
					WHERE RSE_No = T.RSE_No
						AND WeekOf = T.WeekOf
						AND Unit_No <> ''
					FOR XML PATH('')),1,1,''
				) AS Unit_No
		, STUFF((	SELECT DISTINCT CHAR(10) + CSC
					FROM #TBL_FINAL 
					WHERE RSE_No = T.RSE_No
						AND WeekOf = T.WeekOf
						AND CSC <> ''
					FOR XML PATH('')),1,1,''
				) AS CSC
		, HR.Total_Hrs
FROM #TBL_FINAL T
	LEFT OUTER JOIN 
		(
			SELECT	RSE_No
					, WeekOf
					, SUM(Duration_Hrs) AS Total_Hrs
			FROM #TBL_FINAL
			GROUP BY RSE_No
					, WeekOf
		) HR ON HR.RSE_No = T.RSE_No
			AND HR.WeekOf = T.WeekOf
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT A.WO_No
					, A.WO_ROWNo
					, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(A.WO_No, 'OPEN', NULL, 'NON')) / M.WO_CT AS WO_Revenue
			FROM #TBL_FINAL A
				INNER JOIN
					(
						SELECT WO_No
								, COUNT(*) AS WO_CT
						FROM #TBL_FINAL
						WHERE WO_ROWNo = 1
						GROUP BY WO_No
					) M ON M.WO_No = A.WO_No

			WHERE A.WO_ROWNo = 1
		) REV ON REV.WO_No = T.WO_No
			AND REV.WO_ROWNo = T.WO_ROWNo
--WHERE T.RSE_No = '101891'
--AND DTE = '2020-08-03 00:00:00.000'
	--AND T.Purpose <> 'DRIVE'
	where DisplayLabel = '0.0'
ORDER BY T.Resource_Group
		, T.RSE_NAME
		, T.DTE