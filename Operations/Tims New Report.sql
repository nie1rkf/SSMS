DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_services	VARCHAR(20)

--set @PARM_START = '10/30/2016'
--set @PARM_STOP = '11/26/2016'

set @PARM_START = '10/25/2015'
set @PARM_STOP = '11/21/2015'
set @PARM_services = 'AUDIO'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	ROW_NO				INT
	, Service_Type		VARCHAR(25)
	, WO_No				VARCHAR(20)
	, Service_Date		DATETIME
	, WO_Status			VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_PRIOR_WO') IS NOT NULL
    DROP TABLE #TBL_PRIOR_WO

CREATE TABLE #TBL_PRIOR_WO
(
	WO_No		VARCHAR(20)
	, Prior_WO_No	VARCHAR(20)
	, Service_Type		VARCHAR(25)
	, Service_Date		DATETIME
	, WO_Status			VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	ROW_NO				INT
	, Service_Type		VARCHAR(20)
	, WO_No				VARCHAR(20)
	, Service_Year		INT
	, Service_Period	INT
	, Service_Date		DATETIME
	, WO_Status			VARCHAR(20)
	, RPR_revenue		DEC(10,2)
)


INSERT INTO #TBL_TEMP
	SELECT	ROW_NUMBER() OVER (ORDER BY WOH.No_) AS ROW_NO
			, WOH.service_type AS Service_Type
			, WOH.No_ AS WO_No
			, S.Service_Date
			, S.WO_Status
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND service_type in (@PARM_services)
		AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
		--AND WOH.No_ = '382534'

INSERT INTO #TBL_PRIOR_WO
	SELECT	WOH.No_	AS WO_No
			, WOH.[Prior Work Order No_] AS Prior_WO_No
			, WOH.service_type AS Service_Type
			, S.Service_Date
			, S.WO_Status
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE S.Service_Date > @PARM_STOP
		AND WOH.No_ <> 'NON-WO TIME'
		AND WOH.[Prior Work Order No_] <> ''

--select * from #TBL_TEMP

;WITH CTE
AS
(
	SELECT	ROW_NO
			, Service_Type
			, WO_No
			, Service_Date
			, WO_Status
	FROM #TBL_TEMP

	UNION ALL
	SELECT	CTE.ROW_NO
			, P.Service_Type
			, P.WO_No
			, P.Service_Date
			, P.WO_Status
	FROM #TBL_PRIOR_WO P
		INNER JOIN CTE ON CTE.WO_No = P.Prior_WO_No
)

INSERT INTO #TBL_FINAL
	SELECT	CTE.ROW_NO
			, CTE.Service_Type
			, CTE.WO_No
			, dbo.uf_NAV_AccountingPeriodYear(CTE.Service_Date) AS Service_Year
			, dbo.uf_NAV_AccountingPeriodNo(CTE.Service_Date)	AS Service_Period
			, CTE.Service_Date
			, CTE.WO_Status
			, CASE WHEN CTE.Service_Type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
				THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(CTE.WO_No, 'OPEN', NULL, 'NON') 
				ELSE dbo.uf_NAV_WO_RPRRevenue(CTE.WO_No, 1, 0) END AS RPR_revenue
	FROM CTE
		LEFT OUTER JOIN #TBL_TEMP T ON T.WO_No = CTE.WO_No
	ORDER BY CTE.ROW_NO
			, CTE.Service_Date

SELECT	Service_Year
		, Service_Period
		, WO_Status
		, SUM(RPR_revenue) AS RPR_revenue
FROM #TBL_FINAL
GROUP BY Service_Year
		, Service_Period
		, WO_Status
ORDER BY Service_Year
		, Service_Period
		, WO_Status

/*		
IF 'CLEARANCE' in (@PARM_services)
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	plan_value
				, service_type
				, service_sort
				, CASE WHEN service_period = 1 THEN YEAR(DATEADD(day, 30, service_date)) ELSE YEAR(service_date) END AS service_year
				, service_period
				, service_date
				, WO_Status
				, reason_code
				, new_customer
				, creation_date
				, date_lost
				, RPR_revenue
				, WO_No
		FROM
		(
			SELECT	'ACTUAL' AS plan_value
					, 'CLEARANCE' AS service_type
					, 400 AS service_sort
					, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
					, S.Service_Date
					, S.WO_Status
					, WOH.[Reason Code] AS reason_code
					, WOH.[New Customer] AS new_customer
					, WOH.[Creation Date] AS creation_date
					, dbo.uf_NAV_DateClean(WOH.date_lost) AS date_lost
					, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
				, WOH.No_ AS WO_No
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			-- Changed to where Clearance revenue for all service types (including MMP) is separated out WHD ticket #34732
			WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')			
				AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED')
		) AS WOClear
END

select *
from
(
SELECT	T.plan_value
		, 11 AS [2015_Service_Period]
		, T.WO_No AS [2015_WO_No]
		, T.service_date	AS [2015_Service_Date]
		, T.WO_revenue_status AS [2015_WO_Status]
		, T.RPR_revenue AS [2015_RPR_revenue] 
		, dbo.uf_NAV_AccountingPeriodYear(S.Service_Date)  AS [2016_Service_Year]
		, dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)  AS [2016_Service_Period]
		, WOH.No_ AS [2016_WO_No]
		, S.Service_Date AS [2016_Service_Date]
		, S.WO_Status	AS [2016_WO_Status]
		, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS [2016_RPR_revenue] 

		, dbo.uf_NAV_AccountingPeriodYear(S2.Service_Date)  AS [2016_Service_Year_2]
		, dbo.uf_NAV_AccountingPeriodNo(S2.Service_Date)  AS [2016_Service_Period_2]
		, WOH2.No_ AS [2016_WO_No_2]
		, S2.Service_Date AS [2016_Service_Date_2]
		, S2.WO_Status	AS [2016_WO_Status_2]
		, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH2.No_, 'OPEN', NULL, 'NON') AS [2016_RPR_revenue_2] 

		, dbo.uf_NAV_AccountingPeriodYear(S3.Service_Date)  AS [2016_Service_Year_3]
		, dbo.uf_NAV_AccountingPeriodNo(S3.Service_Date)  AS [2016_Service_Period_3]
		, WOH3.No_ AS [2016_WO_No_3]
		, S3.Service_Date AS [2016_Service_Date_3]
		, S3.WO_Status	AS [2016_WO_Status_3]
		, dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH3.No_, 'OPEN', NULL, 'NON') AS [2016_RPR_revenue_3] 

FROM #TBL_TEMP T
	LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXAM_PROD.DBO.uv_WO_Status S ON S.WO_No = WOH.No_
			ON WOH.[Prior Work Order No_] = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS

	LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH2
		INNER JOIN EXAM_PROD.DBO.uv_WO_Status S2 ON S2.WO_No = WOH2.No_
			ON WOH2.[Prior Work Order No_] = WOH.No_

	LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH3
		INNER JOIN EXAM_PROD.DBO.uv_WO_Status S3 ON S3.WO_No = WOH3.No_
			ON WOH3.[Prior Work Order No_] = WOH2.No_

WHERE WO_revenue_status NOT IN ('LOST')
) x
*/