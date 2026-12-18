
DECLARE @PARM_PERIOD	VARCHAR(31)

DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_GROUPBY	VARCHAR(20)

SET @PARM_PERIOD = 'Period 9 2017'
SET @PARM_CSC	= 'RANDI.SHAW'
SET @PARM_GROUPBY = 'CSC'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	RES_No			VARCHAR(25)
	, Period		VARCHAR(25)
	, Service_Date	DATETIME
	, Region_Name	VARCHAR(30)
	, CSC_Owner		VARCHAR(65)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Period				VARCHAR(25)
	, WO_CATEGORY		VARCHAR(25)
	, CSC_Owner			VARCHAR(65)
	, CSC_User			VARCHAR(65)
	, Res_No			VARCHAR(30)
	, RES_Name			VARCHAR(100)
	, WE				DATETIME
	, Service_Week		INT
	, Service_Date		DATETIME
	, datestr			VARCHAR(10)
	, WO_No				VARCHAR(20)
	, PROD_Hours		DEC(38,2)
	, PROD_Days			DEC(10,2)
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
	, CSC_Owner			VARCHAR(65)
	, CSC_User			VARCHAR(65)
	, Res_No			VARCHAR(30)
	, RES_Name			VARCHAR(100)
	, WE				DATETIME
	, Service_Week		INT
	, Service_Date		DATETIME
	, datestr			VARCHAR(10)
	, WO_No				VARCHAR(20)
	, PROD_Hours		DEC(38,2)
	, PROD_Days			DEC(10,2)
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
	, CSC_Owner			VARCHAR(65)
	, CSC_User			VARCHAR(65)
	, Res_No			VARCHAR(30)
	, RES_Name			VARCHAR(50)
	, WE				DATETIME
	, Service_Week		INT
	, Service_Date		DATETIME
	, datestr			VARCHAR(10)
	, WO_No				VARCHAR(20)
	, PROD_Days			DEC(10,2)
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
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(T.Service_Date) AS Period
			, T.Service_Date
			, COALESCE(A1.Region_Name, 'Not Assigned') AS Region_Name
			, COALESCE(A1.CSC, 'Not Assigned') AS CSC_Owner
	FROM
	(
		SELECT	FA.RES_No
				, CTE.Service_Date
		FROM
		(
			SELECT	No_ AS RES_No
			FROM dbo.[Examinetics$Fixed Asset]
			WHERE Blocked = 0
				AND Inactive = 0
				AND [Resource Type] = 2
				AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT', 'MMP-UNIT')
				AND ((@PARM_GROUPBY = 'UNIT' AND No_ IN (@PARM_CSC)) OR @PARM_GROUPBY = 'CSC')
		) FA
			CROSS JOIN CTE
	) T
		LEFT OUTER JOIN
			(
				SELECT B.RES_No
						, A.name	AS Region_Name
						, [owner]	AS CSC
						, A.date_start
						, A.date_stop
				FROM dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(
							SELECT	RR.target	AS RES_No
									, MIN(RM.region_no) AS Region_No
									, MAX(RM.productivity) AS MAX_Productivity
							FROM dbo.Examinetics$region_mgmt RM
								INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= @PARM_START
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
								AND RR.type = 'UNIT'
							GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) A1 ON A1.RES_No = T.RES_No

OPTION (MAXRECURSION 1000)
--SELECT * FROM #TBL_RES_NO WHERE RES_No = 'UN10007'

--============================================================================================================
-- Insert BOOKED WO's from Navision
--============================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(RSE.Date) AS Period
			, 'BOOKED' AS WO_CATEGORY
			, FA.CSC_Owner
			, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN FA.CSC_Owner COLLATE Latin1_General_CI_AS ELSE WOH.[Account Administrator] END AS CSC_User
			, RSE.No_ AS Res_no
			, RSE.No_ AS RES_Name
			, DATEADD(DAY, - (DATEPART(WEEKDAY, RSE.[Date]) -1), RSE.Date) AS WE
			, DATEPART(WEEK, RSE.[Date]) AS Service_Week
			, RSE.[Date] AS Service_Date
			, LEFT(CONVERT(VARCHAR(20), RSE.[Date], 1), 5) AS datestr
			, RSE.[Work Order No_] AS WO_No
			, COALESCE(SUM(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop])), 0.0) AS PROD_Hours
			, MIS_Reports.dbo.uf_NAV_RSE_UnitOHSDay(RSE.[Work Order No_], 'UNIT', RSE.No_, RSE.[Date]) AS PROD_Days
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Split(RSE.[Work Order No_], 0, RSE.[Date], RSE.[Date], RSE.No_, NULL, 'CLEAR') AS Unit_DayRevenue
			, FA.Region_Name AS Region_Name
			, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN 'In For Planned Maintenance' END AS COMMENTS
	FROM dbo.[Examinetics$Resource Schedule Entry] RSE
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.[Examinetics$Resource] R ON R.No_ = RSE.No_
		LEFT OUTER JOIN #TBL_RES_NO FA ON FA.RES_No = RSE.No_ COLLATE Latin1_General_CI_AS
										AND FA.Service_Date = RSE.Date
	WHERE Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status IN ('CLOSED', 'SCHEDULED', 'SERVICED', 'COMMUNICATED', 'BOOKED')
		AND RSE.Type = 2
		AND RSE.No_ <> ''
		AND RSE.Purpose = 'SHIFT'
		AND	WOH.service_type = 'AUDIO'
		AND WOH.NUT_program = 0
		AND WOH.[Account Administrator] IN (@PARM_CSC)
	GROUP BY FA.CSC_Owner
			, WOH.[Account Administrator]
			, RSE.Purpose
			, RSE.No_
			, RSE.[Date]
			, RSE.[Work Order No_]
			, FA.Region_Name
