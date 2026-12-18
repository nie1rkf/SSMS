SELECT DISTINCT CO.CTAS_Rep
		, CO.CTAS_Email AS EMAIL_TO
		, 'Cintas.Referrals@Examinetics.com;bonnie.bush@examinetics.com;kim.chick@examinetics.com;mike.marchinetti@examinetics.com' AS EMAIL_CC
		, 'Cintas Referrals Corporate Scheduling Summary ' + DATENAME(MONTH, GETDATE()) + ' ' + CONVERT(VARCHAR(2), DAY(GETDATE())) + ' ' + CONVERT(VARCHAR(4), YEAR(GETDATE())) AS SUBJECT
		, DATEADD(MONTH, -2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)) AS START_DATE
		, DATEADD(YEAR, 1, DATEADD(MONTH, -2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0))) AS END_DATE
		, '<p style="font-family:Calibri,serif;font-size:16px;">'
			+ 'Good morning ' + CO.CTAS_Rep + ',<br><br>'
			+ 'This report is designed to inform you of your client''s testing status in the Examinetics system.<br><br>'
			+ 'Additionally, your accounts are on an 11 month scheduling window. If your client’s testing is not confirmed one month before their compliance date, it is marked as "Past Due" as referenced below. '
			+ 'If you have an account you are actively working, and it is due to be marked "Past Due," please communicate that with me.<br><br>'
			+ 'If any of these accounts are no longer assigned to you, please email me at <b><a href="mailto:jill.winkler@examinetics.com" style="color:#002096;">jill.winkler@examinetics.com</a></b>, and I will get the account re-assigned accordingly.<br><br>'
			+ 'Thanks so much!</p>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;"><b>Report Breakdown</b></span>'
			+ '<ul><li><span style="font-family:Calibri,serif;font-size:16px;background-color:#FF0000;"><b>PAST DUE</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 Accounts being turned over to Examinetic''s Sales Manager and Client Service Coordinator for scheduling and/or resell.</span></li>'
			+ '<li><span style="font-family:Calibri,serif;font-size:16px;color:#FF0000;"><b>< 45 Days</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 Examinetics Client Services Coordinators have the right to contact these customers independent of communication from you.</span></li>'
			+ '<li><span style="font-family:Calibri,serif;font-size:16px;color:#800080;"><b>45-89 Days</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 Actively contact these accounts for renewal & scheduling; Client Services Coordinator will not contact client without communication from you.</span></li>'
			+ '<li><span style="font-family:Calibri,serif;font-size:16px;color:#0000FF;"><b>90-119 Days</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 Begin contacting these accounts to reintroduce hearing testing requirements.</span></li>'
			+ '<li><span style="font-family:Calibri,serif;font-size:16px;"><b>> 120 Days</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 All clients in this category have not been contacted by the Client Services Coordinator. These clients should be contacted by a Cintas partner to confirm contact information or services.</span>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:red;"><b><u>Examinetics is not ready to book testing at this time.</u></b></span></li></ul>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#0000FF;background-color:#7DF9FF;"><b>Scheduled</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 Client Work Order has been scheduled but not serviced.</span><br><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#008000;background-color:#90EE90;"><b>Serviced</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 Client has received service; invoice will be shared with Cintas within ~3 days of service date.</span><br><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;"><b>Test/Bill</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 Testing has been completed and invoice generated and submitted.</span><br><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#FFA500;"><b>ORMC/RMC</b></span><span style="font-family:Calibri,serif;font-size:16px;"> &#8208 the medical clearance link is still active with these clients. Your invoice for this service will be prepared 30 days after the initial set up of the link.</span><br><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;">Thank you,</span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>Jill Winkler</b></span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><i>Account Manager</i></span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:24px;color:#222c7d;">examinetics</span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">10561 Barkley Place, Suite 400</span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">Overland Park, KS 66212</span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;">Cell: 913.749.7549</span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="http://www.examinetics.com">www.examinetics.com</a></b></span>'
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact AS CO ON CO.No_ = WOC.[Customer No_]
WHERE WOH.[Service End Date] BETWEEN DATEADD(MONTH, -2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)) AND DATEADD(YEAR, 1, DATEADD(MONTH, -2, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0)))
	AND WOH.Source = 'CINTAS'
	AND CO.CTAS_Rep <> ''
ORDER BY CO.CTAS_Rep

