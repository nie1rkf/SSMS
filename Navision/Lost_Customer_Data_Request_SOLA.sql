DECLARE @PARM_DATE	DATETIME
SET @PARM_DATE = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

SELECT	DISTINCT T.Company_No
		, T.Company_Name
		, T.Customer_No
		, T.Customer_Name
		, T.WO_No
		, T.Sales_Person
		, T.Credit_Hold_Reason
		, T.Requested_By
		, T.Invoice_Date
		, T.Due_Date
		, T.Invoice_No
		, T.Amount
		--, T.CurrentDays
		--, T.To30Days
		--, T.To60Days
		--, T.To90Days
		--, T.Greater90Days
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
	SELECT	C.[Company No_]		AS Company_No
			, C.[Company Name]	AS Company_Name
			, CLE.[Customer No_] AS Customer_No
			, C.Name			AS Customer_Name
			, W.WO_No			AS WO_No
			, CUS.[Salesperson Code]	AS Sales_Person
			, CUS.credit_hold_reason AS Credit_Hold_Reason
			, REPLACE(W.Description, 'Requested By ', '') AS Requested_By
			, CLE.[Posting Date] AS Invoice_Date
			, CLE.[Due Date]	AS Due_Date
			, COALESCE(LEAD(CLE.[Due Date]) OVER (PARTITION BY CLE.[Customer No_] ORDER BY CLE.[Due Date]), '12/31/2999') AS Next_Due_Date
			, X.Document_No AS Invoice_No
			, SUM(CONVERT(DEC(10,2), X.Amount)) AS Amount
			--, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) <= 0 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS CurrentDays
			--, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 1 AND 30 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To30Days
			--, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 31 AND 60 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To60Days
			--, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 61 AND 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To90Days
			--, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) > 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS Greater90Days
	FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
		INNER JOIN dbo.Examinetics$Contact C
				INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
			ON C.No_ = CLE.[Customer No_]
		INNER JOIN
			(
				SELECT	WOL.[Work Order No_] AS WO_No
						, WOL.[Customer No_] AS Customer_No
						, N.Description
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'TEST'
																AND WOL.No_ = '5031'
																AND CHARINDEX('Dump', WOL.Description) > 0
					LEFT OUTER JOIN dbo.[Examinetics$Work Order Line] N ON N.[Work Order No_] = WOH.No_
																AND N.Type = 'CHARGE'
																AND N.No_ = 'NOTE'
																AND CHARINDEX('Request', N.Description) > 0


				WHERE YEAR(WOH.[Service Start Date]) = 2022
			) W ON W.Customer_No = CLE.[Customer No_]


		INNER JOIN
			(
				SELECT	A.[Customer No_]	AS Customer_No
						, A.[Cust_ Ledger Entry No_] AS CLEN
						, A.[Document No_]	AS Document_No
						, A.Amount
				FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] A
					LEFT OUTER JOIN dbo.[Examinetics$Sales Invoice Header] SIH  ON SIH.No_ = A.[Document No_]
					LEFT OUTER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B ON B.[Cust_ Ledger Entry No_] = A.[Cust_ Ledger Entry No_]
																				AND B.[Entry Type] = 2
		) X ON X.Customer_No = CLE.[Customer No_]
			AND X.CLEN = CLE.[Entry No_]
	WHERE CLE.[Open] = 1
	GROUP BY C.[Company No_]
			, C.[Company Name]
			, CLE.[Customer No_]
			, C.Name
			, W.WO_No
			, CUS.[Salesperson Code]
			, CUS.credit_hold_reason
			, W.Description
			, CLE.[Posting Date]
			, CLE.[Due Date]
			, X.Document_No
) T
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
			ON CA.CustomerID = T.Customer_No
				AND CA.ActionDate BETWEEN T.Due_Date AND Next_Due_Date
ORDER BY T.Company_Name