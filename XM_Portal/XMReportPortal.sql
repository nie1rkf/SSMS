SELECT * FROM [dbo].[EXM2_Report]
WHERE ReportID IN (330)
--where reportname like 'MP3%'
--where IsActive = 1
--	and IsClientFacility = 1
order by ReportName

--UPDATE [dbo].[EXM2_Report]
--SET IsClientFacility = 1
--	, IsForWeb = 1
--	, IsActive = 1
--WHERE ReportID = 782

SELECT * FROM [dbo].[EXM2_ReportParam]
WHERE ReportID IN (330)
order by ReportID

--SELECT * FROM [dbo].[EXM2_ReportParam]
--WHERE ReportID IN (330)
--order by ReportID

update [dbo].[EXM2_ReportParam]
set ShowOnPage = 0
where ReportID IN (330)
	and ReportParamID = 3662




