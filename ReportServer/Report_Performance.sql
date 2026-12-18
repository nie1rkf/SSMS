USE [ReportServer$ALPHA]
--PARM_START=12/31/2023 PARM_STOP=12/28/2024%2000%3A00%3A00&PARM_SALESCODE=BBLACK&PARM_SALESCODE=CDOERSTE&PARM_SALESCODE=CINTAS&PARM_SALESCODE=JOCONNOR&PARM_SALESCODE=JPRICHARD&PARM_SALESCODE=KCHICK&PARM_SALESCODE=SGAY&PARM_OPEN=OPEN&PARM_WARNING=1
SELECT E.UserName
		, C.Name
		, E.Format
		, E.Parameters
		, E.TimeStart
		, E.TimeEnd
		, E.TimeDataRetrieval
		, E.TimeProcessing
		, E.TimeRendering
		, ROUND(CONVERT(DEC(8,2), (CONVERT(FLOAT, (E.TimeDataRetrieval+ E.TimeProcessing + E.TimeRendering))/1000)), 2) AS TOTAL_MINS
		, E.[Status]
		, E.ByteCount
		, E.[RowCount]
--select distinct C.Name
FROM ExecutionLog E
	INNER JOIN dbo.Catalog C ON C.ItemID = E.ReportID
--WHERE -- TIMESTART BETWEEN DATEADD(WEEK, -1, GETDATE()) AND GETDATE()
	--(name like 'Pricing%')
	--UserName = 'tpa\rfrain'
	--and Format = 'rpl'
--AND (CONVERT(FLOAT, (TimeDataRetrieval+ TimeProcessing + TimeRendering))/1000)/60 > 1
--ORDER BY TimeDataRetrieval DESC
--ORDER BY TimeProcessing DESC
--name like '%MP0006%'
--and UserName like '%rem%'
--	or UserName like '%frain%'
--and UserName = 'TPA\svcApiReportAccess'
--order by ROUND(CONVERT(DEC(8,2), (CONVERT(FLOAT, (E.TimeDataRetrieval+ E.TimeProcessing + E.TimeRendering))/1000)), 2) 
ORDER BY CONVERT(DATE, E.TimeStart) desc
--ORDER BY (CONVERT(FLOAT, (TimeDataRetrieval+ TimeProcessing + TimeRendering))/1000)/60 DESC


--SELECT	C.Name AS ReportName
--		, count(*) as CT
--FROM ExecutionLog E
--	INNER JOIN dbo.Catalog C ON C.ItemID = E.ReportID
--group by C.Name
--order by count(*) desc

--select min(TimeStart) as MIN_TimeStart
--		, max(TimeStart) as MAX_TimeStart
--		, datediff(day, min(TimeStart), max(TimeStart)) as diff
--FROM ExecutionLog E



