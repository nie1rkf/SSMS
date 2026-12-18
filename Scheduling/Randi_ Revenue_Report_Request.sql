DECLARE @PARM_Period_Start	VARCHAR(31)
DECLARE @PARM_Period_Stop	VARCHAR(31)
SET @PARM_Period_Start	= 'Period 10 2020' 
SET @PARM_Period_Stop	= 'Period 12 2020'

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_LYYEAR	INT
DECLARE @PARM_LYSTART	DATETIME
DECLARE @PARM_LYSTOP	DATETIME

SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods	WHERE period_name = @PARM_Period_Start)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods		WHERE period_name = @PARM_Period_Stop)
SET @PARM_LYYEAR = (SELECT AccountingPeriodYear - 1 FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @PARM_START)

SELECT TOP 1 @PARM_LYSTART = LY.AccountingPeriodStartDate
		, @PARM_LYSTOP		= LY.AccountingPeriodStopDate
FROM MIS_Reports.dbo.Tableau_DimDate LY
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate TY ON TY.AccountingPeriodYear - 1 = LY.AccountingPeriodYear
												AND TY.AccountingPeriodNumber = LY.AccountingPeriodNumber
												AND TY.FullDate = @PARM_START

SELECT TOP 1 @PARM_LYSTOP	= LY.AccountingPeriodStopDate
FROM MIS_Reports.dbo.Tableau_DimDate LY
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate TY ON TY.AccountingPeriodYear - 1 = LY.AccountingPeriodYear
												AND TY.AccountingPeriodNumber = LY.AccountingPeriodNumber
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
			AND WOH.service_type = 'AUDIO'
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
			AND WOH.service_type = 'AUDIO'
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
