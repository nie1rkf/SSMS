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
	Yr					INT
	, Period			INT
	, Period_Name		VARCHAR(50)
	, WO_No				VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, Service_Date		DATETIME
	, New_Customer		VARCHAR(20)
	, Total_OHS_Days	DEC(10,1)
	, Revenue			INT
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
	SELECT	DISTINCT D.AccountingPeriodYear	AS Yr
			, D.AccountingPeriodNumber	AS Period
			, D.AccountingPeriodName	AS Period_Name
			, WOH.No_					AS WO_No
			, WOH.[Customer No_]		AS Customer_No
			, S.Service_Date			AS Service_Date
			, WOH.[New Customer]		AS New_Customer
			, OHS.OHS_Days + OHS.OHS_HDays + OHS.Tech_Days	AS Total_OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0	AND WOL.No_ IN (SELECT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_WOL))
													OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))	AS OHS_Days
						, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
						, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
						, SUM(DISTINCT Tech_Service_Days)			AS Tech_Service_Days
						, CONVERT(DEC(10,1), SUM(Unit_Days))		AS Unit_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR WOL_Item = 'TECH FEE' THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
							, CASE	WHEN CHARINDEX('DAY', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END AS Unit_Days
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

--=============================================================================================================================
-- Get the current WO's in the 2022 date range where the customers were not included in the 2023
--=============================================================================================================================
INSERT INTO #TBL_TEMP
	SELECT	DISTINCT D.AccountingPeriodYear	AS Yr
			, D.AccountingPeriodNumber	AS Period
			, D.AccountingPeriodName	AS Period_Name
			, WOH.No_					AS WO_No
			, WOH.[Customer No_]		AS Customer_No
			, S.Service_Date			AS Service_Date
			, WOH.[New Customer]		AS New_Customer
			, OHS.OHS_Days + OHS.OHS_HDays + OHS.Tech_Days	AS Total_OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0	AND WOL.No_ IN (SELECT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_WOL))
													OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))	AS OHS_Days
						, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
						, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
						, SUM(DISTINCT Tech_Service_Days)			AS Tech_Service_Days
						, CONVERT(DEC(10,1), SUM(Unit_Days))		AS Unit_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN WOL_Item = 'TECH FEE' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' OR WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%' OR WOL_Item = 'TECH FEE' THEN Tech_Service_Days ELSE 0 END AS Tech_Service_Days 
							, CASE	WHEN CHARINDEX('DAY', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_Unit_day ELSE 0 END AS Unit_Days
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

SELECT	Yr
		, Period
		, Period_Name
		, New_Customer
		, SUM(Total_OHS_Days) AS Total_OHS_Days
		, SUM(Revenue)		AS Revenue
FROM #TBL_TEMP
GROUP BY Yr
		, Period
		, Period_Name
		, New_Customer
ORDER BY Yr
		, Period
		, New_Customer