/*
--============================================================================================================
-- Insert DIME WO's that are PLANNED and PROPOSED
--============================================================================================================
INSERT INTO #TBL_DIME_TEMP
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(M.Service_Start_Date) AS Period
			, 'DIME' AS WO_CATEGORY
			, FA.CSC_Owner
			, WOH.[Account Administrator] AS CSC_User
			, R.ResourceNo AS RES_No
			, R.ResourceNo AS RES_Name
			, CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, - (DATEPART(WEEKDAY,  M.Service_Start_Date) -1),  M.Service_Start_Date))) AS WE
			, DATEPART(WEEK,  M.Service_Start_Date) AS Service_Week
			, M.Service_Start_Date
			, LEFT(CONVERT(VARCHAR(20), M.Service_Start_Date, 1), 5 )	AS datestr
			, T.TaskNo AS WO_No
			, SUM(CASE WHEN C.CategoryId IN (1, 2) THEN A.PlanningQty ELSE 0.0 END) AS PROD_Hours
			, DATEDIFF(DAY, M.Service_Start_Date, M.Service_End_Date) + 1 AS PROD_Days
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(T.TaskNo, 1, 0) AS Unit_DayRevenue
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
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ =  T.TaskNo COLLATE Latin1_General_CI_AS
		LEFT OUTER JOIN #TBL_RES_NO FA ON FA.RES_No = R.ResourceNo COLLATE Latin1_General_CI_AS	
								AND FA.Service_Date = CONVERT(DATETIME, CONVERT(DATE, A.Start))
	WHERE A.Start BETWEEN @PARM_START AND @PARM_STOP
		AND C.CategoryName NOT IN ('MU', 'NOTE')
		AND (R.ResourceTypeId = 2 OR (R.ResourceTypeId = 1 AND WOH.NUT_program = 1))
		AND C.CategoryId IN (1, 2, 3, 23)	-- Planned, Proposed, Incomplete, Sales
		AND WOH.[Account Administrator] IN (@PARM_CSC)
	GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriod(A.Start)
			, FA.CSC_Owner
			, WOH.[Account Administrator]
			, R.ResourceNo
			, M.Service_Start_Date
			, M.Service_End_Date
			, LEFT(CONVERT(VARCHAR(20), M.Service_Start_Date, 1), 5)
			, T.TaskNo
			, CASE WHEN C.CategoryId IN (1, 2, 3) THEN C.DisplayName ELSE 'Booked' END
			, C.CategoryName
			, FA.Region_Name

INSERT INTO #TBL_TEMP
	SELECT	Period				
			, WO_CATEGORY		
			, CSC_Owner			
			, CSC_User			
			, Res_No			
			, RES_Name			
			, WE				
			, Service_Week		
			, Service_Date
			, datestr			
			, WO_No				
			, PROD_Hours		
			, PROD_Days			
			, CASE WHEN (SELECT SUM(PROD_Hours) FROM #TBL_DIME_TEMP WHERE WO_No = T.WO_No) = 0 THEN 0
					ELSE Unit_DayRevenue * (PROD_Hours / (SELECT SUM(PROD_Hours) FROM #TBL_DIME_TEMP WHERE WO_No = T.WO_No)) END AS Unit_DayRevenue
			, Region_Name		
			, COMMENTS			
	FROM #TBL_DIME_TEMP T
*/
--============================================================================================================
-- Insert remaining fixed assets that are were not used during the parameter date range
--============================================================================================================
IF @PARM_GROUPBY = 'CSC'
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	FA.Period
				, 'BOOKED' AS WO_CATEGORY
				, FA.CSC_Owner
				, NULL AS CSC_User
				, FA.Res_No			
				, FA.Res_No AS RES_Name
				, DATEADD(DAY, - (DATEPART(WEEKDAY, FA.Service_Date) -1), FA.Service_Date) AS WE
				, DATEPART(WEEK, FA.Service_Date) AS Service_Week
				, FA.Service_Date
				, LEFT(CONVERT(VARCHAR(20), FA.Service_Date, 1), 5 ) AS datestr
				, NULL AS WO_No
				, 0 AS PROD_Hours	
				, 0 AS PROD_Days
				, 0 AS Unit_DayRevenue
				, FA.Region_Name AS Region_Name
				, NULL AS COMMENTS
		FROM #TBL_RES_NO FA
			LEFT OUTER JOIN #TBL_TEMP T ON T.Res_No = FA.RES_No
										AND T.Service_Date = FA.Service_Date
										AND T.Service_Date = FA.Service_Date
		WHERE T.Res_No IS NULL
			AND FA.CSC_Owner IN (@PARM_CSC)
