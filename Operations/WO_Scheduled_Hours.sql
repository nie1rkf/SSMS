
DECLARE @PARM_WE			VARCHAR(25)
DECLARE @PARM_OHS			VARCHAR(25)
DECLARE @PARM_CSC			VARCHAR(65)
DECLARE @PARM_COMPLIANCE	INT
DECLARE @PARM_SUPERVISOR	VARCHAR(25)

SET @PARM_WE			= '06/28/2026'
SET @PARM_CSC			= 'LISA.SCHERMAN'
SET @PARM_COMPLIANCE	= 0
--SET @PARM_SUPERVISOR	= '100126'
--SET @PARM_OHS	= '101072'


IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	CSC					VARCHAR(65)
	, Supervisor		VARCHAR(65)
	, OHS_ID			VARCHAR(20)
	, OHS_NAME			VARCHAR(30)
	, WO_No				VARCHAR(20)
	, WE				DATETIME
	, WORKED_Hrs_Date	DATETIME
	, NAV_Sched_Date	DATETIME
	, Purpose			VARCHAR(20)
	, start_Plan		DATETIME
	, stop_Plan			DATETIME
	, Duration_Plan		DEC(10,2)
	, Overnight			INT
	, Unit_No			VARCHAR(20)
	, Multiple_OHS_In_Unit VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	CSC					VARCHAR(65)
	, Supervisor		VARCHAR(65)
	, OHS_ID			VARCHAR(20)
	, OHS_NAME			VARCHAR(30)
	, WE				DATETIME
	, WORKED_Hrs_Date	DATETIME
	, WO_No				VARCHAR(100)
	, Duration_Plan		DEC(10,2)
	, RunningTotal		DEC(10,2)
	, PLAN_TIMEOFF		DEC(10,2)
	, PLAN_TIMEOFF_FLAG	INT
	, Unit_No			VARCHAR(20)
	, Multiple_OHS_In_Unit VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	CSC
			, Supervisor
			, OHS_ID		
			, OHS_NAME		
			, WO_No
			, WE
			, CASE	WHEN (Overnight = -1 AND Duration_Plan >= LEAD(Duration_Plan) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan) AND WO_No = LEAD(WO_No) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan)) THEN NAV_Sched_Date
					WHEN (Overnight = -1 AND Duration_Plan < LEAD(Duration_Plan) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan) AND WO_No = LEAD(WO_No) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan)) THEN DATEADD(DAY, 1, NAV_Sched_Date) 
					WHEN (LAG(Overnight) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan) = -1 AND Duration_Plan >= LAG(Duration_Plan) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan) AND WO_No = LAG(WO_No) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan)) THEN NAV_Sched_Date
					WHEN (LAG(Overnight) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan) = -1 AND Duration_Plan < LAG(Duration_Plan) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan) AND WO_No = LAG(WO_No) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan) AND Purpose = LAG(Purpose) OVER (PARTITION BY OHS_ID ORDER BY Stop_Plan)) THEN DATEADD(DAY, -1, NAV_Sched_Date) 
					ELSE NAV_Sched_Date END  AS WORKED_Hrs_Date
			, NAV_Sched_Date
			, Purpose		
			, Start_Plan
			, Stop_Plan		
			, Duration_Plan	
			, Overnight
			, Unit_No
			, Multiple_OHS_In_Unit
	FROM
	(
		SELECT	WOH.[Account Administrator] AS CSC
				, SUP.[Last Name] + ', ' + SUP.[First Name] AS Supervisor
				, RSE.Res_no AS OHS_ID
				, R.Name	AS OHS_NAME
				, RSE.WO_no AS WO_No
				, D.WeekOf	AS WE
				, RSE.Date	AS NAV_Sched_Date
				, RSE.Purpose
				, COALESCE(RSE.Date + RSE.start_plan, RSE.Date) AS Start_Plan
				, RSE.start_plan AS Start_Plan_Time
				, CASE	WHEN RSE.start_plan IS NULL THEN DATEADD(DAY, 1, RSE.Date)
						WHEN NULLIF(RSE.Date + RSE.start_plan, '1/1/1753') IS NOT NULL AND (RSE.Date + RSE.start_plan > RSE.Date + RSE.stop_plan) 
						THEN DATEADD(DAY, 1, RSE.Date) + RSE.stop_plan 
						ELSE RSE.Date + RSE.stop_plan END AS Stop_Plan
				, RSE.stop_plan as Stop_Plan_Time
				, COALESCE(RSE.duration_plan, 24) AS Duration_Plan
				, RSE.Overnight
				, LAG(CASE	WHEN RSE.start_plan IS NULL THEN DATEADD(DAY, 1, RSE.Date)
							WHEN NULLIF(RSE.Date + RSE.start_plan, '1/1/1753') IS NOT NULL AND (RSE.Date + RSE.start_plan > RSE.Date + RSE.stop_plan)
							THEN DATEADD(DAY, 1, RSE.Date) + stop_Plan 
							ELSE RSE.Date + RSE.stop_Plan END) 
								OVER (PARTITION BY RSE.Res_no ORDER BY CASE WHEN RSE.start_plan IS NULL THEN DATEADD(DAY, 1, RSE.Date)
																			WHEN NULLIF(RSE.Date + RSE.start_plan, '1/1/1753') IS NOT NULL AND (RSE.Date + RSE.start_plan > RSE.Date + RSE.stop_plan)
																			THEN DATEADD(DAY, 1, RSE.Date) + RSE.stop_Plan 
																			ELSE RSE.Date + RSE.stop_Plan END) AS Previous_Stop_DATETIME
				, U.Unit_No
				, CASE WHEN COALESCE(U.OHS_CT, 0) > COALESCE(U.Unit_CT, 0) THEN '#00ffff' END AS Multiple_OHS_In_Unit
		FROM dbo.uv_SQL_RSE RSE
			INNER JOIN dbo.Examinetics$Resource R 
					INNER JOIN dbo.Examinetics$Employee E 
							INNER JOIN dbo.Examinetics$Employee SUP ON SUP.No_ = E.[Supervisor ID]
						ON E.No_ = R.No_
				ON R.No_ = RSE.Res_no
			INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.WO_no
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RSE.WO_no
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = RSE.Date
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT A.[Work Order No_] AS WO_No
							, A.Date AS DTE
							, A.Description AS Unit_No
							, B.OHS_CT
							, C.Unit_CT
					FROM dbo.[Examinetics$Resource Schedule Entry] A
						INNER JOIN
							(
								SELECT [Work Order No_] AS WO_No
										, COUNT(DISTINCT No_) AS OHS_CT
								FROM dbo.[Examinetics$Resource Schedule Entry] 
								WHERE Type = 1
									AND No_ <> ''
									AND Purpose = 'SHIFT'
								GROUP BY [Work Order No_]
							) B ON B.WO_No = A.[Work Order No_]
						INNER JOIN
							(
								SELECT [Work Order No_] AS WO_No
										, COUNT(DISTINCT No_) AS Unit_CT
								FROM dbo.[Examinetics$Resource Schedule Entry] 
								WHERE Type = 2
									AND No_ <> ''
									AND Purpose = 'SHIFT'
								GROUP BY [Work Order No_]
							) C ON C.WO_No = A.[Work Order No_]
					WHERE Type = 2
						AND No_ <> ''
						AND Purpose = 'SHIFT'
				) U ON U.WO_No = RSE.WO_no
					AND U.DTE = RSE.Date
		WHERE D.WeekOf IN (@PARM_WE)
			AND RSE.Type = 1
			AND RSE.PURPOSE NOT IN ('HOLIDAY', 'PTO', 'UNSCHED_PTO', 'PROD_OFF_PTO', 'BEREAVEMENT', 'JURY', 'LOA', 'TRAINING', 'ROTATION', 'MAINTENANCE', 'UTO', 'TRAVEL', 'ADMIN')
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND CHARINDEX('OHS', R.[Resource Group No_]) > 0
			AND (WOH.[Account Administrator] IN (@PARM_CSC) OR 'ALL' IN (@PARM_CSC))
			--AND SUP.No_ IN (@PARM_SUPERVISOR)
			--and rse.Res_no = '102511'
	) X

