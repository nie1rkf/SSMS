DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_SERVICE	VARCHAR(20)

SET @PARM_PERIOD	= 'Period 1 2021'
SET @PARM_SERVICE	= 'AUDIO'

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
	, RSE_Name			VARCHAR(50)
	, Tech_Rank			INT
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, CSC			VARCHAR(65)
	, WeekOf			DATETIME
	, DTE				DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ProdDays'))
DROP TABLE #TBL_ProdDays;

CREATE TABLE #TBL_ProdDays
(
	RSE_No			VARCHAR(20)
	, WeekOf		DATETIME
	, DTE			DATETIME
	, Purpose		VARCHAR(20)
	, Duration_Hrs	DEC(10,2)
	, Prod_Days		DEC(10,1)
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
	, TimeOff_Days	DEC(10,1)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	RSE_No				VARCHAR(20)
	, RSE_Name			VARCHAR(50)
	, Tech_Rank			INT
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, WeekOf			DATETIME
	, DTE				DATETIME
	, Purpose			VARCHAR(20)
	, Duration_Hrs		DEC(10,2)
	, Prod_Days			DEC(10,1)
	, TimeOff_Days		DEC(10,1)
	, Total_Days		DEC(10,1)
	, CSC				VARCHAR(65)
	, CSC_Label			VARCHAR(5)
)

INSERT INTO #TBL_Techs
	SELECT	T.RSE_No
			, T.RSE_Name
			, T.Tech_Rank
			, T.Employment_Date
			, T.Termination_Date
			, T.Blocked
			, COALESCE(CSC.CSC, 'N/A') AS CSC
			, D.WeekOf
			, D.FullDate AS DTE
	FROM
	(
		SELECT	DISTINCT COALESCE(E.No_, R.No_)	COLLATE SQL_Latin1_General_CP1_CI_AS AS RSE_No 
				, COALESCE(E.[Last Name] + CASE WHEN E.[First Name] = '' THEN '' ELSE ', ' + E.[First Name] END, R.Name) + CASE WHEN E.Blocked = 1 THEN ' (Term)' ELSE '' END AS RSE_Name
				, NULLIF(R.[rank], 0) AS Tech_Rank
				, COALESCE(NULLIF(E.[Employment Date], '17530101'), '19000101') AS Employment_Date
				, NULLIF(E.[Termination Date], '17530101') AS Termination_Date
				, COALESCE(E.blocked, R.blocked) AS Blocked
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
			AND (R.[Resource Group No_] NOT IN ('OHS_EXTRA', 'MMP_XRAY_TEMP') 
				OR CHARINDEX('COVID', R.[Resource Group No_]) = 0)
			AND (COALESCE(E.blocked, R.blocked) = 0 OR (COALESCE(E.blocked, R.blocked) = 1 AND COALESCE(S.Duration_Total, 0) > 0))
			AND (E.[Termination Date] <= @PARM_STOP
				OR NULLIF(E.[Termination Date], '1/1/1753') IS NULL)
	) T
		LEFT OUTER JOIN
			(
				SELECT B.RSE_No
					, A.[owner] AS CSC
				FROM dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(

							SELECT	RR.target	AS RSE_No
									, MIN(RM.region_no) AS Region_No
									, MAX(RM.productivity) AS MAX_Productivity
							FROM dbo.Examinetics$region_mgmt RM
								INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= @PARM_START
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
								AND RR.type = 'PERSON'
							GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) CSC ON CSC.RSE_No = T.RSE_No
		CROSS JOIN MIS_Reports.dbo.Tableau_DimDate D
	WHERE D.FullDate BETWEEN @PARM_START AND @PARM_STOP
		--AND D.DayNumberOfWeek NOT IN (1,7)

	--SELECT distinct RSE_No, RSE_Name FROM #TBL_Techs order by RSE_Name

INSERT INTO #TBL_ProdDays
	SELECT	R.RSE_No
			, DATEADD(DAY, 1 - DATEPART(WEEKDAY, R.DTE), R.DTE) AS WeekOf
			, R.DTE			
			, R.Purpose		
			, R.Duration_Hrs	
			, R.Prod_Days	
	FROM
	(
		-- RSE_OHS_Days & RSE_UNIT_Days
		SELECT	RSE_No
				, DTE
				, Purpose
				, SUM(Duration_Actual - Break_Time) as Duration_Hrs
				, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
					CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= Contract_Day THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS Prod_Days
		FROM
		(
			SELECT	RSE.No_ AS RSE_No
					, RSE.Date AS DTE
					, RSE.Purpose
					, CC.HDAY_Hrs AS Contract_Day
					, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[start_Actual], RSE.[stop_Actual]), 0)) AS Duration_Actual
					, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.break_time), 0)) AS Break_Time
					, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Screening_Hrs
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					ON WOH.No_ = RSE.[Work Order No_]
						AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'COTTON DUST', 'COVID')
						AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
				INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND RSE.No_ <> ''
				AND RSE.Type = 1
			GROUP BY RSE.No_
					, WOH.[Account Administrator]
					, RSE.Date
					, RSE.Purpose
					, CC.HDAY_Hrs
		) A
		GROUP BY RSE_No
				, DTE
				, Purpose
				, Contract_Day
	) R
	--SELECT * FROM #TBL_ProdDays WHERE WO_No = '512645'
	
