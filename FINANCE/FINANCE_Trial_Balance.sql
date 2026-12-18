DECLARE @PARM_Yr		INT
DECLARE @PARM_GLA_No	VARCHAR(20)

SET @PARM_Yr		= 2026
SET @PARM_GLA_No	= '5140'


DECLARE	@PARM_START		DATETIME
DECLARE	@PARM_STOP		DATETIME

SET	@PARM_START		= (SELECT TOP 1 AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)
SET	@PARM_STOP		= (SELECT TOP 1 AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_Yr)

IF OBJECT_ID('tempdb..#TBL_GLA') IS NOT NULL
    DROP TABLE #TBL_GLA

CREATE TABLE #TBL_GLA
(
	GLA_No		VARCHAR(20)
	, GLA_Name	VARCHAR(50)
	, Service_Year	INT
	, Service_Period	INT
	, MTH		VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Service_Year	INT				
	, Service_Period	INT				
	, MTH		VARCHAR(20)	
	, GLA_No		VARCHAR(20)	
	, GLA_Name	VARCHAR(50)	
	, GD1_No		VARCHAR(20)	
	, GD1_Name	VARCHAR(50)	
	, GD2_No		VARCHAR(20)	
	, GD2_Name	VARCHAR(50)	
	, Vendor_Name	VARCHAR(50)
	, GLE_Amount	DEC(38,20)		
)

INSERT INTO #TBL_GLA
	SELECT	GLA.No_		AS GLA_No
			, GLA.Name	AS GLA_Name
			, D.Service_Year
			, D.Service_Period
			, D.MTH
	FROM [dbo].[Examinetics$G_L Account] GLA
		CROSS JOIN 
			(
				SELECT	DISTINCT AccountingPeriodYear AS Service_Year
						, AccountingPeriodNumber AS Service_Period
						,  DATENAME(MONTH, DATEADD(MONTH, AccountingPeriodNumber - 1, 0)) AS MTH
				FROM MIS_Reports.dbo.Tableau_DimDate
				WHERE AccountingPeriodYear = @PARM_Yr
			) D
	WHERE GLA.No_ IN (@PARM_GLA_No)

--SELECT * FROM #TBL_GLA

INSERT INTO #TBL_FINAL
	SELECT	GLA.Service_Year
			, GLA.Service_Period
			, GLA.MTH
			, GLA.GLA_No		AS GLA_No
			, GLA.GLA_Name		AS GLA_Name
			, DV1.Code			AS GD1_No
			, DV1.Name			AS GD1_Name
			--, CASE DV1.Code 
			--	WHEN 20 THEN 'IT' 
			--	WHEN 60 THEN 'Asset Mgmt' 
			--	ELSE DV1.Name END AS GD1_Name
			, DV2.Code			AS GD2_No
			, DV2.Name			AS GD2_Name
			--, CASE	WHEN DV2.Code IN (100, 200, 500, 600) THEN 'Admin'
			--	WHEN DV2.Code = 120 THEN 'HR'
			--	WHEN DV2.Code = 240 THEN 'DCP'
			--	WHEN DV2.Code = 250 THEN 'DMS'
			--	WHEN DV2.Code = 520 THEN 'ProSrvcs'
			--	--WHEN DV2.Code = 540 THEN 'Audio'
			--	--WHEN DV2.Code = 550 THEN 'MMP'
			--	WHEN DV2.Code = 630 THEN 'Equip & Supply'
			--	ELSE DV2.Name END AS GD2_Name
			, CASE WHEN GLE.Description LIKE '%PPE%' THEN 'Payroll Processing'
				WHEN GLE.Description LIKE 'Accrued Payroll%' THEN 'Accrued Payroll'
				ELSE COALESCE(V.Name, GLE.Description) END AS Vendor_Name
			, CONVERT(DEC(10,2), SUM(GLE.Amount))	AS GLE_Amount
	FROM #TBL_GLA GLA
		INNER JOIN dbo.[Examinetics$G_L Entry] GLE 
				INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = GLE.[Posting Date]
				INNER JOIN dbo.[Examinetics$Dimension Value] DV1 ON DV1.Code = GLE.[Global Dimension 1 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
				INNER JOIN dbo.[Examinetics$Dimension Value] DV2 ON DV2.Code = GLE.[Global Dimension 2 Code] COLLATE SQL_Latin1_General_CP1_CI_AS
									--AND DV2.Code IN (@PARM_GLA_Dept)
			ON GLE.[G_L Account No_] = GLA.GLA_No COLLATE SQL_Latin1_General_CP1_CI_AS
				--AND MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(GLE.[Posting Date]) = GLA.Service_Year
				--AND MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(GLE.[Posting Date]) = GLA.Service_Period
				AND D.AccountingPeriodYear = GLA.Service_Year
				AND D.AccountingPeriodNumber = GLA.Service_Period
				AND GLE.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
		LEFT OUTER JOIN dbo.Examinetics$Vendor V ON V.No_ = GLE.[Source No_]
	GROUP BY GLA.Service_Year
			, GLA.Service_Period
			, GLA.MTH
			, GLA.GLA_No
			, GLA.GLA_Name	
			, DV1.Code
			, DV1.Name
			, DV2.Code
			, DV2.Name
			, CASE WHEN GLE.Description LIKE '%PPE%' THEN 'Payroll Processing'
				WHEN GLE.Description LIKE 'Accrued Payroll%' THEN 'Accrued Payroll'
				ELSE COALESCE(V.Name, GLE.Description) END

SELECT	T1.Service_Year	
		, T1.Service_Period
		, T1.MTH			
		, T1.GLA_No		
		, T1.GLA_Name		
		, T1.GD1_No		
		, T1.GD1_Name		
		, T1.GD2_No		
		, T1.GD2_Name		
		, T1.Vendor_Name	
		, T1.GLE_Amount	
FROM #TBL_FINAL T1
	--INNER JOIN
	--	(
	--		SELECT	Service_Year
	--				, GLA_No
	--				--, SUM(COALESCE(GLE_Amount, 0)) AS GLE_Amount
	--				, GLE_Amount
	--		FROM #TBL_FINAL
	--		where GLA_No = '5100'
	--		GROUP BY Service_Year
	--				, GLA_No
	--		HAVING SUM(COALESCE(GLE_Amount, 0)) > 0
	--	) T2 ON T2.Service_Year = T1.Service_Year
	--		AND T2.GLA_No = T1.GLA_No
--WHERE  T1.GLE_Amount <> 0.00
ORDER BY T1.Service_Period
		, T1.GLA_Name
		, T1.GD1_Name
		, T1.GD2_Name