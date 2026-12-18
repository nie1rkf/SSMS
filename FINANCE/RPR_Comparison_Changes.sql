--DECLARE @PARM_Start			DATETIME
--DECLARE @PARM_Stop			DATETIME
DECLARE	@PARM_Period		VARCHAR(20)
DECLARE @PARM_StartLogDate	DATETIME
DECLARE @PARM_StopLogDate	DATETIME
DECLARE @PARM_services		VARCHAR(20)
DECLARE @PARM_DIFF			INT
DECLARE @PARM_EVENTID		VARCHAR(20)

SET @PARM_Period		= 'Period 11 2014'
--SET @PARM_Start			= '10/26/2014'
--SET @PARM_Stop			= '11/22/2014'
SET @PARM_StartLogDate	= '11/1/2014 23:00:01:173'
--SET @PARM_StopLogDate	= GETDATE()
SET @PARM_services		= 'ALL'
SET @PARM_DIFF			= 1
SET @PARM_EVENTID		= '346168'

DECLARE @PARM_Start	DATETIME
DECLARE @PARM_Stop	DATETIME

SET @PARM_Start = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_Period)
SET @PARM_Stop	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_Period)

IF OBJECT_ID('tempdb..#TBL_START') IS NOT NULL
    DROP TABLE #TBL_START

CREATE TABLE #TBL_START
(
	WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Date	DATETIME
	, AA			VARCHAR(65)
	, Cust_no		VARCHAR(20)
	, Customer		VARCHAR(30)
	, Comp_no		VARCHAR(20)
	, Company		VARCHAR(30)
	, Service_type	VARCHAR(20)
	, RPR_revenue	INT
	, Unit_Days		INT
	, OHS_days		INT
)

IF OBJECT_ID('tempdb..#TBL_CURRENT') IS NOT NULL
    DROP TABLE #TBL_CURRENT

CREATE TABLE #TBL_CURRENT
(
	WO_No				VARCHAR(20)
	, WO_Status			VARCHAR(20)
	, Service_Date		DATETIME
	, AA				VARCHAR(65)
	, Cust_no			VARCHAR(20)
	, Customer			VARCHAR(30)
	, Comp_no			VARCHAR(20)
	, Company			VARCHAR(30)
	, Service_type		VARCHAR(20)
	, RPR_revenue		INT
	, Clearance_revenue	INT
	, Unit_Days			INT
	, OHS_days			INT
)

INSERT INTO #TBL_START
	SELECT	R.WO_No
			, CASE WHEN R.[Status] = 'BOOKED' THEN 'SCHEDULED' ELSE R.[Status] END AS WO_Status
			, R.Service_Date
			, R.AA
			, R.Cust_no
			, R.Customer
			, R.Comp_no
			, R.Company
			, R.Service_type
			, R.RPR_revenue
			, COALESCE(R.Unit_Days, 0)	AS Unit_Days
			, COALESCE(R.OHS_days, 0)	AS OHS_days
	FROM dbo.RPR_WO_DailyLog R
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = R.WO_No
	WHERE R.Service_Date BETWEEN @PARM_Start AND @PARM_Stop
		AND R.Log_Entry = @PARM_StartLogDate
		AND R.[Status] NOT IN ('OPEN', 'LOST', 'CANCELLED')
		AND ('ALL' in (@PARM_services) OR R.Service_type in (@PARM_services))

--SELECT * FROM #TBL_START where WO_No = @PARM_EVENTID

--select * from dbo.RPR_WO_DailyLog where WO_No = '318145'


INSERT INTO #TBL_CURRENT
	SELECT	WOH.No_							AS WO_No
			, S.WO_Status					AS WO_Status
			, S.Service_Date				AS Service_Date
			, WOH.[Account Administrator]	AS AE
			, WOH.[Customer No_]			AS Cust_no
			, WOH.[Customer Name]			AS Customer
			, C.[Company No_]				AS Comp_no
			, C.[Company Name]				AS Company
			, WOH.service_type				AS Service_type
			, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
				ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END	AS RPR_revenue
			, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS Clearance_revenue
			, dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)					AS Unit_days
			, dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)			AS OHS_days
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN #TBL_START T ON T.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS

 --SELECT * FROM #TBL_CURRENT where WO_No = @PARM_EVENTID

