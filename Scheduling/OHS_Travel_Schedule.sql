--select * from dbo.Examinetics$Resource where Name like '%castro%'

DECLARE @VAR_OHS_ID VARCHAR(20)
DECLARE @VAR_WEEKOF	DATETIME
SET @VAR_OHS_ID = '100871'
SET @VAR_WEEKOF = '2026-04-26 00:00:00.000'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '5/1/2026'
SET @PARM_STOP	= '5/31/2026'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Techs'))
DROP TABLE #TBL_Techs;

CREATE TABLE #TBL_Techs
(
	Supervisor_No		VARCHAR(20)
	, Supervisor		VARCHAR(50)
	, RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, RSE_NAME			VARCHAR(50)
	, City				VARCHAR(30)	
	, ST				VARCHAR(30)
	, Resource_Group_Sort	INT
	, Resource_Group	VARCHAR(20)
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, WeekOf			DATETIME
	, DTE				DATETIME
	, CSC				VARCHAR(65)
	, CSC_Label			VARCHAR(200)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TRAVEL'))
DROP TABLE #TBL_TRAVEL;

CREATE TABLE #TBL_TRAVEL
(
	RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, WO_No			VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Service_City	VARCHAR(100)
	, Service_State	VARCHAR(10)
	, WeekOf		DATETIME
	, DTE			DATETIME
	, Purpose		VARCHAR(20)
	, Start_Travel	VARCHAR(20)
	, Stop_Travel	VARCHAR(20)
	, Duration_Hrs	DEC(10,2)
	, RptTimes		VARCHAR(50)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FirstShift'))
DROP TABLE #TBL_FirstShift;

CREATE TABLE #TBL_FirstShift
(
	WO_No			VARCHAR(20)
	, RSE_No			VARCHAR(20) COLLATE Latin1_General_100_CI_AS
	, Company_Name	VARCHAR(50)
	, Service_City	VARCHAR(100)
	, Service_State	VARCHAR(10)
	, WeekOf		DATETIME
	, DTE			DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Supervisor_No		VARCHAR(20)
	, Supervisor		VARCHAR(50)
	, RSE_No			VARCHAR(20)
	, RSE_NAME			VARCHAR(50)
	, Resource_Group_Sort	INT
	, Resource_Group	VARCHAR(20)
	, Tech_Rank			INT
	, City				VARCHAR(30)
	, ST				VARCHAR(30)
	, Employment_Date	DATETIME
	, Termination_Date	DATETIME
	, Blocked			INT
	, WeekOf			DATETIME
	, DTE				DATETIME
	, DTE_ROW_No		INT
	, WO_No				VARCHAR(20)
	, WO_ROWNo			INT
	, Company_Name		VARCHAR(50)
	, Facility_Count	INT
	, Service_City		VARCHAR(100)
	, Service_State		VARCHAR(10)
	, Purpose			VARCHAR(20)
	, Purpose_Label		VARCHAR(10)
	, Duration_Hrs		DEC(10,2)
	, Plan_ProductionDays DEC(10,1)
	, RSE_Prod_Days		DEC(10,1)
	, WOL_Prod_Days		DEC(10,2)
	, TimeOff_Days		DEC(10,1)
	, Total_Days		DEC(10,1)
	, DisplayLabel		VARCHAR(20)
	, DurationLabel		VARCHAR(20)
	, Unit_No			VARCHAR(20)
	, CSC				VARCHAR(65)
	, CSC_Label			VARCHAR(5)
	, TEST_Category		VARCHAR(800)
)

INSERT INTO #TBL_Techs
	SELECT	X.Supervisor_No		
			, X.Supervisor		
			, X.RSE_No			
			, X.RSE_NAME
			, X.City
			, X.ST
			, X.Resource_Group_Sort
			, X.Resource_Group	
			, X.Employment_Date	
			, X.Termination_Date	
			, X.WeekOf			
			, X.DTE
			, S.CSC
			, CASE WHEN S.CSC IS NOT NULL THEN LEFT(S.CSC, CHARINDEX('.', S.CSC) - 1) + ' ' + SUBSTRING(S.CSC, CHARINDEX('.', S.CSC) + 1, 1) END AS CSC_Label
	FROM
	(
		SELECT	COALESCE(NULLIF(E.[Supervisor ID], ''), '101109')				AS Supervisor_No
				, COALESCE(NULLIF(SUP.[Last Name] + ', ' + SUP.[First Name], ''), 'Gardner, Merle') AS Supervisor
				, R.No_															AS RSE_No
				, E.[Last Name]
					+ CASE WHEN E.[First Name] = '' THEN '' ELSE ', ' + E.[First Name] END
					+ CASE WHEN E.Blocked      = 1  THEN ' (Term)' ELSE '' END	AS RSE_NAME
				, NULLIF(E.City, '')	AS City
				, NULLIF(E.County, '')	AS ST
				, 1 AS Resource_Group_Sort
				, 'OHS Staff' AS Resource_Group
				, COALESCE(NULLIF(E.[Employment Date], '17530101'), '19000101') AS Employment_Date
				, NULLIF(E.[Termination Date], '17530101')                      AS Termination_Date
				, D.WeekOf
				, D.FullDate AS DTE
		FROM EXM_NAVISION.dbo.Examinetics$Resource R
			INNER JOIN dbo.Examinetics$Employee E ON E.No_ = R.No_
			LEFT  JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
			CROSS JOIN MIS_Reports.dbo.Tableau_DimDate D
		WHERE D.FullDate BETWEEN @PARM_START AND @PARM_STOP
			AND R.placeholder = 0
			AND R.[Resource Group No_] NOT IN ('IH TECH–3RD PARTY', 'SAFETY', 'OHS_IH', 'OHS_EXTRA', 'MMP_STAFF')
--			and r.no_ = '102302'
	) X
			INNER JOIN
				(
					SELECT	DISTINCT RSE.No_ AS OHS_ID
							, NULLIF(WOH.[Account Administrator], 'LASHAUNDA.JACKSON') AS CSC
							, DATEADD(DAY, 1 - DATEPART(WEEKDAY, [Date]), [Date]) AS WeekOf
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
					WHERE RSE.[Date] BETWEEN @PARM_START AND @PARM_STOP
					  AND RSE.[Type] = 1
				) S ON S.OHS_ID = X.RSE_No
					AND S.WeekOf = X.WeekOf

--		SELECT * FROM #TBL_Techs where rse_no = '102394' order by dte

INSERT INTO #TBL_TRAVEL	
	SELECT	DISTINCT T.RSE_No
			, NULLIF(RSE.[Work Order No_], 'NON-WO TIME') AS WO_No
			, CASE WHEN WOH.No_ = 'NON-WO TIME' THEN NULL ELSE C.[Company Name] END AS Company_Name
			, CASE WHEN WOH.No_ = 'NON-WO TIME' THEN NULL ELSE WOH.[Service City] END	AS Service_City
			, CASE WHEN WOH.No_ = 'NON-WO TIME' THEN NULL ELSE WOH.[Service State] END	AS Service_State
			, T.WeekOf
			, T.DTE
			, RSE.Purpose
			, MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.[start_Actual]) AS Start_Travel
			, MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.[stop_Actual] ) AS Stop_Travel
			, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[start_Actual], RSE.[stop_Actual]), 0) AS Duration_Hrs
			, CONVERT(VARCHAR(5), MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.[start_Actual])) + '-' + CONVERT(VARCHAR(5), MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.[stop_Actual] )) AS RptTimes
	FROM #TBL_Techs T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.No_ = T.RSE_No
																	AND RSE.Date = T.DTE
																	AND RSE.No_ <> ''
																	AND RSE.Type = 1
																	AND RSE.Purpose = 'TRAVEL'
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			ON WOH.No_ = RSE.[Work Order No_]

	--SELECT * FROM #TBL_TRAVEL WHERE RSE_No = @VAR_OHS_ID AND WeekOf = @VAR_WEEKOF

