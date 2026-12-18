--======================================================================================================================================================
-- INSERT new Budget Entry Types into dbo.DIM_BUDGET_ENTRYTYPE table
PRINT 'INSERT new Budget Entry Types into dbo.DIM_BUDGET_ENTRYTYPE table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_BUDGET_ENTRYTYPE (Budget_EntryType, DateAdded, DateModified)
	SELECT	DISTINCT entry_type	AS Budget_EntryType
			, GETDATE()			AS DateAdded
			, GETDATE()			AS DateModified
	FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW] B
		LEFT OUTER JOIN dbo.DIM_BUDGET_ENTRYTYPE DIM ON DIM.Budget_EntryType = B.entry_type COLLATE Latin1_General_100_CI_AS
	WHERE DIM.ID IS NULL

--======================================================================================================================================================
-- INSERT new Budget Entry Types into dbo.DIM_BUDGET_PLANTYPE table
PRINT 'INSERT new Budget Plan Types into dbo.DIM_BUDGET_PLANTYPE table: ' + CONVERT(VARCHAR(27), GETDATE())
INSERT INTO dbo.DIM_BUDGET_PLANTYPE (PlanSort, Budget_PlanType, DateAdded, DateModified)
	SELECT ROW_NUMBER() OVER (PARTITION BY B1.AccountingPeriodYear ORDER BY B1.TimeStamp DESC) AS PlanSort
			, B1.Budget_PlanType
			, GETDATE()	AS DateAdded
			, GETDATE()	AS DateModified
	FROM
	(
		SELECT	CONVERT(INT, B.timestamp) AS TimeStamp
				, ROW_NUMBER() OVER (PARTITION BY B.plan_type ORDER BY B.timestamp DESC) AS ROW_NO
				, D.AccountingPeriodYear
				, B.plan_type	AS Budget_PlanType
		FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW] B
			INNER JOIN dbo.DIM_DATES D ON D.FullDate = B.month_date
		WHERE B.entry_type = 'PLAN'
	) B1
		LEFT OUTER JOIN dbo.DIM_BUDGET_PLANTYPE DIM ON DIM.Budget_PlanType = B1.Budget_PlanType COLLATE Latin1_General_100_CI_AS
	WHERE ROW_NO = 1
		AND DIM.ID IS NULL

--======================================================================================================================================================
-- INSERT and UPDATE Budget  dbo.FACT_NAV_BUDGET table
TRUNCATE TABLE dbo.FACT_NAV_BUDGET
PRINT 'INSERT and UPDATE Budget into dbo.FACT_NAV_BUDGET table: ' + CONVERT(VARCHAR(27), GETDATE())

INSERT INTO dbo.FACT_NAV_BUDGET (Plan_Type_ID, Entry_Type_ID, DIM1, DIM2, DateKey, Amount)
	SELECT	BP.ID AS Plan_Type_ID
			, BE.ID AS Entry_Type_ID
			, '50'	COLLATE Latin1_General_100_CI_AS AS DIM1
			, '540'	COLLATE Latin1_General_100_CI_AS AS DIM2
			, D.DateKey
			, CONVERT(DEC(10,2), ABS(B.rev_audio)) AS Amount
	FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW] B
		INNER JOIN dbo.DIM_DATES D ON D.FullDate = B.month_date
		INNER JOIN dbo.DIM_BUDGET_ENTRYTYPE BE ON BE.Budget_EntryType = B.entry_type COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.DIM_BUDGET_PLANTYPE BP ON BP.Budget_PlanType = B.plan_type COLLATE Latin1_General_100_CI_AS
		--INNER JOIN
		--	(
		--		SELECT month_date
		--				, entry_type
		--				, MAX(CONVERT(INT, timestamp)) AS MAX_TimeStamp
		--		FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW]
		--		GROUP BY month_date
		--				, entry_type
		--	) M ON M.month_date = B.month_date
		--		AND M.entry_type = B.entry_type
		--		AND M.MAX_TimeStamp = CONVERT(INT, timestamp)

	UNION ALL
	SELECT	BP.ID AS Plan_Type_ID
			, BE.ID AS Entry_Type_ID
			, '50'	COLLATE Latin1_General_100_CI_AS AS DIM1
			, '550'	COLLATE Latin1_General_100_CI_AS AS DIM2
			, D.DateKey
			, CONVERT(DEC(10,2), ABS(B.rev_mmp)) AS Amount
	FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW] B
		INNER JOIN dbo.DIM_DATES D ON D.FullDate = B.month_date
		INNER JOIN dbo.DIM_BUDGET_ENTRYTYPE BE ON BE.Budget_EntryType = B.entry_type COLLATE Latin1_General_100_CI_AS
		INNER JOIN dbo.DIM_BUDGET_PLANTYPE BP ON BP.Budget_PlanType = B.plan_type COLLATE Latin1_General_100_CI_AS
		--INNER JOIN
		--	(
		--		SELECT month_date
		--				, entry_type
		--				, MAX(CONVERT(INT, timestamp)) AS MAX_TimeStamp
		--		FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW]
		--		GROUP BY month_date
		--				, entry_type
		--	) M ON M.month_date = B.month_date
		--		AND M.entry_type = B.entry_type
		--		AND M.MAX_TimeStamp = CONVERT(INT, timestamp)
	ORDER BY D.DateKey
			, BP.ID
			, BE.ID

