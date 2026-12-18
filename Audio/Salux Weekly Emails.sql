USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_SaluxWeeklyEmails]    Script Date: 11/1/2022 10:35:01 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

/*==========================|====================================================================================================================================
	Object Name:            up_EXM_SaluxWeeklyEmails
	Developer:              RKF
	Date:					10/31/2022
	Functional Overview:    Provide a weekly email to Salux users reminding them to view the Salux Consolidated Report for employee follow up
============================|====================================================================================================================================*/
ALTER PROCEDURE [dbo].[up_EXM_SaluxWeeklyEmails]
AS
BEGIN

	DECLARE @ReportTo					VARCHAR(800)
			, @ORG2_ID					VARCHAR(12)
			, @ORG2_NAME				VARCHAR(50)
			, @ORG9_ID					VARCHAR(12)
			, @ORG9_NAME				VARCHAR(50)
			, @URLPrefix				VARCHAR(24)
			, @emailTemplate			VARCHAR(MAX)
			, @ReportToName				VARCHAR(800)
			, @bccRecipients			VARCHAR(800)
			, @bodyContent				VARCHAR(MAX)
			, @emailSubject				VARCHAR(MAX)

	SET @URLPrefix = 'https://xm.xmnetwork.com'
	SET @emailTemplate = '<!DOCTYPE html><html lang="en" xmlns="http://www.w3.org/1999/xhtml"><head> <meta http-equiv="Content-Type" content="text/html; charSET=utf-8"/> <meta name="viewport" content="width=device-width, initial-scale=1.0"/> <title>Take Advantage of Our Work-Related Evaluations</title> <style type="text/css"> /*********** Originally based on The MailChimp ReSET FROM Fabio Carneiro, MailChimp User Experience Design More info and templates on Github: https://github.com/mailchimp/Email-Blueprints http://www.mailchimp.com &amp; http://www.fabio-carneiro.com INLINE: No. ***********/ /* Client-specific Styles */ #outlook a{padding: 0;}/* Force Outlook to provide a "view in browser" menu link. */ body{width: 100% !important; -webkit-text-size-adjust: 100%; -ms-text-size-adjust: 100%; margin: 0; padding: 0;}/* Prevent Webkit and Windows Mobile platforms FROM changing default font sizes, while not breaking desktop design. */ .ExternalClass{width: 100%;}/* Force Hotmail to display emails at full width */ .ExternalClass, .ExternalClass p, .ExternalClass span, .ExternalClass font, .ExternalClass td, .ExternalClass div{line-height: 100%;}/* Force Hotmail to display normal line spacing. More on that: http://www.emailonacid.com/forum/viewthread/43/ */ #backgroundTable{margin: 0; padding: 0; width: 100% !important; line-height: 100% !important;}/* End reSET */ /* Some sensible defaults for images 1. "-ms-interpolation-mode: bicubic" works to help ie properly resize images in IE. (if you are resizing them using the width and height attributes) 2. "border:none" removes border when linking images. 3. Updated the common Gmail/Hotmail image display fix: Gmail and Hotmail unwantedly adds in an extra space below images when using non IE browsers. You may not always want all of your images to be block elements. Apply the "image_fix" class to any image you need to fix. Bring inline: Yes. */ img{outline: none; text-decoration: none; -ms-interpolation-mode: bicubic;}a img{border: none;}.image_fix{display: block;}/** Yahoo paragraph fix: removes the proper spacing or the paragraph (p) tag. To correct we SET the top/bottom margin to 1em in the head of the document. Simple fix with little effect on other styling. NOTE: It is also common to use two breaks instead of the paragraph tag but I think this way is cleaner and more semantic. NOTE: This example recommends 1em. More info on SETting web defaults: http://www.w3.org/TR/CSS21/sample.html or http://meiert.com/en/blog/20070922/user-agent-style-sheets/ Bring inline: Yes. **/ p{margin: .5em 0;}/** Hotmail header color reSET: Hotmail replaces your header color styles with a green color on H2, H3, H4, H5, and H6 tags. In this example, the color is reSET to black for a non-linked header, blue for a linked header, red for an active header (limited support), and purple for a visited header (limited support). Replace with your choice of color. The !important is really what is overriding Hotmail''s styling. Hotmail also SETs the H1 and H2 tags to the same size. Bring inline: Yes. **/ h1, h2, h3, h4, h5, h6{color: black !important;}h1 a, h2 a, h3 a, h4 a, h5 a, h6 a{color: blue !important;}h1 a:active, h2 a:active, h3 a:active, h4 a:active, h5 a:active, h6 a:active{color: red !important; /* Preferably not the same color as the normal header link color. There is limited support for psuedo classes in email clients, this was added just for good measure. */}h1 a:visited, h2 a:visited, h3 a:visited, h4 a:visited, h5 a:visited, h6 a:visited{color: purple !important; /* Preferably not the same color as the normal header link color. There is limited support for psuedo classes in email clients, this was added just for good measure. */}/** Outlook 07, 10 Padding issue: These "newer" versions of Outlook add some padding around table cells potentially throwing off your perfectly pixeled table. The issue can cause added space and also throw off borders completely. Use this fix in your header or inline to safely fix your table woes. More info: http://www.ianhoar.com/2008/04/29/outlook-2007-borders-and-1px-padding-on-table-cells/ http://www.campaignmonitor.com/blog/post/3392/1px-borders-padding-on-table-cells-in-outlook-07/ H/T @edmelly Bring inline: No. **/ table td{border-collapse: collapse;}/** Remove spacing around Outlook 07, 10 tables More info : http://www.campaignmonitor.com/blog/post/3694/removing-spacing-FROM-around-tables-in-outlook-2007-and-2010/ Bring inline: Yes **/ table{border-collapse: collapse; mso-table-lspace: 0pt; mso-table-rspace: 0pt;}/* Styling your links has become much simpler with the new Yahoo. In fact, it falls in line with the main credo of styling in email, bring your styles inline. Your link colors will be uniform across clients when brought inline. Bring inline: Yes. */ a{color: orange;}/* Or to go the gold star route... a:link{color: orange;}a:visited{color: blue;}a:hover{color: green;}*/ /*************************************************** **************************************************** MOBILE TARGETING Use @media queries with care. You should not bring these styles inline -- so it''s recommended to apply them AFTER you bring the other stlying inline. Note: test carefully with Yahoo. Note 2: Don''t bring anything below this line inline. **************************************************** ***************************************************/ /* NOTE: To properly use @media queries and play nice with yahoo mail, use attribute SELECTors in place of class, id declarations. table[class=classname] Read more: http://www.campaignmonitor.com/blog/post/3457/media-query-issues-in-yahoo-mail-mobile-email/ */ @media only screen and (MAX-device-width: 480px){/* A nice and clean way to target phone numbers you want clickable and avoid a mobile phone FROM linking other numbers that look like, but are not phone numbers. Use these two blocks of code to "unstyle" any numbers that may be linked. The second block gives you a class to apply with a span tag to the numbers you would like linked and styled. Inspired by Campaign Monitor''s article on using phone numbers in email: http://www.campaignmonitor.com/blog/post/3571/using-phone-numbers-in-html-email/. Step 1 (Step 2: line 224) */ a[href^="tel"], a[href^="sms"]{text-decoration: none; color: black; /* or whatever your want */ pointer-events: none; cursor: default;}.mobile_link a[href^="tel"], .mobile_link a[href^="sms"]{text-decoration: default; color: orange !important; /* or whatever your want */ pointer-events: auto; cursor: default;}}/* More Specific Targeting */ @media only screen and (min-device-width: 768px) and (MAX-device-width: 1024px){/* You guessed it, ipad (tablets, smaller screens, etc) */ /* Step 1a: Repeating for the iPad */ a[href^="tel"], a[href^="sms"]{text-decoration: none; color: blue; /* or whatever your want */ pointer-events: none; cursor: default;}.mobile_link a[href^="tel"], .mobile_link a[href^="sms"]{text-decoration: default; color: orange !important; pointer-events: auto; cursor: default;}}@media only screen and (-webkit-min-device-pixel-ratio: 2){/* Put your iPhone 4g styles in here */}/* Following Android targeting FROM: http://developer.android.com/guide/webapps/targeting.html http://pugetworks.com/2011/04/css-media-queries-for-targeting-different-mobile-devices/ */ @media only screen and (-webkit-device-pixel-ratio:.75){/* Put CSS for low density (ldpi) Android layouts in here */}@media only screen and (-webkit-device-pixel-ratio:1){/* Put CSS for medium density (mdpi) Android layouts in here */}@media only screen and (-webkit-device-pixel-ratio:1.5){/* Put CSS for high density (hdpi) Android layouts in here */}/* end Android targeting */ </style><!--[if mso]><style type="text/css">.fallback-text {font-family: Calibri,Arial, sans-serif;}</style><![endif]--></head><body class="fallback-text" style="padding:20px;font-family:Calibri, Arial, sans-serif !important;">[[body content]]</body></html>'
	--SET @bccRecipients = ''

	IF EXISTS (	SELECT * 
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')  
					AND o.id = object_id(N'tempdb..#RecordsTriggeringEmails'))
	DROP TABLE #RecordsTriggeringEmails;

	SELECT	ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, WO_No
			, Contact_Name
			, Contact_Email
			, ORG9_NAME + ' - Salux™ Follow Up Hearing Tests' AS Subject_Header
	INTO #RecordsTriggeringEmails
	FROM
	(
		SELECT	DISTINCT SP.Company_No	AS ORG2_ID
				, O2.ORG_NAME			AS ORG2_NAME
				, SP.Customer_No		AS ORG9_ID
				, O9.ORG_NAME			AS ORG9_NAME
				, SP.WO_No
				, C.Name COLLATE Latin1_General_100_CI_AS AS Contact_Name
				, C.[E-Mail] AS Contact_Email
		FROM EXM_NAVISION.dbo.uv_OnDemand_WO_Header SP
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = SP.Company_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = SP.Customer_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN
				(
					SELECT	DISTINCT WorkOrderNo AS WO_No
					FROM dbo.EXM_OnDemandService
					WHERE ServiceTypeID & 1 = 1 
				) OD ON OD.WO_No = SP.WO_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Site Contact No_]
				ON CUS.No_ = SP.Customer_No
		WHERE SP.Service_End_Date <> '1/1/1753'
			AND Service_End_Date >= DATEADD(WEEK, -1, GETDATE())
			AND NULLIF(SP.WO_No, '') IS NOT NULL
			AND SP.OnDemand_Tier <> 'TIER 6'
			AND SP.Company_No NOT IN ('100000', '100030')

		UNION
		SELECT	DISTINCT SP.Company_No	AS ORG2_ID
				, O2.ORG_NAME			AS ORG2_NAME
				, SP.Customer_No		AS ORG9_ID
				, O9.ORG_NAME			AS ORG9_NAME
				, SP.WO_No
				, C.Name COLLATE Latin1_General_100_CI_AS AS Contact_Name
				, C.[E-Mail] AS Contact_Email
		FROM EXM_NAVISION.dbo.uv_OnDemand_WO_Header SP
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = SP.Company_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = SP.Customer_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN
				(
					SELECT	DISTINCT WorkOrderNo AS WO_No
					FROM dbo.EXM_OnDemandService
					WHERE ServiceTypeID & 1 = 1 
				) OD ON OD.WO_No = SP.WO_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS
					LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = CUS.[Report-To Contact No_]
				ON CUS.No_ = SP.Customer_No
		WHERE SP.Service_End_Date <> '1/1/1753'
			AND Service_End_Date >= DATEADD(WEEK, -1, GETDATE())
			AND NULLIF(SP.WO_No, '') IS NOT NULL
			AND SP.OnDemand_Tier <> 'TIER 6'
			AND SP.Company_No NOT IN ('100000', '100030')
	) X

	DECLARE OrgReportToCursor CURSOR FOR
		SELECT DISTINCT ORG2_ID
				, ORG2_NAME
				, ORG9_ID
				, ORG9_NAME
				, Contact_Name
				, Contact_Email
				, Subject_Header + ' WO: '
					+ STUFF((SELECT ',' + WO_No
								FROM #RecordsTriggeringEmails 
								WHERE ORG9_ID = RTE.ORG9_ID 
								FOR XML PATH('')),1,1,''
							) AS Subject_Header
		FROM #RecordsTriggeringEmails RTE
		WHERE NULLIF(Contact_Email, '') IS NOT NULL
		ORDER BY ORG2_NAME
				, ORG9_NAME

		OPEN OrgReportToCursor

		FETCH NEXT FROM OrgReportToCursor 
		INTO @ORG2_ID, @ORG2_NAME, @ORG9_ID, @ORG9_NAME, @ReportToName, @ReportTo, @emailSubject

		WHILE ( @@FETCH_STATUS = 0)
		BEGIN

			SET @bodyContent = '<html><head><style>body {font-family: Calibri;font-size: 16px;}</style></head>'
								+ '<body><table style="width:640px;"><tr><td>'
								+ '<p>To:  ' + @ReportToName + '</p>'
								+ '<p>Thank you for using Salux™ for your hearing testing needs.</p>'
								+ '<p>This email is intended to help you stay on top of any follow-up needed for the employees you have already tested.</p>'
								+ '<p>Please click on the "Salux Consolidated Report" icon below to see who is needing follow-up, as well as to receive a complete list of all employees tested so far this year.</p>'
								+ '<table style="margin:auto;text-align: center;width:100%;"><tr style="height:100px;display:inline-block;"><td style="text-align:center">'
								+ '<a href="' + @URLPrefix + '/Reports.aspx?FollowUp=1&utm_source=examinetics-internal&utm_medium=email&utm_campaign=WRECopyB&Org2=' + @ORG2_ID + '&Org2Name=' + @ORG2_NAME + '"><img src="' + @URLPrefix + '/Images/WRE-TestResultsCopyB.png?&Org2=' + @ORG2_ID + '"/></a>'
								+ '</td></tr><tr><td style="text-align:center">'
								+ '<a href="' + @URLPrefix + '/Reports.aspx?FollowUp=1&utm_source=examinetics-internal&utm_medium=email&utm_campaign=WRECopyB&Org2=' + @ORG2_ID + '&Org2Name=' + @ORG2_NAME + '" style="color:#002096;"><b>Salux Consolidated Report</b></a>'
								+ '</td></tr></table>'
								+ '<p>Thank you for partnering with Examinetics. We are dedicated to the health and safety of your workplace and employees.</p>'
								+ '<p>Sincerely,</p>'
								+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>The Salux Support Team</b></span><br>'
								+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">Phone: 844-Go-Salux<br>'
								+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:salux@examinetics.com">Salux Support Email</b></span>'
								+ '</td></tr></table></body></html>'

			EXEC msdb.dbo.sp_send_dbmail @profile_name				= 'WRE_Notification_Profile'
										, @subject					= @emailSubject
										--, @recipients				= 'randy.frain@examinetics.com'
										, @recipients				= @ReportTo
										, @body_format				= 'html'
										, @body						= @bodyContent
										, @blind_copy_recipients	= @bccRecipients

			FETCH NEXT FROM OrgReportToCursor 
			INTO @ORG2_ID, @ORG2_NAME, @ORG9_ID, @ORG9_NAME, @ReportToName, @ReportTo, @emailSubject
		END

	CLOSE OrgReportToCursor
	DEALLOCATE OrgReportToCursor
END


GO


