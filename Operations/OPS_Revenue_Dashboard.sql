DECLARE @PARM_Period_Start	VARCHAR(31)
DECLARE @PARM_Period_Stop	VARCHAR(31)
SET @PARM_Period_Start	= 'Period 11 2021' 
SET @PARM_Period_Stop	= 'Period 1 2022'

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START	= (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate	WHERE AccountingPeriodName = @PARM_Period_Start)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate		WHERE AccountingPeriodName = @PARM_Period_Stop)

--SELECT @PARM_START, @PARM_STOP

--========================================================================================================================================================
--  EXAM_PROD
--========================================================================================================================================================
DECLARE @PARM_LYYEAR	INT
DECLARE @PARM_LYSTART	DATETIME
DECLARE @PARM_LYSTOP	DATETIME

SET @PARM_LYYEAR = (SELECT AccountingPeriodYear - 1 FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @PARM_START)

SELECT DISTINCT @PARM_LYSTART = LY.AccountingPeriodYearStartDate
FROM MIS_Reports.dbo.Tableau_DimDate LY
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate TY ON TY.AccountingPeriodYear - 1 = LY.AccountingPeriodYear
												--AND TY.AccountingPeriodNumber = LY.AccountingPeriodNumber
												AND TY.FullDate = @PARM_START

SELECT DISTINCT @PARM_LYSTOP	= LY.AccountingPeriodYearStopDate
FROM MIS_Reports.dbo.Tableau_DimDate LY
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate TY ON TY.AccountingPeriodYear - 1 = LY.AccountingPeriodYear
												--AND TY.AccountingPeriodNumber = LY.AccountingPeriodNumber
												AND TY.FullDate = @PARM_STOP
--select @PARM_LYSTART, @PARM_LYSTOP
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WE'))
DROP TABLE #TBL_WE;

CREATE TABLE #TBL_WE
(
	Yr				INT
	, Period		VARCHAR(31)
	, PeriodNo		INT
	, WeekOf		DATETIME
	, WeekOf_Label	VARCHAR(2)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TY_TEMP'))
DROP TABLE #TY_TEMP;

CREATE TABLE #TY_TEMP
(
	Yr								INT
	, Period						VARCHAR(31)
	, PeriodNo						INT
	, WeekOf						DATETIME
	, WeekOf_Label					VARCHAR(2)
	, WO_CT							DEC(10,1)
	, RPR_Revenue					DEC(10,1)
	, RPR_Revenue_Per_Day			DEC(10,1)
	, OHS_Days						DEC(10,1)
	, OHS_HDays						DEC(10,1)
	, Rounded_OHS_Days				DEC(10,1)
	, WO_Standalone_HDays_CT		DEC(10,1)
	, WO_NON_Standalone_HDays_CT	DEC(10,1)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#LY_TEMP'))
DROP TABLE #LY_TEMP;

CREATE TABLE #LY_TEMP
(
	Yr								INT
	, Period						VARCHAR(31)
	, PeriodNo						INT
	, WeekOf						DATETIME
	, WO_CT							DEC(10,1)
	, RPR_Revenue					DEC(10,1)
	, RPR_Revenue_Per_Day			DEC(10,1)
	, OHS_Days						DEC(10,1)
	, OHS_HDays						DEC(10,1)
	, Rounded_OHS_Days				DEC(10,1)
	, WO_Standalone_HDays_CT		DEC(10,1)
	, WO_NON_Standalone_HDays_CT	DEC(10,1)
)

INSERT INTO #TBL_WE
	SELECT	Yr
			, Period
			, PeriodNo
			, WeekOf
			, 'D' + CONVERT(VARCHAR(1), ROW_NUMBER() OVER (PARTITION BY PeriodNo ORDER BY WeekOf)) AS WeekOf_Label
	FROM
	(
		SELECT DISTINCT AccountingPeriodYear AS Yr
				, AccountingPeriodName AS Period
				, AccountingPeriodNumber AS PeriodNo
				, WeekOf
		FROM MIS_Reports.dbo.Tableau_DimDate
		WHERE FullDate BETWEEN @PARM_START AND @PARM_STOP
	) D

INSERT INTO #TY_TEMP
	SELECT	Yr
			, Period
			, PeriodNo
			, WeekOf
			, WeekOf_Label
			, COUNT(WO_No) AS WO_CT
			, CONVERT(DEC(10,1), SUM(RPR_Revenue))		AS RPR_Revenue
			, CONVERT(DEC(10,1), ROUND(SUM(RPR_Revenue) / SUM(Rounded_OHS_Days), 0)) AS RPR_Revenue_Per_Day
			, CONVERT(DEC(10,1), SUM(OHS_Days))			AS OHS_Days
			, CONVERT(DEC(10,1), SUM(OHS_HDays))		AS OHS_HDays
			, CONVERT(DEC(10,1), SUM(Rounded_OHS_Days)) AS Rounded_OHS_Days
			, CONVERT(DEC(10,1), SUM(WO_Standalone_HDays_CT)) AS WO_Standalone_HDays_CT
			, CONVERT(DEC(10,1), SUM(WO_NON_Standalone_HDays_CT)) AS WO_NON_Standalone_HDays_CT
	FROM	  
	(
		SELECT	D.AccountingPeriodYear AS Yr
				, D.AccountingPeriodName AS Period
				, D.AccountingPeriodNumber AS PeriodNo
				, D.WeekOf
				, WE.WeekOf_Label
				, WOH.No_	 AS WO_No
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_Revenue
				, CONVERT(DEC(10,1), COALESCE(WOL.OHS_Days, 0))	AS OHS_Days
				, CONVERT(DEC(10,1), COALESCE(WOL.OHS_HDays, 0)) AS OHS_HDays
				, CONVERT(DEC(10,1), CASE WHEN WOL.OHS_HDays <> 0 THEN 1 ELSE WOL.OHS_HDays END + COALESCE(WOL.OHS_Days, 0)) AS Rounded_OHS_Days
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) = 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_Standalone_HDays_CT
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) > 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_NON_Standalone_HDays_CT
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D 
					INNER JOIN #TBL_WE WE ON WE.WeekOf = D.WeekOf
				ON D.FullDate = S.Service_Date
			LEFT OUTER JOIN
			(
				SELECT	WO_No
						, SUM(CASE	WHEN WOL_Item NOT LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END) AS OHS_Days
						, SUM(CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END) AS OHS_HDays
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
						AND (CHARINDEX('DAY', WOL.No_) > 0 OR WOL.No_ IN ('XRAY MOBILE', 'TECH FEE') OR WOL.No_ LIKE 'COVID TECH%') 
				) T
				GROUP BY WO_No
			) WOL ON WOL.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
	) X
	GROUP BY Yr, Period, PeriodNo, WeekOf, WeekOf_Label

