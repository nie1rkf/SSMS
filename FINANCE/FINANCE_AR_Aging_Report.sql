DECLARE @PARM_CollectorId	VARCHAR(50)
DECLARE @PARM_Subscription	INT
SET @PARM_CollectorId = 'ALL' --'RASHANDA MCMILLON'
SET @PARM_Subscription = 0

DECLARE @PARM_DATE	DATETIME
SET @PARM_DATE = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

SELECT	T1.Company_No
		, T1.Company_Name
		, T1.Customer_No
		, T1.Customer_Name
		, T1.Service_Type
		, T1.Source
		, T1.Net_Terms
		, T1.CollectorId
		, T1.Sales_Person
		, T1.Monthly_Billing
		, T1.Credit_Limit
		, T1.Credit_Hold_Reason
		, T1.Portal_Billing
		, T1.Facility_PO
		, T1.Global_PO
		, T1.Customer_PO
		, T1.Cost_Center
		, T1.Portal
		, T1.Invoice_Date
		, T1.Due_Date
		, T1.Next_Due_Date
		, T1.Description
		, T1.Document_Type
		--, T1.Document_Type_No
		, T1.Document_No
		, T1.Amount
		, T1.CurrentDays
		, T1.To30Days
		, T1.To60Days
		, T1.To90Days
		, T1.Greater90Days
		, CA.ActionDate
		, CA.ActionType
		, NULLIF(CA.FollowupOrPromiseDate, '17530101') AS FollowupOrPromiseDate
		, STUFF((	SELECT ', ' + NoteLine1
					FROM dbo.[Examinetics$Collect Action]
					WHERE CustomerID = CA.CustomerID 
						AND ActionDate = CA.ActionDate
					FOR XML PATH('')),1,1,'') AS NoteLine
