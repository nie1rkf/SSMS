DECLARE @PARM_YR	INT
SET @PARM_YR	= 2021

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WOs'))
DROP TABLE #TBL_WOs;

CREATE TABLE #TBL_WOs
(
	WO_No	VARCHAR(20)
)

INSERT INTO #TBL_WOs
	SELECT	DISTINCT [Work Order No_]
	FROM dbo.[Examinetics$Work Order Line]
	-- Covid-19 Virus Test;Covid-19 Antibody Test;Covid-19 Rapid Test Cassette;Covid-19 Cue Rapid Virus Test;Covid-19 Saliva Test
	WHERE No_ IN (select test_no from EXM_NAVISION.dbo.Examinetics$test where name like '%COVID%')	

	UNION
	SELECT	DISTINCT [Work Order No_]
	FROM dbo.[Examinetics$Work Order Line]
	WHERE Type = 'CHARGE'
		AND No_ IN ('COVID TECH TEST', 'COVID TECH TEST WKND')
SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, WOH.[Service City]	AS Customer_City
		, WOH.[Service State]	AS Customer_State
		--, D.AccountingPeriodNumber AS Period_No
		--, D.EnglishMonthName	AS Period_Month
		--, S.Service_Start_Date	AS Service_Start_Date
		, WOH.No_				AS WO_No
		, S.WO_Status			AS WO_Status
		, COALESCE(TCHRG.Test_Type, WOL1.Test_Type)	AS Test_Type
		, S.Service_End_Date	AS Service_Date
		, WOL1.Invoice_No		AS Invoice_No
		, NULLIF(WOH.date_invoiced, '17530101')	AS Invoiced_Date
		, WOH.service_type		AS Service_Type
		, COALESCE(TCHRG.Tech_Revenue, 0)	AS Tech_Revenue
		, COALESCE(DISC.Discount, 0) AS Discount
		, COALESCE(WOL1.Volume, 0)			AS Volume
		, COALESCE(WOL1.Cost_Per_Kit, 0)	AS Cost_Per_Kit
		, COALESCE(WOL1.Revenue_Per_Kit, 0)	AS Revenue_Per_Kit
		, COALESCE(WOL1.Kit_Revenue, 0)		AS Kit_Revenue
		, CONVERT(INT, COALESCE(TCHRG.Tech_Revenue, 0) + COALESCE(DISC.Discount, 0) +   COALESCE(WOL1.Kit_Revenue, 0)) AS Total_Revenue
		, CONVERT(INT, ((COALESCE(WOL1.Revenue_Per_Kit, 0) - COALESCE(WOL1.Cost_Per_Kit, 0)) *  COALESCE(WOL1.Volume, 0)) + (COALESCE(TCHRG.Tech_Revenue, 0) + COALESCE(DISC.Discount, 0)) * .73) AS Total_Gross_Profit
		, CASE WHEN (COALESCE(TCHRG.Tech_Revenue, 0) + COALESCE(DISC.Discount, 0) + COALESCE(WOL1.Kit_Revenue, 0)) = 0 THEN 0
				ELSE CONVERT(DEC(10,2), ROUND((((COALESCE(WOL1.Revenue_Per_Kit, 0) - COALESCE(WOL1.Cost_Per_Kit, 0)) *  COALESCE(WOL1.Volume, 0)) + (COALESCE(TCHRG.Tech_Revenue, 0) * .73)) / (COALESCE(TCHRG.Tech_Revenue, 0) + COALESCE(DISC.Discount, 0) + COALESCE(WOL1.Kit_Revenue, 0)), 2)) END AS Gross_Profit_Margin
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN #TBL_WOs WO ON WO.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Start_Date
	LEFT OUTER JOIN 
		(
				SELECT	[Work Order No_] AS WO_No
						, Description AS Test_Type
						, CONVERT(INT, Amount) AS Tech_Revenue
				FROM dbo.[Examinetics$Work Order Line] 
				WHERE Type = 'CHARGE'
					AND No_ IN ('COVID TECH TEST', 'COVID TECH TEST WKND')
		) TCHRG ON TCHRG.WO_No = WOH.No_
	LEFT OUTER JOIN 
		(
			SELECT	[Work Order No_] AS WO_No
					, CONVERT(INT, SUM(Amount) / COUNT(No_ )) AS Discount
			FROM dbo.[Examinetics$Work Order Line] 
			WHERE Type = 'CHARGE'
				AND No_ = 'DISCOUNT'
			GROUP BY [Work Order No_]
		) DISC ON DISC.WO_No = WOH.No_
	LEFT OUTER JOIN 
		(
			SELECT	WOL.[Work Order No_]		AS WO_No
					, Description				AS Test_Type
						, CONVERT(INT, ISNULL(CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR Price <= 0 THEN NULL
								WHEN WOL.[No_ Invoiced] > 0	THEN WOL.[No_ Invoiced] 
								ELSE WOL.[No_ Completed] END 
						, CASE	WHEN WOL.[No_ Completed] > 0	THEN WOL.[No_ Completed]
								WHEN WOL.[No_ Invoiced] > 0		THEN WOL.[No_ Invoiced]
								WHEN WOL.invoice_ready > 0		THEN WOL.invoice_ready
								WHEN WOL.[No_ Serviced] > 0		THEN WOL.[No_ Serviced]
								WHEN WOL.[No_ Scheduled] > 0	THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS Volume
					, CONVERT(INT, ROUND(T.cost, 0))	AS Cost_Per_Kit
					, CONVERT(INT, ROUND(WOL.Price, 0))	AS Revenue_Per_Kit
					, CONVERT(INT, Amount)		AS Kit_Revenue
					, WOL.[Invoice No_]			AS Invoice_No
			FROM dbo.[Examinetics$Work Order Line] WOL
				INNER JOIN dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = WOL.[Work Order No_]
				INNER JOIN dbo.Examinetics$test T ON T.test_no = WOL.No_
												AND CHARINDEX('COVID', T.name) > 0
			WHERE Type = 'TEST'
		) WOL1 ON WOL1.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = @PARM_YR
and woh.No_ = '572969'
ORDER BY Company_Name
		, [Customer Name]
		, WOH.[Service End Date]


select *
from dbo.Examinetics$test
where CHARINDEX('COVID', name) > 0