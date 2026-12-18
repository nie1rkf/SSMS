DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_Plan		VARCHAR(20)
DECLARE @PARM_AA_RES	VARCHAR(65)
DECLARE @PARM_RES		VARCHAR(30)
DECLARE @PARM_GROUPBY	VARCHAR(30)


SET @PARM_START		= '2/28/2016'
SET @PARM_STOP		= '4/2/2016'
SET @PARM_Plan		= 'PLAN'
SET @PARM_AA_RES	= 'ALL'
SET @PARM_GROUPBY	= 'AE'	-- AE or UNIT
SET @PARM_RES		= 'UN10076'

IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	RES_No			VARCHAR(25)
	, Period		VARCHAR(25)
	, Service_Date	DATETIME
	, Region_Name	VARCHAR(30)
	, AA_Owner		VARCHAR(65)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Period				VARCHAR(25)
	, WO_CATEGORY		VARCHAR(25)
	, AA_Owner			VARCHAR(65)
	, AA_User			VARCHAR(65)
	, Res_No			VARCHAR(30)
	, RES_Name			VARCHAR(30)
	, WE				DATETIME
	, Service_Week		INT
	, Service_Date		DATETIME
	, datestr			VARCHAR(10)
	, WO_No				VARCHAR(20)
	, WO_Status			VARCHAR(20)
	, PROD_Hours		DEC(38,2)
	, NonPROD_Hours		DEC(38,2)
	, Total_Hours		DEC(38,2)
	, PROD_Days			DEC(10,2)
	, NonCAP_Hours		DEC(38,2)
	, NonCAP_Days		DEC(10,2)
	, Unit_DayRevenue	DEC(10,2)
	, Region_Name		VARCHAR(30)
	, COMMENTS			VARCHAR(250)
)

IF OBJECT_ID('tempdb..#TBL_DIME_TEMP') IS NOT NULL
    DROP TABLE #TBL_DIME_TEMP

CREATE TABLE #TBL_DIME_TEMP
(
	Period				VARCHAR(25)
	, WO_CATEGORY		VARCHAR(25)
	, AA_Owner			VARCHAR(65)
	, AA_User			VARCHAR(65)
	, Res_No			VARCHAR(30)
	, RES_Name			VARCHAR(30)
	, WE				DATETIME
	, Service_Week		INT
	, Service_Date		DATETIME
	, datestr			VARCHAR(10)
	, WO_No				VARCHAR(20)
	, WO_Status			VARCHAR(20)
	, PROD_Hours		DEC(38,2)
	, NonPROD_Hours		DEC(38,2)
	, Total_Hours		DEC(38,2)
	, PROD_Days			DEC(10,2)
	, NonCAP_Hours		DEC(38,2)
	, NonCAP_Days		DEC(10,2)
	, Unit_DayRevenue	DEC(10,2)
	, Region_Name		VARCHAR(30)
	, COMMENTS			VARCHAR(250)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period				VARCHAR(25)
	, WO_CATEGORY		VARCHAR(25)
	, AA_Owner			VARCHAR(65)
	, AA_User			VARCHAR(65)
	, Res_No			VARCHAR(30)
	, RES_Name			VARCHAR(30)
	, WE				DATETIME
	, Service_Week		INT
	, Service_Date		DATETIME
	, datestr			VARCHAR(10)
	, WO_No				VARCHAR(20)
	, WO_Status			VARCHAR(20)
	, PROD_Hours		DEC(10,2)
	, NonPROD_Hours		DEC(10,2)
	, Total_Hours		DEC(10,2)
	, PROD_Days			DEC(10,2)
	, CAP_Days			DEC(10,2)
	, NonCAP_Hours		DEC(10,2)
	, NonCAP_Days		DEC(10,2)
	, Workdays			DEC(10,2)
	, Capacity_Day		DEC(10,2)
	, Unit_DayRevenue	DEC(10,2)
	, Region_Name		VARCHAR(30)
	, COMMENTS			VARCHAR(250)
	, UNIT_USAGE		INT
)

--============================================================================================================
-- Create CTE with all the dates within the parameter date range
--============================================================================================================
;WITH CTE
AS
(
	SELECT	CONVERT(DATETIME, @PARM_START) AS Service_Date

	UNION ALL
	SELECT	DATEADD(d, 1, Service_Date) AS Service_Date
    FROM CTE
    WHERE Service_Date < @PARM_STOP
)

--SELECT * FROM CTE

