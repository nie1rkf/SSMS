DECLARE	@PARM_StartDate	DATETIME
DECLARE	@PARM_StopDate	DATETIME
DECLARE	@PARM_Dataset	VARCHAR(20)

SET @PARM_StartDate	= '12/29/2013'
SET @PARM_StopDate	= '12/28/2014'
SET @PARM_Dataset	= '2014_PLAN'

------------------------------------------------------------------------
	SELECT	Period_No
			, ORG2_ID
			, ORG2_NAME
	INTO #TempTable
	FROM
	(
		SELECT	DISTINCT NUMBER AS Period_No
				, '102457' AS ORG2_ID
				, 'BNSF' AS ORG2_NAME
		FROM MASTER.dbo.spt_values

		UNION ALL
		SELECT	DISTINCT NUMBER AS Period_No
				, '100500' AS ORG2_ID
				, 'UP' AS ORG2_NAME
		FROM MASTER.dbo.spt_values

		UNION ALL
		SELECT	DISTINCT NUMBER Period_No
				, '110390' AS ORG2_ID
				, 'CSX' AS ORG2_NAME
		FROM MASTER.dbo.spt_values
	) T
	WHERE Period_No BETWEEN 1 AND 12

-- generate the Plan Results for Railroads
	SELECT	T.ORG2_ID
			, T.ORG2_NAME			AS Plan_Company
			, T.Period_No			AS Plan_Period
			, SUM(unit_days)		AS UNIT_Plan_Days 
			, SUM(OHS_days)			AS WOL_Plan_Days
			, SUM(revenue_target)	AS Plan_Revenue
	INTO #plan_RESULTS
	FROM #TempTable T
		LEFT OUTER JOIN dbo.NAV_Projected_WOs WO ON  WO.Period_Target = T.Period_No
												AND WO.company_no = T.ORG2_ID
	WHERE WO.dataset = @PARM_Dataset
	GROUP BY T.ORG2_ID
			, T.ORG2_NAME
			, T.Period_No
	ORDER BY T.ORG2_ID
			, T.ORG2_NAME
			, T.Period_No

-- generate the Booked Results for Railroads
SELECT	T.ORG2_ID
		, T.ORG2_NAME AS Booked_Company
		, T.Period_No AS Booked_Period
		, SUM(dbo.uf_NAV_WOL_TotalDayRates(NAV.WO_no))								AS UNIT_Booked_Days
		, SUM(dbo.uf_NAV_WOL_TotalOHSReq_Actual(NAV.WO_no))							AS WOL_Booked_Days
		, SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(NAV.WO_no, 'OPEN', NULL, 'NON'))	AS Booked_Revenue
INTO #booked_RESULTS
FROM #TempTable T
	LEFT JOIN dbo.uf_NAV_RPR_WOs(@PARM_StartDate,@PARM_StopDate) NAV ON	T.Period_No = dbo.uf_NAV_AccountingPeriodNo(NAV.service_date)
																	AND T.ORG2_ID = NAV.comp_no COLLATE Latin1_General_CI_AS
																	AND NAV.service_type = 'AUDIO'
																	AND NAV.revenue_status NOT IN ('OPEN','LOST', 'CANCELLED')
GROUP BY T.ORG2_ID
		, T.ORG2_NAME
		, T.Period_No
ORDER BY T.ORG2_ID
		, T.ORG2_NAME
		, T.Period_No

-- generate the Backlog Results for Railroads

SELECT	T.ORG2_ID
		, T.ORG2_NAME AS Backlog_Company
		, T.Period_No AS Backlog_Period
		, SUM(dbo.uf_NAV_WOL_TotalDayRates(NAV.WO_no))								AS UNIT_Backlog_Days
		, SUM(dbo.uf_NAV_WOL_TotalOHSReq_Actual(NAV.WO_no))							AS WOL_Backlog_Days
		, SUM(dbo.uf_NAV_WO_RPRRevenue_Clearance(NAV.WO_no, 'OPEN', NULL, 'NON'))	AS Backlog_Revenue
INTO #backlog_RESULTS
FROM #TempTable T
	LEFT JOIN dbo.uf_NAV_RPR_WOs(@PARM_StartDate,@PARM_StopDate) NAV ON	T.Period_No = dbo.uf_NAV_AccountingPeriodNo(NAV.service_date)
																	AND T.ORG2_ID = NAV.comp_no COLLATE Latin1_General_CI_AS
																	AND NAV.service_type = 'AUDIO'
																	AND NAV.revenue_status = 'OPEN'
GROUP BY T.ORG2_ID
		, T.ORG2_NAME
		, T.Period_No
ORDER BY T.ORG2_ID
		, T.ORG2_NAME
		, T.Period_No

-- generate the Delta Results for Railroads
SELECT	P.Plan_Company							AS Delta_Company
		, P.Plan_Period							AS Delta_Period
		, COALESCE(SUM(P.UNIT_Plan_Days),0)		AS UNIT_Budg_Days
		, COALESCE(SUM(P.WOL_Plan_Days),0)		AS WOL_Budg_Days
		, COALESCE(SUM(P.Plan_Revenue),0)		AS Budg_Revenue
		, COALESCE(SUM(R.UNIT_Booked_Days),0)	AS UNIT_Book_Days
		, COALESCE(SUM(R.WOL_Booked_Days),0)	AS WOL_Book_Days
		, COALESCE(SUM(R.Booked_Revenue),0)		AS Book_Revenue
		, COALESCE(SUM(B.UNIT_Backlog_Days),0)	AS UNIT_BL_Days
		, COALESCE(SUM(B.WOL_Backlog_Days),0)	AS WOL_BL_Days
		, COALESCE(SUM(B.Backlog_Revenue),0)	AS BL_Revenue
		, COALESCE(SUM(P.Plan_Revenue * -1),0)	+ (COALESCE(SUM(R.Booked_Revenue),0)	+ COALESCE(SUM(B.Backlog_Revenue),0))	AS Delta_Revenue
		, COALESCE(SUM(P.UNIT_Plan_Days * -1),0)+ (COALESCE(SUM(R.UNIT_Booked_Days),0)	+ COALESCE(SUM(B.UNIT_Backlog_Days),0))	AS UNIT_Delta_Days
		, COALESCE(SUM(P.WOL_Plan_Days * -1),0)	+ (COALESCE(SUM(R.WOL_Booked_Days),0)	+ COALESCE(SUM(B.WOL_Backlog_Days),0))	AS WOL_Delta_Days
INTO #delta_RESULTS
FROM	#plan_RESULTS P, #booked_RESULTS R, #backlog_RESULTS B
WHERE P.Plan_Period = R.Booked_Period
	AND P.Plan_Period = B.Backlog_Period
	AND P.Plan_Company = R.Booked_Company
	AND P.Plan_Company = B.Backlog_Company
GROUP BY P.Plan_Company
		, P.Plan_Period
ORDER BY P.Plan_Company
		, P.Plan_Period


--SELECT * FROM #TempTable
--SELECT * FROM #plan_RESULTS
--SELECT * FROM #booked_RESULTS
--SELECT * FROM #backlog_RESULTS
SELECT * FROM #delta_RESULTS

DROP TABLE	#TempTable
DROP TABLE	#plan_RESULTS
DROP TABLE	#booked_RESULTS
DROP TABLE	#backlog_RESULTS
DROP TABLE	#delta_RESULTS
