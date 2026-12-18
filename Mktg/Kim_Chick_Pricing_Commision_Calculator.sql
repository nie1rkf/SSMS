DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_YEAR		INT

SET @PARM_CLIENTID = '110630'
SET @PARM_YEAR = 2019

DECLARE @PARM_START_LY	DATETIME
DECLARE @PARM_STOP_LY	DATETIME
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_MCPI		DEC(10,3)
DECLARE @PARM_COMMISSION	DEC(10,2)

SET @PARM_START_LY = (SELECT TOP 1 FullDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_YEAR ORDER BY FullDate)
SET @PARM_STOP_LY = (SELECT TOP 1 FullDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_YEAR ORDER BY FullDate DESC)
SET @PARM_START = (SELECT TOP 1 FullDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = (SELECT DISTINCT AccountingPeriodYear FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = YEAR(GETDATE())) ORDER BY FullDate)
SET @PARM_STOP = (SELECT TOP 1 FullDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = (SELECT DISTINCT AccountingPeriodYear FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = YEAR(GETDATE())) ORDER BY FullDate DESC)
SET @PARM_MCPI = .045
SET @PARM_COMMISSION = .25

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP_LY'))
DROP TABLE #TBL_TEMP_LY;

CREATE TABLE #TBL_TEMP_LY
(
	Company_No		VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Contract_No	VARCHAR(20)
	, Yr			INT
	, WOL_No		VARCHAR(20)
	, OHS_Days		DEC(10,1)
	, Pricing		INT
	, Revenue		INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP_TY'))
DROP TABLE #TBL_TEMP_TY;

CREATE TABLE #TBL_TEMP_TY
(
	Company_No		VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, Contract_No	VARCHAR(20)
	, Yr			INT
	, WOL_No		VARCHAR(20)
	, OHS_Days		DEC(10,1)
	, Pricing		INT
	, Revenue		INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Company_No		VARCHAR(20)
	, Company_Name	VARCHAR(50)
	, WOL_No		VARCHAR(20)
	, LY_OHS_Days	DEC(10,1)
	, LY_Pricing	INT
	, LY_Revenue	INT
	, TY_OHS_Days	DEC(10,1)
	, TY_Pricing	INT
	, TY_Revenue	INT
)

INSERT INTO #TBL_TEMP_LY
	SELECT	X.Company_No
			, X.Company_Name
			, X.Contract_No
			, X.Yr
			, X.WOL_No
			, CONVERT(DEC(10,1), SUM(OHS_Days))		AS OHS_Days
			, CONVERT(INT, ROUND(AVG(Pricing), 0))	AS Pricing
			, CONVERT(INT, ROUND(SUM(Revenue), 0))	AS Revenue
	FROM
	(
		SELECT	DISTINCT C.[Company No_] AS Company_No
				, C.[Company Name]		AS Company_Name
				, CC.prior_contract_no 	AS Contract_No
				, WOH.No_				AS WO_No
				, WOH.service_type
				, D.AccountingPeriodYear		AS Yr
				, COALESCE(CASE WHEN CHARINDEX('HDAY- 4M', OHS.WOL_Item) > 0 THEN 'HDAY-4M'
								WHEN CHARINDEX('HDAY- 8M', OHS.WOL_Item) > 0 THEN 'HDAY-8M'
								WHEN OHS.WOL_Item	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') OR CHARINDEX('DAY- 4M', OHS.WOL_Item) > 0 THEN 'DAY-4M' 
								WHEN CHARINDEX('DAY- 8M', OHS.WOL_Item) > 0 THEN 'DAY-8M'
								WHEN OHS.WOL_Item = 'TECH FEE AWAY' THEN 'Tech Fee'
								WHEN OHS.WOL_Item IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'Surcharge' 
								ELSE OHS.WOL_Item END, 'Other Services') AS WOL_No
				, COALESCE(OHS.OHS_Days, 0)		AS OHS_Days
				, CONVERT(DEC(10,2), CASE WHEN WOL.No_ IN ('TECH FEE', 'TECH FEE AWAY') THEN P.price ELSE WOL.Price END) AS Pricing
				, CONVERT(DEC(10,2), WOL.Amount) AS Revenue
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
														AND (WOL.Type = 'CHARGE' AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
														AND (CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH', WOL.No_) > 0 OR WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810'))
															OR WOH.service_type IN ('DATASVCS', 'PROSVCS'))
														AND WOL.Price > 0
			LEFT OUTER JOIN dbo.Examinetics$Contract CC ON CC.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.prior_contract_no 
												AND P.product_no = WOL.No_
			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, WOL_Item
							, CONVERT(DEC(10,1), SUM(OHS_Days))	AS OHS_Days
					FROM
					(
						SELECT	WO_No
								, WOL_Item
								, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5
										WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day
										WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS OHS_Days
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, WOL.No_ AS WOL_Item
									, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
														CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																	CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																		ELSE WOL.[No_ Completed] END END END
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
									, CHARGE.OHS_day AS Charge_OHS_day
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
							WHERE WOL.Type = 'CHARGE'
								AND (CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH', WOL.No_) > 0 OR WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810'))
						) T
					) B	
					GROUP BY B.WO_No	
							, B.WOL_Item
				) OHS ON OHS.WO_No = WOL.[Work Order No_]
					AND OHS.WOL_Item = WOL.No_
		WHERE C.[Company No_] = @PARM_CLIENTID
			AND S.Service_Date BETWEEN @PARM_START_LY AND @PARM_STOP_LY
			AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
			--AND WOH.No_ = '540656'
	) X	
	GROUP BY X.Company_No
			, X.Company_Name
			, X.Contract_No
			, X.Yr
			, X.WOL_No