--============================================================================================================
-- Create temp table with all the Fixed Assets (UNITS) with in the parameter date range
--============================================================================================================
INSERT INTO #TBL_RES_NO
	SELECT	T.RES_No
			, dbo.uf_NAV_AccountingPeriod(T.Service_Date) AS Period
			, T.Service_Date
			, COALESCE(A1.Region_Name, 'Not Assigned') AS Region_Name
			, COALESCE(A1.AA, 'Not Assigned') AS AA_Owner
	FROM
	(
		SELECT	FA.RES_No
				, CTE.Service_Date
		FROM
		(
			SELECT	No_ AS RES_No
			FROM EXAM_PROD.dbo.[Examinetics$Fixed Asset]
			WHERE Blocked = 0
				AND Inactive = 0
				AND [Resource Type] = 2
				AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT')
				AND ((@PARM_GROUPBY = 'UNIT' AND (No_ = @PARM_AA_RES OR @PARM_AA_RES = 'ALL')) OR @PARM_GROUPBY = 'AE')
		) FA
			CROSS JOIN CTE
	) T
		LEFT OUTER JOIN
			(
				SELECT B.RES_No
						, A.name AS Region_Name
						, [owner] AS AA
						, A.date_start
						, A.date_stop
				FROM EXAM_PROD.dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(
							SELECT	RR.target	AS RES_No
									, MIN(RM.region_no) AS Region_No
									, MAX(RM.productivity) AS MAX_Productivity
							FROM EXAM_PROD.dbo.Examinetics$region_mgmt RM
								INNER JOIN EXAM_PROD.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= @PARM_START
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
								AND RR.type = 'UNIT'
							GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) A1 ON A1.RES_No = T.RES_No

--SELECT * FROM #TBL_RES_NO WHERE RES_No = @PARM_RES

--============================================================================================================
-- Insert BOOKED WO's from Navision
--============================================================================================================
IF @PARM_GROUPBY = 'AE'
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	Period
				, WO_CATEGORY
				, AA_Owner
				, AA_User
				, Res_No
				, RES_Name
				, WE
				, Service_Week
				, Service_Date
				, datestr
				, WO_No
				, WO_Status
				, SUM(PROD_Hours)		AS PROD_Hours
				, SUM(NonPROD_Hours)	AS NonPROD_Hours
				, SUM(Total_Hours)		AS Total_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(PROD_Hours), WO_No, 0) AS PROD_Days	-- 1 sec
				, SUM(NonCAP_Hours)		AS NonCAP_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(NonCAP_Hours), NULL, 2) AS NonCAP_Days	-- 0 secs
				, CASE	WHEN LEFT(RES_Name, 3) = 'NUT' 
						THEN dbo.uf_NAV_WO_RPRRevenue_Split(WO_No, 0, Service_Date, Service_Date, NULL, Res_no) 
						ELSE dbo.uf_NAV_WO_RPRRevenue_Split(WO_No, 0, Service_Date, Service_Date, Res_no, NULL) END AS Unit_DayRevenue
				, Region_Name
				, COMMENTS
		FROM
		(
			SELECT	dbo.uf_NAV_AccountingPeriod(RSE.Date) AS Period
					, 'BOOKED' AS WO_CATEGORY
					, FA.AA_Owner
					, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN FA.AA_Owner COLLATE SQL_Latin1_General_CP1_CI_AS ELSE WOH.[Account Administrator] END AS AA_User
					, RSE.Res_no
					, COALESCE('NUT (' + R.Name + ')',  RSE.Res_no) AS RES_Name
					, DATEADD(d, - (DATEPART(dw, RSE.Date) -1), RSE.Date) AS WE
					, DATEPART(wk, RSE.Date) AS Service_Week
					, RSE.Date AS Service_Date
					, LEFT(CONVERT(VARCHAR(20), RSE.Date, 1), 5 ) AS datestr
					, RSE.WO_no AS WO_No
					, S.WO_Status
					, RSE.Purpose
					, CASE	WHEN @PARM_Plan = 'PLAN'	AND RSE.Purpose = 'SHIFT'	THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL'	AND RSE.Purpose = 'SHIFT'	THEN RSE.duration_actual 
							ELSE 0.0 END AS PROD_Hours
					, CASE	WHEN @PARM_Plan = 'PLAN'	AND RSE.Purpose <> 'SHIFT'	THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL'	AND RSE.Purpose <> 'SHIFT'	THEN RSE.duration_actual  
							ELSE 0.0 END AS NonPROD_Hours
					, CASE	WHEN @PARM_Plan = 'PLAN' THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL' THEN RSE.duration_actual
							ELSE 0.0 END AS Total_Hours
					, CASE	WHEN (DATEPART(dw, RSE.Date) NOT BETWEEN 2 AND 6) THEN 0.0
							WHEN @PARM_Plan = 'PLAN'	AND RSE.Purpose IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN', 'MAINTENANCE') THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL'	AND RSE.Purpose IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN', 'MAINTENANCE') THEN RSE.duration_actual 
							ELSE 0.0 END AS NonCAP_Hours

					, FA.Region_Name AS Region_Name
					, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN 'In For Planned Maintenance' END AS COMMENTS
			FROM EXAM_PROD.dbo.uv_SQL_RSE RSE
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ =  RSE.WO_no
				INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$region_mgmt] REG ON REG.region_no = WOH.region_no
				LEFT OUTER JOIN #TBL_RES_NO FA ON FA.RES_No = RSE.Res_no COLLATE SQL_Latin1_General_CP1_CI_AS
												AND FA.Service_Date = RSE.Date
				LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Resource] R ON R.No_ = RSE.Res_no
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND (RSE.Type = 2 OR (RSE.Type = 1 and WOH.NUT_program = 1))
				AND RSE.Res_no <> ''
				AND	((WOH.service_type = 'AUDIO'
						AND WOH.[Account Administrator] <> 'MTROIANO'
						AND WOH.Verbal <> 0)
					OR WOH.BoundRes <> '')	
		) X
		WHERE (@PARM_GROUPBY = 'AE' AND (X.AA_User = @PARM_AA_RES OR @PARM_AA_RES = 'ALL'))
		GROUP BY Period
				, WO_CATEGORY
				, AA_Owner
				, AA_User
				, Res_No
				, RES_Name
				, WE
				, Service_Week
				, Service_Date
				, datestr
				, WO_No
				, WO_Status
				, Region_Name
				, COMMENTS
