DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/1/2020'
SET @PARM_STOP	= '12/31/2020'

SELECT	A.[Entry No_]		AS INV_Entry_No
		, COM.[Company No_]	AS Company_No
		, COM.[Company Name] AS Company_Name
		, A.[Customer No_]	AS INV_Customer_No
		, CUS.Name			AS Customer_Name
		, REPLACE(CUS.CollectorId, 'TPA\', '')	AS CollectorId
		--, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(A.[Posting Date]) AS INV_Posting_Yr
		, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(A.[Posting Date]) AS INV_Posting_Period
		, A.[Posting Date]	AS INV_Posting_Date
		, A.[Document No_]	AS INV_Document_No
		, A.Description		AS INV_Description
		, CONVERT(DEC(10,2), A.[Sales (LCY)])	AS INV_Amt
		--, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(B.PAY_Posting_Date) AS PAY_Posting_Yr
		--, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(B.PAY_Posting_Date) AS PAY_Posting_Period
		--, NULLIF(A.[Closed at Date], '17530101') AS Closed_At_Date
		--, B.PAY_Posting_Date
		--, CONVERT(DEC(10,2), COALESCE(B.PAY_Amount, 0))	AS PAY_Amount
		, SIL.[Work Order No_] AS WO_No
		, SIL.[Charge Code]
		, SIL.Description
		, CONVERT(DEC(10,2), CASE WHEN NULLIF(A.[Closed at Date], '17530101') IS NULL AND DATEDIFF(DAY, A.[Posting Date], GETDATE()) BETWEEN 31 AND 60	THEN A.[Sales (LCY)] -  COALESCE(B.PAY_Amount, 0) ELSE 0 END) AS [30+]
		, CONVERT(DEC(10,2), CASE WHEN NULLIF(A.[Closed at Date], '17530101') IS NULL AND DATEDIFF(DAY, A.[Posting Date], GETDATE()) BETWEEN 61 AND 90	THEN A.[Sales (LCY)] -  COALESCE(B.PAY_Amount, 0) ELSE 0 END) AS [60+]
		, CONVERT(DEC(10,2), CASE WHEN NULLIF(A.[Closed at Date], '17530101') IS NULL AND DATEDIFF(DAY, A.[Posting Date], GETDATE()) BETWEEN 91 AND 120	THEN A.[Sales (LCY)] -  COALESCE(B.PAY_Amount, 0) ELSE 0 END) AS [90+]
		, CONVERT(DEC(10,2), CASE WHEN NULLIF(A.[Closed at Date], '17530101') IS NULL AND DATEDIFF(DAY, A.[Posting Date], GETDATE()) > 120				THEN A.[Sales (LCY)] -  COALESCE(B.PAY_Amount, 0) ELSE 0 END) AS [120+]
FROM dbo.[Examinetics$Cust_ Ledger Entry] A
	INNER JOIN dbo.Examinetics$Customer CUS 
			INNER JOIN dbo.Examinetics$Contact COM ON COM.No_ = CUS.company_no
		ON CUS.No_ = A.[Customer No_]
	LEFT OUTER JOIN 
		(
			SELECT [Cust_ Ledger Entry No_] AS Cust_Ledger_Entry_No
					, MAX(NULLIF([Posting Date], '17530101')) AS PAY_Posting_Date
					, SUM([Credit Amount]) AS PAY_Amount
			FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry]
			WHERE [Entry Type] = 2
			GROUP BY [Cust_ Ledger Entry No_]
		) B ON B.Cust_Ledger_Entry_No = A.[Entry No_]
	INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = A.[Document No_]
													AND SIL.[Charge Code] = 'CANCEL'
WHERE A.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
	AND A.[Document Type] = 2
	AND A.[Sales (LCY)] > 0
	AND B.PAY_Posting_Date IS NULL
ORDER BY A.[Posting Date]
		, COM.Name
		, CUS.Name
