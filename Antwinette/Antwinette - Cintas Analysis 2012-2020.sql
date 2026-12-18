IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Yr					INT
	, Qtr				INT
	, Company_No		VARCHAR(30)
	, Company_Name		VARCHAR(50)
	, Customer_No		VARCHAR(30)
	, Customer_Name		VARCHAR(50)
	, Inactive			INT
	, Cintas_Location	VARCHAR(40)
	, WO_No				VARCHAR(20)
	, Service_Type		VARCHAR(20)
	, WO_Status			VARCHAR(20)
	, New_Existing		VARCHAR(20)
	, Source			VARCHAR(20)
	, Salesperson_Code	VARCHAR(10)
	, [RPR2012]			INT
	, [DAY2012]			DEC(10,1)
	, [RPR2013]			INT
	, [DAY2013]			DEC(10,1)
	, [RPR2014]			INT
	, [DAY2014]			DEC(10,1)
	, [RPR2015]			INT
	, [DAY2015]			DEC(10,1)
	, [RPR2016]			INT
	, [DAY2016]			DEC(10,1)
	, [RPR2017]			INT
	, [DAY2017]			DEC(10,1)
	, [RPR2018]			INT
	, [DAY2018]			DEC(10,1)
	, [RPR2019]			INT
	, [DAY2019]			DEC(10,1)
	, [RPR2020]			INT
	, [DAY2020]			DEC(10,1)
)

INSERT INTO #TBL_TEMP
SELECT	Yr
		, Qtr
		, Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, Inactive
		, Cintas_Location
		, WO_No
		, Service_Type
		, WO_Status
		, New_Existing
		, Source
		, Salesperson_Code
		, [RPR2012]
		, [DAY2012]
		, [RPR2013]
		, [DAY2013]
		, [RPR2014]
		, [DAY2014]
		, [RPR2015]
		, [DAY2015]
		, [RPR2016]
		, [DAY2016]
		, [RPR2017]
		, [DAY2017]
		, [RPR2018]
		, [DAY2018]
		, [RPR2019]
		, [DAY2019]
		, [RPR2020]
		, [DAY2020]

FROM
(
	SELECT	D.AccountingPeriodYear	AS Yr
			, D.AccountingPeriodQuarter	AS Qtr
			, 'RPR' + CONVERT(VARCHAR(4), D.AccountingPeriodYear)	AS RPR_Yr
			, 'DAY' + CONVERT(VARCHAR(4), D.AccountingPeriodYear)	AS DAY_Yr
			, C.[Company No_]		AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, C.Inactive			AS Inactive
			, C.CTAS_Loc			AS Cintas_Location
			, WOH.No_				AS WO_No
			, WOH.service_type		AS Service_Type
			, S.WO_Status			AS WO_Status
			, WOH.[New Customer]	AS New_Existing
			, WOH.Source			AS Source
			, C.[Salesperson Code]	AS Salesperson_Code
			, CONVERT(INT, ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 0)) AS RPR_revenue
			, COALESCE(WOL.WOL_Unit_Days, 0) AS WOL_Unit_Days
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,2), ROUND(SUM(WOL_Unit_Days), 2))	AS WOL_Unit_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, S.WO_Status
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
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) WOL ON WOL.WO_No = WOH.No_
	WHERE YEAR(S.Service_Date) BETWEEN 2012 AND 2020
		AND WOH.Source = 'CINTAS'
		AND C.[Company No_] NOT IN ('100000')
) T
PIVOT(SUM(RPR_revenue) FOR RPR_Yr IN ([RPR2012], [RPR2013], [RPR2014], [RPR2015], [RPR2016], [RPR2017], [RPR2018], [RPR2019], [RPR2020])) RPR
PIVOT(SUM(WOL_Unit_Days) FOR DAY_Yr IN ([DAY2012], [DAY2013], [DAY2014], [DAY2015], [DAY2016], [DAY2017], [DAY2018], [DAY2019], [DAY2020])) DAY
ORDER BY Company_Name
		, Customer_Name
		, Service_Type



