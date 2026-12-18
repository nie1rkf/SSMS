DECLARE @PARM_CSC		VARCHAR(65)
DECLARE @PARM_STATUS	VARCHAR(20)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_CSC		= 'KELLY.LUTHER'
SET @PARM_STATUS	= 'BOOKED'
SET @PARM_START		= '1/1/2019'
SET @PARM_STOP		= '12/31/2019'

SELECT *
FROM
(
	SELECT	C.[Company No_]				AS Company_No
			, C.[Company Name]			AS Company_Name
			, WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, WOH.[Service Address]		AS Customer_Address
			, WOH.[Service City]		AS Customer_City
			, WOH.[Service State]		AS Customer_State
			, WOH.[Service Post Code]	AS Customer_Zip
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, WOH.No_					AS WO_No
			--, S.WO_Status				AS WO_Status
			, CASE	WHEN WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN 'OPEN'
					WHEN WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED') THEN 'BOOKED'
					ELSE WO_Status END AS WO_Status
			, WOH.service_type			AS Service_Type
			, REG.name					AS Region_Name
			, WOH.Source				AS WOH_Source
			-- Add Previous WO_No
			, (	SELECT MAX([Service End Date]) 
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH1
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S1 ON S1.WO_No = WOH1.No_
				WHERE WOH1.[Customer No_] = WOH.[Customer No_]
					AND WOH1.[Service Start Date] < WOH.[Service Start Date]
					AND WOH1.variance <> 'MAKEUP'
					AND WOH1.service_type IN ('AUDIO', 'MMP', 'XRAY')
					AND S1.WO_Status = 'CLOSED') AS Previous_Service_Date
			, WOH_CON.[Name]			AS SiteContact
			, WOH_CON.[Phone No_]		AS SiteContact_Phone
			, WOH_CON.[E-Mail]			AS SiteContact_Email
			, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_))				AS WOL_Unit_Days
			, CONVERT(DEC(10,1), COALESCE(MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'UNIT'), 0))	AS RSE_Unit_Days
			, CONVERT(DEC(10,1), MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_))		AS WOL_OHS_Days
			, CONVERT(DEC(10,1), COALESCE(MIS_Reports.dbo.uf_NAV_RSE_TotalUnitOHSDays(WOH.No_, 'OHS'), 0))	AS RSE_OHS_Days
			, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))			AS RPR_revenue
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt REG ON REG.region_no = WOH.region_no
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] WOH_CUST 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact WOH_CON ON WOH_CON.No_ = WOH_CUST.[Site Contact No_]
			ON WOH_CUST.No_ = WOH.[Customer No_]
	WHERE WOH.[Account Administrator] like @PARM_CSC
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
) X
WHERE X.WO_Status IN (@PARM_STATUS)
ORDER BY X.Service_Start_Date


--SELECT DISTINCT CASE WHEN WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN 1
--					WHEN WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED') THEN 2
--					ELSE 9 END AS WO_Status_Sort
--		, CASE	WHEN WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN 'OPEN'
--				WHEN WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED') THEN 'BOOKED'
--				ELSE WO_Status END AS WO_Status
--FROM EXM_NAVISION.dbo.uv_WO_Status
--ORDER BY CASE WHEN WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') THEN 1
--					WHEN WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED') THEN 2
--					ELSE 9 END
--		, WO_Status

