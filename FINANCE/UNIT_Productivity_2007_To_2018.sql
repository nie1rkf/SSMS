DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START =   '1/1/2018'
SET @PARM_STOP	= '12/31/2018'
--select @PARM_START, @PARM_STOP

IF OBJECT_ID('tempdb..#TBL_RES_NO') IS NOT NULL
    DROP TABLE #TBL_RES_NO

CREATE TABLE #TBL_RES_NO
(
	PeriodYr				INT
	, Period				VARCHAR(25)
	, WE					DATETIME
	, Unit_No				VARCHAR(25)
	, Unit_Resource_Group	VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_RSE') IS NOT NULL
    DROP TABLE #TBL_RSE

CREATE TABLE #TBL_RSE
(
	Period		VARCHAR(25)
	, WE		DATETIME
	, CSC		VARCHAR(65)
	, Unit_No	VARCHAR(20)
	, Unit_Resource_Group	VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period		VARCHAR(25)
	, CSC_Owner	VARCHAR(65)
	, WE		DATETIME
	, Unit_No	VARCHAR(20)
	, Unit_Resource_Group	VARCHAR(20)
	, OHS_Tech	VARCHAR(800)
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
	SELECT	DATEADD(DAY, - (DATEPART(WEEKDAY, @PARM_START) -1), @PARM_START) AS WE
	UNION ALL
	SELECT	DATEADD(DAY, 7, WE) AS WE
    FROM CTE
    WHERE WE < DATEADD(DAY, -7, @PARM_STOP)
)

--============================================================================================================
-- Create temp table with all the Fixed Assets (UNITS) with in the parameter date range
--============================================================================================================
INSERT INTO #TBL_RES_NO
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(CTE.WE) AS PeriodYr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(CTE.WE) AS Period
			, CTE.WE
			, T.Unit_No
			, T.Unit_Resource_Group
	FROM
	(
		SELECT	No_ AS Unit_No
				, [Resource Group No_] AS Unit_Resource_Group
		FROM dbo.[Examinetics$Fixed Asset]
		WHERE Blocked = 0
			AND Inactive = 0
			AND [Resource Type] = 2
			AND [Resource Group No_] IN ('4-MAN UNIT', '8-MAN UNIT', 'MMP-UNIT')
	) T
		CROSS JOIN CTE

--SELECT * FROM #TBL_RES_NO

--INSERT INTO #TBL_RSE

SELECT	T.PeriodYr
		, T.Period
		, T.WE
		, T.Unit_No
		, T.Unit_Resource_Group
		, SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WO_No)) AS PROD_Days
FROM #TBL_RES_NO T
	INNER JOIN
		(
			SELECT	DISTINCT [Work Order No_] AS WO_No
					, No_ AS  Unit_No
					, DATEADD(DAY, - (DATEPART(WEEKDAY, [Date]) -1), [Date]) AS WE
			FROM dbo.[Examinetics$Resource Schedule Entry]
			WHERE Type = 2
				AND No_ <> ''
				AND Purpose = 'SHIFT'
				AND [Date] <> '1753-01-01 00:00:00.000'
		) RSE ON RSE.WE = T.WE
			AND RSE.Unit_No = T.Unit_No COLLATE Latin1_General_100_CI_AS
GROUP BY T.PeriodYr
		, T.Period
		, T.WE
		, T.Unit_No
		, T.Unit_Resource_Group
ORDER BY T.WE, T.Unit_No
/*
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriod(WE) AS Period
			, WE
			, CSC
			, Unit_No
			, Unit_Resource_Group
			, OHS_Tech
			, SUM(PROD_Days) AS PROD_Days
	FROM
	(
		SELECT	DATEADD(d, - (DATEPART(dw, S.Service_Date) -1), S.Service_Date) AS WE
				, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)	/ COALESCE(RSE.Unit_CT, 1) AS PROD_Days
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	B.[Work Order No_] AS WO_No
							
							, B.No_ AS  Unit_No
					FROM dbo.[Examinetics$Resource Schedule Entry] B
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
			, Unit_Resource_Group
			, OHS_Tech
*/