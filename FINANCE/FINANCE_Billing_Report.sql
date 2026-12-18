
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_SERVICE	VARCHAR(20)
DECLARE @PARM_SALESCODE	VARCHAR(20)

SET @PARM_START = '1/1/2025'
SET @PARM_STOP	= '7/30/2025'
--SET @PARM_SALESCODE = 'SGAY'

SELECT	C.[Company No_]				AS Company_No
		, C.[Company Name]			AS Company_Name
		, WOH.[Customer No_]		AS Customer_No
		, WOH.[Customer Name]		AS Customer_Name
		, C.[Salesperson Code]		AS Salesperson
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
		, WOH.Service_Type			AS Service_Type
		, WOH.[Service City] + ', ' + WOH.[Service State]	AS Location
		, WOH.Source				AS WOH_Source
		, REPLACE(REPLACE(CUST.CollectorId, 'TPA\', ''), '.', ' ' )	AS CollectorId
		, CASE WHEN COMP.Monthly_Billing	= 1 THEN 'X' ELSE '' END	AS Monthly_Billing
		, CASE WHEN COMP.Portal_Billing		= 1 THEN 'X' ELSE '' END	AS Portal_Billing
		, WOH.No_					AS WO_No
		, SIH.No_					AS Invoice_No
		, SIH.[Posting Date]		AS Posting_Date
		, CONVERT(DEC(10,2), SUM(SIL.Amount))				AS Amount
		, CONVERT(DEC(10,2), SUM(SIL.[Amount Including VAT]) - SUM(SIL.Amount)) AS Tax 
		, CONVERT(DEC(10,2), SUM(SIL.[Amount Including VAT]))		AS AmountIncVAT
		, CON.facility_po			AS Facility_PO
		, CON.global_po_no			AS Global_PO
		, WOC.Customer_PO			AS Customer_PO
		, CUST.cost_center			AS Cost_Center
		, COMP.Portal			AS Portal	
		, WOH.[New Customer]		AS New_Customer
		, PO.PO_Comments
		, Portal.Portal_Comments
FROM dbo.[Examinetics$Sales Invoice Header] SIH
	INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = WOH.[Customer No_]
			INNER JOIN dbo.Examinetics$Contact C 
					INNER JOIN dbo.Examinetics$Contact COMP ON COMP.No_ = C.[Company No_]
				ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.[No_]
													AND WOC.[Customer No_] = WOH.[Customer No_]
		ON WOH.No_ = SIH.[Work Order No_]
	LEFT OUTER JOIN dbo.Examinetics$Contract CON ON CON.contract_no = WOH.contract_no
	LEFT OUTER JOIN
		(	
			SELECT C.No_ AS Customer_No
					, C.Comment AS PO_Comments
			FROM dbo.[Examinetics$Comment Line] C
			WHERE LTRIM(RTRIM(Comment)) <> ''
				AND [Role] = 'PO'
		) PO ON PO.Customer_No = WOH.[Customer No_]
	LEFT OUTER JOIN
		(	
			SELECT C.No_ AS Customer_No
					, C.Comment AS Portal_Comments
			FROM dbo.[Examinetics$Comment Line] C
			WHERE LTRIM(RTRIM(Comment)) <> ''
				AND [Role] = 'Portal'
		) Portal ON Portal.Customer_No = WOH.[Customer No_]
WHERE SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
		AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR @PARM_SALESCODE IS NULL)
		AND WOH.service_type IN (@PARM_SERVICE)
GROUP BY C.[Company No_]				
		, C.[Company Name]			
		, WOH.[Customer No_]					
		, WOH.[Customer Name]				
		, C.[Salesperson Code]		
		, WOH.[Service Start Date]
		, WOH.[Service End Date]
		, WOH.Service_Type			
		, WOH.[Service City] + ', ' + WOH.[Service State]
		, WOH.Source
		, REPLACE(REPLACE(CUST.CollectorId, 'TPA\', ''), '.', ' ' )
		, COMP.Monthly_Billing	
		, COMP.Portal_Billing	
		, WOH.No_
		, SIH.No_					
		, SIH.[Posting Date]
		, CON.facility_po
		, CON.global_po_no
		, WOC.Customer_PO
		, CUST.cost_center
		, COMP.Portal
		, WOH.[New Customer]		
		, PO.PO_Comments
		, Portal.Portal_Comments
ORDER BY C.[Company Name]
		, WOH.[Customer Name]

--==============================================================================================================================
-- Source Link
--==============================================================================================================================
SELECT	C.[Company No_]					AS Company_No
		, C.[Company Name]				AS Company_Name
		, SIH.[Sell-to Customer No_]	AS Customer_No
		, SIH.[Sell-to Customer Name]	AS Customer_Name
		, C.[Salesperson Code]			AS Salesperson
		, SIH.[Injury Date]				AS Service_Start_Date
		, SIH.[Injury Date]				AS Service_End_Date
		, 'Source Link'					AS Service_Type
		, C.City + ', ' + C.County		AS Location
		, 'Source Link'					AS WOH_Source
		, REPLACE(REPLACE(CUST.CollectorId, 'TPA\', ''), '.', ' ' )	AS CollectorId
		, CASE WHEN COMP.Monthly_Billing	= 1 THEN 'X' ELSE '' END	AS Monthly_Billing
		, CASE WHEN COMP.Portal_Billing		= 1 THEN 'X' ELSE '' END	AS Portal_Billing
		, SIH.[Work Order No_]		AS WO_No
		, SIH.No_					AS Invoice_No
		, SIH.[Posting Date]		AS Posting_Date
		, CONVERT(DEC(10,2), SUM(SIL.Amount))				AS Amount
		, CONVERT(DEC(10,2), SUM(SIL.[Amount Including VAT]) - SUM(SIL.Amount)) AS Tax 
		, CONVERT(DEC(10,2), SUM(SIL.[Amount Including VAT]))		AS AmountIncVAT
		, CON.facility_po			AS Facility_PO
		, CON.global_po_no			AS Global_PO
		, NULL			AS Customer_PO
		, CUST.cost_center			AS Cost_Center
		, COMP.Portal				AS Portal	
		, NULL						AS New_Customer
		, PO.PO_Comments
		, Portal.Portal_Comments
		, SIH.[SourceLink Order Ref_ No_] AS SL_Invoice_No
FROM dbo.[Examinetics$Sales Invoice Header] SIH
	INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
	INNER JOIN dbo.Examinetics$Contact C 
			INNER JOIN dbo.Examinetics$Customer CUST ON CUST.No_ = C.No_
			INNER JOIN dbo.Examinetics$Contact COMP ON COMP.No_ = C.[Company No_]
		ON C.No_ = SIH.[Sell-to Customer No_]
	LEFT OUTER JOIN dbo.Examinetics$Contract CON ON CON.contract_no = MIS_Reports.[dbo].[uf_NAV_Contract_ForDate_V2] (SIH.[Sell-to Customer No_], SIH.[Posting Date])
	LEFT OUTER JOIN
		(	
			SELECT C.No_ AS Customer_No
					, C.Comment AS PO_Comments
			FROM dbo.[Examinetics$Comment Line] C
			WHERE LTRIM(RTRIM(Comment)) <> ''
				AND [Role] = 'PO'
		) PO ON PO.Customer_No = SIH.[Sell-to Customer No_]
	LEFT OUTER JOIN
		(	
			SELECT C.No_ AS Customer_No
					, C.Comment AS Portal_Comments
			FROM dbo.[Examinetics$Comment Line] C
			WHERE LTRIM(RTRIM(Comment)) <> ''
				AND [Role] = 'Portal'
		) Portal ON Portal.Customer_No = SIH.[Sell-to Customer No_]
WHERE SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
	AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR @PARM_SALESCODE IS NULL)
	AND SIH.[SourceLink Order Ref_ No_] <> ''
--AND SIH.No_ = '462830'
GROUP BY C.[Company No_]				
		, C.[Company Name]			
		, SIH.[Sell-to Customer No_]			
		, SIH.[Sell-to Customer Name]
		, C.[Salesperson Code]		
		, SIH.[Injury Date]
		, C.City + ', ' + C.County
		, REPLACE(REPLACE(CUST.CollectorId, 'TPA\', ''), '.', ' ' )
		, COMP.Monthly_Billing	
		, COMP.Portal_Billing	
		, SIH.[Work Order No_]
		, SIH.No_					
		, SIH.[Posting Date]
		, CON.facility_po
		, CON.global_po_no
		, CUST.cost_center
		, COMP.Portal
		, PO.PO_Comments
		, Portal.Portal_Comments
		, SIH.[SourceLink Order Ref_ No_] 
ORDER BY C.[Company Name]
		, SIH.[Sell-to Customer No_]