--Delta
SELECT	WO_No
		, Orig_AA
		, Upd_AA
		, AA_Diff
		, Orig_Cust_no
		, Upd_Cust_no
		, Cust_no_Diff
		, Orig_Customer
		, Upd_Customer
		, Orig_Comp_no
		, Upd_Comp_no
		, Comp_no_Diff
		, Orig_Company
		, Upd_Company
		, Orig_Status
		, Upd_Status
		, Orig_Period
		, Upd_Period
		, Period_Diff
		, Orig_Service_Date
		, Upd_Service_Date
		, Service_Date_Diff
		, Orig_Service_Type
		, Upd_Service_Type
		, Service_type_Diff
		, Orig_Revenue
		, Upd_Revenue
		, Upd_Clearance_Revenue
		, Upd_Total_Revenue
		, CASE	WHEN Period_Diff = 1 OR Upd_Status IN ('LOST', 'CANCELLED', 'OPEN') THEN Orig_Revenue * -1
				ELSE Upd_Total_Revenue - Orig_Revenue END AS Delta_Revenue
		, RPR_Revenue_Diff
		, Orig_Unit_Days
		, Upd_Unit_Days
		, Orig_OHS_Days
		, Upd_OHS_Days
FROM
(
	SELECT	A.WO_No
			, A.AA				AS Orig_AA
			, B.AA				AS Upd_AA
			, CASE WHEN A.AA <> B.AA THEN 1 ELSE 0 END AS AA_Diff
			, A.Cust_no			AS Orig_Cust_no
			, B.Cust_no			AS Upd_Cust_no
			, CASE WHEN A.Cust_no <> B.Cust_no THEN 1 ELSE 0 END AS Cust_no_Diff
			, A.Customer		AS Orig_Customer
			, B.Customer		AS Upd_Customer
			, A.Comp_no			AS Orig_Comp_no
			, B.Comp_no			AS Upd_Comp_no
			, CASE WHEN A.Comp_no <> B.Comp_no THEN 1 ELSE 0 END AS Comp_no_Diff
			, A.Company			AS Orig_Company
			, B.Company			AS Upd_Company
			, A.WO_Status		AS Orig_Status
			, B.WO_Status		AS Upd_Status
			, dbo.uf_NAV_AccountingPeriod(A.Service_Date) AS Orig_Period
			, dbo.uf_NAV_AccountingPeriod(B.Service_Date) AS Upd_Period
			, CASE WHEN dbo.uf_NAV_AccountingPeriod(A.Service_Date) <> dbo.uf_NAV_AccountingPeriod(B.Service_Date) THEN 1 ELSE 0 END AS Period_Diff
			, A.Service_Date	AS Orig_Service_Date
			, B.Service_Date	AS Upd_Service_Date
			, CASE WHEN A.Service_Date <> B.Service_Date THEN 1 ELSE 0 END AS Service_Date_Diff
			, A.Service_type	AS Orig_Service_Type
			, B.Service_Type	AS Upd_Service_Type
			, CASE WHEN A.Service_type <> B.Service_type THEN 1 ELSE 0 END AS Service_type_Diff
			, A.RPR_revenue			AS Orig_Revenue
			, B.RPR_Revenue			AS Upd_Revenue
			, B.Clearance_revenue	AS Upd_Clearance_Revenue
			, B.RPR_Revenue + B.Clearance_revenue AS Upd_Total_Revenue
			, CASE WHEN A.RPR_Revenue <> B.RPR_Revenue + B.Clearance_revenue THEN 1 ELSE 0 END AS RPR_Revenue_Diff
			, A.Unit_Days		AS Orig_Unit_Days
			, B.Unit_Days		AS Upd_Unit_Days
			, A.OHS_Days		AS Orig_OHS_Days
			, B.OHS_Days		AS Upd_OHS_Days
	FROM #TBL_START A
		JOIN #TBL_CURRENT B ON B.WO_No = A.WO_No
) X
WHERE ((AA_Diff + Cust_no_Diff + Comp_no_Diff + Period_Diff + Service_type_Diff + Service_Date_Diff + RPR_Revenue_Diff > 0) AND @PARM_DIFF = 1
	OR @PARM_DIFF IS NULL)
--AND WO_No = @PARM_EVENTID
ORDER BY Orig_Service_Date
		, WO_No

DROP TABLE #TBL_START
DROP TABLE #TBL_CURRENT