INSERT INTO #TY_TEMP
	SELECT	Yr													
			, Period
			, PeriodNo
			, '1/1/1900'						AS WeekOf
			, 'D0'								AS WeekOf_Label
			, SUM(WO_CT)						AS WO_CT						 
			, SUM(RPR_Revenue)					AS RPR_Revenue				 
			, CONVERT(DEC(10,1), ROUND(SUM(RPR_Revenue) / SUM(Rounded_OHS_Days), 0)) AS RPR_Revenue_Per_Day
			, SUM(OHS_Days)						AS OHS_Days					 
			, SUM(OHS_HDays)					AS OHS_HDays					 
			, SUM(Rounded_OHS_Days)				AS Rounded_OHS_Days			 
			, SUM(WO_Standalone_HDays_CT)		AS WO_Standalone_HDays_CT	 
			, SUM(WO_NON_Standalone_HDays_CT)	AS WO_NON_Standalone_HDays_CT 
	FROM #TY_TEMP
	GROUP BY Yr
			, Period
			, PeriodNo

--select * from #TY_TEMP
--order by Yr
--		, Period
--		, PeriodNo
--		, WeekOf

INSERT INTO #LY_TEMP
	SELECT	Yr AS Yr
			, Period
			, PeriodNo
			, '1/1/1900' AS WeekOf
			, CONVERT(DEC(10,1), COUNT(WO_No)) AS WO_CT
			, CONVERT(DEC(10,1), SUM(RPR_Revenue), 0) AS RPR_Revenue
			, CONVERT(DEC(10,1), ROUND(SUM(RPR_Revenue) / SUM(Rounded_OHS_Days), 0)) AS RPR_Revenue_Per_Day
			, CONVERT(DEC(10,1), SUM(OHS_Days)) AS OHS_Days
			, CONVERT(DEC(10,1), SUM(OHS_HDays)) AS OHS_HDays
			, CONVERT(DEC(10,1), SUM(Rounded_OHS_Days)) AS Rounded_OHS_Days
			, CONVERT(DEC(10,1), SUM(WO_Standalone_HDays_CT)) AS WO_Standalone_HDays_CT
			, CONVERT(DEC(10,1), SUM(WO_NON_Standalone_HDays_CT)) AS WO_NON_Standalone_HDays_CT
	FROM
	(
		SELECT	D.AccountingPeriodYear AS Yr
				, D.AccountingPeriodName AS Period
				, D.AccountingPeriodNumber AS PeriodNo
				, WOH.No_	 AS WO_No
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_Revenue
				, CONVERT(DEC(10,1), COALESCE(WOL.OHS_Days, 0))	AS OHS_Days
				, CONVERT(DEC(10,1), COALESCE(WOL.OHS_HDays, 0)) AS OHS_HDays
				, CONVERT(DEC(10,1), CASE WHEN WOL.OHS_HDays <> 0 THEN 1 ELSE WOL.OHS_HDays END + COALESCE(WOL.OHS_Days, 0)) AS Rounded_OHS_Days
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) = 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_Standalone_HDays_CT
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) > 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_NON_Standalone_HDays_CT
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			LEFT OUTER JOIN
			(
				SELECT	WO_No
						, SUM(CASE	WHEN WOL_Item NOT LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END) AS OHS_Days
						, SUM(CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END) AS OHS_HDays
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
						AND (CHARINDEX('DAY', WOL.No_) > 0 OR WOL.No_ IN ('XRAY MOBILE', 'TECH FEE') OR WOL.No_ LIKE 'COVID TECH%')
				) T
				GROUP BY WO_No
			) WOL ON WOL.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_LYSTART AND @PARM_LYSTOP
			AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
	) X
	GROUP BY Yr, Period, PeriodNo

