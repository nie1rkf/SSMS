DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_P1		INT
DECLARE @PARM_PRIORITY	INT

SET @PARM_START	= '1/1/2018'
SET @PARM_STOP	= '1/6/2018'-- DATEADD(DAY, - DATEPART(DW, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_P1	= 2
SET @PARM_PRIORITY	= 3
/*
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_P1		INT
DECLARE @PARM_PRIORITY	INT

SET @PARM_START	= '12/28/2014'
SET @PARM_STOP	= DATEADD(DAY, - DATEPART(DW, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
*/

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	P1					INT
	, L1				VARCHAR(80)
	, WE				DATETIME
	, [Start]			INT
	, [Open]			INT
	, [Stalled]			INT
	, [Review]			INT
	, [Cancelled]		INT
	, [Resolved]		INT
	, [Closed]			INT
	, [Balance]			INT
	, [BalanceTrend]	INT
	, [OpenTrend]		INT
	, [ClosedTrend]		INT
)

INSERT INTO #TBL_FINAL
	SELECT	P1				
			, L1
			, WE
			, COALESCE(SUM([Start]), 0)		AS [Start]	
			, COALESCE(SUM([Open]), 0)		AS [Open]	
			, COALESCE(SUM([Stalled]), 0)	AS [Stalled]	
			, COALESCE(SUM([Review]), 0)	AS [Review]	
			, COALESCE(SUM([Cancelled]), 0)	AS [Cancelled]
			, COALESCE(SUM([Resolved]), 0)	AS [Resolved]
			, COALESCE(SUM([Closed]), 0)	AS [Closed]	
			, 0				AS [Balance]		
			, NULL				AS [BalanceTrend]		
			, NULL				AS [OpenTrend]			
			, NULL				AS [ClosedTrend]			
	FROM
	(
	-------------------------------------------------------------------------------------------------------------------------------
	--  Start with the opening week's balances before PARM_START for status of OPEN, STALLED, REVIEW
	--  Add CLOSED, RESOLVED and CANCELLED for tickets opened before @PARM_START but last updated during the first week
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		SELECT 	P1
				, CASE P1
					WHEN 2 THEN 'HD Corp'
					WHEN 22 THEN 'HD Field' END AS L1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START)) AS WE
				, 'Start' AS STATUS_NAME
				, COUNT(T.JOB_TICKET_ID) AS TICKET_CT
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, JT.REPORT_DATE
					, JT.LAST_UPDATED
					, JT.CLOSE_DATE
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P2 ON P2.PROBLEM_TYPE_ID = P3.PARENT_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P2.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL

		--  Insert where there are 2 levels of Problem Types
			UNION ALL
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
				, JT.REPORT_DATE
				, JT.LAST_UPDATED
				, JT.CLOSE_DATE
				, JT.STATUS_TYPE_ID
				, JT.JOB_TICKET_ID
				, JT.DELETED
				, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL

		--  Insert where there is 1 level of Problem Types
			UNION ALL
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
				, JT.REPORT_DATE
				, JT.LAST_UPDATED
				, JT.CLOSE_DATE
				, JT.STATUS_TYPE_ID
				, JT.JOB_TICKET_ID
				, JT.DELETED
				, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL
		) T
		WHERE ((T.STATUS_TYPE_ID IN (1, 6, 7) AND CONVERT(DATE, T.REPORT_DATE) < @PARM_START)
			OR (CONVERT(DATE, T.REPORT_DATE) < @PARM_START
				AND T.STATUS_TYPE_ID IN (3, 4, 5) AND CONVERT(DATE, CASE WHEN T.STATUS_TYPE_ID = 3 THEN T.CLOSE_DATE ELSE T.LAST_UPDATED END) > @PARM_START))
			AND T.DELETED = 0
			AND P1 IN (@PARM_P1)
			AND T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY)
		GROUP BY P1

	-------------------------------------------------------------------------------------------------------------------------------
	--	Query all OPEN tickets for each WE
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		UNION ALL
		SELECT 	P1
				, CASE P1
					WHEN 2 THEN 'HD Corp'
					WHEN 22 THEN 'HD Field' END AS L1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.REPORT_DATE)) - 7), CONVERT(DATE, T.REPORT_DATE)) AS WE
				, 'Open' AS STATUS_NAME
				, COUNT(JOB_TICKET_ID) AS TICKET_CT
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, JT.REPORT_DATE
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P2 ON P2.PROBLEM_TYPE_ID = P3.PARENT_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P2.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL

		--  Insert where there are 2 levels of Problem Types
			UNION ALL
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, JT.REPORT_DATE
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL

		--  Insert where there is 1 level of Problem Types
			UNION ALL
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, JT.REPORT_DATE
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL
		) T
		WHERE CONVERT(DATE, T.REPORT_DATE) BETWEEN @PARM_START AND @PARM_STOP
			AND T.STATUS_TYPE_ID IN (1, 3, 4, 5, 6, 7)
			AND T.DELETED = 0
			AND P1 IN (@PARM_P1)
			AND T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY)
		GROUP BY P1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.REPORT_DATE)) - 7), CONVERT(DATE, T.REPORT_DATE))

	-------------------------------------------------------------------------------------------------------------------------------
	--  Query all tickets status other than OPEN using STATUS_TYPE_ID IN (3, 4, 5, 6, 7)
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		UNION ALL
		SELECT 	P1
				, CASE P1
					WHEN 2 THEN 'HD Corp'
					WHEN 22 THEN 'HD Field' END AS L1
				, CASE WHEN T.STATUS_TYPE_ID = 3 -- Closed
					THEN DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.CLOSE_DATE)) - 7), CONVERT(DATE, T.CLOSE_DATE)) 
					ELSE DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.LAST_UPDATED)) - 7), CONVERT(DATE, T.LAST_UPDATED)) END AS WE
				, S.STATUS_TYPE_NAME AS STATUS_NAME
				, COUNT(T.JOB_TICKET_ID) AS TICKET_CT
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, JT.LAST_UPDATED
					, JT.CLOSE_DATE
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P2 ON P2.PROBLEM_TYPE_ID = P3.PARENT_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P2.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL

		--  Insert where there are 2 levels of Problem Types
			UNION ALL
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, JT.LAST_UPDATED
					, JT.CLOSE_DATE
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL

		--  Insert where there is 1 levels of Problem Types
			UNION ALL
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, JT.LAST_UPDATED
					, JT.CLOSE_DATE
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL
		) T
			INNER JOIN dbo.STATUS_TYPE S ON S.STATUS_TYPE_ID = T.STATUS_TYPE_ID
		WHERE CONVERT(DATE, CASE WHEN T.STATUS_TYPE_ID = 3 THEN T.CLOSE_DATE ELSE T.LAST_UPDATED END) BETWEEN @PARM_START AND @PARM_STOP
			AND T.STATUS_TYPE_ID IN (3, 4, 5, 6, 7)
			AND T.DELETED = 0
			AND P1 IN (@PARM_P1)
			AND T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY)
		GROUP BY P1
				, CASE WHEN T.STATUS_TYPE_ID = 3 -- Closed
					THEN DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.CLOSE_DATE)) - 7), CONVERT(DATE, T.CLOSE_DATE)) 
					ELSE DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.LAST_UPDATED)) - 7), CONVERT(DATE, T.LAST_UPDATED)) END
				, S.STATUS_TYPE_NAME
		) A
			PIVOT
			(
				SUM(TICKET_CT) FOR STATUS_NAME IN ([Start], [Open], [Closed], [Cancelled], [Resolved], [Stalled], [Review])
			) P
	GROUP BY P1				
			, L1			
			, WE

