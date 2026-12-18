
DECLARE @PARM_DATE	DATETIME
SET @PARM_DATE = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

SELECT	DISTINCT T.Company_No
		, T.Company_Name
		, T.Customer_No
		, T.Customer_Name
		, T.Customer_Address
		, T.Customer_CSZ
		, T.BillToName
		, T.BillToAddress
		, T.BillToCSZ
		, T.Net_Terms
		, T.Invoice_Date
		, T.Due_Date
		--, T.Next_Due_Date
		, T.WO_No
		, T.Invoice_No
		, T.WOL_Description
		, T.Completed_No
		, T.Unit_Price
		, T.SubTotal_Price
		, T.Tax
		, T.Total_Price
		, T.Amount
		, T.To90Days
		, T.Greater90Days
FROM
(
	SELECT	C.[Company No_]		AS Company_No
			, C.[Company Name]	AS Company_Name
			, CLE.[Customer No_] AS Customer_No
			, C.Name			AS Customer_Name
			, CON.Address		AS Customer_Address
			, CASE WHEN NULLIF(CON.City, '') IS NULL THEN '' ELSE CON.City + ', ' END + CON.County + ' ' + CON.[Post Code] AS Customer_CSZ
			, COALESCE(BT.Name, BTC.Name)	AS BillToName
			, COALESCE(BT.Address, BTC.Address) AS BillToAddress
			, NULLIF(COALESCE(BT.City, BTC.City) + ', ' + COALESCE(BT.County, BTC.County) + ' ' + COALESCE(BT.[Post Code], BTC.[Post Code]), ',  ') AS BillToCSZ

			, CUS.[Payment Terms Code] AS Net_Terms
			, CLE.[Posting Date] AS Invoice_Date
			, CLE.[Due Date]	AS Due_Date
			, COALESCE(LEAD(CLE.[Due Date]) OVER (PARTITION BY CLE.[Customer No_] ORDER BY CLE.[Due Date]), '12/31/2999') AS Next_Due_Date
			, X.WO_No
			, X.Document_No		AS Invoice_No
			, X.WOL_Description
			, X.Completed_No
			, X.Unit_Price
			, X.SubTotal_Price
			, X.Tax
			, X.Total_Price
			, SUM(CONVERT(DEC(10,2), X.Amount)) AS Amount
			, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) BETWEEN 61 AND 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS To90Days
			, SUM(CASE WHEN DATEDIFF(DAY, CLE.[Due Date], @PARM_DATE) > 90 THEN CONVERT(DEC(10,2), X.Amount) ELSE 0 END) AS Greater90Days
	FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
		INNER JOIN dbo.Examinetics$Contact C
				INNER JOIN dbo.Examinetics$Customer CUS
						LEFT OUTER JOIN dbo.Examinetics$Contact BT on BT.No_ = CUS.[Billing Contact No_]
					ON CUS.No_ = C.No_
				INNER JOIN dbo.Examinetics$Customer COMP
						LEFT OUTER JOIN dbo.Examinetics$Contact BTC on BTC.No_ = COMP.[Billing Contact No_]
					ON COMP.No_ = C.[Company No_]
			ON C.No_ = CLE.[Customer No_]
		INNER JOIN dbo.Examinetics$Contact CON ON CON.No_ = CLE.[Customer No_]
		INNER JOIN
			(
				SELECT	A.[Customer No_]	AS Customer_No
						, A.[Cust_ Ledger Entry No_]	 AS CLEN
						, SIH.[Work Order No_] AS WO_No
						, A.[Document No_]	AS Document_No
						, A.[Posting Date]	AS Posting_Date
						, SIL.Description	AS WOL_Description
						, CONVERT(INT, SIL.Quantity) AS Completed_No
						, CONVERT(DEC(10,2), SIL.[Unit Price])	AS Unit_Price
						, CONVERT(DEC(10,2), SIL.Amount)		AS SubTotal_Price
						, CONVERT(DEC(10,2), SIL.[Amount Including VAT] - SIL.Amount)	AS Tax
						, CONVERT(DEC(10,2), SIL.[Amount Including VAT])	AS Total_Price
						, A.Amount
				FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] A
					INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH
							INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
						 ON SIH.No_ = A.[Document No_]
					LEFT OUTER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B ON B.[Cust_ Ledger Entry No_] = A.[Cust_ Ledger Entry No_]
																				AND B.[Entry Type] = 2
		) X ON X.Customer_No = CLE.[Customer No_]
			AND X.CLEN = CLE.[Entry No_]
	WHERE CLE.[Open] = 1
		AND CLE.[Customer No_] <> '100000'
	GROUP BY C.[Company No_]
			, C.[Company Name]
			, CLE.[Customer No_]
			, C.Name
			, CON.Address
			, CASE WHEN NULLIF(CON.City, '') IS NULL THEN '' ELSE CON.City + ', ' END + CON.County + ' ' + CON.[Post Code]
			, COALESCE(BT.Name, BTC.Name)
			, COALESCE(BT.Address, BTC.Address)
			, NULLIF(COALESCE(BT.City, BTC.City) + ', ' + COALESCE(BT.County, BTC.County) + ' ' + COALESCE(BT.[Post Code], BTC.[Post Code]), ',  ')
			, CUS.[Payment Terms Code]
			, CLE.[Posting Date]
			, CLE.[Due Date]
			, X.WO_No
			, X.Document_No
			, X.WOL_Description
			, X.Completed_No
			, X.Unit_Price
			, X.SubTotal_Price
			, X.Tax
			, X.Total_Price
) T
--WHERE Invoice_No = '369566'
WHERE To90Days > 0 OR Greater90Days > 0
ORDER BY T.Company_Name, T.Customer_Name, T.Invoice_No
