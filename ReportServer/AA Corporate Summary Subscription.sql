-- AA Corporate Summary
select	'exec ReportServer$ALPHA.dbo.AddEvent @EventType=''TimedSubscription'', @EventData=''' + convert(varchar(8000), SubscriptionID) + ''''
		, s.Description
from Subscriptions s
	inner join Catalog c on c.ItemID = s.Report_OID
where Report_OID = 'B2A44D43-9ADD-494F-85A3-591B24A51CCC'
	and ExtensionSettings like '%Jennifer.Higerd@examinetics.com%'
	and SubscriptionID <> 'C94EA0AB-207D-41B6-B245-03ABA99A01FB'
order by s.Description

select	s.Description
		, s.ExtensionSettings
		, replace(convert(varchar(max), s.ExtensionSettings), 'Maci.Siniard', 'Jennifer.Higerd') as rf
--update s
--set s.ExtensionSettings = replace(convert(varchar(max), s.ExtensionSettings), 'Maci.Siniard', 'Jennifer.Higerd')
from Subscriptions s
	inner join Catalog c on c.ItemID = s.Report_OID
where s.Report_OID = 'B2A44D43-9ADD-494F-85A3-591B24A51CCC'
	and s.ExtensionSettings like '%Maci.Siniard@examinetics.com%'

--exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='34BF092B-0D30-43AE-8AC5-0B493E28AEE2'
--exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='47F1FCE1-D63D-4F8B-B225-A8A622D46463'
--exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='F7622571-550E-4496-903E-5CE5500B5585'
--exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='4AB7DC5C-D0D2-4A75-815E-F9CF484F4AEC'