;WITH CTE
AS
(						
	SELECT	P1
			, WE
			, [Start]
			, [Start] + [Open] - ([Cancelled] + [Resolved] + [Closed]) AS CALC_Balance
	FROM #TBL_FINAL 
	WHERE WE = DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START))

	UNION ALL
	SELECT	T.P1
			, T.WE
			, CTE.CALC_Balance AS [Start]
			, T.[Start] + T.[Open] - (T.[Cancelled] + T.[Resolved] + T.[Closed]) + CTE.CALC_Balance AS CALC_Balance
	FROM CTE
		INNER JOIN #TBL_FINAL T ON T.P1 = CTE.P1
							AND T.WE = DATEADD(WEEK, 1, CTE.WE)
)

 --SELECT * FROM CTE

UPDATE T
SET T.[Start]		= CTE.[Start]
	, T.[Balance]	= CTE.CALC_Balance
FROM #TBL_FINAL T
	INNER JOIN CTE ON CTE.P1 = T.P1
					AND CTE.WE = T.WE

INSERT INTO #TBL_FINAL
	SELECT	0 AS P1
			, 'Total Department' AS L1
			, WE
			, COALESCE(SUM([Start]), 0)		AS [Start]	
			, COALESCE(SUM([Open]), 0)		AS [Open]	
			, COALESCE(SUM([Stalled]), 0)	AS [Stalled]	
			, COALESCE(SUM([Review]), 0)	AS [Review]	
			, COALESCE(SUM([Cancelled]), 0)	AS [Cancelled]
			, COALESCE(SUM([Resolved]), 0)	AS [Resolved]
			, COALESCE(SUM([Closed]), 0)	AS [Closed]	
			, COALESCE(SUM([Balance]), 0)	AS [Balance]
			, 0								AS [BalanceTrend]		
			, 0								AS [OpenTrend]			
			, 0								AS [ClosedTrend]			
	FROM #TBL_FINAL
	GROUP BY WE

