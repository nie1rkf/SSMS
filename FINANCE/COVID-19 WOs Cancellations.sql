SELECT	DISTINCT WOH.No_		AS WO_No
		, WOH.[Account Administrator] AS CSC
		, WOH.service_type		AS Service_Type
		, S.WO_Status			AS WO_Status
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, S.Service_Start_Date	AS Service_Start_Date
		, S.Service_End_Date	AS Service_End_Date
		, WOH.date_cancelled	AS Cancelled_Date
		, CONVERT(DEC(10,2), CASE WHEN WOL.No_ = 'CANCEL' THEN WOL.Amount ELSE 0 END) AS Cancellation_Fee
		, WOH.[Reason Code]		AS Reason_Code
		, WOL.[Invoice No_]		AS Invoice_No
		, INV.[Posting Date]	AS INV_Posting_Date
		, CONVERT(DEC(10,2), INV.[Sales (LCY)])	AS INV_Amt
		, B.PAY_Posting_Date
		, C.Name				AS Site_Contact
		, C.[E-Mail]			AS Site_Contact_Email
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUS
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = CUS.[Site Contact No_]
		ON CUS.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S on S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												AND WOL.Type = 'CHARGE'
												AND WOL.[Billing Option] <> 'CANCELLED'
												--AND WOL.No_ <> 'CANCEL'
	LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Cust_ Ledger Entry] INV 
			LEFT OUTER JOIN 
				(
					SELECT [Cust_ Ledger Entry No_] AS Cust_Ledger_Entry_No
							, MAX(NULLIF([Posting Date], '17530101')) AS PAY_Posting_Date
					FROM EXM_NAVISION.dbo.[Examinetics$Detailed Cust_ Ledg_ Entry]
					WHERE [Entry Type] = 2
					GROUP BY [Cust_ Ledger Entry No_]
				) B ON B.Cust_Ledger_Entry_No = INV.[Entry No_]
		ON INV.[Document No_] = WOL.[Invoice No_]
			AND INV.[Sales (LCY)] <> 0
WHERE S.WO_Status NOT IN ('LOST')
	AND WOH.[Reason Code] = 'COVID-19'
