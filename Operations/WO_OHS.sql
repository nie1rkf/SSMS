declare @PARM_WO	varchar(25)
set @PARM_WO = '387973'

SELECT	DISTINCT T.WO_No
		, C.[Company No_]	AS Company_No
		, C.[Company Name]	AS Company_Name
		, T.Customer_No
		, C.Name			AS Customer_Name
		, CASE	WHEN COMP.Auto_VanSprint_Download = 2 
				THEN COMP.CDT_ICode + '_' 
					+ CONVERT(VARCHAR(4), YEAR(DATEADD(d, - DATEPART(dw, S.Service_Start_Date) + 1, S.Service_Start_Date))) + '_0'
					+ CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (1, 2, 3) THEN '1'
							WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (4, 5, 6) THEN '2'
							WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (7, 8, 9) THEN '3'
							WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, S.Service_Start_Date)) IN (10, 11, 12) THEN '4' END
				ELSE CO.CDT_ICode + '00' 
					+ RIGHT('0' + CONVERT(VARCHAR(2), MONTH(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, CONVERT(DATE, S.Service_Start_Date)))), 2)
					+ RIGHT('0' + CONVERT(VARCHAR(2), DAY(DATEADD(DAY, - DATEPART(WEEKDAY, S.Service_Start_Date) + 1, CONVERT(DATE, S.Service_Start_Date)))), 2)	END	AS DataPath
		, STUFF((SELECT DISTINCT ';' + No_ 
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = T.WO_No
					AND Type = 2
				FOR XML PATH('')),1,1,''
				) AS UNIT_List
		, STUFF((SELECT DISTINCT ';' + Description 
				FROM dbo.[Examinetics$Resource Schedule Entry]
				WHERE [Work Order No_] = T.WO_No
					AND Type = 1
				FOR XML PATH('')),1,1,''
				) AS OHS_List
		, T.WO_Business
		, CONVERT(VARCHAR(5), S.Service_Start_Date, 101) + ' - ' +  CONVERT(VARCHAR(5), S.Service_End_Date, 101) AS Service_Dates
		, T.Test_No
		, T.Test_Name
		, T.Panel_Sched
FROM
(
	SELECT	WOH.No_ AS WO_No
			, WOH.[Customer No_] AS Customer_No
			, WOH.service_type AS WO_Business
			, Tests.test_no AS Test_No
			, Tests.name	AS Test_Name
			, SUM(WOL.[No_ Scheduled]) AS Panel_Sched
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_ 
		INNER JOIN dbo.Examinetics$panel P ON P.panel_no = WOL.No_
		INNER JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
		INNER JOIN dbo.Examinetics$test Tests ON Tests.test_no = PL.test_no 
	WHERE WOH.No_ = @PARM_WO
		AND WOL.Type = 'PANEL'
		AND Tests.test_no NOT IN ('1010','1050','1062')
	GROUP BY WOH.No_
		, WOH.[Customer No_]
		, WOH.service_type
		, Tests.test_no
		, Tests.name

	UNION ALL
	SELECT	WOH.No_ AS WO_No
			, WOH.[Customer No_] AS Customer_No
			, WOH.service_type AS WO_Business
			, Tests.test_no AS Test_No
			, Tests.name	AS Test_Name
			, SUM(WOL.[No_ Scheduled]) AS Panel_Sched
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_ 
		INNER JOIN dbo.Examinetics$test Tests ON Tests.test_no = WOL.No_
	WHERE WOH.No_ = @PARM_WO
		AND WOL.Type = 'TEST'
		AND Tests.test_no NOT IN ('1010','1050','1062')
	GROUP BY WOH.No_
		, WOH.[Customer No_]
		, WOH.service_type
		, Tests.test_no
		, Tests.name
) T
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = T.WO_No
	INNER JOIN dbo.Examinetics$Contact C 
		INNER JOIN dbo.[Examinetics$Contact] COMP ON COMP.[No_] = C.[Company No_]
		ON C.No_ = T.Customer_No
	INNER JOIN dbo.[Examinetics$Work Order Customers] WOC 
		INNER JOIN dbo.[Examinetics$Contact] CO ON CO.[No_] = MIS_Reports.dbo.uf_NAV_ContactHierarchy(WOC.[Customer No_],6)
		ON WOC.[Work Order No_] = T.WO_No
ORDER BY T.Test_Name

