declare @PARM_start			datetime
declare @PARM_stop			datetime
declare @PARM_StartLogDate	datetime
declare @PARM_StopLogDate	datetime

set @PARM_start = '12/29/2013'
set @PARM_stop = '7/26/2014'
set @PARM_StartLogDate = '10/12/2013'
set @PARM_StopLogDate = '7/14/2014'

DECLARE @VAR_FIRST_DAY TABLE
(
	WO_No			VARCHAR(20)
	, [Status]		VARCHAR(20)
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

DECLARE @VAR_SECOND_DAY TABLE
(
	WO_No			VARCHAR(20)
	, [Status]		VARCHAR(20)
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

INSERT INTO @VAR_FIRST_DAY
	SELECT	WO_No
			, [Status]
			, Service_Date
			, AA
			, Cust_no
			, Customer
			, Comp_no
			, Company
			, Service_type
			, RPR_revenue
			, Unit_Days
			, OHS_days
	FROM dbo.RPR_WO_DailyLog
	WHERE Log_Entry = @PARM_StartLogDate
		AND Service_Date BETWEEN @PARM_Start AND @PARM_Stop
		AND [Service_type] IN ('AUDIO','MMP')

IF @PARM_StopLogDate IS NOT NULL
BEGIN
	INSERT INTO @VAR_SECOND_DAY
		SELECT	WO_No
				, [Status]
				, Service_Date
				, AA
				, Cust_no
				, Customer
				, Comp_no
				, Company
				, Service_type
				, RPR_revenue
				, Unit_Days
				, OHS_days
		FROM dbo.RPR_WO_DailyLog
		WHERE Log_Entry = @PARM_StopLogDate
			AND Service_Date BETWEEN @PARM_Start AND @PARM_Stop
			AND [Service_type] IN ('AUDIO','MMP')
END
ELSE
BEGIN
	INSERT INTO @VAR_SECOND_DAY
		SELECT	WO_No
				, [Status]
				, Service_Date
				, AA
				, Cust_no
				, Customer
				, Comp_no
				, Company
				, Service_type
				, RPR_revenue
				, dbo.uf_NAV_WOL_TotalDayRates(WO_No) AS Unit_days
				, dbo.uf_NAV_WOL_TotalOHSReq_Actual(WO_No) AS OHS_days
		FROM dbo.uf_NAV_RPR_WOs(@PARM_Start, @PARM_Stop)
	WHERE [Service_type] IN ('AUDIO','MMP')
END

--Delta
SELECT	SD.WO_No
		, SD.AA
		, SD.Cust_no AS ORG9_ID
		, SD.Customer AS ORG9_NAME
		, SD.Comp_no AS ORG2_ID
		, SD.Company AS ORG2_NAME
		, FD.[Status] As Orig_Status
		, SD.[Status] As Upd_Status
		, dbo.uf_NAV_AccountingPeriod(FD.Service_Date) As Orig_Period
		, dbo.uf_NAV_AccountingPeriod(SD.Service_Date) As Upd_Period
		, FD.Service_type As Orig_Service_Type
		, SD.Service_Type As Upd_Service_Type
		, FD.RPR_revenue As Orig_Revenue
		, SD.RPR_Revenue As Upd_Revenue
		, FD.Unit_Days As Orig_Unit_Days
		, SD.Unit_Days As Upd_Unit_Days
		, FD.OHS_days As Orig_OHS_Days
		, SD.OHS_Days As Upd_OHS_Days
FROM @VAR_SECOND_DAY SD
	JOIN @VAR_FIRST_DAY FD ON FD.WO_No = SD.WO_No
WHERE (SD.Service_Type IN ('AUDIO','MMP') OR FD.Service_Type IN ('AUDIO','MMP'))
	AND ((FD.RPR_revenue <> SD.RPR_Revenue)
		OR (SD.Status In('LOST','CANCELLED') AND (FD.Status <> SD.Status)))
		OR ((dbo.uf_NAV_AccountingPeriod(FD.Service_Date) <> dbo.uf_NAV_AccountingPeriod(SD.Service_Date)))
ORDER BY SD.Service_Type
		, dbo.uf_NAV_AccountingPeriod(SD.[Service_Date])