-- Create Trend Line
UPDATE D
SET	D.[BalanceTrend]	= V.BalanceTrend
	, D.[OpenTrend]		= V.OpenTrend
	, D.[ClosedTrend]	= V.ClosedTrend
FROM #TBL_FINAL D
	INNER JOIN
		(
			SELECT	ID
					, WE
					, (BalanceSLOPE * ID) + BalanceINTERCEPT AS BalanceTrend
					, (OpenSLOPE * ID) + OpenINTERCEPT AS OpenTrend
					, (ClosedSLOPE * ID) + ClosedINTERCEPT AS ClosedTrend
			FROM
			(
				SELECT	ROW_NUMBER() OVER (ORDER BY WE) AS ID
						, WE
						, BalanceSLOPE
						, BalanceINTERCEPT
						, OpenSLOPE
						, OpenINTERCEPT
						, ClosedSLOPE
						, ClosedINTERCEPT

				FROM #TBL_FINAL
					CROSS JOIN
						(
							SELECT	CASE WHEN (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) = 0 THEN 0 ELSE (COUNT(*) * SUM(X.SumX * X.[Balance]) - (SUM(X.SumX) * SUM(X.[Balance])))/ (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) END AS BalanceSLOPE
									, CASE WHEN (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2))= 0 THEN 0 ELSE (SUM(X.[Balance]) - ((COUNT(*) * SUM(X.SumX * X.[Balance]) - (SUM(X.SumX) * SUM(X.[Balance]))) / (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) * SUM(X.SumX))) / COUNT(*) END AS BalanceINTERCEPT
							
									, CASE WHEN (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2))  = 0 THEN 0 ELSE (COUNT(*) * SUM(X.SumX * X.[Open]) - (SUM(X.SumX) * SUM(X.[Open]))) / (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) END AS OpenSLOPE
									, CASE WHEN (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) = 0 THEN 0 ELSE (SUM(X.[Open]) - ((COUNT(*) * SUM(X.SumX * X.[Open]) - SUM(X.SumX) * SUM(X.[Open])) / (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) * SUM(X.SumX))) / COUNT(*) END AS OpenINTERCEPT
							
									, CASE WHEN (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2))  = 0 THEN 0 ELSE (COUNT(*) * SUM(X.SumX * X.[Closed]) - SUM(X.SumX) * SUM(X.[Closed])) / (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) END AS ClosedSLOPE
									, CASE WHEN (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) = 0 THEN  0 ELSE (SUM(X.[Closed]) - ((COUNT(*) * SUM(X.SumX * X.[Closed]) - SUM(X.SumX) * SUM(X.[Closed])) / (COUNT(*) * SUM(X.SumX * X.SumX) - POWER(SUM(X.SumX), 2)) * SUM(X.SumX))) / COUNT(*) END	AS ClosedINTERCEPT
							FROM
							(
								SELECT	ROW_NUMBER() OVER (ORDER BY WE) AS SumX
										, WE
										, [Balance]
										, [Open]
										, [Closed]
								FROM #TBL_FINAL
								WHERE P1 = 0
							) X
						) C
				WHERE P1 = 0
			) T
		) V ON V.WE = D.WE
	WHERE D.P1 = 0

SELECT	* 
		, CASE P1
			WHEN 0 THEN 'Red'
			WHEN 2 THEN 'DarkBlue'
			WHEN 22 THEN 'Orange' END AS Dept_Color
		, CASE WHEN P1 = 0 THEN 'DarkBlue' END AS Open_Color
		, CASE WHEN P1 = 0 THEN 'Orange' END AS Closed_Color
		, CASE WHEN P1 = 0 THEN 'Red' END AS Balance_Color
		, CASE WHEN P1 = 0 THEN 'Black' END AS Tend_Color

FROM #TBL_FINAL
ORDER BY P1, WE
