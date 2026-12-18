
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_OrigDateRange DATETIME
DECLARE @PARM_UpdDateRange DATETIME
DECLARE @PARM_Delta		INT
DECLARE @PARM_ServType	VARCHAR(20)

SET @PARM_START			= '1/1/2016'
SET @PARM_STOP			= '12/31/2016'
SET @PARM_OrigDateRange = '9/8/2016'
SET @PARM_UpdDateRange	= '12/6/2016'
SET @PARM_Delta			= 500
SET @PARM_ServType		= 'AUDIO'

IF OBJECT_ID('tempdb..#TBL_FIRST') IS NOT NULL
	DROP TABLE #TBL_FIRST

CREATE TABLE #TBL_FIRST
(
	Log_Entry		DATETIME
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Date	DATETIME
	, CSC			VARCHAR(65)
	, Cust_no		VARCHAR(20)
	, Customer		VARCHAR(30)
	, Comp_no		VARCHAR(20)
	, Company		VARCHAR(30)
	, Service_type	VARCHAR(20)
	, RPR_revenue	DEC(38,2)
	, Unit_Days		DEC(10,2)
	, OHS_days		DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_SEC') IS NOT NULL
	DROP TABLE #TBL_SEC

CREATE TABLE #TBL_SEC
(
	Log_Entry		DATETIME
	, WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Date	DATETIME
	, CSC			VARCHAR(65)
	, Cust_no		VARCHAR(20)
	, Customer		VARCHAR(30)
	, Comp_no		VARCHAR(20)
	, Company		VARCHAR(30)
	, Service_type	VARCHAR(20)
	, RPR_revenue	DEC(38,2)
	, Unit_Days		DEC(10,2)
	, OHS_days		DEC(10,2)
)

INSERT INTO #TBL_FIRST
	SELECT	R.Log_Entry
			, R.WO_No
			, R.[Status] AS WO_Status
			, R.Service_Date
			, R.AA AS CSC
			, R.Cust_no
			, R.Customer
			, R.Comp_no
			, R.Company
			, R.Service_type
			, R.RPR_revenue
			, R.Unit_Days
			, R.OHS_days
	FROM dbo.RPR_WO_DailyLog R
	WHERE R.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry)) BETWEEN @PARM_OrigDateRange AND @PARM_OrigDateRange
		AND R.Service_Type = @PARM_ServType

-- Select Log_Entry data based on Updated Dates and Service Dates
INSERT INTO #TBL_SEC
	SELECT	R.Log_Entry
			, R.WO_No
			, R.[Status] AS WO_Status
			, R.Service_Date
			, R.AA AS CSC
			, R.Cust_no
			, R.Customer
			, R.Comp_no
			, R.Company
			, R.Service_type
			, R.RPR_revenue
			, R.Unit_Days
			, R.OHS_days
	FROM dbo.RPR_WO_DailyLog R     
	WHERE R.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry)) BETWEEN @PARM_UpdDateRange AND @PARM_UpdDateRange
		AND R.Service_Type = @PARM_ServType

-- Select Work Order information from both temporary tables to show Delta figures for Revenue
SELECT  DISTINCT SE.WO_No								AS WO_No
		, SE.CSC										AS CSC
		, SE.Cust_no									AS CustNo
		, SE.Customer									AS Cust
		, SE.Comp_no									AS CompNo
		, SE.Company									AS Comp
		, FE.WO_Status									AS FE_WO_Status
		, SE.WO_Status									AS SE_WO_Status
		, dbo.uf_NAV_AccountingPeriod(FE.Service_Date)	AS FE_Period
		, dbo.uf_NAV_AccountingPeriod(SE.Service_Date)	AS SE_Period
		, SE.Service_Date								AS Service_Date
		, SE.Service_type								AS Service_Type
		, FE.RPR_revenue								AS FE_Revenue
		, SE.RPR_revenue								AS SE_Revenue
FROM #TBL_SEC SE
	INNER JOIN #TBL_FIRST FE ON FE.WO_No = SE.WO_No
WHERE SE.WO_Status <> 'OPEN' 
	AND (dbo.uf_NAV_AccountingPeriod(SE.[Service_Date]) <> dbo.uf_NAV_AccountingPeriod(FE.[Service_Date])
		OR (SE.RPR_Revenue - FE.RPR_Revenue) > @PARM_Delta)
ORDER BY dbo.uf_NAV_AccountingPeriod(SE.[Service_Date])