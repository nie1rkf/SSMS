DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_CURRENT	VARCHAR(20)

SET @PARM_START	= '3/30/2014'
--SET	@PARM_STOP	= '8/23/2014'
SET	@PARM_STOP	= '6/28/2014'
SET @PARM_CURRENT = 'NAVISION'
--SET @PARM_CURRENT = 'DATAPIPE'

DECLARE @TBL_PERIODS TABLE
(
	period_no		INT
	, YR			INT
	, period_start	DATETIME
	, period_stop	DATETIME
	, period_name	VARCHAR(50)
)

DECLARE @TBL_DATES TABLE
(
	period_no		INT
	, YR			INT
	, period_start	DATETIME
	, period_stop	DATETIME
	, period_name	VARCHAR(50)
)

DECLARE @TBL_PANELS TABLE
(
	panel_no		VARCHAR(20)
	, TEST_CATEGORY	VARCHAR(50)
	, test_name		VARCHAR(200)
)

DECLARE @TBL_TEMP TABLE
(
	TEST_CATEGORY	VARCHAR(50)
	, YR			INT
	, PERIOD_NO		INT
	, Source_Type	VARCHAR(20)
	, ORG2_CT		INT
	, ORG9_CT		INT
	, TEST_CT		INT
)

------------------------------------------------------------------
-- Create dates for the previous years periods
------------------------------------------------------------------
INSERT INTO @TBL_PERIODS
	SELECT	period_no
			, CONVERT(INT, RIGHT(period_name, 4)) AS YR
			, period_start
			, period_stop
			, period_name
	FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
	WHERE period_no BETWEEN [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](@PARM_START) AND [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](@PARM_STOP)
		AND YEAR(period_start) BETWEEN YEAR(@PARM_START) - 3 AND YEAR(@PARM_START)

-- SELECT * FROM @TBL_PERIODS

IF @PARM_CURRENT = 'NAVISION'
BEGIN
	;WITH CTE
	AS
	(
		SELECT	period_no
				, YR
				, period_start
				, period_stop
				, period_name
		FROM @TBL_PERIODS
		WHERE YR < (SELECT TOP 1 YR FROM @TBL_PERIODS ORDER BY YR DESC)

		UNION ALL
		SELECT	period_no
				, YR
				, DATEADD(d, 1, period_start)
				, period_stop
				, period_name
		FROM CTE
		WHERE period_start < period_stop

	)
	INSERT INTO @TBL_DATES
		SELECT * FROM CTE ORDER BY period_start

------------------------------------------------------------------
-- Create CTE_PANELS for use in forecasting from Navision
------------------------------------------------------------------
;WITH CTE_PANELS
AS
(
	SELECT 0 AS stpos, panel_no, description, CHARINDEX(',', description) AS endpos
	FROM EXAM_PROD.dbo.Examinetics$panel P

	UNION ALL
	SELECT endpos + 1, panel_no, description, CHARINDEX(',', description, endpos + 1)
	FROM CTE_PANELS
	WHERE endpos > 0
)
INSERT INTO @TBL_PANELS
	SELECT	panel_no
			--, NULL AS TEST_CATEGORY
			, CASE WHEN test_name LIKE '%Audio%' THEN 'HEARING'
				WHEN test_name LIKE '%PFT%' OR panel_no = '1650' THEN 'SPIROMETRY'
				WHEN test_name LIKE '%QNFT%'
					OR	test_name LIKE '%QLFT%'
					OR	test_name LIKE '%RC%'
					OR	test_name LIKE '%Qual%'
					OR	test_name LIKE '%Qual Fit%'
					OR	test_name LIKE '%QualFT%'
					OR	test_name LIKE '%QuanFT%'
					OR	test_name LIKE '%RespCLR%'
					OR	test_name LIKE '%RFIT%' 
					OR	test_name LIKE '%Resp%' 
					OR	(panel_no IN ('00201', '300057') AND test_name LIKE '%Respirator%') THEN 'RESPFIT'
 				ELSE 'MMP' END AS TEST_CATEGORY
			, test_name
	FROM
	(
		SELECT	panel_no
				, LTRIM(RTRIM(SUBSTRING(description, stpos, COALESCE(NULLIF(endpos, 0),LEN(description) + 1) - stpos))) AS test_name
		FROM CTE_PANELS
	) T

--SELECT * FROM @TBL_PANELS

END
ELSE
IF @PARM_CURRENT = 'DATAPIPE'
BEGIN
	;WITH CTE
	AS
	(
		SELECT	period_no
				, YR
				, period_start
				, period_stop
				, period_name
		FROM @TBL_PERIODS

		UNION ALL
		SELECT	period_no
				, YR
				, DATEADD(d, 1, period_start)
				, period_stop
				, period_name
		FROM CTE
		WHERE period_start < period_stop

	)
	INSERT INTO @TBL_DATES
		SELECT * FROM CTE ORDER BY period_start
END

--SELECT * FROM @TBL_DATES