END
ELSE
IF @PARM_GROUPBY = 'UNIT'
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	Period
				, WO_CATEGORY
				, AA_Owner
				, AA_User
				, Res_No
				, RES_Name
				, WE
				, Service_Week
				, Service_Date
				, datestr
				, WO_No
				, WO_Status
				, SUM(PROD_Hours)		AS PROD_Hours
				, SUM(NonPROD_Hours)	AS NonPROD_Hours
				, SUM(Total_Hours)		AS Total_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(PROD_Hours), WO_No, 0) AS PROD_Days	-- 1 sec
				, SUM(NonCAP_Hours)		AS NonCAP_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(NonCAP_Hours), NULL, 2) AS NonCAP_Days	-- 0 secs
				, CASE	WHEN LEFT(RES_Name, 3) = 'NUT' 
						THEN dbo.uf_NAV_WO_RPRRevenue_Split(WO_No, 0, Service_Date, Service_Date, NULL, Res_no) 
						ELSE dbo.uf_NAV_WO_RPRRevenue_Split(WO_No, 0, Service_Date, Service_Date, Res_no, NULL) END AS Unit_DayRevenue
				, Region_Name
				, COMMENTS
		FROM
		(
			SELECT	dbo.uf_NAV_AccountingPeriod(RSE.Date) AS Period
					, 'BOOKED' AS WO_CATEGORY
					, FA.AA_Owner
					, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN FA.AA_Owner COLLATE SQL_Latin1_General_CP1_CI_AS ELSE WOH.[Account Administrator] END AS AA_User
					, RSE.Res_no
					, COALESCE('NUT (' + R.Name + ')',  RSE.Res_no) AS RES_Name
					, DATEADD(d, - (DATEPART(dw, RSE.Date) -1), RSE.Date) AS WE
					, DATEPART(wk, RSE.Date) AS Service_Week
					, RSE.Date AS Service_Date
					, LEFT(CONVERT(VARCHAR(20), RSE.Date, 1), 5 ) AS datestr
					, RSE.WO_no AS WO_No
					, S.WO_Status
					, RSE.Purpose
					, CASE	WHEN @PARM_Plan = 'PLAN'	AND RSE.Purpose = 'SHIFT'	THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL'	AND RSE.Purpose = 'SHIFT'	THEN RSE.duration_actual 
							ELSE 0.0 END AS PROD_Hours
					, CASE	WHEN @PARM_Plan = 'PLAN'	AND RSE.Purpose <> 'SHIFT'	THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL'	AND RSE.Purpose <> 'SHIFT'	THEN RSE.duration_actual  
							ELSE 0.0 END AS NonPROD_Hours
					, CASE	WHEN @PARM_Plan = 'PLAN' THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL' THEN RSE.duration_actual
							ELSE 0.0 END AS Total_Hours
					, CASE	WHEN (DATEPART(dw, RSE.Date) NOT BETWEEN 2 AND 6) THEN 0.0
							WHEN @PARM_Plan = 'PLAN'	AND RSE.Purpose IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN', 'MAINTENANCE') THEN RSE.duration_plan
							WHEN @PARM_Plan = 'ACTUAL'	AND RSE.Purpose IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN', 'MAINTENANCE') THEN RSE.duration_actual 
							ELSE 0.0 END AS NonCAP_Hours

					, FA.Region_Name AS Region_Name
					, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN 'In For Planned Maintenance' END AS COMMENTS
			FROM #TBL_RES_NO FA
				INNER JOIN EXAM_PROD.dbo.uv_SQL_RSE RSE ON RSE.Res_no = FA.RES_No COLLATE SQL_Latin1_General_CP1_CI_AS
														AND RSE.Date = FA.Service_Date
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ =  RSE.WO_no
				INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$region_mgmt] REG ON REG.region_no = WOH.region_no
				LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Resource] R ON R.No_ = RSE.Res_no
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND (RSE.Type = 2 OR (RSE.Type = 1 and WOH.NUT_program = 1))
				AND RSE.Res_no <> ''
				AND	((WOH.service_type = 'AUDIO'
						AND WOH.[Account Administrator] <> 'MTROIANO'
						AND WOH.Verbal <> 0)
					OR WOH.BoundRes <> '')
		) X
		GROUP BY Period
				, WO_CATEGORY
				, AA_Owner
				, AA_User
				, Res_No
				, RES_Name
				, WE
				, Service_Week
				, Service_Date
				, datestr
				, WO_No
				, WO_Status
				, Region_Name
				, COMMENTS
