DECLARE @PARM_ReportingCurrentYear	INT
DECLARE @PARM_ReportingPreviousYear	INT
DECLARE @PARM_ReportingPeriod		VARCHAR(50)
DECLARE @PARM_PeriodFrequencyNo		INT

/*
--======================================================================================================
-- Year DataSet
--======================================================================================================
SELECT	DISTINCT CONVERT(INT, RIGHT(period_name, 4)) AS Yr
FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
WHERE CONVERT(INT, RIGHT(period_name, 4)) BETWEEN YEAR(GETDATE()) - 3 AND YEAR(GETDATE())
ORDER BY CONVERT(INT, RIGHT(period_name, 4)) DESC
*/
--======================================================================================================
-- User selection
SET @PARM_ReportingCurrentYear = 2020
SET @PARM_ReportingPreviousYear	= @PARM_ReportingCurrentYear - 1

/*
--======================================================================================================
-- Frequency DataSet
--======================================================================================================
SELECT	Sort, Frequency
FROM
(
	SELECT 1 AS Sort, 'PERIOD' AS Frequency
	UNION ALL
	SELECT 2 AS Sort, 'QTR' AS Frequency
	UNION ALL
	SELECT 3 AS Sort, 'YTD' AS Frequency
	UNION ALL
	SELECT 4 AS Sort, 'HALF_Yr' AS Frequency
	UNION ALL
	SELECT 5 AS Sort, 'FULL_Yr' AS Frequency
) X
ORDER BY Sort
*/
--======================================================================================================
-- User selection
SET @PARM_ReportingPeriod = 'PERIOD'
SET @PARM_ReportingPeriod = 'QTR'
--SET @PARM_ReportingPeriod = 'YTD'
--SET @PARM_ReportingPeriod = 'HALF_Yr'
--SET @PARM_ReportingPeriod = 'FULL_Yr'

/*
--======================================================================================================
-- Frequency DataSet Listings
--======================================================================================================
IF @PARM_ReportingPeriod = 'PERIOD'
BEGIN
	SELECT	DISTINCT period_no AS AccountingPeriodNo
			, 'Period ' + CONVERT(VARCHAR(2), period_no) AS PeriodFrequency
	FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
	WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_ReportingCurrentYear
	ORDER BY period_no
END
IF @PARM_ReportingPeriod = 'QTR'
BEGIN
	SELECT	DISTINCT AccountingPeriodQuarter  AS AccountingPeriodNo
			, 'QTR ' + CONVERT(VARCHAR(2), AccountingPeriodQuarter) AS PeriodFrequency
	FROM
	(
		SELECT	CASE WHEN period_no IN (1, 2, 3) THEN 1
					WHEN period_no IN (4, 5, 6) THEN 2
					WHEN period_no IN (7, 8, 9) THEN 3
					WHEN period_no IN (10, 11, 12) THEN 4 END AccountingPeriodQuarter
		FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
		WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_ReportingCurrentYear
	) Q
	ORDER BY AccountingPeriodQuarter
END
IF @PARM_ReportingPeriod = 'YTD'
BEGIN
	SELECT	1 AS AccountingPeriodNo, 'YTD' AS PeriodFrequency
END
IF @PARM_ReportingPeriod = 'HALF_Yr'
BEGIN
	SELECT	1 AS AccountingPeriodNo, 'HALF Yr' AS PeriodFrequency
END
IF @PARM_ReportingPeriod = 'FULL_Yr'
BEGIN
	SELECT	1 AS AccountingPeriodNo, 'FULL Yr'AS PeriodFrequency
END
*/
SET @PARM_PeriodFrequencyNo = 1

--======================================================================================================
-- Create @PARM_START AND @PARM_STOP
--======================================================================================================
DECLARE @PARM_Year_START		DATETIME
DECLARE @PARM_Year_STOP		DATETIME
DECLARE @PARM_Current_START		DATETIME
DECLARE @PARM_Current_STOP		DATETIME
DECLARE @PARM_Previous_START	DATETIME
DECLARE @PARM_Previous_STOP		DATETIME

