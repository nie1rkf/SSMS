
DECLARE	@PARM_YEAR		INT
DECLARE @PARM_SERVICES	VARCHAR(20)

SET @PARM_YEAR = 2014
SET @PARM_SERVICES	= 'ALL'


DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_START = (SELECT period_start
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR
					AND period_no = 1)

SET @PARM_STOP = (SELECT period_stop
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR
						AND period_no = 12)

DECLARE @TBL_TEMP TABLE
(
	plan_value			VARCHAR(20)
	, service_type		VARCHAR(20)
	, service_sort		INT
	, service_year		INT
	, service_period	INT
	, WO_revenue_status	VARCHAR(20)
	, new_customer		VARCHAR(20)
	, UNIT_days			DEC(10,2)
	, OHS_days			DEC(10,2)
	, UNIT_FULL_DAY		INT
	, UNIT_HALF_DAY		INT
	, RPR_revenue		DEC(10,2)
)

-- 20 to 25 seconds with new RPR Revenue calculations and eliminating the dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR') function
INSERT INTO @TBL_TEMP				
	SELECT	plan_value				AS plan_value		
			, service_type			AS service_type
			, service_sort			AS service_sort
			, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END AS service_year
			, service_period		AS service_period
			--, CASE WHEN WO_revenue_status <> 'OPEN' THEN 'ACTUAL' ELSE WO_revenue_status END AS WO_revenue_status
			, 'ACTUAL'				AS WO_revenue_status
			, new_customer			AS new_customer
			, SUM(UNIT_days)		AS UNIT_days
			, SUM(OHS_days)			AS OHS_days
			, SUM(UNIT_FULL_DAY)	AS UNIT_FULL_DAY
			, SUM(UNIT_HALF_DAY)	AS UNIT_HALF_DAY
			--, SUM(RPR_revenue)	AS RPR_revenue
			, SUM(RPR_Amount)		AS RPR_revenue
	FROM
	(
		SELECT	'Revenue' AS plan_value
				, WOH.service_type
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type = 'MMP' THEN 200
					WHEN WOH.service_type = 'NESS' THEN 300
					WHEN WOH.service_type = 'PROSVCS' THEN 1000
					WHEN WOH.service_type = 'DATASVCS' THEN 2000
					WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
				, (SELECT TOP (1) CONVERT(INT, RIGHT(Name, 2))
					FROM dbo.[Examinetics$Accounting Period]
					WHERE [Starting Date] <= COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])
					ORDER BY [Starting Date] DESC) AS service_period
				, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS service_date
				, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
					WHEN WOH.Closed <> 0 THEN 'ACTUAL'
					WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
					WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
					WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
					WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
					WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
				/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
					WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
					ELSE 'OPEN' END AS WO_revenue_status
				, WOH.[New Customer] AS new_customer
				, WOH.No_ AS WO_No
				, COALESCE(B.UNIT_days, 0) AS UNIT_days
				--, COALESCE(dbo.uf_NAV_WOL_TotalDayRates(WOH.No_), 0) AS UNIT_days_OLD
				, CONVERT(DEC(10,2), COALESCE(C.Base_Techs, 0) + COALESCE(D.Extra_Techs, 0)) AS OHS_days
				, COALESCE(C.UNIT_FULL_DAY, 0) AS UNIT_FULL_DAY
				, COALESCE(C.UNIT_HALF_DAY, 0) AS UNIT_HALF_DAY
				--, dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS OHS_days_OLD
				--, dbo.uf_NAV_WOL_TotalOHSReq(WOH.No_) AS OHS_days
				--, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				--	THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
				--	ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN COALESCE(RPR1.RPR_Amount, 0) 
					ELSE COALESCE(RPR2.RPR_Amount, 0)  END AS RPR_Amount
		FROM dbo.[Examinetics$Work Order Header] WOH
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, SUM(UNIT_days) AS UNIT_days
					FROM
					(					
						SELECT	WOL.[Work Order No_] AS WO_No
								, WOL.No_	AS LINE_No
								, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_])) * CASE WHEN CHARINDEX('DAY-', WOL.No_) = 1 THEN 1 ELSE .5 END AS UNIT_days
						FROM dbo.[Examinetics$Work Order Line] WOL
						WHERE Type = 'CHARGE'
							AND (CHARINDEX('DAY-', WOL.No_) = 1 OR CHARINDEX('HDAY-', WOL.No_) = 1)
						GROUP BY [Work Order No_]
								, No_
					) A 
					GROUP BY WO_No
				) B ON B.WO_No = WOH.No_

			LEFT OUTER JOIN
				( 
					SELECT	WO_No
							, SUM(Base_Techs) AS Base_Techs
							, SUM(UNIT_FULL_DAY) AS UNIT_FULL_DAY
							, SUM(UNIT_HALF_DAY) AS UNIT_HALF_DAY
					FROM
					(
						SELECT	WOL.[Work Order No_]	AS WO_No
								, CHG.OHS_day 
									* MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal(WOL.[Work Order No_], WOL.[Line No_]) 
									* CASE WHEN CHARINDEX('DAY-', WOL.No_) = 1 THEN 1 ELSE .5 END	AS Base_Techs -- dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) 
								--, MAX(CHG.OHS_day)												AS Base_Techs -- dbo.uf_NAV_WOL_TotalOHSReq(WOH.No_) 
								, CASE WHEN CHARINDEX('DAY-', WOL.No_) = 1	THEN 1 ELSE 0 END AS UNIT_FULL_DAY
								, CASE WHEN CHARINDEX('HDAY-', WOL.No_) = 1 THEN 1 ELSE 0 END AS UNIT_HALF_DAY
						FROM dbo.[Examinetics$Work Order Line] WOL 
							INNER JOIN dbo.[Examinetics$Charge Code] CHG ON CHG.Code = WOL.No_
						WHERE WOL.Type = 'CHARGE'
							AND (CHARINDEX('DAY-', WOL.No_) = 1 OR CHARINDEX('HDAY-', WOL.No_) = 1)
							AND CHG.OHS_day > 0
					) R
					GROUP BY WO_No
				) C ON C.WO_No = WOH.No_
			
			LEFT OUTER JOIN
				( 
					SELECT	WOL.[Work Order No_] AS WO_No
							, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal(WOL.[Work Order No_], CHG.OHS_day * WOL.[Line No_])) AS Extra_Techs
					FROM dbo.[Examinetics$Work Order Line] WOL
						INNER JOIN dbo.[Examinetics$Charge Code] CHG ON CHG.Code = WOL.No_
					WHERE WOL.Type = 'CHARGE'
						AND CHARINDEX('TECH FEE', WOL.No_) = 1
						AND CHG.OHS_day > 0
					GROUP BY WOL.[Work Order No_]
				) D ON D.WO_No = WOH.No_
				
			-- New RPR_Revenue Calculations
			LEFT OUTER JOIN 
				(
					SELECT	WO_No
							, SUM(RPR_Amount) AS RPR_Amount
					FROM
					(
						SELECT	[Work Order No_] AS WO_No
								, Amount AS RPR_Amount
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Invoice No_] <> ''
							AND NOT (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
								OR ([Type] = 'TEST' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
											
						UNION ALL
						SELECT	[Work Order No_] AS WO_No
								, MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price AS RPR_Amount
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Billing Option] IN ('BILLABLE')
							AND [Invoice No_] = ''
							AND NOT (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
								OR ([Type] = 'TEST' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
					) T
						GROUP BY WO_No
				) RPR1 ON RPR1.WO_No = WOH.No_

			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, SUM(Amount) AS RPR_Amount
					FROM
					(
						SELECT	[Work Order No_] AS WO_No
								, Amount
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Invoice No_] <> ''

						UNION ALL
						SELECT	[Work Order No_] AS WO_No
								, MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price AS Amount
						FROM dbo.[Examinetics$Work Order Line]
						WHERE [Billing Option] IN ('BILLABLE')
							AND [Invoice No_] = '' -- only consider non-invoiced lines
					) A
					GROUP BY WO_No
				) RPR2 ON RPR2.WO_No = WOH.No_


			WHERE ('ALL' IN (@PARM_SERVICES) OR service_type IN (@PARM_SERVICES))
	) T
	WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
		AND WO_revenue_status NOT IN ('CANCELLED', 'LOST') --, 'VERBAL', 'REQUESTED')
	GROUP BY plan_value
			, service_type
			, service_sort
			, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END
			, service_period
			, new_customer