FROM
(
	SELECT	T.Company_No
			, T.Company_Name
			, T.Customer_No
			, T.Customer_Name
			, T.Service_Type
			, T.Source
			, T.Net_Terms
			, T.CollectorId
			, T.Sales_Person
			, T.Monthly_Billing
			, T.Credit_Limit
			, T.Credit_Hold_Reason
			, T.Portal_Billing
			, T.Facility_PO
			, T.Global_PO
			, T.Customer_PO
			, T.Cost_Center
			, T.Portal
			, T.Invoice_Date
			, T.Due_Date
			, T.Next_Due_Date
			, T.Description
			, T.Document_Type
			--, T.Document_Type_No
			, T.Document_No
			, SUM(CONVERT(DEC(10,2), T.Amount)) AS Amount
			, SUM(CASE WHEN DATEDIFF(DAY, T.Due_Date, @PARM_DATE) <= 0 THEN CONVERT(DEC(10,2), T.Amount) ELSE 0 END) AS CurrentDays
			, SUM(CASE WHEN DATEDIFF(DAY, T.Due_Date, @PARM_DATE) BETWEEN 1 AND 30 THEN CONVERT(DEC(10,2), T.Amount) ELSE 0 END) AS To30Days
			, SUM(CASE WHEN DATEDIFF(DAY, T.Due_Date, @PARM_DATE) BETWEEN 31 AND 60 THEN CONVERT(DEC(10,2), T.Amount) ELSE 0 END) AS To60Days
			, SUM(CASE WHEN DATEDIFF(DAY, T.Due_Date, @PARM_DATE) BETWEEN 61 AND 90 THEN CONVERT(DEC(10,2), T.Amount) ELSE 0 END) AS To90Days
			, SUM(CASE WHEN DATEDIFF(DAY, T.Due_Date, @PARM_DATE) > 90 THEN CONVERT(DEC(10,2), T.Amount) ELSE 0 END) AS Greater90Days
	FROM
	(
		SELECT DISTINCT	C.[Company No_]		AS Company_No
				, C.[Company Name]			AS Company_Name
				, CLE.[Customer No_]		AS Customer_No
				, C.Name					AS Customer_Name
				, WOH.service_type			AS Service_Type
				, CUS.Source				AS Source
				, CUS.[Payment Terms Code]	AS Net_Terms
				, REPLACE(REPLACE(CUS.CollectorId, 'TPA\', ''), '.', ' ' )	AS CollectorId
				, CUS.[Salesperson Code]	AS Sales_Person
				, COMP.Monthly_Billing		AS Monthly_Billing
				, CONVERT(DEC(10,2), CUS.[Credit Limit (LCY)])	AS Credit_Limit
				, CUS.credit_hold_reason	AS Credit_Hold_Reason
				, COMP.Portal_Billing		AS Portal_Billing
				, CASE WHEN CON.facility_po = 1 THEN 'Yes' ELSE 'No' END AS Facility_PO
				, CON.global_po_no			AS Global_PO
				, WOC.Customer_PO			AS Customer_PO
				, CUS.cost_center			AS Cost_Center
				, COMP.Portal				AS Portal
				, CLE.[Posting Date]		AS Invoice_Date
				, CLE.[Due Date]			AS Due_Date
				, COALESCE(LEAD(CLE.[Due Date]) OVER (PARTITION BY CLE.[Customer No_] ORDER BY CLE.[Due Date]), '29990101' /*CLE.[Due Date]*/) AS Next_Due_Date
				, CLE.Description			AS Description
				, CASE CLE.[Document Type]
					WHEN 1 THEN 'Payment'
					WHEN 2 THEN 'Invoice'
					WHEN 3 THEN 'Credit Memo'
					WHEN 6 THEN 'Refund' END AS Document_Type
				, CLE.[Document No_] AS Document_No
				, X.Amount
		FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
			INNER JOIN dbo.Examinetics$Contact C
					INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
					INNER JOIN dbo.Examinetics$Contact COMP ON COMP.No_ = C.[Company No_]
				ON C.No_ = CLE.[Customer No_]
			LEFT OUTER JOIN dbo.[Examinetics$Sales Invoice Header] SIH
					LEFT OUTER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = SIH.[Work Order No_]
											AND WOC.[Customer No_] = SIH.[Bill-to Customer No_]
					INNER JOIN dbo.[Examinetics$Work Order Header] WOH 
							LEFT OUTER JOIN dbo.Examinetics$Contract CON 
							--	INNER JOIN dbo.Examinetics$Contact P ON P.No_ = CON.customer_no
							ON CON.contract_no = WOH.contract_no
						ON WOH.No_ = SIH.[Work Order No_]
				 ON SIH.No_ = CLE.[Document No_]
			INNER JOIN
				(
					SELECT	A.[Customer No_]	AS Customer_No
							, A.[Cust_ Ledger Entry No_]	 AS CLEN
							--, A.[Document Type] AS Document_Type_No
							--, WOC.Customer_PO
							--, A.[Document No_]	AS Document_No
							--, A.[Posting Date]	AS Posting_Date
							, SUM(A.Amount) AS Amount
					FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] A
						--LEFT OUTER JOIN dbo.[Examinetics$Sales Invoice Header] SIH
						--		INNER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = SIH.[Work Order No_]
						--														AND WOC.[Customer No_] = SIH.[Bill-to Customer No_]
						--	 ON SIH.No_ = A.[Document No_]
						--LEFT OUTER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B ON B.[Cust_ Ledger Entry No_] = A.[Applied Cust_ Ledger Entry No_]
						--															AND B.[Entry Type] = 2
					--WHERE A.[Entry Type] = 2
					GROUP BY A.[Customer No_]
							, A.[Cust_ Ledger Entry No_]
			) X ON X.Customer_No = CLE.[Customer No_]
				AND X.CLEN = CLE.[Entry No_]
		WHERE CLE.[Open] = 1
			AND CLE.[Customer No_] <> '100000'
	) T
	GROUP BY T.Company_No
			, T.Company_Name
			, T.Customer_No
			, T.Customer_Name
			, T.Service_Type
			, T.Source
			, T.Net_Terms
			, T.CollectorId
			, T.Sales_Person
			, T.Monthly_Billing
			, T.Credit_Limit
			, T.Credit_Hold_Reason
			, T.Portal_Billing
			, T.Facility_PO
			, T.Global_PO
			, T.Customer_PO
			, T.Cost_Center
			, T.Portal
			, T.Invoice_Date
			, T.Due_Date
			, T.Next_Due_Date
			, T.Description
			, T.Document_Type
			--, T.Document_Type_No
			, T.Document_No
) T1
	LEFT OUTER JOIN dbo.[Examinetics$Collect Action] CA
		INNER JOIN
			(
				SELECT	CustomerID
						, MAX(ActionDate) AS MAX_ActionDate
						, MAX(FollowupOrPromiseDate) AS MAX_FollowupOrPromiseDate
				FROM dbo.[Examinetics$Collect Action]
				GROUP BY CustomerID
			) M ON M.CustomerID = CA.CustomerID
				AND M.MAX_ActionDate = CA.ActionDate
				AND M.MAX_FollowupOrPromiseDate = CA.FollowupOrPromiseDate
			ON CA.CustomerID = T1.Customer_No
				AND CA.ActionDate BETWEEN T1.Due_Date AND Next_Due_Date
				AND CA.Active = 1
WHERE (T1.CollectorId = @PARM_CollectorId OR @PARM_CollectorId = 'ALL')
	AND (((To90Days > 0 OR Greater90Days > 0) AND @PARM_Subscription = 1) OR @PARM_Subscription = 0)
	and Document_Type = 'Credit Memo'
ORDER BY T1.Company_Name


