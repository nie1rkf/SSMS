
--==============================================================================================================================================================
-- EXAM_PROD
--==============================================================================================================================================================
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_RESGROUP	VARCHAR(20)
DECLARE @PARM_ACTIVE	INT
SET @PARM_PERIOD = 'Period 8 2019'
SET @PARM_RESGROUP = 'AUDIO'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)


IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	RSE_No				VARCHAR(20)
	, RSE_NAME			VARCHAR(50)
	, CITY				VARCHAR(30)
	, ST				VARCHAR(30)
	, Resource_Group	VARCHAR(20)
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, Period			VARCHAR(25)
	, WE				DATETIME
	, DTE				DATETIME
	, Region_Name		VARCHAR(30)
	, CSC_Owner			VARCHAR(65)
	, Period_Days		INT
	, ROT				INT
)

IF OBJECT_ID('tempdb..#TBL_RSE') IS NOT NULL
    DROP TABLE #TBL_RSE

CREATE TABLE #TBL_RSE
(
	WE			DATETIME
	, DTE		DATETIME
	, RSE_No	VARCHAR(20)
	, WO_CSC	VARCHAR(65)
	, PROD_Days	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_UNITS') IS NOT NULL
    DROP TABLE #TBL_UNITS

CREATE TABLE #TBL_UNITS
(
	WE			DATETIME
	, DTE		DATETIME
	, RSE_No	VARCHAR(20)
	, WO_CSC	VARCHAR(65)
	, PROD_Days	INT
	, UNIT		VARCHAR(10)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WE			DATETIME
	, DTE		DATETIME
	, RSE_No	VARCHAR(20)
	, Purpose	VARCHAR(30)
	, TO_Days	INT
)

IF OBJECT_ID('tempdb..#TBL_RSE_TO') IS NOT NULL
    DROP TABLE #TBL_RSE_TO

CREATE TABLE #TBL_RSE_TO
(
	WE				DATETIME
	, DTE				DATETIME
	, RSE_No		VARCHAR(20)
	, Training		INT
	, Bereave		INT
	, DOT			INT
	, Holiday		INT
	, Jury			INT
	, PTO			INT
	, Rotation		INT
	, UNSCHEDPTO	INT
	, LOA			INT
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period			VARCHAR(25)
	, CSC_Owner		VARCHAR(65)
	, WO_CSC		VARCHAR(65)
	, RSE_No		VARCHAR(25)
	, RSE_Name		VARCHAR(50)
	, CITY			VARCHAR(30)
	, ST			VARCHAR(30)
	, Resource_Group VARCHAR(20)
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, WE			DATETIME
	, WE_Str		VARCHAR(5)
	, DTE			DATETIME
	, DTE_Str		VARCHAR(5)
	, Period_Days	DEC(10,1)
	, DTE_Days		VARCHAR(10)
	, UNIT_Days		VARCHAR(10)
	, PROD_Days		DEC(10,1)
	, Total_TO		DEC(10,1)
)

--============================================================================================================
-- Create CTE with all the dates within the parameter date range
--============================================================================================================
;WITH CTE
AS
(
	SELECT	CONVERT(DATETIME, @PARM_START) AS WE
			, @PARM_START AS DTE

	UNION ALL
	SELECT	DATEADD(DAY , 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, DTE)), DATEADD(DAY, 1, DTE)) AS WE
			, DATEADD(DAY, 1, DTE) AS DTE
    FROM CTE
    WHERE DTE < @PARM_STOP
)

