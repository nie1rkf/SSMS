USE EXM_NAVISION

select	woh.No_ as wo_no
		, s.Service_Start_Date	
		, s.Service_End_Date
		, DATEDIFF(day, s.Service_Start_Date, s.Service_End_Date) + 1 as Service_days 
		--, DATEADD(DAY, -6, S.Service_Start_Date) as NEW_Service_Start_Date
		--, d.DayNumberOfWeek
		--, d.EnglishDayNameOfWeek
		--, DATEADD(DAY, -6, s.Service_End_Date) as NEW_Service_End_Date
		--, d1.DayNumberOfWeek
		--, d1.EnglishDayNameOfWeek
--update woh
--set woh.[Service Start Date] = dateadd(day, -datepart(weekday, dateadd(year, 1, s.Service_Start_Date)) + 2, dateadd(year, 1, s.Service_Start_Date))
--	, woh.[Service End Date] = dateadd(day, DATEDIFF(day, s.Service_Start_Date, s.Service_End_Date), dateadd(day, -datepart(weekday, dateadd(year, 1, s.Service_Start_Date)) + 2, dateadd(year, 1, s.Service_Start_Date)))
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.uv_WO_Status s on s.WO_No = woh.no_
	--inner join MIS_Reports.dbo.Tableau_DimDate d on d.FullDate = DATEADD(DAY, -4, S.Service_Start_Date)
	--inner join MIS_Reports.dbo.Tableau_DimDate d1 on d1.FullDate = DATEADD(DAY, -4, S.Service_Start_Date)
where --year(s.Service_Date) = 2021
	 WOH.[Service Start Date] = '2022-01-01 00:00:00.000'
	and s.WO_Status in ('OPEN', 'REQUESTED', 'VERBAL')
	and woh.No_ <> 'NON-WO TIME'
	and woh.service_type in ('audio', 'mmp', 'xray')
	--and d1.DayNumberOfWeek not in (1,7)
--order by DATEDIFF(day, s.Service_Start_Date, s.Service_End_Date) + 1 desc