--INSERT INTO #TBL_TEMP_TY
	--SELECT	X.Company_No
	--		, X.Company_Name
	--		, X.Contract_No
	--		, X.Yr
	--		, X.WOL_No
	--		, WOL_Item
	--		, CONVERT(DEC(10,1), SUM(OHS_Days))		AS OHS_Days
	--		, CONVERT(INT, ROUND(AVG(Pricing), 0))	AS Pricing
	--		, CONVERT(INT, ROUND(SUM(Revenue), 0))	AS Revenue
	--FROM
	--(
		SELECT	DISTINCT C.[Company No_] AS Company_No
				, C.[Company Name]		AS Company_Name
				, CTR.Contract_No
				, WOH.No_				AS WO_No
				, D.AccountingPeriodYear		AS Yr
				, COALESCE(CASE WHEN CHARINDEX('HDAY- 4M', OHS.WOL_Item) > 0 THEN 'HDAY-4M'
								WHEN CHARINDEX('HDAY- 8M', OHS.WOL_Item) > 0 THEN 'HDAY-8M'
								WHEN OHS.WOL_Item	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') OR CHARINDEX('DAY- 4M', OHS.WOL_Item) > 0 THEN 'DAY-4M' 
								WHEN CHARINDEX('DAY- 8M', OHS.WOL_Item) > 0 THEN 'DAY-8M'
								WHEN OHS.WOL_Item = 'TECH FEE AWAY' THEN 'Tech Fee'
								WHEN OHS.WOL_Item IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'Surcharge' 
								ELSE OHS.WOL_Item END, 'Other Services') AS WOL_No
				, OHS.WOL_Item
				, woh.service_type
				, COALESCE(OHS.OHS_Days, 0)		AS OHS_Days
				, CONVERT(DEC(10,2), CASE WHEN WOL.No_ IN ('TECH FEE', 'TECH FEE AWAY') THEN P.price ELSE WOL.Price END) AS Pricing
				, CONVERT(DEC(10,2), WOL.Amount) AS Revenue
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CTR ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
														AND (WOL.Type = 'CHARGE' AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'MMP', 'XRAY')
														AND (CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH', WOL.No_) > 0 OR WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810'))
															OR WOH.service_type IN ('DATASVCS', 'PROSVCS'))
														AND WOL.Price > 0
			LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CTR.Contract_No COLLATE Latin1_General_100_CI_AS
												AND P.product_no = WOL.No_
			-- WOL_OHS_Days & WOL_Unit_Days
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, WOL_Item
							, CONVERT(DEC(10,1), SUM(OHS_Days))	AS OHS_Days
					FROM
					(
						SELECT	WO_No
								, WOL_Item
								, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5
										WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day
										WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS OHS_Days
						FROM
						(
							SELECT	WOH.No_ AS WO_No
									, WOL.No_ AS WOL_Item
									, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
														CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
															ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																	CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																		ELSE WOL.[No_ Completed] END END END
													, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
															WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
															WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
															WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
															WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
									, CHARGE.OHS_day AS Charge_OHS_day
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
								INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
								LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
							WHERE WOL.Type = 'CHARGE'
								AND (CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH', WOL.No_) > 0 OR WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810'))
						) T
					) B	
					GROUP BY B.WO_No	
							, B.WOL_Item
				) OHS ON OHS.WO_No = WOL.[Work Order No_]
					AND OHS.WOL_Item = WOL.No_
		WHERE C.[Company No_] = @PARM_CLIENTID
			AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
			and woh.service_type <> 'AUDIO'
	--) X	
	--GROUP BY X.Company_No
	--		, X.Company_Name
	--		, X.Contract_No
	--		, X.Yr
	--		, X.WOL_No
	--		, WOL_Item


