DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_WO		VARCHAR(20)
DECLARE @PARM_INVOICE	VARCHAR(20)
DECLARE @PARM_services	VARCHAR(20)
DECLARE @PARM_SNAP		INT

SET @PARM_START = '8/25/2013'
SET @PARM_STOP = '9/28/2013'
SET @PARM_WO = '295518'
SET @PARM_WO = '294324'
SET @PARM_INVOICE = '102675'
SET @PARM_services = 'ALL'
SET @PARM_SNAP = 1
-------------------------------------------------------------------------------------------------------------
-- MIS_Reports
-------------------------------------------------------------------------------------------------------------

DECLARE @TBL_BASE TABLE
(
	WO_No				VARCHAR(20)
	, service_sort		INT
	, ORG9_ID			VARCHAR(12)
	, ORG9_NAME			VARCHAR(50)
	, service_type		VARCHAR(20)
	, service_year		INT
	, service_period	INT
	, service_date		DATETIME
	, WOL_LINE			INT
	, WOL_TYPE			VARCHAR(10)
	, WOL_NO			VARCHAR(20)
	, WOL_DESCRIPTION	VARCHAR(200)
	, WO_revenue_status	VARCHAR(20)
	, RPR_revenue		DEC(30, 2)
	, INVOICE_NO		VARCHAR(20)
	, INV_AMT			DEC(30, 2)
	, GL_POSTING_DATE	DATETIME
)

DECLARE @TBL_GL_CODES TABLE
(
	GL_ACCT		VARCHAR(20)
	, DIM1		VARCHAR(20)
	, DIM2		VARCHAR(20)
	, CATEGORY	VARCHAR(20)
)

INSERT INTO @TBL_GL_CODES
	SELECT	'4100', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4100', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4100', '50', '570', 'NESS'
	UNION ALL
	SELECT	'4102', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4102', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4104', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4104', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4105', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4105', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4110', '50', '520', 'DATASVCS'
	UNION ALL
	SELECT	'4110', '50', '590', 'DATASVCS'
	UNION ALL
	SELECT	'4120', '50', '520', 'PROSVCS'
	UNION ALL
	SELECT	'4125', '50', '520', 'PROSVCS'
	UNION ALL
	SELECT	'4500', '50', '540', 'OTHER'
	UNION ALL
	SELECT	'4550', '50', '520', 'CLEARANCE'
	UNION ALL
	SELECT	'4550', '50', '540', 'CLEARANCE'
	UNION ALL
	SELECT	'4550', '50', '550', 'CLEARANCE'

