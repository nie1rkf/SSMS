DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_Plan	VARCHAR(20)
DECLARE @PARM_AA	VARCHAR(65)
DECLARE @PARM_RES	VARCHAR(30)

SET @PARM_START	= '10/25/2015'
SET @PARM_STOP	= '11/21/2015'
SET @PARM_Plan	= 'PLAN'
SET @PARM_AA	= 'ALL'
--SET @PARM_RES	= 'UN10046'

IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	RES_No			VARCHAR(25)
	, Service_Date	DATETIME
	, AA_Owner		VARCHAR(65)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Res_No			VARCHAR(30)
	, RES_Name		VARCHAR(30)
	, WE			DATETIME
	, Service_Date	DATETIME
	, datestr		VARCHAR(10)
	, Service_Week	INT
	, WO_No			VARCHAR(20)
	, Purpose		VARCHAR(20)
	, PROD_Hours	DEC(38,2)
	, NonPROD_Hours	DEC(38,2)
	, Total_Hours	DEC(38,2)
	, NonCAP_Hours	DEC(38,2)
	, AA_Owner		VARCHAR(65)
	, AA_User		VARCHAR(65)
	, COMMENTS		VARCHAR(250)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Res_No					VARCHAR(30)
	, RES_Name				VARCHAR(30)
	, WE					DATETIME
	, Service_Date			DATETIME
	, datestr				VARCHAR(10)
	, Service_Week			INT
	, WO_No					VARCHAR(20)
	, PROD_Hours			DEC(10,2)
	, NonPROD_Hours			DEC(10,2)
	, Total_Hours			DEC(10,2)
	, PROD_Days				DEC(10,2)
	, CAP_Days				DEC(10,2)
	, NonCAP_Hours			DEC(10,2)
	, NonCAP_Days			DEC(10,2)
	, Workdays				INT
	, Capacity_Day			INT
	, Unit_DayRevenue		DEC(10,2)
	, AA_Owner				VARCHAR(65)
	, AA_User				VARCHAR(65)
	, Region_Name			VARCHAR(30)
	, Region_Productivity	DEC(10,2)
	, COMMENTS				VARCHAR(250)
	, UNIT_USAGE			INT
)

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

INSERT INTO #TBL_RES_NO
	SELECT	T.RES_No
			, T.Service_Date
			, COALESCE(A1.AA, A2.AA, 'Not Assigned') AS AA_Owner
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
		) FA
			CROSS JOIN CTE
	) T
		LEFT OUTER JOIN
			(
				SELECT [owner] AS AA
						, B.RES_No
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
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT resource_no AS RES_No
						, [owner] AS AA
						, from_date
						, to_date
				FROM EXAM_PROD.dbo.[Examinetics$Resource Exception]
				WHERE res_type = 'UNIT'
					AND from_date <= @PARM_START
					AND (NULLIF(to_date, '1/1/1753') IS NULL OR to_date > @PARM_STOP)
			) A2 ON A2.RES_No = T.RES_No
	--WHERE (T.RES_No = @PARM_RES OR @PARM_RES IS NULL)

--SELECT * FROM #TBL_RES_NO ORDER BY RES_No

INSERT INTO #TBL_TEMP
	SELECT	RSE.Res_no
			, COALESCE('NUT (' + R.Name + ')',  RSE.Res_no) AS RES_Name
			, DATEADD(d, - (DATEPART(dw, RSE.Date) -1), RSE.Date) AS WE
			, RSE.Date AS Service_Date
			, LEFT(CONVERT(VARCHAR(20), RSE.Date, 1), 5 ) AS datestr
			, DATEPART(wk, RSE.Date) AS Service_Week
			, RSE.WO_no AS WO_No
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
			--, AA1.AA AS AA_User
			, FA.AA_Owner
			, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN FA.AA_Owner COLLATE SQL_Latin1_General_CP1_CI_AS ELSE WOH.[Account Administrator] END AS AA_User
			, CASE WHEN RSE.Purpose IN ('MAINTENANCE', 'DOWN') THEN 'In For Planned Maintenance' END AS COMMENTS
	FROM EXAM_PROD.dbo.uv_SQL_RSE RSE
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ =  RSE.WO_no
		INNER JOIN #TBL_RES_NO FA ON FA.RES_No = RSE.Res_no COLLATE SQL_Latin1_General_CP1_CI_AS
								AND FA.Service_Date = RSE.Date
		--LEFT OUTER JOIN
		--	(
		--		SELECT	DISTINCT RSE.No_ AS Res_no
		--				, YEAR(RSE.Date) AS Service_Year
		--				, DATEPART(wk, RSE.Date) AS Service_Week
		--				, WOH.No_ AS WO_No
		--				, WOH.[Account Administrator] AS AA
		--		FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE 
		--			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = RSE.[Work Order No_]
		--		WHERE (RSE.Type = 2 OR (RSE.Type = 1 and WOH.NUT_program = 1))
		--			AND RSE.Purpose = 'SHIFT'
		--	) AA1 ON AA1.Res_no = RSE.Res_no
		--		AND AA1.WO_No = RSE.WO_no
		--		AND AA1.Service_Week = DATEPART(wk, RSE.Date)
		--		AND AA1.Service_Year = YEAR(RSE.Date)
		LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Resource] R ON R.No_ = RSE.Res_no
	WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
		AND (RSE.Type = 2 OR (RSE.Type = 1 and WOH.NUT_program = 1))
		AND RSE.Res_no <> ''
		AND	((WOH.service_type = 'AUDIO'
				AND WOH.[Account Administrator] <> 'MTROIANO'
				AND WOH.Verbal <> 0)
			OR WOH.BoundRes <> '')
		--AND (RSE.Res_no = @PARM_RES OR @PARM_RES IS NULL)