INSERT INTO #TBL_RES_NO
	SELECT	T.RSE_No
			, T.RSE_NAME
			, T.City
			, T.ST
			, T.Resource_Group
			, T.Employment_Date
			, T.Termination_Date
			, T.Blocked
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(T.WE) AS Period
			, T.WE
			, T.DTE
			, COALESCE(A1.Region_Name, 'Not Assigned') AS Region_Name
			, COALESCE(A1.CSC, 'Not Assigned') AS CSC_Owner
			, CASE WHEN DATEPART(WEEKDAY, T.DTE) IN (1, 7) OR T.Employment_Date > T.DTE THEN 0 ELSE 1 END AS Period_Days
			, COALESCE(ROT.ROT, 0) AS ROT
	FROM
	(
		SELECT	S.RSE_No
				, S.RSE_NAME
				, S.City
				, S.ST
				, S.Resource_Group
				, S.Employment_Date
				, S.Termination_Date
				, S.Blocked
				, CTE.WE
				, CTE.DTE
				, S.Duration_Total
		FROM
		(
			SELECT	DISTINCT COALESCE(E.No_, R.No_)	COLLATE SQL_Latin1_General_CP1_CI_AS AS RSE_No 
					, COALESCE(E.[Last Name] + ', ' + E.[First Name], R.Name) + CASE WHEN E.Blocked = 1 THEN ' (Term)' ELSE '' END AS RSE_NAME
					, E.City
					, E.County AS ST
					, R.[Resource Group No_] AS Resource_Group
					, E.[Employment Date] AS Employment_Date
					, E.[Termination Date] AS Termination_Date
					, E.blocked AS Blocked
					, COALESCE(s.Duration_Total, 0) AS Duration_Total
			FROM EXM_NAVISION.dbo.Examinetics$Employee E
				FULL OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Resource] R ON R.No_ = E.No_
				LEFT OUTER JOIN
					(
						SELECT	RSE_No
								, WeekOf
								, SUM(CASE	WHEN (COALESCE(duration_actual, 0) - break_time) < 0 THEN 0
											ELSE (COALESCE(duration_actual, 0) - break_time) END) AS Duration_Total
						FROM
						(
							SELECT 	A.No_	AS RSE_No
									, DATEADD(DAY, 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, COALESCE(NULLIF([Date], '17530101'), '19000101'))), DATEADD(DAY, 1, COALESCE(NULLIF([Date], '17530101'), '19000101'))) AS WeekOf
									, CASE	WHEN  NULLIF(A.[start_Actual], '1/1/1753') IS NOT NULL AND NULLIF(A.[stop_Actual], '1/1/1753') IS NOT NULL
											THEN CONVERT(DEC(38, 2), 
												CASE	WHEN A.[start_Actual] < A.[stop_Actual]
														THEN DATEDIFF(SECOND, A.[start_Actual], A.[stop_Actual])/ 3600.00
														ELSE DATEDIFF(SECOND, A.[start_Actual], DATEADD(DAY, 1, A.[stop_Actual]))/ 3600.00 END) 
											ELSE NULL END AS duration_actual
									, CASE	WHEN NULLIF(A.break_time, '1/1/1753') IS NULL OR (DATEPART(HOUR, A.break_time) = 0 AND DATEPART(MINUTE, A.break_time) = 0) 
											THEN 0 
											ELSE CONVERT(DEC(38, 2)
												, DATEPART(HOUR, CONVERT(DATETIME, CONVERT(TIME, A.break_time))) + ((DATEPART(MINUTE, CONVERT(DATETIME, CONVERT(TIME, A.break_time))) * 1.0) / 60)) END AS break_time
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] A
								INNER JOIN
									(
										SELECT	No_	AS OHS_ID
												, MAX(DATEADD(DAY, 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, [Date])), DATEADD(DAY, 1, [Date]))) AS MAX_WeekOf
										FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
										WHERE  NULLIF([Date], '17530101') IS NOT NULL
										GROUP BY No_
									) B ON B.OHS_ID = A.No_
										AND B.MAX_WeekOf = DATEADD(DAY, 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, COALESCE(NULLIF([Date], '17530101'), '19000101'))), DATEADD(DAY, 1, COALESCE(NULLIF([Date], '17530101'), '19000101')))
							WHERE A.Type = 1
								AND A.No_ <> ''
						) RSE
					GROUP BY RSE_No
							, WeekOf
				) S ON S.RSE_No = R.No_
			WHERE (COALESCE(E.blocked, R.blocked) = 0 OR (COALESCE(E.blocked, R.blocked) = 1 AND COALESCE(S.Duration_Total, 0) > 0))
				AND placeholder = 0
				AND Name NOT LIKE 'Nurse_%'
				AND CHARINDEX(@PARM_RESGROUP, [Resource Group No_]) > 0
				AND R.[Resource Group No_] NOT IN ('OHS_EXTRA')
		) S
			CROSS JOIN CTE
		--WHERE R.Employment_Date <= CTE.DTE
	) T
		LEFT OUTER JOIN
			(
				SELECT B.RSE_No
					, A.name AS Region_Name
					, [owner] AS CSC
					, A.date_start
					, A.date_stop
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
			) A1 ON A1.RSE_No = T.RSE_No
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT No_ AS RSE_No
						, DATEADD(DAY , 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, [Date])), DATEADD(DAY, 1, [Date])) AS WE
						, 1 AS ROT
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 1
					AND Purpose = 'ROTATION'
			) ROT ON ROT.RSE_No = T.RSE_No
				AND ROT.WE = T.WE

