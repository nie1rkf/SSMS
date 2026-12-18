DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID		= '102457'
SET @PARM_START			= '1/1/2014'
SET @PARM_STOP			= '12/31/2014'

SELECT	C1.[Company No_]			AS ParentCompNo
		, C1.[Company Name]			AS ParentCompName
		, CLE.[Customer No_]		AS BillToCustNo
		, C1.Name					AS BillToCustName
		, CASE WHEN C1.[Type] = 0 THEN 'Company'
			WHEN C1.[Type] = 2 THEN 'Facility' 
			ELSE 'Unknown' END		AS BillToType
		, C2.Name					AS SellToCustName
		, [Sell-to Customer No_]	AS SellToCustNo
		, CASE WHEN C2.[Type]=0 THEN 'Company'
			WHEN C2.[Type]=2 THEN 'Facility' 
			ELSE 'unknown' END		AS SellToType
		, CLE.[Document No_]		AS InvoiceNo
		, CLE.[Posting Date]		AS Posting_Date
		, CLE.[Due Date]			AS Due_Date
		, CLE.[Closed at Date]		AS Closed_At_Date
		, CLE.[Sales (LCY)]			AS Amount
		, DATEDIFF(d, CLE.[Posting Date], CLE.[Closed at Date]) AS DaysToCloseAfterPost
		, DATEDIFF(d, CLE.[Due Date], CLE.[Closed at Date])		AS DaysToCloseAfterDue
FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
	INNER JOIN dbo.Examinetics$Contact C1 ON C1.No_ = CLE.[Customer No_]
	INNER JOIN dbo.Examinetics$Contact C2 ON C2.No_ = CLE.[Sell-to Customer No_]
WHERE CLE.[Document Type] = 2
	AND CLE.[Posting Date] between @PARM_START and @PARM_STOP
	AND CLE.[Closed at Date] > CLE.[Posting Date]
	AND (C1.[Company No_] = @PARM_CLIENTID  OR @PARM_CLIENTID = 'ALL')
ORDER BY C1.[Company Name]
		, C1.Name
		, C2.Name
		, CLE.[Posting Date]
		, CLE.[Document No_]