
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_P1		INT
DECLARE @PARM_PRIORITY	INT

SET @PARM_START		= '3/22/2015'
SET @PARM_STOP		= '3/28/2015'
SET @PARM_P1		= 1		-- 1 = DMS; 2 = HD Corp; 3 = Development
--SET @PARM_PRIORITY	= 5

--DECLARE @TBL_BILLING TABLE
--(
--	P1				INT
--	, P2			INT
--	, P3			INT
--	, BILL_MINUTES	INT
--)

--DECLARE @TBL_FINAL TABLE
--(
--	P1				INT
--	, L1			VARCHAR(80)
--	, P2			INT
--	, L2			VARCHAR(80)
--	, P3			INT
--	, L3			VARCHAR(80)
--	, WE			DATETIME
--	, [Start]		INT
--	, [Open]		INT
--	, [Stalled]		INT
--	, [Review]		INT
--	, [Cancelled]	INT
--	, [Resolved]	INT
--	, [Closed]		INT
--	, [Balance]		INT
--	, BILL_MINUTES	INT
--)

--INSERT INTO @TBL_FINAL
	--SELECT	P1				
	--		, L1
	--		, P2	
	--		, L2
	--		, P3	
	--		, L3
	--		, WE
	--		, COALESCE(SUM([Start]), 0)		AS [Start]	
	--		, COALESCE(SUM([Open]), 0)		AS [Open]	
	--		, COALESCE(SUM([Stalled]), 0)	AS [Stalled]	
	--		, COALESCE(SUM([Review]), 0)	AS [Review]	
	--		, COALESCE(SUM([Cancelled]), 0)	AS [Cancelled]
	--		, COALESCE(SUM([Resolved]), 0)	AS [Resolved]
	--		, COALESCE(SUM([Closed]), 0)	AS [Closed]	
	--		, 0								AS [Balance]
	--		, 0								AS BILL_MINUTES
	
	--FROM
	--(
	-------------------------------------------------------------------------------------------------------------------------------
	--  Start with the opening week's balances before the start date and during start date's WE
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		--SELECT	P1				
		--		, L1
		--		, P2	
		--		, L2
		--		, P3	
		--		, L3
		--		, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START)) AS WE
		--		, 'Start' AS STATUS_NAME
		--		, COUNT(JOB_TICKET_ID) AS TICKET_CT
		--FROM
		--(
		select *
		from
		(
			SELECT 	P1.PROBLEM_TYPE_ID		AS P1
					, P1.PROBLEM_TYPE_NAME	AS L1
					, P2.PROBLEM_TYPE_ID	AS P2
					, P2.PROBLEM_TYPE_NAME	AS L2
					, P3.PROBLEM_TYPE_ID	AS P3
					, P3.PROBLEM_TYPE_NAME	AS L3
					, T.LAST_NAME + ', ' + T.FIRST_NAME AS TECH
					, JT.REPORT_DATE
					, JT.LAST_UPDATED
					, JT.SUBJECT
					, JT.STATUS_TYPE_ID
					, S.STATUS_TYPE_NAME
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, P.PRIORITY_TYPE_NAME
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.TECH T ON T.CLIENT_ID = JT.ASSIGNED_TECH_ID
				INNER JOIN dbo.STATUS_TYPE S ON S.STATUS_TYPE_ID = JT.STATUS_TYPE_ID
				INNER JOIN dbo.PRIORITY_TYPE P ON P.PRIORITY_TYPE_ID = JT.PRIORITY_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P2 ON P2.PROBLEM_TYPE_ID = P3.PARENT_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P2.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL

	--  Insert where there are 2 levels of Problem Types
			UNION ALL
			SELECT 	P1.PROBLEM_TYPE_ID		AS P1
					, P1.PROBLEM_TYPE_NAME	AS L1
					, NULL					AS P2
					, NULL					AS L2
					, P3.PROBLEM_TYPE_ID	AS P3
					, P3.PROBLEM_TYPE_NAME	AS L3
					, T.LAST_NAME + ', ' + T.FIRST_NAME AS TECH
					, JT.REPORT_DATE
					, JT.LAST_UPDATED
					, JT.SUBJECT
					, JT.STATUS_TYPE_ID
					, S.STATUS_TYPE_NAME
					, JT.JOB_TICKET_ID
					, JT.DELETED
					, P.PRIORITY_TYPE_NAME
			FROM dbo.JOB_TICKET JT
				INNER JOIN dbo.TECH T ON T.CLIENT_ID = JT.ASSIGNED_TECH_ID
				INNER JOIN dbo.STATUS_TYPE S ON S.STATUS_TYPE_ID = JT.STATUS_TYPE_ID
				INNER JOIN dbo.PRIORITY_TYPE P ON P.PRIORITY_TYPE_ID = JT.PRIORITY_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
				INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
											AND P1.PARENT_ID IS NULL
											AND P1.GROUP_ID IS NOT NULL
		) T
		where p1 = 2
		AND T.STATUS_TYPE_ID IN (1, 2, 6, 7, 9)
		AND T.DELETED = 0
		ORDER BY TECH
				, REPORT_DATE
		--SELECT * FROM dbo.TECH 
		--select * from dbo.STATUS_TYPE
		--WHERE ((CONVERT(DATE, T.REPORT_DATE) < @PARM_START
		--		AND T.STATUS_TYPE_ID IN (1, 6, 7))
		--	OR (CONVERT(DATE, T.REPORT_DATE) < @PARM_START
		--		AND CONVERT(DATE, T.LAST_UPDATED) > @PARM_START
		--		AND T.STATUS_TYPE_ID IN (3, 4, 5)))
		--	AND T.DELETED = 0
		--	AND P1 IN (@PARM_P1)
		--	AND (T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY) 
		--		OR (T.PRIORITY_TYPE_ID IN (1, 2, 3, 4) AND @PARM_PRIORITY IS NULL))
		--GROUP BY P1	
		--		 , L1
		--		 , P2
		--		 , L2
		--		 , P3
		--		 , L3

	-------------------------------------------------------------------------------------------------------------------------------
	--	Query all OPEN tickets for each WE
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		--UNION ALL
		--SELECT	P1				
		--		, L1
		--		, P2	
		--		, L2
		--		, P3	
		--		, L3
		--		, CASE	WHEN CONVERT(DATE, T.REPORT_DATE) < CONVERT(DATE, @PARM_START) 
		--				THEN DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START)) 
		--				ELSE DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.REPORT_DATE)) - 7), CONVERT(DATE, T.REPORT_DATE)) END AS WE
		--		, 'Open' AS STATUS_NAME
		--		, COUNT(JOB_TICKET_ID) AS TICKET_CT
