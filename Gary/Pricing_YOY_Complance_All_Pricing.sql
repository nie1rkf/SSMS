DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
SET @PARM_START	= '1/1/2023'
SET @PARM_STOP	= '12/30/2023'

DECLARE @PARM_START_LY	DATETIME
DECLARE @PARM_STOP_LY	DATETIME

SET @PARM_START_LY = (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate 
					WHERE AccountingPeriodYear = (SELECT DISTINCT AccountingPeriodYear  - 1 FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYearStartDate = @PARM_START))

SET @PARM_STOP_LY = (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate 
					WHERE AccountingPeriodYear = (SELECT DISTINCT AccountingPeriodYear  - 1 FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYearStopDate = @PARM_STOP))

--========================================================================================================================================================
-- Summary page
--========================================================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WOL'))
DROP TABLE #TBL_WOL;

CREATE TABLE #TBL_WOL
(
	WOL_No	VARCHAR(30)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Company_No		VARCHAR(30)
	, Customer_No	VARCHAR(30)
	, New_Customer	VARCHAR(20)
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, WO_No			VARCHAR(20)
	, Prior_WO_No	VARCHAR(20)
	, Contract_No	VARCHAR(20)
	, PREV_Contract_No	VARCHAR(20)
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Tech_Service_Days	INT
	, Revenue		INT
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PREV'))
DROP TABLE #TBL_PREV;

CREATE TABLE #TBL_PREV
(
	Customer_No		VARCHAR(30)
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, WO_No			VARCHAR(20)
	, PREV_WO_No	VARCHAR(20)
	, PREV_WOL_Item	VARCHAR(50)
	, PREV_Price	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Company_No		VARCHAR(30)
	, Customer_No	VARCHAR(30)
	, New_Customer	VARCHAR(20)
	, Yr_Sort		INT
	, Yr			INT
	, Yr_Label		VARCHAR(10)
	, WO_No			VARCHAR(20)
	, OHS_Days		DEC(10,1)
	, OHS_HDays		DEC(10,1)
	, Tech_Days		DEC(10,1)
	, Tech_Service_Days	INT
	, Revenue		INT
	, WOL_Price_Category_Sort INT
	, WOL_Price_Category VARCHAR(50)
	, WOL_No		VARCHAR(50)
	, Data_Values	INT
)

INSERT INTO #TBL_WOL
VALUES ('DAY- 4M / 1 OHS')
	, ('DAY- 4M / 2 OHS')
	, ('DAY- 4M / 3 OHS')
	, ('DAY- 8M / 1 OHS')
	, ('DAY- 8M / 2 OHS')
	, ('DAY- MMP / 5 OHS')
	, ('DAY- NUT')
	, ('EQUIPMENT/PCT')
	, ('HDAY- 4M / 1 OHS')
	, ('SAFETY SANI FUEL')
	, ('TECH FEE')
	, ('TECH FEE FIT')
	, ('TRAINING')
	, ('XRAY MOBILE')


--=============================================================================================================================
-- Get the current WO's in the 2023 date range selected
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[New Customer]	AS New_Customer
			, 1						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, CONVERT(VARCHAR(10), D.AccountingPeriodYear) AS Yr_Label
			, WOH.No_				AS WO_No
			, COALESCE((SELECT No_ FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type)
						, (	SELECT	TOP 1 A.No_ 
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			, WOH.contract_no	AS Contract_No
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_Contract_No
			, OHS.OHS_Days			AS OHS_Days
			, OHS.OHS_HDays			AS OHS_HDays
			, OHS.Tech_Days			AS Tech_Days
			, OHS.Tech_Service_Days	AS Tech_Service_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
			, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
					WHEN WOL.No_ IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
					WHEN WOL.No_ IN ('TECH FEE HOME' , 'TECH FEE AWAY' , 'EXTRA TECH') THEN 'TECH FEE'
					WHEN WOL.No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
					WHEN WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL'
					WHEN WOL.No_ IN ('NURSE FEE', 'PLHCP') THEN 'PHYSICIAN FEE' 
					ELSE WOL.No_ END AS WOL_No
			, CONVERT(INT, P.Price)	AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		--INNER JOIN MIS_Reports.dbo.Tableau_YOY_Contracts CTR
		LEFT OUTER JOIN dbo.Examinetics$Contract CC 
				LEFT OUTER JOIN dbo.Examinetics$Contract CC1 ON CC1.contract_no = CC.prior_contract_no
			ON CC.contract_no = WOH.Contract_No	
		--	ON CTR.WO_No = WOH.[No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0	AND WOL.No_ IN (SELECT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_WOL))
													OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.Contract_No
											AND P.product_no = WOL.No_
		-- WOL_OHS_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_HDays)))	AS OHS_HDays
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_Tech_Days)))	AS Tech_Days
						, CONVERT(VARCHAR(20), SUM(DISTINCT Tech_Service_Days))			AS Tech_Service_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR WOL_Item = 'TECH FEE' THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
											CASE WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												 ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
															CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
								, CHARGE.days	AS Charge_Unit_day
								, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Tech_Service_Days
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type = 'AUDIO' 
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND C.[Company No_] NOT IN ('100000', '100813', '111659') -- Martin Marietta and Packers Santitation
		AND ((NULLIF( WOH.warning_flag, '')  IS NULL AND S.Service_Date = '1/1/2023')
			OR S.Service_Date > '1/1/2023')
		--and WOH.No_ = '484417'

