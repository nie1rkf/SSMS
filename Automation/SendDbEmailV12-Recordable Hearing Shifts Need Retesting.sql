USE DataPipe_PROD

/***********************************************************************************************************************************************************************************************************************
  History                                                                                                                                                                                                                         
2018-12-31	-	Confirmed with Sean, the changes to the call to action, as well as 
				 the chnages Dr. B wanted to see regarding mentioning the company 
				 and facilities in the email. 

*********************************************************************************************************************************************************************************************************************************/
/*
Steps for Execution:
1. Ensure bbc recipients is SET properly. (This would be the person who is going to be helping validate how many actual emails were sent).  
2. Validate that there are records to send by running the inner query that populates the RecordsTriggeringEmails temp table. If the numbers look off, consult with DMS to see if the process that populates the EXM_WRE_Scheduling table ran successfully. 
3. Note: If you want to see what the emails will look like before sending them out, you can comment out this line in the cursor which reSETs the currentRecipients to teh ReportTo contat. Earlier in the query we SET the currentRecipients to the bcc recipients, so by commenting out the line in the cursor which SETs it to the report to, the bcc recipient will be the only one to receive the emails. 
4. Final Note: when this process was first written, we were sending emails out on a quarterly basis. Currently we are sending them out monthly, so there are a few lines that relate to quarters and they are commented out. 
*/

	SET nocount on
	DECLARE @ReportTo					VARCHAR(800)
			, @Org2Id					VARCHAR(20)
			, @Org2Name					VARCHAR(50)
			, @Org9Markup				VARCHAR(MAX)
			, @ReportToName				VARCHAR(800)
			, @currentBody				VARCHAR(MAX)
			, @emailSubject				VARCHAR(MAX)
			, @URLPrefix				VARCHAR(24)
			, @emailTemplate			VARCHAR(MAX)
			, @bodyContent				VARCHAR(MAX)
			, @bccRecipients			VARCHAR(800)
			, @notificationEmailSubject VARCHAR(MAX)
			, @CleansedOrg2Name			VARCHAR(MAX)

	SET @URLPrefix = 'https://xm.xmnetwork.com'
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

	SET @bccRecipients = 'randy.frain@examinetics.com'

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
			INNER JOIN EXM_Navision.dbo.Examinetics$Customer CUS 
					INNER JOIN EXM_Navision.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
				ON CUS.[No_] = WRE.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE YEAR(WRE.Service_End_Date) = YEAR(GETDATE()) - 1
			AND WRE.Report_To_Send IN (1,2) 
			AND (WRE.Pending_REC_Retest > 0 
			AND WRE.Pending_Quest = 0 
			AND WRE.Pending_Addition_Info = 0)
			AND C.[E-Mail] IS NOT NULL

		UNION
		SELECT	WRE.Id
				, DATEPART(YEAR, Service_End_Date) AS Yr
				, DATEPART(QUARTER, Service_End_Date) AS Qtr
				, WRE.ORG2_ID
				, WRE.ORG9_ID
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
			INNER JOIN EXM_Navision.dbo.Examinetics$Customer CUS 
					INNER JOIN EXM_Navision.dbo.Examinetics$Contact C ON C.No_ = CUS.[Report-To Contact No_]
				ON CUS.[No_] = WRE.ORG9_ID COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE YEAR(WRE.Service_End_Date) = YEAR(GETDATE())
			AND WRE.Report_To_Send IN (1,2) 
			AND (WRE.Pending_REC_Retest > 0 
			AND WRE.Pending_Quest = 0 
			AND WRE.Pending_Addition_Info = 0)
			AND C.[E-Mail] IS NOT NULL
	) T 

		--select * from #RecordsTriggeringEmails

DECLARE OrgReportToCursor CURSOR FOR
	SELECT DISTINCT top 1 ORG2_ID
			, Company_Name
			, STUFF((SELECT ', ' + Contact_Name
						FROM #RecordsTriggeringEmails 
						WHERE ID = RTE.ID 
						FOR XML PATH('')),1,1,''
					) AS Contact_Name
			, STUFF((SELECT ';' + Contact_Email
						FROM #RecordsTriggeringEmails 
						WHERE ID = RTE.ID 
						FOR XML PATH('')),1,1,''
					) AS Contact_Email
			, REPLACE(SUBSTRING((SELECT DISTINCT Facility_Name +'|' AS [text()] 
							FROM #RecordsTriggeringEmails RTE2 WHERE RTE2.ID = RTE.ID 
							FOR XML PATH ('')), 0, 1000), '|', '<br>') AS FacilityMarkup
	FROM #RecordsTriggeringEmails RTE
	WHERE NULLIF(Contact_Email, '') IS NOT NULL
	ORDER BY Company_Name

OPEN OrgReportToCursor

FETCH NEXT FROM OrgReportToCursor 
INTO @Org2Id, @Org2Name, @ReportToName, @ReportTo, @Org9Markup