INSERT INTO #TBL_FirstShift
	SELECT  RK.WO_No
			, RK.RSE_No
			, C.[Company Name]      AS Company_Name
			, WOH.[Service City]    AS Service_City
			, WOH.[Service State]   AS Service_State
			, RK.WeekOf
			, RK.Date
	FROM
	(
		SELECT  RSE.[Work Order No_] AS WO_No
				, RSE.No_	AS RSE_No
				, T.WeekOf
				, RSE.[Date]
				, ROW_NUMBER() OVER (PARTITION BY RSE.No_, T.WeekOf ORDER BY RSE.[Date]) AS ROW_No
		FROM #TBL_Techs T
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.No_ = T.RSE_No
																		   AND DATEADD(DAY, 1 - DATEPART(WEEKDAY, RSE.[Date]), RSE.[Date]) = T.WeekOf
																		   AND RSE.Type = 1
																		   AND RSE.Purpose = 'SHIFT'
																		   AND RSE.No_ <> ''
																		   AND RSE.[Date] <> '17530101'
	) RK
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			ON WOH.No_ = RK.WO_No
	WHERE RK.ROW_No = 1

	--SELECT * FROM #TBL_FirstShift  WHERE RSE_No = @VAR_OHS_ID AND WeekOf = @VAR_WEEKOF

	SELECT	DISTINCT T.Supervisor_No
			, T.Supervisor
			, T.RSE_No
			, T.RSE_NAME
			, T.City
			, T.ST
			, T.Resource_Group_Sort
			, T.Resource_Group
			, T.Employment_Date
			, T.Termination_Date
			, STUFF((	SELECT DISTINCT CHAR(10) + CSC_Label
						FROM #TBL_Techs
						WHERE RSE_No = T.RSE_No
							AND WeekOf = T.WeekOf
							AND CSC <> ''
						FOR XML PATH('')),1,1,'') AS CSC_Label
			, T.WeekOf
			, T.DTE
			, LEFT(DATENAME(WEEKDAY, T.DTE), 1) + CHAR(10) + CONVERT(VARCHAR(5), T.DTE, 101) AS Date_Label
			, TR.RptTimes
			, COALESCE(TR.WO_No, S.WO_No)				AS WO_No
			, COALESCE(TR.Company_Name, S.Company_Name) AS Company_Name
			, COALESCE(TR.Service_City, S.Service_City) AS Service_City
			, CASE WHEN TR.Purpose IS NOT NULL THEN COALESCE(TR.Service_State, S.Service_State) ELSE S1.Service_State END AS Service_State
			, TR.Purpose
			, CASE WHEN TR.Purpose IS NOT NULL THEN 'T' END AS Purpose_Label
			, TR.Duration_Hrs
			, CASE WHEN CASE WHEN TR.Purpose IS NOT NULL THEN COALESCE(TR.Service_State, S.Service_State) ELSE S1.Service_State END <> T.ST THEN '#FF0000' END AS BackGroundColor
	FROM #TBL_Techs T
		LEFT OUTER JOIN #TBL_TRAVEL TR 
			LEFT OUTER JOIN #TBL_FirstShift S ON S.RSE_No = TR.RSE_No
										AND S.WeekOf = TR.WeekOf
			ON TR.RSE_No = T.RSE_No
				AND TR.DTE = T.DTE
		LEFT OUTER JOIN #TBL_FirstShift S1 ON S1.RSE_No = T.RSE_No
										AND S1.WeekOf = T.WeekOf
		LEFT OUTER JOIN
			(
				SELECT	T.RSE_No
						, T.DTE
				FROM #TBL_Techs T
					INNER JOIN #TBL_TRAVEL TR1 ON TR1.RSE_No = T.RSE_No
												AND TR1.DTE = T.DTE
				GROUP BY T.RSE_No
						, T.DTE
				HAVING COUNT(DISTINCT TR1.RptTimes) > 1
			) R ON R.RSE_No = T.RSE_No
				AND R.DTE = T.DTE
	--WHERE T.RSE_No = @VAR_OHS_ID AND T.WeekOf = @VAR_WEEKOF
	ORDER BY RSE_NAME, T.WeekOf