END

--select * from #TBL_TEMP WHERE Res_No = @PARM_RES

--============================================================================================================
-- Insert DIME WO's that are PLANNED and PROPOSED
--============================================================================================================
IF @PARM_GROUPBY = 'AE'
BEGIN
	INSERT INTO #TBL_DIME_TEMP
		SELECT	Period
				, WO_CATEGORY
				, AA_Owner
				, AA_User
				, Res_No
				, RES_Name
				, WE
				, Service_Week
				, Service_Start_Date AS Service_Date
				, datestr
				, WO_No
				, WO_Status
				, SUM(PROD_Hours)		AS PROD_Hours
				, SUM(NonPROD_Hours)	AS NonPROD_Hours
				, SUM(Total_Hours)		AS Total_Hours
				, PROD_Days
				, SUM(NonCAP_Hours)		AS NonCAP_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(NonCAP_Hours), NULL, 2) AS NonCAP_Days	-- 0 secs
				, dbo.uf_NAV_WO_RPRRevenue(WO_No, 1, 0) AS Unit_DayRevenue
				, Region_Name
				, COMMENTS
		FROM
		(
			SELECT	dbo.uf_NAV_AccountingPeriod(M.Service_Start_Date) AS Period
					, 'DIME' AS WO_CATEGORY
					, FA.AA_Owner
					, WOH.[Account Administrator] AS AA_User
					, R.ResourceNo AS RES_No
					, R.ResourceNo	AS RES_Name
					, CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, - (DATEPART(dw,  M.Service_Start_Date) -1),  M.Service_Start_Date))) AS WE
					, DATEPART(wk,  M.Service_Start_Date) AS Service_Week
					, M.Service_Start_Date
					, M.Service_End_Date
					, LEFT(CONVERT(VARCHAR(20), M.Service_Start_Date, 1), 5 )	AS datestr
					, T.TaskNo AS WO_No
					, CASE WHEN C.CategoryId IN (1, 2, 3) THEN C.DisplayName ELSE 'Booked' END AS WO_Status
					, C.CategoryName AS Purpose
					, SUM(CASE WHEN C.CategoryId IN (1, 2)		THEN A.PlanningQty ELSE 0.0 END) AS PROD_Hours
					, SUM(CASE WHEN C.CategoryId NOT IN (1, 2)	THEN A.PlanningQty ELSE 0.0 END) AS NonPROD_Hours
					, SUM(A.PlanningQty) AS Total_Hours
					, CASE	WHEN (DATEPART(dw, M.Service_Start_Date) NOT BETWEEN 2 AND 6) THEN 0.0
							WHEN C.CategoryName IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN', 'MAINTENANCE', 'LOA', 'UTO') THEN SUM(A.PlanningQty)
							ELSE 0.0 END AS NonCAP_Hours
					, DATEDIFF(d, M.Service_Start_Date, M.Service_End_Date) + 1 AS PROD_Days
					, FA.Region_Name AS Region_Name
					, NULL AS COMMENTS
			FROM DIME_SCHEDULER.dbo.Appointment A
				INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
				INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
				INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
				INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ =  T.TaskNo
				INNER JOIN
					(
						SELECT	T1.TaskNo
								, CONVERT(DATETIME, CONVERT(DATE, MIN(A1.Start))) AS Service_Start_Date
								, CONVERT(DATETIME, CONVERT(DATE, MAX(A1.[End]))) AS Service_End_Date
						FROM DIME_SCHEDULER.dbo.Appointment A1
							INNER JOIN DIME_SCHEDULER.dbo.Task T1 ON T1.id = A1.TaskId
						GROUP BY T1.TaskNo
					) M ON M.TaskNo = T.TaskNo
				LEFT OUTER JOIN #TBL_RES_NO FA ON FA.RES_No = R.ResourceNo COLLATE SQL_Latin1_General_CP1_CI_AS
										AND FA.Service_Date = CONVERT(DATETIME, CONVERT(DATE, A.Start))
			WHERE A.Start BETWEEN @PARM_START AND @PARM_STOP
				AND C.CategoryName NOT IN ('MU', 'NOTE')
				AND R.ResourceTypeId = 2
				AND C.CategoryId IN (1, 2, 3, 23)	-- Planned, Proposed, Incomplete, Sales
				AND (WOH.[Account Administrator] = @PARM_AA_RES OR @PARM_AA_RES = 'ALL')
			GROUP BY dbo.uf_NAV_AccountingPeriod(A.Start)
					, FA.AA_Owner
					, WOH.[Account Administrator]
					, R.ResourceNo
					, R.ResourceNo
					, M.Service_Start_Date
					, M.Service_End_Date
					, LEFT(CONVERT(VARCHAR(20), M.Service_Start_Date, 1), 5)
					, T.TaskNo
					, CASE WHEN C.CategoryId IN (1, 2, 3) THEN C.DisplayName ELSE 'Booked' END
					, C.CategoryName
					, FA.Region_Name
		) X
		GROUP BY Period
			, WO_CATEGORY
			, AA_Owner
			, AA_User
			, Res_No
			, RES_Name
			, WE
			, Service_Week
			, Service_Start_Date
			, PROD_Days
			, datestr
			, WO_No
			, WO_Status
			, Region_Name
			, COMMENTS