WHILE ( @@FETCH_STATUS = 0)
BEGIN
	SET @CleansedOrg2Name = REPLACE(@Org2Name,'&', '%26')
	SET @notificationEmailSubject = @CleansedOrg2Name + '-Recordable Hearing Shifts Needing Retests'
	SET @emailSubject = @CleansedOrg2Name  + ' (#' + @Org2Id + ') — {{Enter Facility City}}'

	SET @bodyContent = '<html><head><style>'
						+ 'body {font-family: Arial; font-size: 16px;}'
						+ '</style></head>'
						+ '<body><table style="width:640px;"><tr><td>'
						+ '<p>Hi:  ' + @ReportToName + ', ' + @Org2Name + '</p>'
						+ '<p>Our records indicate that you have employees with hearing shifts that <b><span style="color:#002096;">have not been retested</span></b>.</p>'
						+ '<p>Sites affected:<b><blockquote>' + @Org9Markup + '</blockquote></b></p><br>'
						+ '<table style="margin:auto;width:100%;">'
						+ '<tr style="height:100px; display:inline-block;">'
						+ '<td style="text-align: left;vertical-align: top">'
						+ '<p>If you need assistance getting the retests completed,<br>'
						+ 'Examinetics’ Salux™ tablet-based portable<br>'
						+ 'audiometer lets you test your employees on-demand<br>'
						+ 'at your location. We have a flexible rental offering<br>'
						+ 'that allows you test when convenient for you.</p>'
						+ '<p>To learn more about renting Salux, please visit our website: <a href = "https://www.examinetics.com/our-services/hearing-testing/" style="color:#002096;"><b>Examinetics Hearing Testing Options</b></a></p>'
						+ '</td><td>'
						+ '<img src="https://xm.xmnetwork.com/Images/Salux_Equipment.jpg" alt="Salux Equipment" width="200" height="150">'
						+ '</td></tr></table><br><br><br><br>'
						+ '<table style="margin:auto;width:100%;border-top:1px solid black">'
						+ '<tr><td style="padding-top:15px;padding-bottom:15px"><p>To see the detailed list of employees needing retests follow the link:</p></td></tr></table>'
						+ '<table style="margin:auto;width:100%">'
						+ '<tr><td style="text-align:center;border-right:1px solid black;width:100px;width:25%">'
						+ '<a href="https://xm.xmnetwork.com/Reports.aspx?FollowUp=1&utm_source=examinetics-internal&utm_medium=email&utm_campaign=WRECopyB&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '">'
						+ '<img src="https://xm.xmnetwork.com/Images/paper.jpg?&Org2=' + @Org2Id + '" alt="Shift FollowUp Report"  width="50" height="50"></a><br>'
						+ '<a href="https://xm.xmnetwork.com/Reports.aspx?FollowUp=1&utm_source=examinetics-internal&utm_medium=email&utm_campaign=WRECopyB&Org2=' + @Org2Id + '&Org2Name='+ @Org2Name + '" style="color:#002096;"><b>Access Shift Follow-up Report</b></a>'
						+ '</td><td style="width:75%;padding-left:15px">'
						+ '<p>If you have already retested your employees, please send those results to <a href="mailto:dataservices@examinetics.com?subject=' + @emailSubject + ' — {{provide brief description of attachment}}" style="color:#002096;">'
						+ '<b>dataservices@examinetics.com</b></a> using the following format for your subject line:<br><br>Company Name – Location Name – Hearing Retests.</p>'
						+ '</td></tr></table><br>'
						+ '<p>Thank you for trusting Examinetics as your hearing conservation partner. We are dedicated to the health and safety of your workplace and employees.</p>'
						+ '<p>PLEASE NOTE: <i><span style="font-family:Arial;font-size:12px;">If there are employees listed on the report for whom you have already submitted retests, it does not mean that we did not receive those submissions at Examinetics. '
						+ 'It means those retests have not been entered yet into XM Solutions or reviewed yet by the audiology team. The report is updated once the data has been entered or reviewed, '
						+ 'and that will normally take approximately 10 working days. Please ignore this notice for any submissions in the past 10 days.</span></i></p>'
						+ '</td></tr></table></body></html>'

	SET @currentBody = REPLACE(@emailTemplate,'[[body content]]', @bodyContent)
	EXEC msdb.dbo.sp_send_dbmail @profile_name				= 'WRE_Notification_Profile'
								, @subject					= @notificationEmailSubject
								--, @recipients				= @ReportTo
								, @body_format				= 'html'
								, @body						= @currentBody
								, @blind_copy_recipients	= @bccRecipients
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
	INTO @Org2Id, @Org2Name, @ReportToName, @ReportTo, @Org9Markup
END

CLOSE OrgReportToCursor
DEALLOCATE OrgReportToCursor