END

--============================================================================================================
-- Create #TBL_FINAL table
--============================================================================================================
INSERT INTO #TBL_FINAL
	SELECT	Period
			, WO_CATEGORY
			, CSC_Owner
			, CSC_User
			, Res_No
			, RES_Name
			, WE
			, Service_Week
			, Service_Date
			, datestr
			, WO_No
			, PROD_Days
			, CASE WHEN MIS_Reports.dbo.uf_NAV_DateDays(Service_Date, Service_Date, 'FULL') = 1 THEN
				CASE WHEN LAG(Service_Date) OVER (PARTITION BY CSC_Owner, Res_No ORDER BY Service_Date) <> Service_Date OR LAG(Service_Date) OVER (PARTITION BY CSC_Owner, Res_No ORDER BY Service_Date) IS NULL 
				THEN 1 ELSE 0 END END AS Capacity_Day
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
			FROM #TBL_FINAL
			GROUP BY Res_No
					, WE
			HAVING SUM(PROD_Days) = 0
		) A ON A.Res_No = T.Res_No
			AND A.WE = T.WE

UPDATE #TBL_FINAL
SET COMMENTS = 'Borrowed from ' + CSC_Owner
WHERE CSC_Owner <> CSC_User

UPDATE #TBL_FINAL
SET COMMENTS = 'Unit not used'
WHERE UNIT_USAGE = 0

