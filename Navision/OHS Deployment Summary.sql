
DECLARE @PARM_PERIOD	VARCHAR(31)
SET @PARM_PERIOD = 'Period 2 2019'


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
	, PROD_Days	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WE			DATETIME
	, DTE		DATETIME
	, OHS_ID	VARCHAR(20)
	, Purpose	VARCHAR(30)
	, TO_Days	INT
)

IF OBJECT_ID('tempdb..#TBL_RSE_TO') IS NOT NULL
    DROP TABLE #TBL_RSE_TO

CREATE TABLE #TBL_RSE_TO
(
	WE				DATETIME
	, DTE				DATETIME
	, OHS_ID		VARCHAR(20)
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
	, OHS_ID		VARCHAR(25)
	, OHS_Name		VARCHAR(50)
	, CITY			VARCHAR(30)
	, ST			VARCHAR(30)
	, Resource_Group VARCHAR(20)
	, Employment_Date	DATETIME
	, WE			DATETIME
	, WE_Str		VARCHAR(5)
	, DTE			DATETIME
	, DTE_Str		VARCHAR(5)
	, Period_Days	DEC(10,1)
	, DTE_Days		VARCHAR(10)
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
				--AND CHARINDEX(@PARM_RESGROUP, [Resource Group No_]) > 0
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

-- SELECT * FROM #TBL_RES_NO WHERE OHS_ID = '101423'

INSERT INTO #TBL_RSE
	SELECT	WE
			, DTE
			, OHS_ID
			, WO_CSC
			, SUM(PROD_Days) AS PROD_Days
	FROM
	(
		SELECT	WE
				, DTE
				, OHS_ID
				, WO_CSC
				, WO_No
				, COALESCE(SUM(Screening_Hrs), 0) AS Screening_Hrs
				, HalfDay_Contract
				, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
					CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= HalfDay_Contract THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS PROD_Days 
		FROM
		(
			SELECT	DATEADD(d, - (DATEPART(dw, RSE.[Date]) -1), Date) AS WE
					, RSE.[Date] AS DTE
					, RSE.No_ AS OHS_ID
					, WOH.[Account Administrator] AS WO_CSC
					, RSE.[Work Order No_] AS WO_No
					, MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]) AS Screening_Hrs
					, MIS_Reports.dbo.uf_NAV_Contract_DayHours(0.5, WOH.[Customer No_], WOH.[Service Start Date], 1) AS HalfDay_Contract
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
		) A
		GROUP BY WE
				, DTE
				, OHS_ID
				, WO_CSC
				, WO_No
				, HalfDay_Contract
	) B
	GROUP BY WE
			, DTE
			, OHS_ID
			, WO_CSC

SELECT * FROM #TBL_RSE WHERE OHS_ID = '101423'

INSERT INTO #TBL_TEMP
	-- All Time Off
	SELECT	DATEADD(DAY, - (DATEPART(WEEKDAY, RSE.[Date]) -1), RSE.[Date]) AS WE
			, RSE.Date AS DTE
			, T.OHS_ID
			, RSE.Purpose
			, 1 AS TO_Days
	FROM #TBL_RES_NO T
		INNER JOIN dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.No_ = T.OHS_ID COLLATE SQL_Latin1_General_CP1_CI_AS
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
			, T.OHS_ID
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
			, OHS_ID
			, 'ROTATION' AS Purpose
			, 1 AS TO_Days
	FROM #TBL_RES_NO
	WHERE ROT = 1

--SELECT * FROM #TBL_TEMP WHERE OHS_ID = '101423'

INSERT INTO #TBL_RSE_TO
	SELECT	WE
			, DTE
			, OHS_ID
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
			, OHS_ID

-- SELECT * FROM #TBL_RSE_TO WHERE OHS_ID = '101423'