--SELECT * FROM #TBL_TEMP_LY
--SELECT * FROM #TBL_TEMP_TY
/*
INSERT INTO #TBL_FINAL
	SELECT	DISTINCT COALESCE(TY.Company_No, LY.Company_No) AS Company_No
			, COALESCE(TY.Company_Name, LY.Company_Name) AS Company_Name
			, COALESCE(TY.WOL_No, LY.WOL_No)	AS WOL_No
			, COALESCE(LY.OHS_Days, 0)			AS LY_OHS_Days
			, COALESCE(LY.Pricing, 0)			AS LY_Pricing	
			, COALESCE(LY.Revenue, 0)			AS LY_Revenue	
			, COALESCE(TY.OHS_Days, 0)			AS TY_OHS_Days
			, COALESCE(TY.Pricing, 0)			AS TY_Pricing	
			, COALESCE(TY.Revenue, 0)			AS TY_Revenue	
	FROM #TBL_TEMP_LY LY
		FULL OUTER JOIN #TBL_TEMP_TY TY ON TY.Company_No= LY.Company_No
									AND TY.WOL_No = LY.WOL_No

--SELECT * FROM #TBL_FINAL
SELECT	Company_No		
		, Company_Name
		, Prev_Yr
		, Current_Yr
		, WOL_No_Sort
		, WOL_No		
		, LY_OHS_Day
		, LY_Pricing
		, LY_Revenue
		, TY_OHS_Days
		, TY_Pricing
		, TY_Revenue
		, C.Total_LY_Revenue
		, C.Total_TY_Revenue
		, C.Total_TY_Revenue - C.Total_LY_Revenue AS Revenue_Diff
		, C.MCPI_Target
		, C.Surcharge_Price_Inc
		, C.Surcharge_Total_Inc
		, (C.Total_TY_Revenue - C.Total_LY_Revenue) - (C.MCPI_Target + C.Surcharge_Total_Inc) AS Excess_Price_Inc
		, CONVERT(INT, ROUND(((C.Total_TY_Revenue - C.Total_LY_Revenue) - (C.MCPI_Target + C.Surcharge_Total_Inc)) * @PARM_COMMISSION, 0)) AS Total_Commission
FROM
(
	SELECT	T1.Company_No		
		   , T1.Company_Name
		   , @PARM_YEAR AS Prev_Yr
		   , (SELECT DISTINCT AccountingPeriodYear FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = YEAR(GETDATE())) AS Current_Yr
		   , T1.WOL_No_Sort
		   , T1.WOL_No		
		   , COALESCE(T.LY_OHS_Days, 0) AS LY_OHS_Day
		   , COALESCE(T.LY_Pricing , 0) AS LY_Pricing
		   , COALESCE(T.LY_Revenue , 0) AS LY_Revenue
		   , COALESCE(T.TY_OHS_Days, 0) AS TY_OHS_Days
		   , COALESCE(T.TY_Pricing , 0) AS TY_Pricing
		   , COALESCE(T.TY_Revenue , 0) AS TY_Revenue
	FROM #TBL_FINAL T
		FULL OUTER JOIN
			(
				SELECT DISTINCT Company_No, Company_Name, 1 AS WOL_No_Sort, 'DAY-4M' AS WOL_No
				FROM #TBL_FINAL
				UNION ALL
				SELECT DISTINCT Company_No, Company_Name, 2 AS WOL_No_Sort, 'DAY-8M' AS WOL_No
				FROM #TBL_FINAL
				UNION ALL
				SELECT DISTINCT Company_No, Company_Name, 3 AS WOL_No_Sort, 'HDAY-4M' AS WOL_No
				FROM #TBL_FINAL
				UNION ALL
				SELECT DISTINCT Company_No, Company_Name, 4 AS WOL_No_Sort, 'HDAY-8M' AS WOL_No
				FROM #TBL_FINAL
				UNION ALL
				SELECT DISTINCT Company_No, Company_Name, 5 AS WOL_No_Sort, 'Tech Fee' AS WOL_No
				FROM #TBL_FINAL
				UNION ALL
				SELECT DISTINCT Company_No, Company_Name, 6 AS WOL_No_Sort, 'Surcharge' AS WOL_No
				FROM #TBL_FINAL
				UNION ALL
				SELECT DISTINCT Company_No, Company_Name, 7 AS WOL_No_Sort, 'Other Services' AS WOL_No
				FROM #TBL_FINAL
			) T1 ON T1.Company_No = T.Company_No
				AND T1.Company_Name = T.Company_Name
				AND T1.WOL_No = T.WOL_No
) X
	CROSS APPLY
		(
			SELECT	SUM(LY_Revenue) AS Total_LY_Revenue
					, SUM(TY_Revenue) AS Total_TY_Revenue
					, CONVERT(INT, ROUND(SUM(LY_Revenue) * @PARM_MCPI, 0))  AS MCPI_Target
					, CONVERT(INT, SUM(CASE WHEN WOL_No = 'Surcharge' THEN TY_Pricing - LY_Pricing ELSE 0 END)) AS Surcharge_Price_Inc
					, CONVERT(INT, SUM(CASE WHEN WOL_No = 'Surcharge' THEN TY_Pricing - LY_Pricing ELSE 0 END) * SUM(TY_OHS_Days)) AS Surcharge_Total_Inc
			FROM #TBL_FINAL
		) C
ORDER BY X.WOL_No_Sort


--=================================================================================================================================================
-- EXAM_OHS_Days_By_Month
--=================================================================================================================================================
SELECT 'OHS Days Per Month' AS Title
		, SUM(COALESCE([Jan], 0)) AS [Jan]
		, SUM(COALESCE([Feb], 0)) AS [Feb]
		, SUM(COALESCE([Mar], 0)) AS [Mar]
		, SUM(COALESCE([Apr], 0)) AS [Apr]
		, SUM(COALESCE([May], 0)) AS [May]
		, SUM(COALESCE([Jun], 0)) AS [Jun]
		, SUM(COALESCE([Jul], 0)) AS [Jul]
		, SUM(COALESCE([Aug], 0)) AS [Aug]
		, SUM(COALESCE([Sep], 0)) AS [Sep]
		, SUM(COALESCE([Oct], 0)) AS [Oct]
		, SUM(COALESCE([Nov], 0)) AS [Nov]
		, SUM(COALESCE([Dec], 0)) AS [Dec]
		, SUM(COALESCE([Jan], 0)) + SUM(COALESCE([Feb], 0)) + SUM(COALESCE([Mar], 0)) + SUM(COALESCE([Apr], 0)) + SUM(COALESCE([May], 0)) + SUM(COALESCE([Jun], 0))
			+ SUM(COALESCE([Jul], 0)) + SUM(COALESCE([Aug], 0)) + SUM(COALESCE([Sep], 0)) + SUM(COALESCE([Oct], 0)) + SUM(COALESCE([Nov], 0)) + SUM(COALESCE([Dec], 0)) AS Total
FROM
(
	SELECT	D.AccountingPeriodYear		AS Yr
			, D.AccountingPeriodMonth	AS Mon
			, LEFT(D.EnglishMonthName, 3) AS Mon_Name
			, SUM(COALESCE(OHS.OHS_Days, 0)) AS OHS_Days
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(OHS_Days))	AS OHS_Days
				FROM
				(
					SELECT	WO_No
							, WOL_Item
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5
									WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day
									WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS OHS_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
													CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
														ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
																CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
																	ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
							AND (CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH', WOL.No_) > 0 OR WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810'))
					) T
				) B	
				GROUP BY B.WO_No	
						, B.WOL_Item
			) OHS ON OHS.WO_No = WOH.No_
	WHERE C.[Company No_] = @PARM_CLIENTID
		AND S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
	GROUP BY D.AccountingPeriodYear
			, D.AccountingPeriodMonth
			, LEFT(D.EnglishMonthName, 3)
) X
PIVOT (SUM(OHS_Days) FOR Mon_Name IN ([Jan], [Feb], [Mar], [Apr], [May], [Jun], [Jul], [Aug], [Sep], [Oct], [Nov], [Dec])) P
*/