DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_state	VARCHAR(10)

SET @PARM_START	= '1/2/2022'
SET @PARM_STOP	= '12/31/2022'
SET @PARM_state	= ' ALL'

/*
SELECT	T.service_type
		, T.service_date   
		, DATEPART(d, T.service_date)		AS service_day
		, MONTH(T.service_date)				AS service_month
		, DATENAME(month, T.service_date)	AS service_month_name
		, T.service_state
		, dbo.uf_NAV_AccountingPeriodYear(T.service_date) AS service_year
		, revenue_status
		--, RPR_revenue
		, invoice_revenue
		, WO_No
		, Comp_no
		, new_customer
		, region_no
		, region_name
		, region_type
FROM
(
	SELECT	WOH.No_ AS WO_No
			, WOH.service_type AS service_type
			, COALESCE(NULLIF(WOH.[Service End Date], CONVERT(DATETIME, '1753-01-01')), WOH.[Service Start Date]) AS service_date 
			, WOH.[Service State] AS service_state
			, CASE WHEN (WOH.Lost <> 0) THEN 'LOST'
				WHEN (WOH.Closed <> 0) THEN 'ACTUAL'
				WHEN (WOH.Invoiced <> 0) THEN 'SERVICED'
				WHEN (WOH.Cancelled <> 0) THEN 'CANCELLED'
				WHEN (WOH.Serviced <> 0) OR (WOH.Reported <> 0) OR (WOH.CDT_done <> 0) THEN 'SERVICED'
				WHEN (WOH.Verbal <> 0) OR (WOH.Booked <> 0) /*OR (WOH.Communicated <> 0)*/ THEN 'SCHEDULED' ELSE 'OPEN' END AS revenue_status
			, C.[Company No_]		AS  Comp_no
			, C.[Company Name]		AS Company
			, WOH.[New Customer]	AS new_customer
			, WOH.[Service State]	AS [State]
			, R.region_no			AS region_no
			, R.name				AS region_name
			, R.type				AS region_type
			--, dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
			, dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 0, 1) AS invoice_revenue
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		LEFT OUTER JOIN EXAM_PROD.dbo.Examinetics$region_mgmt R ON R.region_no = WOH.region_no
	WHERE (@PARM_state = 'ALL' OR WOH.[Service State] = @PARM_state)
		AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
) T
WHERE revenue_status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND service_date BETWEEN @PARM_START AND @PARM_STOP
	AND invoice_revenue > 0
ORDER BY service_state
*/

SELECT	WOH.service_type			AS Service_Type
		, D.AccountingPeriodNumber	AS Period_No
		, D.EnglishMonthName		AS Service_Month
		, WOH.[Service State]		AS Service_State
		, D.AccountingPeriodYear	AS Service_Year
		, SUM(SIL.Amount)			AS Amount
		, SUM(SIL.[Amount Including VAT]) - SUM(SIL.Amount) AS Tax 
		, SUM(SIL.[Amount Including VAT])	AS AmountIncVAT
FROM dbo.[Examinetics$Sales Invoice Header] SIH
	INNER JOIN dbo.[Examinetics$Sales Invoice Line] SIL ON SIL.[Document No_] = SIH.No_
	INNER JOIN dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		ON WOH.No_ = SIH.[Work Order No_]
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = SIH.[Posting Date]
WHERE SIH.[Posting Date] BETWEEN @PARM_START AND @PARM_STOP
	AND (@PARM_State = ' ALL' OR WOH.[Service State] = @PARM_State)
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
GROUP BY WOH.service_type		
		 , D.AccountingPeriodNumber
		 , D.EnglishMonthName	
		 , WOH.[Service State]	
		 , D.AccountingPeriodYear
--HAVING SUM(SIL.[Amount Including VAT]) > 0