------------------------------------------------------------------
-- Current Data from DataPipe
------------------------------------------------------------------
INSERT INTO @TBL_TEMP
	SELECT	TEST_CATEGORY
			, YR
			, PERIOD_NO
			, Source_Type
			, COUNT(DISTINCT ORG2_ID) AS ORG2_CT
			, COUNT(DISTINCT ORG9_ID) AS ORG9_CT
			, COUNT(EMPLOYEE_ID) AS TEST_CT
	FROM
	(
		SELECT	T.TEST_CATEGORY
				, T.YR
				, T.period_no
				, CASE WHEN T.Source_Type = 'UNIT' THEN 'UNIT' ELSE 'KEYED' END AS Source_Type
				, T.ORG2_ID
				, T.ORG9_ID
				, T.EMPLOYEE_ID
		FROM
		(
			SELECT	'HEARING' AS TEST_CATEGORY		, D.YR, D.period_no, B.Source_Type, ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.HEARING X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'RESPFIT' AS TEST_CATEGORY		, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.RESPFIT X
				INNER JOIN @TBL_DATES D ON D.period_start = X.START_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'SPIROMETRY' AS TEST_CATEGORY	, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.SPIROMETRY X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		) T

		UNION ALL
		SELECT	'MMP' AS TEST_CATEGORY
				, YR
				, period_no
				, CASE WHEN Source_Type = 'UNIT' THEN 'UNIT' ELSE 'KEYED' END AS Source_Type
				, ORG2_ID
				, ORG9_ID
				, EMPLOYEE_ID
		FROM
		(
			SELECT	'BLOOD' AS TEST_CATEGORY		, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.BLOODSAMPLE X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'CVISIT' AS TEST_CATEGORY		, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.CVISIT X
				INNER JOIN @TBL_DATES D ON D.period_start = X.VISIT_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'ECG' AS TEST_CATEGORY			, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.BLOODSAMPLE X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'CLEARANCE' AS TEST_CATEGORY	, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.EXM_Clearance X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'ILOX' AS TEST_CATEGORY			, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.ILOX X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'URINE' AS TEST_CATEGORY		, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.URINESAMPLE X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'VISION' AS TEST_CATEGORY		, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.VISION X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

			UNION ALL
			SELECT	'XRAY' AS TEST_CATEGORY			, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
			FROM dbo.XRAY X
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		) MMP
	) F
	GROUP BY TEST_CATEGORY
			, YR
			, PERIOD_NO
			, Source_Type

------------------------------------------------------------------
-- Forecast Data from Navision
------------------------------------------------------------------
IF @PARM_CURRENT = 'NAVISION'
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	'HEARING' AS TEST_CATEGORY
				, YR
				, PERIOD
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	CASE WHEN WOH.Lost <> 0 THEN 'LOST'
						WHEN WOH.Closed <> 0 THEN 'CLOSED'
						WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
						WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
						WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
						WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
						WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
					/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
						WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
						ELSE 'OPEN' END AS WO_status
				, C.[Company No_] AS COMPANY_NO
				, WOH.[Customer No_] AS CUSTOMER_NO
				, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'UNIT' ELSE 'KEYED' END AS Source_Type
				, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
				, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD
				, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'HEARING' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY PERIOD
				, YR
				, Source_Type

		UNION ALL
		SELECT	'SPIROMETRY' AS TEST_CATEGORY
				, YR
				, PERIOD
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	CASE WHEN WOH.Lost <> 0 THEN 'LOST'
						WHEN WOH.Closed <> 0 THEN 'CLOSED'
						WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
						WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
						WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
						WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
						WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
					/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
						WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
						ELSE 'OPEN' END AS WO_status
				, C.[Company No_] AS COMPANY_NO
				, WOH.[Customer No_] AS CUSTOMER_NO
				, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'UNIT' ELSE 'KEYED' END AS Source_Type
				, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
				, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD
				, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'SPIROMETRY' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY PERIOD
				, YR
				, Source_Type

		UNION ALL
		SELECT	'RESPFIT' AS TEST_CATEGORY
				, YR
				, PERIOD
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	CASE WHEN WOH.Lost <> 0 THEN 'LOST'
						WHEN WOH.Closed <> 0 THEN 'CLOSED'
						WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
						WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
						WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
						WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
						WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
					/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
						WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
						ELSE 'OPEN' END AS WO_status
				, C.[Company No_] AS COMPANY_NO
				, WOH.[Customer No_] AS CUSTOMER_NO
				, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'UNIT' ELSE 'KEYED' END AS Source_Type
				, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
				, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD
				, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'RESPFIT' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY PERIOD
				, YR
				, Source_Type

		UNION ALL
		SELECT	'MMP' AS TEST_CATEGORY
				, YR
				, PERIOD
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	CASE WHEN WOH.Lost <> 0 THEN 'LOST'
						WHEN WOH.Closed <> 0 THEN 'CLOSED'
						WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
						WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
						WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
						WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
						WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
					/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
						WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
						ELSE 'OPEN' END AS WO_status
				, C.[Company No_] AS COMPANY_NO
				, WOH.[Customer No_] AS CUSTOMER_NO
				, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'UNIT' ELSE 'KEYED' END AS Source_Type
				, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
				, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD
				, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'MMP' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY PERIOD
				, YR
				, Source_Type
END

SELECT * FROM @TBL_TEMP order by Source_Type, TEST_CATEGORY, PERIOD_NO, yr
