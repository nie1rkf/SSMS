--SELECT DISTINCT AccountingPeriodYear AS YR
--		, AccountingPeriodName AS PeriodName
--		, AccountingPeriodStartDate AS PeriodStart
--		, AccountingPeriodStopDate AS PeriodStop
--FROM MIS_Reports.dbo.Tableau_DimDate 
--WHERE AccountingPeriodYear BETWEEN YEAR(GETDATE()) - 1 AND YEAR(GETDATE()) + 1
--ORDER BY AccountingPeriodYear DESC, AccountingPeriodStartDate DESC

--DELETE
--FROM MIS_Reports.dbo.Tableau_DimDate
--WHERE AccountingPeriodYear = 2025

insert into MIS_Reports.dbo.Tableau_DimDate
		SELECT	CONVERT(INT, REPLACE(CONVERT(DATE, D.DTE), '-', '')) AS DateKey
				, CONVERT(DATETIME, D.DTE) AS FullDate
				, MIS_Reports.dbo.uf_NAV_AccountingPeriod(D.DTE) + ' ' + CONVERT(VARCHAR(4), MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(D.DTE)) collate Latin1_General_100_CI_AS  AS AccountingPeriodName
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(D.DTE) AS AccountingPeriodYear
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(D.DTE) AS AccountingPeriodYearStartDate
				, CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStop(D.DTE))) AS AccountingPeriodYearStopDate
				, CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (1, 2, 3) THEN 1
						WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (4, 5, 6) THEN 2
						WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (7, 8, 9) THEN 3
						WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) IN (10, 11, 12) THEN 4 END AS AccountingPeriodQuarter
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(D.DTE) AS AccountingPeriodNumber
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodMonth(D.DTE) AS AccountingPeriodMonth
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodStart(D.DTE) AS AccountingPeriodStartDate
				, CONVERT(DATETIME, CONVERT(DATE, MIS_Reports.dbo.uf_NAV_AccountingPeriodStop(D.DTE))) AS AccountingPeriodStopDate
				, DATEADD(DAY, - DATEPART(WEEKDAY, D.DTE) + 1, D.DTE) AS WeekOf
				, MIS_Reports.dbo.uf_NAV_AccountingPeriodWeek(D.DTE) AS AccountingPeriodWeek
				, DATEPART(WEEKDAY, D.DTE) AS DayNumberOfWeek
				, DATENAME(WEEKDAY, D.DTE) AS EnglishDayNameOfWeek
				, (SELECT translation FROM DataPipe_PROD.dbo.uf_EXM_LanguageTranslation('DATES', 'WEEKDAYNAME', DATENAME(WEEKDAY, D.DTE), 'spa')) AS SpanishDayNameOfWeek
				, DAY(D.DTE) AS DayNumberOfMonth
				, DATEPART(DAYOFYEAR, D.DTE) AS DayNumberOfYear
				, DATENAME(MONTH, D.DTE) AS EnglishMonthName
				, (SELECT translation FROM DataPipe_PROD.dbo.uf_EXM_LanguageTranslation('DATES', 'MONTHNAME', DATENAME(MONTH, D.DTE), 'spa')) AS SpanishMonthName
				, YEAR(D.DTE) AS CalendarYear
				, MONTH(D.DTE) AS MonthNumberOfYear
				, CONVERT(DEC(10,2), MIS_Reports.dbo.uf_NAV_DateDays(D.DTE,D.DTE, 'FULL')) AS ProductionDays
				, MIS_Reports.dbo.uf_NAV_DateHoliday(DTE, 0) AS Holiday
		FROM
		(
			-- Change DATEADD(YEAR, -4, DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0)) to the year to change the start date of the VIEW
			SELECT	DATEADD(DAY, S.date_index - 1, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(YEAR, DATEDIFF(YEAR, 0, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 3, 0))) AS DTE
			FROM MIS_Reports.dbo.Date_Index S
			WHERE DATEADD(DAY, S.date_index - 1, MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(YEAR, DATEDIFF(YEAR, 0, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), 0))) <= MIS_Reports.dbo.uf_NAV_AccountingPeriodYearStart(DATEADD(YEAR, DATEDIFF(YEAR, 0, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 2, 0)) 
		) D
			LEFT OUTER JOIN MIS_Reports.dbo.Tableau_DimDate DIM ON DIM.DateKey = CONVERT(INT, REPLACE(CONVERT(DATE, D.DTE), '-', ''))
		--WHERE DIM.DateKey IS NULL
		WHERE MIS_Reports.dbo.uf_NAV_AccountingPeriodYear(D.DTE) = 2027

