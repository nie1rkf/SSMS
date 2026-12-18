DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/1/2017'
SET @PARM_STOP	= '1/28/2017'

			SELECT	DATEADD(d, - DATEPART(dw, test_date) + 1, test_date) AS FirstDay
					, SUM(CASE WHEN (DATEPART(weekday, test_date) IN (2,3,4,5,6)) THEN 1 ELSE 0 END) - SUM(MIS_Reports.dbo.uf_NAV_DateHoliday(test_date, 1)) AS WorkDays
			FROM
			(
				SELECT	DATEADD(DAY, date_index -1, @PARM_START) AS Test_Date
				FROM MIS_Reports.dbo.Date_Index
			) DTS
			WHERE Test_Date <= @PARM_STOP
			GROUP BY DATEADD(d, - DATEPART(dw, test_date) + 1, test_date)
			ORDER BY DATEADD(d, - DATEPART(dw, test_date) + 1, test_date)


--SELECT			RES_no, MAX(RES_type) AS RES_type, service_date,
--				MIN(start_plan) AS start_time, 
--				{fn WEEK(service_date)} AS service_week,
--				DATEPART(weekday, service_date) AS service_weekday,
--				dbo.uf_NAV_AccountingPeriodNo(service_date) AS service_month,
--				dbo.uf_NAV_AccountingPeriodYear(service_date) AS service_year,

--				SUM(PROD_Days_plan) AS PROD_Days_plan,

--				dbo.uf_NAV_RSE_ShiftSize(SUM(NonPROD_Hours_plan), NULL, 0) AS NonPROD_Days_plan,

--				SUM(PROD_Days_actual) AS PROD_Days_actual,

--				dbo.uf_NAV_RSE_ShiftSize(SUM(NonPROD_Hours_actual), NULL, 0) AS NonPROD_Days_actual,
--				dbo.uf_NAV_RSE_ShiftSize(SUM(PROD_Hours_plan) + SUM(NonPROD_Hours_plan), NULL, 1) AS CAP_Days_plan,
--				dbo.uf_NAV_RSE_ShiftSize(SUM(PROD_Hours_actual) + SUM(NonPROD_Hours_actual), NULL, 1) AS CAP_Days_actual,
--				SUM(PROD_Hours_plan) AS PROD_Hours_plan,
--				SUM(NonPROD_Hours_plan) AS NonPROD_Hours_plan,
--				SUM(PROD_Hours_actual) AS PROD_Hours_actual,
--				SUM(NonPROD_Hours_actual) AS NonPROD_Hours_actual,
--				dbo.uf_NAV_RSE_ShiftSize(SUM(NonCAP_Hours_plan), NULL, 2) AS NonCAP_Days_plan,
--				dbo.uf_NAV_RSE_ShiftSize(SUM(NonCAP_Hours_actual), NULL, 2) AS NonCAP_Days_actual,
--				SUM(NonCAP_Hours_plan) AS NonCAP_Hours_plan,
--				SUM(NonCAP_Hours_actual) AS NonCAP_Hours_actual
--FROM			(
SELECT	RSE.RES_No
		, RSE.RES_Name
		, RSE.WO_No
		, RSE.Service_Date
		, RSE.DateStr
		, RSE.Service_Week
		, RSE.FirstDay
		, SUM(RSE.Billable_Duration_Plan) AS PROD_Hours_Plan
		, SUM(RSE.Billable_Duration_Actual) AS PROD_Hours_Actual
		, SUM(RSE.NonBillable_Duration_Plan) AS NonPROD_Hours_Plan
		, SUM(RSE.NonBillable_Duration_Actual) AS NonPROD_Hours_Actual
		, SUM(RSE.Billable_Duration_Plan) + SUM(NonBillable_Duration_Plan) AS Total_Hours_Plan
		, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.Billable_Duration_Plan), WO_no, 0) AS PROD_Days_Plan
		, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.Billable_Duration_Actual), WO_no, 0) AS PROD_Days_Actual
		, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.Billable_Duration_Plan) + SUM(RSE.NonBillable_Duration_Plan), NULL, 1) AS CAP_Days_Plan
		, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.Billable_Duration_Actual) + SUM(RSE.NonBillable_Duration_Actual), NULL, 1) AS CAP_Days_Actual
		, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.NonCapacity_Duration_plan), NULL, 2) AS NonCAP_Days_Plan
		, MIS_Reports.dbo.uf_NAV_RSE_ShiftSize(SUM(RSE.NonCapacity_Duration_actual), NULL, 2) AS NonCAP_Days_Actual
