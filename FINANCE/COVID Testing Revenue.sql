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
	WHERE No_ IN ('2075', '2076', '2077')	-- Covid-19 Virus Test;Covid-19 Antibody Test;Covid-19 Rapid Test Cassette


SELECT	C.[Company No_]			AS Company_No
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer No_]	AS Customer_No
		, WOH.[Customer Name]	AS Customer_Name
		, D.AccountingPeriodNumber AS Period_No
		, D.EnglishMonthName	AS Period_Month
		, S.Service_Start_Date	AS Service_Start_Date
		, S.Service_End_Date	AS Service_End_Date
		, WOH.service_type		AS Service_Type
		, S.WO_Status			AS WO_Status
		, WOL.Type				AS WOL_Test_Type
		, WOL.No_				AS WOL_Line
		, WOL.Description		AS Description
									-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
		, CONVERT(INT, ISNULL(CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR Price <= 0 THEN NULL
									WHEN WOL.[No_ Invoiced] > 0	THEN WOL.[No_ Invoiced] 
									ELSE WOL.[No_ Completed] END 
							, CASE	WHEN WOL.[No_ Completed] > 0	THEN WOL.[No_ Completed]
									WHEN WOL.[No_ Invoiced] > 0		THEN WOL.[No_ Invoiced]
									WHEN WOL.invoice_ready > 0		THEN WOL.invoice_ready
									WHEN WOL.[No_ Serviced] > 0		THEN WOL.[No_ Serviced]
									WHEN WOL.[No_ Scheduled] > 0	THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END)) AS Volume
		, CONVERT(DEC(10,2), WOL.Price)		AS Rate
		, CONVERT(DEC(10,2), WOL.Amount)	AS Revenue
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN #TBL_WOs WO ON WO.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Start_Date
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													

--SELECT * FROM MIS_Reports.dbo.Tableau_DimDate
