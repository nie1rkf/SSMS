USE [ReportServer$ALPHA]
GO

;WITH CTE 
AS 
(	
	SELECT	T.UserName
			, Report_Path
			, Report_GUI
			, Report_Name
			, Report_Description
			, AgentJobID
			, SubLastRun
			, LastStatus
			, NextRunDateTime
			, SubID
			, ExtensionSettings
			, MatchData
			, [Parameters]
			, DataSettings
			, x_ExtensionSettings      
			, x_MatchData              
			, x_Parameters             
			, parms.parm.query('.').value('(/ParameterValue/Name)[1]', 'varchar(max)') PName
			, parms.parm.query('.').value('(/ParameterValue/Value)[1]', 'varchar(max)') PValue
	FROM 
	(
		SELECT	USERS.UserName
				, REPLACE(CAT.Path, '/' + CAT.Name, '') AS Report_Path
				, CAT.ItemID			AS Report_GUI
				, CAT.Name				AS Report_Name
				, SUB.Description		AS Report_Description
				, SCHED.ScheduleID		AS AgentJobID

				, SUB.LastRunTime		AS SubLastRun
				, SUB.LastStatus
				--, SCH.next_run_date		AS NextRunDateTime
				, CASE WHEN COALESCE(SCH.next_run_date, 0) <> 0 THEN  SUBSTRING(CONVERT(VARCHAR(10), SCH.next_run_date), 5, 2) 
						+ '/' + RIGHT(CONVERT(VARCHAR(10),SCH.next_run_date), 2) + '/' + LEFT(CONVERT(VARCHAR(10),SCH.next_run_date), 4)

						END AS NextRunDateTime
				--, CONVERT(DATETIME, CONVERT(VARCHAR(8), SCH.next_run_date))
				--	+ CONVERT(DATETIME, LEFT(REPLICATE('0', 6 - LEN(SCH.next_run_time)) + CONVERT(VARCHAR, SCH.next_run_time), 2)  + ':' 
				--		+ SUBSTRING(REPLICATE('0', 6 - LEN(SCH.next_run_time)) + CONVERT(VARCHAR, SCH.next_run_time), 3, 2)) AS NextRunDateTime
				, SUB.SubscriptionID	AS SubID
				, CONVERT(VARCHAR(MAX), SUB.ExtensionSettings)	AS ExtensionSettings
				, CONVERT(VARCHAR(MAX), SUB.MatchData)			AS MatchData
				, CONVERT(VARCHAR(MAX), SUB.[Parameters])		AS [Parameters]
				, CONVERT(VARCHAR(MAX), SUB.DataSettings)		AS DataSettings
				, SUB.[Parameters]		AS SubParameters
				--, CASE WHEN SUB.DataSettings IS NOT NULL THEN 1 ELSE 0 END AS DataSettings
				, CONVERT(XML, SUB.ExtensionSettings)	AS x_ExtensionSettings      
				, CONVERT(XML, SUB.MatchData)			AS x_MatchData              
				, CONVERT(XML, SUB.[Parameters])		AS x_Parameters
		FROM dbo.Subscriptions SUB
			LEFT OUTER JOIN ReportServer$ALPHA.dbo.ReportSchedule RS ON RS.SubscriptionID = SUB.SubscriptionID
			LEFT OUTER JOIN dbo.Schedule SCHED ON SUB.subscriptionid = SCHED.EventData
			LEFT OUTER JOIN dbo.Users USERS ON SUB.modifiedbyid = USERS.UserID
			LEFT OUTER JOIN dbo.Catalog CAT ON CAT.ItemID = SUB.Report_OID
			LEFT OUTER JOIN msdb.dbo.sysjobs JOB ON JOB.[name] = CONVERT(VARCHAR(36), RS.ScheduleID)
			LEFT OUTER JOIN msdb.dbo.sysjobschedules SCH ON SCH.job_id = JOB.job_id 
		--where CAT.Name = 'AA_Corporate_Summary'
	) T  
	CROSS APPLY x_ExtensionSettings.nodes('/ParameterValues/ParameterValue/.') Parms (parm)
	) 

