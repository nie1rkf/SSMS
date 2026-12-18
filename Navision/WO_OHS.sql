declare @PARM_WO varchar(20)
set @PARM_WO = '310731'

SELECT	WOH.No_ AS WO_No
		, WOH.[Customer No_] AS Customer_No
		, C.Name			AS Customer_Name
		, WOH.service_type AS WO_Business
		, Tests.test_no
		, Tests.name
		, SUM(WOL.[No_ Scheduled]) AS Panel_Sched
FROM dbo.[Examinetics$Work Order Header] WOH
	JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_ 
	JOIN dbo.Examinetics$panel P ON P.panel_no = WOL.No_
	JOIN dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
	JOIN dbo.Examinetics$test Tests ON Tests.test_no = PL.test_no 
WHERE WOH.No_ = @PARM_WO
	AND WOL.Type = 'PANEL'
	AND Tests.test_no NOT IN ('1010','1050','1062')
GROUP BY WOH.No_
		, WOH.[Customer No_]
		, C.Name
		, Tests.test_no
		, Tests.name
		, WOH.service_type

UNION ALL
SELECT	WOH.No_ AS WO_No
		, WOH.[Customer No_] AS Customer_No
		, C.Name			AS Customer_Name
		, WOH.service_type AS WO_Business
		, Tests.test_no
		, Tests.name
		, SUM(WOL.[No_ Scheduled]) AS Panel_Sched
FROM dbo.[Examinetics$Work Order Header] WOH
	JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_ 
	JOIN dbo.Examinetics$test Tests ON Tests.test_no = WOL.No_
WHERE WOH.No_ = @PARM_WO
	AND WOL.Type = 'TEST'
	AND Tests.test_no NOT IN ('1010','1050','1062')
GROUP BY WOH.No_
		, WOH.[Customer No_]
		, C.Name
		, Tests.test_no
		, Tests.name
		, WOH.service_type
ORDER BY Tests.test_no