-- SELECT * FROM #TBL_RES_NO WHERE OHS_ID in ('100382') and dte = '2019-08-12 00:00:00.000' order by ohs_name, dte


INSERT INTO #TBL_RSE
	SELECT	WE
			, DTE
			, RSE_No
			, WO_CSC
			, SUM(PROD_Days) AS PROD_Days
	FROM
	(
		SELECT	WE
				, DTE
				, RSE_No
				, WO_CSC
				, COALESCE(SUM(Screening_Hrs), 0) AS Screening_Hrs
				, HalfDay_Contract
				, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
					CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= HalfDay_Contract THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS PROD_Days 
		FROM
		(
			SELECT	DATEADD(d, - (DATEPART(dw, RSE.[Date]) -1), Date) AS WE
					, RSE.[Date] AS DTE
					, RSE.No_ AS RSE_No
					, WOH.[Account Administrator] AS WO_CSC
					, RSE.[Work Order No_] AS WO_No
					, MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]) AS Screening_Hrs
					, MIS_Reports.dbo.uf_NAV_Contract_DayHours(0.5, WOH.[Customer No_], WOH.[Service Start Date], 1) AS HalfDay_Contract
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN
					(
						SELECT DISTINCT RSE_No
						FROM #TBL_RES_NO
					) R ON R.RSE_No = RSE.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				AND RSE.Purpose = 'SHIFT'
		) A
		GROUP BY WE
				, DTE
				, RSE_No
				, WO_CSC
				, HalfDay_Contract
	) B
	GROUP BY WE
			, DTE
			, RSE_No
			, WO_CSC

--	select * from #TBL_RSE WHERE OHS_ID in ('101511') and dte = '2019-08-14 00:00:00.000' order by dte

INSERT INTO #TBL_UNITS
		SELECT	DISTINCT A.WE
				, A.DTE
				, A.OHS_ID
				, A.WO_CSC
				, 1 AS PROD_Days
				, CASE WHEN A.NUT_program = 1 THEN 'NUT' ELSE U.UNIT END AS UNIT
		FROM
		(
			SELECT	DISTINCT DATEADD(DAY, - (DATEPART(WEEKDAY, RSE.[Date]) -1), Date) AS WE
					, RSE.[Date] AS DTE
					, RSE.No_ AS OHS_ID
					, WOH.[Account Administrator] AS WO_CSC
					, RSE.[Work Order No_] AS WO_No
					, WOH.NUT_program
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN
					(
						SELECT DISTINCT RSE_No
						FROM #TBL_RES_NO
					) R ON R.RSE_No = RSE.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				AND RSE.Purpose = 'SHIFT'
				AND RSE.Type = 1
		) A
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT R.[Date] AS DTE
							, R.[Work Order No_] AS WO_No
							, R.No_ AS UNIT
					FROM dbo.[Examinetics$Resource Schedule Entry] R
					WHERE Purpose = 'SHIFT'
						AND Type = 2
				) U ON U.DTE = A.DTE
					AND U.WO_No = A.WO_No

	--select * from #TBL_UNITS WHERE OHS_ID in ('101511') and dte = '2019-08-14 00:00:00.000' 