--	SELECT * FROM #TBL_TEMP where ohs_id = '100156'

-- Insert records for any missing days during the week
INSERT INTO #TBL_TEMP
	SELECT	CTE.CSC
			, CTE.Supervisor
			, CTE.OHS_ID				
			, CTE.OHS_NAME
			, '' AS WO_No
			, DATEADD(DAY, - DATEPART(WEEKDAY, CTE.DTE) + 1, CTE.DTE) AS WE
			, CTE.DTE AS WORKED_Hrs_Date		
			, CTE.DTE AS NAV_Sched_Date		
			, 'SCHED_OFF' AS Purpose				
			, CTE.DTE AS start_Plan			
			, DATEADD(DAY, 1, CTE.DTE) AS stop_Plan			
			, 0 AS Duration_Plan
			, 0 AS Overnight
			, NULL AS Unit_No
			, NULL AS Multiple_OHS_In_Unit
	FROM 
	(
		SELECT	DISTINCT T.CSC
			, T.Supervisor
			, T.OHS_ID
			, T.OHS_NAME
			, D.FullDate AS DTE
		FROM #TBL_TEMP T
			CROSS JOIN MIS_Reports.dbo.Tableau_DimDate D 
		WHERE D.WeekOf IN (@PARM_WE)
	) CTE
		LEFT OUTER JOIN #TBL_TEMP T ON T.CSC = CTE.CSC
									AND T.OHS_ID = CTE.OHS_ID
									AND T.WORKED_Hrs_Date = CTE.DTE
	WHERE T.OHS_ID IS NULL

 --SELECT * FROM #TBL_TEMP where WO_No = '351722'

