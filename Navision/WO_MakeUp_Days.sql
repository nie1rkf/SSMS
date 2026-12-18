DECLARE @PARM_PERIOD	VARCHAR(31)
SET @PARM_PERIOD	= 'PERIOD 1 2016'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_PERIOD)


SELECT	WOH.No_							AS WO_No
		, WOH.[Account Administrator]	AS AE
		, S.Service_Start_Date			AS Service_Start_Date
		, S.Service_End_Date			AS Service_End_Date
		, WOH.date_booked				AS Booked_Date
		, CASE WHEN S.WO_Status = 'SCHEDULED' THEN 'BOOKED' ELSE S.WO_Status END AS WO_Status
		, WOH.variance					AS Variance
		, WOH.[Months to Reschedule]	AS Months_To_Reschedule
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Projected_Revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
WHERE WOH.date_booked BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
	AND WOH.variance = 'MAKEUP'
	AND WOH.[Months to Reschedule] > 0
ORDER BY WOH.No_
