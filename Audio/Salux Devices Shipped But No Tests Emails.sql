/*==========================|====================================================================================================================================
	Object Name:            up_EXM_SaluxDeviceShippedButNoTestEmails
	Developer:              RKF
	Date:					11/1/2022
	Functional Overview:    Provide an email to Salux users reminding a device has been received but no tests have been conducted
============================|====================================================================================================================================*/
CREATE PROCEDURE dbo.up_EXM_SaluxDeviceShippedButNoTestEmails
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
	SET @bccRecipients = 'salux@examinetics.com'

	IF EXISTS (	SELECT * 
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')  
					AND o.id = object_id(N'tempdb..#RecordsTriggeringEmails'))
	DROP TABLE #RecordsTriggeringEmails;

	SELECT	DISTINCT WOH.Company_No AS  ORG2_ID
			, O2.ORG_NAME			AS ORG2_NAME
			, WOH.Customer_No		AS ORG9_ID
			, O9.ORG_NAME			AS ORG9_NAME
			, WOH.WO_No
			, CONVERT(VARCHAR(10), WOS.Date_Shipped, 101) AS Date_Shipped
			, WOH.ProgramToContactName AS Contact_Name
			, WOH.ProgramToContactEmail AS Contact_Email
			, O9.ORG_NAME + ' - Salux™ Follow Up Program' AS Subject_Header
	INTO #RecordsTriggeringEmails
	FROM EXM_NAVISION.dbo.uv_OnDemand_WO_Header WOH
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = WOH.Company_No COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = WOH.Customer_No COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_NAVISION.dbo.uv_OnDemandWorkOrderShipping WOS ON WOS.WorkOrderNo = WOH.WO_No
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT WorkOrderNo AS WO_No
				FROM dbo.EXM_OnDemandService
				WHERE ServiceTypeID & 1 = 1 
			) OD ON OD.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
	WHERE WOH.Service_End_Date > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND WOH.Company_No NOT IN ('100000', '100001', '100030')
		AND DATEADD(WEEK, 1, WOS.Date_Shipped) < CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND OD.WO_No IS NULL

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
								+ '<p>Thank you for subscribing to Salux™. You have started an exciting journey in the next evolution of hearing testing.</p>'
								+ '<p>Recently, we shipped your kit in the mail and sent you via email your log-in information. It looks like you haven’t gotten set up yet.</p>'
								+ '<p>We are here to support you. Please reach out to our team if you need any help getting your account set up or starting your hearing testing.</p>'
								+ '<p>Sincerely,</p>'
								+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>The Salux Support Team</b></span><br>'
								+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">Phone: 844-Go-Salux<br>'
								+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:salux@examinetics.com">Salux Support Email</b></span>'
								+ '</td></tr></table></body></html>'

			EXEC msdb.dbo.sp_send_dbmail @profile_name				= 'WRE_Notification_Profile'
										, @subject					= @emailSubject
									--	, @recipients				= 'randy.frain@examinetics.com'
										, @recipients				= @ReportTo
										, @blind_copy_recipients	= @bccRecipients
										, @body_format				= 'html'
										, @body						= @bodyContent

			FETCH NEXT FROM OrgReportToCursor 
			INTO @ORG2_ID, @ORG2_NAME, @ORG9_ID, @ORG9_NAME, @ReportToName, @ReportTo, @emailSubject
		END

	CLOSE OrgReportToCursor
	DEALLOCATE OrgReportToCursor
END


GO

