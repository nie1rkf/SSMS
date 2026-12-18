DECLARE @PARM_DATE	DATETIME
SET @PARM_DATE = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

SELECT	DISTINCT C.[Company No_] AS Company_No
		, C.[Company Name]	AS Company_Name
		, CLE.[Customer No_] AS Customer_No
		, C.Name			AS Customer_Name
		, CUS.[Payment Terms Code] AS Net_Terms
		, REPLACE(REPLACE(CUS.CollectorId, 'TPA\', ''), '.', ' ' )	AS CollectorId
		, CUS.[Salesperson Code]	AS Sales_Person
		, CUS.credit_hold_reason AS Credit_Hold_Reason
		, SUM(CONVERT(DEC(10,2), X.Amount)) AS Amount
		, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) <= 0 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS CurrentDays
		, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 1 AND 30 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To30Days
		, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 31 AND 60 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To60Days
		, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 61 AND 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To90Days
		, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) > 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS Greater90Days
FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
	INNER JOIN dbo.Examinetics$Contact C
			INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
		ON C.No_ = CLE.[Customer No_]
	INNER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] X ON X.[Customer No_] = CLE.[Customer No_]
														AND X.[Cust_ Ledger Entry No_] = CLE.[Entry No_]
WHERE CUS.[Credit Limit (LCY)] > 0
GROUP BY C.[Company No_]
		, C.[Company Name]
		, CLE.[Customer No_]
		, C.Name
		, CUS.[Payment Terms Code]
		, REPLACE(REPLACE(CUS.CollectorId, 'TPA\', ''), '.', ' ' )
		, CUS.[Salesperson Code]
		, CUS.credit_hold_reason
	ORDER BY C.[Company Name]
			, C.Name