INSERT INTO #TBL_FINAL
	SELECT	CSC
			, Supervisor
			, OHS_ID		
			, OHS_NAME
			, WE		
			, WORKED_Hrs_Date
			, WO_No
			, SUM(Duration_Plan) AS Duration_Plan
			, 0 AS RunningTotal
			, PLAN_TIMEOFF
			, PLAN_TIMEOFF_FLAG
			, Unit_No
			, Multiple_OHS_In_Unit
	FROM
	(
		SELECT	CSC	
				, Supervisor
				, OHS_ID		
				, OHS_NAME		
				, WO_No
				, WE			
				, WORKED_Hrs_Date
				, NAV_Sched_Date
				, Purpose
				, PREVIOUS_stop_Plan
				, start_Plan	
				, stop_Plan		
				, Duration_Plan
				, CONVERT(DEC(10,2), 
						CASE	WHEN Purpose = 'SCHED_OFF' OR LAG(Purpose) OVER (PARTITION BY OHS_ID ORDER BY stop_Plan) = 'SCHED_OFF' THEN 24
								ELSE COALESCE(ROUND((DATEDIFF(MINUTE, PREVIOUS_stop_Plan, start_Plan) * 1.0)/ 60, 2), 24)
								END) AS PLAN_TIMEOFF
				, CASE WHEN CONVERT(DEC(10,2), 
					CASE	WHEN Purpose = 'SCHED_OFF' OR LAG(Purpose) OVER (PARTITION BY OHS_ID ORDER BY stop_Plan) = 'SCHED_OFF' THEN 24
							ELSE COALESCE(ROUND((DATEDIFF(MINUTE, PREVIOUS_stop_Plan, start_Plan) * 1.0)/ 60, 2), 24)
							END) BETWEEN 0.01 AND 9.99 THEN 1 ELSE 0 END AS PLAN_TIMEOFF_FLAG
				, Overnight		
				, Unit_No
				, Multiple_OHS_In_Unit
		FROM
		(
			SELECT	CSC	
					, Supervisor
					, OHS_ID		
					, OHS_NAME		
					, WO_No
					, WE			
					, WORKED_Hrs_Date
					, NAV_Sched_Date
					, Purpose
					, LAG(stop_Plan) OVER (PARTITION BY OHS_ID ORDER BY stop_Plan) AS PREVIOUS_stop_Plan
					, start_Plan	
					, stop_Plan		
					, Duration_Plan
					, Overnight
					, Unit_No
					, Multiple_OHS_In_Unit
			FROM
			(
				SELECT	TT.CSC
						, TT.Supervisor
						, TT.OHS_ID		
						, TT.OHS_NAME		
						, STUFF((SELECT DISTINCT CASE WHEN WO_No = '' THEN '' ELSE CHAR(10) + WO_No END
								FROM #TBL_TEMP 
								WHERE OHS_ID = TT.OHS_ID
									AND NAV_Sched_Date = TT.NAV_Sched_Date 
								FOR XML PATH('')),1,1,'') AS WO_No
						, TT.WE			
						, TT.WORKED_Hrs_Date
						, TT.NAV_Sched_Date
						, MIN(TT.Purpose) AS Purpose
						, MIN(TT.start_Plan) AS Start_Plan	
						, MAX(TT.stop_Plan) AS Stop_Plan
						, SUM(TT.Duration_Plan) AS Duration_Plan
						, SUM(TT.Overnight) AS Overnight
						, MAX(TT.Unit_No) AS Unit_No
						, MAX(TT.Multiple_OHS_In_Unit) AS Multiple_OHS_In_Unit
				FROM #TBL_TEMP TT
				GROUP BY TT.CSC
						, TT.Supervisor
						, TT.OHS_ID		
						, TT.OHS_NAME		
						, TT.WE			
						, TT.WORKED_Hrs_Date
						, TT.NAV_Sched_Date
			) R
		) T
	) X
	GROUP BY CSC
			, Supervisor
			, OHS_ID		
			, OHS_NAME
			, WE
			, WORKED_Hrs_Date
			, WO_No
			, Unit_No
			, Multiple_OHS_In_Unit
 			, PLAN_TIMEOFF
			, PLAN_TIMEOFF_FLAG


