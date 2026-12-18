/*
SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.No_				AS WO_No
		, S.Service_Start_Date	AS Service_Start_Date
		, S.Service_End_Date	AS Service_End_Date
		, CON.contract_no		AS Contract_No
		, CASE WHEN CON.facility_po = 1 THEN 'Yes' ELSE 'No' END AS Facility_PO
		--, CON.global_po_no		AS Global_PO
		--, WOC.Customer_PO		AS Customer_PO
		--, CUS.cost_center		AS Cost_Center
		, CUS.[Payment Method Code]		AS Payment_Method_Code
		, BILL.No_				AS Site_To_ContactNo
		, BILL.Name				AS Site_To_Contact
		, BILL.[E-Mail]			AS Site_To_Email
*/
--=====================================================================================================================
-- Subscription to send out
--=====================================================================================================================
SELECT	SiteToContact
		, SiteToEmail
		, Customer_Name + ' (' + Customer_No + ') - ' + ' WO # ' + WO_No + ' PO Request For Examinetics Service' AS Subject_Header
		, Contract_No
		, 2	AS Contract_View
		, Customer_No
		, 'false' AS Include_LetterHead
		, '<!DOCTYPE html><html><head><style>'
			+ 'p {font-family:Calibri,serif;font-size:16px;}</style></head>'
			+ '<body><p>Dear ' + SiteToContact + ',<br><br>'
			+ 'We are reaching out to notify you as of ' + Todays_Date + ' we have not received a PO for your upcoming services scheduled on ' + Service_Start_Date + ' with Examinetics.<br><br>'
			+ 'Our records indicate your company requires a PO for processing payments; and as your supplier, it’s our responsibility to ensure a PO is issued prior to the delivery of services.<br><br>'
			+ 'To ensure cancellation of testing does not occur, please submit your PO electronically through your company’s payment portal or send PO via e-mail to '
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:contracts@examinetics.com">contracts@examinetics.com</a></b></span> as soon as possible.<br><br>'
			+ 'Attached you will find a proforma invoice for the services that are currently scheduled to assist you in creating the PO.<br><br>'
			+ 'We appreciate your business & look forward to helping you meet your employees’ occupational health testing needs!<br><br>'
			+ 'Sincerely,</p>'
			+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>Examinetics Accounting Department</b></span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:contracts@examinetics.com">contracts@examinetics.com</a></b></span>'
			+ '</span><br><span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="http://www.examinetics.com">www.examinetics.com</a></b></span>'
			+ '</tr></table></body></html>' AS Commments
FROM
(
	SELECT BILL.Name	AS SiteToContact
			, BILL.[E-Mail]			AS SiteToEmail
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, CON.contract_no		AS Contract_No
			, WOH.No_				AS WO_No
			, CASE WHEN LEFT(CONVERT(VARCHAR(10), GETDATE(), 101), 1) = '0' THEN RIGHT(CONVERT(VARCHAR(10), GETDATE(), 101), 9) ELSE CONVERT(VARCHAR(10), GETDATE(), 101) END AS Todays_Date
			, CASE WHEN LEFT(CONVERT(VARCHAR(10), S.Service_Start_Date, 101), 1) = '0' THEN RIGHT(CONVERT(VARCHAR(10), S.Service_Start_Date, 101), 9) ELSE CONVERT(VARCHAR(10), S.Service_Start_Date, 101) END AS Service_Start_Date
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Customer CUS 
				LEFT OUTER JOIN dbo.Examinetics$Contact BILL ON BILL.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
														AND WOC.[Customer No_] = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
				INNER JOIN dbo.Examinetics$Contract CON ON CON.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN '4/1/2022' AND '4/30/2022'
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL', 'CLOSED')
		AND WOH.[Source] NOT IN ('CINTAS')
		AND CON.facility_po = 1
		AND (COALESCE(NULLIF(CON.global_po_no, ''), NULLIF(WOC.Customer_PO, ''), NULLIF(CUS.cost_center, '')) IS NULL OR WOC.Customer_PO = 'communicated')
		AND NULLIF(BILL.[E-Mail], '') IS NOT NULL
		AND CUS.[Payment Method Code] <> 'CREDITCARD'
) X