INSERT INTO #TBL_FINAL
	SELECT	Period			
			, CSC_Owner
			, WO_CSC
			, OHS_ID		
			, OHS_Name		
			, CITY
			, ST
			, Resource_Group
			, Employment_Date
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
			, PROD_Days		
			, Total_TO		
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(R.WE) AS Period
				, CASE WHEN CHARINDEX('.', R.CSC_Owner) > 0 THEN LEFT(R.CSC_Owner, CHARINDEX('.', R.CSC_Owner) - 1) ELSE R.CSC_Owner END CSC_Owner
				, CASE WHEN CHARINDEX('.', T.WO_CSC) > 0 THEN LEFT(T.WO_CSC, CHARINDEX('.', T.WO_CSC) - 1) ELSE T.WO_CSC END WO_CSC
				, R.OHS_ID
				, R.OHS_Name
				, R.CITY
				, R.ST
				, R.Resource_Group
				, R.Employment_Date
				, R.WE
				, LEFT(CONVERT(VARCHAR(20), R.WE, 1), 5 ) AS WE_Str
				, R.DTE
				, LEFT(CONVERT(VARCHAR(20), R.DTE, 1), 5 ) AS DTE_Str
				, R.Period_Days
				, COALESCE(SUM(T.PROD_Days), 0)		AS PROD_Days
				, CASE	WHEN COALESCE(SUM(T1.Training), 0)   = 1 THEN ' T'
						WHEN COALESCE(SUM(T1.Bereave) ,0)	 = 1 THEN ' B'
						WHEN COALESCE(SUM(T1.DOT) ,0)		 = 1 THEN ' D'	
						WHEN COALESCE(SUM(T1.Holiday) ,0)	 = 1 THEN ' H'
						WHEN COALESCE(SUM(T1.Jury) ,0)		 = 1 THEN ' J'	
						WHEN COALESCE(SUM(T1.PTO) ,0)		 = 1 THEN ' P'	
						WHEN COALESCE(SUM(T1.Rotation) ,0)	 = 1 THEN ' R'
						WHEN COALESCE(SUM(T1.UNSCHEDPTO) ,0) = 1 THEN ' U' 
						WHEN COALESCE(SUM(T1.LOA) ,0)		 = 1 THEN ' L' END AS TO_Label
				, CASE WHEN COALESCE(SUM(T1.Training) ,0) + COALESCE(SUM(T1.Bereave) ,0) + COALESCE(SUM(T1.DOT) ,0) + COALESCE(SUM(T1.Holiday) ,0) + COALESCE(SUM(T1.Jury) ,0) 
							+ COALESCE(SUM(T1.PTO) ,0) + COALESCE(SUM(T1.Rotation) ,0) + COALESCE(SUM(T1.UNSCHEDPTO) ,0) + COALESCE(SUM(T1.LOA) ,0) > 0 THEN 1 ELSE 0 END AS Total_TO
		FROM #TBL_RES_NO R
			LEFT OUTER JOIN #TBL_RSE T ON T.OHS_ID = R.OHS_ID
									AND T.WE = R.WE
									AND T.DTE = R.DTE
			LEFT OUTER JOIN #TBL_RSE_TO T1 ON T1.OHS_ID = R.OHS_ID
									AND T1.WE = R.WE
									AND T1.DTE = R.DTE
									AND R.Period_Days = 1
		WHERE R.OHS_ID = '101423' AND R.WE = '2019-01-27 00:00:00.000'
		GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriod(R.WE)
				, CASE WHEN CHARINDEX('.', R.CSC_Owner) > 0 THEN LEFT(R.CSC_Owner, CHARINDEX('.', R.CSC_Owner) - 1) ELSE R.CSC_Owner END
				, R.OHS_ID
				, T.WO_CSC	
				, R.OHS_Name
				, R.CITY
				, R.ST
				, R.Resource_Group
				, R.Employment_Date
				, R.WE
				, LEFT(CONVERT(VARCHAR(20), R.WE, 1), 5 )
				, R.DTE
				, R.Period_Days
		ORDER BY R.DTE
	) X

SELECT * FROM #TBL_FINAL WHERE OHS_ID = '101423' AND WE = '2019-01-27 00:00:00.000' ORDER BY DTE

SELECT	A.Period			
		, A.CSC_Owner
		, COALESCE(B.WO_CSC, A.CSC_Owner) AS CSC
		, A.OHS_ID		
		, A.OHS_Name		
		, A.CITY			
		, A.ST			
		, A.Resource_Group
		, A.Employment_Date
		, A.WE			
		, A.WE_Str		
		, A.DTE			
		, A.DTE_Str		
		, A.Period_Days	
		, A.DTE_Days		
		, A.PROD_Days		
		, A.Total_TO		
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
WHERE A.OHS_ID = '101423'
ORDER BY A.OHS_Name
		, A.WE
		, A.DTE