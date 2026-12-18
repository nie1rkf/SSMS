SELECT	RSE.No_						AS Tech_No
		, RSE.Description			AS Tech_Name
		, R.[Resource Group No_]	AS Resource_Group
		, RSE.[Work Order No_]		AS WO_No
		, RSE.Purpose				AS Purpose
		, DATENAME(WEEKDAY, Date)	AS DOW
		, RSE.Date					AS DTE
		, MIS_Reports.dbo.uf_NAV_TimeClean(start_actual)	AS Start_Time
		, MIS_Reports.dbo.uf_NAV_TimeClean(stop_actual)		AS End_Time
		, MIS_Reports.dbo.uf_NAV_TimeClean(break_time)		AS Break_Time
		, MIS_Reports.dbo.uf_NAV_TimeDuration(start_actual, stop_actual) AS Shift_Duration 
		, MIS_Reports.dbo.uf_NAV_TimeClean(screening_start)	AS Screening_Start_Time
		, MIS_Reports.dbo.uf_NAV_TimeClean(screening_stop)	AS Screening_End_Time
		, MIS_Reports.dbo.uf_NAV_TimeDuration(screening_start, screening_stop) AS Screening_Duration 
FROM dbo.[Examinetics$Resource Schedule Entry] RSE
	INNER JOIN dbo.[Examinetics$Resource] R ON R.No_ = RSE.No_
--WHERE Date BETWEEN '1/1/2017' AND '12/30/2017' -- 2017
WHERE RSE.Date BETWEEN '12/31/2017' AND '5/26/2018' -- 2018
	AND RSE.Type = 1
	AND RSE.Purpose IN ('Shift', 'Drive', 'Travel', 'Admin', 'Training')
	AND RSE.Description <> ''
ORDER BY RSE.Description
		, RSE.Date
		, RSE.[Start Time]
