DECLARE @PARM_CLIENTID		VARCHAR(20)
DECLARE @PARM_YEAR1			INT
DECLARE @PARM_YEAR2			INT
DECLARE @PARM_SERVICE_TYPE	VARCHAR(20)

--SET @PARM_CLIENTID		= '111225'
SET @PARM_YEAR1			= 2013
SET @PARM_YEAR2			= 2014
SET @PARM_SERVICE_TYPE	= 'ALL'

DECLARE @TBL_TEMP TABLE
(
	Comp_no				VARCHAR(20)
	, Company			VARCHAR(30)
	, service_year		INT
	, service_sort		INT
	, service_type		VARCHAR(20)
	, WO_revenue_sort	INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)

DECLARE @TBL_FINAL TABLE
(
	Comp_no				VARCHAR(20)
	, Company			VARCHAR(30)
	, service_year		INT
	, service_sort		INT
	, service_type		VARCHAR(20)
	, WO_revenue_sort	INT
	, WO_revenue_status	VARCHAR(25)
	, RPR_revenue		DEC(30, 2)
)


DECLARE @PARM_START1	DATETIME
DECLARE @PARM_STOP1		DATETIME
DECLARE @PARM_START2	DATETIME
DECLARE @PARM_STOP2		DATETIME

-- Set date ranges for the years selected
SET @PARM_START1 = (SELECT period_start
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR1
					AND period_no = 1)

SET @PARM_STOP1 = (SELECT period_stop
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR1
						AND period_no = 12)

SET @PARM_START2 = (SELECT period_start
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR2
					AND period_no = 1)

SET @PARM_STOP2 = (SELECT period_stop
					FROM [MIS_Reports].[dbo].[uv_NAV_AccountingPeriods]
					WHERE RIGHT(period_name, 4) = @PARM_YEAR2
						AND period_no = 12)

--SELECT @PARM_START1, @PARM_STOP1, @PARM_START2, @PARM_STOP2

----------------------------------------------------------------------------------------------------------------------
--  First Year Selected
----------------------------------------------------------------------------------------------------------------------
INSERT INTO @TBL_TEMP
	SELECT	Comp_no			
			, Company
			, @PARM_YEAR1 AS service_year
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 9999 ELSE service_sort END AS service_sort
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 'ALL' ELSE service_type END AS service_type
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 1
					WHEN WO_revenue_status IN ('Open') THEN 2
					WHEN WO_revenue_status IN ('Lost') THEN 3 END AS WO_revenue_sort
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 'Actual' ELSE WO_revenue_status END AS WO_revenue_status
			, RPR_revenue
	FROM
	(
		SELECT	CON.[Company No_] AS Comp_no 
				, CON.[Company Name] AS Company
				, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS service_date
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])) AS service_period
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 200
					WHEN WOH.service_type = 'NESS' THEN 300
					WHEN WOH.service_type = 'CLEARANCE' THEN 400
					WHEN WOH.service_type = 'PROSVCS' THEN 1000
					WHEN WOH.service_type = 'DATASVCS' THEN 2000
					WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
				, WOH.service_type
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
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				, WOH.[Reason Code] AS reason_code
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
		WHERE (WOH.service_type IN (@PARM_SERVICE_TYPE) OR 'ALL' IN (@PARM_SERVICE_TYPE))
	) T
	WHERE (Comp_no = @PARM_CLIENTID OR (@PARM_CLIENTID IS NULL AND Comp_no NOT IN ('100000', '100001')))
		AND service_date BETWEEN @PARM_START1 AND @PARM_STOP1 
		AND WO_revenue_status IN ('Actual', 'Serviced', 'Scheduled')