--=============================================================================================================================
-- Get the Previous WO's from the 2023 date range (2022)
--=============================================================================================================================
INSERT INTO #TBL_PREV
	SELECT	T.Customer_No
			, 2 AS Yr_Sort
			, T.Yr - 1 AS Yr
			, CONVERT(VARCHAR(10), T.Yr - 1 ) AS Yr_Label
			, T.WO_No
			, T.Prior_WO_No AS PREV_WO_No
			, COALESCE(WOL.PREV_DAY_WOL_Item, T.WOL_No COLLATE Latin1_General_100_CI_AS) AS PREV_WOL_Item
			, CONVERT(INT, CASE WHEN COALESCE(WOL.PREV_DAY_WOL_Item, T.WOL_No COLLATE Latin1_General_100_CI_AS) = 'TECH FEE' THEN P.Price ELSE COALESCE(NULLIF(WOL.PREV_WOL_Price, 0), NULLIF(P.Price, 0), NULLIF(M.Price, 0), 0) END) AS PREV_Price
	FROM #TBL_TEMP T
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = T.Prior_WO_No COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
						, CASE	WHEN No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN No_ IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN No_ IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL'
								WHEN No_ IN ('NURSE FEE', 'PLHCP') THEN 'PHYSICIAN FEE' 
								ELSE No_ END AS PREV_DAY_WOL_Item
						, Price AS PREV_WOL_Price
				FROM dbo.[Examinetics$Work Order Line]
			) WOL ON WOL.WO_No = T.Prior_WO_No COLLATE Latin1_General_100_CI_AS
				AND (WOL.PREV_DAY_WOL_Item = T.WOL_No COLLATE Latin1_General_100_CI_AS
					OR (CHARINDEX('HDAY', WOL.PREV_DAY_WOL_Item) > 0 AND LEFT(T.WOL_No, 3) = 'DAY')
					OR (LEFT(WOL.PREV_DAY_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
		LEFT OUTER JOIN
			(
				SELECT	contract_no AS Contract_No
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
								ELSE product_no END AS Product_No
						, MAX(price) AS Price
				FROM dbo.Examinetics$Pricing 
				GROUP BY contract_no
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
								ELSE product_no END
			) P ON P.Contract_No = T.PREV_Contract_No COLLATE Latin1_General_100_CI_AS
				AND P.Product_No = T.WOL_No COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN
			(
				SELECT	contract_no AS Contract_No
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
								ELSE product_no END AS Product_No
						, MAX(price) AS Price
				FROM dbo.Examinetics$Pricing
				WHERE product_no = 'MINIMUM'
				GROUP BY contract_no
						, CASE	WHEN product_no	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
								WHEN product_no IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
								WHEN product_no IN ('TECH FEE HOME', 'TECH FEE AWAY', 'EXTRA TECH') THEN 'TECH FEE'
								WHEN product_no IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
								WHEN product_no IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL' 
								ELSE product_no END
			) M ON M.Contract_No = T.PREV_Contract_No COLLATE Latin1_General_100_CI_AS

--select * from #TBL_PREV WHERE PREV_WOL_Item = 'DAY- 4M / 1 OHS'

--=============================================================================================================================
-- Get the current WO's in the 2022 date range where the customers were not included in the 2023
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]			AS Company_No
			, WOH.[Customer No_]		AS Customer_No
			, WOH.[New Customer]	AS New_Customer
			, 2						AS Yr_Sort
			, D.AccountingPeriodYear	AS Yr
			, CONVERT(VARCHAR(10), D.AccountingPeriodYear) AS Yr_Label
			, WOH.No_				AS WO_No
			, COALESCE((SELECT No_ FROM dbo.[Examinetics$Work Order Header] WHERE No_ = WOH.[Prior Work Order No_] AND service_type = WOH.service_type)
						, (	SELECT	TOP 1 A.No_ 
							FROM dbo.[Examinetics$Work Order Header] A 
								INNER JOIN dbo.uv_WO_Status S1 ON S1.WO_No = A.No_
							WHERE S1.WO_Status = 'CLOSED'
								AND A.[Customer No_] = WOH.[Customer No_]
								AND A.service_type = WOH.service_type
								AND A.[Service Start Date] < WOH.[Service Start Date]
								AND (YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]) - 1
									OR YEAR(A.[Service Start Date]) = YEAR( WOH.[Service Start Date]))
								AND A.variance <> 'MAKEUP'
							ORDER BY A.[Service Start Date] DESC)) AS Prior_WO_No
			, WOH.contract_no	AS Contract_No
			, CASE	WHEN NULLIF(CC.prior_contract_no, '') IS NULL AND S.Service_Date BETWEEN CC.start_date AND CC.end_date AND YEAR(CC.start_date) < D.AccountingPeriodYear
					THEN CASE WHEN CC.Contract_No = 'DEFAULT' THEN '999999' ELSE CC.Contract_No END ELSE NULLIF(CC.prior_contract_no, '') COLLATE Latin1_General_100_CI_AS END AS PREV_Contract_No
			, OHS.OHS_Days			AS OHS_Days
			, OHS.OHS_HDays			AS OHS_HDays
			, OHS.Tech_Days			AS Tech_Days
			, OHS.Tech_Service_Days	AS Tech_Service_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
			, CASE WHEN WOL.No_	IN ('DAY- 4M AWAY', 'DAY- 4M HOME') THEN 'DAY- 4M / 1 OHS' 
					WHEN WOL.No_ IN ('DAY- 8M AWAY', 'DAY- 8M HOME') THEN 'DAY- 8M / 1 OHS' 
					WHEN WOL.No_ IN ('TECH FEE HOME' , 'TECH FEE AWAY' , 'EXTRA TECH') THEN 'TECH FEE'
					WHEN WOL.No_ IN ('PORTACOUNT', 'EQUIPMENT') THEN 'EQUIPMENT/PCT'
					WHEN WOL.No_ IN ('SAFETY SANI FUEL', 'SANITATION FEE', 'ENERGY', '1810') THEN 'SAFETY SANI FUEL'
					WHEN WOL.No_ IN ('NURSE FEE', 'PLHCP') THEN 'PHYSICIAN FEE' 
					ELSE WOL.No_ END AS WOL_No
			, CONVERT(INT, CASE WHEN WOL.No_ IN ('TECH FEE', 'TECH FEE HOME' , 'TECH FEE AWAY' , 'EXTRA TECH') THEN P.price ELSE WOL.Price END)	AS Data_Values
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		--INNER JOIN MIS_Reports.dbo.Tableau_YOY_Contracts CTR
		LEFT OUTER JOIN dbo.Examinetics$Contract CC 
				LEFT OUTER JOIN dbo.Examinetics$Contract CC1 ON CC1.contract_no = CC.prior_contract_no
			ON CC.contract_no = WOH.Contract_No	
		--	ON CTR.WO_No = WOH.[No_] COLLATE Latin1_General_100_CI_AS
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0	AND WOL.No_ IN (SELECT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_WOL))
													OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = CC.Contract_No
											AND P.product_no = WOL.No_
		-- WOL_OHS_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_Days)))	AS OHS_Days
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_OHS_HDays)))	AS OHS_HDays
						, CONVERT(VARCHAR(20), CONVERT(DEC(10,1), SUM(WOL_Tech_Days)))	AS Tech_Days
						, CONVERT(VARCHAR(20), SUM(DISTINCT Tech_Service_Days))			AS Tech_Service_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR WOL_Item = 'TECH FEE' THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, WOL.No_ AS WOL_Item
								, COALESCE(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
											CASE WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												 ELSE CASE WHEN WOL.[Billing Option] = 'BILLABLE' THEN 
															CASE WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] ELSE WOL.[No_ Completed] END END END
												, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
														WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
														WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
														WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
														WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal									
								, CHARGE.OHS_day AS Charge_OHS_day
								, CHARGE.days	AS Charge_Unit_day
								, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Tech_Service_Days
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START_LY AND @PARM_STOP_LY
		AND WOH.service_type = 'AUDIO' 
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'CLOSED')
		AND C.[Company No_] NOT IN ('100000', '100813', '111659') -- Martin Marietta and Packers Santitation
		AND WOH.[Customer No_] NOT IN (SELECT DISTINCT Customer_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)
		--and WOH.No_ = '484417'