END
ELSE
IF @PARM_GROUPBY = 'UNIT'
BEGIN
	INSERT INTO #TBL_DIME_TEMP
		SELECT	Period
				, WO_CATEGORY
				, AA_Owner
				, AA_User
				, Res_No
				, RES_Name
				, WE
				, Service_Week
				, Service_Start_Date AS Service_Date
				, datestr
				, WO_No
				, WO_Status
				, SUM(PROD_Hours)		AS PROD_Hours
				, SUM(NonPROD_Hours)	AS NonPROD_Hours
				, SUM(Total_Hours)		AS Total_Hours
				, PROD_Days
				, SUM(NonCAP_Hours)		AS NonCAP_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(NonCAP_Hours), NULL, 2) AS NonCAP_Days	-- 0 secs
				, dbo.uf_NAV_WO_RPRRevenue(WO_No, 1, 0) AS Unit_DayRevenue
				, Region_Name
				, COMMENTS
		FROM
		(
			SELECT	dbo.uf_NAV_AccountingPeriod(M.Service_Start_Date) AS Period
					, 'DIME' AS WO_CATEGORY
					, FA.AA_Owner
					, WOH.[Account Administrator] AS AA_User
					, R.ResourceNo AS RES_No
					, R.ResourceNo	AS RES_Name
					, CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, - (DATEPART(dw,  M.Service_Start_Date) -1),  M.Service_Start_Date))) AS WE
					, DATEPART(wk,  M.Service_Start_Date) AS Service_Week
					, M.Service_Start_Date
					, M.Service_End_Date
					, LEFT(CONVERT(VARCHAR(20), M.Service_Start_Date, 1), 5 )	AS datestr
					, T.TaskNo AS WO_No
					, CASE WHEN C.CategoryId IN (1, 2, 3) THEN C.DisplayName ELSE 'Booked' END AS WO_Status
					, C.CategoryName AS Purpose
					, SUM(CASE WHEN C.CategoryId IN (1, 2)		THEN A.PlanningQty ELSE 0.0 END) AS PROD_Hours
					, SUM(CASE WHEN C.CategoryId NOT IN (1, 2)	THEN A.PlanningQty ELSE 0.0 END) AS NonPROD_Hours
					, SUM(A.PlanningQty) AS Total_Hours
					, CASE	WHEN (DATEPART(dw, M.Service_Start_Date) NOT BETWEEN 2 AND 6) THEN 0.0
							WHEN C.CategoryName IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN', 'MAINTENANCE', 'LOA', 'UTO') THEN SUM(A.PlanningQty)
							ELSE 0.0 END AS NonCAP_Hours
					, DATEDIFF(d, M.Service_Start_Date, M.Service_End_Date) + 1 AS PROD_Days
					, FA.Region_Name AS Region_Name
					, NULL AS COMMENTS
			FROM DIME_SCHEDULER.dbo.Appointment A
				INNER JOIN DIME_SCHEDULER.dbo.Task T ON T.id = A.TaskId
				INNER JOIN
					(
						SELECT	T1.TaskNo
								, CONVERT(DATETIME, CONVERT(DATE, MIN(A1.Start))) AS Service_Start_Date
								, CONVERT(DATETIME, CONVERT(DATE, MAX(A1.[End]))) AS Service_End_Date
						FROM DIME_SCHEDULER.dbo.Appointment A1
							INNER JOIN DIME_SCHEDULER.dbo.Task T1 ON T1.id = A1.TaskId
						GROUP BY T1.TaskNo
					) M ON M.TaskNo = T.TaskNo
				INNER JOIN DIME_SCHEDULER.dbo.AppointmentResource AR ON AR.AppointmentID = A.AppointmentId
				INNER JOIN DIME_SCHEDULER.dbo.Category C ON C.CategoryId = A.CategoryId
				INNER JOIN DIME_SCHEDULER.dbo.Resource R ON R.ResourceId = AR.ResourceId
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ =  T.TaskNo
				LEFT OUTER JOIN #TBL_RES_NO FA ON FA.RES_No = R.ResourceNo COLLATE SQL_Latin1_General_CP1_CI_AS
										AND FA.Service_Date = CONVERT(DATETIME, CONVERT(DATE, A.Start))
			WHERE A.Start BETWEEN @PARM_START AND @PARM_STOP
				AND C.CategoryName NOT IN ('MU', 'NOTE')
				AND R.ResourceTypeId = 2
				AND C.CategoryId IN (1, 2, 3, 23)	-- Planned, Proposed, Incomplete, Sales
			GROUP BY dbo.uf_NAV_AccountingPeriod(A.Start)
					, FA.AA_Owner
					, WOH.[Account Administrator]
					, R.ResourceNo
					, R.ResourceNo
					, M.Service_Start_Date
					, M.Service_End_Date
					, LEFT(CONVERT(VARCHAR(20), M.Service_Start_Date, 1), 5)
					, T.TaskNo
					, CASE WHEN C.CategoryId IN (1, 2, 3) THEN C.DisplayName ELSE 'Booked' END
					, C.CategoryName
					, FA.Region_Name
		) X
		GROUP BY Period
			, WO_CATEGORY
			, AA_Owner
			, AA_User
			, Res_No
			, RES_Name
			, WE
			, Service_Week
			, Service_Start_Date
			, PROD_Days
			, datestr
			, WO_No
			, WO_Status
			, Region_Name
			, COMMENTS
