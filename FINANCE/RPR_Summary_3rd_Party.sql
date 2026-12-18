DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @PARM_PLAN VARCHAR(20)

SET @PARM_START	= '12/31/2017'
SET @PARM_STOP	= '12/29/2018'
set @PARM_PLAN = '2018_PLAN'

IF OBJECT_ID('tempdb..#TBL_ACTUAL') IS NOT NULL
    DROP TABLE #TBL_ACTUAL

CREATE TABLE #TBL_ACTUAL
(
	Source_Sort	INT
	, Source_Type	VARCHAR(25)
	, Plan_Sort		INT
	, Plan_Value	VARCHAR(25)
	, Period		INT
	, RPR_revenue	DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_BUDGET') IS NOT NULL
    DROP TABLE #TBL_BUDGET

CREATE TABLE #TBL_BUDGET
(
	Source_Sort		INT
	, Source_Type	VARCHAR(25)
	, Plan_Sort		INT
	, Plan_Value	VARCHAR(25)
	, Period		INT
	, RPR_revenue	DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_BUDGET_TEMP') IS NOT NULL
    DROP TABLE #TBL_BUDGET_TEMP

CREATE TABLE #TBL_BUDGET_TEMP
(
	Source_Sort		INT
	, Source_Type	VARCHAR(25)
	, Plan_Sort		INT
	, Plan_Value	VARCHAR(25)
	, Period		INT
	, RPR_revenue	DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_3RD_PARTY_BUDGET') IS NOT NULL
	DROP TABLE #TBL_3RD_PARTY_BUDGET

CREATE TABLE #TBL_3RD_PARTY_BUDGET
(
	Plan_Sort		INT
	, Plan_Value	VARCHAR(25)
	, Period		INT
	, Source_Sort	INT
	, Source_Type	VARCHAR(25)
	, RPR_revenue	DEC(30, 2)
)

IF OBJECT_ID('tempdb..#TBL_VARIANCE') IS NOT NULL
    DROP TABLE #TBL_VARIANCE

CREATE TABLE #TBL_VARIANCE
(
	Source_Sort		INT
	, Source_Type	VARCHAR(25)
	, Plan_Sort		INT
	, Plan_Value	VARCHAR(25)
	, Period		INT
	, RPR_revenue	DEC(30, 2)
)

--=========================================================================================================================
-- Actual Revenue for the Sources
--=========================================================================================================================
INSERT INTO #TBL_ACTUAL
	SELECT	Source_Sort
			, Source_Type
			, 1 AS Plan_Sort
			, 'Actual' AS Plan_Value
			, Period
			, SUM(RPR_revenue) AS SUM
	FROM
	(
		SELECT	CASE WHEN WOH.service_type = 'AUDIO' THEN
						CASE WOH.Source
							WHEN 'OTG'			THEN 102
							WHEN 'ENVIROMED'	THEN 103 
							ELSE 101 END 
					WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 200
					ELSE 300 END AS Source_Sort
				, CASE WHEN WOH.service_type = 'AUDIO' THEN
						CASE WOH.Source
							WHEN 'OTG' THEN 'OTG'
							WHEN 'ENVIROMED' THEN 'Enviromed' 
							ELSE 'Examinetics' END 
						WHEN WOH.service_type IN ('MMP', 'XRAY') THEN 'MMP'
						ELSE 'Other' END AS Source_Type
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
				, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
	) T
	GROUP BY Source_Sort
			, Source_Type
			, Period

	UNION ALL
	SELECT	Source_Sort
			, Source_Type
			, 1 AS Plan_Sort
			, 'Actual' AS Plan_Value
			, Period
			, SUM(RPR_revenue) AS SUM
	FROM
	(
		SELECT	300			AS Source_Sort
				, 'Other'	AS Source_Type
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS Period
				, COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
		FROM dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
				AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')			
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'CANCELLED', 'LOST')
	) T
	GROUP BY Source_Sort
			, Source_Type
			, Period

--=========================================================================================================================
-- Sum Actual Revenue for Overall Company
--=========================================================================================================================
INSERT INTO #TBL_ACTUAL
	SELECT	1000		AS Source_Sort
			, 'Total'	AS Source_Type
			, Plan_Sort
			, Plan_Value
			, Period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_ACTUAL
	GROUP BY Plan_Sort
			, Plan_Value
			, Period

--select * from #TBL_ACTUAL order by Source_Sort, Plan_Sort, Period

--=========================================================================================================================
-- Budgeted Revenue for Overall Company
--=========================================================================================================================
INSERT INTO #TBL_BUDGET_TEMP
	SELECT	CASE Budget_Item
				WHEN 'rev_audio'		THEN 100									
				WHEN 'rev_mmp'			THEN 200								
				WHEN 'rev_other'		THEN 300 END AS Source_Sort	 
			, CASE Budget_Item
				WHEN 'rev_audio'	THEN 'Audio'
				WHEN 'rev_mmp'		THEN 'MMP' 
				WHEN 'rev_other'	THEN 'Other' END AS Source_Type
			, 2			AS Plan_Sort
			, 'Budget'	AS Plan_Value
			, Period
			, RPR_Revenue
	FROM
	(
		SELECT	MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(month_date)	AS Period
				, rev_audio		
				, rev_mmp
				, rev_ness + rev_clearance + rev_dataservices + rev_prosvcs + rev_other AS rev_other
		FROM dbo.Examinetics$EXM_Budget_NEW
		WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
			AND plan_type = @PARM_PLAN
			AND entry_type = 'PLAN'
	) T
	UNPIVOT	(RPR_Revenue FOR Budget_Item IN (rev_audio, rev_mmp, rev_other)) X

--select * from #TBL_BUDGET_TEMP

--=========================================================================================================================
-- Budgeted Revenue for the Sources
--=========================================================================================================================
INSERT INTO #TBL_3RD_PARTY_BUDGET
	VALUES	  (2, 'Budget', 1, 102,  'OTG',  67290)
			, (2, 'Budget', 2, 102,  'OTG',  66850)
			, (2, 'Budget', 3, 102,  'OTG',  71670)
			, (2, 'Budget', 4, 102,  'OTG',  62220)
			, (2, 'Budget', 5, 102,  'OTG',  103595)
			, (2, 'Budget', 6, 102,  'OTG',  74110)
			, (2, 'Budget', 7, 102,  'OTG',  61352)
			, (2, 'Budget', 8, 102,  'OTG',  60958)
			, (2, 'Budget', 9, 102,  'OTG',  63247)
			, (2, 'Budget', 10, 102, 'OTG',  94799)
			, (2, 'Budget', 11, 102, 'OTG',  86390)
			, (2, 'Budget', 12, 102, 'OTG',  105990)

			, (2, 'Budget', 1, 103, 'Enviromed', 62050)
			, (2, 'Budget', 2, 103, 'Enviromed', 147850)
			, (2, 'Budget', 3, 103, 'Enviromed', 273900)
			, (2, 'Budget', 4, 103, 'Enviromed', 203200)
			, (2, 'Budget', 5, 103, 'Enviromed', 226000)
			, (2, 'Budget', 6, 103, 'Enviromed', 261000)
			, (2, 'Budget', 7, 103, 'Enviromed', 134550)
			, (2, 'Budget', 8, 103, 'Enviromed', 201200)
			, (2, 'Budget', 9, 103, 'Enviromed', 267750)
			, (2, 'Budget', 10, 103, 'Enviromed', 284500)
			, (2, 'Budget', 11, 103, 'Enviromed', 287450)
			, (2, 'Budget', 12, 103, 'Enviromed', 217650)

-- 'EXAMINETICS' Budget
INSERT INTO #TBL_3RD_PARTY_BUDGET
	SELECT	B.Plan_Sort
			, B.Plan_Value
			, B.Period
			, 101			AS Source_Sort
			, 'Examinetics'	AS Source_Type
			, B.RPR_revenue - A.RPR_revenue AS RPR_revenue
	FROM #TBL_BUDGET_TEMP B
		INNER JOIN
			(
				SELECT	Period
						, SUM(RPR_revenue) AS RPR_revenue
				FROM #TBL_3RD_PARTY_BUDGET
				GROUP BY Period
			) A ON A.Period = B.Period
	WHERE B.Source_Sort = 100

--select * from #TBL_3RD_PARTY_BUDGET order by Source_Sort, Plan_Sort, Period

--=========================================================================================================================
-- Combine 3rd party budgeted Revenue for the Sources into the Overall company
--=========================================================================================================================
INSERT INTO #TBL_BUDGET
	SELECT	Source_Sort
			, Source_Type
			, Plan_Sort
			, Plan_Value
			, Period
			, RPR_revenue
	FROM #TBL_3RD_PARTY_BUDGET

	UNION ALL
	SELECT	Source_Sort
			, Source_Type
			, Plan_Sort
			, Plan_Value
			, Period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_BUDGET_TEMP
	WHERE Source_Sort <> 100
	GROUP BY Source_Sort
			, Source_Type
			, Plan_Sort
			, Plan_Value
			, Period

	UNION ALL
	SELECT	1000 AS Source_Sort
			, 'Total' AS Source_Type
			, Plan_Sort
			, Plan_Value
			, Period
			, SUM(RPR_revenue) AS RPR_revenue
	FROM #TBL_BUDGET_TEMP
	GROUP BY Plan_Sort
			, Plan_Value
			, Period

	--select * from #TBL_BUDGET order by Source_Sort, Plan_Sort, Period

--=========================================================================================================================
-- Create #TBL_VARIANCE
--=========================================================================================================================
INSERT INTO #TBL_VARIANCE
	SELECT	B.Source_Sort
			, B.Source_Type	
			, 9	AS Plan_Sort
			, 'Variance' AS Plan_Value
			, B.Period
			, COALESCE(A.RPR_revenue, 0) - B.RPR_revenue AS RPR_revenue
	FROM #TBL_BUDGET B
		LEFT OUTER JOIN #TBL_ACTUAL A ON A.Source_Sort = B.Source_Sort
										AND A.Period = B.Period

SELECT *
FROM
(
	SELECT * FROM #TBL_BUDGET 
	UNION ALL
	SELECT * FROM #TBL_ACTUAL
	UNION ALL
	SELECT * FROM #TBL_VARIANCE
) X
WHERE Period <= MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(GETDATE()) + 2
ORDER BY Plan_Sort
		, Source_Sort
		, Period


