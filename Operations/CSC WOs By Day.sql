DECLARE @PARM_PERIOD	VARCHAR(31)
DECLARE @PARM_plan		VARCHAR(20)

SET @PARM_PERIOD	= 'Period 6 2017'
SET @PARM_plan		= '2017_PLAN'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)

select	ops_audioWO			AS [# WOs]
		, ops_audiounitdays	AS [Unit Days]
		, ops_audioOHSdays	AS [OHS Days]
		, rev_audio			AS [Revenue]
FROM dbo.Examinetics$EXM_Budget_NEW B
WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
	AND plan_type = @PARM_plan
	AND entry_type = 'PLAN'


IF OBJECT_ID('tempdb..#TBL_DTE') IS NOT NULL
	DROP TABLE #TBL_DTE

CREATE TABLE #TBL_DTE
(
	DTE			DATETIME
	, WK		INT
	, DOW		INT
	, RPT_DATE	VARCHAR(20)
	, CSC		VARCHAR(65)
)

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	CSC				VARCHAR(65)
	, WK			INT
	, DOW			INT
	, DTE			DATETIME
	, RPT_DATE		VARCHAR(20)
	, [# WOs]		DEC(10,1)
	, [Unit Days]	DEC(10,1)
	, [OHS Days]	DEC(10,1)
	, [Revenue]		DEC(10,1)
)

IF OBJECT_ID('tempdb..#TBL_PLAN') IS NOT NULL
	DROP TABLE #TBL_PLAN

CREATE TABLE #TBL_PLAN
(
	CSC				VARCHAR(65)
	, WK			INT
	, DOW			INT
	, DTE			DATETIME
	, RPT_DATE		VARCHAR(20)
	, [# WOs]		DEC(10,1)
	, [Unit Days]	DEC(10,1)
	, [OHS Days]	DEC(10,1)
	, [Revenue]		DEC(10,1)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	CSC				VARCHAR(65)
	, WK			INT	
	, DOW			INT	
	, DTE			DATETIME	
	, RPT_DATE		VARCHAR(15)
	, Plan_Type		VARCHAR(20)
	, Element_Sort	INT
	, Element		VARCHAR(20)
	, Results		DEC(10,1)	
)

;WITH CTE
AS
(
	SELECT @PARM_START AS DTE
			, DATEPART(WEEK, @PARM_START) AS WK
			, DATEPART(WEEKDAY, @PARM_START) AS DOW
			, CONVERT(VARCHAR(2), MONTH(@PARM_START)) + '/' + CONVERT(VARCHAR(2), DAY(@PARM_START)) AS RPT_DATE
	
	UNION ALL 
	SELECT	DATEADD(DAY, 1, DTE) AS DTE
			, DATEPART(WEEK, DATEADD(DAY, 1, DTE)) AS WK
			, DATEPART(WEEKDAY, DATEADD(DAY, 1, DTE)) AS DOW
			, CONVERT(VARCHAR(2), MONTH(DATEADD(DAY, 1, DTE))) + '/' + CONVERT(VARCHAR(2), DAY(DATEADD(DAY, 1, DTE))) AS RPT_DATE
	FROM CTE
	WHERE DATEADD(DAY, 1, DTE) <= @PARM_STOP
)

INSERT INTO #TBL_DTE
	SELECT	DTE, WK, DOW, RPT_DATE, CSC
	FROM CTE
		CROSS JOIN 
			(	
				SELECT	U.[USER ID] AS CSC
				FROM dbo.[Examinetics$User Setup] U
					INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]
				WHERE U.role_primary = 'ACCT_ADMIN'
					AND U.[USER ID] NOT IN ('BEVERLY.BUTLER', 'JENSLEY', 'MTROIANO')
					AND E.Blocked = 0
			) C

--SELECT DISTINCT CSC FROM #TBL_DTE
INSERT INTO #TBL_PLAN
	SELECT F.CSC
			, 99 AS WK			
			, 99 AS DOW			
			, '20990101' AS DTE			
			, 'Period ' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)) AS RPT_DATE
			, ROUND(E.[# WOs] * F.Pct_LN, 0) AS [# WOs]
			, ROUND(E.[Unit Days] * F.Pct_LN, 1) AS [Unit Days]
			, ROUND(E.[OHS Days] * F.Pct_LN, 1) AS  [OHS Days]
			, ROUND(E.[Revenue] * F.Pct_LN, 0) AS [Revenue]


	FROM
	(
		SELECT CSC
				, LN
				, Total_LN
				, (LN * 1.0) / Total_LN AS Pct_LN
		FROM
		(
			SELECT DISTINCT A.CSC
					, LEN(A.CSC) AS LN
					, Total_LN
			FROM #TBL_DTE A
				CROSS JOIN
					(
						SELECT SUM(LN) AS Total_LN
						FROM
						(
							SELECT DISTINCT CSC, LEN(CSC) AS LN
							FROM #TBL_DTE
						) C
					) B
		) D
	) F
		CROSS JOIN
			(
				select	ops_audioWO			AS [# WOs]
						, ops_audiounitdays	AS [Unit Days]
						, ops_audioOHSdays	AS [OHS Days]
						, rev_audio			AS [Revenue]
				FROM dbo.Examinetics$EXM_Budget_NEW B
				WHERE month_date BETWEEN @PARM_START AND @PARM_STOP
					AND plan_type = @PARM_plan
					AND entry_type = 'PLAN'
			) E

INSERT INTO #TBL_PLAN
	SELECT	T.CSC				
			, D.WK			
			, 99 AS DOW			
			, D.DTE			
			, D.RPT_DATE		
			, ROUND(T.[# WOs] / 5, 0)		AS [# WOs]		
			, ROUND(T.[Unit Days]  / 5, 1)	AS [Unit Days]	
			, ROUND(T.[OHS Days] / 5, 1)	AS [OHS Days]	
			, ROUND(T.[Revenue]  / 5, 0)	AS [Revenue]
	FROM #TBL_PLAN T
		CROSS JOIN 
			(
				SELECT DISTINCT WK
						, DTE
						, RPT_DATE
				FROM #TBL_DTE 
				WHERE DOW = 1
			) D 

INSERT INTO #TBL_PLAN
	SELECT	T.CSC				
			, D.WK			
			, D.DOW			
			, D.DTE			
			, D.RPT_DATE		
			, ROUND(T.[# WOs] / 25, 0)		AS [# WOs]		
			, ROUND(T.[Unit Days]  / 25, 1)	AS [Unit Days]	
			, ROUND(T.[OHS Days] / 25, 1)	AS [OHS Days]	
			, ROUND(T.[Revenue]  / 25, 0)	AS [Revenue]
	FROM #TBL_PLAN T
		CROSS JOIN 
			(
				SELECT DISTINCT WK
						, DOW
						, DTE
						, RPT_DATE
				FROM #TBL_DTE
				WHERE DOW NOT IN (1, 7)
			) D 
	WHERE T.WK = 99
	ORDER BY CSC, DTE

INSERT INTO #TBL_TEMP
	SELECT	D.CSC
			, D.WK
			, D.DOW
			, D.DTE
			, D.RPT_DATE
			, SUM(CASE WHEN X.WO_No IS NOT NULL THEN 1 ELSE 0 END)	AS [# WOs]
			, SUM(COALESCE(X.UNIT_Days, 0))	AS [Unit Days]
			, SUM(COALESCE(X.OHS_Days, 0))	AS [OHS Days]
			, SUM(COALESCE(X.RPR_revenue, 0))	AS [Revenue]
	FROM #TBL_DTE D
		LEFT OUTER JOIN
			(
				SELECT	WOH.[Account Administrator] AS CSC
						, WOH.No_ AS WO_No
						, S.Service_Start_Date
						, MIS_Reports.dbo.uf_NAV_WOL_TotalDayRates(WOH.No_) AS UNIT_Days
						, MIS_Reports.dbo.uf_NAV_WOL_TotalOHSReq_Actual(WOH.No_) AS OHS_Days
						, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') AS RPR_revenue
				FROM dbo.[Examinetics$Work Order Header] WOH
					INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
					AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'VERBAL', 'REQUESTED')
			) X ON X.CSC = D.CSC COLLATE Latin1_General_100_CI_AS
				AND X.Service_Start_Date = D.DTE
	GROUP BY D.CSC
			, D.WK
			, D.DOW
			, D.DTE
			, D.RPT_DATE

INSERT INTO #TBL_TEMP
	SELECT	T.CSC				
			, T.WK			
			, 99 AS DOW			
			, D.DTE			
			, D.RPT_DATE		
			, SUM(T.[# WOs])		AS [# WOs]		
			, SUM(T.[Unit Days])	AS [Unit Days]	
			, SUM(T.[OHS Days])	AS [OHS Days]	
			, SUM(T.[Revenue])	AS [Revenue]
	FROM #TBL_TEMP T
		INNER JOIN #TBL_DTE D ON D.CSC = T.CSC 
							AND D.WK = T.WK
							AND D.DOW = 1
	GROUP BY T.CSC				
			, T.WK			
			, D.DTE			
			, D.RPT_DATE		

INSERT INTO #TBL_TEMP
	SELECT	CSC				
			, 99 AS WK			
			, 99 AS DOW			
			, '20990101' AS DTE			
			, 'Period ' + CONVERT(VARCHAR(2), MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(@PARM_STOP)) AS RPT_DATE
			, SUM([# WOs])		AS [# WOs]		
			, SUM([Unit Days])	AS [Unit Days]	
			, SUM([OHS Days])		AS [OHS Days]	
			, SUM([Revenue])	AS [Revenue]
	FROM #TBL_TEMP
	WHERE DOW <> 99
	GROUP BY CSC				

INSERT INTO #TBL_FINAL
	SELECT	CSC					
			, WK				
			, DOW				
			, DTE				
			, RPT_DATE
			, 'Act' AS Plan_Type
			, CASE ELEMENT
				WHEN '# WOs'		THEN 1
				WHEN 'Unit Days'	THEN 2
				WHEN 'OHS Days'		THEN 3
				WHEN 'Revenue'		THEN 4 END AS Element_Sort
			, Element
			, Results			
	FROM #TBL_TEMP
	UNPIVOT
		(
			Results FOR ELEMENT IN ([# WOs], [Unit Days], [OHS Days], [Revenue])
		) U

	UNION ALL
	SELECT	CSC					
			, WK				
			, DOW				
			, DTE				
			, RPT_DATE
			, 'Pln' AS Plan_Type
			, CASE ELEMENT
				WHEN '# WOs'		THEN 1
				WHEN 'Unit Days'	THEN 2
				WHEN 'OHS Days'		THEN 3
				WHEN 'Revenue'	THEN 4 END AS Element_Sort
			, Element
			, Results			
	FROM #TBL_PLAN
	UNPIVOT
		(
			Results FOR Element IN ([# WOs], [Unit Days], [OHS Days], [Revenue])
		) U

INSERT INTO #TBL_FINAL
	SELECT	A.CSC				
			, A.WK			
			, A.DOW			
			, A.DTE			
			, A.RPT_DATE		
			, 'Var' AS Plan_Type		
			, A.Element_Sort	
			, A.Element
			, A.Results	- B.Results AS 	Results
	FROM #TBL_FINAL A
		INNER JOIN #TBL_FINAL B ON B.CSC = A.CSC
								AND B.WK = A.WK
								AND B.DOW = A.DOW
								AND B.Element_Sort = A.Element_Sort
								AND B.Plan_Type = 'Pln'
	WHERE A.Plan_Type = 'Act'

SELECT	CSC				
		, WK			
		, DOW			
		, DTE			
		, RPT_DATE		
		, Plan_Type		
		, Element_Sort	
		, Element		
		, Results		
		, CASE Element_Sort
			WHEN 1	THEN '0;(0)'
			WHEN 2	THEN '0.0;(0.0)'
			WHEN 3	THEN '0.0;(0.0)'
			WHEN 4	THEN '$#,0;($#,0)' END AS Format_Type
FROM #TBL_FINAL
ORDER BY CSC, WK, DOW, Plan_Type, Element_Sort