IF @PARM_ReportingPeriod = 'PERIOD'
BEGIN
	SET @PARM_Current_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear
									AND AccountingPeriodNumber = @PARM_PeriodFrequencyNo)

	SET @PARM_Current_STOP = (	SELECT MAX(AccountingPeriodStopDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear
									AND AccountingPeriodNumber = @PARM_PeriodFrequencyNo)

	SET @PARM_Previous_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear
									AND AccountingPeriodNumber = @PARM_PeriodFrequencyNo)

	SET @PARM_Previous_STOP = (	SELECT MAX(AccountingPeriodStopDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear 
									AND AccountingPeriodNumber = @PARM_PeriodFrequencyNo)
END
IF @PARM_ReportingPeriod = 'QTR'
BEGIN
	--SET @PARM_Current_START = (	SELECT MIN(AccountingPeriodStartDate)
	--							FROM MIS_Reports.dbo.Tableau_DimDate
	--							WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear
	--								AND AccountingPeriodQuarter = @PARM_PeriodFrequencyNo)

	SET @PARM_Current_START = (	SELECT MIN(period_start)
								FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
								WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_ReportingCurrentYear
									AND CASE WHEN period_no IN (1, 2, 3) THEN 1
											 WHEN period_no IN (4, 5, 6) THEN 2
											 WHEN period_no IN (7, 8, 9) THEN 3
											 WHEN period_no IN (10, 11, 12) THEN 4 END = @PARM_PeriodFrequencyNo)

	--SET @PARM_Current_STOP = (	SELECT MAX(AccountingPeriodStopDate)
	--							FROM MIS_Reports.dbo.Tableau_DimDate
	--							WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear
	--								AND AccountingPeriodQuarter = @PARM_PeriodFrequencyNo)

	SET @PARM_Current_STOP = (	SELECT MAX(period_stop)
								FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
								WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_ReportingCurrentYear
									AND CASE WHEN period_no IN (1, 2, 3) THEN 1
											 WHEN period_no IN (4, 5, 6) THEN 2
											 WHEN period_no IN (7, 8, 9) THEN 3
											 WHEN period_no IN (10, 11, 12) THEN 4 END = @PARM_PeriodFrequencyNo)

	--SET @PARM_Previous_START = (	SELECT MIN(AccountingPeriodStartDate)
	--							FROM MIS_Reports.dbo.Tableau_DimDate
	--							WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear
	--								AND AccountingPeriodQuarter = @PARM_PeriodFrequencyNo)

	SET @PARM_Previous_START = (	SELECT MIN(period_start)
								FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
								WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_ReportingPreviousYear
									AND CASE WHEN period_no IN (1, 2, 3) THEN 1
											 WHEN period_no IN (4, 5, 6) THEN 2
											 WHEN period_no IN (7, 8, 9) THEN 3
											 WHEN period_no IN (10, 11, 12) THEN 4 END = @PARM_PeriodFrequencyNo)

	--SET @PARM_Previous_STOP = (	SELECT MAX(AccountingPeriodStopDate)
	--							FROM MIS_Reports.dbo.Tableau_DimDate
	--							WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear 
	--								AND AccountingPeriodQuarter = @PARM_PeriodFrequencyNo)

	SET @PARM_Previous_STOP = (	SELECT MAX(period_stop)
								FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
								WHERE CONVERT(INT, RIGHT(period_name, 4)) = @PARM_ReportingPreviousYear
									AND CASE WHEN period_no IN (1, 2, 3) THEN 1
											 WHEN period_no IN (4, 5, 6) THEN 2
											 WHEN period_no IN (7, 8, 9) THEN 3
											 WHEN period_no IN (10, 11, 12) THEN 4 END = @PARM_PeriodFrequencyNo)

END
IF @PARM_ReportingPeriod = 'YTD'
BEGIN
	SET @PARM_Current_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear)
	SET @PARM_Current_STOP	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	SET @PARM_Previous_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear)

	SET @PARM_Previous_STOP = DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