----------------------------------------------------------------------------------------------------------------------
--  Current Year Selected
----------------------------------------------------------------------------------------------------------------------
	UNION ALL
	SELECT	Comp_no			
			, Company
			, @PARM_YEAR2 AS service_year
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 9999 ELSE service_sort END AS service_sort
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 'ALL' ELSE service_type END AS service_type
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 1
					WHEN WO_revenue_status IN ('Open') THEN 2
					WHEN WO_revenue_status IN ('Lost') THEN 3 END AS WO_revenue_sort
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 'Actual' ELSE WO_revenue_status END AS WO_revenue_status
			, RPR_revenue
	FROM
	(
		SELECT	CON.[Company No_] AS Comp_no 
				, CON.[Company Name] AS Company
				, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS service_date
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])) AS service_period
				, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 200
					WHEN WOH.service_type = 'NESS' THEN 300
					WHEN WOH.service_type = 'CLEARANCE' THEN 400
					WHEN WOH.service_type = 'PROSVCS' THEN 1000
					WHEN WOH.service_type = 'DATASVCS' THEN 2000
					WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
				, WOH.service_type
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
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
				, WOH.[Reason Code] AS reason_code
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
		WHERE (WOH.service_type IN (@PARM_SERVICE_TYPE) OR 'ALL' IN (@PARM_SERVICE_TYPE))
	) T
	WHERE (Comp_no = @PARM_CLIENTID OR (@PARM_CLIENTID IS NULL AND Comp_no NOT IN ('100000', '100001')))
		AND service_date BETWEEN @PARM_START2 AND @PARM_STOP2 
		AND (WO_revenue_status IN ('Actual', 'Serviced', 'Scheduled', 'Open')
			OR (WO_revenue_status IN ('Lost') AND reason_code COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT * FROM dbo.uv_NAV_CON_Variance)))

IF 'CLEARANCE' IN (@PARM_SERVICE_TYPE) OR 'ALL' IN (@PARM_SERVICE_TYPE)
BEGIN
INSERT INTO @TBL_TEMP
	SELECT	Comp_no			
			, Company
			, @PARM_YEAR1 AS service_year
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 9999 ELSE service_sort END AS service_sort
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 'ALL' ELSE service_type END AS service_type
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 1
					WHEN WO_revenue_status IN ('Open') THEN 2
					WHEN WO_revenue_status IN ('Lost') THEN 3 END AS WO_revenue_sort
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 'Actual' ELSE WO_revenue_status END AS WO_revenue_status
			, RPR_revenue
	FROM
	(
		SELECT	CON.[Company No_] AS Comp_no 
				, CON.[Company Name] AS Company
				, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS service_date
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])) AS service_period
				, 400 AS service_sort
				, 'CLEARANCE' AS service_type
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
				, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
				, WOH.[Reason Code] AS reason_code
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
		WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
	) T
	WHERE (Comp_no = @PARM_CLIENTID OR (@PARM_CLIENTID IS NULL AND Comp_no NOT IN ('100000', '100001')))
		AND service_date BETWEEN @PARM_START1 AND @PARM_STOP1 
		AND WO_revenue_status IN ('Actual', 'Serviced', 'Scheduled')

----------------------------------------------------------------------------------------------------------------------
--  Current Year Selected
----------------------------------------------------------------------------------------------------------------------
	UNION ALL
	SELECT	Comp_no			
			, Company
			, @PARM_YEAR2 AS service_year
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 9999 ELSE service_sort END AS service_sort
			, CASE WHEN @PARM_CLIENTID IS NULL THEN 'ALL' ELSE service_type END AS service_type
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 1
					WHEN WO_revenue_status IN ('Open') THEN 2
					WHEN WO_revenue_status IN ('Lost') THEN 3 END AS WO_revenue_sort
			, CASE WHEN WO_revenue_status NOT IN ('Lost', 'Open') THEN 'Actual' ELSE WO_revenue_status END AS WO_revenue_status
			, RPR_revenue
	FROM
	(
		SELECT	CON.[Company No_] AS Comp_no 
				, CON.[Company Name] AS Company
				, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS service_date
				, dbo.uf_NAV_AccountingPeriodNo(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date])) AS service_period
				, 400 AS service_sort
				, 'CLEARANCE' AS service_type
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
				, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
				, WOH.[Reason Code] AS reason_code
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact CON ON CON.No_ = WOH.[Customer No_]
		WHERE WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')
	) T
	WHERE (Comp_no = @PARM_CLIENTID OR (@PARM_CLIENTID IS NULL AND Comp_no NOT IN ('100000', '100001')))
		AND service_date BETWEEN @PARM_START2 AND @PARM_STOP2 
		AND (WO_revenue_status IN ('Actual', 'Serviced', 'Scheduled', 'Open')
			OR (WO_revenue_status IN ('Lost') AND reason_code COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT * FROM dbo.uv_NAV_CON_Variance)))
