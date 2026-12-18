DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_Service_Type	VARCHAR(20)
DECLARE @PARM_GROUP			VARCHAR(20)
DECLARE @PARM_REGIONS		VARCHAR(20)

SET @PARM_START			= '12/27/2015'
SET	@PARM_STOP			= '8/27/2016'
SET @PARM_Service_Type	= 'AUDIO'
SET @PARM_GROUP			= 'AE'
SET @PARM_REGIONS		= '100819'

IF @PARM_GROUP = 'AE'
BEGIN
	SELECT	dbo.uf_NAV_AccountingPeriodNo(WOH.[Service Start Date]) AS Period
			, WOH.No_					AS WO_No
			, REG.region_no				AS Region_No
			, REG.name					AS Region_Name
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service Start Date]	AS Service_End_Date
			, WOH.service_type			AS Service_Type
			, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_revenue
			, WOH.[Account Administrator] AS AA
			, S.WO_Status
			, SUM(CASE WHEN dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) > 0		THEN dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)		ELSE 0 END) AS Unit_Days
			, SUM(CASE WHEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) > 0	THEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)	ELSE 0 END) AS OHS_Days
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN	EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND (WOH.service_type = @PARM_Service_Type OR @PARM_Service_Type = 'ALL') 
		AND S.WO_Status IN ('OPEN')
		AND REG.region_no IN (@PARM_REGIONS)
	GROUP BY dbo.uf_NAV_AccountingPeriodNo(WOH.[Service Start Date])
			, WOH.No_					
			, REG.region_no				
			, REG.name					
			, WOH.[Service Start Date]	
			, WOH.service_type			
			, WOH.[Account Administrator]
			, S.WO_Status
	ORDER BY AA
			, Region_Name
			, Period
END
ELSE
IF @PARM_GROUP = 'REGIONS'
BEGIN 
	SELECT	dbo.uf_NAV_AccountingPeriodNo(WOH.[Service Start Date]) AS Period
			, WOH.No_					AS WO_No
			, REG.region_no				AS Region_No
			, REG.name					AS Region_Name
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service Start Date]	AS Service_End_Date
			, WOH.service_type			AS Service_Type
			, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_revenue
			, WOH.[Account Administrator] AS AA
			, S.WO_Status
			, SUM(CASE WHEN dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) > 0		THEN dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)		ELSE 0 END) AS Unit_Days
			, SUM(CASE WHEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) > 0	THEN dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_)	ELSE 0 END) AS OHS_Days
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN	EXAM_PROD.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
	WHERE WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND (WOH.service_type = @PARM_Service_Type OR @PARM_Service_Type = 'ALL') 
		AND S.WO_Status IN ('OPEN')
		AND REG.region_no IN (@PARM_REGIONS)
	GROUP BY dbo.uf_NAV_AccountingPeriodNo(WOH.[Service Start Date])
			, WOH.No_					
			, REG.region_no				
			, REG.name					
			, WOH.[Service Start Date]	
			, WOH.service_type			
			, WOH.[Account Administrator]
			, S.WO_Status
	ORDER BY Region_Name
			, Period
END