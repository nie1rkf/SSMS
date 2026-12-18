USE [MIS_Reports]
GO

/****** Object:  View [dbo].[uv_Tableau_NAV_Budget]    Script Date: 7/5/2019 11:07:28 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


--CREATE VIEW [dbo].[uv_Tableau_NAV_Budget]
--AS
	SELECT	D.DateKey				AS DateKey
			, BPT.ID	AS Budget_PlanID
			, BET.ID	AS Budget_EntryID
			,'50'	COLLATE Latin1_General_100_CI_AS AS DIM1
			,'540'	COLLATE Latin1_General_100_CI_AS AS DIM2
			, CONVERT(DEC(10,2), ABS(B.rev_audio)) AS Amount
	FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW] B
		INNER JOIN EXM_DW001.dbo.DIM_BUDGET_PLANTYPE BPT ON BPT.Budget_PlanType = B.plan_type COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_DW001.dbo.DIM_BUDGET_ENTRYTYPE BET ON BET.Budget_EntryType = B.entry_type COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.AccountingPeriodStartDate = B.month_date
		INNER JOIN
			(
				SELECT month_date
						, entry_type
						, MAX(CONVERT(INT, timestamp)) AS MAX_TimeStamp
				FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW]
				GROUP BY month_date
						, entry_type
			) M ON M.month_date = B.month_date
				AND M.entry_type = B.entry_type
				AND M.MAX_TimeStamp = CONVERT(INT, timestamp)

	UNION ALL
	SELECT	D.DateKey				AS DateKey
			, BPT.ID	AS Budget_PlanID
			, BET.ID	AS Budget_EntryID
			,'50'	COLLATE Latin1_General_100_CI_AS AS DIM1
			,'550'	COLLATE Latin1_General_100_CI_AS AS DIM2
			, CONVERT(DEC(10,2), ABS(B.rev_mmp)) AS Amount
	FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW] B
		INNER JOIN EXM_DW001.dbo.DIM_BUDGET_PLANTYPE BPT ON BPT.Budget_PlanType = B.plan_type COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_DW001.dbo.DIM_BUDGET_ENTRYTYPE BET ON BET.Budget_EntryType = B.entry_type COLLATE Latin1_General_100_CI_AS
		INNER JOIN EXM_DW001.dbo.DIM_DATES D ON D.AccountingPeriodStartDate = B.month_date
		INNER JOIN
			(
				SELECT month_date
						, entry_type
						, MAX(CONVERT(INT, timestamp)) AS MAX_TimeStamp
				FROM EXM_NAVISION.dbo.[Examinetics$EXM_Budget_NEW]
				GROUP BY month_date
						, entry_type
			) M ON M.month_date = B.month_date
				AND M.entry_type = B.entry_type
				AND M.MAX_TimeStamp = CONVERT(INT, timestamp)

GO


--240	Data Control & Processing (DCP)
--520	Professional Services
--570	NESS
