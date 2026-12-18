
DECLARE @PARM_PERIOD	VARCHAR(31)
SET @PARM_PERIOD = 'Period 9 2017'
--SET @PARM_PERIOD = 'Period 5 2017'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
--select @PARM_START, @PARM_STOP

IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	Unit_No			VARCHAR(25)
	, Period		VARCHAR(25)
	, WE			DATETIME
	, Region_Name	VARCHAR(30)
	, CSC_Owner		VARCHAR(65)
)

IF OBJECT_ID('tempdb..#TBL_RSE') IS NOT NULL
    DROP TABLE #TBL_RSE

CREATE TABLE #TBL_RSE
(
	Period		VARCHAR(25)
	, WE		DATETIME
	, CSC		VARCHAR(65)
	, Unit_No	VARCHAR(20)
	, PROD_Days	DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period		VARCHAR(25)
	, CSC_Owner	VARCHAR(65)
	, WE		DATETIME
	, Unit_No	VARCHAR(20)
	, WE_Str	VARCHAR(5)
	, CSC_User	VARCHAR(65)
	, PROD_Days	DEC(10,2)
)

--============================================================================================================
-- Create CTE with all the dates within the parameter date range
--============================================================================================================
;WITH CTE
AS
(
	SELECT	CONVERT(DATETIME, @PARM_START) AS WE

	UNION ALL
	SELECT	DATEADD(DAY, 7, WE) AS WE
    FROM CTE
    WHERE WE < DATEADD(DAY, -7, @PARM_STOP)
)

--============================================================================================================
-- Create temp table with all the Fixed Assets (UNITS) with in the parameter date range
--============================================================================================================
INSERT INTO #TBL_RES_NO
	SELECT	T.Unit_No
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(T.WE) AS Period
			, T.WE
			, COALESCE(A1.Region_Name, 'Not Assigned') AS Region_Name
			, COALESCE(A1.CSC, 'Not Assigned') AS CSC_Owner
	FROM
	(
		SELECT	FA.Unit_No
				, CTE.WE
		FROM
		(
			SELECT	No_ AS Unit_No, *
			FROM dbo.[Examinetics$Fixed Asset]
			WHERE Blocked = 0
				AND Inactive = 0
				AND [Resource Type] = 2
				AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT', 'MMP-UNIT')
		) FA
			CROSS JOIN CTE
	) T
		LEFT OUTER JOIN
			(
				SELECT B.Unit_No
						, A.name AS Region_Name
						, [owner] AS CSC
						, A.date_start
						, A.date_stop
				FROM dbo.[Examinetics$region_mgmt] A
					INNER JOIN
						(
							SELECT	RR.target	AS Unit_No
									, MIN(RM.region_no) AS Region_No
									, MAX(RM.productivity) AS MAX_Productivity
							FROM dbo.Examinetics$region_mgmt RM
								INNER JOIN dbo.Examinetics$region_rule RR ON RR.region_no = RM.region_no
							WHERE RM.date_start <= @PARM_START
								AND (NULLIF(RM.date_stop, '1/1/1753') IS NULL OR RM.date_stop > @PARM_STOP)
								AND RR.type = 'UNIT'
							GROUP BY RR.target
						) B ON B.Region_No = A.region_no
			) A1 ON A1.Unit_No = T.Unit_No

	--	SELECT * FROM #TBL_RES_NO WHERE Unit_No = 'UN10007'

INSERT INTO #TBL_RSE
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(WE) AS Period
			, WE
			, CSC
			, Unit_No
			, SUM(PROD_Days) AS PROD_Days
	FROM
	(
		SELECT	DATEADD(d, - (DATEPART(dw, S.Service_Date) -1), S.Service_Date) AS WE
				, WOH.[Account Administrator] AS CSC
				, CASE WHEN RSE.Unit_No IS NULL THEN
					CASE WHEN WOH.NUT_program = 1 THEN 'NUT' ELSE 'Unassign' END 
						ELSE RSE.Unit_No END Unit_No
				, WOH.NUT_program
				, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)	/ COALESCE(RSE.Unit_CT, 1) AS PROD_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	DISTINCT B.[Work Order No_] AS WO_No
							, B.No_ AS  Unit_No
							, A.Unit_CT
					FROM dbo.[Examinetics$Resource Schedule Entry] B
						INNER JOIN 
							(
								SELECT	[Work Order No_] AS WO_No
										, COUNT(DISTINCT No_) AS Unit_CT
								FROM dbo.[Examinetics$Resource Schedule Entry]
								WHERE Type = 2
									AND No_ <> ''
									AND Purpose = 'SHIFT'
								GROUP BY [Work Order No_]
							) A ON A.WO_No = B.[Work Order No_]
					WHERE B.Type = 2
						AND B.No_ <> ''
						AND B.Purpose = 'SHIFT'
				) RSE ON RSE.WO_No = WOH.No_
		WHERE S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND WOH.service_type IN ('AUDIO', 'MMP')
	) B
	GROUP BY WE
			, CSC
			, Unit_No

--SELECT * FROM #TBL_RSE 