SELECT	--UserName
		 Report_Path + '/' + Report_Name as Report_PathName
		, Report_Name
		, Report_GUI
		, SubLastRun
		, LastStatus
		, NextRunDateTime
		, SubID
		, AgentJobID
		, MatchData
		, Report_Description
		, NULLIF([TO], '')			AS [TO]
		, NULLIF([CC], '')			AS [CC]
		, NULLIF([ReplyTo], '')		AS [ReplyTo]
		, COALESCE([RENDER_FORMAT], [RenderFormat]) AS Render_Format
		, [Priority]
		, NULLIF([Subject], '')		AS [Subject]
		, NULLIF([Comment], '')		AS [Comment]
		, [IncludeLink]
		, SUBSTRING([Parameters], CHARINDEX('PARM_CLIENTID', [Parameters]) + 27, 6) AS Client
		, CASE WHEN CHARINDEX('PARM_IsScheduled', [Parameters]) = 0 THEN NULL ELSE SUBSTRING([Parameters], CHARINDEX('PARM_IsScheduled', [Parameters]) + 30, 11) END AS PARM_IsScheduled
		, COALESCE([PATH], 'Email') AS [Path]
		, COALESCE([FILENAME], '')	AS [FileName]
		--, CONVERT(XML, DataSettings) AS x_SubQuery
		
		--, ExtensionSettings
		, MatchData
		, [Parameters]
		, DataSettings

		, [IncludeReport]

		--, CONVERT(XML, [Parameters]) AS x_Parameters
FROM
(
	SELECT  UserName
			, Report_Path
			, Report_Name
			, Report_Description
			, Report_GUI
			, AgentJobID
			, SubLastRun
			, LastStatus
			, NextRunDateTime
			, SubID
			--, ExtensionSettings
			, MatchData
			, [Parameters]
			, DataSettings
			, PName
			, PValue
			--, SubQuery
	FROM CTE
) P
PIVOT (MAX(PValue) FOR PName IN ( [CC]
								  , [Comment]
								  , [FILEEXTN]
								  , [FILENAME]
								  , [IncludeLink]
								  , [IncludeReport]
								  , [PATH]
								  , [Priority]
								  , [RENDER_FORMAT]
								  , [RenderFormat]
								  , [ReplyTo]
								  , [Subject]
								  , [TO]
								  , [WRITEMODE])) PVT 
--WHERE CASE WHEN CHARINDEX('PARM_IsScheduled', [Parameters]) = 0 THEN NULL ELSE SUBSTRING([Parameters], CHARINDEX('PARM_IsScheduled', [Parameters]) + 30, 11) END IN ('IsScheduled', 'IsSchedule<')
where CHARINDEX('Amtrak StatSummary To Mercator CDF OutGoing', Report_Description) > 0 -- = 'AA_Corporate_Summary'
--and AgentJobID is not null
--where CHARINDEX('AU0010', Report_Name) > 0
--where CHARINDEX('clear', Report_Name) > 0
--where CHARINDEX('_v2', Report_Name) > 0
--AND MatchData NOT IN ('4ce7198d-3f7d-4208-987e-0edef4dcc77c') 
--where CHARINDEX('FINANCE_Contract_Detail', Report_Name) > 0
	--where CHARINDEX('@amtrak.com', [TO]) > 0
	--or  CHARINDEX('ZELLER', [cc]) > 0
--where CHARINDEX('WO_Disposition To SharePoint OHS', Report_Description) > 0
--	and  ([CC] like '%maci%'
--		or [TO] LIKE '%maci%')
--Report_Name = 'AA_Corporate_Summary'
	--AND DataSettings = 1
