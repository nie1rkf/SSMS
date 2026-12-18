
DECLARE	@PARM_Period		VARCHAR(20)
DECLARE @PARM_StartLogDate	DATETIME
DECLARE @PARM_WOStatus		INT
DECLARE @PARM_services		VARCHAR(20)
DECLARE @PARM_DIFF			INT

SET @PARM_Period		= 'Period 10 2020'
SET @PARM_StartLogDate	= '9/27/2020'
SET @PARM_WOStatus		= 1
SET @PARM_services		= 'AUDIO'
SET @PARM_DIFF			= 1

DECLARE @PARM_Start	DATETIME
DECLARE @PARM_Stop	DATETIME
DECLARE @PARM_BLStart	DATETIME
DECLARE @PARM_BLStop	DATETIME

SET @PARM_Start		= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_Period)
SET @PARM_Stop		= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_Period)
SET @PARM_BLStart	= DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_Start) - 1, 0)
SET @PARM_BLStop	= @PARM_Stop

IF OBJECT_ID('tempdb..#TBL_START') IS NOT NULL
    DROP TABLE #TBL_START

CREATE TABLE #TBL_START
(
	WO_No			VARCHAR(20)
	, WO_Status		VARCHAR(20)
	, Service_Date	DATETIME
	, CSC			VARCHAR(65)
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
	, CSC				VARCHAR(65)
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
			, R.Status AS WO_Status
			, R.Service_Date
			, R.AA AS CSC
			, R.Cust_no
			, R.Customer
			, R.Comp_no
			, R.Company
			, R.Service_type
			, R.RPR_revenue
			, COALESCE(R.Unit_Days, 0)	AS Unit_Days
			, COALESCE(R.OHS_days, 0)	AS OHS_days
	FROM MIS_Reports.dbo.RPR_WO_DailyLog R
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = R.WO_no COLLATE Latin1_General_CI_AS
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = R.WO_No COLLATE Latin1_General_CI_AS
	WHERE ((R.Service_Date BETWEEN @PARM_Start AND @PARM_Stop 
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'REQUESTED', 'VERBAL'))
		OR (R.Service_Date BETWEEN @PARM_BLStart AND @PARM_BLStop 
			AND S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')))
		AND CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry)) = @PARM_StartLogDate
		AND ('ALL' in (@PARM_services) OR R.Service_type in (@PARM_services))

--SELECT * FROM #TBL_START where wo_no = '492672' where WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL')

INSERT INTO #TBL_CURRENT
	SELECT	WOH.No_							AS WO_No
			, S.WO_Status					AS WO_Status
			, S.Service_Date				AS Service_Date
			, WOH.[Account Administrator]	AS CSC
			, WOH.[Customer No_]			AS Cust_no
			, WOH.[Customer Name]			AS Customer
			, C.[Company No_]				AS Comp_no
			, C.[Company Name]				AS Company
			, WOH.service_type				AS Service_type
			, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
				ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END	AS RPR_revenue
			, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) ELSE 0 END AS Clearance_revenue
			, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)					AS Unit_days
			, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)			AS OHS_days
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN #TBL_START T ON T.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS

 --SELECT * FROM #TBL_CURRENT where WO_No = @PARM_EVENTID

--Delta
SELECT	WO_No
		, Orig_CSC
		, Upd_CSC
		, CSC_Diff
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
		, Status_Diff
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
		, CASE	WHEN Upd_Status IN ('LOST', 'CANCELLED') THEN Orig_Revenue * -1
				ELSE Upd_Total_Revenue - Orig_Revenue END AS Delta_Revenue
		, RPR_Revenue_Diff
		, Orig_Unit_Days
		, Upd_Unit_Days
		, Orig_OHS_Days
		, Upd_OHS_Days
FROM
(
	SELECT	A.WO_No
			, A.CSC				AS Orig_CSC
			, B.CSC				AS Upd_CSC
			, CASE WHEN A.CSC <> B.CSC THEN 1 ELSE 0 END AS CSC_Diff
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
			, CASE WHEN A.WO_Status <> B.WO_Status THEN 1 ELSE 0 END AS Status_Diff
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(A.Service_Date) AS Orig_Period
			, MIS_Reports.dbo.uf_NAV_AccountingPeriod(B.Service_Date) AS Upd_Period
			, CASE WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriod(A.Service_Date) <> MIS_Reports.dbo.uf_NAV_AccountingPeriod(B.Service_Date) THEN 1 ELSE 0 END AS Period_Diff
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
WHERE ((CSC_Diff + Cust_no_Diff + Comp_no_Diff + Status_Diff + Period_Diff + Service_type_Diff + Service_Date_Diff + RPR_Revenue_Diff > 0) AND @PARM_DIFF = 1
	OR @PARM_DIFF IS NULL)
	AND WO_No <> 'NON-WO TIME'
	AND ((Orig_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_WOStatus = 1) OR @PARM_WOStatus = 0)
ORDER BY Orig_Service_Date
		, WO_No