-- Create RPR information from workorders
INSERT INTO @TBL_BASE
	SELECT	WO_No
			, service_sort
			, ORG9_ID
			, ORG9_NAME
			, service_type
			, service_year
			, service_period
			, service_date
			, WOL_LINE
			, WOL_TYPE
			, WOL_NO
			, WOL_DESCRIPTION
			, WO_revenue_status
			, RPR_revenue
			, INVOICE_NO
			, INV_AMT
			, GL_POSTING_DATE
	FROM
	(
		-- MMP Only
		SELECT	WOH.No_ AS WO_No
				, 200 AS service_sort
				, WOH.[Customer No_] AS ORG9_ID
				, WOH.[Customer Name] AS ORG9_NAME
				, WOH.service_type
				, dbo.uf_NAV_AccountingPeriodYear(COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) as service_year
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) AS service_period
				, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS service_date
				, WOL.[Line No_] as WOL_LINE
				, WOL.Type AS WOL_TYPE
				, WOL.No_ AS WOL_NO
				, WOL.DESCRIPTION AS WOL_DESCRIPTION
				, WOH.[Reason Code] AS reason_code
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) OR (WOH.Communicated <> 0) THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, WOL.Amount AS RPR_revenue
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.[Invoice No_] ELSE 'N' END AS INVOICE_NO
				, CASE WHEN WOL.[Invoice No_] <> '' AND @PARM_SNAP = 0 THEN WOL.Amount 
					WHEN WOL.[Invoice No_] <> '' AND GL.[Posting Date] <= @PARM_STOP AND @PARM_SNAP = 1 THEN WOL.Amount
					ELSE 0 END AS INV_AMT
				, GL.[Posting Date] AS GL_POSTING_DATE
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[work order no_] = WOH.No_
																	AND WOL.[Billing Option] = 'BILLABLE'
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$G_L Entry] GL ON GL.[Document No_] = WOL.[Invoice No_]
																	AND GL.[G_L Account No_] = WOL.[gl_account_no]
																	AND GL.[Global Dimension 2 Code] = WOL.[department_code]
		WHERE WOH.service_type IN ('MMP', 'XRAY')

		UNION ALL
		-- 'AUDIO','NESS','DATASVCS','PROSVCS','OTHER'
		SELECT	WOH.No_ AS WO_No
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type = 'NESS' THEN 300
					WHEN WOH.service_type = 'PROSVCS' THEN 1000
					WHEN WOH.service_type = 'DATASVCS' THEN 2000
					WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
				, WOH.[Customer No_] AS ORG9_ID
				, WOH.[Customer Name] AS ORG9_NAME
				, WOH.service_type
				, dbo.uf_NAV_AccountingPeriodYear(COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) as service_year
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) AS service_period
				, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS service_date
				, WOL.[Line No_] as WOL_LINE
				, WOL.Type AS WOL_TYPE
				, WOL.No_ AS WOL_NO
				, WOL.DESCRIPTION AS WOL_DESCRIPTION
				, WOH.[Reason Code] AS reason_code
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) OR (WOH.Communicated <> 0) THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, WOL.Amount AS RPR_revenue
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.[Invoice No_] ELSE 'N' END AS INVOICE_NO
				, CASE WHEN WOL.[Invoice No_] <> '' AND @PARM_SNAP = 0 THEN WOL.Amount 
					WHEN WOL.[Invoice No_] <> '' AND GL.[Posting Date] <= @PARM_STOP AND @PARM_SNAP = 1 THEN WOL.Amount
					ELSE 0 END AS INV_AMT
				, GL.[Posting Date] AS GL_POSTING_DATE
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[work order no_] = WOH.No_
																	AND WOL.[Billing Option] = 'BILLABLE'
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$G_L Entry] GL ON GL.[Document No_] = WOL.[Invoice No_]
																	AND GL.[G_L Account No_] = WOL.[gl_account_no]
																	AND GL.[Global Dimension 2 Code] = WOL.[department_code]
		WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
			AND NOT (WOL.Type = 'PANEL' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'PANEL')))
			AND NOT (WOL.Type = 'TEST' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'TEST')))
	
		UNION ALL
		-- Clearance Only
		SELECT	WOH.No_ AS WO_No
				, 400 AS service_sort
				, WOH.[Customer No_] AS ORG9_ID
				, WOH.[Customer Name] AS ORG9_NAME
				, 'CLEARANCE' AS SERVICE_TYPE
				, dbo.uf_NAV_AccountingPeriodYear(COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) as service_year
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date])) AS service_period
				, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS service_date
				, WOL.[Line No_] as WOL_LINE
				, WOL.Type AS WOL_TYPE
				, WOL.No_ AS WOL_NO
				, WOL.DESCRIPTION AS WOL_DESCRIPTION
				, WOH.[Reason Code] AS reason_code
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) OR (WOH.Communicated <> 0) THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, WOL.Amount AS RPR_revenue
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.[Invoice No_] ELSE 'N' END AS INVOICE_NO
				, CASE WHEN WOL.[Invoice No_] <> '' AND @PARM_SNAP = 0 THEN WOL.Amount 
					WHEN WOL.[Invoice No_] <> '' AND GL.[Posting Date] <= @PARM_STOP AND @PARM_SNAP = 1 THEN WOL.Amount
					ELSE 0 END AS INV_AMT
				, GL.[Posting Date] AS GL_POSTING_DATE
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[work order no_] = WOH.No_
																	AND WOL.[Billing Option] = 'BILLABLE'
			LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$G_L Entry] GL ON GL.[Document No_] = WOL.[Invoice No_]
																	AND GL.[G_L Account No_] = WOL.[gl_account_no]
																	AND GL.[Global Dimension 2 Code] = WOL.[department_code]
		WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
			AND ((WOL.Type = 'PANEL' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'PANEL')))
				OR (WOL.Type = 'TEST' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'TEST'))))
	) T
	WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
		AND WO_revenue_status NOT IN ('CANCELLED', 'OPEN', 'LOST')
		AND NOT (WO_revenue_status = 'NEW' AND reason_code = 'BUDGET')
		AND ('ALL' in (@PARM_services) OR service_type in (@PARM_services))

--SELECT * FROM @TBL_BASE WHERE WO_No = @PARM_wo

