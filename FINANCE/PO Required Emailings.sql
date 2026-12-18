/*
--=====================================================================================================================
-- Subscription to send out
--=====================================================================================================================
SELECT	DISTINCT SiteToContact
		, 'randy.frain@examinetics.com' AS SiteToEmail
		, Customer_Name + ' (' + Customer_No + ') - ' + ' WO# ' + WO_No + ' PO Request For Examinetics Service' AS Subject_Header
		, Contract_No
		, 2	AS Contract_View
		, Customer_No
		, 0 AS Include_LetterHead
		, WO_No
		, '<!DOCTYPE html><html><head><style>'
			+ 'p {font-family:Calibri,serif;font-size:16px;}</style></head>'
			+ '<body><p>Dear ' + SiteToContact + ',<br><br>'
			+ 'We are reaching out to notify you as of ' + Todays_Date + ' we have not received a PO for your upcoming services scheduled on ' + Service_Start_Date + ' with Examinetics.<br><br>'
			+ 'Our records indicate your company requires a PO for processing payments; and as your supplier, it’s our responsibility to ensure a PO is issued prior to the delivery of services.<br><br>'
			+ 'To ensure cancellation of testing does not occur, please submit your PO electronically through your company’s payment portal or send PO via e-mail to '
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:ar@examinetics.com">ar@examinetics.com</a></b></span> as soon as possible.<br><br>'
			+ 'Attached you will find a proforma invoice for the services that are currently scheduled to assist you in creating the PO.<br><br>'
			+ 'We appreciate your business & look forward to helping you meet your employees’ occupational health testing needs!<br><br>'
			+ 'Sincerely,</p>'
			+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>Examinetics Accounting Department</b></span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:ar@examinetics.com">ar@examinetics.com</a></b></span>'
			+ '</span><br><span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="http://www.examinetics.com">www.examinetics.com</a></b></span>'
			+ '</tr></table></body></html>' AS Commments
FROM
(
	SELECT SITE.Name	AS SiteToContact
			, SITE.[E-Mail]			AS SiteToEmail
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.contract_no		AS Contract_No
			, WOH.No_				AS WO_No
			, CASE WHEN LEFT(CONVERT(VARCHAR(10), GETDATE(), 101), 1) = '0' THEN RIGHT(CONVERT(VARCHAR(10), GETDATE(), 101), 9) ELSE CONVERT(VARCHAR(10), GETDATE(), 101) END AS Todays_Date
			, CASE WHEN LEFT(CONVERT(VARCHAR(10), S.Service_Start_Date, 101), 1) = '0' THEN RIGHT(CONVERT(VARCHAR(10), S.Service_Start_Date, 101), 9) ELSE CONVERT(VARCHAR(10), S.Service_Start_Date, 101) END AS Service_Start_Date
			, S.WO_Status
			, WOH.Service_Type
			, WOH.date_booked
			, CON.facility_po
			, CON.global_po_no
			, WOC.Customer_PO
			, CUS.cost_center
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact SITE ON SITE.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
														AND WOC.[Customer No_] = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CON ON CON.contract_no = WOH.contract_no
	--WHERE S.Service_Date BETWEEN CONVERT(DATETIME, DATEADD(DAY, 1, EOMONTH(GETDATE()))) AND CONVERT(DATETIME, EOMONTH(GETDATE(), 1))
	--WHERE WOH.[Service Start Date] BETWEEN DATEADD(WEEK, 2, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))) 
	--									AND DATEADD(WEEK, 3, DATEADD(DAY, - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	WHERE ((WOH.date_booked = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND WOH.service_type <> 'ON DEMAND')
		OR (WOH.[Service Start Date] < DATEADD(DAY, 120, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) 
				AND DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) = 4))
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL', 'CLOSED', 'SERVICED')
		AND WOH.[Source] NOT IN ('CINTAS', 'THOMPSON SAFETY')
		AND CON.facility_po = 1
		AND (COALESCE(NULLIF(CON.global_po_no, ''), NULLIF(WOC.Customer_PO, ''), NULLIF(CUS.cost_center, '')) IS NULL OR WOC.Customer_PO = 'COMMUNICATED')
		AND CUS.[Payment Method Code] <> 'CREDITCARD'
		AND NULLIF(SITE.[E-Mail], '') IS NOT NULL
		AND WOH.[Customer No_] <> '100001'
		AND CUS.[Credit Limit (LCY)] = 0


) X
where Contract_No = '162408'
	and Customer_No = '303924'
*/
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	SiteToContact			VARCHAR(50)
	, SiteToEmail			VARCHAR(80)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(50)
	, Contract_No			VARCHAR(20)
	, WO_No					VARCHAR(20)
	, Todays_Date			VARCHAR(10)
	, Service_Start_Date	VARCHAR(10)
)

