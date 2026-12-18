DECLARE @PARM_YR		INT
DECLARE @PARM_lostafter	DATETIME
SET @PARM_YR	= '2018'
SET @PARM_lostafter = '6/22/2018'

DECLARE @PARM_DATE		DATETIME
DECLARE	@PARM_STARTYEAR	DATETIME
DECLARE	@PARM_STOPYEAR	DATETIME

SET @PARM_DATE		= CONVERT(DATE, '9/8/' + CONVERT(VARCHAR(4), @PARM_YR))
SET @PARM_STARTYEAR	= MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(@PARM_DATE)
SET @PARM_STOPYEAR	= MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStop(@PARM_DATE)

--SELECT @PARM_STARTYEAR, @PARM_STOPYEAR

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	Period					INT
	, Service_Type_Sort		INT
	, Service_Type			VARCHAR(20)
	, Customer_Type_Sort	INT
	, Customer_Type			VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	Period					INT
	, Service_Type_Sort		INT
	, Service_Type			VARCHAR(20)
	, Customer_Type_Sort	INT
	, Customer_Type			VARCHAR(20)
	, Revenue				INT
	, WOs					INT
	, Days					DEC(10,1)
	, Avg_Revenue			INT
)

INSERT INTO #TBL_TEMP
	SELECT	R.Period
			, C.Service_Type_Sort
			, C.Service_Type
			, C.Customer_Type_Sort
			, C.Customer_Type
	FROM
	(
		SELECT	period_no	AS Period
		, *
		FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods
		WHERE CONVERT(INT, RIGHT(period_name, 4)) = 2018-- @PARM_YR
	) R
	CROSS JOIN
		(
			SELECT	100			AS Service_Type_Sort
					, 'AUDIO'	AS Service_Type
					, 10		AS Customer_Type_Sort
					, 'NEW'		AS Customer_Type
		
			UNION ALL
			SELECT	200			AS Service_Type_Sort
					, 'MMP'		AS Service_Type
					, 10		AS Customer_Type_Sort
					, 'NEW'		AS Customer_Type

			UNION ALL
			SELECT	300			AS Service_Type_Sort
					, 'XRAY'		AS Service_Type
					, 10		AS Customer_Type_Sort
					, 'NEW'		AS Customer_Type

			UNION ALL
			SELECT	100			AS Service_Type_Sort
					, 'AUDIO'	AS Service_Type
					, 20		AS Customer_Type_Sort
					, 'LOST'	AS Customer_Type
		
			UNION ALL
			SELECT	200			AS Service_Type_Sort
					, 'MMP'		AS Service_Type
					, 20		AS Customer_Type_Sort
					, 'LOST'	AS Customer_Type

			UNION ALL
			SELECT	300			AS Service_Type_Sort
					, 'XRAY'	AS Service_Type
					, 20		AS Customer_Type_Sort
					, 'LOST'	AS Customer_Type
		) C

--SELECT * FROM #TBL_TEMP

INSERT INTO #TBL_FINAL
	SELECT	T.Period
			, T.Service_Type_Sort
			, T.Service_Type
			, T.Customer_Type_Sort
			, T.Customer_Type
			, COALESCE(A.Revenue, 0) AS Revenue
			, COALESCE(A.WOs, 0)	AS WOs
			, COALESCE(A.Days, 0)	AS Days
			, CASE WHEN COALESCE(A.Days, 0) = 0 THEN 0 ELSE COALESCE(A.Revenue, 0) / COALESCE(A.Days, 0) END AS Avg_Revenue
	FROM #TBL_TEMP T
		LEFT JOIN
			(
				SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)										AS Period
						, CASE WOH.service_type
							WHEN 'AUDIO'	THEN 100
							WHEN 'MMP'		THEN 200 
							WHEN 'XRAY'		THEN 300 END AS Service_Type_Sort
						, CASE WHEN WOH.[New Customer] = 'NEW' THEN 10 ELSE 20 END AS Customer_Type_Sort
						, ROUND(SUM(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON')), 0)	AS Revenue
						, COUNT(WOH.No_) AS WOs
						, SUM(MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_)) AS 'Days'
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE S.Service_Date BETWEEN @PARM_STARTYEAR AND @PARM_STOPYEAR
					AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
					AND ((S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') AND WOH.[New Customer] = 'NEW')
						OR (S.WO_Status = 'LOST' AND WOH.[New Customer] <> 'NEW'
							AND WOH.[Reason Code] COLLATE Latin1_General_CI_AS NOT IN (SELECT CODE FROM MIS_Reports.dbo.uv_NAV_CON_Variance)
							AND WOH.date_lost >= @PARM_lostafter))
				GROUP BY MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date)
						, CASE WOH.service_type
							WHEN 'AUDIO'	THEN 100
							WHEN 'MMP'		THEN 200
							WHEN 'XRAY'		THEN 300 END
						, CASE WHEN WOH.[New Customer] = 'NEW' THEN 10 ELSE 20 END
			) A ON A.Period = T.Period
				AND A.Service_Type_Sort = T.Service_Type_Sort
				AND A.Customer_Type_Sort = T.Customer_Type_Sort

--SELECT * FROM #TBL_FINAL

INSERT INTO #TBL_FINAL
	SELECT	N.Period				
			, N.Service_Type_Sort	
			, N.Service_Type		
			, 99 AS Customer_Type_Sort
			, 'DELTA' AS Customer_Type		
			, N.Revenue - L.Revenue AS Revenue
			, N.WOs - L.WOs AS WOs
			, N.Days - L.Days AS Days
			, CASE WHEN N.Days - L.Days = 0 THEN 0 ELSE (N.Revenue - L.Revenue) / ABS(N.Days - L.Days) END AS Avg_Revenue
	FROM
	(
		SELECT	Period				
				, Service_Type_Sort	
				, Service_Type		
				, Customer_Type_Sort
				, Customer_Type		
				, Revenue			
				, WOs				
				, Days
				, Avg_Revenue		
		FROM #TBL_FINAL
		WHERE Customer_Type_Sort = 10 -- NEW
	) N
	INNER JOIN
		(
			SELECT	Period				
					, Service_Type_Sort	
					, Service_Type		
					, Customer_Type_Sort
					, Customer_Type		
					, Revenue			
					, WOs				
					, Days
					, Avg_Revenue			
			FROM #TBL_FINAL
			WHERE Customer_Type_Sort = 20 -- LOST
		) L ON L.Period = N.Period
			AND L.Service_Type_Sort = N.Service_Type_Sort
	
SELECT * FROM #TBL_FINAL
WHERE Service_Type_Sort = 300
AND Customer_Type_Sort = 10