DECLARE @PARM_CollectorId	VARCHAR(50)
DECLARE @PARM_Subscription	INT
SET @PARM_CollectorId = 'ALL' --'RASHANDA MCMILLON'
SET @PARM_Subscription = 0

DECLARE @PARM_DATE	DATETIME
SET @PARM_DATE = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	SELECT	C.[Company No_]		AS Company_No
			, C.[Company Name]	AS Company_Name
			, CLE.[Customer No_] AS Customer_No
			, C.Name			AS Customer_Name
			, CLE.[Posting Date] AS Invoice_Date
			, CLE.[Due Date]	AS Due_Date
			, X.Invoice_No		AS Invoice_No
			, SUM(CONVERT(DEC(10,2), X.Amount)) AS Amount
			, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 61 AND 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To90Days
			, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) > 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS Greater90Days
	FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
		INNER JOIN dbo.Examinetics$Contact C
				INNER JOIN dbo.Examinetics$Customer CUS ON CUS.No_ = C.No_
				INNER JOIN dbo.Examinetics$Contact COMP ON COMP.No_ = C.[Company No_]
			ON C.No_ = CLE.[Customer No_]
		LEFT JOIN MIS_Reports.dbo.Tableau_DimContracts CTR 
				INNER JOIN dbo.Examinetics$Contract CON ON CON.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
			ON CTR.Customer_No = CLE.[Customer No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN
			(
				SELECT	A.[Customer No_]	AS Customer_No
						, A.[Cust_ Ledger Entry No_]	 AS CLEN
						, A.[Document No_]	AS Invoice_No
						, A.Amount
				FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] A
					INNER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B ON B.[Cust_ Ledger Entry No_] = A.[Cust_ Ledger Entry No_]
				WHERE A.[Document Type] = 2																AND B.[Entry Type] = 2
		) X ON X.Customer_No = CLE.[Customer No_]
			AND X.CLEN = CLE.[Entry No_]
	WHERE CLE.[Open] = 1
		AND CLE.[Customer No_] <> '100000'
	GROUP BY C.[Company No_]
			, C.[Company Name]
			, CLE.[Customer No_]
			, C.Name
			, CLE.[Posting Date]
			, CLE.[Due Date]
			, X.Invoice_No
	HAVING SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) > 61 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) > 0