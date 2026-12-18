/*
--=====================================================================================================================================
-- Lists all the subscriptions for any report given the report name
--=====================================================================================================================================
SELECT SubscriptionID
		, REPORT_NAME
		, Subject
		, Description
		, EMAIL_TO
		, l
FROM
(
	SELECT	S.SubscriptionID
			, C.Name AS REPORT_NAME
			, SUBSTRING(S.ExtensionSettings, CHARINDEX('<Name>Subject</Name><Value>', S.ExtensionSettings, 1)+ 27, CHARINDEX('</Value>', S.ExtensionSettings, CHARINDEX('<Name>Subject</Name><Value>', S.ExtensionSettings, 1)) - (CHARINDEX('<Name>Subject</Name><Value>', S.ExtensionSettings, 1) + 27)) AS Subject
			, SUBSTRING(S.ExtensionSettings, CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1)+ 22, CHARINDEX('</Value>', S.ExtensionSettings, CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1)) - (CHARINDEX('<Name>TO</Name><Value>', S.ExtensionSettings, 1) + 22)) AS EMAIL_TO
			, S.Description
			, len('<Name>TO</Name><Value>') as l
	FROM dbo.Subscriptions S
		INNER JOIN dbo.Catalog C ON C.ItemID = S.Report_OID
--	WHERE CHARINDEX('<Name>PATH</Name>', S.ExtensionSettings, 1) = 0
--		AND Name IN ('AA_Corporate_Summary', 'AA_Cintas_Corporate_Summary', 'AA_Testing_Summary', 'DCP_Automated_Processing', 'AA_All_Company_WOs', 'FINANCE_UP_Monthly_Tests')
) T
WHERE REPORT_NAME = 'AU0020_Shift_FollowupReport' --'AA_Corporate_Summary'
ORDER BY report_name
		, Subject
*/

/*
--=====================================================================================================================================
-- Here you can replace email addresses with another address
--=====================================================================================================================================
update s
set ExtensionSettings = convert(ntext, replace(convert(varchar(max), ExtensionSettings), 'Judith.Gauntt@Tyson.com', 'sharon.farris@tyson.com'))

--select	s.ExtensionSettings, C.Path, C.Name
from dbo.subscriptions s
	INNER JOIN dbo.Catalog C ON C.ItemID = S.Report_OID
where charindex('Tyson.com', s.ExtensionSettings) > 0
--and s.Report_OID =  '5E1F8912-265E-4484-A040-121A8FA0B45D'
--=====================================================================================================================================
*/
update s
set S.ExtensionSettings = convert(ntext, replace(convert(varchar(max), s.ExtensionSettings), 'Jennifer.Higerd', 'maci.davey'))
--select	s.ExtensionSettings, cat.Path, cat.Name, convert(ntext, replace(convert(varchar(max), s.ExtensionSettings), 'Jennifer.Higerd', 'maci.davey')) as rf
from dbo.subscriptions S
	join dbo.catalog cat on cat.ItemID = S.Report_OID
WHERE cat.name = 'AA_Corporate_Summary'
	and charindex('Jennifer.Higerd', S.ExtensionSettings) > 0


/*
--=====================================================================================================================================
-- Update the Subscription names in SSRS to a more meaningfull readable format
--=====================================================================================================================================
BEGIN TRANSACTION

update S
set Description = T.SUBJECT
from dbo.Subscriptions S
	INNER JOIN 
		(
			SELECT	SubscriptionID
					, Name AS REPORT_NAME
					, SUBSTRING(ExtensionSettings, CHARINDEX('<Name>Subject</Name><Value>', ExtensionSettings, 1)+ 27, CHARINDEX('</Value>', ExtensionSettings, CHARINDEX('<Name>Subject</Name><Value>', ExtensionSettings, 1)) - (CHARINDEX('<Name>Subject</Name><Value>', ExtensionSettings, 1) + 27)) AS Subject
			FROM dbo.Subscriptions S
				INNER JOIN dbo.Catalog C ON C.ItemID = S.Report_OID
			WHERE CHARINDEX('<Name>PATH</Name>', ExtensionSettings, 1) = 0
				AND Name IN ('AA_Corporate_Summary') --'AU0020_Shift_FollowupReport')  --, 'FINANCE_WONotReportServStatus') --, 'AA_Cintas_Corporate_Summary', 'AA_Testing_Summary', 'DCP_Automated_Processing', 'DCP_Mgmt_Oversight ', 'AA_All_Company_WOs', 'FINANCE_UP_Monthly_Tests', 'OHS_Automated_Import_Status')
		) T ON T.SubscriptionID = S.SubscriptionID
		where DataSettings is null

--  COMMIT
--  ROLLBACK
--=====================================================================================================================================
*/