--=============================================================================================================================
-- Apply 2023 pricing to the 2022 WOs that were queried above
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	T.Company_No
			, T.Customer_No	
			, T.New_Customer	
			, 1 AS Yr_Sort		
			, T.Yr + 1 AS Yr
			, CONVERT(VARCHAR(4), T.Yr + 1) AS Yr_Label		
			, T.WO_No			
			, T.Prior_WO_No	
			, T.PREV_Contract_No
			, T.Contract_No	
			, T.OHS_Days			
			, T.OHS_HDays			
			, T.Tech_Days			
			, T.Tech_Service_Days
			, T.Revenue	
			, T.WOL_No	
			, T.Data_Values AS Data_Values
	FROM #TBL_TEMP T
	WHERE Yr = 2022

--select * from #TBL_TEMP
--=============================================================================================================================
-- Get the Previous WO's from the 2022 date range (2021)
--=============================================================================================================================
INSERT INTO #TBL_PREV
	SELECT	T.Customer_No
			, T1.Yr_Sort
			, T1.Yr
			, CONVERT(VARCHAR(10), T1.Yr) AS Yr_Label
			, T.WO_No
			, T1.WO_No AS PREV_WO_No
			, T1.WOL_No AS PREV_WOL_Item
			, CONVERT(INT, T1.Data_Values) AS PREV_Price
	FROM #TBL_TEMP T
		INNER JOIN #TBL_TEMP T1 ON T1.Customer_No = T.Customer_No
								AND T1.WOL_No = T.WOL_No
								AND T1.Yr = T.Yr - 1
	WHERE T.Yr = 2023
		AND T.WO_No NOT IN (SELECT WO_No FROM #TBL_PREV)

--=============================================================================================================================
-- Get all 2023 and 2022 information from #TBL_TEMP
--=============================================================================================================================
INSERT INTO #TBL_FINAL
	SELECT	Company_No
			, Customer_No
			, New_Customer
			, Yr_Sort
			, Yr
			, Yr_Label
			, WO_No
			, OHS_Days			
			, OHS_HDays			
			, Tech_Days			
			, Tech_Service_Days	
			, Revenue
			, 1 AS WOL_Price_Category_Sort
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, WOL_No
			, AVG(Data_Values) AS Data_Values
	FROM #TBL_TEMP
	GROUP BY Company_No
			, Customer_No				
			, New_Customer
			, Yr_Sort
			, Yr
			, Yr_Label
			, WO_No
			, OHS_Days			
			, OHS_HDays			
			, Tech_Days			
			, Tech_Service_Days	
			, Revenue
			, CASE WHEN (CHARINDEX('DAY', WOL_No) > 0 OR WOL_No = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END
			, WOL_No
--=============================================================================================================================
-- Get all 2022 information from #TBL_PREV
--=============================================================================================================================
INSERT INTO #TBL_FINAL
	SELECT	T.Company_No
			, T.Customer_No				
			, T.New_Customer
			, COALESCE(L.Yr_Sort, LH.Yr_Sort) AS Yr_Sort
			, COALESCE(L.Yr, LH.Yr) AS Yr
			, COALESCE(L.Yr_Label, LH.Yr_Label) AS Yr_Label
			, T.WO_No
			, T.OHS_Days			
			, T.OHS_HDays			
			, T.Tech_Days			
			, T.Tech_Service_Days	
			, T.Revenue
			, 1 AS WOL_Price_Category_Sort
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR L.PREV_WOL_Item = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END AS WOL_Price_Category
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item) AS WOL_No
			, AVG(CASE	WHEN T.WOL_No = 'TECH FEE' AND L.PREV_WOL_Item = 'TECH FEE' AND T.Company_No = '110338' THEN T.Data_Values ELSE	CONVERT(INT, COALESCE(L.PREV_Price, LH.PREV_Price, 0)) END) AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_PREV L ON L.Customer_No = T.Customer_No
								AND L.WO_No = T.WO_No
								AND L.PREV_WOL_Item = T.WOL_No
		LEFT OUTER JOIN #TBL_PREV LH ON LH.Customer_No = T.Customer_No
								AND LH.WO_No = T.WO_No
								AND ((LH.PREV_WOL_Item = 'HDAY- 4M / 1 OHS' AND T.WOL_No = 'DAY- 4M / 1 OHS')
									OR (LEFT(LH.PREV_WOL_Item, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
	WHERE T.Yr_Sort = 1
		AND (L.PREV_WOL_Item IS NOT NULL OR LH.PREV_WOL_Item IS NOT NULL)
	GROUP BY T.Company_No
			, T.Customer_No				
			, T.New_Customer
			, COALESCE(L.Yr_Sort, LH.Yr_Sort)
			, COALESCE(L.Yr, LH.Yr)
			, COALESCE(L.Yr_Label, LH.Yr_Label)
			, T.WO_No
			, T.OHS_Days			
			, T.OHS_HDays			
			, T.Tech_Days			
			, T.Tech_Service_Days	
			, T.Revenue
			, CASE WHEN (CHARINDEX('DAY', L.PREV_WOL_Item) > 0 OR CHARINDEX('DAY', LH.PREV_WOL_Item) > 0 OR L.PREV_WOL_Item = 'TECH FEE') THEN 'Contract Pricing' ELSE 'Pricing' END
			, COALESCE(L.PREV_WOL_Item, LH.PREV_WOL_Item)

INSERT INTO #TBL_FINAL	
	SELECT	DISTINCT T.Company_No
			, T.Customer_No				
			, T.New_Customer
			, COALESCE(L.Yr_Sort, LH.Yr_Sort, T.Yr_Sort + 1) AS Yr_Sort
			, COALESCE(L.Yr, LH.Yr, T.Yr - 1)  AS Yr
			, RIGHT(T.Yr_Label, 2) + '''v' + RIGHT(COALESCE(L.Yr_Label, LH.Yr_Label, CONVERT(VARCHAR(5), T.Yr - 1)), 2) + '''' AS Yr_Label
			, T.WO_No
			, T.OHS_Days			
			, T.OHS_HDays			
			, T.Tech_Days			
			, T.Tech_Service_Days	
			, T.Revenue
			, 3 AS WOL_Price_Category_Sort
			, 'Total Pricing Inc' AS WOL_Price_Category
			, T.WOL_No
			, CASE	WHEN T.Company_No = '102457' AND LEFT(T.WOL_No, 3) = 'DAY' THEN COALESCE(200 * T.OHS_Days, 0)
					WHEN LEFT(T.WOL_No, 3) = 'DAY' OR LEFT(T.WOL_No, 4) = 'XRAY' THEN COALESCE(T.Data_Values * T.OHS_Days - COALESCE(L.Data_Values, LH.Data_Values) * T.OHS_Days, 0)
					WHEN CHARINDEX('TECH', T.WOL_No) > 0	THEN COALESCE(T.Data_Values * T.Tech_Days - COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Days, 0)
					WHEN LEFT(T.WOL_No, 4) = 'HDAY'		THEN COALESCE(T.Data_Values * (T.OHS_HDays * 2) - COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_HDays * 2), 0)
					WHEN CHARINDEX('SAFETY', T.WOL_No) > 0	THEN 
						CASE WHEN COALESCE(T.OHS_Days + (T.OHS_HDays * 2), 0) > 0 
							THEN COALESCE(T.Data_Values * (T.OHS_Days + (T.OHS_HDays * 2)) - COALESCE(L.Data_Values, LH.Data_Values) * (T.OHS_Days + (T.OHS_HDays * 2)), 0)
							ELSE COALESCE(T.Data_Values * T.Tech_Service_Days - COALESCE(L.Data_Values, LH.Data_Values) * T.Tech_Service_Days, 0) END
						ELSE COALESCE(T.Data_Values - COALESCE(L.Data_Values, LH.Data_Values), T.Data_Values, 0) END AS Data_Values
	FROM #TBL_FINAL T
		LEFT OUTER JOIN #TBL_FINAL L ON L.WO_No = T.WO_No
							AND L.WOL_No = T.WOL_No
							AND L.Yr_Sort = 2
							AND L.WOL_Price_Category_Sort = 1
		LEFT OUTER JOIN #TBL_FINAL LH ON LH.WO_No = T.WO_No
							AND ((LH.WOL_No = 'HDAY- 4M / 1 OHS' AND  T.WOL_No = 'DAY- 4M / 1 OHS')
								OR (LEFT(LH.WOL_No, 3) = 'DAY' AND LEFT(T.WOL_No, 3) = 'DAY'))
							AND LH.Yr_Sort = 2
							AND LH.WOL_Price_Category_Sort = 1
	WHERE T.Yr_Sort = 1
		AND T.WOL_Price_Category_Sort = 1
		AND ((L.WOL_No IS NOT NULL OR LH.WOL_No IS NOT NULL)
			OR T.WOL_No = 'SAFETY SANI FUEL')

	SELECT	Yr_Sort
			, Yr
			, Yr_Label
			, T2.Total_Revenue
			, T2.Existing_Revenue
			, T2.New_Revenue
			, CASE WHEN CHARINDEX('DAY', T.WOL_No) > 0 OR CHARINDEX('TECH FEE', T.WOL_No) > 0 THEN 'Day Rates' ELSE 'Surcharges' END AS SubCategory
			, CASE	WHEN T.WOL_No IN ('Contract', 'Ctr Type', 'Expire Date') THEN 1
					WHEN T.WOL_No LIKE 'DAY- 4%' OR T.WOL_No LIKE 'HDAY- 4%' THEN 2
					WHEN T.WOL_No LIKE 'DAY- 8%' OR T.WOL_No LIKE 'HDAY- 8%' THEN 3
					WHEN T.WOL_No LIKE 'DAY- NUT%' THEN 4
					WHEN T.WOL_No = 'TECH FEE' THEN 5
					WHEN T.WOL_No IN ('Days', 'Rev') THEN 9
					ELSE 6 END AS WOL_Sort
			, WOL_No
			, SUM(Data_Values) AS Data_Values
	FROM #TBL_FINAL T
		CROSS JOIN
			(
				SELECT SUM(Revenue) AS Total_Revenue
						, SUM(CASE WHEN New_Customer = 'EXISTING' THEN Revenue ELSE 0 END) AS Existing_Revenue
						, SUM(CASE WHEN New_Customer <> 'EXISTING' THEN Revenue ELSE 0 END) AS New_Revenue
				FROM
				(
					SELECT	DISTINCT WO_No
							, New_Customer
							, Revenue
					FROM #TBL_TEMP
				) T1
			) T2
	WHERE WOL_Price_Category_Sort = 3
		AND ((New_Customer = 'NEW' AND Yr_Sort = 1)
				OR New_Customer = 'EXISTING')
	GROUP BY Yr_Sort
			, Yr
			, Yr_Label
			, T2.Total_Revenue
			, T2.Existing_Revenue
			, T2.New_Revenue
			, CASE WHEN CHARINDEX('DAY', WOL_No) > 0 OR CHARINDEX('TECH FEE', WOL_No) > 0 THEN 'Day Rates' ELSE 'Surcharges' END
			, CASE	WHEN WOL_No LIKE 'DAY- 4%' OR WOL_No LIKE 'HDAY- 4%' THEN 1
					WHEN WOL_No LIKE 'DAY- 8%' OR WOL_No LIKE 'HDAY- 8%' THEN 2
					WHEN WOL_No LIKE 'DAY- NUT%' THEN 3
					WHEN WOL_No = 'TECH FEE' THEN 4
					WHEN WOL_No IN ('Days', 'Rev') THEN 9
					ELSE 5 END 
			, WOL_No
	ORDER BY WOL_Sort
		, Yr DESC