END
IF @PARM_ReportingPeriod = 'HALF_Yr'
BEGIN
	SET @PARM_Current_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear)
	SET @PARM_Current_STOP	= (	SELECT MAX(AccountingPeriodStopDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear
									AND AccountingPeriodNumber = 6)

	SET @PARM_Previous_START = (SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear)
	SET @PARM_Previous_STOP	= (	SELECT MAX(AccountingPeriodStopDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear
									AND AccountingPeriodNumber = 6)
END
IF @PARM_ReportingPeriod = 'FULL_Yr'
BEGIN
	SET @PARM_Current_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear)
	SET @PARM_Current_STOP	= (	SELECT MAX(AccountingPeriodStopDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear)

	SET @PARM_Previous_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear)
	SET @PARM_Previous_STOP	= (	SELECT MAX(AccountingPeriodStopDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear)
END
--======================================================================================================

	SET @PARM_Year_START = (	SELECT MIN(AccountingPeriodStartDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingPreviousYear)
	SET @PARM_Year_STOP	= (	SELECT MAX(AccountingPeriodStopDate)
								FROM MIS_Reports.dbo.Tableau_DimDate
								WHERE AccountingPeriodYear = @PARM_ReportingCurrentYear)
--SELECT @PARM_Current_START, @PARM_Current_STOP, @PARM_Previous_START, @PARM_Previous_STOP
--select @PARM_Year_START, @PARM_Year_STOP

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_LY'))
DROP TABLE #TBL_LY;

CREATE TABLE #TBL_LY
(
	ReportingYear			INT
	, ReportingPeriod		VARCHAR(10)
	, Period				VARCHAR(10)
	, WO_No					VARCHAR(20)
	, Current_Service_Date	DATETIME
	, Company_No			VARCHAR(30)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(50)
	, New_Customer			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, RPR_Revenue			INT
	, WOL_Unit_Days			DEC(10,1)
	, Charge_Amount			INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TY'))
DROP TABLE #TBL_TY;

CREATE TABLE #TBL_TY
(
	ReportingYear			INT
	, ReportingPeriod		VARCHAR(10)
	, Period				VARCHAR(10)
	, WO_No					VARCHAR(20)
	, Current_Service_Date	DATETIME
	, Company_No			VARCHAR(30)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(50)
	, New_Customer			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, RPR_Revenue			INT
	, WOL_Unit_Days			DEC(10,1)
	, Charge_Amount			INT
)

INSERT INTO #TBL_LY
	SELECT	D.AccountingPeriodYear	AS ReportingYear
			, @PARM_ReportingPeriod AS ReportingPeriod
			, CASE @PARM_ReportingPeriod
					WHEN 'PERIOD' THEN 'P' + CONVERT(VARCHAR(2), D.AccountingPeriodNumber) + '''' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'QTR' THEN 'Q' + CONVERT(VARCHAR(2), D.AccountingPeriodQuarter) + '''' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'YTD' THEN 'YTD' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'HALF_Yr' THEN 'HYr' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'FULL_Yr' THEN 'Yr' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2)) END AS Period
			, X.WO_No
			, X.Current_Service_Date
			, X.Company_No
			, X.Company_Name
			, X.Customer_No
			, X.Customer_Name
			, X.New_Customer
			, X.WO_Status
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(X.WO_No, 1, 0)) AS RPR_Revenue
			, CONVERT(DEC(10,1), CASE WHEN X.WO_Status = 'LOST' THEN 0 ELSE WOL.WOL_Unit_Days END) AS WOL_Unit_Days
			, CONVERT(INT, CASE WHEN X.WO_Status = 'LOST' THEN 0 ELSE WOL.Charge_Amount	END)	 AS Charge_Amount
	FROM
	(
		SELECT	WOH.No_					AS WO_No
				, S.Service_Start_Date	AS Current_Service_Date
				, C.[Company No_]		AS Company_No
				, C.[Company Name]		AS Company_Name
				, WOH.[Customer No_]	AS Customer_No
				, C.Name				AS Customer_Name
				, WOH.[New Customer]	AS New_Customer
				, S.WO_Status			AS WO_Status
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		WHERE S.Service_Start_Date >= @PARM_Previous_START AND s.Service_End_Date <= @PARM_Previous_STOP
			AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'COVID')
			AND S.WO_Status NOT IN ('CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED')
			AND C.[Company No_] NOT IN ('100000', '100001', '100010')
			--AND C.[Company No_] =  '111248'
	) X
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = X.Current_Service_Date
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(INT, SUM(Charge_Amount)) AS Charge_Amount
						, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
						--, Average_Charge_Amount
				FROM
				(
					SELECT	WOL.[Work Order No_] AS WO_No
							, WOL.Type
							, WOL.No_
							, COALESCE(WOL.Amount, 0)	AS Charge_Amount
							, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
												ELSE WOL.[No_ Completed] END 
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_Unit_Days
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
					WHERE WOL.Type = 'CHARGE'
						AND (CHARINDEX('DAY', WOL.No_) > 0
							OR CHARINDEX('XRAY', WOL.No_) > 0
							OR CHARINDEX('TECH FEE', WOL.No_) > 0)
						AND WOL.[Billing Option] <> 'CANCELLED'
				) T
				GROUP BY T.WO_No
			) WOL ON WOL.WO_No = X.WO_No

INSERT INTO #TBL_TY
	SELECT	D.AccountingPeriodYear	AS ReportingYear
			, @PARM_ReportingPeriod AS ReportingPeriod
			, CASE @PARM_ReportingPeriod
					WHEN 'PERIOD' THEN 'P' + CONVERT(VARCHAR(2), D.AccountingPeriodNumber) + '''' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'QTR' THEN 'Q' + CONVERT(VARCHAR(2), D.AccountingPeriodQuarter) + '''' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'YTD' THEN 'YTD' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'HALF_Yr' THEN 'HYr' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2))
					WHEN 'FULL_Yr' THEN 'Yr' + CONVERT(VARCHAR(2), RIGHT(D.AccountingPeriodYear, 2)) END AS Period
			, X.WO_No
			, X.Current_Service_Date
			, X.Company_No
			, X.Company_Name
			, X.Customer_No
			, X.Customer_Name
			, X.New_Customer
			, CASE WHEN X.WO_Status <> 'LOST' THEN 'CLOSED' ELSE 'LOST' END AS WO_Status
			, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(X.WO_No, 1, 0)) AS RPR_Revenue
			, CONVERT(DEC(10,1), CASE WHEN X.WO_Status = 'LOST' THEN 0 ELSE WOL.WOL_Unit_Days END) AS WOL_Unit_Days
			, CONVERT(INT, CASE WHEN X.WO_Status = 'LOST' THEN 0 ELSE WOL.Charge_Amount	END)	 AS Charge_Amount
	FROM
	(
		SELECT	WOH.No_					AS WO_No
				, S.Service_Start_Date	AS Current_Service_Date
				, C.[Company No_]		AS Company_No
				, C.[Company Name]		AS Company_Name
				, WOH.[Customer No_]	AS Customer_No
				, C.Name				AS Customer_Name
				, WOH.[New Customer]	AS New_Customer
				, S.WO_Status			AS WO_Status
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		WHERE S.Service_Start_Date >= @PARM_Current_START AND s.Service_End_Date <= @PARM_Current_STOP
			AND WOH.service_type IN ('AUDIO', 'COTTON DUST', 'COVID')
			AND S.WO_Status NOT IN ('CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED')
			AND C.[Company No_] NOT IN ('100000', '100001', '100010')
			--AND C.[Company No_] =  '111248'
	) X
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = X.Current_Service_Date
		-- WOL_OHS_Days & WOL_Unit_Days
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, CONVERT(INT, SUM(Charge_Amount)) AS Charge_Amount
						, CONVERT(DEC(10,1), SUM(WOL_Unit_Days))	AS WOL_Unit_Days
						--, Average_Charge_Amount
				FROM
				(
					SELECT	WOL.[Work Order No_] AS WO_No
							, COALESCE(WOL.Amount, 0)	AS Charge_Amount
							, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
												ELSE WOL.[No_ Completed] END 
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_Unit_Days
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
					WHERE WOL.Type = 'CHARGE'
						AND (CHARINDEX('DAY', WOL.No_) > 0
							OR CHARINDEX('XRAY', WOL.No_) > 0
							OR CHARINDEX('TECH FEE', WOL.No_) > 0)
						AND WOL.[Billing Option] <> 'CANCELLED'
				) T
				GROUP BY T.WO_No
			) WOL ON WOL.WO_No = X.WO_No

