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

SELECT	SubCategory
		, WOL_No
		, CONVERT(INT, AVG(Data_Values))	AS Data_Values
FROM
(
	SELECT	 CASE WHEN CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH FEE', WOL.No_) > 0 THEN 'Day Rates' ELSE 'Surcharges' END AS SubCategory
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
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
			INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
														AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0	AND WOL.No_ IN (SELECT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_WOL))
														OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))
		--INNER JOIN MIS_Reports.dbo.Tableau_YOY_Contracts CTR ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = WOH.Contract_No COLLATE Latin1_General_100_CI_AS
											AND P.product_no = WOL.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type = 'AUDIO' 
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND C.[Company No_] NOT IN ('100000', '100813', '111659') -- Martin Marietta and Packers Santitation

	UNION ALL
	SELECT	 CASE WHEN CHARINDEX('DAY', WOL.No_) > 0 OR CHARINDEX('TECH FEE', WOL.No_) > 0 THEN 'Day Rates' ELSE 'Surcharges' END AS SubCategory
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
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND ((WOL.Type = 'CHARGE' AND WOL.Price > 0	AND WOL.No_ IN (SELECT WOL_No COLLATE Latin1_General_100_CI_AS FROM #TBL_WOL))
													OR (WOL.Type = 'TEST' AND WOL.Price > 0 AND WOL.No_ = '1810'))

		--INNER JOIN MIS_Reports.dbo.Tableau_YOY_Contracts CTR ON CTR.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		LEFT OUTER JOIN dbo.Examinetics$Pricing P ON P.contract_no = WOH.Contract_No COLLATE Latin1_General_100_CI_AS
												AND P.product_no = WOL.No_
	WHERE S.Service_Date BETWEEN @PARM_START_LY AND @PARM_STOP_LY
		AND WOH.service_type = 'AUDIO' 
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND C.[Company No_] NOT IN ('100000', '100813', '111659') -- Martin Marietta and Packers Santitation
) X
GROUP BY SubCategory
		, WOL_No