END

--SELECT * FROM @TBL_TEMP

INSERT INTO @TBL_FINAL
	SELECT	Comp_no				
			, Company			
			, service_year
			, service_sort
			, service_type
			, WO_revenue_sort	
			, WO_revenue_status	
			, SUM(RPR_revenue) AS RPR_revenue
	FROM @TBL_TEMP
	GROUP BY Comp_no				
			, Company			
			, service_year		
     		, service_sort
			, service_type
			, WO_revenue_sort	
			, WO_revenue_status	


-- Total up Current year's RPR_revenue
INSERT INTO @TBL_FINAL
	SELECT	DISTINCT T.Comp_no
			, T.Company
			, T.service_year
			, T.service_sort
			, T.service_type
			, 4 AS WO_revenue_sort
			, 'Total' AS WO_revenue_status
			,  COALESCE(R.RPR_revenue, 0) + COALESCE(O.RPR_revenue, 0) - COALESCE(L.RPR_revenue, 0)AS RPR_revenue
	FROM @TBL_FINAL T
		LEFT OUTER JOIN
			(
				SELECT	Comp_no
						, service_year
						, service_sort
						,  COALESCE(RPR_revenue, 0) AS RPR_revenue
				FROM @TBL_FINAL
				WHERE WO_revenue_sort = 1  -- ACTUAL
			) R ON R.Comp_no = T.Comp_no
				AND R.service_year = T.service_year
				AND R.service_sort = T.service_sort
		LEFT OUTER JOIN
			(
				SELECT	Comp_no
						, service_year
						, service_sort
						,  COALESCE(RPR_revenue, 0) AS RPR_revenue
				FROM @TBL_FINAL
				WHERE WO_revenue_sort = 2  -- OPEN
			) O ON O.Comp_no = T.Comp_no
				AND O.service_year = T.service_year
				AND O.service_sort = T.service_sort
		LEFT OUTER JOIN
			(
				SELECT	Comp_no
						, service_year
						, service_sort
						,  COALESCE(RPR_revenue, 0) AS RPR_revenue
				FROM @TBL_FINAL
				WHERE WO_revenue_sort = 3  -- LOST
			) L ON L.Comp_no = T.Comp_no
				AND L.service_year = T.service_year
				AND L.service_sort = T.service_sort
	WHERE T.service_year = @PARM_YEAR2

-- Add a Variance between Current year's RPR_revenue and selected previous year
INSERT INTO @TBL_FINAL
	SELECT	TY.Comp_no
			, TY.Company
			, @PARM_YEAR2 AS service_year
			, TY.service_sort
			, TY.service_type
			, 5 AS WO_revenue_sort
			, 'Variance' AS WO_revenue_status
			,  COALESCE(TY.RPR_revenue, 0)  - COALESCE(LY.RPR_revenue, 0) AS RPR_revenue
	FROM @TBL_FINAL TY
		LEFT OUTER JOIN
			(
				SELECT	Comp_no
						, service_sort
						, RPR_revenue 
				FROM @TBL_FINAL 
				WHERE service_year = @PARM_YEAR1
					AND WO_revenue_sort = 1  -- RPR
			) LY ON LY.Comp_no = TY.Comp_no
				AND LY.service_sort = TY.service_sort
	WHERE TY.service_year = @PARM_YEAR2
		AND TY.WO_revenue_sort = 4  -- Total

-- Add a Variance to Current year's RPR_revenue if there was no RPR_revenue for Current year
INSERT INTO @TBL_FINAL
	SELECT	LY.Comp_no
			, LY.Company
			, @PARM_YEAR2 AS service_year
			, LY.service_sort
			, LY.service_type
			, 5 AS WO_revenue_sort
			, 'Variance' AS WO_revenue_status
			,  - COALESCE(LY.RPR_revenue, 0) AS RPR_revenue
	FROM @TBL_FINAL LY
		LEFT OUTER JOIN @TBL_FINAL TY ON TY.Comp_no = LY.Comp_no
										AND TY.service_year = @PARM_YEAR2
										AND TY.service_sort = LY.service_sort
	WHERE LY.service_year = @PARM_YEAR1
		AND TY.Comp_no IS NULL

SELECT * 
FROM @TBL_FINAL

