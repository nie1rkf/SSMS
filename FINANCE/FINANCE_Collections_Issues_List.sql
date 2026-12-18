DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/1/2021'
SET @PARM_STOP	= '12/31/2022'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Company_No		VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Customer_No	VARCHAR(20)
	, Customer_Name	VARCHAR(50)
	, Entry_No		INT
	, Description	VARCHAR(50)
	, Document_Type	VARCHAR(25)
	, Document_No	VARCHAR(20)
	, Posting_Date	DATETIME
	, Amount		DEC(10,2)
	, COMMENTS		VARCHAR(50)
)

INSERT INTO #TBL_TEMP	
	SELECT	C.[Company No_]		AS Company_No
			, C.[Company Name]	AS Company_Name
			, C.No_				AS Customer_No
			, C.Name			AS Customer_Name
			, CLE.[Entry No_]	AS Entry_No
			, CLE.Description	AS Description
			, X.Document_Type
			, X.Document_No
			, X.Posting_Date
			, X.Amount
			, X.COMMENTS
	FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CLE.[Customer No_]
		INNER JOIN
			(
				SELECT	A.[Customer No_]	AS Customer_No
						, A.[Cust_ Ledger Entry No_]	 AS CLEN
						, CASE A.[Document Type]
							WHEN 1 THEN 'Payment'
							WHEN 2 THEN 'Invoice' END AS Document_Type
						, A.[Document No_]	AS Document_No
						, A.[Posting Date]	AS Posting_Date
						, A.Amount
						, 'Open' AS COMMENTS
				FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] A
					LEFT OUTER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B ON B.[Cust_ Ledger Entry No_] = A.[Cust_ Ledger Entry No_]
																				AND B.[Entry Type] = 2
				WHERE A.[Entry Type] = 1
					AND A.[Document Type] = 2
					AND B.[Cust_ Ledger Entry No_] IS NULL
	
				UNION ALL
				SELECT	B.[Customer No_]	AS Customer_No
						, B.[Cust_ Ledger Entry No_] AS CLEN
						, CASE B.[Document Type]
							WHEN 1 THEN 'Payment'
							WHEN 2 THEN 'Invoice' END AS Document_Type
						, B.[Document No_]	AS Document_No
						, B.[Posting Date]	AS Posting_Date
						, B.Amount
						, CASE WHEN A.CLEN IS NULL THEN 'Open'
							WHEN ABS(B.Amount) <> ABS(A.Amount) THEN 'PaymentVsDebit' END AS COMMENTS
				FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B
					LEFT OUTER JOIN 
						(
							SELECT [Cust_ Ledger Entry No_] AS CLEN
									, SUM(Amount) AS Amount
							FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] 
							WHERE [Entry Type] IN (2, 7)
								AND Unapplied = 0
							GROUP BY [Cust_ Ledger Entry No_]
						) A ON A.CLEN = B.[Cust_ Ledger Entry No_]
				WHERE B.[Entry Type] = 1
					AND B.[Document Type] = 1
					AND (A.CLEN IS NULL 
						OR ABS(B.Amount) <> ABS(A.Amount))
		) X ON X.Customer_No = CLE.[Customer No_]
			AND X.CLEN = CLE.[Entry No_]
	WHERE CLE.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
		AND CLE.[Open] = 1
		--and CLE.[Customer No_] = '250803'

SELECT DISTINCT T.*
FROM #TBL_TEMP T
	INNER JOIN #TBL_TEMP T1 ON T1.Customer_No = T.Customer_No
							AND T1.Document_Type = 'Payment'
ORDER BY T.Company_Name
		, T.Customer_Name
		, T.Posting_Date