INSERT INTO #TBL_FINAL
	SELECT Period		
		   , CSC_Owner
		   , WE		
		   , Unit_No	
		   , WE_Str	
		   , COALESCE(CSC_User, CSC_Owner) AS CSC_User
		   , PROD_Days
	FROM
	(
		SELECT	COALESCE(MIS_Reports.dbo.uf_NAV_AccountingPeriod(FA.WE), T.Period) AS Period
				, CASE WHEN FA.CSC_Owner IS NOT NULL THEN
					CASE WHEN CHARINDEX('.', FA.CSC_Owner) > 0 THEN LEFT(FA.CSC_Owner, CHARINDEX('.', FA.CSC_Owner) - 1) ELSE FA.CSC_Owner END ELSE
						CASE WHEN CHARINDEX('.', T.CSC) > 0 THEN LEFT(T.CSC, CHARINDEX('.', T.CSC) - 1) ELSE COALESCE(FA.CSC_Owner, T.CSC) END END CSC_Owner
				, COALESCE(FA.WE, T.WE) AS WE
				, COALESCE(FA.Unit_No, T.Unit_No) AS Unit_No
				, LEFT(CONVERT(VARCHAR(20), COALESCE(FA.WE, T.WE), 1), 5 ) AS WE_Str
				, STUFF(
						(	SELECT ',' + CASE WHEN CHARINDEX('.', CSC) > 0 THEN LEFT(CSC, CHARINDEX('.', CSC) - 1) ELSE CSC END
							FROM #TBL_RSE 
							WHERE Unit_No = FA.Unit_No 
								AND WE = COALESCE(FA.WE, T.WE)
							FOR XML PATH('')),1,1,''
						) AS CSC_User
				, COALESCE(SUM(T.PROD_Days),0) AS PROD_Days
		FROM #TBL_RES_NO FA
			FULL JOIN #TBL_RSE T ON T.Unit_No = FA.Unit_No COLLATE SQL_Latin1_General_CP1_CI_AS
									AND T.WE = FA.WE
		GROUP BY COALESCE(MIS_Reports.dbo.uf_NAV_AccountingPeriod(FA.WE), T.Period)
				, COALESCE(FA.Unit_No, T.Unit_No)
				, COALESCE(FA.WE, T.WE)
				, LEFT(CONVERT(VARCHAR(20), FA.WE, 1), 5 )
				, FA.Unit_No
				, FA.WE
				, FA.CSC_Owner
				, T.CSC
		HAVING COALESCE(SUM(T.PROD_Days),0) > 0
	) X

--select * from #TBL_FINAL

UPDATE F
SET F.CSC_User = Z.CSC_User
FROM #TBL_FINAL F
	INNER JOIN
		(
			SELECT	Unit_No	
					, WE		
					, (	SELECT TOP 1 [Work Order No_]
						FROM dbo.[Examinetics$Resource Schedule Entry] A
							INNER JOIN dbo.uv_WO_Status S ON S.WO_No = A.[Work Order No_]
						WHERE No_ = X.Unit_No COLLATE SQL_Latin1_General_CP1_CI_AS
							AND DATEADD(d, - (DATEPART(dw, COALESCE(NULLIF(S.Service_Date, '1/1/1753'), '1/1/1900')) -1), COALESCE(NULLIF(S.Service_Date, '1/1/1753'), '1/1/1900')) = X.LAST_WE
							AND Type = 2
							AND No_ <> ''
							AND Purpose = 'SHIFT'
						) + '-' + CONVERT(VARCHAR(10), LAST_WE, 101) AS CSC_User 
			FROM
			(
				SELECT	T.Period		
						, T.CSC_Owner
						, T.Unit_No	
						, T.WE		
						, T.WE_Str	
						, T.PROD_Days
						,	(	SELECT MAX(WE) AS WE
								FROM
								(
									SELECT DATEADD(d, - (DATEPART(dw, COALESCE(NULLIF(S.Service_Date, '1/1/1753'), '1/1/1900')) -1), COALESCE(NULLIF(S.Service_Date, '1/1/1753'), '1/1/1900')) AS WE
									FROM dbo.[Examinetics$Resource Schedule Entry] A
										INNER JOIN dbo.uv_WO_Status S ON S.WO_No = A.[Work Order No_]
									WHERE No_ = T.Unit_No COLLATE SQL_Latin1_General_CP1_CI_AS
										AND DATEADD(d, - (DATEPART(dw, COALESCE(NULLIF(S.Service_Date, '1/1/1753'), '1/1/1900')) -1), COALESCE(NULLIF(S.Service_Date, '1/1/1753'), '1/1/1900')) < T.WE
										AND Type = 2
										AND No_ <> ''
										AND Purpose = 'SHIFT'
								) A
							) AS LAST_WE
						, RSE.WE AS RSE_WE
				FROM #TBL_FINAL T
					INNER JOIN 
						(
							SELECT	DISTINCT No_ AS Unit_No
									, DATEADD(d, - (DATEPART(dw, [Date]) -1), Date) AS WE
							FROM dbo.[Examinetics$Resource Schedule Entry]
							WHERE Type = 2
								AND No_ <> ''
								AND Purpose = 'SHIFT'
						) RSE ON RSE.Unit_No = T.Unit_No COLLATE SQL_Latin1_General_CP1_CI_AS
								AND RSE.WE < T.WE
				WHERE T.PROD_Days = 0
			) X
			WHERE X.RSE_WE = X.LAST_WE
	) Z ON Z.Unit_No = F.Unit_No
		AND Z.WE = F.WE

SELECT *
FROM #TBL_FINAL
where CSC_User = 'RANDI'
ORDER BY CSC_Owner
		, Unit_No
		, WE