SELECT	Yr
		, Qtr
		, Company_No
		, Company_Name
		, Customer_No
		, Customer_Name
		, Inactive
		, Cintas_Location
		, WO_No
		, Service_Type
		, WO_Status
		, New_Existing
		, Source
		, Salesperson_Code
		, [RPR2012]
		, [DAY2012]
		, [RPR2013]
		, [DAY2013]
		, [RPR2014]
		, [DAY2014]
		, [RPR2015]
		, [DAY2015]
		, [RPR2016]
		, [DAY2016]
		, [RPR2017]
		, [DAY2017]
		, [RPR2018]
		, [DAY2018]
		, [RPR2019]
		, [DAY2019]
		, [RPR2020]
		, [DAY2020]
FROM
(
	SELECT	D.AccountingPeriodYear	AS Yr
			, D.AccountingPeriodQuarter	AS Qtr
			, 'RPR' + CONVERT(VARCHAR(4), D.AccountingPeriodYear)	AS RPR_Yr
			, 'DAY' + CONVERT(VARCHAR(4), D.AccountingPeriodYear)	AS DAY_Yr
			, C.[Company No_]		AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, C.Inactive			AS Inactive
			, C.CTAS_Loc			AS Cintas_Location
			, WOH.No_				AS WO_No
			, WOH.service_type		AS Service_Type
			, S.WO_Status			AS WO_Status
			, WOH.[New Customer]	AS New_Existing
			, WOH.Source			AS Source
			, C.[Salesperson Code]	AS Salesperson_Code
			, CONVERT(INT, ROUND(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0), 0)) AS RPR_revenue
			, COALESCE(WOL.WOL_Unit_Days, 0) AS WOL_Unit_Days
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(DEC(10,2), ROUND(SUM(WOL_Unit_Days), 2))	AS WOL_Unit_Days
				FROM
				(
					SELECT	WO_No
							, CASE	WHEN WO_Status NOT IN ('CANCELLED', 'LOST') AND (WOL_Item LIKE '%DAY-%' OR WOL_Item = 'XRAY MOBILE' OR WOL_Item LIKE 'COVID SCR%') 
									THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN WOL_BestLineItemTotal * .5 ELSE WOL_BestLineItemTotal END ELSE 0 END AS WOL_Unit_Days
					FROM
					(
						SELECT	WOH.No_ AS WO_No
								, S.WO_Status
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
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
							INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
					) T
				) B	
				GROUP BY B.WO_No
			) WOL ON WOL.WO_No = WOH.No_
	WHERE YEAR(S.Service_Date) BETWEEN 2012 AND 2020
		AND WOH.Source <> 'CINTAS'
		AND C.No_ IN (
SELECT	C.No_
FROM dbo.Examinetics$Contact C
	INNER JOIN
		(
			SELECT DISTINCT COMP.[Company No_] AS Company_No
			FROM dbo.Examinetics$Contact COMP
				INNER JOIN
					(
						SELECT	DISTINCT Customer_No
						FROM #TBL_TEMP
					) CUS ON CUS.Customer_No = COMP.No_ COLLATE Latin1_General_100_CI_AS
		) X ON X.Company_No = c.[Company No_]
WHERE C.Source <> 'CINTAS'
	AND C.Type = 2)
	--AND C.Inactive = 0)
) T
PIVOT(SUM(RPR_revenue) FOR RPR_Yr IN ([RPR2012], [RPR2013], [RPR2014], [RPR2015], [RPR2016], [RPR2017], [RPR2018], [RPR2019], [RPR2020])) RPR
PIVOT(SUM(WOL_Unit_Days) FOR DAY_Yr IN ([DAY2012], [DAY2013], [DAY2014], [DAY2015], [DAY2016], [DAY2017], [DAY2018], [DAY2019], [DAY2020])) DAY
ORDER BY Company_Name
		, Customer_Name
		--, Service_Type