-- 2 to 4 seconds with new RPR Revenue calculations and eliminating the dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR') function
IF 'CLEARANCE' IN (@PARM_SERVICES) OR 'ALL' IN (@PARM_SERVICES)
BEGIN
	INSERT INTO @TBL_TEMP
		SELECT	plan_value
				, service_type
				, service_sort
				, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END AS service_year
				, service_period
				, CASE WHEN WO_revenue_status <> 'OPEN' THEN 'ACTUAL' ELSE WO_revenue_status END AS WO_revenue_status
				, new_customer		AS new_customer
				, 0					AS UNIT_days
				, 0					AS OHS_days
				, 0					AS FULL_DAY
				, 0					AS HALF_DAY
				, SUM(RPR_revenue)	AS RPR_revenue
		FROM
		(
			SELECT	'Revenue' AS plan_value
					, 'CLEARANCE' AS service_type
					, 400 AS service_sort
					, (SELECT TOP (1) CONVERT(INT, RIGHT(Name, 2))
						FROM dbo.[Examinetics$Accounting Period]
						WHERE [Starting Date] <= COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])
						ORDER BY [Starting Date] DESC) AS service_period
					, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS service_date
					, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
						WHEN WOH.Closed <> 0 THEN 'ACTUAL'
						WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
						WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
						WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
						WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
						WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
					/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
						WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
						ELSE 'OPEN' END AS WO_revenue_status
					, WOH.[New Customer] AS new_customer
					, COALESCE(RPR.RPR_Amount, 0) AS RPR_revenue
					--, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
			FROM dbo.[Examinetics$Work Order Header] WOH
				-- New RPR_Revenue Calculations
				LEFT OUTER JOIN 
					(
						SELECT	WO_No
								, SUM(RPR_Amount) AS RPR_Amount
						FROM
						(
							SELECT	[Work Order No_] AS WO_No
									, Amount AS RPR_Amount
							FROM dbo.[Examinetics$Work Order Line]
							WHERE [Invoice No_] <> ''
								AND (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
									OR ([Type] = 'TEST' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
											
							UNION ALL
							SELECT	[Work Order No_] AS WO_No
									, MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price AS RPR_Amount
							FROM dbo.[Examinetics$Work Order Line]
							WHERE [Billing Option] IN ('BILLABLE')
								AND [Invoice No_] = ''
								AND (([Type] = 'PANEL' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
									OR ([Type] = 'TEST' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
						) T
							GROUP BY WO_No
					) RPR ON RPR.WO_No = WOH.No_
			WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
		) WOClear
		WHERE service_date BETWEEN @PARM_START AND @PARM_STOP
			AND WO_revenue_status NOT IN ('CANCELLED', 'LOST') --, 'VERBAL', 'REQUESTED')
		GROUP BY plan_value
				, service_type
				, service_sort
				, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END
				, service_period
				, CASE WHEN WO_revenue_status <> 'OPEN' THEN 'ACTUAL' ELSE WO_revenue_status END
				, new_customer
END

INSERT INTO @TBL_TEMP
	SELECT	plan_value			
			, 'Total'				AS service_type		
			, 999					AS service_sort		
			, service_year		
			, service_period	
			, 'Total'				AS WO_revenue_status	
			, 'Total'				AS new_customer		
			, SUM(UNIT_days)		AS UNIT_days
			, SUM(OHS_days)			AS OHS_days
			, SUM(UNIT_FULL_DAY)	AS UNIT_FULL_DAY
			, SUM(UNIT_HALF_DAY)	AS UNIT_HALF_DAY
			, SUM(RPR_revenue)		AS RPR_revenue
	FROM @TBL_TEMP
	GROUP BY plan_value
			, service_year
			, service_period

SELECT * FROM @TBL_TEMP