END

INSERT INTO #TBL_TEMP
	SELECT	Period				
			, WO_CATEGORY		
			, AA_Owner			
			, AA_User			
			, Res_No			
			, RES_Name			
			, WE				
			, Service_Week		
			, Service_Date
			, datestr			
			, WO_No				
			, WO_Status			
			, PROD_Hours		
			, NonPROD_Hours		
			, Total_Hours		
			, PROD_Days			
			, NonCAP_Hours		
			, NonCAP_Days		
			, CASE WHEN (SELECT SUM(PROD_Hours) FROM #TBL_DIME_TEMP WHERE WO_No = T.WO_No) = 0 THEN 0
					ELSE Unit_DayRevenue * (PROD_Hours / (SELECT SUM(PROD_Hours) FROM #TBL_DIME_TEMP WHERE WO_No = T.WO_No)) END AS Unit_DayRevenue
			, Region_Name		
			, COMMENTS			
	FROM #TBL_DIME_TEMP T
	 where Res_No = 'UN10076' and Service_Week = 10

--============================================================================================================
-- Insert remaining fixed assets that are were not used during the parmeter date range
--============================================================================================================
IF @PARM_GROUPBY = 'AE'
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	FA.Period
				, 'BOOKED' AS WO_CATEGORY
				, FA.AA_Owner
				, NULL AS AA_User
				, FA.Res_No			
				, FA.Res_No AS RES_Name
				, DATEADD(d, - (DATEPART(dw, FA.Service_Date) -1), FA.Service_Date) AS WE
				, DATEPART(wk, FA.Service_Date) AS Service_Week
				, FA.Service_Date
				, LEFT(CONVERT(VARCHAR(20), FA.Service_Date, 1), 5 ) AS datestr
				, NULL AS WO_No
				, NULL AS WO_Status
				, 0 AS PROD_Hours	
				, 0 AS NonPROD_Hours	
				, 0 AS Total_Hours
				, 0 AS PROD_Days
				, 0 AS NonCAP_Hours	
				, 0 AS NonCAP_Days
				, 0 AS Unit_DayRevenue
				, FA.Region_Name AS Region_Name
				, NULL AS COMMENTS
		FROM #TBL_RES_NO FA
			LEFT OUTER JOIN #TBL_TEMP T ON T.Res_No = FA.RES_No
										AND T.Service_Date = FA.Service_Date
										AND T.Service_Date = FA.Service_Date
		WHERE T.Res_No IS NULL
			AND (FA.AA_Owner = @PARM_AA_RES OR @PARM_AA_RES = 'ALL')
END

--============================================================================================================
-- Create #TBL_FINAL table
--============================================================================================================
INSERT INTO #TBL_FINAL
	SELECT	Period
			, WO_CATEGORY
			, AA_Owner
			, AA_User
			, Res_No
			, RES_Name
			, WE
			, Service_Week
			, Service_Date
			, datestr
			, WO_No
			, WO_Status
			, PROD_Hours
			, NonPROD_Hours
			, Total_Hours
			--, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) IS NULL
			--		THEN 1
			--		ELSE 0 END AS PROD_Days
			, PROD_Days

			--, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) IS NULL
			--		THEN dbo.uf_NAV_RSE_ShiftSize(Total_Hours, NULL, 1) 
			--		ELSE 0 END AS CAP_Days
			, dbo.uf_NAV_RSE_ShiftSize(Total_Hours, NULL, 1)  AS CAP_Days
			, NonCAP_Hours
			, NonCAP_Days
			
			--, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) IS NULL
			--		THEN dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(dw, Service_Date) -1), Service_Date), DATEADD(d, 6, DATEADD(d, - (DATEPART(dw, Service_Date) -1), Service_Date)), 'FULL')
			--		ELSE 0 END AS Workdays
			, dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(dw, Service_Date) -1), Service_Date), DATEADD(d, 6, DATEADD(d, - (DATEPART(dw, Service_Date) -1), Service_Date)), 'FULL') AS Workdays
			
			--, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY WO_No, Service_Date, WO_Status) IS NULL
			--		THEN dbo.uf_NAV_DateDays(Service_Date, Service_Date, 'FULL')
			--		ELSE 0 END AS Capacity_Day

			, CASE WHEN WO_CATEGORY = 'DIME' THEN DATEDIFF(d, Service_Date, DATEADD(d, PROD_Days, Service_Date)) ELSE  dbo.uf_NAV_DateDays(Service_Date, Service_Date, 'FULL') END AS Capacity_Day
			, CONVERT(INT, ROUND(COALESCE(Unit_DayRevenue, 0), 0)) AS Unit_DayRevenue

			, Region_Name
			, COMMENTS
			, 1 AS UNIT_USAGE
	FROM #TBL_TEMP

