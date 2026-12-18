DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SALESCODE	VARCHAR(10)
DECLARE @PARM_OPEN		VARCHAR(20)
DECLARE @PARM_WARNING	INT

SET @PARM_START	= '12/31/2023'
SET @PARM_STOP	= '12/28/2024'
--SET @PARM_START	= '1/1/2023'
--SET @PARM_STOP	= '12/31/2023'
SET @PARM_OPEN	= 'OPEN'
SET @PARM_SALESCODE = NULL
SET @PARM_WARNING = 1

DECLARE @PARM_START_LY	DATETIME
DECLARE @PARM_STOP_LY	DATETIME

SET @PARM_START_LY = (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate 
					WHERE AccountingPeriodYear = (SELECT DISTINCT AccountingPeriodYear  - 1 FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYearStartDate = @PARM_START))

SET @PARM_STOP_LY = (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate 
					WHERE AccountingPeriodYear = (SELECT DISTINCT AccountingPeriodYear  - 1 FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYearStopDate = @PARM_STOP))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Period				INT
	, Period_Name		VARCHAR(50)
	, WO_No				VARCHAR(20)
	, Customer_No		VARCHAR(20)
	, Service_Date		DATETIME
	, New_Customer		VARCHAR(20)
	, Total_OHS_Days	DEC(10,1)
	, Revenue			INT
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT D.AccountingPeriodNumber	AS Period
			, D.AccountingPeriodName	AS Period_Name
			, WOH.No_					AS WO_No
			, WOH.[Customer No_]		AS Customer_No
			, S.Service_Date			AS Service_Date
			, WOH.[New Customer]		AS New_Customer
			, OHS.OHS_Days + OHS.OHS_HDays + OHS.Tech_Days	AS Total_OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0
						AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL', 'OT RATE', 'SCANNING', 'RESPIRATOR LOAN FEE'	
							, 'MAILING FEE', 'WEEKEND UPCHARGE', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED', 'OTHER', 'MINIMUM','NOTE', 'OCCUSCAN'
							, 'OT - MMP UNIT', 'OT - PLHCP', 'OT - PHYSICIAN FEE', 'PHLEBOTOMIST', 'SETUP'))
						OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))	AS OHS_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
					, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN CHARINDEX('TECH FEE', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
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
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO') --, 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND ((S.WO_Status IN ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'OPEN')
			OR (S.WO_Status NOT IN  ('OPEN', 'REQUESTED', 'VERBAL') AND @PARM_OPEN = 'BOOKED')
			OR @PARM_OPEN IS NULL)
		AND C.[Company No_] NOT IN ('100000')
		AND ((NULLIF(WOH.warning_reason, '') IS NULL AND @PARM_WARNING = 0) OR @PARM_WARNING = 1)
		--AND (C.[Salesperson Code] IN (@PARM_SALESCODE) OR NULLIF(C.[Salesperson Code], '') IS NULL)

/*	
	UNION ALL
	SELECT	DISTINCT D.AccountingPeriodNumber	AS Period
			, D.AccountingPeriodName	AS Period_Name
			, WOH.No_					AS WO_No
			, WOH.[Customer No_]		AS Customer_No
			, S.Service_Date			AS Service_Date
			, WOH.[New Customer]		AS New_Customer
			, OHS.OHS_Days + OHS.OHS_HDays + OHS.Tech_Days	AS Total_OHS_Days
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'ALL')) AS Revenue
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0
						AND WOL.No_ NOT IN ('DISCOUNT', 'CANCEL', 'OT RATE', 'SCANNING', 'RESPIRATOR LOAN FEE'	
							, 'MAILING FEE', 'WEEKEND UPCHARGE', 'SHIPPING & HANDLING', 'SHIPPING EXPEDITED', 'OTHER', 'MINIMUM','NOTE', 'OCCUSCAN'
							, 'OT - MMP UNIT', 'OT - PLHCP', 'OT - PHYSICIAN FEE', 'PHLEBOTOMIST', 'SETUP'))
						OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))	AS OHS_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_HDays))	AS OHS_HDays
					, CONVERT(DEC(10,1), SUM(WOL_Tech_Days))	AS Tech_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END AS WOL_OHS_HDays
							, CASE	WHEN (WOL_Item LIKE 'DAY-%' OR WOL_Item ='XRAY MOBILE' OR WOL_Item LIKE 'COVID TECH%') THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
							, CASE	WHEN CHARINDEX('TECH FEE', WOL_Item) > 0 THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_Tech_Days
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
					) T
				) B	
				GROUP BY B.WO_No
			) OHS ON OHS.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN @PARM_START_LY AND @PARM_STOP_LY
		AND WOH.service_type IN ('AUDIO') --, 'MMP', 'XRAY')
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'CLOSED') --'OPEN', 'REQUESTED', 'VERBAL'
*/
SELECT	Period
		, Period_Name
		, New_Customer
		, SUM(Total_OHS_Days) AS Total_OHS_Days
		, SUM(Revenue)		AS Revenue
FROM #TBL_TEMP
GROUP BY Period
		, Period_Name
		, New_Customer
ORDER BY Period
		, New_Customer