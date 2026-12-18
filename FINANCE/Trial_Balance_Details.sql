--select distinct AccountingPeriodYearStartDate, AccountingPeriodYearStopDate from MIS_Reports.dbo.Tableau_DimDate where AccountingPeriodYear = 2018

DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '2022-01-02 00:00:00.000'
SET @PARM_STOP	= '2022-12-31 00:00:00.000'

SELECT	D.AccountingPeriodNumber	AS Period
		, GLE.[G_L Account No_]		AS Account_No
		, GLA.Name					AS Account_Name
		, DV1.Code					AS Division_No
		, DV1.Name					AS Division
		, DV2.Code					AS Department_No
		, DV2.Name					AS Department
		--, CASE GLE.[Document Type]
		--	WHEN 0 THEN ''
		--	WHEN 1 THEN 'Payment'
		--	WHEN 2 THEN 'Invoice'
		--	WHEN 3 THEN 'Credit Memo' END AS Document_Type
		--, GLE.[Document No_]		AS Document_No
		, GLE.[Source Code]			AS Source_Code
		--, CASE GLE.[Source Type]
		--	WHEN 0 THEN ''
		--	WHEN 1 THEN 'Customer'
		--	WHEN 2 THEN 'Vendor'
		--	WHEN 3 THEN 'Bank Account' END AS Source_Type
		, GLE.[Posting Date]
		--, GLE.[Source No_]			AS Source_No
		--, CASE WHEN GLE.[Bal_ Account Type] = 0 THEN V.Name ELSE COALESCE(CON.Name, BA.Name) END AS Source_Desc
		, GLE.Description			AS Description
		, CONVERT(DEC(10,2), GLE.[Debit Amount])		AS Debit_Activities
		, CONVERT(DEC(10,2), GLE.[Credit Amount])		AS Credit_Activities
		, GLE.*
FROM dbo.[Examinetics$G_L Entry] GLE 
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = GLE.[Posting Date]
	LEFT OUTER JOIN dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GLE.[G_L Account No_]
	LEFT OUTER JOIN dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code]
	LEFT OUTER JOIN dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code]
	LEFT OUTER JOIN dbo.Examinetics$Contact CON ON CON.No_ = GLE.[Source No_]
	LEFT OUTER JOIN dbo.[Examinetics$Bank Account] BA ON BA.No_ = GLE.[Source No_] 
	LEFT OUTER JOIN dbo.Examinetics$Vendor V ON V.No_ = GLE.[Source No_]
WHERE GLE.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
	AND DV1.Code = '20'
	--AND GLE.[G_L Account No_] IN ('6100')--, '5160')
	--AND DV2.Code = '220'
	AND GLA.Name = 'Bonus'
	--AND DV2.Code not in ('810', '820', '210', '240')
	--AND D.AccountingPeriodNumber IN (1)
	--and DV1.Name = 'it'
--AND Description = 'Accrued Payroll'
ORDER BY D.AccountingPeriodNumber
		, GLE.[G_L Account No_]
		, DV1.Name
		, DV2.Name 
		--, [Posting Date]


/****** Script for SelectTopNRows command from SSMS  ******/
SELECT	DV1.Code AS Div_Code
		, DV1.Name AS DIVISION
		, DV2.Code AS Depart_Code
		, DV2.Name AS DEPARTMENT
		, GLE.[Budget Name]
		, GLE.[G_L Account No_]
		, GLA.Name AS Department_Name
		, GLE.[Date]
		, GLE.[Amount]

  FROM [EXM_NAVISION].[dbo].[Examinetics$G_L Budget Entry] GLE
  	INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code]
	INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code]
	INNER JOIN [EXM_NAVISION].dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GLE.[G_L Account No_]
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = GLE.[Date]
  WHERE GLE.[Budget Name] = '2022'
	AND DV1.Code = '20'
	and GLA.Name = 'Bonus'
	--AND DV2.Code = '220'
	--AND DV2.Code not in ('810', '820', '210', '240')
	--AND GLE.[G_L Account No_] NOT IN ('4110', '4120', '4500', '5145', '5150', '5140', '5210', '5540', '5550', '5120', '5160')
	--AND D.AccountingPeriodNumber in (1) --, 2, 3, 4, 5)
	--and GLE.[G_L Account No_] in ('5100', '6100') 
	--AND GLA.Name NOT IN ('401 K', 'Benefits', 'Equipment rental', 'Data Processing', 'Other Revenue')
order by gLA.Name, Date