--SELECT * FROM #LY_TEMP

SELECT	TY.Yr
		, TY.Period
		, TY.PeriodNo
		, TY.WeekOf
		, TY.WeekOf_Label
		, TY.REPORT_ITEM_SORT
		, TY.REPORT_ITEM_NAME
		, TY.REPORT_RESULT AS TY_REPORT_RESULT
		, LY.REPORT_RESULT AS LY_REPORT_RESULT
FROM
(
	SELECT	Yr							
			, Period					
			, WeekOf
			, PeriodNo
			, WeekOf_Label
			, CASE REPORT_ITEM
				WHEN 'RPR_Revenue'					THEN 1
				WHEN 'RPR_Revenue_Per_Day'			THEN 2
				WHEN 'WO_Standalone_HDays_CT'		THEN 3
				WHEN 'WO_NON_Standalone_HDays_CT'	THEN 4 END AS REPORT_ITEM_SORT
			, CASE REPORT_ITEM
				WHEN 'RPR_Revenue'					THEN 'Total Revenue'
				WHEN 'RPR_Revenue_Per_Day'			THEN 'Revenue/Day'
				WHEN 'WO_Standalone_HDays_CT'		THEN 'Standalone 1/2 Days'
				WHEN 'WO_NON_Standalone_HDays_CT'	THEN 'Non Standalone 1/2 Days' END AS REPORT_ITEM_NAME
			, REPORT_RESULT
	FROM #TY_TEMP
	UNPIVOT
	(
		REPORT_RESULT FOR REPORT_ITEM IN 
				(RPR_Revenue, RPR_Revenue_Per_Day, WO_Standalone_HDays_CT, WO_NON_Standalone_HDays_CT)
	) X
) TY
	INNER JOIN
		(
			SELECT	Yr							
					, Period
					, PeriodNo
					, WeekOf
					, CASE REPORT_ITEM
						WHEN 'RPR_Revenue'					THEN 1
						WHEN 'RPR_Revenue_Per_Day'			THEN 2
						WHEN 'WO_Standalone_HDays_CT'		THEN 3
						WHEN 'WO_NON_Standalone_HDays_CT'	THEN 4 END AS REPORT_ITEM_SORT
					, CASE REPORT_ITEM
						WHEN 'RPR_Revenue'					THEN 'Total Revenue'
						WHEN 'RPR_Revenue_Per_Day'			THEN 'Revenue/Day'
						WHEN 'WO_Standalone_HDays_CT'		THEN 'Standalone 1/2 Days'
						WHEN 'WO_NON_Standalone_HDays_CT'	THEN 'Non Standalone 1/2 Days' END AS REPORT_ITEM_NAME
					, REPORT_RESULT
			FROM #LY_TEMP
			UNPIVOT
			(
				REPORT_RESULT FOR REPORT_ITEM IN 
						(RPR_Revenue, RPR_Revenue_Per_Day, WO_Standalone_HDays_CT, WO_NON_Standalone_HDays_CT)
			) X
		) LY ON LY.PeriodNo = TY.PeriodNo
			AND LY.REPORT_ITEM_SORT = TY.REPORT_ITEM_SORT
			AND LY.REPORT_ITEM_NAME = TY.REPORT_ITEM_NAME
