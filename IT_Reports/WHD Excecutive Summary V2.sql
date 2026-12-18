
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_P1		INT
DECLARE @PARM_PRIORITY	INT

SET @PARM_START		= '12/28/2014'
--SET @PARM_START		= '3/22/2015'
SET @PARM_STOP		= '3/28/2015'
SET @PARM_P1		= 1		-- 1 = DMS; 2 = HD Corp; 3 = Development
--SET @PARM_PRIORITY	= 4

DECLARE @TBL_FINAL TABLE
(
	P1				INT
	, L1			VARCHAR(80)
	, WE			DATETIME
	, [Start]		INT
	, [Open]		INT
	, [Stalled]		INT
	, [Review]		INT
	, [Cancelled]	INT
	, [Resolved]	INT
	, [Closed]		INT
	, [Balance]		INT
)

INSERT INTO @TBL_FINAL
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
			, 0								AS [Balance]		
	FROM
	(
	-------------------------------------------------------------------------------------------------------------------------------
	--  Start with the opening week's balances before PARM_START for status of OPEN, STALLED, REVIEW
	--  Add CLOSED, RESOLVED and CANCELLED for tickets opened before @PARM_START but last updated during the first week
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		SELECT 	P1
				, L1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START)) AS WE
				, 'Start' AS STATUS_NAME
				, COUNT(JOB_TICKET_ID) AS TICKET_CT
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, P1.PROBLEM_TYPE_NAME AS L1
					, JT.REPORT_DATE
					, JT.LAST_UPDATED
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
					, P1.PROBLEM_TYPE_NAME AS L1
					, JT.REPORT_DATE
					, JT.LAST_UPDATED
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL
		) T
		WHERE ((CONVERT(DATE, T.REPORT_DATE) < @PARM_START
				AND T.STATUS_TYPE_ID IN (1, 6, 7))
			OR (CONVERT(DATE, T.REPORT_DATE) < @PARM_START
				AND CONVERT(DATE, T.LAST_UPDATED) > @PARM_START
				AND T.STATUS_TYPE_ID IN (3, 4, 5)))
			AND T.DELETED = 0
			AND P1 IN (@PARM_P1)
			AND (T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY) 
				OR (T.PRIORITY_TYPE_ID IN (1, 2, 3, 4) AND @PARM_PRIORITY IS NULL))
		GROUP BY P1
				, L1

	-------------------------------------------------------------------------------------------------------------------------------
	--	Query all OPEN tickets for each WE
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		UNION ALL
		SELECT 	P1
				, L1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.REPORT_DATE)) - 7), CONVERT(DATE, T.REPORT_DATE)) AS WE
				, 'Open' AS STATUS_NAME
				, COUNT(JOB_TICKET_ID) AS TICKET_CT
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, P1.PROBLEM_TYPE_NAME AS L1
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
					, P1.PROBLEM_TYPE_NAME AS L1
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
		) T
		WHERE CONVERT(DATE, T.REPORT_DATE) BETWEEN @PARM_START AND @PARM_STOP
			AND T.STATUS_TYPE_ID IN (1, 3, 4, 5, 6, 7)
			AND T.DELETED = 0
			AND P1 IN (@PARM_P1)
			AND (T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY) 
				OR (T.PRIORITY_TYPE_ID IN (1, 2, 3, 4) AND @PARM_PRIORITY IS NULL))
		GROUP BY P1
				, L1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.REPORT_DATE)) - 7), CONVERT(DATE, T.REPORT_DATE))

	-------------------------------------------------------------------------------------------------------------------------------
	--  Query all tickets status other than OPEN using STATUS_TYPE_ID IN (3, 4, 5, 6, 7)
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		UNION ALL
		SELECT 	P1
				, L1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.LAST_UPDATED)) - 7), CONVERT(DATE, T.LAST_UPDATED)) AS WE
				, S.STATUS_TYPE_NAME AS STATUS_NAME
				, COUNT(JOB_TICKET_ID) AS TICKET_CT
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID AS P1
					, P1.PROBLEM_TYPE_NAME AS L1
					, JT.LAST_UPDATED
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
					, P1.PROBLEM_TYPE_NAME AS L1
					, JT.LAST_UPDATED
					, JT.STATUS_TYPE_ID
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, JT.PRIORITY_TYPE_ID
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL
		) T
			INNER JOIN dbo.STATUS_TYPE S ON S.STATUS_TYPE_ID = T.STATUS_TYPE_ID
		WHERE CONVERT(DATE, T.LAST_UPDATED) BETWEEN @PARM_START AND @PARM_STOP
			AND T.STATUS_TYPE_ID IN (3, 4, 5, 6, 7)
			AND T.DELETED = 0
			AND P1 IN (@PARM_P1)
			AND (T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY) 
				OR (T.PRIORITY_TYPE_ID IN (1, 2, 3, 4) AND @PARM_PRIORITY IS NULL))
		GROUP BY P1
				, L1
				, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.LAST_UPDATED)) - 7), CONVERT(DATE, T.LAST_UPDATED))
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
	FROM @TBL_FINAL 
	WHERE WE = DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START))

	UNION ALL
	SELECT	T.P1
			, T.WE
			, CTE.CALC_Balance AS [Start]
			, T.[Start] + T.[Open] - (T.[Cancelled] + T.[Resolved] + T.[Closed]) + CTE.CALC_Balance AS CALC_Balance
	FROM CTE
		INNER JOIN @TBL_FINAL T ON T.P1 = CTE.P1
							AND T.WE = DATEADD(WEEK, 1, CTE.WE)
)

 --SELECT * FROM CTE

UPDATE T
SET T.[Start]		= CTE.[Start]
	, T.[Balance]	= CTE.CALC_Balance
FROM @TBL_FINAL T
	INNER JOIN CTE ON CTE.P1 = T.P1
					AND CTE.WE = T.WE

INSERT INTO @TBL_FINAL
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
	FROM @TBL_FINAL
	GROUP BY WE

SELECT * 
FROM @TBL_FINAL
ORDER BY P1, WE
