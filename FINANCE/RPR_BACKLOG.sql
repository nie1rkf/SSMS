DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SCHED		VARCHAR(20)
DECLARE @PARM_SERVICE	VARCHAR(20)
DECLARE @PARM_TYPE		VARCHAR(20)
DECLARE @PARM_CINTAS	INT

SET @PARM_START	= '1/1/2017'
SET	@PARM_STOP	= '12/31/2017'
SET @PARM_SCHED = 'OPEN'
SET @PARM_SCHED = 'NOTBOOKED'
--SET @PARM_SCHED = 'BOOKED'
--SET @PARM_TYPE = 'EXISTING'
SET @PARM_SERVICE = 'AUDIO'
SET @PARM_CINTAS = 0

SELECT	Service_Type
		, Service_Year
		, Service_Period
		, CSC
		, Region_Name
		, Service_Date
		, Comp_No
		, Comp_Name
		, WO_No
		, WO_Status
		, Unit_Days
		, OHS_Days
		, RPR_revenue
		, CASE WHEN Warning_Flag = 1 THEN Unit_Days		ELSE 0 END AS Warning_Unit_Days
		, CASE WHEN Warning_Flag = 1 THEN OHS_Days		ELSE 0 END AS Warning_OHS_Days
		, CASE WHEN Warning_Flag = 1 THEN RPR_revenue	ELSE 0 END AS Warning_RPR_revenue
		, New_Customer
		, Facility
		, Service_City
		, Service_State
		, CASE WHEN Warning_Flag = 1 THEN 'Potential For LOST' END AS Warning_Flag
FROM
(
	SELECT	WOH.service_type				AS Service_Type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Date) AS Service_Year
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Service_Period
			, WOH.[Account Administrator]	AS CSC
			, REG.name						AS Region_Name
			, S.Service_Date				AS Service_Date
			, CON.[Company No_]				AS Comp_No
			, CON.[Company Name]			AS Comp_Name
			, WOH.No_						AS WO_No
			, S.WO_Status					AS WO_Status
			, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_))			AS Unit_Days
			, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_))	AS OHS_Days
			, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')
				ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
			, WOH.[New Customer]	AS New_Customer
			, WOH.[Customer Name] + ' (' + WOH.[Customer No_] + ')' AS Facility
			, WOH.[Service City]	AS Service_City
			, WOH.[Service State]	AS Service_State
			, WOH.Warning_Flag		AS Warning_Flag
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact CON 
				INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = CON.No_
			ON CON.No_  = WOH.[Customer No_]
		LEFT OUTER JOIN	dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
	WHERE (S.Service_Date BETWEEN DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_START), 0)) AND DATEADD(YEAR, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, @PARM_STOP) + 1, -1))
			OR S.Service_Date BETWEEN @PARM_START AND @PARM_STOP)
		AND CUS.[Credit Limit (LCY)] = 0 -- Not on Credit Hold
		AND WOH.service_type IN (@PARM_SERVICE)
		AND (WOH.[New Customer] = @PARM_TYPE OR @PARM_TYPE IS NULL)
		AND ((WOH.[Source] = 'CINTAS'  AND @PARM_CINTAS = 1) OR @PARM_CINTAS = 0)
		AND ((S.WO_Status IN ('OPEN') AND @PARM_SCHED = 'OPEN')
			OR (S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_SCHED = 'NOTBOOKED')
			OR (S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED') AND @PARM_SCHED = 'BOOKED'))
) RPR
ORDER BY Service_Type
		, Service_Year
		, Service_Period