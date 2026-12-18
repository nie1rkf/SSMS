
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_Historical	BIT

SET @PARM_START	= '11/22/2015'
SET @PARM_STOP	= '2/27/2016'
--SET @PARM_STOP	= '12/26/2015'
SET @PARM_Historical	= 1


DECLARE @TBL_ACCT_YR_DATES TABLE
(
	COLUMN_SECTION	INT
	, YR			INT
	, period_no		INT
	, period_start	DATETIME
	, period_stop	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_COLUMN_SECTION') IS NOT NULL
    DROP TABLE #TBL_COLUMN_SECTION

CREATE TABLE #TBL_COLUMN_SECTION
(
	TEST_CATEGORY_SORT	INT
	, TEST_CATEGORY		VARCHAR(20)
	, TEST_DATE			DATETIME
	, WO_No				VARCHAR(20)
	, EMPLOYEE_ID		VARCHAR(25)
)

DECLARE @PARM_START_YR	INT
DECLARE @PARM_STOP_YR	INT

SET @PARM_START_YR = (SELECT CONVERT(INT, RIGHT(period_name, 4))  FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_start = @PARM_START)
SET @PARM_STOP_YR = (SELECT	CONVERT(INT, RIGHT(period_name, 4))  FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_stop = @PARM_STOP)

IF @PARM_START_YR = @PARM_STOP_YR
BEGIN
	INSERT INTO @TBL_ACCT_YR_DATES
		SELECT	2 AS COLUMN_SECTION
				, @PARM_START_YR - 1	AS YR
				, 13 AS period_no
				, (SELECT period_start  FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_no = 1 AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_START_YR - 1)	AS period_start
				, (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_no = 12 AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_START_YR - 1)	AS period_stop

END
ELSE
IF @PARM_START_YR < @PARM_STOP_YR
BEGIN
	INSERT INTO @TBL_ACCT_YR_DATES
		SELECT	2 AS COLUMN_SECTION
				, @PARM_START_YR - 1	AS YR
				, 13 AS period_no
				, (SELECT period_start  FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_no = 1 AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_START_YR - 1)	AS period_start
				, (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_no = 12 AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_START_YR - 1)	AS period_stop
	
		UNION ALL	
		SELECT	2 AS COLUMN_SECTION
				, @PARM_STOP_YR - 1	AS YR
				, 13 AS period_no
				, (SELECT period_start  FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_no = 1 AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_STOP_YR - 1)	AS period_start
				, (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_no = 12 AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_STOP_YR - 1)		AS period_stop
END


DECLARE @PARM_START_LY	DATETIME
DECLARE @PARM_STOP_LY		DATETIME

SET @PARM_START_LY = (SELECT period_start
						FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods 
						WHERE period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START)
							AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_START_YR - 1)
SET @PARM_STOP_LY = (SELECT period_stop
						FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods 
						WHERE period_no = MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)
							AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_STOP_YR - 1)

INSERT INTO @TBL_ACCT_YR_DATES
	SELECT	3 AS COLUMN_SECTION
			, CONVERT(INT, RIGHT(period_name, 4)) AS YR
			, period_no
			, period_start
			, period_stop
	FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods 
	WHERE (period_no >= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_START)
			AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_START_YR - 1)
	UNION ALL
	SELECT	3 AS COLUMN_SECTION
			, CONVERT(INT, RIGHT(period_name, 4))
			, period_no
			, period_start
			, period_stop
	FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods 
	WHERE (period_no <= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)
		AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_STOP_YR - 1)

--SELECT * FROM @TBL_ACCT_YR_DATES

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	YR						INT
	, Period				INT
	, Customer_No			VARCHAR(20)
	, TEST_CATEGORY_SORT	INT
	, TEST_CATEGORY			VARCHAR(20)
	, WO_No_CT				INT
	, No_Scheduled			INT
)