ORDER BY TY.PeriodNo, TY.WeekOf

/*

DECLARE @PARM_Period_Start	VARCHAR(31)
DECLARE @PARM_Period_Stop	VARCHAR(31)
SET @PARM_Period_Start	= 'Period 1 2022' 
SET @PARM_Period_Stop	= 'Period 3 2022'

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START	= (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate	WHERE AccountingPeriodName = @PARM_Period_Start)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate	WHERE AccountingPeriodName = @PARM_Period_Stop)

--========================================================================================================================================================
--  EXAM_PROD_YTD
--========================================================================================================================================================
DECLARE @PARM_YTD_START	DATETIME
DECLARE @PARM_YTD_STOP	DATETIME

SET @PARM_YTD_STOP	= (SELECT DISTINCT AccountingPeriodYearStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @PARM_STOP)
SET @PARM_YTD_START	= (SELECT DISTINCT AccountingPeriodYearStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @PARM_YTD_STOP)

--SELECT @PARM_YTD_START, @PARM_YTD_STOP	

--DECLARE @PARM_LYYEAR	INT
DECLARE @PARM_LYSTART	DATETIME
DECLARE @PARM_LYSTOP	DATETIME

--SET @PARM_LYYEAR = (SELECT AccountingPeriodYear - 1 FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @PARM_START)
--SET @PARM_LYSTART	= (SELECT TOP 1 AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_LYYEAR)
--SET @PARM_LYSTOP	= (SELECT TOP 1 AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_LYYEAR)

SELECT DISTINCT @PARM_LYSTART = LY.AccountingPeriodYearStartDate
FROM MIS_Reports.dbo.Tableau_DimDate LY
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate TY ON TY.AccountingPeriodYear - 1 = LY.AccountingPeriodYear
												--AND TY.AccountingPeriodNumber = LY.AccountingPeriodNumber
												AND TY.FullDate = @PARM_YTD_START

SELECT DISTINCT @PARM_LYSTOP	= LY.AccountingPeriodYearStopDate
FROM MIS_Reports.dbo.Tableau_DimDate LY
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate TY ON TY.AccountingPeriodYear - 1 = LY.AccountingPeriodYear
												--AND TY.AccountingPeriodNumber = LY.AccountingPeriodNumber
												AND TY.FullDate = @PARM_YTD_STOP

--select @PARM_LYSTART, @PARM_LYSTOP

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TY_TEMP'))
DROP TABLE #TY_TEMP;

CREATE TABLE #TY_TEMP
(
	Yr_Sort							INT
	, Yr							INT
	, Sort							INT
	, Period						VARCHAR(31)
	, PeriodNo						INT
	, Period_Label					VARCHAR(5)
	, WO_CT							DEC(10,1)
	, Revenue						DEC(10,1)
	, Revenue_Rounded_Per_Day		DEC(10,1)
	, Revenue_Per_OHS_Day			DEC(10,1)
	, Total_OHS_Days				DEC(10,1)
	, OHS_Days						DEC(10,1)
	, OHS_HDays						DEC(10,1)
	, Rounded_OHS_Days				DEC(10,1)
	, WO_Standalone_HDays_CT		DEC(10,1)
	, WO_NON_Standalone_HDays_CT	DEC(10,1)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#LY_TEMP'))
DROP TABLE #LY_TEMP;

CREATE TABLE #LY_TEMP
(
	Yr_Sort							INT
	, Yr							INT
	, Sort							INT
	, Period						VARCHAR(31)
	, PeriodNo						INT
	, Period_Label					VARCHAR(5)
	, WO_CT							DEC(10,1)
	, Revenue						DEC(10,1)
	, Revenue_Rounded_Per_Day		DEC(10,1)
	, Revenue_Per_OHS_Day			DEC(10,1)
	, Total_OHS_Days				DEC(10,1)
	, OHS_Days						DEC(10,1)
	, OHS_HDays						DEC(10,1)
	, Rounded_OHS_Days				DEC(10,1)
	, WO_Standalone_HDays_CT		DEC(10,1)
	, WO_NON_Standalone_HDays_CT	DEC(10,1)
)

INSERT INTO #TY_TEMP
	SELECT	1 AS Yr_Sort
			, Yr
			, 1 AS Sort
			, Period
			, PeriodNo
			, Period_Label
			, COUNT(WO_No) AS WO_CT
			, CONVERT(DEC(10,1), SUM(RPR_Revenue))		AS Revenue
			, CONVERT(DEC(10,1), CASE WHEN SUM(Rounded_OHS_Days) = 0 THEN 0 ELSE ROUND(SUM(RPR_Revenue) / SUM(Rounded_OHS_Days), 0) END) AS Revenue_Rounded_Per_Day
			, CONVERT(DEC(10,1), CASE WHEN SUM(Total_OHS_Days) = 0 THEN 0 ELSE ROUND(SUM(RPR_Revenue) / SUM(Total_OHS_Days), 0) END) AS Revenue_Per_OHS_Day
			, CONVERT(DEC(10,1), SUM(Total_OHS_Days))	AS Total_OHS_Days
			, CONVERT(DEC(10,1), SUM(OHS_Days))			AS OHS_Days
			, CONVERT(DEC(10,1), SUM(OHS_HDays))		AS OHS_HDays
			, CONVERT(DEC(10,1), SUM(Rounded_OHS_Days)) AS Rounded_OHS_Days
			, CONVERT(DEC(10,1), SUM(WO_Standalone_HDays_CT)) AS WO_Standalone_HDays_CT
			, CONVERT(DEC(10,1), SUM(WO_NON_Standalone_HDays_CT)) AS WO_NON_Standalone_HDays_CT
	FROM	  
	(
		SELECT	D.AccountingPeriodYear AS Yr
				, D.AccountingPeriodName AS Period
				, D.AccountingPeriodNumber AS PeriodNo
				, 'P' + CONVERT(VARCHAR(2),D.AccountingPeriodNumber) AS Period_Label
				, WOH.No_	 AS WO_No
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_Revenue
				, COALESCE(WOL.OHS_Days, 0) + COALESCE(WOL.OHS_HDays, 0) AS Total_OHS_Days
				, COALESCE(WOL.OHS_Days, 0)		AS OHS_Days
				, COALESCE(WOL.OHS_HDays, 0)	AS OHS_HDays
				, CASE WHEN WOL.OHS_HDays <> 0 THEN 1 ELSE WOL.OHS_HDays END + COALESCE(WOL.OHS_Days, 0) AS Rounded_OHS_Days
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) = 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_Standalone_HDays_CT
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) > 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_NON_Standalone_HDays_CT
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, SUM(CASE	WHEN WOL_Item NOT LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END) AS OHS_Days
							, SUM(CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END) AS OHS_HDays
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
							AND (CHARINDEX('DAY', WOL.No_) > 0 OR WOL.No_ IN ('XRAY MOBILE', 'TECH FEE') OR WOL.No_ LIKE 'COVID TECH%') 
					) T
					GROUP BY WO_No
				) WOL ON WOL.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_YTD_START AND @PARM_YTD_STOP
			AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
	) X
	GROUP BY Yr, Period, PeriodNo, Period_Label

INSERT INTO #TY_TEMP
	SELECT	Yr_Sort
			, Yr													
			, 2 AS Sort
			, Period
			, PeriodNo
			, Period_Label
			, SUM(WO_CT) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)						AS WO_RunningTotal
			, SUM(Revenue) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)						AS Revenue_RunningTotal
			, CASE WHEN SUM(Rounded_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) = 0 THEN 0 ELSE SUM(Revenue) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) / SUM(Rounded_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) END AS Revenue_Rounded_Per_Day_RunningTotal
			, CASE WHEN SUM(Total_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) = 0 THEN 0 ELSE SUM(Revenue) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) / SUM(Total_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) END AS Revenue_Per_OHS_Days_RunningTotal
			, SUM(Total_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)				AS Total_OHS_Days_RunningTotal
			, SUM(OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)					AS OHS_Days_RunningTotal
			, SUM(OHS_HDays) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)					AS OHS_HDays_RunningTotal
			, SUM(Rounded_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)			AS Rounded_OHS_Days_RunningTotal
			, SUM(WO_Standalone_HDays_CT) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)		AS WO_Standalone_HDays_CT_RunningTotal
			, SUM(WO_NON_Standalone_HDays_CT) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)	AS WO_NON_Standalone_HDays_CT_RunningTotal
	FROM #TY_TEMP

--select * from #TY_TEMP WHERE PeriodNo = 1 order by Sort, PeriodNo

INSERT INTO #LY_TEMP
	SELECT	2 AS Yr_Sort
			, Yr AS Yr
			, 1 AS Sort
			, Period
			, PeriodNo
			, Period_Label
			, CONVERT(DEC(10,1), COUNT(WO_No)) AS WO_CT
			, CONVERT(DEC(10,1), SUM(RPR_Revenue), 0) AS Revenue
			, CONVERT(DEC(10,1), CASE WHEN SUM(Rounded_OHS_Days) = 0 THEN 0 ELSE ROUND(SUM(RPR_Revenue) / SUM(Rounded_OHS_Days), 0) END) AS Revenue_Rounded_Per_Day
			, CONVERT(DEC(10,1), CASE WHEN SUM(Total_OHS_Days) = 0 THEN 0 ELSE ROUND(SUM(RPR_Revenue) / SUM(Total_OHS_Days), 0) END) AS Revenue_Per_OHS_Day
			, CONVERT(DEC(10,1), SUM(Total_OHS_Days))				AS Total_OHS_Days
			, CONVERT(DEC(10,1), SUM(OHS_Days)) AS OHS_Days
			, CONVERT(DEC(10,1), SUM(OHS_HDays)) AS OHS_HDays
			, CONVERT(DEC(10,1), SUM(Rounded_OHS_Days)) AS Rounded_OHS_Days
			, CONVERT(DEC(10,1), SUM(WO_Standalone_HDays_CT)) AS WO_Standalone_HDays_CT
			, CONVERT(DEC(10,1), SUM(WO_NON_Standalone_HDays_CT)) AS WO_NON_Standalone_HDays_CT
	FROM
	(
		SELECT	D.AccountingPeriodYear AS Yr
				, D.AccountingPeriodName AS Period
				, D.AccountingPeriodNumber AS PeriodNo
				, 'P' + CONVERT(VARCHAR(2),D.AccountingPeriodNumber) AS Period_Label
				, WOH.No_	 AS WO_No
				, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_Revenue
				, COALESCE(WOL.OHS_Days, 0) + COALESCE(WOL.OHS_HDays, 0) AS Total_OHS_Days
				, COALESCE(WOL.OHS_Days, 0)		AS OHS_Days
				, COALESCE(WOL.OHS_HDays, 0)	AS OHS_HDays
				, CASE WHEN WOL.OHS_HDays <> 0 THEN 1 ELSE WOL.OHS_HDays END + COALESCE(WOL.OHS_Days, 0) AS Rounded_OHS_Days
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) = 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_Standalone_HDays_CT
				, CASE WHEN COALESCE(WOL.OHS_Days, 0) > 0 AND COALESCE(WOL.OHS_HDays, 0) <> 0 THEN 1 ELSE 0 END AS WO_NON_Standalone_HDays_CT
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			LEFT OUTER JOIN
			(
				SELECT	WO_No
						, SUM(CASE	WHEN WOL_Item NOT LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END) AS OHS_Days
						, SUM(CASE	WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE 0 END) AS OHS_HDays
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
						AND (CHARINDEX('DAY', WOL.No_) > 0 OR WOL.No_ IN ('XRAY MOBILE', 'TECH FEE') OR WOL.No_ LIKE 'COVID TECH%')
				) T
				GROUP BY WO_No
			) WOL ON WOL.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_LYSTART AND @PARM_LYSTOP
			AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED')
			AND WOH.service_type IN ('AUDIO', 'COTTON DUST')
	) X
	GROUP BY Yr, Period, PeriodNo, Period_Label

INSERT INTO #LY_TEMP
	SELECT	Yr_Sort
			, Yr													
			, 2 AS Sort
			, Period
			, PeriodNo
			, Period_Label
			, SUM(WO_CT) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)						AS WO_RunningTotal
			, SUM(Revenue) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)						AS Revenue_RunningTotal
			, CASE WHEN SUM(Rounded_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) = 0 THEN 0 ELSE SUM(Revenue) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) / SUM(Rounded_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) END AS Revenue_Rounded_Per_Day_RunningTotal
			, CASE WHEN SUM(Total_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) = 0 THEN 0 ELSE SUM(Revenue) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) / SUM(Total_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo) END AS Revenue_Per_OHS_Days_RunningTotal
			, SUM(Total_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)				AS Total_OHS_Days_RunningTotal
			, SUM(OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)					AS OHS_Days_RunningTotal
			, SUM(OHS_HDays) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)					AS OHS_HDays_RunningTotal
			, SUM(Rounded_OHS_Days) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)			AS Rounded_OHS_Days_RunningTotal
			, SUM(WO_Standalone_HDays_CT) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)		AS WO_Standalone_HDays_CT_RunningTotal
			, SUM(WO_NON_Standalone_HDays_CT) OVER (PARTITION BY Yr, PeriodNo ORDER BY PeriodNo)	AS WO_NON_Standalone_HDays_CT_RunningTotal
	FROM #LY_TEMP

--SELECT * FROM #LY_TEMP order by Sort, PeriodNo

SELECT	Yr_Sort
		, Yr
		, Sort
		, Period					
		, PeriodNo
		, Period_Label
		, CASE REPORT_ITEM
			WHEN 'Revenue'						THEN 1
			WHEN 'Total_OHS_Days'				THEN 2
			WHEN 'Revenue_Per_OHS_Day'			THEN 3
			WHEN 'Revenue_Rounded_Per_Day'		THEN 4
			WHEN 'WO_Standalone_HDays_CT'		THEN 5
			WHEN 'WO_NON_Standalone_HDays_CT'	THEN 6 END AS REPORT_ITEM_SORT
		, CASE REPORT_ITEM
			WHEN 'Revenue'						THEN 'Total Revenue'
			WHEN 'Total_OHS_Days'				THEN 'Total OHS Days'
			WHEN 'Revenue_Per_OHS_Day'			THEN 'Revenue Per OHS Day'
			WHEN 'Revenue_Rounded_Per_Day'		THEN 'Revenue/Rounded Day'
			WHEN 'WO_Standalone_HDays_CT'		THEN 'Standalone 1/2 Days'
			WHEN 'WO_NON_Standalone_HDays_CT'	THEN 'Non Standalone 1/2 Days' END AS REPORT_ITEM_NAME
		, REPORT_RESULT
		, CASE REPORT_ITEM
			WHEN 'Revenue'						THEN 'C0'
			WHEN 'Total_OHS_Days'				THEN 'N1'
			WHEN 'Revenue_Per_OHS_Day'			THEN 'C0'
			WHEN 'Revenue_Rounded_Per_Day'		THEN 'C0'
			WHEN 'WO_Standalone_HDays_CT'		THEN 'N0'
			WHEN 'WO_NON_Standalone_HDays_CT'	THEN 'N0' END AS Format_Field
FROM
(	

	SELECT Yr_Sort						
			, Yr						
			, Sort						
			, Period					
			, PeriodNo					
			, Period_Label				
			, WO_CT						
			, Revenue				
			, Total_OHS_Days			
			, Revenue_Per_OHS_Day
			, Revenue_Rounded_Per_Day		
			, OHS_Days					
			, OHS_HDays					
			, Rounded_OHS_Days			
			, WO_Standalone_HDays_CT	
			, WO_NON_Standalone_HDays_CT
	FROM #TY_TEMP
	
	UNION ALL
	SELECT Yr_Sort						
			, Yr						
			, Sort						
			, Period					
			, PeriodNo					
			, Period_Label				
			, WO_CT						
			, Revenue				
			, Total_OHS_Days			
			, Revenue_Per_OHS_Day
			, Revenue_Rounded_Per_Day		
			, OHS_Days					
			, OHS_HDays					
			, Rounded_OHS_Days			
			, WO_Standalone_HDays_CT	
			, WO_NON_Standalone_HDays_CT
	FROM #LY_TEMP
) T
UNPIVOT
(
	REPORT_RESULT FOR REPORT_ITEM IN 
			(Revenue, Total_OHS_Days, Revenue_Per_OHS_Day, Revenue_Rounded_Per_Day, WO_Standalone_HDays_CT, WO_NON_Standalone_HDays_CT)
) X
ORDER BY Yr_Sort, Sort, PeriodNo

*/