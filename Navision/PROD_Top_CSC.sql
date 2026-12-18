DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SERVICE_TYPE	VARCHAR(20)
DECLARE @PARM_STATUS		VARCHAR(20)

SET @PARM_START			= '9/30/2018'
SET @PARM_STOP			= '10/27/2018'
SET @PARM_SERVICE_TYPE	= 'AUDIO'
SET @PARM_STATUS		= 'SERVICED'

SELECT	Service_Type
		, CSC
		, Period
		, Cust_No
		, Customer_Name
		, Customer_City
		, Customer_State
		, RPR_revenue
		, WO_No
		, Region_Name
		, Region_Type
		, CASE WHEN Region_Type IN ('HUB_HOME', 'HUB_AWAY') THEN RPR_revenue ELSE 0 END as HS_Rev
		, CASE WHEN Region_Type = 'ROUTED' THEN RPR_revenue ELSE 0 END as RT_Rev
        , CASE WHEN Region_Type = 'SPECIAL' THEN RPR_revenue ELSE 0 END as SP_Rev
		, CASE WHEN Region_Type NOT IN ('HUB_HOME', 'HUB_AWAY', 'ROUTED', 'SPECIAL') THEN RPR_revenue ELSE 0 END as OT_Rev
FROM
(
	SELECT  WOH.Service_type AS Service_Type
			, WOH.[Account Administrator] AS CSC
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
			, WOH.[Customer No_] AS Cust_No
			, WOH.[Customer Name] AS Customer_Name
			, WOH.[Service City] AS Customer_City
			, WOH.[Service State] AS Customer_State
			, CASE	WHEN WOH.service_type IN ('MMP', 'XRAY')
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') END AS RPR_revenue
			, WOH.No_ AS WO_No
			, RM.name AS Region_Name
			, RM.type AS Region_Type
	FROM  dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
	WHERE S.WO_Status IN (@PARM_STATUS)
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN (@PARM_SERVICE_TYPE)
) T
ORDER BY RPR_revenue DESC