UPDATE T
SET T.UNIT_USAGE = 0
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	Res_No
					, WE
					, SUM(Total_Hours) AS Total_Hours
			FROM #TBL_FINAL
			GROUP BY Res_No
					, WE
			HAVING SUM(Total_Hours) = 0
		) A ON A.Res_No = T.Res_No
			AND A.WE = T.WE

UPDATE #TBL_FINAL
SET COMMENTS = 'Borrowed from ' + AA_Owner
WHERE AA_Owner <> AA_User

UPDATE #TBL_FINAL
SET COMMENTS = 'Unit not used'
WHERE UNIT_USAGE = 0

UPDATE #TBL_FINAL
SET AA_User = AA_Owner
WHERE AA_User IS NULL

UPDATE T
SET T.COMMENTS = 'Loaned To ' + A.AA_User
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	AA_Owner
					, AA_User
					, Res_No
					, WE
			FROM #TBL_FINAL
			WHERE AA_Owner <> AA_User
			GROUP BY AA_Owner
					, AA_User
					, Res_No
					, WE
			HAVING COUNT(*) > 2
		) A ON A.Res_No = T.Res_No
			AND A.WE = T.WE
WHERE T.AA_Owner = T.AA_User

SELECT	Period
		, AA_Owner
		, AA_User			
		, Res_No				
		, RES_Name			
		, WE				
		, Service_Week		
		, Service_Date
		, datestr			
		, WO_No				
		, SUM(BOOKED_PROD_Days)			AS BOOKED_PROD_Days		
		, SUM(BOOKED_Capacity_Day)		AS BOOKED_Capacity_Day	
		, SUM(BOOKED_Workdays)			AS BOOKED_Workdays
		, SUM(BOOKED_Unit_DayRevenue)	AS BOOKED_Unit_DayRevenue
		, SUM(DIME_PROD_Days)			AS DIME_PROD_Days		
		, SUM(DIME_Capacity_Day)		AS DIME_Capacity_Day	
		, SUM(DIME_Workdays)			AS DIME_Workdays		
		, SUM(DIME_Unit_DayRevenue)		AS DIME_Unit_DayRevenue
		, Region_Name		
		, COMMENTS
		, UNIT_USAGE		
		, CASE @PARM_GROUPBY 
			WHEN 'AE'	THEN AA_User
			WHEN 'UNIT'	THEN Res_No	END AS GROUPBY_1
		, CASE @PARM_GROUPBY 
			WHEN 'AE'	THEN Res_No
			WHEN 'UNIT'	THEN AA_User END AS GROUPBY_2