UPDATE T
SET T.RunningTotal = A.RunningTotal
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	OHS_ID
					, WORKED_Hrs_Date
					, SUM(Duration_Plan) OVER (PARTITION BY OHS_NAME
												ORDER BY OHS_NAME, WORKED_Hrs_Date
												ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) AS RunningTotal
			FROM #TBL_FINAL				
		) A ON A.OHS_ID = T.OHS_ID
			AND A.WORKED_Hrs_Date = T.WORKED_Hrs_Date

SELECT	DISTINCT T.CSC
		, T.Supervisor
		, T.OHS_ID			
		, T.OHS_NAME
		, T.WE			
		, CONVERT(VARCHAR(2), MONTH(T.WORKED_Hrs_Date)) + '/' + CONVERT(VARCHAR(2), DAY(T.WORKED_Hrs_Date)) AS DISPLAY_DTE
		, T.WORKED_Hrs_Date	
		, T.WO_No				
		, T.Duration_Plan		
		, T.RunningTotal
		, T.PLAN_TIMEOFF
		, T.PLAN_TIMEOFF_FLAG	
		, Unit_No
		, Multiple_OHS_In_Unit
		, CASE WHEN T.Duration_Plan BETWEEN 12 AND 14 THEN '#fffacd'
				WHEN T.Duration_Plan > 14 THEN 'Red' ELSE 'White' END AS Duration_Plan_Color
		, CASE WHEN T.RunningTotal BETWEEN 60 AND 70 THEN '#fffacd'
				WHEN T.RunningTotal > 70 THEN 'Red' ELSE 'White' END AS RunningTotal_Color
FROM #TBL_FINAL T
WHERE (@PARM_COMPLIANCE = 0
		OR (T.OHS_ID IN (	SELECT DISTINCT OHS_ID
							FROM #TBL_FINAL
							WHERE Duration_Plan	> 14
							UNION
							SELECT DISTINCT OHS_ID
							FROM #TBL_FINAL
							WHERE RunningTotal	> 60) AND @PARM_COMPLIANCE = 1))
ORDER BY CSC
	, OHS_NAME
	, WORKED_Hrs_Date