INSERT INTO #TBL_TEMP
	SELECT SITE.Name	AS SiteToContact
			, SITE.[E-Mail]			AS SiteToEmail
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, WOH.contract_no		AS Contract_No
			, WOH.No_				AS WO_No
			, CASE WHEN LEFT(CONVERT(VARCHAR(10), GETDATE(), 101), 1) = '0' THEN RIGHT(CONVERT(VARCHAR(10), GETDATE(), 101), 9) ELSE CONVERT(VARCHAR(10), GETDATE(), 101) END AS Todays_Date
			, CASE WHEN LEFT(CONVERT(VARCHAR(10), S.Service_Start_Date, 101), 1) = '0' THEN RIGHT(CONVERT(VARCHAR(10), S.Service_Start_Date, 101), 9) ELSE CONVERT(VARCHAR(10), S.Service_Start_Date, 101) END AS Service_Start_Date
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS 
				LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact SITE ON SITE.No_ = CUS.[Site Contact No_]
			ON CUS.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
														AND WOC.[Customer No_] = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contract CON ON CON.contract_no = WOH.contract_no
	--WHERE S.Service_Date BETWEEN CONVERT(DATETIME, DATEADD(DAY, 1, EOMONTH(GETDATE()))) AND CONVERT(DATETIME, EOMONTH(GETDATE(), 1))
	--WHERE WOH.[Service Start Date] BETWEEN DATEADD(WEEK, 2, DATEADD(DAY, 1 - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))) 
	--									AND DATEADD(WEEK, 3, DATEADD(DAY, - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
	WHERE ((WOH.date_booked = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND WOH.service_type <> 'ON DEMAND')
		OR (WOH.[Service Start Date] < DATEADD(DAY, 120, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) 
				AND DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) = 2))
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL', 'CLOSED', 'SERVICED')
		AND WOH.[Source] NOT IN ('CINTAS', 'THOMPSON SAFETY')
		AND CON.facility_po = 1
		AND (COALESCE(NULLIF(CON.global_po_no, ''), NULLIF(WOC.Customer_PO, ''), NULLIF(CUS.cost_center, '')) IS NULL OR WOC.Customer_PO = 'COMMUNICATED')
		AND CUS.[Payment Method Code] <> 'CREDITCARD'
		AND NULLIF(SITE.[E-Mail], '') IS NOT NULL
		AND WOH.[Customer No_] <> '100001'
		AND CUS.[Credit Limit (LCY)] = 0

--=====================================================================================================================
-- Subscription to send out
--=====================================================================================================================
SELECT	DISTINCT SiteToContact
		, SiteToEmail
		, Customer_Name + ' (' + Customer_No + ') - ' + ' WO(s) ' + WO_No + ' PO Request For Examinetics Service' AS Subject_Header
		, Contract_No
		, 2	AS Contract_View
		, Customer_No
		, 0 AS Include_LetterHead
		, 1 AS Need_PO
		, 0 AS OnDemandWOs
		, 1 AS Subscription
		, 'Not Applicable' AS WO_No
		, '<!DOCTYPE html><html><head><style>'
			+ 'p {font-family:Calibri,serif;font-size:16px;}</style></head>'
			+ '<body><p>Dear ' + SiteToContact + ',<br><br>'
			+ 'We are reaching out to notify you as of ' + Todays_Date + ' we have not received a PO for your upcoming services scheduled on ' + REPLACE(Service_Start_Date, '|', ' & ') + ' with Examinetics.<br><br>'
			+ 'Our records indicate your company requires a PO for processing payments; and as your supplier, it’s our responsibility to ensure a PO is issued prior to the delivery of services.<br><br>'
			+ 'To ensure cancellation of testing does not occur, please submit your PO electronically through your company’s payment portal or send PO via e-mail to '
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:ar@examinetics.com">ar@examinetics.com</a></b></span> as soon as possible.<br><br>'
			+ 'Attached you will find a proforma invoice for the services that are currently scheduled to assist you in creating the PO.<br><br>'
			+ 'We appreciate your business & look forward to helping you meet your employees’ occupational health testing needs!<br><br>'
			+ 'Sincerely,</p>'
			+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>Examinetics Accounting Department</b></span><br>'
			+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:ar@examinetics.com">ar@examinetics.com</a></b></span>'
			+ '</span><br><span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="http://www.examinetics.com">www.examinetics.com</a></b></span>'
			+ '</tr></table></body></html>' AS Commments
FROM
(
	SELECT	DISTINCT SiteToContact		
			, SiteToEmail		
			, Customer_No		
			, Customer_Name		
			, Contract_No		
			, Todays_Date		
			, STUFF((	SELECT ', ' + WO_No
					FROM #TBL_TEMP 
					WHERE Customer_No = T.Customer_No 
					ORDER BY WO_No
					FOR XML PATH('')),1,1,''
				) AS WO_No
			, STUFF((	SELECT '|' + Service_Start_Date
					FROM #TBL_TEMP 
					WHERE Customer_No = T.Customer_No 
					ORDER BY Service_Start_Date
					FOR XML PATH('')),1,1,''
				) AS Service_Start_Date
	FROM #TBL_TEMP T
) X
--where Contract_No = '162408'
--	and Customer_No = '303924'