--============================================================================================================================================
	INSERT INTO #TBL_TimeOff
		-- 'HOLIDAY' and 'PROD_OFF_PTO' 
		SELECT	T.RSE_No AS RSE_No
				, H.holiday AS DTE
				, CASE WHEN H.field = 0 THEN 'HOLIDAY' ELSE 'PTO' END AS Purpose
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
		-- Time Off Days
		SELECT	RSE.No_ AS RSE_No
				, RSE.[Date] AS DTE
				, RSE.Purpose
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
														AND OS.type = 'RESSCHED_TYPE'
														AND OS.productive_time = 0
			LEFT OUTER JOIN #TBL_TimeOff A ON A.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										AND A.DTE = RSE.[Date]
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose NOT IN ('10 HR OFF DUTY', '34 HR RESET')
			AND DATEPART(WEEKDAY, [Date]) NOT IN (1, 7)
			AND A.DTE IS NULL

		-- 'TRAINING'
		UNION ALL
		SELECT	RSE.No_ AS RSE_No
				, RSE.[Date] AS DTE
				, 'TRAINING' AS Purpose
				, CONVERT(DEC(10,1), 1) AS TimeOff_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			LEFT OUTER JOIN #TBL_TimeOff A ON A.RSE_No = RSE.No_ COLLATE Latin1_General_100_CI_AS
										AND A.DTE = RSE.[Date]
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.Type = 1
			AND RSE.No_ <> ''
			AND RSE.Purpose = 'TRAINING'
			AND A.DTE IS NULL

	INSERT INTO #TBL_TimeOff
		-- ROTATION Days
		SELECT	DISTINCT RSE.No_ AS RSE_No
				, D.FullDate
				, RSE.Purpose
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
			, T.RSE_Name
			, T.Tech_Rank
			, T.Employment_Date
			, T.Termination_Date
			, T.Blocked
			, T.WeekOf
			, T.DTE
			, CASE	WHEN O.Purpose = 'ROTATION' AND COALESCE(S.Prod_Days, 0) > 0 THEN 'ROTSHIFT' 
					WHEN T.DTE >= T.Termination_Date AND COALESCE(O.Purpose, S.Purpose) IS NULL THEN 'TERM'
					ELSE COALESCE(O.Purpose, S.Purpose) END AS Purpose
			, COALESCE(S.Duration_Hrs, 0) AS Duration_Hrs
			, COALESCE(S.Prod_Days, 0) AS Prod_Days
			, COALESCE(O.TimeOff_Days, 0) AS TimeOff_Days
			, CASE WHEN O.Purpose = 'ROTATION' AND COALESCE(S.Prod_Days, 0) > 0 THEN COALESCE(S.Prod_Days, 0) ELSE COALESCE(S.Prod_Days, 0) + COALESCE(O.TimeOff_Days, 0) END AS Total_Days
			, T.CSC
			, CASE WHEN T.CSC = 'N/A' THEN '-' ELSE LEFT(T.CSC, 1) + SUBSTRING(T.CSC, CHARINDEX('.', T.CSC) + 1, 1) END AS CSC_Label
	FROM #TBL_Techs T
		LEFT OUTER JOIN #TBL_ProdDays S ON S.RSE_No = T.RSE_No
									AND S.DTE = T.DTE
		LEFT OUTER JOIN #TBL_TimeOff O ON O.RSE_No = T.RSE_No
									AND O.DTE = T.DTE

--SELECT * FROM #TBL_FINAL WHERE RSE_No = '100012' AND DTE = '2020-08-03 00:00:00.000' ORDER BY DTE

SELECT	RSE_No				
		, RSE_Name
		, Tech_Rank
		, Employment_Date	
		, Termination_Date
		, CSC
		, CSC_Label
		, WK_Num	
		, WeekOf
		, Prod_Days			
		, TimeOff_Days
		, Total_Days
		, Total_Hrs
		, CASE WHEN (Tech_Rank IN (1, 2) AND Total_Hrs < 40) OR (Tech_Rank = 3 AND Total_Hrs > 36) THEN 1 ELSE 0 END AS Hrs_Exceptions
		, Hours_Highlight
FROM
(
	SELECT	T.RSE_No				
			, T.RSE_Name
			, T.Tech_Rank
			, T.Employment_Date	
			, T.Termination_Date
			, T.CSC
			, T.CSC_Label
			, W.WK_Num	
			, T.WeekOf
			, SUM(T.Prod_Days)		AS Prod_Days			
			, SUM(T.TimeOff_Days)	AS TimeOff_Days
			, SUM(T.Total_Days)		AS Total_Days
			, SUM(T.Duration_Hrs) + 2 /*Admin Time*/	AS Total_Hrs		
			, CASE WHEN (T.Tech_Rank IN (1, 2) AND SUM(T.Duration_Hrs) + 2 < 40) 
						OR (T.Tech_Rank = 3 AND SUM(T.Duration_Hrs) + 2 > 40) THEN 1 ELSE 0 END AS Hours_Highlight
	FROM #TBL_FINAL T
		INNER JOIN
			(
				SELECT WeekOf
						, ROW_NUMBER() OVER (ORDER BY WeekOf) AS WK_Num
				FROM
				(
					SELECT	DISTINCT WeekOf
					FROM #TBL_FINAL
				) A
			) W ON W.WeekOf = T.WeekOf
	WHERE T.Tech_Rank IS NOT NULL
		and t.RSE_No in ('101653', '101652')
	GROUP BY T.RSE_No				
			, T.RSE_Name
			, T.Tech_Rank
			, T.Employment_Date	
			, T.Termination_Date
			, T.CSC
			, T.CSC_Label
			, W.WK_Num	
			, T.WeekOf
	) Z
ORDER BY Tech_Rank
		, WK_Num
		, Total_Hrs DESC

