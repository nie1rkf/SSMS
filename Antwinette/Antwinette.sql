/*
SELECT  'Actual' AS Plan_Type
		, WOH.No_ AS WO_No
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Start_Date) as Yr
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Start_Date) as Period
		, S.Service_Start_Date
		, S.Service_End_Date
		, S.WO_Status
		, WOH.[Account Administrator] AS CSC
		, CASE WHEN S.WO_Status = 'LOST' THEN 'LOST' 
			WHEN WOH.[New Customer] = 'EXISTING' THEN 'PLAN'
			ELSE 'NEW' END AS Revenue_Status
		, C.[Company No_] AS Company_No
		, COM.Name AS Company_Name
		, C.No_ AS Customer_No
		, C.Name AS Customer_Name
		, RM.name AS Region_Name
		, RM.region_no AS Region_No
		, RM.type AS Region_Type
		, CASE WHEN S.WO_Status = 'LOST' THEN -1 * CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))
			ELSE CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) END AS RPR_revenue
		, RSE.UNIT_No
		, RSE.DRIVE
		, RSE.SHIFT
		, MIS_Reports.dbo.uf_NAV_RSE_TotalDayShifts(WOH.No_) AS SHIFT_Days
		, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS UNIT_Days
		, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS OHS_Days
		, LTRIM(RTRIM(STUFF((SELECT DISTINCT ', ' + Description FROM dbo.[Examinetics$Resource Schedule Entry] WHERE Purpose = 'SHIFT' AND Type = 1 AND [Work Order No_] = WOH.No_ FOR XML PATH('')),1,1,''))) AS OHS_Name
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.Examinetics$Contact C 
		INNER JOIN dbo.Examinetics$Contact COM ON COM.No_ = C.[Company No_]	
			ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
	INNER JOIN 
		(
			SELECT	WO_No
					, UNIT_No
					, SUM(DRIVE) AS DRIVE
					, SUM(SHIFT) AS SHIFT
			FROM
			(
				SELECT DISTINCT [Work Order No_] AS WO_No
						, No_ AS UNIT_No
						, CASE WHEN Purpose = 'DRIVE' THEN SUM(Duration) ELSE 0 END AS DRIVE
						, CASE WHEN Purpose = 'SHIFT' THEN SUM(Duration) ELSE 0 END AS SHIFT
				FROM dbo.[Examinetics$Resource Schedule Entry] 
				WHERE Type = 2
				GROUP BY [Work Order No_]
						, No_
						, Purpose
			) X
			GROUP BY WO_No
					, UNIT_No
		) RSE ON RSE.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN '1/1/2017' AND '1/28/2017' 
	AND WOH.service_type = 'MMP' 
ORDER BY UNIT_No
		, Service_Start_Date
		
*/

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = CONVERT(DATETIME, CONVERT(DATE, (SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriodStart(GETDATE()))))
SET @PARM_STOP = CONVERT(DATETIME, CONVERT(DATE, (SELECT MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(GETDATE()))))

; WITH CTE
AS
(
	SELECT DATEADD(DAY, 7 - DATEPART(WEEKDAY, @PARM_START), @PARM_START) AS WE
	
	UNION ALL
	SELECT DATEADD(DAY, 7, WE) AS WE
	FROM CTE
	WHERE  DATEADD(DAY, 7, WE) <=@PARM_STOP

)

--SELECT * FROM CTE

SELECT  Service_Type
		, Revenue_Status
		, Plan_Type
		, Yr
		, Period
		, WE
		, SUM(RPR_revenue) AS RPR_revenue
		--, SUM(UNIT_Days) AS UNIT_Days
		--, SUM(OHS_Days ) AS OHS_Days
FROM
(
	SELECT  WOH.service_type AS Service_Type
			, CASE WHEN S.WO_Status = 'LOST' THEN 'LOST' 
				WHEN WOH.[New Customer] = 'EXISTING' THEN 'PLAN'
				ELSE 'NEW' END AS Revenue_Status
			, 'Actual' AS Plan_Type
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(S.Service_Start_Date) as Yr
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Start_Date) as Period
			, DATEADD(DAY, 7 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, S.Service_Start_Date))), CONVERT(DATETIME, CONVERT(DATE, S.Service_Start_Date))) AS WE
			, CASE WHEN S.WO_Status = 'LOST' THEN -1 * CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0))
				ELSE CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) END AS RPR_revenue
			--, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS UNIT_Days
			--, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS OHS_Days
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$region_mgmt RM ON RM.region_no = WOH.region_no
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type = 'MMP'
) X
GROUP BY  Plan_Type
		, Yr
		, Period
		, WE
		, Revenue_Status
		, Service_Type
UNION ALL
SELECT	'MMP'	AS Service_Type
		, entry_type AS Revenue_Status
		, 'Budget' AS Plan_Type
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(month_date) AS Yr
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date) AS Period
		, CTE.WE
		, CONVERT(DEC(10,2), rev_mmp) AS RPR_revenue
		--, CONVERT(DEC(10,2), ops_mmpOHSdays) AS OHS_Days
		--, CONVERT(DEC(10,2), ops_mmpunitdays) AS UNIT_Days
FROM dbo.Examinetics$EXM_Budget_NEW
	CROSS JOIN CTE
WHERE month_date BETWEEN '1/1/2017' AND '1/28/2017'
	AND plan_type IN ('2017_PLAN')
	AND entry_type IN ('PLAN', 'NEW', 'LOST')
ORDER BY Revenue_Status
		, WE
