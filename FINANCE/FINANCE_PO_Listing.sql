
DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_INVOICED INT

SET @PARM_CLIENTID = '104038'
SET @PARM_INVOICED = 0  -- 1 = Invoiced
						-- 0 = Not Invoiced


SELECT	Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, WO_No
		, Service_Date
		, Invoice_No
		, PO
		, COST_CENTER
		, WOL_Amount
		, Debit_Posting_Date
		, CONVERT(DEC(10,2), Debit_GL_Amount) AS Debit_GL_Amount
		, CASE WHEN DATEDIFF(d, Debit_Posting_Date, GETDATE()) <= 30				THEN CONVERT(DEC(10,2), Debit_GL_Amount) ELSE 0 END AS Current_Due
		, CASE WHEN DATEDIFF(d, Debit_Posting_Date, GETDATE()) BETWEEN 31 AND 60	THEN CONVERT(DEC(10,2), Debit_GL_Amount) ELSE 0 END AS Due_31_60
		, CASE WHEN DATEDIFF(d, Debit_Posting_Date, GETDATE()) BETWEEN 61 AND 90	THEN CONVERT(DEC(10,2), Debit_GL_Amount) ELSE 0 END AS Due_61_90
		, CASE WHEN DATEDIFF(d, Debit_Posting_Date, GETDATE()) > 90					THEN CONVERT(DEC(10,2), Debit_GL_Amount) ELSE 0 END AS Due_90
FROM
(
	SELECT	C.[Company No_]				AS Company_No
			, C.[Company Name]			AS Company_Name
			, C.No_						AS Customer_No
			, C.Name					AS Customer_Name
			, WOH.No_					AS WO_No
			, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS Service_Date
			, WOL.Invoice_No
			, WOC.Customer_PO			AS PO
			, CUS.cost_center			AS COST_CENTER
			, WOL.WOL_Amount			AS WOL_Amount
			, GLD.Debit_Posting_Date	AS Debit_Posting_Date
			, GLD.Debit_GL_Amount		AS Debit_GL_Amount
			, GLC.Credit_Posting_Date	AS Credit_Posting_Date
			, GLC.Credit_GL_Amount		AS Credit_GL_Amount
			, S.WO_Status				AS WO_Status
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.[Examinetics$Customer] CUS ON CUS.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
																AND WOC.[Customer No_] = WOH.[Customer No_]
		LEFT OUTER JOIN 
			(
				SELECT	[Work Order No_] AS WO_No
						, [Invoice No_] AS Invoice_No
						, SUM(Amount) AS WOL_Amount
				FROM dbo.[Examinetics$Work Order Line] 
				WHERE [Invoice No_] <> ''
				GROUP BY [Work Order No_]
						, [Invoice No_]
			) WOL ON WOL.WO_No = WOH.No_
															
		-- Debit (Monies owed)
		LEFT OUTER JOIN 
			(
				SELECT	[Entry No_] AS GL_Entry_No
						, [Document No_] AS Invoice_No
						, [Source No_] AS Customer_No
						, [Posting Date] AS Debit_Posting_Date
						, SUM(Amount) AS Debit_GL_Amount
				FROM dbo.[Examinetics$G_L Entry]
				WHERE [G_L Account No_] = '1200'
					AND [Document Type] = 2 
				GROUP BY [Entry No_]
						, [Document No_]
						, [Posting Date]
						, [Source No_] 
			) GLD ON GLD.Invoice_No = WOL.Invoice_No

			LEFT OUTER JOIN
				(
					SELECT	CLE.[Entry No_] AS GL_Entry_No
							, CLE.[Closed by Entry No_] AS CLE_Entry_No
							, GL.[Document No_] AS Invoice_No
							, GL.[Source No_] AS Customer_No
							, GL.[Posting Date] AS Credit_Posting_Date
							, SUM(GL.Amount) AS Credit_GL_Amount
					FROM [dbo].[Examinetics$Cust_ Ledger Entry] CLE
						INNER JOIN dbo.[Examinetics$G_L Entry] GL ON GL.[Source No_] = CLE.[Customer No_]
																AND GL.[Entry No_] = CLE.[Closed by Entry No_]
					GROUP BY CLE.[Entry No_]
							, CLE.[Closed by Entry No_]
							, GL.[Document No_]
							, GL.[Posting Date]
							, GL.[Source No_] 
				) GLC ON GLC.Customer_No = GLD.Customer_No
					AND GLC.GL_Entry_No = GLD.GL_Entry_No

	WHERE C.[Company No_] = @PARM_CLIENTID
		--AND (WOL.[Invoice No_] IS NOT NULL AND 1 IN (@PARM_INVOICED)
		--	OR WOL.[Invoice No_] IS NULL AND 0 IN (@PARM_INVOICED))
) T
WHERE WO_Status IN ('SERVICED', 'CLOSED')
	AND WOL_Amount > 0
	AND Credit_Posting_Date IS NULL


