IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Customer_No			VARCHAR(20)
	, Customer_Name		VARCHAR(30)
	, CTAS_Loc			VARCHAR(20)
	, Entry_No			INT
	, Trx_Date			DATETIME
	, Description		VARCHAR(50)
	, Document_Type		VARCHAR(20)
	, Document_No		VARCHAR(20)
	, Balance_Due		DEC(10,2)
	, Aging_Days		INT
	, Aging_Sort		INT
	, Aging_Category	VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	Customer_No
			, Customer_Name
			, CTAS_Loc
			, Entry_No
			, Trx_Date
			, Description
			, Document_Type
			, Document_No
			, Balance_Due
			, Aging_Days
			, CASE WHEN Aging_Days BETWEEN 0 AND 30 THEN '1'
				WHEN Aging_Days BETWEEN 31 AND 60 THEN '2'
				WHEN Aging_Days BETWEEN 61 AND 90 THEN '3'
				WHEN Aging_Days > 90 THEN '4' END AS Aging_Sort
			, CASE WHEN Aging_Days BETWEEN 0 AND 30 THEN 'Current'
				WHEN Aging_Days BETWEEN 31 AND 60 THEN '31 -_60 Days'
				WHEN Aging_Days BETWEEN 61 AND 90 THEN '61 - 90 Days'
				WHEN Aging_Days > 90 THEN 'Over 90 Days' END AS Aging_Category
	FROM
	(
		SELECT	DISTINCT CLE.[Customer No_]		AS Customer_No
				, C.Name				AS Customer_Name
				, C.CTAS_Loc			AS CTAS_Loc
				, CLE.[Entry No_]		AS Entry_No
				, CLE.[Posting Date]	AS Trx_Date
				, CLE.Description		AS Description
				, CASE CLE.[Document Type]
					WHEN 1 THEN 'Payment'
					WHEN 2 THEN 'Invoice'
					WHEN 3 THEN 'Credit Memo' END AS Document_Type
				, CLE.[Document No_]	AS Document_No
				, CONVERT(DEC(10,2), CLE.[Sales (LCY)])	AS Balance_Due
				--, CONVERT(DEC(10,2), DCLE.Amount)	AS Amount
				, DATEDIFF(DAY, CLE.[Posting Date], GETDATE()) AS Aging_Days
		FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
			INNER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] DCLE ON DCLE.[Customer No_] = CLE.[Customer No_]
																		AND DCLE.[Cust_ Ledger Entry No_] = CLE.[Entry No_]
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CLE.[Customer No_]	
		WHERE C.Source = 'CINTAS'
			AND CLE.[Open] = 1
			AND CLE.[Document Type] = 2

		UNION ALL
		SELECT CLE.[Customer No_]		AS Customer_No
				, C.Name				AS Customer_Name
				, C.CTAS_Loc			AS CTAS_Loc
				, CLE.[Entry No_]		AS Entry_No
				, CLE.[Posting Date]	AS Trx_Date
				, CLE.Description		AS Description
				, CASE CLE.[Document Type]
					WHEN 1 THEN 'Payment'
					WHEN 2 THEN 'Invoice'
					WHEN 3 THEN 'Credit Memo' END AS Document_Type
				, CLE.[Document No_]	AS Document_No
				, CONVERT(DEC(10,2), SUM(B.Amount)) AS Amount
				, DATEDIFF(DAY, CLE.[Posting Date], GETDATE()) AS Aging_Days
		FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
			INNER JOIN dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B ON B.[Customer No_] = CLE.[Customer No_]
																	AND B.[Cust_ Ledger Entry No_] = CLE.[Entry No_]
																	--AND B.[Entry Type] = 2
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = CLE.[Customer No_]
												AND C.Source = 'CINTAS'
		WHERE CLE.[Document Type] IN (1, 3)
			AND CLE.[Open] = 1
		GROUP BY CLE.[Customer No_]
				, C.Name	
				, C.CTAS_Loc
				, CLE.[Entry No_]
				, CLE.[Posting Date]
				, CLE.Description
				, CLE.[Document Type]
				, CLE.[Document No_]
	) X
	ORDER BY Trx_Date, Customer_Name

SELECT	T.Customer_No			
		, T.Customer_Name
		, T.Entry_No
		, T.CTAS_Loc			
		, T.Trx_Date			
		, T.Description		
		, T.Document_Type		
		, T.Document_No		
		, T.Balance_Due
		, X.Document_No AS PMT_Document_No
		, X.Amount	AS PMT_Amount
		, T.Aging_Days		
		, T.Aging_Sort		
		, T.Aging_Category
FROM #TBL_TEMP T
	LEFT OUTER JOIN
		(
			SELECT	T1.Customer_No			
					, T1.Entry_No
					, DCLE.Document_No
					, DCLE.Amount
			FROM #TBL_TEMP T1
				INNER JOIN 
					(
						SELECT	[Customer No_] AS Customer_No
								, [Cust_ Ledger Entry No_] AS Entry_No
								, [Document No_] AS Document_No
								, SUM(Amount) AS Amount
						FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry]
						WHERE [Document Type] = 1
						GROUP BY [Customer No_]
								, [Cust_ Ledger Entry No_]
								, [Document No_]
					) DCLE ON DCLE.Customer_No = T1.Customer_No COLLATE SQL_Latin1_General_CP1_CI_AS
						AND DCLE.Entry_No = T1.Entry_No
			WHERE T1.Balance_Due > 0
				AND T1.Balance_Due <> DCLE.Amount
		) X ON X.Customer_No = T.Customer_No
			AND X.Entry_No = T.Entry_No
ORDER BY T.Trx_Date
		, T.Customer_Name			