FROM
(
	SELECT	Period
			, AA_Owner
			, AA_User			
			, Res_No				
			, RES_Name			
			, WE				
			, Service_Week		
			, Service_Date		
			, datestr			
			, WO_No				
			, CASE WHEN WO_CATEGORY = 'BOOKED'	THEN PROD_Days			ELSE 0 END AS BOOKED_PROD_Days		
			, CASE WHEN WO_CATEGORY = 'BOOKED'	THEN Capacity_Day		ELSE 0 END AS BOOKED_Capacity_Day	
			, CASE WHEN WO_CATEGORY = 'BOOKED'	THEN Workdays			ELSE 0 END AS BOOKED_Workdays
			, CASE WHEN WO_CATEGORY = 'BOOKED'	THEN Unit_DayRevenue	ELSE 0 END AS BOOKED_Unit_DayRevenue
			, CASE WHEN WO_CATEGORY = 'DIME'	THEN PROD_Days			ELSE 0 END AS DIME_PROD_Days		
			, CASE WHEN WO_CATEGORY = 'DIME'	THEN Capacity_Day		ELSE 0 END AS DIME_Capacity_Day	
			, CASE WHEN WO_CATEGORY = 'DIME'	THEN Workdays			ELSE 0 END AS DIME_Workdays
			, CASE WHEN WO_CATEGORY = 'DIME'	THEN Unit_DayRevenue	ELSE 0 END AS DIME_Unit_DayRevenue
			, Region_Name		
			, COMMENTS
			, UNIT_USAGE
	FROM #TBL_FINAL
--where Res_No = @PARM_RES
--	and Service_Week = 10
) T
GROUP BY Period
		, AA_Owner
		, AA_User			
		, Res_No				
		, RES_Name			
		, WE				
		, Service_Week		
		, Service_Date
		, datestr			
		, WO_No				
		, Region_Name		
		, COMMENTS
		, UNIT_USAGE
ORDER BY AA_Owner
		, RES_no
		, Service_Date

