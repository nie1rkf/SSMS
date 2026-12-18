
DECLARE @PARM_LogEntry	DATETIME
DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_ServiceType	VARCHAR(20)

SET @PARM_LogEntry = '10/30/2016'		-- '8/28/2016'
SET @PARM_PERIOD	= 'PERIOD 11 2016'
SET @PARM_ServiceType	= 'AUDIO'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)

SELECT *
FROM
(
	SELECT	WO_No
			, CSC
			, Customer_No
			, Customer_Name
			, RPR_Service_Type
			, WOH_Service_Type
			, RPR_Service_Period	
			, WOH_Service_Period
			, RPR_Service_Date
			, WOH_Service_Date
			, RPR_WO_Status
			, WOH_WO_Status
			, RPR_Reason_Code
			, WOH_Reason_Code
			, WOH_Date_Lost
			, CONVERT(INT, RPR_revenue_OLD) AS RPR_revenue_OLD
			, CONVERT(INT, RPR_revenue_NEW) AS RPR_revenue_NEW
			, CASE	WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date > WOH_Service_Date AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED') THEN 1
					WHEN RPR_Service_Period = WOH_Service_Period AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED') THEN 2
					WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date < WOH_Service_Date AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED') THEN 3
					WHEN RPR_Service_Period = WOH_Service_Period AND WOH_WO_Status IN ('OPEN', 'REQUESTED') THEN 4
					WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date < WOH_Service_Date AND WOH_WO_Status IN ('OPEN', 'REQUESTED') THEN 5
					WHEN WOH_WO_Status = 'CANCELLED' THEN 6
					WHEN WOH_WO_Status = 'LOST' THEN 7 END AS RPT_GROUP

			, CASE	WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date > WOH_Service_Date AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED') THEN 'BOOKED Previous Period'
					WHEN RPR_Service_Period = WOH_Service_Period AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED') THEN 'BOOKED Current Period'
					WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date < WOH_Service_Date AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED') THEN 'BOOKED Future Period'
					WHEN RPR_Service_Period = WOH_Service_Period AND WOH_WO_Status IN ('OPEN', 'REQUESTED') THEN 'Current Backlog'
					WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date < WOH_Service_Date AND WOH_WO_Status IN ('OPEN', 'REQUESTED') THEN 'Future BackLog'
					WHEN WOH_WO_Status = 'CANCELLED' THEN 'Cancelled Revenue'
					WHEN WOH_WO_Status = 'LOST' THEN 'Lost Revenue' END AS RPT_GROUP_Heading

			, CASE	WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date > WOH_Service_Date AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED')
					THEN CONVERT(INT, RPR_revenue_NEW) END AS Previous_BOOKED
			
			, CASE	WHEN RPR_Service_Period = WOH_Service_Period AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED')
					THEN CONVERT(INT, RPR_revenue_NEW) END AS Current_BOOKED

			, CASE	WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date < WOH_Service_Date AND WOH_WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED')
					THEN CONVERT(INT, RPR_revenue_NEW) END AS Future_BOOKED
			
			, CASE	WHEN RPR_Service_Period = WOH_Service_Period AND WOH_WO_Status IN ('OPEN', 'REQUESTED')
					THEN CONVERT(INT, RPR_revenue_OLD) END AS Current_BackLog
			
			, CASE	WHEN RPR_Service_Period <> WOH_Service_Period AND RPR_Service_Date < WOH_Service_Date AND WOH_WO_Status IN ('OPEN', 'REQUESTED')
					THEN CONVERT(INT, RPR_revenue_OLD) END AS Future_BackLog
			
			, CASE WHEN WOH_WO_Status = 'CANCELLED' THEN CONVERT(INT, RPR_revenue_OLD) END AS Cancelled_Revenue
			
			, CASE WHEN WOH_WO_Status = 'LOST' THEN CONVERT(INT, RPR_revenue_OLD) END AS Lost_Revenue
	FROM
	(
		SELECT	RPR.WO_no			AS WO_No
				, RPR.AA			AS CSC
				, WOH.[Account Administrator] AS WOH_CSC
				, COMP.No_			AS Company_No
				, COMP.Name			AS Company_Name
				, C.No_				AS Customer_No
				, C.Name			AS Customer_Name
				, RPR.service_type	AS RPR_Service_Type
				, WOH.service_type	AS WOH_Service_Type
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(RPR.Service_Date) AS RPR_Service_Period
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S1.Service_Date) AS WOH_Service_Period
				, RPR.Service_Date	AS RPR_Service_Date
				, S1.Service_Date	AS WOH_Service_Date
				, RPR.Status		AS RPR_WO_Status
				, S1.WO_Status		AS WOH_WO_Status
				, RPR.reason_code	AS RPR_Reason_Code
				, WOH.[Reason Code]	AS WOH_Reason_Code
				, NULLIF(WOH.date_lost, '17530101') AS WOH_Date_Lost
				, RPR.RPR_revenue AS RPR_revenue_OLD
				, CASE WHEN S1.WO_Status = 'LOST' THEN 0 ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(RPR.WO_no, 1, 0) END AS RPR_revenue_NEW
		FROM MIS_Reports.dbo.RPR_WO_DailyLog RPR
			INNER JOIN dbo.Examinetics$Contact C 
				INNER JOIN dbo.Examinetics$Contact COMP ON COMP.No_ = C.[Company No_] 
				INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
					ON C.No_ = RPR.Cust_no COLLATE Latin1_General_CI_AS
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = RPR.WO_no COLLATE Latin1_General_CI_AS
			INNER JOIN dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = WOH.No_
					ON WOH.No_ = RPR.WO_no COLLATE Latin1_General_CI_AS
						AND WOH.service_type <> 'PROSVCS'
		WHERE CONVERT(DATETIME, CONVERT(DATE, LOG_ENTRY)) = @PARM_LogEntry
			AND RPR.Status = 'OPEN'
			AND RPR.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND C.No_ <> '100000'
			AND RPR.service_type IN (@PARM_ServiceType)
			AND CUS.[Credit Limit (LCY)] = 0
	) T
) A
ORDER BY RPT_GROUP
		, CSC
		, WO_No