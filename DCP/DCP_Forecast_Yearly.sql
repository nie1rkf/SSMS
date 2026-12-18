DECLARE @PARM_YEAR		INT
DECLARE @PARM_CURRENT	VARCHAR(20)
DECLARE @PARM_GROUP		VARCHAR(20)

SET @PARM_YEAR = 2020
SET @PARM_CURRENT = 'NAVISION'
--SET @PARM_CURRENT = 'DATAPIPE'
SET @PARM_GROUP = 'PERIOD'
--SET @PARM_GROUP = 'SOURCE_TYPE'

DECLARE @TBL_PERIODS TABLE
(
	DATA_TYPE		VARCHAR(1)
	, period_no		INT
	, YR			INT
	, period_start	DATETIME
	, period_stop	DATETIME
)

DECLARE @TBL_DATES TABLE
(
	DATA_TYPE		VARCHAR(1)
	, period_no		INT
	, YR			INT
	, period_start	DATETIME
	, period_stop	DATETIME
)

DECLARE @TBL_PANELS TABLE
(
	panel_no		VARCHAR(20)
	, TEST_CATEGORY	VARCHAR(50)
	, test_name		VARCHAR(200)
)

DECLARE @TBL_TEMP TABLE
(
	DATA_TYPE		VARCHAR(1)
	, TEST_CATEGORY	VARCHAR(50)
	, YR			INT
	, PERIOD_NO		INT
	, Source_Type	VARCHAR(20)
	, ORG2_CT		INT
	, ORG9_CT		INT
	, TEST_CT		INT
)

DECLARE @TBL_FINAL TABLE
(
	DATA_TYPE		VARCHAR(1)
	, TEST_CATEGORY	VARCHAR(50)
	, YR			INT
	, PERIOD_NO		INT
	, period_start	DATETIME
	, period_stop	DATETIME
	, Source_Type	VARCHAR(20)
	, GROUP_OPTION1	VARCHAR(20)
	, GROUP_OPTION2	VARCHAR(20)
	, ORG2_CT		INT
	, ORG9_CT		INT
	, TEST_CT		INT
)

DECLARE @PARM_START				DATETIME
DECLARE @PARM_STOP				DATETIME
DECLARE @PARM_DATEPIPE_STOP		INT
DECLARE @PARM_NAVISION_START	INT

SET @PARM_START = 
				(	SELECT TOP 1 period_start
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods] 
					WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_YEAR
					ORDER BY period_start
				)

SET @PARM_STOP = 
				(	SELECT TOP 1 period_stop
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods] 
					WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_YEAR
					ORDER BY period_stop DESC
				)

IF @PARM_CURRENT = 'NAVISION' AND YEAR(DATEADD(m, -1, GETDATE())) = @PARM_YEAR
BEGIN
	SET @PARM_DATEPIPE_STOP = 
					(	SELECT	TOP 1 period_no
						FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
						WHERE period_no = [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](@PARM_STOP)
							OR period_no = [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](GETDATE()) - 2
						ORDER BY period_no
					)

	--SET @PARM_DATEPIPE_STOP = 
	--				(	SELECT	TOP 1 period_stop
	--					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
	--					WHERE period_stop = @PARM_STOP
	--						OR period_stop = DATEADD(d, -1, CONVERT(DATETIME, CONVERT(VARCHAR(10), [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodStart](GETDATE()), 101)))
	--					ORDER BY period_stop
	--				)

	SET @PARM_NAVISION_START = 
					(	SELECT	TOP 1 period_no
						FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
						WHERE period_no = [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](@PARM_STOP)
							OR period_no = [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](GETDATE()) - 1
						ORDER BY period_no
					)

	--SET @PARM_NAVISION_START = 
	--				(	SELECT	TOP 1 period_start
	--					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
	--					WHERE period_start = @PARM_START
	--						OR period_start = CONVERT(DATETIME, CONVERT(VARCHAR(10), [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodStart](GETDATE()), 101))
	--					ORDER BY period_start DESC
	--				)