-- Create GL entry table
DECLARE @TBL_GL TABLE
(
	service_type		VARCHAR(20)
	, service_year		INT
	, service_period	INT
	, GL_AMT			DEC(30,2)
)

INSERT INTO @TBL_GL
	SELECT	service_type
			, service_year
			, service_period
			, SUM(GL_AMT) AS GL_AMT
	FROM
	(
		SELECT	C.CATEGORY AS service_type
				, dbo.uf_NAV_AccountingPeriodYear(GL.[Posting Date]) as service_year
				, dbo.uf_NAV_AccountingPeriodNo(GL.[Posting Date]) AS service_period
				, GL.Amount AS GL_AMT
		FROM EXAM_PROD.dbo.[Examinetics$G_L Entry] GL 
			INNER JOIN @TBL_GL_CODES C ON C.GL_ACCT	= GL.[G_L Account No_] COLLATE SQL_Latin1_General_CP1_CI_AS
										AND C.DIM1 = GL.[Global Dimension 1 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
										AND C.DIM2 = GL.[Global Dimension 2 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE GL.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
			AND GL.[Document Type] IN (2, 3)

		UNION ALL
		SELECT	C.CATEGORY AS service_type
				, dbo.uf_NAV_AccountingPeriodYear(GL.[Posting Date]) as service_year
				, dbo.uf_NAV_AccountingPeriodNo(GL.[Posting Date]) AS service_period
				, GL.Amount AS GL_AMT
		FROM EXAM_PROD.dbo.[Examinetics$G_L Entry] GL 
			INNER JOIN @TBL_GL_CODES C ON C.GL_ACCT	= GL.[G_L Account No_] COLLATE SQL_Latin1_General_CP1_CI_AS
										AND C.DIM1 = GL.[Global Dimension 1 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
										AND C.DIM2 = GL.[Global Dimension 2 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE GL.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
			AND GL.[Document Type] = 0

	) T
	GROUP BY service_type
			, service_year
			, service_period

-- Create dataset for report
SELECT	WO_No				
		, service_sort		
		, ORG9_ID			
		, ORG9_NAME			
		, service_type		
		, service_year		
		, service_period	
		, service_date
		, WOL_LINE
		, WOL_TYPE			
		, WOL_NO			
		, WOL_DESCRIPTION	
		, WO_revenue_status	
		, RPR_revenue		
		, INVOICE_NO
		, INV_AMT
		, GL_POSTING_DATE
		, NULL AS GL_AMT
FROM
(
	SELECT	B.WO_No				
			, B.service_sort		
			, B.ORG9_ID			
			, B.ORG9_NAME			
			, B.service_type		
			, B.service_year		
			, B.service_period	
			, B.service_date
			, B.WOL_LINE
			, B.WOL_TYPE			
			, B.WOL_NO			
			, B.WOL_DESCRIPTION	
			, B.WO_revenue_status	
			, B.RPR_revenue		
			, CASE WHEN B.INVOICE_NO = '' THEN 'N' ELSE B.INVOICE_NO END AS INVOICE_NO
			, B.INV_AMT
			, B.GL_POSTING_DATE
	FROM @TBL_BASE B
--where B.WO_No = @PARM_wo
) T

UNION ALL
SELECT	'999999' AS WO_No				
		, 9999 AS service_sort		
		, NULL AS ORG9_ID			
		, NULL AS ORG9_NAME			
		, service_type		
		, service_year		
		, service_period	
		, NULL AS service_date
		, NULL AS WOL_LINE
		, NULL AS WOL_TYPE			
		, NULL AS WOL_NO			
		, NULL AS WOL_DESCRIPTION	
		, NULL AS WO_revenue_status	
		, 0 AS RPR_revenue		
		, 'N' AS INVOICE_NO
		, 0 AS INV_AMT
		, NULL AS GL_POSTING_DATE
		, -GL_AMT
FROM @TBL_GL
/*
-------------------------------------------------------------------------------------------------------------
-- MIS_GL
-------------------------------------------------------------------------------------------------------------

DECLARE @TBL_GL_CODES TABLE
(
	GL_ACCT		VARCHAR(20)
	, DIM1		VARCHAR(20)
	, DIM2		VARCHAR(20)
	, CATEGORY	VARCHAR(20)
)

INSERT INTO @TBL_GL_CODES
	SELECT	'4100', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4100', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4100', '50', '570', 'NESS'
	UNION ALL
	SELECT	'4102', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4102', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4104', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4104', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4105', '50', '540', 'AUDIO'
	UNION ALL
	SELECT	'4105', '50', '550', 'MMP'
	UNION ALL
	SELECT	'4110', '50', '520', 'DATASVCS'
	UNION ALL
	SELECT	'4110', '50', '590', 'DATASVCS'
	UNION ALL
	SELECT	'4120', '50', '520', 'PROSVCS'
	UNION ALL
	SELECT	'4125', '50', '520', 'PROSVCS'
	UNION ALL
	SELECT	'4500', '50', '540', 'OTHER'
	UNION ALL
	SELECT	'4550', '50', '520', 'CLEARANCE'
	UNION ALL
	SELECT	'4550', '50', '540', 'CLEARANCE'
	UNION ALL
	SELECT	'4550', '50', '550', 'CLEARANCE'

--SELECT * FROM @TBL_GL_CODES

-- Create GL Entry table
DECLARE @TBL_GL TABLE
(
	CATEGORY		VARCHAR(20)
	, GL_ACCT		VARCHAR(20)
	, GL_DIM1		VARCHAR(20)
	, GL_DIM2		VARCHAR(20)
	, DOC_TYPE		INT
	, GL_INVOICE_NO	VARCHAR(20)
	, GL_AMT		DEC(30, 2)
)

INSERT INTO @TBL_GL
	SELECT	C.CATEGORY
			, C.GL_ACCT
			, C.DIM1
			, C.DIM2
			, GL.[Document Type] AS DOC_TYPE
			, GL.[Document No_] AS INVOICE_NO
			, - GL.Amount AS GL_AMT
	FROM EXAM_PROD.dbo.[Examinetics$G_L Entry] GL 
		INNER JOIN @TBL_GL_CODES C ON C.GL_ACCT	= GL.[G_L Account No_] COLLATE SQL_Latin1_General_CP1_CI_AS
									AND C.DIM1 = GL.[Global Dimension 1 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
									AND C.DIM2 = GL.[Global Dimension 2 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE GL.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
		AND GL.[Document Type] IN (2, 3)

	UNION ALL
	SELECT	C.CATEGORY
			, C.GL_ACCT
			, C.DIM1
			, C.DIM2
			, GL.[Document Type] AS DOC_TYPE
			, GL.[Document No_] AS INVOICE_NO
			, - GL.Amount AS GL_AMT
	FROM EXAM_PROD.dbo.[Examinetics$G_L Entry] GL 
		INNER JOIN @TBL_GL_CODES C ON C.GL_ACCT	= GL.[G_L Account No_] COLLATE SQL_Latin1_General_CP1_CI_AS
									AND C.DIM1 = GL.[Global Dimension 1 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
									AND C.DIM2 = GL.[Global Dimension 2 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE GL.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
		AND GL.[Document Type] = 0

--SELECT * FROM @TBL_GL  WHERE GL_INVOICE_NO = '26159'

-- Create base information from the workorders
DECLARE @TBL_BASE TABLE
(
	WO_No				VARCHAR(20)
	, service_sort		INT
	, service_type		VARCHAR(20)
	, service_date		DATETIME
	, WOL_INVOICE_NO	VARCHAR(20)
	, WOL_GL_ACCT		VARCHAR(20)
	, WOL_DIM2			VARCHAR(20)
	, RPR_revenue		DEC(30, 2)
	, INVOICE_NO		VARCHAR(20)
	, INV_AMT			DEC(30, 2)
)

INSERT INTO @TBL_BASE
	SELECT	WO_No
			, service_sort
			, service_type
			, service_date
			, WOL_INVOICE_NO
			, WOL_GL_ACCT
			, WOL_DIM2
			, RPR_revenue
			, INVOICE_NO
			, INV_AMT
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, 200 AS service_sort
				, WOH.service_type
				, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS service_date
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) OR (WOH.Communicated <> 0) THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, WOH.[Reason Code] AS reason_code
				, WOL.[No_ Invoiced] AS NO_INVOICED
				, WOL.[Invoice No_] AS WOL_INVOICE_NO
				, CASE WHEN WOL.gl_account_no = '' AND (WOL.No_ LIKE '%DAY%' OR WOL.No_ = 'TECH FEE') THEN '4100' 
					ELSE WOL.gl_account_no END AS WOL_GL_ACCT
				, CASE WHEN (WOL.No_ = 'TECH FEE' OR WOL.department_code = '')AND WOH.service_type = 'AUDIO' THEN '540' 
					WHEN (WOL.No_ = 'TECH FEE' OR WOL.department_code = '') AND WOH.service_type IN ('MMP', 'XRAY') THEN '550' 
					ELSE WOL.department_code END AS WOL_DIM2
				, WOL.Amount AS RPR_revenue
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.[Invoice No_] ELSE 'N' END AS INVOICE_NO
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.Amount ELSE 0 END AS INV_AMT
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[work order no_] = WOH.No_
																		AND WOL.[Billing Option] = 'BILLABLE'
		WHERE WOH.service_type IN ('MMP', 'XRAY')

		UNION ALL
		SELECT	WOH.No_ AS WO_No
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type = 'NESS' THEN 300
					WHEN WOH.service_type = 'PROSVCS' THEN 1000
					WHEN WOH.service_type = 'DATASVCS' THEN 2000
					WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
				, WOH.service_type
				, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS service_date
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) OR (WOH.Communicated <> 0) THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, WOH.[Reason Code] AS reason_code
				, WOL.[No_ Invoiced] AS NO_INVOICED
				, WOL.[Invoice No_] AS WOL_INVOICE_NO
				, CASE WHEN WOL.gl_account_no = '' AND (WOL.No_ LIKE '%DAY%' OR WOL.No_ = 'TECH FEE') THEN '4100' 
					ELSE WOL.gl_account_no END AS WOL_GL_ACCT
				, CASE WHEN (WOL.No_ = 'TECH FEE' OR WOL.department_code = '')AND WOH.service_type = 'AUDIO' THEN '540' 
					WHEN (WOL.No_ = 'TECH FEE' OR WOL.department_code = '') AND WOH.service_type IN ('MMP', 'XRAY') THEN '550' 
					ELSE WOL.department_code END AS WOL_DIM2
				, WOL.Amount AS RPR_revenue
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.[Invoice No_] ELSE 'N' END AS INVOICE_NO
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.Amount ELSE 0 END AS INV_AMT
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[work order no_] = WOH.No_
																		AND WOL.[Billing Option] = 'BILLABLE'
		WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
			AND NOT (WOL.Type = 'PANEL' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'PANEL')))
			AND NOT (WOL.Type = 'TEST' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'TEST')))

		UNION ALL
		SELECT	WOH.No_ AS WO_No
				, 400 AS service_sort
				, 'CLEARANCE' AS service_type
				, COALESCE(CASE WHEN YEAR(WOH.[Service End Date]) <> 1753 THEN WOH.[Service End Date] ELSE NULL END, WOH.[Service Start Date]) AS service_date
				, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
					WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
					WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
					WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
					WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
					WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) OR (WOH.Communicated <> 0) THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_revenue_status
				, WOH.[Reason Code] AS reason_code
				, WOL.[No_ Invoiced] AS NO_INVOICED
				, WOL.[Invoice No_] AS WOL_INVOICE_NO
				, CASE WHEN WOL.gl_account_no = '' AND (WOL.No_ LIKE '%DAY%' OR WOL.No_ = 'TECH FEE') THEN '4100' 
					ELSE WOL.gl_account_no END AS WOL_GL_ACCT
				, CASE WHEN (WOL.No_ = 'TECH FEE' OR WOL.department_code = '')AND WOH.service_type = 'AUDIO' THEN '540' 
					WHEN (WOL.No_ = 'TECH FEE' OR WOL.department_code = '') AND WOH.service_type IN ('MMP', 'XRAY') THEN '550' 
					ELSE WOL.department_code END AS WOL_DIM2
				, WOL.Amount AS RPR_revenue
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.[Invoice No_] ELSE 'N' END AS INVOICE_NO
				, CASE WHEN WOL.[Invoice No_] <> '' THEN WOL.Amount ELSE 0 END AS INV_AMT
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[work order no_] = WOH.No_
																		AND WOL.[Billing Option] = 'BILLABLE'
		WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
			AND ((WOL.Type = 'PANEL' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'PANEL')))
				OR (WOL.Type = 'TEST' AND WOL.No_ IN (SELECT clearance_item FROM dbo.uv_NAV_CON_Clearance WHERE (compare = 'TEST'))))
	) T
	WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
		AND WO_revenue_status NOT IN ('CANCELLED', 'OPEN', 'LOST')
		AND NOT (WO_revenue_status = 'NEW' AND reason_code = 'BUDGET')
		AND ('ALL' in (@PARM_services) OR service_type in (@PARM_services))

-- Create dataset for report
SELECT	GL.CATEGORY
		, B.service_sort		
		, B.service_type	
		, '999999' AS WO_No
		, NULL AS service_date	
		, '999999' AS GL_INVOICE_NO
		, SUM(B.RPR_revenue) AS RPR_revenue
		, SUM(B.INV_AMT) AS INV_AMT
		, GL.GL_AMT
FROM @TBL_BASE B
	INNER JOIN
		(
			SELECT	CATEGORY
					, SUM(GL_AMT) AS GL_AMT
			FROM @TBL_GL
			GROUP BY CATEGORY
		) GL ON GL.CATEGORY = B.service_type
GROUP BY GL.CATEGORY
		, B.service_sort		
		, B.service_type
		, GL.GL_AMT

UNION ALL
SELECT	CATEGORY
		, service_sort		
		, service_type	
		, WO_No			
		, service_date	
		, GL_INVOICE_NO	
		, RPR_revenue
		, INV_AMT
		, GL_AMT
FROM
(
	SELECT	GL.CATEGORY
			, 9901 service_sort	
			, NULL AS service_type	
			, COUNT(WO_No) AS WO_No	
			, NULL AS service_date	
			, NULL AS GL_INVOICE_NO	
			, NULL AS RPR_revenue
			, NULL AS INV_AMT
			, SUM(GL.GL_AMT) AS GL_AMT
	FROM @TBL_GL GL
		LEFT OUTER JOIN @TBL_BASE B ON B.WOL_INVOICE_NO = GL.GL_INVOICE_NO
									AND B.WOL_GL_ACCT = GL.GL_ACCT
									AND B.WOL_DIM2 = GL.GL_DIM2
	WHERE B.INV_AMT IS NULL 
		AND GL.GL_AMT <> 0
		AND DOC_TYPE = 2
	GROUP BY GL.CATEGORY

	UNION ALL
	SELECT	CATEGORY
			, service_sort	
			, service_type	
			, WO_No			
			, service_date	
			, GL_INVOICE_NO	
			, RPR_revenue
			, INV_AMT
			, GL_AMT
	FROM
	(
		SELECT	GL.CATEGORY
				, 9902 service_sort	
				, GL.GL_INVOICE_NO	
				, GL.GL_AMT
				, B.WO_No			
				, B.service_type	
				, B.service_date	
				, B.WOL_INVOICE_NO
				, SUM(RPR_revenue) AS RPR_revenue
				, SUM(B.INV_AMT) AS INV_AMT
		FROM @TBL_GL GL
			INNER JOIN @TBL_BASE B ON B.WOL_INVOICE_NO = GL.GL_INVOICE_NO
										AND B.WOL_GL_ACCT = GL.GL_ACCT
										AND B.WOL_DIM2 = GL.GL_DIM2
		GROUP BY GL.CATEGORY		
				, GL.GL_INVOICE_NO	
				, GL.GL_AMT
				, B.WO_No			
				, B.service_type	
				, B.service_date	
				, B.WOL_INVOICE_NO
	) B
	WHERE CATEGORY <> service_type
		AND INV_AMT > 0

	UNION ALL
	SELECT	CATEGORY
			, service_sort	
			, service_type	
			, WO_No			
			, service_date	
			, GL_INVOICE_NO
			, RPR_revenue
			, INV_AMT
			, GL_AMT
	FROM
	(
		SELECT	GL.CATEGORY
				, 9903 service_sort	
				, GL.GL_INVOICE_NO	
				, GL.GL_AMT
				, B.WO_No			
				, B.service_type	
				, B.service_date	
				, B.WOL_INVOICE_NO
				, SUM(RPR_revenue) AS RPR_revenue
				, SUM(B.INV_AMT) AS INV_AMT
		FROM @TBL_GL GL
			INNER JOIN @TBL_BASE B ON B.WOL_INVOICE_NO = GL.GL_INVOICE_NO
										AND B.WOL_GL_ACCT = GL.GL_ACCT
										AND B.WOL_DIM2 = GL.GL_DIM2
		GROUP BY GL.CATEGORY		
				, GL.GL_INVOICE_NO	
				, GL.GL_AMT
				, B.WO_No			
				, B.service_type	
				, B.service_date	
				, B.WOL_INVOICE_NO
	) C
	WHERE GL_AMT <> INV_AMT
		AND INV_AMT > 0

) T
ORDER BY service_sort, GL_INVOICE_NO DESC
*/