INSERT INTO #TBL_TEMP
	-- All Time Off
	SELECT	DATEADD(DAY, - (DATEPART(WEEKDAY, RSE.[Date]) -1), RSE.[Date]) AS WE
			, RSE.Date AS DTE
			, T.RSE_No
			, RSE.Purpose
			, 1 AS TO_Days
	FROM #TBL_RES_NO T
		INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.No_ = T.RSE_No COLLATE SQL_Latin1_General_CP1_CI_AS
																AND DATEADD(DAY, - (DATEPART(WEEKDAY, [Date]) -1), [Date]) = T.DTE
																AND RSE.Purpose <> 'ROTATION'
		INNER JOIN dbo.Examinetics$Option_Settings OS ON OS.setting = RSE.Purpose
													AND OS.type = 'RESSCHED_TYPE'
													AND OS.productive_time = 0
													--AND OS.paid_time = 1
	WHERE RSE.Type = 1
		AND RSE.No_ <> ''
		AND RSE.Date BETWEEN @PARM_START AND @PARM_STOP
		AND DATEPART(WEEKDAY, [Date]) NOT IN (1, 7)

	-- All TRAINING
	UNION ALL
	SELECT	DISTINCT DATEADD(DAY, - (DATEPART(WEEKDAY, [Date]) -1), Date) AS WE
			, [Date]	AS DTE
			, No_ COLLATE SQL_Latin1_General_CP1_CI_AS	AS OHS_ID 
			, Purpose
			, 1.0		AS PROD_Days
	FROM dbo.[Examinetics$Resource Schedule Entry]
	WHERE Date BETWEEN @PARM_START AND @PARM_STOP
		AND Type = 1
		AND No_ <> ''
		AND Purpose = 'TRAINING'

	-- All 'HOLIDAY' and 'PROD_OFF_PTO'
	UNION ALL
	SELECT	T.WE
			, H.DTE
			, T.RSE_No
			, H.Purpose
			, H.TO_Days
	FROM #TBL_RES_NO T
		LEFT OUTER JOIN
			(
				SELECT	DATEADD(DAY, - (DATEPART(WEEKDAY, [Date]) -1), Date) AS WE
						, Date AS DTE
						, Purpose
						, 1 AS TO_Days
				FROM dbo.uv_SQL_RSE_SplitShifts
				WHERE Res_no IN ('HOLIDAY', 'PROD_OFF_PTO')
					AND Date BETWEEN @PARM_START AND @PARM_STOP
			) H ON H.DTE = T.DTE
	WHERE H.TO_Days IS NOT NULL
		AND T.Employment_Date <= H.DTE

	-- All 'ROTATION'
	UNION ALL
	SELECT	WE
			, DTE
			, RSE_No
			, 'ROTATION' AS Purpose
			, 1 AS TO_Days
	FROM #TBL_RES_NO
	WHERE ROT = 1

--select * from #TBL_TEMP WHERE OHS_ID in ('101762', '101165') and WE = '2019-07-14 00:00:00.000' order by OHS_ID, dte

INSERT INTO #TBL_RSE_TO
	SELECT	WE
			, DTE
			, RSE_No
			, CASE WHEN	SUM(COALESCE([TRAINING], 0))	> 5 THEN 5 ELSE SUM(COALESCE([TRAINING], 0))	END	AS Training
			, CASE WHEN	SUM(COALESCE([BEREAVEMENT], 0))	> 5 THEN 5 ELSE SUM(COALESCE([BEREAVEMENT], 0))	END	AS Bereavement
			, CASE WHEN	SUM(COALESCE([DOT], 0))			> 5 THEN 5 ELSE SUM(COALESCE([DOT], 0))			END	AS DOT
			, CASE WHEN	SUM(COALESCE([HOLIDAY], 0))		> 5 THEN 5 ELSE SUM(COALESCE([HOLIDAY], 0))		END	AS Holiday
			, CASE WHEN	SUM(COALESCE([Jury], 0))		> 5 THEN 5 ELSE SUM(COALESCE([Jury], 0))		END	AS Jury
			, CASE WHEN	SUM(COALESCE([PTO], 0))			> 5 THEN 5 ELSE SUM(COALESCE([PTO], 0))			END	AS PTO
			, CASE WHEN	SUM(COALESCE([ROTATION], 0))	> 5 THEN 5 ELSE SUM(COALESCE([ROTATION], 0))	END	AS Rotation
			, CASE WHEN	SUM(COALESCE([UNSCHEDPTO], 0))	> 5 THEN 5 ELSE SUM(COALESCE([UNSCHEDPTO], 0))	END	AS UNSCHEDPTO
			, CASE WHEN	SUM(COALESCE([LOA], 0))			> 5 THEN 5 ELSE SUM(COALESCE([LOA], 0))			END	AS LOA
	FROM  #TBL_TEMP
		PIVOT
			(
				SUM(TO_Days) FOR Purpose IN ([TRAINING], [BEREAVEMENT], [DOT], [Holiday], [Jury], [PTO], [ROTATION], [UNSCHEDPTO], [LOA])
			) P
	GROUP BY WE
			, DTE
			, RSE_No