UPDATE #TBL_FINAL
SET CSC_User = CSC_Owner
WHERE CSC_User IS NULL

UPDATE T
SET T.COMMENTS = 'Loaned To ' + A.CSC_User
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	CSC_Owner
					, CSC_User
					, Res_No
					, WE
			FROM #TBL_FINAL
			WHERE CSC_Owner <> CSC_User
			GROUP BY CSC_Owner
					, CSC_User
					, Res_No
					, WE
			HAVING COUNT(*) > 2
		) A ON A.Res_No = T.Res_No
			AND A.WE = T.WE
WHERE T.CSC_Owner = T.CSC_User

SELECT	Period
		, CSC_Owner
		, CSC_User			
		, Res_No				
		, RES_Name			
		, WE				
		, Service_Week		
		, Service_Date
		, datestr			
		, WO_No
		, Capacity_Day
		, SUM(BOOKED_PROD_Days)			AS BOOKED_PROD_Days	
		, SUM(BOOKED_Capacity_Day)		AS BOOKED_Capacity_Day	
		, SUM(BOOKED_Unit_DayRevenue)	AS BOOKED_Unit_DayRevenue
		--, SUM(DIME_PROD_Days)			AS DIME_PROD_Days		
		--, SUM(DIME_Capacity_Day)		AS DIME_Capacity_Day	
		--, SUM(DIME_Unit_DayRevenue)		AS DIME_Unit_DayRevenue	
		, Region_Name		
		, COMMENTS
		, UNIT_USAGE		
		, CASE @PARM_GROUPBY 
			WHEN 'CSC'	THEN CSC_User
			WHEN 'UNIT'	THEN RES_Name	END AS GROUPBY_1
		, CASE @PARM_GROUPBY 
			WHEN 'CSC'	THEN RES_Name
			WHEN 'UNIT'	THEN CSC_User END AS GROUPBY_2
FROM
(
	SELECT	T.Period
			, T.CSC_Owner
			, T.CSC_User			
			, T.Res_No				
			, T.RES_Name			
			, T.WE				
			, T.Service_Week		
			, T.Service_Date
			, T.datestr			
			, T.WO_No
			, T.Capacity_Day
			, CASE WHEN T.WO_CATEGORY = 'BOOKED'	THEN T.PROD_Days		ELSE 0 END AS BOOKED_PROD_Days		
			, CASE WHEN T.WO_CATEGORY = 'BOOKED'	THEN T.Capacity_Day		ELSE 0 END AS BOOKED_Capacity_Day	
			, CASE WHEN T.WO_CATEGORY = 'BOOKED'	THEN T.Unit_DayRevenue	ELSE 0 END AS BOOKED_Unit_DayRevenue
			--, CASE WHEN T.WO_CATEGORY = 'DIME'		THEN T.PROD_Days		ELSE 0 END AS DIME_PROD_Days		
			--, CASE WHEN T.WO_CATEGORY = 'DIME'		THEN T.Capacity_Day		ELSE 0 END AS DIME_Capacity_Day	
			--, CASE WHEN T.WO_CATEGORY = 'DIME'		THEN T.Unit_DayRevenue	ELSE 0 END AS DIME_Unit_DayRevenue
			, T.Region_Name		
			, T.COMMENTS
			, T.UNIT_USAGE
	FROM #TBL_FINAL T
	--where CSC_Owner = 'Not Assigned'
) X
GROUP BY Period
		, CSC_Owner
		, CSC_User			
		, Res_No				
		, RES_Name			
		, WE				
		, Service_Week		
		, Service_Date
		, datestr			
		, WO_No
		, Capacity_Day
		, Region_Name		
		, COMMENTS
		, UNIT_USAGE
ORDER BY CSC_User
		, Service_Date
		, RES_no