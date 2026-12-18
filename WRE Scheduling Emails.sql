USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_WRE_Retest_EmailsToSend]    Script Date: 1/10/2025 9:34:21 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- =============================================
-- Author:		RKF
-- Create date: 3/7/2023
-- Description:	Retest and WRE Emails To Send
-- =============================================
-- =============================================
-- Modification: RKF
-- Modified date: 1/6/2024
-- Description:	Only include Amazon in this process
-- =============================================
--CREATE PROCEDURE [dbo].[up_WRE_Retest_EmailsToSend]

--AS
--BEGIN

	SET NOCOUNT on
	DECLARE @ReportTo					VARCHAR(800)
			, @Org2Id					VARCHAR(20)
			, @Org2Name					VARCHAR(50)
			, @Org9Id					VARCHAR(20)
			, @Org9Name					VARCHAR(MAX)
			, @ReportToName				VARCHAR(800)
			, @currentBody				VARCHAR(MAX)
			, @emailSubject				VARCHAR(MAX)
			, @emailTemplate			VARCHAR(MAX)
			, @bodyContent				VARCHAR(MAX)
			, @bccRecipients			VARCHAR(800)
			, @notificationEmailSubject VARCHAR(MAX)
			, @CleansedOrg2Name			VARCHAR(MAX)
			, @WhichEmailBodyToUse		INT
			, @emailbodyRecordableShiftOnly	VARCHAR(MAX)
			, @emailbodyRecordableShiftAndWRE	VARCHAR(MAX)
			, @emailbodyWREOnly			VARCHAR(MAX)

	SET @emailTemplate = '<!DOCTYPE html><html lang="en" xmlns="http://www.w3.org/1999/xhtml">'
						 + '<head> <meta http-equiv="Content-Type" content="text/html; charSET=utf-8"/> <meta name="viewport" content="width=device-width, initial-scale=1.0"/>'
						 + '<title>Recordable Hearing Shifts Need Retesting</title>'
						 + '<style type="text/css">#outlook a{padding: 0;}'
						 + 'body{width: 100% !important; -webkit-text-size-adjust: 100%; -ms-text-size-adjust: 100%; margin: 0; padding: 0;}'
						 + '.ExternalClass{width: 100%;} .ExternalClass, .ExternalClass p, .ExternalClass span, .ExternalClass font, .ExternalClass td, .ExternalClass div{line-height: 100%;}'
						 + '#backgroundTable{margin: 0; padding: 0; width: 100% !important; line-height: 100% !important;}'
						 + 'img{outline: none; text-decoration: none; -ms-interpolation-mode: bicubic;} a img{border: none;}.image_fix{display: block;}'
						 + 'p{margin: .5em 0;} h1, h2, h3, h4, h5, h6{color: black !important;}h1 a, h2 a, h3 a, h4 a, h5 a, h6 a{color: blue !important;}h1 a:active, h2 a:active, h3 a:active, h4 a:active, h5 a:active, h6 a:active{color: red !important;},'
						 + 'h1 a:visited, h2 a:visited, h3 a:visited, h4 a:visited, h5 a:visited, h6 a:visited{color: purple !important;}'
						 + 'table td{border-collapse: collapse;}'
						 + 'table{border-collapse: collapse; mso-table-lspace: 0pt; mso-table-rspace: 0pt;}'
						 + 'a{color: orange;}'
						 + '</style>'
						 + '</head>'
						 + '<body class="fallback-text" style="padding:20px;font-family:Calibri, Arial, sans-serif !important;">[[body content]]</body></html>'

	IF EXISTS (	SELECT * 
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')  
					AND o.id = object_id(N'tempdb..#RecordsTriggeringEmails'))
	DROP TABLE #RecordsTriggeringEmails;

	SELECT * 
	INTO #RecordsTriggeringEmails
	FROM 
	(
		SELECT	WRE.Id
				, DATEPART(YEAR, Service_End_Date) AS Yr
				, DATEPART(QUARTER, Service_End_Date) AS Qtr
				, WRE.ORG2_ID	AS ORG2_ID
				, WRE.ORG9_ID	AS ORG9_ID
				, WRE.WO_No		AS WO_No
				, C.No_			AS Contact_No
				, C.Name		AS Contact_Name
				, C.[E-Mail]	AS Contact_Email
				, C.[Company Name] AS Company_Name
				, CUS.City		AS Facility_City
				, CUS.Name		AS Facility_Name
				, CUS.Inactive	AS Inactive_Facility
				, WRE.Pending_STS_Retest 
				, WRE.Pending_REC_Retest
				, WRE.Pending_Quest
				, WRE.Pending_Addition_Info
				, WRE.Report_To_Send
		FROM DataPipe_PROD.dbo.EXM_WRE_Scheduling WRE
			INNER JOIN
				(
					SELECT	WO_No
							, ORG9_ID
							, MAX(ID) AS LID 
					FROM dbo.EXM_WRE_Scheduling 
					GROUP BY WO_No
							, ORG9_ID
				) LID ON LID.LID = WRE.ID 
			INNER JOIN EXM_Navision.dbo.Examinetics$Contact CON ON CON.[No_] = WRE.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
															AND CON.Inactive = 0
			INNER JOIN EXM_Navision.dbo.Examinetics$Customer CUS 
					INNER JOIN EXM_Navision.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
				ON CUS.[No_] = WRE.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE YEAR(WRE.Service_End_Date) = YEAR(GETDATE()) - 1
			AND WRE.Report_To_Send IN (1,2) 
			AND (WRE.Pending_REC_Retest + WRE.Pending_Quest + WRE.Pending_Addition_Info) > 0
			AND C.[E-Mail] IS NOT NULL

		UNION
		SELECT	WRE.Id
				, DATEPART(YEAR, Service_End_Date) AS Yr
				, DATEPART(QUARTER, Service_End_Date) AS Qtr
				, WRE.ORG2_ID
				, WRE.ORG9_ID
				, WRE.WO_No		AS WO_No
				, C.No_			AS Contact_No
				, C.Name		AS Contact_Name
				, C.[E-Mail]	AS Contact_Email
				, CON.[Company Name] AS Company_Name
				, CUS.City		AS Facility_City
				, CUS.Name		AS Facility_Name
				, CUS.Inactive	AS Inactive_Facility
				, WRE.Pending_STS_Retest 
				, WRE.Pending_REC_Retest
				, WRE.Pending_Quest
				, WRE.Pending_Addition_Info
				, WRE.Report_To_Send
		FROM DataPipe_PROD.dbo.EXM_WRE_Scheduling WRE
			INNER JOIN
				(
					SELECT	WO_No
							, ORG9_ID
							, MAX(ID) AS LID 
					FROM dbo.EXM_WRE_Scheduling 
					GROUP BY WO_No
							, ORG9_ID
				) LID ON LID.LID = WRE.ID 
			INNER JOIN EXM_Navision.dbo.Examinetics$Contact CON ON CON.[No_] = WRE.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
															AND CON.Inactive = 0
			INNER JOIN EXM_Navision.dbo.Examinetics$Customer CUS 
					INNER JOIN EXM_Navision.dbo.Examinetics$Contact C ON C.No_ = CUS.[Report-To Contact No_]
				ON CUS.[No_] = WRE.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE YEAR(WRE.Service_End_Date) = YEAR(GETDATE())
			AND WRE.Report_To_Send IN (1,2) 
			AND (WRE.Pending_REC_Retest + WRE.Pending_Quest + WRE.Pending_Addition_Info) > 0
			AND C.[E-Mail] IS NOT NULL
	) T 
	WHERE ORG2_ID = '113020'
	/*
	WHERE ORG2_ID NOT IN (
	'111659'	-- Packers Sanitation 
	, '102140'	-- Eaton Corporation
	, '104320'	-- Enbridge
	, '110338'	-- TC Energy
	, '100313'	-- Owens Corning
	, '103207'	-- BASF
	, '102354'	-- CEMEX
	--, '112936'	-- Vulcan
	, '110338'	-- TC Energy
	, '163424'	-- Alliant Energy
	, '100923'	-- DTE Energy Resources
	, '111426'	-- Kinder Morgan
	, '163984'	-- WMATA
	, '164391'	-- BONDED MATERIALS COMPANY
	) 
	*/
		--select * from #RecordsTriggeringEmails WHERE ORG9_ID = '301275'

	DECLARE OrgReportToCursor CURSOR FOR
		SELECT	ORG2_ID
				, Company_Name
				, Contact_Name
				, Contact_Email
				, ORG9_ID
				, Facility_Name
				, CASE	WHEN Pending_REC_Retest > 0 AND Pending_Quest = 0 AND Pending_Addition_Info = 0 THEN 1		-- Retest Only Email
						WHEN Pending_REC_Retest > 0 AND (Pending_Quest > 0 OR Pending_Addition_Info > 0) THEN 2		-- Both Retest and WRE Email
						WHEN Pending_REC_Retest = 0 AND (Pending_Quest > 0 OR Pending_Addition_Info > 0) THEN 3 END	-- WRE Email Only
						AS WhichEmailBodyToUse
		FROM
		(
			SELECT	ORG2_ID
					, Company_Name
					, Contact_Name
					, Contact_Email
					, ORG9_ID
					, Facility_Name
					, SUM(Pending_REC_Retest)		AS Pending_REC_Retest
					, SUM(Pending_Quest)			AS Pending_Quest
					, SUM(Pending_Addition_Info)	AS Pending_Addition_Info
			FROM #RecordsTriggeringEmails
			WHERE NULLIF(Contact_Email, '') IS NOT NULL
			GROUP BY ORG2_ID
					, Company_Name
					, Contact_Name
					, Contact_Email
					, ORG9_ID
					, Facility_Name
		) X
		ORDER BY Facility_Name

		OPEN OrgReportToCursor

		FETCH NEXT FROM OrgReportToCursor 
		INTO @Org2Id, @Org2Name, @ReportToName, @ReportTo, @Org9Id, @Org9Name, @WhichEmailBodyToUse

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			SET @CleansedOrg2Name = @Org2Name
			SET @notificationEmailSubject = @CleansedOrg2Name + CASE WHEN @WhichEmailBodyToUse = 1 THEN ' - Recordable Hearing Shifts Needing Retests'
																	 WHEN @WhichEmailBodyToUse = 2 THEN ' - Recordable Hearing Shifts Needing Retesting And Work-Relatedness Evaluations'
																	 WHEN @WhichEmailBodyToUse = 3 THEN ' - Confirmed Hearing Shifts Needing Work-Relatedness Evaluation' END

			SET @emailSubject = @CleansedOrg2Name  + '(#' + @Org2Id + ') — {{Enter Facility City}}'

			--===================================================================================
			-- Recordable Shift Need Retesting
			--===================================================================================
			SET @emailbodyRecordableShiftOnly = 
				'<html><head><style>body {font-family: Arial; font-size: 16px;}</style></head>'
					+ '<body><table style="width:640px;"><tr><td><p>Hi:  ' + @ReportToName + '</p>'
					+ '<p>Our records indicate that you have employees with hearing shifts that <b><span style="color:#002096;">have not been retested</span></b>.</p>'
					+ '<p>Sites affected:<b><blockquote>' + @Org9Name + '</blockquote></b></p>'
					+ '<table style="margin:auto;width:100%;"><tr style="height:100px; display:inline-block;"><td style="text-align: left;vertical-align: top">'
					+ '<p>If you need assistance getting the retests completed,<br>Examinetics’ Salux™ tablet-based portable<br>audiometer lets you test your employees on-demand<br>at your location. We have a flexible rental offering<br>that allows you test when convenient for you.</p>'
					+ '<p>To learn more about renting Salux, please visit our website: <a href = "https://www.examinetics.com/our-services/hearing-testing/" style="color:#002096;"><b>Examinetics Hearing Testing Options</b></a></p></td>'
					+ '<td><img src="https://xm.xmnetwork.com/Images/Salux Marketing.jpg" alt="Salux Equipment" width="200" height="150"></td></tr></table>'
					+ '<br><table style="margin:auto;width:100%;border-top:1px solid black"><tr><td style="padding-top:15px;padding-bottom:15px">'
					+ '<p>To see the detailed list of employees needing retests follow the link:</p></td></tr></table>'
					+ '<table style="margin:auto;width:100%"><tr><td style="text-align:center;border-right:1px solid black;width:100px;width:25%">'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '"><img src="https://xm.xmnetwork.com/Images/paper.jpg?&Org2=' + @Org2Id + '" alt="Shift FollowUp Report"  width="50" height="50"></a><br>'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '" style="color:#002096;"><b>Access Shift Follow-up Report</b></a></td>'
					+ '<td style="width:75%;padding-left:15px">'
					+ '<p>If you have already retested your employees, please send those results to <a href="mailto:dataservices@examinetics.com?subject=' + @emailSubject + ' — {{provide brief description of attachment}}" style="color:#002096;"><b>dataservices@examinetics.com</b></a>'
					+ ' using the following format for your subject line:<br><br>Company Name – Location Name – Hearing Retests.</p></td></tr></table>'
					+ '<br><p>Thank you for trusting Examinetics as your hearing conservation partner. We are dedicated to the health and safety of your workplace and employees.</p>'
					+ '<p>PLEASE NOTE: <i><span style="font-family:Arial;font-size:12px;">If there are employees listed on the report for whom you have already submitted retests, it does not mean that we did not receive those submissions at Examinetics. '
					+ 'It means those retests have not been entered yet into XM Solutions or reviewed yet by the audiology team. The report is updated once the data has been entered or reviewed, '
					+ 'and that will normally take approximately 10 working days. Please ignore this notice for any submissions in the past 10 days.</span></i></p></td></tr></table></body></html>'

			--===================================================================================
			-- Recordable Shift Need Retesting and WREs Requested
			--===================================================================================
			SET @emailbodyRecordableShiftAndWRE =
				'<html><head><style>body {font-family: Arial; font-size: 16px;}</style></head>'
					+ '<body><table style="width:640px;"><tr><td><p>Hi:  ' + @ReportToName + '</p>'
					+ '<p>Our records indicate that you have employees with hearing shifts that <b><span style="color:#002096;">have not been retested and that should be evaluated for work-relatedness</span></b>.</p>'
					+ '<p>Sites affected:<b><blockquote>' + @Org9Name + '</blockquote></b></p>'
					+ '<table style="margin:auto;width:100%;"><tr style="height:100px; display:inline-block;"><td style="text-align: left;vertical-align: top">'
					+ '<p>If you need assistance getting the retests completed,<br>Examinetics’ Salux™ tablet-based portable audiometer<br>lets you test your employees on-demand at your location.<br>We have a flexible rental offering that allows you test when convenient for you.</p>'
					+ '<p>To learn more about renting Salux, please visit our website:<br><a href = "https://www.examinetics.com/our-services/hearing-testing/" style="color:#002096;"><b>Examinetics Hearing Testing Options</b></a></p></td>'
					+ '<td><img src="https://xm.xmnetwork.com/Images/Salux Marketing.jpg" alt="Salux Equipment" width="200" height="150"></td></tr></table>'
					+ '<br><table style="margin:auto;width:100%;border-top:1px solid black;border-bottom:1px solid black"><tr><td style="padding-top:15px;padding-bottom:15px">'
					+ '<p>If you have already retested your employees, please send those results to <a href="mailto:dataservices@examinetics.com?subject=' + @emailSubject + '— {{provide brief description of attachment}}" style="color:#002096;">'
					+ '<b>dataservices@examinetics.com</b></a> using the following format for your subject line:<br><br>Company Name – Location Name – Hearing Retests.</p></td></tr></table>'
					+ '<p>For your confirmed recordable shifts needing work-relatedness evaluation, our staff of full-time occupational audiologists can perform these Work-Relatedness Evaluations for you.  The evaluation is done with an easy-to-use questionnaire which can be accessed on the Shift Follow-up Report on XM Solutions.</p>'
					+ '<p>Once those forms are completed, click the link below to submit them for review:<br>'
					+ '<a href="mailto:wre@examinetics.com" style="color:#002096;"><b>Email WRE Forms</b></a></p><br>'
					+ '<table style="margin:auto;width:100%"><tr><td style="text-align:center;border-right:1px solid black;width:100px;width:25%">'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '">'
					+ '<img src="https://xm.xmnetwork.com/Images/paper.jpg?&Org2=110630" alt="Shift FollowUp Report"  width="50" height="50"></a><br>'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '" style="color:#002096;"><b>Access Shift Follow-up Report</b></a></td>'
					+ '<td style="width:75%;padding-left:15px"><p>To see the detailed list of employees needing retests and work relatedness evaluations, follow the Access Shift Follow-up Report link to the left.</p></td></tr></table>'
					+ '<br><p>Thank you for trusting Examinetics as your hearing conservation partner. We are dedicated to the health and safety of your workplace and employees.</p>'
					+ '<p>PLEASE NOTE: <i><span style="font-family:Arial;font-size:12px;">If there are employees listed on the report for whom you have already submitted retests, it does not mean that we did not receive those submissions at Examinetics. '
					+ 'It means those retests have not been entered yet into XM Solutions or reviewed yet by the audiology team. The report is updated once the data has been entered or reviewed, '
					+ 'and that will normally take approximately 10 working days. Please ignore this notice for any submissions in the past 10 days.</span></i></p></td></tr></table></body></html>'

			--===================================================================================
			-- WREs Only
			--===================================================================================
			SET @emailbodyWREOnly = 
				'<html><head><style>body {font-family: Arial; font-size: 16px;}</style></head>'
					+ '<body><table style="width:640px;"><tr><td><p>Hi:  ' + @ReportToName + '</p>'
					+ '<p>Our records indicate that you have employees with hearing shifts that <b><span style="color:#002096;">confirmed hearing shifts</span></b> that should be <b><span style="color:#002096;">evaluated for work relatedness.</span></b>.</p>'
					+ '<p>Sites affected:<b><blockquote>' + @Org9Name + '</blockquote></b></p>'
					+ '<p>Our staff of full-time occupational audiologists can perform these Work-Relatedness Evaluations for you.</p>'
					+ '<p>The evaluation is done with an easy-to-use questionnaire which can be accessed on the Shift Follow-up Report on XM Solutions.</p><br>'
					+ '<table style="margin:auto;width:100%"><tr><td style="text-align:center;border-right:1px solid black;width:100px;width:25%">'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '">'
					+ '<img src="https://xm.xmnetwork.com/Images/paper.jpg?&Org2=110630" alt="Shift FollowUp Report"  width="50" height="50"></a><br>'
					+ '<a href="https://xm.xmnetwork.com/Reports.aspx?Rpt_ID=AU0020_Shift_FollowupReport_Portal&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '" style="color:#002096;"><b>Access Shift Follow-up Report</b></a></td>'
					+ '<td style="width:75%;padding-left:15px"><p>Please click the icon to the left to see the detailed list of employees who need work-relatedness evaluations and to access the questionnaire.</p></td></tr></table>'
					+ '<br><p>Once those forms are completed, click the link below to submit them for review:<br>'
					+ '<a href="mailto:wre@examinetics.com" style="color:#002096;"><b>Email WRE Forms</b></a></p>'
					+ '<br><p>Thank you for trusting Examinetics as your hearing conservation partner. We are dedicated to the health and safety of your workplace and employees.</p>'
					+ '<p>PLEASE NOTE: <i><span style="font-family:Arial;font-size:12px;">If there are employees listed on the report for whom you have already submitted retests, it does not mean that we did not receive those submissions at Examinetics. '
					+ 'It means those retests have not been entered yet into XM Solutions or reviewed yet by the audiology team. The report is updated once the data has been entered or reviewed, '
					+ 'and that will normally take approximately 10 working days. Please ignore this notice for any submissions in the past 10 days.</span></i></p></td></tr></table></body></html>'

			IF @WhichEmailBodyToUse = 1 -- Retest Only Email
			BEGIN
				SET @bodyContent = @emailbodyRecordableShiftOnly
			END
			IF @WhichEmailBodyToUse = 2 -- Both Retest and WRE Email
			BEGIN
				SET @bodyContent =  @emailbodyRecordableShiftAndWRE
			END
			IF @WhichEmailBodyToUse = 3 --  Both Retest and WRE Email
			BEGIN
				SET @bodyContent = @emailbodyWREOnly
			END

			SET @currentBody = REPLACE(@emailTemplate,'[[body content]]', @bodyContent)
			SET @bccRecipients = 'cassie.ford@examinetics.com'

			EXEC msdb.dbo.sp_send_dbmail @profile_name				= 'WRE_Notification_Profile'
										, @subject					= @notificationEmailSubject
										, @recipients				= @bccRecipients --@ReportTo
										, @body_format				= 'html'
										, @body						= @currentBody
										, @blind_copy_recipients	= 'randy.frain@examinetics.com' --@bccRecipients

/*
			INSERT INTO DataPipe_PROD.dbo.EXM_WRE_CommunicationLog(WRE_Scheduling_ID, RunDate, Contact_No, Email)
				SELECT	ID
						, GETDATE()
						, ORG9_ID
						, @ReportTo 
				FROM #RecordsTriggeringEmails 
				WHERE ORG2_ID = @Org2Id	
					AND Contact_Email = @ReportTo 
*/
		FETCH NEXT FROM OrgReportToCursor 
		INTO @Org2Id, @Org2Name, @ReportToName, @ReportTo, @Org9Id, @Org9Name, @WhichEmailBodyToUse
	END

	CLOSE OrgReportToCursor
	DEALLOCATE OrgReportToCursor

--END

GO


