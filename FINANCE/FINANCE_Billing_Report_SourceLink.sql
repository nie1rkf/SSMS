declare @PARM_START	datetime
declare @PARM_STOP	datetime
declare @PARM_SALESCODE	varchar(20)
set @PARM_START = '3/30/2026'
set @PARM_STOP = '3/30/2026'

SELECT	C.[Company No_]					AS Company_No
		, C.[Company Name]				AS Company_Name
		, SIH.[Sell-to Customer No_]	AS Customer_No
		, SIH.[Sell-to Customer Name]	AS Customer_Name
		, C.[Salesperson Code]			AS Salesperson
		, NULLIF(SIL.Service_Start_Date, '17530101')	AS Service_Start_Date
		, NULLIF(SIL.Service_End_Date, '17530101')		AS Service_End_Date
		, 'Source Link'					AS Service_Type
		, C.City + ', ' + C.County		AS Location
		, 'Source Link'					AS WOH_Source
		, REPLACE(REPLACE(CUST.CollectorId, 'TPA\', ''), '.', ' ' )	AS CollectorId
		, CASE WHEN COMP.Monthly_Billing	= 1 THEN 'X' ELSE '' END	AS Monthly_Billing
		, CASE WHEN COMP.Portal_Billing		= 1 THEN 'X' ELSE '' END	AS Portal_Billing
		, SIH.[Work Order No_]		AS WO_No
		, SIH.No_					AS Invoice_No
		, SIH.[Posting Date]		AS Posting_Date
		, SIL.Amount
		, SIL.Tax 
		, SIL.AmountIncVAT
		, CON.facility_po			AS Facility_PO
		, CON.global_po_no			AS Global_PO
		, NULL			AS Customer_PO
		, CUST.cost_center			AS Cost_Center
		, COMP.Portal				AS Portal	
		, NULL						AS New_Customer
		, PO.PO_Comments
		, Portal.Portal_Comments
		, SIH.[SourceLink Order Ref_ No_] 
FROM dbo.[Examinetics$Sales Invoice Header] SIH
	INNER JOIN 
		(
			SELECT [Document No_] AS Invoice_No
					, MIN([Service Date]) AS Service_Start_Date
					, MAX([Service Date]) AS Service_End_Date
					, CONVERT(DEC(10,2), SUM(Amount))				AS Amount
					, CONVERT(DEC(10,2), SUM([Amount Including VAT]) - SUM(Amount)) AS Tax 
					, CONVERT(DEC(10,2), SUM([Amount Including VAT]))		AS AmountIncVAT
			FROM dbo.[Examinetics$Sales Invoice Line]
			GROUP BY [Document No_]
		) SIL ON SIL.Invoice_No = SIH.No_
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
AND SIH.No_ = '492450'
--GROUP BY C.[Company No_]				
--		, C.[Company Name]			
--		, SIH.[Sell-to Customer No_]			
--		, SIH.[Sell-to Customer Name]
--		, C.[Salesperson Code]		
--		, SIH.[Injury Date]
--		, C.City + ', ' + C.County
--		, REPLACE(REPLACE(CUST.CollectorId, 'TPA\', ''), '.', ' ' )
--		, COMP.Monthly_Billing	
--		, COMP.Portal_Billing	
--		, SIH.[Work Order No_]
--		, SIH.No_					
--		, SIH.[Posting Date]
--		, CON.facility_po
--		, CON.global_po_no
--		, CUST.cost_center
--		, COMP.Portal
--		, PO.PO_Comments
--		, Portal.Portal_Comments
--		, SIH.[SourceLink Order Ref_ No_] 
ORDER BY C.[Company Name]
		, SIH.[Sell-to Customer No_]


--SELECT opportunity_key, *
--FROM dbo.[Examinetics$Work Order Header]
--WHERE no_ = '761144'