--======================================================================================================
-- COLUMN_SECTION 1
--======================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Start_Date) AS YR
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Start_Date) AS Period
			, WOH.[Customer No_] AS Customer_No
			, CASE WOL.TEST_CATEGORY
				WHEN 'HEARING' THEN 1
				WHEN 'SPIROMETRY' THEN 2
				WHEN 'RESPFIT' THEN 1
				ELSE 9 END AS TEST_CATEGORY_SORT
			, WOL.TEST_CATEGORY	
			, COUNT(WOH.No_) AS WO_No_CT
			, SUM(WOL.No_Scheduled) AS No_Scheduled
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN
			(
				SELECT	WO_No
						, TEST_CATEGORY
						, SUM(No_Scheduled) AS No_Scheduled
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
							, W.[No_ Scheduled] AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0)
						AND TYPE IN ('PANEL')
						AND (T.dp_table = 'HEARING'
							OR T.dp_table = 'SPIROMETRY'
							OR T.dp_table = 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
							, W.[No_ Scheduled] AS No_Scheduled
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 AND W.[No_ Serviced] = 0)
						AND TYPE IN ('TEST')
						AND (T.dp_table = 'HEARING'
							OR T.dp_table = 'SPIROMETRY'
							OR T.dp_table = 'RESPFIT')
				) A
				GROUP BY WO_No
						, TEST_CATEGORY
			) WOL ON WOL.WO_No = WOH.No_
	WHERE S.Service_Start_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		--AND WOH.[Customer No_] = '201413'
	GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Start_Date)
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Start_Date)
			, WOH.[Customer No_]
			, WOL.TEST_CATEGORY	

--select * from #TBL_TEMP

--======================================================================================================
-- COLUMN_SECTION 3
--======================================================================================================
INSERT INTO #TBL_COLUMN_SECTION
	SELECT	1				AS TEST_CATEGORY_SORT
			, 'HEARING'		AS TEST_CATEGORY
			, X.TEST_DATE	AS TEST_DATE
			, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS WO_No
			, X.EMPLOYEE_ID
	FROM dbo.HEARING X
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	WHERE X.TEST_DATE BETWEEN @PARM_START_LY AND @PARM_STOP_LY
		AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)

	UNION ALL
	SELECT	2				AS TEST_CATEGORY_SORT
			, 'SPIROMETRY'	AS TEST_CATEGORY
			, X.TEST_DATE	AS TEST_DATE
			, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS WO_No
			, X.EMPLOYEE_ID
	FROM dbo.SPIROMETRY X
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	WHERE X.TEST_DATE BETWEEN @PARM_START_LY AND @PARM_STOP_LY
		AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)

	UNION ALL
	SELECT	3				AS TEST_CATEGORY_SORT
			, 'RESPFIT'		AS TEST_CATEGORY
			, X.START_DATE	AS TEST_DATE
			, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS WO_No
			, X.EMPLOYEE_ID
	FROM dbo.RESPFIT X
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	WHERE X.START_DATE BETWEEN @PARM_START_LY AND @PARM_STOP_LY
		AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)


SELECT	COLUMN_SECTION
		, COLUMN_HEADING
		, YR
		, Period
		, TEST_CATEGORY
		, WO_No_CT
		, TEST_CT
		, LINE_COLOR