/*
		select *
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID		AS P1
					, P1.PROBLEM_TYPE_NAME	AS L1
					, P2.PROBLEM_TYPE_ID	AS P2
					, P2.PROBLEM_TYPE_NAME	AS L2
					, P3.PROBLEM_TYPE_ID	AS P3
					, P3.PROBLEM_TYPE_NAME	AS L3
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
			SELECT 	P1.PROBLEM_TYPE_ID		AS P1
					, P1.PROBLEM_TYPE_NAME	AS L1
					, NULL					AS P2
					, NULL					AS L2
					, P3.PROBLEM_TYPE_ID	AS P3
					, P3.PROBLEM_TYPE_NAME	AS L3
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
		where p1 = 2
		--WHERE CONVERT(DATE, T.REPORT_DATE) BETWEEN @PARM_START AND @PARM_STOP
		--	AND T.STATUS_TYPE_ID IN (1, 3, 4, 5, 6, 7)
		--	AND T.DELETED = 0
		--	AND P1 = 2 --IN (@PARM_P1)
		--	AND (T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY) 
		--		OR (T.PRIORITY_TYPE_ID IN (1, 2, 3, 4) AND @PARM_PRIORITY IS NULL))
		--GROUP BY P1	
		--		, L1
		--		, P2
		--		, L2
		--		, P3
		--		, L3
		--		, CASE	WHEN CONVERT(DATE, T.REPORT_DATE) < CONVERT(DATE, @PARM_START) 
		--				THEN DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START)) 
		--				ELSE DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.REPORT_DATE)) - 7), CONVERT(DATE, T.REPORT_DATE)) END
*/
/*
	-------------------------------------------------------------------------------------------------------------------------------
	--  Query all tickets status other than OPEN using STATUS_TYPE_ID IN (3, 4, 5, 6, 7)
	--  Insert where there are 3 levels of Problem Types
	-------------------------------------------------------------------------------------------------------------------------------
		UNION ALL
		--SELECT	P1				
		--		, L1
		--		, P2	
		--		, L2
		--		, P3	
		--		, L3
		--		, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.LAST_UPDATED)) - 7), CONVERT(DATE, T.LAST_UPDATED)) AS WE
		--		, S.STATUS_TYPE_NAME AS STATUS_NAME
		--		, COUNT(JOB_TICKET_ID) AS TICKET_CT
		select *
		FROM
		(
			SELECT 	P1.PROBLEM_TYPE_ID		AS P1
					, P1.PROBLEM_TYPE_NAME	AS L1
					, P2.PROBLEM_TYPE_ID	AS P2
					, P2.PROBLEM_TYPE_NAME	AS L2
					, P3.PROBLEM_TYPE_ID	AS P3
					, P3.PROBLEM_TYPE_NAME	AS L3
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
			SELECT 	P1.PROBLEM_TYPE_ID		AS P1
					, P1.PROBLEM_TYPE_NAME	AS L1
					, NULL					AS P2
					, NULL					AS L2
					, P3.PROBLEM_TYPE_ID	AS P3
					, P3.PROBLEM_TYPE_NAME	AS L3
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
	--	GROUP BY P1	
	--			 , L1
	--			 , P2
	--			 , L2
	--			 , P3
	--			 , L3
	--			, DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, T.LAST_UPDATED)) - 7), CONVERT(DATE, T.LAST_UPDATED))
	--			, S.STATUS_TYPE_NAME
	--	) A
	--		PIVOT
	--		(
	--			SUM(TICKET_CT) FOR STATUS_NAME IN ([Start], [Open], [Closed], [Cancelled], [Resolved], [Stalled], [Review])
	--		) P
	--GROUP BY P1	
	--		, L1
	--		, P2
	--		, L2
	--		, P3
	--		, L3
	--		, WE
*/
/*
;WITH CTE
AS
(						
	SELECT	P1
			, P2
			, P3
			, WE
			, [Start]
			, [Start] + [Open] - ([Cancelled] + [Resolved] + [Closed]) AS CALC_Balance
	FROM @TBL_FINAL 
	WHERE WE = DATEADD(dd,-(DATEPART(dw, CONVERT(DATE, @PARM_START)) - 7), CONVERT(DATE, @PARM_START))

	UNION ALL
	SELECT	T.P1
			, T.P2
			, T.P3
			, T.WE
			, CTE.CALC_Balance AS [Start]
			, T.[Start] + T.[Open] - (T.[Cancelled] + T.[Resolved] + T.[Closed]) + CTE.CALC_Balance AS CALC_Balance
	FROM CTE
		INNER JOIN @TBL_FINAL T ON T.P1 = CTE.P1
								AND T.P3 = CTE.P3
								AND T.WE = DATEADD(WEEK, 1, CTE.WE)
)

--SELECT * FROM CTE

UPDATE T
SET T.[Start]		= CTE.[Start]
	, T.[Balance]	= CTE.CALC_Balance
FROM @TBL_FINAL T
	INNER JOIN CTE ON CTE.P1 = T.P1
					AND CTE.P3 = T.P3
					AND CTE.WE = T.WE

INSERT INTO @TBL_BILLING
	SELECT	P1
			, P2
			, P3
			, SUM(BILL_MINUTES) AS BILL_MINUTES
	FROM
	(
		SELECT 	P1.PROBLEM_TYPE_ID		AS P1
				, P2.PROBLEM_TYPE_ID	AS P2
				, P3.PROBLEM_TYPE_ID	AS P3
				, JT.DELETED
				, JT.REPORT_DATE
				, JT.PRIORITY_TYPE_ID
				, JT.JOB_TICKET_ID
				, TN.BILL_MINUTES		AS BILL_MINUTES
		FROM dbo.JOB_TICKET JT
			INNER JOIN 
				(
					SELECT	JOB_TICKET_ID
							, SUM(BILLING_MINUTES) AS BILL_MINUTES
					FROM dbo.TECH_NOTE 
					GROUP BY JOB_TICKET_ID
				) TN ON TN.JOB_TICKET_ID = JT.JOB_TICKET_ID
			INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
			INNER JOIN dbo.PROBLEM_TYPE P2 ON P2.PROBLEM_TYPE_ID = P3.PARENT_ID
			INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P2.PARENT_ID
										AND P1.PARENT_ID IS NULL
										AND P1.GROUP_ID IS NOT NULL

		UNION ALL
		SELECT 	P1.PROBLEM_TYPE_ID		AS P1
				, NULL					AS P2
				, P3.PROBLEM_TYPE_ID	AS P3
				, JT.DELETED
				, JT.REPORT_DATE
				, JT.PRIORITY_TYPE_ID
				, JT.JOB_TICKET_ID
				, TN.BILL_MINUTES		AS BILL_MINUTES
		FROM dbo.JOB_TICKET JT
			INNER JOIN 
				(
					SELECT	JOB_TICKET_ID
							, SUM(BILLING_MINUTES) AS BILL_MINUTES
					FROM dbo.TECH_NOTE 
					GROUP BY JOB_TICKET_ID
				) TN ON TN.JOB_TICKET_ID = JT.JOB_TICKET_ID
			INNER JOIN dbo.PROBLEM_TYPE P3 ON P3.PROBLEM_TYPE_ID = JT.PROBLEM_TYPE_ID
			INNER JOIN dbo.PROBLEM_TYPE P1 ON P1.PROBLEM_TYPE_ID = P3.PARENT_ID
										AND P1.PARENT_ID IS NULL
										AND P1.GROUP_ID IS NOT NULL
	) T
	WHERE CONVERT(DATE, T.REPORT_DATE) BETWEEN CONVERT(DATE, @PARM_START) AND CONVERT(DATE, @PARM_STOP)
		AND T.DELETED = 0
		AND T.P1 IN (@PARM_P1)
		--AND T.PRIORITY_TYPE_ID IN (@PARM_PRIORITY)
		AND T.PRIORITY_TYPE_ID IN (1,2,3,4)
	GROUP BY P1
			, P2
			, P3

-- SELECT * FROM @TBL_BILLING

UPDATE T
SET T.BILL_MINUTES = B.BILL_MINUTES
FROM @TBL_FINAL T
	INNER JOIN @TBL_BILLING B ON B.P1 = T.P1
							AND B.P3 = T.P3

SELECT * 
FROM @TBL_FINAL
ORDER BY P1, P2, P3
*/