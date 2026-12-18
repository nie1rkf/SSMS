/*
select users.username, replace(cat.path, '/'+cat.name, '') 'REPORT_PATH', cat.name 'REPORT_NAME', sub.lastruntime, jobs.name 'JOB_NAME', sub.* 
	from msdb.dbo.sysjobs jobs
	join dbo.Schedule sched on convert(nvarchar(128), sched.scheduleid) = jobs.name
	join dbo.subscriptions sub on sub.subscriptionid = sched.eventdata
	join dbo.Users users on sub.modifiedbyid = users.userid
	join dbo.catalog cat on cat.ItemID = sub.Report_OID
--	where username = 'TPA\ReportPortalUser'
--	where username = 'TPA\rfrain'
--	where jobs.description like '%owned by a report server process%'
	order by cat.path, cat.name,  jobs.name
*/
/*
-- Report that are scheduled for Senior Mgmt
select *
from dbo.subscriptions 
where convert(NVARCHAR(800), MatchData) = '76a982e8-d50f-4e26-a1c5-816719ab8d6b'

*/

--select	users.username
--		, replace(cat.path, '/'+cat.name, '') 'REPORT_PATH'
--		, cat.name 'REPORT_NAME'
--		, S.lastruntime
--		, SUBSTRING(S.ExtensionSettings, CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1)+ 22, CHARINDEX('</Value>', S.ExtensionSettings, CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1)) - (CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1) + 22)) AS EMAIL_TO
--		, S.*
SELECT 	SUBSTRING(S.ExtensionSettings, CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1) + 22, CHARINDEX('</Value>', S.ExtensionSettings, CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1)) - (CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1) + 22)) AS EMAIL_TO
		, CASE WHEN CHARINDEX('<Name>CC</Name><Value>', S.ExtensionSettings, 1) = 0 THEN '' ELSE SUBSTRING(S.ExtensionSettings, CHARINDEX('<Name>CC</Name><Value>', S.ExtensionSettings, 1) + 22, CHARINDEX('</Value>', S.ExtensionSettings, CHARINDEX('<Name>CC</Name><Value>', S.ExtensionSettings, 1)) - (CHARINDEX('<Name>CC</Name><Value>', S.ExtensionSettings, 1) + 22)) END AS EMAIL_CC
		, S.Description
		, S.ExtensionSettings
		--, s.Parameters
		, cat.*
from dbo.subscriptions S
	--join dbo.Schedule sched on sched.eventdata = s.subscriptionid
	--join dbo.Users users on S.modifiedbyid = users.userid
	join dbo.catalog cat on cat.ItemID = S.Report_OID
--WHERE s.ExtensionSettings like '%bnsf%'
WHERE cat.name = 'AA_Corporate_Summary'
--and s.Parameters like '%FACILITYID%'
--where S.ExtensionSettings like '%\\grant\interdivision\Sr_Mgmt\2014 REPORTING SUMMARY%'
--where S.ExtensionSettings like '%\\zebi\departments\Finance\Shared\Senior_Management\2014 REPORTING SUMMARY%'

--where Path like '/Portal%'
order by S.Description
--select * from dbo.subscriptions S