FROM
(
	--======================================================================================================
	-- COLUMN_SECTION 1
	--======================================================================================================
	SELECT	1 AS COLUMN_SECTION
			, 'Forecasted' + CHAR(10) + 'In Navision'AS COLUMN_HEADING
			, YR
			, Period
			, TEST_CATEGORY
			, SUM(WO_No_CT) AS WO_No_CT
			, SUM(No_Scheduled) AS TEST_CT
			, 'Red'		AS LINE_COLOR
	FROM #TBL_TEMP
	GROUP BY YR
			, Period
			, TEST_CATEGORY

	UNION ALL
	--======================================================================================================
	-- COLUMN_SECTION 2
	--======================================================================================================
	SELECT	2 AS COLUMN_SECTION
			, 'Previous Year' + CHAR(10) + 'Same Facilties' + CHAR(10) + 'As Forecasted' AS COLUMN_HEADING
			, YR
			, Period
			, TEST_CATEGORY		AS TEST_CATEGORY
			, COUNT(DISTINCT WO_No) AS WO_No_CT
			, COUNT(EMPLOYEE_ID) AS TEST_CT
			, 'Green'		AS LINE_COLOR
	FROM
	(
		SELECT	1				AS TEST_CATEGORY_SORT
				, 'HEARING'		AS TEST_CATEGORY
				, T1.YR			AS YR
				, T1.Period		AS Period
				, COALESCE(B.WO_No, 'B' + H.BATCH_ID) AS WO_No
				, H.TEST_DATE
				, H.EMPLOYEE_ID
		FROM dbo.HEARING H
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN
				(
					SELECT	DISTINCT T.Customer_No AS ORG9_ID
							, T.YR
							, T.Period
							, D.YR AS LY
							, D.period_start
							, D.period_stop
					FROM #TBL_TEMP T
						INNER JOIN @TBL_ACCT_YR_DATES D ON D.COLUMN_SECTION = 2
														AND D.YR = T.YR - 1
				) T1 ON T1.ORG9_ID =  H.ORG9_ID
		WHERE H.ORG9_ID IN (SELECT DISTINCT Customer_No FROM #TBL_TEMP)
			AND H.TEST_DATE BETWEEN T1.period_start AND T1.period_stop
			AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)

		UNION ALL
		SELECT	2				AS TEST_CATEGORY_SORT
				, 'SPIROMETRY'		AS TEST_CATEGORY
				, T1.YR			AS YR
				, T1.Period		AS Period
				, COALESCE(B.WO_No, 'B' + S.BATCH_ID) AS WO_No
				, S.TEST_DATE
				, S.EMPLOYEE_ID
		FROM dbo.SPIROMETRY S
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = S.BATCH_ID
			INNER JOIN
				(
					SELECT	DISTINCT T.Customer_No AS ORG9_ID
							, T.YR
							, T.Period
							, D.YR AS LY
							, D.period_start
							, D.period_stop
					FROM #TBL_TEMP T
						INNER JOIN @TBL_ACCT_YR_DATES D ON D.COLUMN_SECTION = 2
														AND D.YR = T.YR - 1
				) T1 ON T1.ORG9_ID =  S.ORG9_ID
		WHERE S.ORG9_ID IN (SELECT DISTINCT Customer_No FROM #TBL_TEMP)
			AND S.TEST_DATE BETWEEN T1.period_start AND T1.period_stop
			AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)

		UNION ALL
		SELECT	3				AS TEST_CATEGORY_SORT
				, 'RESPFIT'		AS TEST_CATEGORY
				, T1.YR			AS YR
				, T1.Period		AS Period
				, COALESCE(B.WO_No, 'B' + R.BATCH_ID) AS WO_No
				, R.START_DATE
				, R.EMPLOYEE_ID
		FROM dbo.RESPFIT R
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
			INNER JOIN
				(
					SELECT	DISTINCT T.Customer_No AS ORG9_ID
							, T.YR
							, T.Period
							, D.YR AS LY
							, D.period_start
							, D.period_stop
					FROM #TBL_TEMP T
						INNER JOIN @TBL_ACCT_YR_DATES D ON D.COLUMN_SECTION = 2
														AND D.YR = T.YR - 1
				) T1 ON T1.ORG9_ID =  R.ORG9_ID
		WHERE R.ORG9_ID IN (SELECT DISTINCT Customer_No FROM #TBL_TEMP)
			AND R.START_DATE BETWEEN T1.period_start AND T1.period_stop
			AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)

	) X
	GROUP BY YR
			, Period
			, TEST_CATEGORY

	UNION ALL
	--======================================================================================================
	-- COLUMN_SECTION 3
	--======================================================================================================
	SELECT	3 AS COLUMN_SECTION
			, 'Total Tests' + CHAR(10) + 'Same Period' + CHAR(10) + 'Last Year' AS COLUMN_HEADING
			, D.YR + 1 AS YR
			, D.period_no AS Period
			, T.TEST_CATEGORY		AS TEST_CATEGORY
			, COUNT(DISTINCT T.WO_No) AS WO_No_CT
			, COUNT(T.EMPLOYEE_ID) AS TEST_CT
			, 'MidnightBlue'		AS LINE_COLOR
	FROM #TBL_COLUMN_SECTION T
		INNER JOIN @TBL_ACCT_YR_DATES D ON D.COLUMN_SECTION = 3
										AND TEST_DATE BETWEEN D.period_start AND D.period_stop
	GROUP BY D.YR
			, D.period_no
			, T.TEST_CATEGORY

) X
--ORDER BY