-- SELECT * FROM #TBL_RSE_TO WHERE OHS_ID in ('101762', '101165') and WE = '2019-07-14 00:00:00.000' order by OHS_ID, dte

INSERT INTO #TBL_FINAL
	SELECT	Period			
			, CSC_Owner
			, WO_CSC
			, RSE_No		
			, RSE_Name
			, CITY
			, ST
			, Resource_Group
			, Employment_Date
			, Termination_Date
			, Blocked
			, WE			
			, WE_Str		
			, DTE			
			, DTE_Str		
			, Period_Days
			--, CASE WHEN Total_TO > 0 THEN CONVERT(VARCHAR(5), CONVERT(DEC(10,1), Total_TO)) + '*' ELSE CONVERT(VARCHAR(5),  CONVERT(DEC(10,1), PROD_Days)) END AS DTE_Days
			, CASE	WHEN Total_TO > 0 and PROD_Days = 0 THEN TO_Label 
					WHEN Total_TO > 0 and PROD_Days > 0 THEN TO_Label + '/' + CONVERT(VARCHAR(3),  CONVERT(DEC(10,1), PROD_Days))
					WHEN Employment_Date > DTE THEN ' X'
					ELSE CONVERT(VARCHAR(5),  CONVERT(DEC(10,1), PROD_Days)) END AS DTE_Days


			, CASE	WHEN Total_TO > 0 and PROD_Days = 0 THEN TO_Label 
					WHEN Employment_Date > DTE THEN ' X'
					ELSE UNIT END AS UNIT_Days
			, PROD_Days		
			, CASE WHEN PROD_Days > 0 THEN 0 ELSE Total_TO END AS Total_TO
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(R.WE) AS Period
				, CASE WHEN CHARINDEX('.', R.CSC_Owner) > 0 THEN LEFT(R.CSC_Owner, CHARINDEX('.', R.CSC_Owner) - 1) ELSE R.CSC_Owner END CSC_Owner
				, CASE WHEN CHARINDEX('.', T.WO_CSC) > 0 THEN LEFT(T.WO_CSC, CHARINDEX('.', T.WO_CSC) - 1) ELSE T.WO_CSC END WO_CSC
				, R.RSE_No
				, R.RSE_Name
				, R.CITY
				, R.ST
				, R.Resource_Group
				, R.Employment_Date
				, R.Termination_Date
				, R.Blocked
				, R.WE
				, LEFT(CONVERT(VARCHAR(20), R.WE, 1), 5 ) AS WE_Str
				, R.DTE
				, LEFT(CONVERT(VARCHAR(20), R.DTE, 1), 5 ) AS DTE_Str
				, R.Period_Days
				, COALESCE(SUM(T.PROD_Days), 0)		AS PROD_Days
				, CASE	WHEN COALESCE(SUM(T1.Training), 0)   = 1 THEN ' T'
						WHEN COALESCE(SUM(T1.Bereave), 0)	 = 1 THEN ' B'
						WHEN COALESCE(SUM(T1.DOT), 0)		 = 1 THEN ' D'	
						WHEN COALESCE(SUM(T1.Holiday), 0)	 = 1 THEN ' H'
						WHEN COALESCE(SUM(T1.Jury), 0)		 = 1 THEN ' J'	
						WHEN COALESCE(SUM(T1.PTO), 0)		 = 1 THEN ' P'	
						WHEN COALESCE(SUM(T1.Rotation), 0)	 = 1 THEN ' R'
						WHEN COALESCE(SUM(T1.UNSCHEDPTO), 0) = 1 THEN ' U' 
						WHEN COALESCE(SUM(T1.LOA), 0)		 = 1 THEN ' L' END AS TO_Label
				, CASE WHEN COALESCE(SUM(T1.Training), 0) + COALESCE(SUM(T1.Bereave), 0) + COALESCE(SUM(T1.DOT) ,0) + COALESCE(SUM(T1.Holiday), 0) + COALESCE(SUM(T1.Jury), 0) 
							+ COALESCE(SUM(T1.PTO), 0) + COALESCE(SUM(T1.Rotation), 0) + COALESCE(SUM(T1.UNSCHEDPTO), 0) + COALESCE(SUM(T1.LOA), 0) > 0 THEN 1 ELSE 0 END AS Total_TO
				, U.UNIT
		--SELECT *
		FROM #TBL_RES_NO R
			LEFT OUTER JOIN #TBL_RSE T ON T.RSE_No = R.RSE_No
									AND T.WE = R.WE
									AND T.DTE = R.DTE
			LEFT OUTER JOIN #TBL_UNITS U ON U.RSE_No = R.RSE_No
									AND U.WE = R.WE
									AND U.DTE = R.DTE
			LEFT OUTER JOIN #TBL_RSE_TO T1 ON T1.RSE_No = R.RSE_No
									AND T1.WE = R.WE
									AND T1.DTE = R.DTE
									AND R.Period_Days = 1
		--where R.OHS_ID = '101511'
		--	and R.DTE = '2019-08-14 00:00:00.000'
		GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriod(R.WE)
				, CASE WHEN CHARINDEX('.', R.CSC_Owner) > 0 THEN LEFT(R.CSC_Owner, CHARINDEX('.', R.CSC_Owner) - 1) ELSE R.CSC_Owner END
				, R.RSE_No
				, T.WO_CSC	
				, R.RSE_Name
				, R.CITY
				, R.ST
				, R.Resource_Group
				, R.Employment_Date
				, R.Termination_Date
				, R.Blocked
				, R.WE
				, LEFT(CONVERT(VARCHAR(20), R.WE, 1), 5 )
				, R.DTE
				, R.Period_Days
				, U.UNIT
	) X