------------------------------------------------------------------
-- Create CTE_PANELS for use in forecasting from Navision
------------------------------------------------------------------
;WITH CTE_PANELS
AS
(
	SELECT 0 AS stpos, panel_no, description, CHARINDEX(',', description) AS endpos
	FROM EXM_NAVISION.dbo.Examinetics$panel P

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
IF @PARM_CURRENT = 'DATAPIPE' OR YEAR(GETDATE()) > @PARM_YEAR 
BEGIN
	SET @PARM_DATEPIPE_STOP = [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](@PARM_STOP)
END

 --SELECT @PARM_DATEPIPE_STOP, @PARM_NAVISION_START

INSERT INTO @TBL_PERIODS
	SELECT	'D' AS DATA_TYPE
			, period_no
			, CONVERT(INT, RIGHT(period_name, 4)) AS YR
			, period_start
			, period_stop
	FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
	WHERE period_no <= @PARM_DATEPIPE_STOP
		AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_YEAR
	--WHERE period_start >= @PARM_START AND period_stop <= @PARM_DATEPIPE_STOP

	UNION ALL
	SELECT	'N' AS DATA_TYPE
			, period_no
			, CONVERT(INT, RIGHT(period_name, 4)) AS YR
			, period_start
			, period_stop
	FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
	WHERE period_no >= @PARM_NAVISION_START
		AND CONVERT(INT, RIGHT(period_name, 4)) = @PARM_YEAR
	--WHERE period_start >= @PARM_NAVISION_START AND period_stop <= @PARM_STOP

--SELECT * FROM @TBL_PERIODS

--  Create Running Dates
;WITH CTE
AS
(
	SELECT	DATA_TYPE
			, period_no
			, YR
			, period_start
			, period_stop
	FROM @TBL_PERIODS

	UNION ALL
	SELECT	DATA_TYPE
			, period_no
			, YR
			, DATEADD(d, 1, period_start)
			, period_stop
	FROM CTE
	WHERE period_start < period_stop

)
INSERT INTO @TBL_DATES
	SELECT * FROM CTE ORDER BY period_start

SELECT * FROM @TBL_DATES

INSERT INTO @TBL_FINAL
	-- HEARING
	SELECT	DATA_TYPE		
			, 'HEARING' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO
			, period_start
			, period_stop	
			, 'Unit' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Unit' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Unit' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

	UNION ALL
	SELECT	DATA_TYPE		
			, 'HEARING' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO		
			, period_start
			, period_stop	
			, 'Key' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Key' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Key' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

	-- RESPFIT
	UNION ALL
	SELECT	DATA_TYPE		
			, 'RESPFIT' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO		
			, period_start
			, period_stop	
			, 'Unit' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Unit' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Unit' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

	UNION ALL
	SELECT	DATA_TYPE		
			, 'RESPFIT' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO		
			, period_start
			, period_stop	
			, 'Key' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Key' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Key' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

	-- SPIROMETRY
	UNION ALL
	SELECT	DATA_TYPE		
			, 'SPIROMETRY' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO		
			, period_start
			, period_stop	
			, 'Unit' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Unit' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Unit' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

	UNION ALL
	SELECT	DATA_TYPE		
			, 'SPIROMETRY' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO		
			, period_start
			, period_stop	
			, 'Key' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Key' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Key' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

	-- MMP
	UNION ALL
	SELECT	DATA_TYPE		
			, 'MMP' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO		
			, period_start
			, period_stop	
			, 'Unit' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Unit' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Unit' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

	UNION ALL
	SELECT	DATA_TYPE		
			, 'MMP' AS TEST_CATEGORY	
			, YR			
			, PERIOD_NO		
			, period_start
			, period_stop	
			, 'Key' AS Source_Type	
			, CASE WHEN @PARM_GROUP = 'PERIOD' THEN 'Period ' + CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN 'Key' END AS GROUP_OPTION1
			, CASE WHEN @PARM_GROUP = 'SOURCE_TYPE' THEN CONVERT(VARCHAR(2), PERIOD_NO)
				WHEN @PARM_GROUP = 'PERIOD' THEN 'Key' END AS GROUP_OPTION2
			, 0 AS ORG2_CT		
			, 0 AS ORG9_CT		
			, 0 AS TEST_CT
	FROM @TBL_PERIODS

--SELECT * FROM @TBL_FINAL

------------------------------------------------------------------
-- Current Data from DataPipe
------------------------------------------------------------------
INSERT INTO @TBL_TEMP
	SELECT	DATA_TYPE
			, TEST_CATEGORY
			, YR
			, PERIOD_NO
			, Source_Type
			, COUNT(DISTINCT ORG2_ID) AS ORG2_CT
			, COUNT(DISTINCT ORG9_ID) AS ORG9_CT
			, COUNT(EMPLOYEE_ID) AS TEST_CT
	FROM
	(
		SELECT	T.DATA_TYPE
				, T.TEST_CATEGORY
				, T.YR
				, T.period_no
				, CASE WHEN T.Source_Type = 'UNIT' THEN 'Unit' ELSE 'Key' END AS Source_Type
				, T.ORG2_ID
				, T.ORG9_ID
				, T.EMPLOYEE_ID
		FROM
		(
			SELECT	'HEARING' AS TEST_CATEGORY		, D.DATA_TYPE, D.YR, D.period_no, Source_Type, ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.HEARING X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'RESPFIT' AS TEST_CATEGORY		, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.START_DATE AS TEST_DATE
			FROM dbo.RESPFIT X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.START_DATE
										AND D.DATA_TYPE = 'D'
			
			UNION ALL
			SELECT	'SPIROMETRY' AS TEST_CATEGORY	, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.SPIROMETRY X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'
		) T

		UNION ALL
		SELECT	MMP.DATA_TYPE
				, 'MMP' AS TEST_CATEGORY
				, MMP.YR
				, MMP.period_no
				, CASE WHEN MMP.Source_Type = 'UNIT' THEN 'Unit' ELSE 'Key' END AS Source_Type
				, MMP.ORG2_ID
				, MMP.ORG9_ID
				, MMP.EMPLOYEE_ID
		FROM
		(
			SELECT	'BLOOD' AS TEST_CATEGORY		, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.BLOODSAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'CVISIT' AS TEST_CATEGORY		, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.VISIT_DATE  AS TEST_DATE
			FROM dbo.CVISIT X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.VISIT_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'ECG' AS TEST_CATEGORY			, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.BLOODSAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'CLEARANCE' AS TEST_CATEGORY	, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.EXM_Clearance X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'ILOX' AS TEST_CATEGORY			, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.ILOX X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'URINE' AS TEST_CATEGORY		, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.URINESAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'VISION' AS TEST_CATEGORY		, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.VISION X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'

			UNION ALL
			SELECT	'XRAY' AS TEST_CATEGORY			, D.DATA_TYPE, D.YR, D.period_no, B.Source_Type, X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, X.TEST_DATE
			FROM dbo.XRAY X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				INNER JOIN @TBL_DATES D ON D.period_start = X.TEST_DATE
										AND D.DATA_TYPE = 'D'
		) MMP
	) F
	GROUP BY DATA_TYPE
			, TEST_CATEGORY
			, YR
			, PERIOD_NO
			, Source_Type

------------------------------------------------------------------
-- Forecast Data from Navision
------------------------------------------------------------------
IF @PARM_CURRENT = 'NAVISION' AND YEAR(GETDATE()) = @PARM_YEAR
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	DATA_TYPE
				, 'HEARING' AS TEST_CATEGORY
				, YR
				, PERIOD_NO
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	D.DATA_TYPE
					, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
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
				, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'Unit' ELSE 'Key' END AS Source_Type
				, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
				, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD_NO
				, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'HEARING' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
				INNER JOIN @TBL_DATES D ON D.period_start = WOH.[Service End Date]
										AND D.DATA_TYPE = 'N'
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY DATA_TYPE
				, PERIOD_NO
				, YR
				, Source_Type

		UNION ALL
		SELECT	DATA_TYPE
				, 'SPIROMETRY' AS TEST_CATEGORY
				, YR
				, PERIOD_NO
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	D.DATA_TYPE
					, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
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
					, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'Unit' ELSE 'Key' END AS Source_Type
					, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
					, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD_NO
					, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'SPIROMETRY' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
				INNER JOIN @TBL_DATES D ON D.period_start = WOH.[Service End Date]
										AND D.DATA_TYPE = 'N'
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY DATA_TYPE
				, PERIOD_NO
				, YR
				, Source_Type

		UNION ALL
		SELECT	DATA_TYPE
				, 'RESPFIT' AS TEST_CATEGORY
				, YR
				, PERIOD_NO
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	D.DATA_TYPE
					, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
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
					, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'Unit' ELSE 'Key' END AS Source_Type
					, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
					, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD_NO
					, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'RESPFIT' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
				INNER JOIN @TBL_DATES D ON D.period_start = WOH.[Service End Date]
										AND D.DATA_TYPE = 'N'
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY DATA_TYPE
				, PERIOD_NO
				, YR
				, Source_Type

		UNION ALL
		SELECT	DATA_TYPE
				, 'MMP' AS TEST_CATEGORY
				, YR
				, PERIOD_NO
				, Source_Type
				, COUNT(DISTINCT COMPANY_NO) AS ORG2_CT
				, COUNT(DISTINCT CUSTOMER_NO) AS ORG9_CT
				, SUM(TEST_CT) AS TEST_CT
		FROM
		(
			SELECT	D.DATA_TYPE
					, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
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
					, CASE WHEN WOH.[Primary Unit No_] <> '' THEN 'Unit' ELSE 'Key' END AS Source_Type
					, [MIS_Reports].dbo.[uf_NAV_AccountingPeriodYear](WOH.[Service End Date]) AS YR
					, [MIS_Reports].[dbo].[uf_NAV_AccountingPeriodNo](WOH.[Service End Date]) AS PERIOD_NO
					, WOL.[No_ Scheduled] AS TEST_CT
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] C ON C.No_ = WOH.[Customer No_]
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
				INNER JOIN @TBL_PANELS T ON T.TEST_CATEGORY = 'MMP' 
										AND T.panel_no = WOL.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
				INNER JOIN @TBL_DATES D ON D.period_start = WOH.[Service End Date]
										AND D.DATA_TYPE = 'N'
		) T
		WHERE WO_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		GROUP BY DATA_TYPE
				, PERIOD_NO
				, YR
				, Source_Type

END

UPDATE T
SET T.ORG2_CT	= A.ORG2_CT
	, T.ORG9_CT = A.ORG9_CT
	, T.TEST_CT = A.TEST_CT
FROM @TBL_FINAL T
	INNER JOIN @TBL_TEMP A  ON A.DATA_TYPE = T.DATA_TYPE
							AND A.TEST_CATEGORY = T.TEST_CATEGORY
							AND A.YR = T.YR
							AND A.PERIOD_NO = T.PERIOD_NO
							AND A.Source_Type = T.Source_Type

SELECT * FROM @TBL_FINAL