--select * from #TBL_tY where wo_status = 'closed'

		--select * from #TBL_LY where Customer_No = '269816'
		--select * from #TBL_TY where Customer_No = '204388'

--==================================================================================================================================
--  Report Query
--==================================================================================================================================
DECLARE @PARM_MCPI	DEC(10,4)
SET @PARM_MCPI = .03

SELECT *
		, CASE WHEN	MCPI < 0 THEN 1 ELSE 0 END AS MCPI_NEG_CT
		, CONVERT(DEC(10,2), ROUND(CASE WHEN MCPI < 0 THEN (TY_Daily_Charge_Amount * LY_WOL_Unit_Days) - (LY_Daily_Charge_Amount * LY_WOL_Unit_Days) ELSE 0 END, 2)) AS MCPI_NEG_Charges

		, CASE WHEN	MCPI = 0 AND LY_Service_Period IS NOT NULL AND TY_Service_Period IS NOT NULL THEN 1 ELSE 0 END AS MCPI_No_Charges_Inc_CT
		, CASE WHEN MCPI > 0 AND MCPI < .01 THEN 1 ELSE 0 END AS MCPI_0_To_1_CT
		, CASE WHEN MCPI >= .01 AND MCPI < .02 THEN 1 ELSE 0 END AS MCPI_1_To_2_CT
		, CASE WHEN MCPI >= .02 AND MCPI < .03 THEN 1 ELSE 0 END AS MCPI_2_To_3_CT
		, CASE WHEN MCPI >= .03 AND MCPI < .04 THEN 1 ELSE 0 END AS MCPI_3_To_4_CT
		, CASE WHEN MCPI >= .04 AND MCPI < .05 THEN 1 ELSE 0 END AS MCPI_4_To_5_CT
		, CASE WHEN MCPI >= .05 AND MCPI < .06 THEN 1 ELSE 0 END AS MCPI_5_To_6_CT
		, CASE WHEN MCPI >= .06 AND MCPI < .07 THEN 1 ELSE 0 END AS MCPI_6_To_7_CT
		, CASE WHEN MCPI >= .07 AND MCPI < .08 THEN 1 ELSE 0 END AS MCPI_7_To_8_CT
		, CASE WHEN MCPI >= .08 AND MCPI < .09 THEN 1 ELSE 0 END AS MCPI_8_To_9_CT
		, CASE WHEN MCPI >= .09 AND MCPI < .10 THEN 1 ELSE 0 END AS MCPI_9_To_10_CT
		, CASE WHEN MCPI >= .10 THEN 1 ELSE 0 END AS MCPI_10_To_100_CT

		, CONVERT(DEC(10,2), ROUND(CASE WHEN LY_Service_Period IS NOT NULL AND LY_Daily_Charge_Amount > 0 AND TY_Service_Period IS NOT NULL AND TY_Daily_Charge_Amount > 0 AND MCPI >= 0 THEN
										CASE WHEN TY_WOL_Unit_Days > LY_WOL_Unit_Days THEN LY_WOL_Unit_Days ELSE TY_WOL_Unit_Days END
												* CASE	WHEN MCPI <= @PARM_MCPI 
														THEN MCPI * LY_Daily_Charge_Amount
														ELSE @PARM_MCPI * LY_Daily_Charge_Amount END ELSE 0 END, 2)) AS MCPI_Charges_Inc

		, CONVERT(DEC(10,2), ROUND(CASE WHEN LY_Service_Period IS NOT NULL AND LY_Daily_Charge_Amount > 0 AND TY_Service_Period IS NOT NULL AND TY_Daily_Charge_Amount > 0 THEN
				CASE WHEN  TY_WOL_Unit_Days = LY_WOL_Unit_Days THEN TY_WOL_Unit_Days ELSE LY_WOL_Unit_Days END
						* CASE	WHEN MCPI > @PARM_MCPI 
							THEN LY_Daily_Charge_Amount * (MCPI - @PARM_MCPI)
							ELSE 0 END ELSE 0 END, 2)) AS MCPI_Revenue_Xtra

		, CASE WHEN TY_WOL_Unit_Days > LY_WOL_Unit_Days AND LY_Service_Period IS NOT NULL AND TY_Service_Period IS NOT NULL THEN 1 ELSE 0 END AS Unit_Days_Inc_CT
		, CONVERT(DEC(10,2), ROUND(CASE WHEN TY_WOL_Unit_Days > LY_WOL_Unit_Days AND LY_Service_Period IS NOT NULL AND TY_Service_Period IS NOT NULL 
								THEN (TY_Daily_Charge_Amount * (TY_WOL_Unit_Days - LY_WOL_Unit_Days)) ELSE 0 END, 2)) AS Unit_Days_Inc_Charges

		, CASE WHEN TY_WOL_Unit_Days < LY_WOL_Unit_Days AND LY_Service_Period IS NOT NULL AND TY_Service_Period IS NOT NULL THEN 1 ELSE 0 END AS Unit_Days_Dec_CT
		, CONVERT(DEC(10,2), ROUND(CASE WHEN TY_WOL_Unit_Days < LY_WOL_Unit_Days AND LY_Service_Period IS NOT NULL AND TY_Service_Period IS NOT NULL 
								THEN (TY_Daily_Charge_Amount * (TY_WOL_Unit_Days - LY_WOL_Unit_Days)) ELSE 0 END, 2)) AS Unit_Days_Dec_Charges
