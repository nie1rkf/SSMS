DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_CRITERIA	INT

SET @PARM_START = '1/1/2025'
SET @PARM_STOP = '5/1/2025'
SET @PARM_CRITERIA = 4000 -- 0 = Megan; 1= = Phillip

SELECT	D.AccountingPeriodNumber	AS Period
		, GLE.[G_L Account No_]		AS Account_No
		, GLA.Name					AS Account_Name
		, DV1.Code					AS Division_No
		, DV1.Name					AS Division
		, DV2.Code					AS Department_No
		, DV2.Name					AS Department
		, CASE GLE.[Document Type]
			WHEN 0 THEN ''
			WHEN 1 THEN 'Payment'
			WHEN 2 THEN 'Invoice'
			WHEN 3 THEN 'Credit Memo' END AS Document_Type
		, GLE.[Document No_]		AS Document_No
		, GLE.[Source Code]			AS Source_Code
		, CASE GLE.[Source Type]
			WHEN 0 THEN ''
			WHEN 1 THEN 'Customer'
			WHEN 2 THEN 'Vendor'
			WHEN 3 THEN 'Bank Account' END AS Source_Type
		, GLE.[Source No_]			AS Source_No
		, CASE WHEN GLE.[Bal_ Account Type] = 0 THEN V.Name ELSE COALESCE(CON.Name, BA.Name) END AS Source_Desc
		, GLE.Description			AS Description
		, CONVERT(DEC(20,2), GLE.[Debit Amount])		AS Debit_Activities
		, CONVERT(DEC(20,2), GLE.[Credit Amount])		AS Credit_Activities
		, GLE.[Posting Date] AS Posting_Date
FROM dbo.[Examinetics$G_L Entry] GLE 
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = GLE.[Posting Date]
	LEFT OUTER JOIN dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GLE.[G_L Account No_]
	LEFT OUTER JOIN dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code]
	LEFT OUTER JOIN dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code]
	LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = GLE.[Source No_]
	LEFT OUTER JOIN dbo.[Examinetics$Bank Account] BA ON BA.No_ = GLE.[Source No_] 
	LEFT OUTER JOIN dbo.Examinetics$Vendor V ON V.No_ = GLE.[Source No_]
WHERE GLE.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
	AND	  ((GLE.[G_L Account No_] BETWEEN 1000 AND 1999 AND 1000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 2000 AND 2999 AND 2000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 3000 AND 3999 AND 3000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 4000 AND 4999 AND 4000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 5000 AND 5999 AND 5000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 6000 AND 6999 AND 6000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 7000 AND 7999 AND 7000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 8000 AND 8999 AND 8000 IN (@PARM_CRITERIA))
		OR (GLE.[G_L Account No_] BETWEEN 9000 AND 8999 AND 9000 IN (@PARM_CRITERIA)))

ORDER BY D.AccountingPeriodNumber
		, GLE.[G_L Account No_]
		, DV1.Name
		, DV2.Name