SELECT	DISTINCT COM.No_		AS Company_No
		, COM.Name				AS Company_Name
		, CASE WHEN C1.Monthly_Billing = 1 THEN 'Yes' ELSE 'No' END	AS Monthly_Billing
		, CI.BillToCustomerNo	AS Customer_No
		, CUS.Name				AS Customer_Name
		, C.Name				AS BillToName
		, C.[Phone No_]			AS BillToPhone
		, C.[E-Mail]			AS BillToEmail
		, COALESCE(NULLIF(CI.CollectorId, ''), 'NOT ASSIGNED') AS CollectorId
		, CI.PaymentTermsCode
		, CONVERT(DEC(10,2), CI.Aging31to60)	AS [31+]
		, CONVERT(DEC(10,2), CI.Aging61to90)	AS [61+]
		, CONVERT(DEC(10,2), CI.Aging91to120)	AS [91+]
		, CONVERT(DEC(10,2), CI.Aging121plus)	AS [121+]
		, CI.LastAgingCalcDate
		, CI.LastPaymentDate
		, A.ActionDate
		, A.ActionType
		, NULLIF(A.FollowupOrPromiseDate, '17530101') AS FollowupOrPromiseDate
		, STUFF((	SELECT ', ' + NoteLine1
					FROM dbo.[Examinetics$Collect Action]
					WHERE CustomerID = A.CustomerID 
						AND ActionDate = A.ActionDate
					FOR XML PATH('')),1,1,'') AS NoteLine
		--, A.NoteHeader1 + A.NoteHeader2 AS NoteHeader
FROM dbo.[Examinetics$Collect Issues] CI
	INNER JOIN dbo.Examinetics$Customer CUS 
			LEFT OUTER JOIN dbo.Examinetics$Contact C ON C.No_ = CUS.[Billing Contact No_]
			LEFT OUTER  JOIN dbo.Examinetics$Customer COM ON COM.No_ = CUS.company_no
			LEFT OUTER JOIN dbo.Examinetics$Contact C1 ON C1.No_ = COM.No_
		ON CUS.No_ = CI.BillToCustomerNo
	LEFT OUTER JOIN dbo.[Examinetics$Collect Action] A
		INNER JOIN
			(
				SELECT	CustomerID
						, MAX(ActionDate) AS MAX_ActionDate
						--, MAX(COALESCE(NULLIF(FollowupOrPromiseDate, '17530101'), '19000101')) AS MAX_FollowupOrPromiseDate
				FROM dbo.[Examinetics$Collect Action]
				GROUP BY CustomerID
			) B ON B.CustomerID = A.CustomerID
				AND B.MAX_ActionDate = A.ActionDate
		--		AND B.MAX_FollowupOrPromiseDate = A.FollowupOrPromiseDate
			ON A.CustomerID = CI.BillToCustomerNo
				--AND A.ActionDate >= CI.LastPaymentDate
WHERE ABS(CI.Aging31plus) > 0
	AND CI.IsPaymentOverdue = 1
 AND CI.BillToCustomerNo = '280903'
ORDER BY COALESCE(NULLIF(CI.CollectorId, ''), 'NOT ASSIGNED')
	, CONVERT(DEC(10,2), CI.Aging121plus) DESC