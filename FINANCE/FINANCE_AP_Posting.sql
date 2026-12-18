DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET	@PARM_START	= '10/29/2016'
SET @PARM_STOP	= '10/29/2016'


-- FINANCE_AP_Posting (Purchase Orders\Invoices)
SELECT	PIH.No_							AS [No]
		, PIH.[Order No_]				AS Order_No
		, PIH.[Pre-Assigned No_]		AS Invoice_No
		, PIH.[Posting Date]			AS Posting_Date
		, PIH.[Vendor Invoice No_]		AS Vendor_Invoice_No
		, PIH.[Buy-from Vendor No_]		AS Vendor_No
		, PIH.[Buy-from Vendor Name]	AS Vendor_Name
		, PIL.Type						AS [Type]
		, CASE PIL.Type
			WHEN 0 THEN ''
			WHEN 1 THEN 'G/L Account'
			WHEN 2 THEN 'Item'
			WHEN 3 THEN ''
			WHEN 4 THEN 'Fixed Asset'
			WHEN 5 THEN 'Charge (Item)' END AS P_Type
		, PIL.No_						AS GL_No
		, PIL.Description				AS Description
		, CONVERT(INT, PIL.Quantity)					AS Quantity
		, CONVERT(DEC(10,2), PIL.[Unit Cost])				AS Unit_Cost
		, CONVERT(DEC(10,2), PIL.[Line Amount])				AS Amount
		, CONVERT(DEC(10,2), PIL.[Amount Including VAT])	AS Amount_Incl_Tax
FROM dbo.[Examinetics$Purch_ Inv_ Header] PIH
	INNER JOIN dbo.[Examinetics$Purch_ Inv_ Line] PIL ON PIL.[Document No_] = PIH.No_
WHERE PIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
and pih.No_ = '217257'
ORDER BY PIH.[Posting Date]
		, PIL.No_

-- AP_Posting_subrpt
SELECT	GL.[G_L Account No_]			AS [G/L_No]
		, GLA.Name						AS Account_Name
		, GL.[Global Dimension 1 Code]	AS Div_Code
		, GL.[Global Dimension 2 Code]	AS Dep_Code
		, CASE WHEN GL.Amount >= 0	THEN CONVERT(DEC(10,2), GL.Amount) END AS Debit_Amt
		, CASE WHEN GL.Amount < 0	THEN CONVERT(DEC(10,2), ABS(GL.Amount)) END AS Credit_Amt
FROM dbo.[Examinetics$G_L Entry] GL
	INNER JOIN dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GL.[G_L Account No_]
WHERE [Document No_] = '217253'
	--AND [Source No_] = '200184'
ORDER BY GL.[G_L Account No_]

/*
-- FINANCE_AP_Posting (Pruchase Credit Memos)
SELECT	PCH.No_							AS [No]
		, PCH.[Pre-Assigned No_]		AS Cr_No
		, PCH.[Posting Date]			AS Posting_Date
		, PCH.[Vendor Cr_ Memo No_]		AS Vendor_Cr_No
		, PCH.[Buy-From Vendor No_]		AS Vendor_No
		, PCH.[Buy-from Vendor Name]	AS Vendor_Name
		, PCL.Type						AS [Type]
		, CASE PCL.Type
			WHEN 0 THEN ''
			WHEN 1 THEN 'G/L Account'
			WHEN 2 THEN 'Item'
			WHEN 3 THEN ''
			WHEN 4 THEN 'Fixed Asset'
			WHEN 5 THEN 'Charge (Item)' END AS P_Type
		, PCL.No_						AS GL_No
		, PCL.Description				AS Description
		, CONVERT(INT, PCL.Quantity)						AS Quantity
		, CONVERT(DEC(10,2), PCL.[Unit Cost])				AS Unit_Cost
		, CONVERT(DEC(10,2), PCL.[Line Amount])				AS Amount
		, CONVERT(DEC(10,2), PCL.[Amount Including VAT])	AS Amount_Incl_Tax
FROM dbo.[Examinetics$Purch_ Cr_ Memo Hdr_] PCH
	INNER JOIN dbo.[Examinetics$Purch_ Cr_ Memo Line] PCL ON PCL.[Document No_] = PCH.No_
WHERE PCH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
ORDER BY PCH.[Posting Date]
		, PCL.No_
*/
/*
-- Distribution Breakdown Register-Details
SELECT	GL.[G_L Account No_]			AS [G/L_No]
		, GLA.Name						AS Account_Name
		, GL.[Document Type]			AS Document_Type
		, CASE GL.[Document Type]
			WHEN 2	THEN 'Invoice'
			WHEN 3	THEN 'Credit Memo'	END AS GL_Document_Type
		, GL.[Document No_]				AS Document_No
		, GL.[Source No_]				AS Vendor_No
		, GL.[Posting Date]				AS Posting_Date
		, CASE WHEN GL.Amount >= 0	THEN CONVERT(DEC(10,2), GL.Amount) END AS Debit_Amt
		, CASE WHEN GL.Amount < 0	THEN CONVERT(DEC(10,2), ABS(GL.Amount)) END AS Credit_Amt
FROM dbo.[Examinetics$G_L Entry] GL
	INNER JOIN dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GL.[G_L Account No_]
WHERE GL.[Posting Date]	BETWEEN @PARM_START AND @PARM_STOP
ORDER BY GL.[G_L Account No_]
		, GL.[Document No_]
		, GL.[Posting Date] DESC
*/	

-- GL Accounts - Summary
SELECT	GL.[G_L Account No_]			AS [G/L_No]
		, GLA.Name						AS Account_Name
		, GL.[Global Dimension 1 Code]	AS Div_Code
		, GL.[Global Dimension 2 Code]	AS Dep_Code
		, SUM(CASE WHEN GL.Amount >= 0	THEN CONVERT(DEC(10,2), GL.Amount) ELSE 0 END) AS Debit_Amt
		, SUM(CASE WHEN GL.Amount < 0	THEN CONVERT(DEC(10,2), ABS(GL.Amount)) ELSE 0 END) AS Credit_Amt
FROM dbo.[Examinetics$G_L Entry] GL
	INNER JOIN dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GL.[G_L Account No_]
WHERE GL.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
GROUP BY GL.[G_L Account No_]			
		, GLA.Name						
		, GL.[Global Dimension 1 Code]	
		, GL.[Global Dimension 2 Code]
ORDER BY GL.[G_L Account No_]
		, GL.[Global Dimension 1 Code]
		, GL.[Global Dimension 2 Code]