FROM
(
	SELECT	TY_ReportingYear
			, LY_ReportingYear
			, TY_ReportingPeriod
			, LY_ReportingPeriod
			, TY_Period
			, LY_Period
			, LY_Service_Period
			, TY_Service_Period
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name

			, LY_NEW_RPR_Revenue
			, LY_EXISTING_RPR_Revenue
			, LY_LOST_RPR_Revenue
			, LY_CLOSED_RPR_Revenue
			, LY_Charge_Amount
			, LY_Daily_Charge_Amount
			, LY_WOL_Unit_Days

			, TY_NEW_RPR_Revenue
			, TY_EXISTING_RPR_Revenue
			, TY_LOST_RPR_Revenue
			, TY_CLOSED_RPR_Revenue
			, TY_Charge_Amount
			, TY_Daily_Charge_Amount
			, TY_WOL_Unit_Days
			, TY_NEW_WOL_Unit_Days
		
			, RPR_Revenue_Diff_Period
			, Unit_Days_Diff_Period

			, Existing_RPR_Revenue_LY_NOT_TY
			, Existing_RPR_Unit_Days_LY_NOT_TY
			, Existing_RPR_Revenue_TY_NOT_LY
			, Existing_RPR_Unit_Days_TY_NOT_LY
			, Existing_RPR_Revenue_Both_Periods
			, Existing_RPR_Unit_Days_Both_Periods
			, CONVERT(DEC(10,4), ROUND(CASE	WHEN LY_Service_Period IS NOT NULL AND LY_Daily_Charge_Amount > 0 AND TY_Service_Period IS NOT NULL AND TY_Daily_Charge_Amount > 0 
											THEN (TY_Daily_Charge_Amount / LY_Daily_Charge_Amount) - 1
											ELSE 0 END, 4)) AS MCPI

	FROM
	(
		SELECT	(SELECT DISTINCT ReportingYear FROM #TBL_TY) AS TY_ReportingYear
				, (SELECT DISTINCT ReportingYear FROM #TBL_LY) AS LY_ReportingYear
				, (SELECT DISTINCT ReportingPeriod FROM #TBL_TY) AS TY_ReportingPeriod
				, (SELECT DISTINCT ReportingPeriod FROM #TBL_LY) AS LY_ReportingPeriod
				, (SELECT DISTINCT Period FROM #TBL_TY) AS TY_Period
				, (SELECT DISTINCT Period FROM #TBL_LY) AS LY_Period
				, LY_Service_Period
				, TY_Service_Period
				, Company_No
				, Company_Name
				, Customer_No
				, Customer_Name

				, SUM(COALESCE([LYNEW], 0))			AS LY_NEW_RPR_Revenue
				, SUM(COALESCE([LYEXISTING], 0))	AS LY_EXISTING_RPR_Revenue
				, SUM(COALESCE([LYLOST], 0))		AS LY_LOST_RPR_Revenue
				, SUM(COALESCE([LYCLOSED], 0))		AS LY_CLOSED_RPR_Revenue
				, SUM(LY_Charge_Amount)				AS LY_Charge_Amount
				, SUM(LY_WOL_Unit_Days)				AS LY_WOL_Unit_Days
				, CONVERT(DEC(10,2), CASE WHEN SUM(LY_Charge_Amount) = 0 OR SUM(LY_WOL_Unit_Days) = 0 THEN 0 ELSE SUM(LY_Charge_Amount) / SUM(LY_WOL_Unit_Days) END) AS LY_Daily_Charge_Amount

				, SUM(COALESCE([TYNEW], 0))			AS TY_NEW_RPR_Revenue
				, SUM(COALESCE([TYEXISTING], 0))	AS TY_EXISTING_RPR_Revenue
				, SUM(COALESCE([TYLOST], 0))		AS TY_LOST_RPR_Revenue
				, SUM(COALESCE([TYCLOSED], 0))		AS TY_CLOSED_RPR_Revenue
				, SUM(TY_Charge_Amount)				AS TY_Charge_Amount
				, SUM(TY_WOL_Unit_Days)				AS TY_WOL_Unit_Days
				, CONVERT(DEC(10,1), CASE WHEN SUM(COALESCE([TYNEW], 0)) > 0 THEN SUM(TY_WOL_Unit_Days) ELSE 0 END) AS TY_NEW_WOL_Unit_Days
				, CONVERT(DEC(10,2), CASE WHEN SUM(TY_Charge_Amount) = 0 OR SUM(TY_WOL_Unit_Days) = 0 THEN 0 ELSE SUM(TY_Charge_Amount) / SUM(TY_WOL_Unit_Days) END) AS TY_Daily_Charge_Amount

				, SUM(CASE WHEN TY_Service_Period IS NULL THEN [LYCLOSED] ELSE 0 END) AS RPR_Revenue_Diff_Period
				, SUM(CASE WHEN TY_Service_Period IS NULL THEN LY_WOL_Unit_Days ELSE 0 END) AS Unit_Days_Diff_Period

				, SUM(CASE WHEN COALESCE([TYEXISTING], 0) = 0 THEN COALESCE([LYCLOSED], 0) ELSE 0 END)				AS Existing_RPR_Revenue_LY_NOT_TY
				, SUM(CASE WHEN COALESCE(TY_WOL_Unit_Days, 0) = 0 THEN COALESCE(LY_WOL_Unit_Days, 0) ELSE 0 END)	AS Existing_RPR_Unit_Days_LY_NOT_TY
				, SUM(CASE WHEN COALESCE([LYCLOSED], 0) = 0 THEN COALESCE([TYEXISTING], 0) ELSE 0 END)				AS Existing_RPR_Revenue_TY_NOT_LY
				, SUM(CASE WHEN COALESCE(LY_WOL_Unit_Days, 0) = 0 THEN COALESCE(TY_WOL_Unit_Days, 0) ELSE 0 END)	AS Existing_RPR_Unit_Days_TY_NOT_LY
				, SUM(CASE WHEN COALESCE([LYCLOSED], 0) > 0 AND COALESCE([TYEXISTING], 0) > 0 THEN COALESCE([TYEXISTING], 0) ELSE 0 END)				AS Existing_RPR_Revenue_Both_Periods
				, SUM(CASE WHEN COALESCE(LY_WOL_Unit_Days, 0) > 0 AND COALESCE(TY_WOL_Unit_Days, 0) > 0 THEN COALESCE(TY_WOL_Unit_Days, 0) ELSE 0 END)	AS Existing_RPR_Unit_Days_Both_Periods
		FROM
		(
			SELECT	LY.Period	AS LY_Service_Period
					, TY.Period AS TY_Service_Period
					, COALESCE(TY.Company_No, LY.Company_No)		AS Company_No
					, COALESCE(TY.Company_Name, LY.Company_Name)	AS Company_Name
					, COALESCE(TY.Customer_No, LY.Customer_No)		AS Customer_No
					, COALESCE(TY.Customer_Name, LY.Customer_Name)	AS Customer_Name
					, COALESCE('LY'+ TY.New_Customer, 'LY'+ LY.New_Customer)	AS LY_New_Customer
					, 'TY'+ COALESCE(TY.New_Customer, 'TY'+ LY.New_Customer)	AS TY_New_Customer
					, 'LY'+ COALESCE(TY.WO_Status, LY.WO_Status)	AS LY_WO_Status
					, 'TY'+ COALESCE(TY.WO_Status, LY.WO_Status)	AS TY_WO_Status

					, CASE WHEN COALESCE(TY.WO_Status, LY.WO_Status) = 'LOST' THEN 0 ELSE COALESCE(SUM(LY.RPR_Revenue), 0) END	AS LY_New_Customer_RPR_Revenue									  
					, COALESCE(SUM(LY.RPR_Revenue), 0)					AS LY_RPR_Revenue
		
					, CASE WHEN COALESCE(TY.WO_Status, LY.WO_Status) = 'LOST' THEN 0 ELSE COALESCE(SUM(LY.WOL_Unit_Days), 0) END AS LY_WOL_Unit_Days		
					, CASE WHEN COALESCE(TY.WO_Status, LY.WO_Status) = 'LOST' THEN 0 ELSE COALESCE(SUM(LY.Charge_Amount), 0) END AS LY_Charge_Amount

					, CASE WHEN COALESCE(TY.WO_Status, LY.WO_Status) = 'LOST' THEN 0 ELSE COALESCE(SUM(TY.RPR_Revenue), 0) END	AS TY_New_Customer_RPR_Revenue									  
					, COALESCE(SUM(TY.RPR_Revenue), 0)					AS TY_RPR_Revenue									  
		
					, CASE WHEN COALESCE(TY.WO_Status, LY.WO_Status) = 'LOST' THEN 0 ELSE COALESCE(SUM(TY.WOL_Unit_Days), 0) END AS TY_WOL_Unit_Days		
					, CASE WHEN COALESCE(TY.WO_Status, LY.WO_Status) = 'LOST' THEN 0 ELSE COALESCE(SUM(TY.Charge_Amount), 0) END AS TY_Charge_Amount
			FROM
			(
				SELECT	Period
						, Company_No			
						, Company_Name			
						, Customer_No			
						, Customer_Name			
						, New_Customer			
						, WO_Status				
						, SUM(RPR_Revenue)		AS RPR_Revenue	
						, SUM(WOL_Unit_Days)	AS WOL_Unit_Days		
						, SUM(Charge_Amount)	AS Charge_Amount
				FROM #TBL_LY 
				GROUP BY Period
						, Company_No			
						, Company_Name			
						, Customer_No			
						, Customer_Name			
						, New_Customer			
						, WO_Status
			) LY
				FULL OUTER JOIN
					(
						SELECT	Period
								, Company_No			
								, Company_Name			
								, Customer_No			
								, Customer_Name			
								, New_Customer			
								, WO_Status				
								, SUM(RPR_Revenue)		AS 	RPR_Revenue	
								, SUM(CASE WHEN New_Customer = 'NEW' THEN WOL_Unit_Days ELSE 0 END)			AS NEW_WOL_Unit_Days		
								, SUM(CASE WHEN New_Customer = 'EXISTING' THEN WOL_Unit_Days ELSE 0 END)	AS EXISTING_WOL_Unit_Days		
								, SUM(Charge_Amount)	AS Charge_Amount
						FROM #TBL_TY 
						GROUP BY Period
								, Company_No			
								, Company_Name			
								, Customer_No			
								, Customer_Name			
								, New_Customer			
								, WO_Status
					) TY ON TY.Customer_No = LY.Customer_No
						AND TY.WO_Status = LY.WO_Status
				GROUP BY LY.Period
						, TY.Period
						, COALESCE(TY.Company_No, LY.Company_No)			
						, COALESCE(TY.Company_Name, LY.Company_Name)		
						, COALESCE(TY.Customer_No, LY.Customer_No)			
						, COALESCE(TY.Customer_Name, LY.Customer_Name)		
						, COALESCE(TY.New_Customer, LY.New_Customer)
						, COALESCE(TY.WO_Status, LY.WO_Status)		
						, COALESCE('LY'+ TY.WO_Status, 'LY'+ LY.WO_Status)				
						, COALESCE('TY'+ TY.WO_Status, 'TY'+ LY.WO_Status)
						, COALESCE('LY'+ TY.New_Customer, 'LY'+ LY.New_Customer)
						, COALESCE('TY'+ TY.New_Customer, 'TY'+ LY.New_Customer)				
		) Z
			PIVOT (SUM(LY_RPR_Revenue) FOR LY_WO_Status IN ([LYLOST], [LYCLOSED])) P
			PIVOT (SUM(TY_RPR_Revenue) FOR TY_WO_Status IN ([TYLOST], [TYCLOSED])) P1
			PIVOT (SUM(LY_New_Customer_RPR_Revenue) FOR LY_New_Customer IN ([LYNEW], [LYEXISTING])) P2
			PIVOT (SUM(TY_New_Customer_RPR_Revenue) FOR TY_New_Customer IN ([TYNEW], [TYEXISTING])) P3
		GROUP BY LY_Service_Period
				, TY_Service_Period
				, Company_No
				, Company_Name
				, Customer_No
				, Customer_Name
	) X
	--where Customer_No = '160813'
) X1
WHERE TY_NEW_RPR_Revenue > 0
	AND TY_EXISTING_RPR_Revenue > 0