--where COALESCE([PATH], 'Email')  = 'Email'
--and convert(datetime, convert(date, SubLastRun)) = '1/11/2017'
--where SubID = '7B4D5857-ACEF-4D84-B182-E39BEE5CA89C'
--where Report_Path like '/Portal/Client Specific Reports%'
--WHERE LastStatus NOT LIKE 'Done%' 
--	AND LastStatus NOT LIKE 'Mail sent to%'
--	AND LastStatus NOT LIKE 'Mail sent to%'
--	AND LastStatus <> 'New Subscription'
--ORDER BY Report_Name, Report_Description

order by Report_Description
--order by NextRunDateTime desc

--select * from dbo.DataSource where ItemID = 'A18BB3EB-37E2-4696-95F5-B4C0E1B33C4C'
--select * from dbo.DataSource where SubscriptionID = 'F72F13A5-4477-42B3-9A8E-16D5CAB639FA'

--============================================================================================================================================
-- To REPLACE the ExtensionSettings email settings
/*
SELECT SUB.ExtensionSettings, *
UPDATE sub
SET ExtensionSettings = CONVERT(NTEXT, REPLACE(CONVERT(VARCHAR(MAX), SUB.ExtensionSettings)
													, 'Amber.Lee@examinetics.com;'
													, ''))
FROM dbo.subscriptions sub
	left outer join dbo.catalog cat on cat.ItemID = SUB.Report_OID
where CAT.ItemID = '2AA95229-FE4E-4FD0-BC15-0FBA0DDCCF03'
*/
--		FINANCE Customer Statements File Share
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='3E88E802-B163-4792-92C4-B13A7960B727'
--		FINANCE Customer Statements Email
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='BED2CF40-110D-4934-944C-28D387479266'

--================================================================================================================================
-- DCP Reports for WO from the Portal
--		AU0140_StatSummary
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='8C1AA228-6776-4902-9400-D8C76429E52F'

--		WO Disposition For Portal WOs
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='B32E1993-8D4B-442A-A0B1-DCD7DDB86AA3'
--================================================================================================================================
																						
--		(TEST)
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='302A0D2A-5054-4517-8B13-FFA61B14855D'
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='30C98C26-3F00-44EA-BA1E-5F4A057D2549'
--		SWA_Not_Tested_Report
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='F2E0B10B-A91B-4007-9112-6F70013DAD11'

		-- Active Tech Checklist
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='429CBEF0-CF4A-4595-85BC-08EFC3D6F27C'

--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='23D53A7D-8F4A-4D9E-AF15-DCBDD5F8E388'

		-- Duke Energy CompData Report
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='29DA84B3-2DD1-4DCC-BBE9-E389788DB6A5'

		-- FINANCE_Client_Invoices
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='1AE8E9FA-1F32-44F6-996D-B639B1CAE4F1'

		-- FINANCE_Contract_Details
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='30C98C26-3F00-44EA-BA1E-5F4A057D2549'	-- 	PO Required Emailings
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='E451F2CE-A7C8-4E7F-9596-C57BCAD396FD'
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='AEE983F9-5D43-4365-A040-54933FED07FC' -- To Zebi
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='68975AB5-C49D-4332-827C-42031A91A923' -- April 2023
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='9C096985-1731-47C2-A0D1-7E8D41B144DA' -- October 2023
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='0E96B7B3-EF9F-4BE1-BBBC-014E23DECA24' -- October 2024
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='071B7336-B067-4C16-8595-4EC7ACAA0BF0' -- To Zebi 2025
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='7DDA81DB-317E-4AF9-BD58-7D1DBEE75E1C' -- To Zebi 2026
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='10515A2E-68AB-4A20-9FE3-6DC4CFFA34B9' -- To Zebi 2027

		-- DCH Health Xrays
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='13152178-A725-4ECD-8346-C38F45FAC3C0'

		-- AOC
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='1A8BD67E-9EF0-4094-A0EE-45AA7A58084C'

		-- SheetMetal ILO
--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='1147BA5D-4F16-407F-990F-9D5EA345A277'