--		, SUM(NonCapacity_Duration_plan) AS NonCAP_Hours_plan
--		, SUM(NonCapacity_Duration_actual) AS NonCAP_Hours_actual
		, MIS_Reports.dbo.uf_NAV_DateDays(DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date), DATEADD(d, 6, DATEADD(d, - (DATEPART(weekday, service_date) -1), service_date)), 'FULL') AS workdays
		, D.WorkDays
FROM
(
	SELECT	RSE.No_ AS RES_No
			, R.Name AS RES_Name
			, WOH.No_ AS WO_No
			, RSE.Date AS Service_Date
			, LEFT(CONVERT(varchar(20), RSE.Date, 1), 5) AS DateStr
			, DATEPART(WEEK, RSE.Date) AS Service_Week
			, DATEADD(d, - DATEPART(dw, RSE.Date) + 1, RSE.Date) AS FirstDay
			, CASE WHEN RSE.Purpose =  'SHIFT' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[Start Time], RSE.[Stop Time]) ELSE 0 END AS Billable_Duration_Plan
			, CASE WHEN RSE.Purpose =  'SHIFT' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.start_actual, RSE.stop_actual) ELSE 0 END AS Billable_Duration_Actual
			, CASE WHEN RSE.Purpose <> 'SHIFT' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[Start Time], RSE.[Stop Time]) ELSE 0 END AS NonBillable_Duration_Plan
			, CASE WHEN RSE.Purpose <> 'SHIFT' THEN MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.start_actual, RSE.stop_actual) ELSE 0 END AS NonBillable_Duration_Actual
			, CASE WHEN RSE.Purpose IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN') THEN MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[Start Time], RSE.[Stop Time]) ELSE 0 END AS NonCapacity_Duration_plan
			, CASE WHEN RSE.Purpose IN ('PTO','ROTATION','UNSCHED_PTO','JURY','BEREAVEMENT','DOWN') THEN MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.start_actual, RSE.stop_actual) ELSE 0 END AS NonCapacity_Duration_actual
	FROM dbo.[Examinetics$Resource Schedule Entry] RSE
		INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.No_ = RSE.[Work Order No_]
		INNER JOIN dbo.Examinetics$Resource R ON R.No_ = RSE.No_
	WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
		AND RSE.Type = 1
		AND WOH.service_type = 'AUDIO'
		AND S.WO_Status IN ('BOOKED', 'SCHEDULED', 'SERVICED', 'CLOSED')
		--AND WOH.[Account Administrator] = 'AHEADY'
		AND RSE.No_ = '100157'
) RSE
	INNER JOIN
		(
			SELECT	DATEADD(d, - DATEPART(dw, test_date) + 1, test_date) AS FirstDay
					, SUM(CASE WHEN (DATEPART(weekday, test_date) IN (2,3,4,5,6)) THEN 1 ELSE 0 END) - SUM(MIS_Reports.dbo.uf_NAV_DateHoliday(test_date, 1)) AS WorkDays
			FROM
			(
				SELECT	DATEADD(DAY, date_index -1, @PARM_START) AS Test_Date
				FROM MIS_Reports.dbo.Date_Index
			) DTS
			WHERE Test_Date <= @PARM_STOP
			GROUP BY DATEADD(d, - DATEPART(dw, test_date) + 1, test_date)
		) D ON D.FirstDay = RSE.FirstDay
GROUP BY RSE.RES_No
		, RSE.RES_Name
		, RSE.WO_No
		, RSE.Service_Date
		, RSE.DateStr
		, RSE.Service_Week
		, RSE.FirstDay
		, D.WorkDays
ORDER BY Service_Date
--					GROUP BY	RES_no, WO_no, service_date
--				) AS RSE_byWO
--GROUP BY	RES_no, service_date
