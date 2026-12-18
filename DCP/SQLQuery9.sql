--select distinct AccountingPeriodYearStartDate, AccountingPeriodYearStopDate from MIS_Reports.dbo.Tableau_DimDate where AccountingPeriodYear = 2018

DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '2022-01-02 00:00:00.000'
SET @PARM_STOP	= '2022-12-31 00:00:00.000'

SELECT	COALESCE(X.Period, B.Period) AS Period
		, COALESCE(X.Div_Code, B.Div_Code) AS Div_Code
		, COALESCE(X.Division, B.Division) AS Division
		, COALESCE(X.Depart_Code, B.Depart_Code) AS Depart_Code
		, COALESCE(X.Department, B.Department) AS Department
		, COALESCE(X.Account_No, B.Account_No) AS Account_No
		, COALESCE(X.Account_Name, B.Account_Name) AS Account_Name
		, COALESCE(B.Budget, 0) AS Budget
		, COALESCE(X.Debit_Activities, 0) AS Debit_Activities
		, COALESCE(X.Credit_Activities, 0) AS Credit_Activities
FROM
(
	SELECT	D.AccountingPeriodYear AS Yr
			, D.AccountingPeriodNumber	AS Period
			, DV1.Code					AS Div_Code
			, DV1.Name					AS Division
			, DV2.Code					AS Depart_Code
			, DV2.Name					AS Department
			, GLE.[G_L Account No_]		AS Account_No
			, GLA.Name					AS Account_Name
			, SUM(CONVERT(DEC(10,2), GLE.[Debit Amount]))		AS Debit_Activities
			, SUM(CONVERT(DEC(10,2), GLE.[Credit Amount]))		AS Credit_Activities
	FROM [EXM_NAVISION].dbo.[Examinetics$G_L Entry] GLE 
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = GLE.[Posting Date]
		INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code]
		INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code]
		INNER JOIN [EXM_NAVISION].dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GLE.[G_L Account No_]
	WHERE DV1.Code = '20'
		AND DV2.Code = '240'
		AND D.AccountingPeriodNumber IN (1)
	GROUP BY D.AccountingPeriodYear
			, D.AccountingPeriodNumber	
			 , DV1.Code					
			 , DV1.Name					
			 , DV2.Code					
			 , DV2.Name					
			 , GLE.[G_L Account No_]		
			 , GLA.Name					
) X
	FULL OUTER JOIN
		(
			SELECT	D.AccountingPeriodYear AS Yr
					, D.AccountingPeriodNumber	AS Period
					, DV1.Code AS Div_Code
					, DV1.Name AS Division
					, DV2.Code AS Depart_Code
					, DV2.Name AS Department
					, GLE.[G_L Account No_] AS Account_No
					, GLA.Name AS Account_Name
					, SUM(CONVERT(DEC(10,2), GLE.[Amount])) AS Budget
			FROM [EXM_NAVISION].[dbo].[Examinetics$G_L Budget Entry] GLE
				INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = GLE.[Date]
				INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code]
				INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code]
				INNER JOIN [EXM_NAVISION].dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GLE.[G_L Account No_]
			WHERE GLE.[Budget Name] = '2022'
				AND DV1.Code = '20'
				AND DV2.Code = '240'
			GROUP BY D.AccountingPeriodYear
					, D.AccountingPeriodNumber
					, DV1.Code 
					, DV1.Name
					, DV2.Code
					, DV2.Name
					, GLE.[G_L Account No_]
					, GLA.Name
		) B ON B.Yr = X.Yr
			AND B.Period = X.Period
			AND B.Div_Code = X.Div_Code
			AND B.Depart_Code = X.Depart_Code
			AND B.Account_No = X.Account_No
WHERE B.YR = 2022
		--AND B.Period = 1
		--AND X.Account_No IN ('5100', '5110', '5160', '6160')
		AND B.Account_No = '5100'
ORDER BY B.Period
		, B.Account_No


			SELECT	D.AccountingPeriodYear AS Yr
					, D.AccountingPeriodNumber	AS Period
					, DV1.Code AS Div_Code
					, DV1.Name AS Division
					, DV2.Code AS Depart_Code
					, DV2.Name AS Department
					, GLE.[G_L Account No_] AS Account_No
					, GLA.Name AS Account_Name
					, GLE.Date
					, SUM(CONVERT(DEC(10,2), GLE.[Amount])) AS Budget
			FROM [EXM_NAVISION].[dbo].[Examinetics$G_L Budget Entry] GLE
				INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = GLE.[Date]
				INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code]
				INNER JOIN [EXM_NAVISION].dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code]
				INNER JOIN [EXM_NAVISION].dbo.[Examinetics$G_L Account] GLA ON GLA.No_ = GLE.[G_L Account No_]
			WHERE GLE.[Budget Name] = '2022'
				AND DV1.Code = '20'
				AND DV2.Code = '240'
				--AND GLE.[G_L Account No_] = '5120'
			GROUP BY D.AccountingPeriodYear
					, D.AccountingPeriodNumber
					, DV1.Code 
					, DV1.Name
					, DV2.Code
					, DV2.Name
					, GLE.[G_L Account No_]
						, GLE.Date
				, GLA.Name
		ORDER BY GLA.Name 
				, D.AccountingPeriodNumber