INSERT INTO #TBL_TEMP
	SELECT	FA.Res_No			
			, FA.Res_No AS RES_Name		
			, DATEADD(d, - (DATEPART(dw, FA.Service_Date) -1), FA.Service_Date) AS WE
			, FA.Service_Date	
			, LEFT(CONVERT(VARCHAR(20), FA.Service_Date, 1), 5 ) AS datestr
			, DATEPART(wk, FA.Service_Date) AS Service_Week
			, NULL AS WO_No			
			, NULL AS Purpose		
			, 0 AS PROD_Hours	
			, 0 AS NonPROD_Hours	
			, 0 AS Total_Hours	
			, 0 AS NonCAP_Hours	
			--, COALESCE(AA1.AA, AA2.AA, 'Not Assigned') AS AA
			, FA.AA_Owner
			, NULL AS AA_User
			, NULL AS COMMENTS
	FROM #TBL_RES_NO FA
		LEFT OUTER JOIN #TBL_TEMP T ON T.Res_No = FA.RES_No
									AND T.Service_Date = FA.Service_Date
		--LEFT OUTER JOIN
		--	(
		--		SELECT	owner	AS AA
		--				, resource_no AS Res_No
		--		FROM EXAM_PROD.dbo.[Examinetics$Resource Exception]
		--		WHERE res_type = 'UNIT'
		--			AND from_date <= @PARM_START
		--			AND (NULLIF(to_date, '1/1/1753') IS NULL OR to_date > @PARM_STOP)
		--	) AA1 ON AA1.Res_No = FA.RES_No COLLATE SQL_Latin1_General_CP1_CI_AS
		--LEFT OUTER JOIN
		--	(
		--		SELECT	RR.target AS Res_No
		--				, MAX(RM.owner) AS AA
		--		FROM EXAM_PROD.dbo.Examinetics$region_mgmt RM
		--		INNER JOIN EXAM_PROD.dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
		--		WHERE RM.date_start <= @PARM_START
		--			AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
		--			AND RR.type = 'UNIT'
		--			AND RR.[rule] IN ('=', ':=') 
		--		GROUP BY RR.target
		--	) AA2 ON AA2.Res_No = FA.RES_No COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE T.Res_No IS NULL

--SELECT * FROM #TBL_TEMP where AA_Owner<> AA_User

INSERT INTO #TBL_FINAL
	SELECT	Res_No
			, RES_Name
			, WE
			, Service_Date
			, datestr
			, Service_Week
			, WO_No
			, PROD_Hours
			, NonPROD_Hours
			, Total_Hours
			, PROD_Days	
			
			, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) IS NULL
					THEN dbo.uf_NAV_RSE_ShiftSize(Total_Hours, NULL, 1) 
					ELSE 0 END AS CAP_Days

			, NonCAP_Hours
			, NonCAP_Days
			
			, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) IS NULL
					THEN dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(dw, Service_Date) -1), Service_Date), DATEADD(d, 6, DATEADD(d, - (DATEPART(dw, Service_Date) -1), Service_Date)), 'FULL')
					ELSE 0 END AS Workdays

			, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) IS NULL
					THEN dbo.uf_NAV_DateDays(Service_Date, Service_Date, 'FULL')
					ELSE 0 END AS Capacity_Day
			
			, CASE	WHEN LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) <> Service_Date OR LEAD(Service_Date) OVER (PARTITION BY Res_no ORDER BY Service_Date, Total_Hours) IS NULL
					THEN dbo.uf_NAV_RSE_Revenue(Res_no, NULL, Service_Date, Service_Date)
					ELSE 0 END AS Unit_DayRevenue
			, AA_Owner
			, AA_User
			, Region_Name
			, Region_Productivity
			, COMMENTS
			, 1 AS UNIT_USAGE
	FROM
	(
		SELECT	Res_No
				, RES_Name
				, WE
				, Service_Date
				, datestr
				, Service_Week
				, WO_No
				, SUM(PROD_Hours)		AS PROD_Hours
				, SUM(NonPROD_Hours)	AS NonPROD_Hours
				, SUM(Total_Hours)		AS Total_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(PROD_Hours), WO_No, 0) AS PROD_Days	-- 1 sec
				, SUM(NonCAP_Hours)		AS NonCAP_Hours
				, dbo.uf_NAV_RSE_ShiftSize(SUM(NonCAP_Hours), NULL, 2) AS NonCAP_Days	-- 0 secs
				, AA_Owner
				, AA_User
				, dbo.uf_NAV_RSE_Region(NULL, RES_no, Service_Date, 'NAME') AS Region_Name
				, CONVERT(DEC(10,2), dbo.uf_NAV_RSE_Region(NULL, RES_no, Service_Date, 'PROD')) AS Region_Productivity
				, COMMENTS
		FROM #TBL_TEMP
		GROUP BY Res_No
				, RES_Name
				, Service_Date
				, datestr
				, Service_Week
				, WE
				, WO_No
				, AA_Owner
				, AA_User
				, COMMENTS
	) R
	WHERE (@PARM_AA = 'ALL' OR AA_User = @PARM_AA)
		--AND WE = '2015-10-25 00:00:00.000'

UPDATE #TBL_FINAL
SET COMMENTS = 'Unit Borrowed from ' + AA_Owner
WHERE AA_Owner <> AA_User

UPDATE #TBL_FINAL
SET AA_User = AA_Owner
WHERE AA_User IS NULL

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

SELECT *
FROM #TBL_FINAL

ORDER BY AA_Owner
		, RES_no
		, service_date