--select * from #TBL_RSE WHERE OHS_ID in ('101165') and WE = '2019-07-14 00:00:00.000' order by OHS_ID, dte

--select * from #TBL_FINAL WHERE OHS_ID in ('101518') and WE = '2019-07-07 00:00:00.000' order by OHS_ID, dte

SELECT	A.Period			
		, A.CSC_Owner
		, COALESCE(B.WO_CSC, A.CSC_Owner) AS CSC
		, A.RSE_No		
		, A.RSE_Name		
		, A.CITY			
		, A.ST			
		, A.Resource_Group
		, A.Employment_Date
		, A.Termination_Date
		, A.Blocked
		, A.WE			
		, A.WE_Str		
		, A.DTE			
		, A.DTE_Str		
		, A.Period_Days	
		, A.DTE_Days
		, A.UNIT_Days		
		--, A.PROD_Days		
		--, A.Total_TO
		, CASE WHEN ROW_NUMBER() OVER (PARTITION BY A.RSE_No, A.DTE ORDER BY A.UNIT_Days) = 1 THEN A.PROD_Days ELSE 0 END AS PROD_Days
		, CASE WHEN ROW_NUMBER() OVER (PARTITION BY A.RSE_No, A.DTE ORDER BY A.UNIT_Days) = 1 THEN A.Total_TO ELSE 0 END AS Total_TO
FROM #TBL_FINAL A
	LEFT OUTER JOIN
		(
			SELECT 	DISTINCT RSE_No
					, RSE_Name
					, WE
					, STUFF(
							(	SELECT DISTINCT ';' + WO_CSC
								FROM #TBL_FINAL 
								WHERE RSE_No = T.RSE_No
									AND WE = T.WE
									AND WO_CSC IS NOT NULL
								FOR XML PATH('')),1,1,''
							) AS WO_CSC
			FROM #TBL_FINAL T
		) B ON B.RSE_No = A.RSE_No
			AND B.WE = A.WE
--where A.OHS_Name like '%Griffin%'
--where a.OHS_ID = '101511'
--and A.WE = '2019-08-11 00:00:00.000'
ORDER BY A.RSE_Name
		, A.WE
		, A.DTE

/*
--==============================================================================================================================================================
-- EXAM_UNITS
--==============================================================================================================================================================
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_RESGROUP	VARCHAR(20)
SET @PARM_PERIOD = 'Period 2 2019'
SET @PARM_RESGROUP = 'AUDIO'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	OHS_ID				VARCHAR(20)
	, OHS_Name			VARCHAR(50)
	, CITY				VARCHAR(30)
	, ST				VARCHAR(30)
	, Resource_Group	VARCHAR(20)
	, Employment_Date	DATETIME
	, Period			VARCHAR(25)
	, WE				DATETIME
	, DTE				DATETIME
	, Region_Name		VARCHAR(30)
	, CSC_Owner			VARCHAR(65)
	, Period_Days		INT
	, ROT				INT
)

IF OBJECT_ID('tempdb..#TBL_RSE') IS NOT NULL
    DROP TABLE #TBL_RSE

CREATE TABLE #TBL_RSE
(
	WE			DATETIME
	, DTE		DATETIME
	, OHS_ID	VARCHAR(20)
	, WO_CSC	VARCHAR(65)
	, PROD_Days	INT
	, DTE_Days	VARCHAR(10)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period			VARCHAR(25)
	, CSC_Owner		VARCHAR(65)
	, WO_CSC		VARCHAR(65)
	, OHS_ID		VARCHAR(25)
	, OHS_Name		VARCHAR(50)
	, CITY			VARCHAR(30)
	, ST			VARCHAR(30)
	, Resource_Group VARCHAR(20)
	, WE			DATETIME
	, WE_Str		VARCHAR(5)
	, DTE			DATETIME
	, DTE_Str		VARCHAR(5)
	, Period_Days	DEC(10,1)
	, DTE_Days		VARCHAR(10)
	, PROD_Days		DEC(10,1)
)
--============================================================================================================
-- Create CTE with all the dates within the parameter date range
--============================================================================================================
;WITH CTE
AS
(
	SELECT	CONVERT(DATETIME, @PARM_START) AS WE
			, @PARM_START AS DTE

	UNION ALL
	SELECT	DATEADD(DAY , 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, DTE)), DATEADD(DAY, 1, DTE)) AS WE
			, DATEADD(DAY, 1, DTE) AS DTE
    FROM CTE
    WHERE DTE < @PARM_STOP
)

INSERT INTO #TBL_RES_NO
	SELECT	T.OHS_ID
			, T.OHS_Name
			, T.City
			, T.ST
			, T.Resource_Group
			, T.Employment_Date
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(T.WE) AS Period
			, T.WE
			, T.DTE
			, COALESCE(A1.Region_Name, 'Not Assigned') AS Region_Name
			, COALESCE(A1.CSC, 'Not Assigned') AS CSC_Owner
			, CASE WHEN DATEPART(WEEKDAY, T.DTE) IN (1, 7) OR T.Employment_Date > T.DTE THEN 0 ELSE 1 END AS Period_Days
			, COALESCE(ROT.ROT, 0) AS ROT
	FROM
	(
		SELECT	R.OHS_ID
				, R.OHS_Name
				, R.City
				, R.ST
				, R.Resource_Group
				, R.Employment_Date
				, CTE.WE
				, CTE.DTE
		FROM
		(
			SELECT	Name AS OHS_Name
					, No_ AS OHS_ID
					, City
					, County AS ST
					, [Resource Group No_] AS Resource_Group
					, [Employment Date] AS Employment_Date
			FROM dbo.[Examinetics$Resource]
			WHERE Blocked = 0
				AND placeholder = 0
				AND Name NOT LIKE 'Nurse_%'
				AND CHARINDEX(@PARM_RESGROUP, [Resource Group No_]) > 0
				AND [Resource Group No_] <> 'OHS_AUDIO_PT'
		) R
			CROSS JOIN CTE
		--WHERE R.Employment_Date <= CTE.DTE
	) T
		LEFT OUTER JOIN
			(
				SELECT B.OHS_ID
					, A.name AS Region_Name
					, [owner] AS CSC
					, A.date_start
					, A.date_stop
				FROM dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(

							SELECT	RR.target	AS OHS_ID
										, MIN(RM.region_no) AS Region_No
										, MAX(RM.productivity) AS MAX_Productivity
								FROM dbo.Examinetics$region_mgmt RM
									INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
								WHERE RM.date_start <= @PARM_START
									AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
									AND RR.type = 'PERSON'
								GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) A1 ON A1.OHS_ID = T.OHS_ID
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT No_ AS OHS_ID
						, DATEADD(DAY , 1 - DATEPART(WEEKDAY, DATEADD(DAY, 1, [Date])), DATEADD(DAY, 1, [Date])) AS WE
						, 1 AS ROT
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 1
					AND Purpose = 'ROTATION'
			) ROT ON ROT.OHS_ID = T.OHS_ID
				AND ROT.WE = T.WE

-- SELECT * FROM #TBL_RES_NO WHERE OHS_ID = '101500'

INSERT INTO #TBL_RSE
		SELECT	A.WE
				, A.DTE
				, A.OHS_ID
				, A.WO_CSC
				, 1 AS PROD_Days
				, CASE WHEN A.NUT_program = 1 THEN 'NUT' ELSE U.UNIT END AS DTE_Days
		FROM
		(
			SELECT	DATEADD(d, - (DATEPART(dw, RSE.[Date]) -1), Date) AS WE
					, RSE.[Date] AS DTE
					, RSE.No_ AS OHS_ID
					, WOH.[Account Administrator] AS WO_CSC
					, RSE.[Work Order No_] AS WO_No
					, WOH.NUT_program
			FROM dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN
					(
						SELECT DISTINCT OHS_ID
						FROM #TBL_RES_NO
					) R ON R.OHS_ID = RSE.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
				AND RSE.Purpose = 'SHIFT'
				AND RSE.Type = 1
		) A
			LEFT OUTER JOIN
				(
					SELECT	R.[Date] AS DTE
							, R.[Work Order No_] AS WO_No
							, R.No_ AS UNIT
					FROM dbo.[Examinetics$Resource Schedule Entry] R
					WHERE Purpose = 'SHIFT'
						AND Type = 2
				) U ON U.WO_No = A.WO_No
					AND U.DTE = A.DTE

INSERT INTO #TBL_FINAL
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(R.WE) AS Period
			, CASE WHEN CHARINDEX('.', R.CSC_Owner) > 0 THEN LEFT(R.CSC_Owner, CHARINDEX('.', R.CSC_Owner) - 1) ELSE R.CSC_Owner END CSC_Owner
			, CASE WHEN CHARINDEX('.', T.WO_CSC) > 0 THEN LEFT(T.WO_CSC, CHARINDEX('.', T.WO_CSC) - 1) ELSE T.WO_CSC END WO_CSC
			, R.OHS_ID
			, R.OHS_Name
			, R.CITY
			, R.ST
			, R.Resource_Group
			, R.WE
			, LEFT(CONVERT(VARCHAR(20), R.WE, 1), 5 ) AS WE_Str
			, R.DTE
			, LEFT(CONVERT(VARCHAR(20), R.DTE, 1), 5 ) AS DTE_Str
			, R.Period_Days
			, T.DTE_Days
			, T.PROD_Days
	FROM #TBL_RES_NO R
		LEFT OUTER JOIN #TBL_RSE T ON T.OHS_ID = R.OHS_ID
								AND T.WE = R.WE
								AND T.DTE = R.DTE

SELECT	A.Period			
		, A.CSC_Owner
		, COALESCE(B.WO_CSC, A.CSC_Owner) AS CSC
		, A.OHS_ID		
		, A.OHS_Name		
		, A.CITY			
		, A.ST			
		, A.Resource_Group
		, A.WE			
		, A.WE_Str		
		, A.DTE			
		, A.DTE_Str		
		, A.Period_Days	
		, A.DTE_Days		
		, A.PROD_Days		
FROM #TBL_FINAL A
	LEFT OUTER JOIN
		(
			SELECT 	DISTINCT OHS_ID
					, OHS_Name
					, WE
					, STUFF(
							(	SELECT DISTINCT ';' + WO_CSC
								FROM #TBL_FINAL 
								WHERE OHS_ID = T.OHS_ID
									AND WE = T.WE
									AND WO_CSC IS NOT NULL
								FOR XML PATH('')),1,1,''
							) AS WO_CSC
			FROM #TBL_FINAL T
		) B ON B.OHS_ID = A.OHS_ID
			AND B.WE = A.WE
ORDER BY A.OHS_Name
		, A.WE
		, A.DTE
*/