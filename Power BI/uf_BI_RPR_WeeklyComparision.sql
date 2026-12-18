/*
USE [MIS_Reports]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[uf_BI_RPR_WeeklyComparision]
(
)

RETURNS @TBL_FINAL TABLE
(
	Period_No		INT
	, WE			DATETIME
	, Service_Sort	INT
	, Service_Type	VARCHAR(20)
	, RPR_revenue	DEC(10,0)
)

AS
BEGIN
*/
	DECLARE @TBL_WE TABLE
	(
		Period_No		INT
		, Period_Start	DATETIME
		, Period_Stop	DATETIME
		, WE_START		DATETIME
		, WE_STOP		DATETIME
	)

	--============================================================================================================
	-- Create CTE with all the dates within the parameter date range
	--============================================================================================================
	;WITH CTE
	AS
	(
		SELECT	Period_No
				, Period_Start
				, Period_Stop
				, WE_START
				, WE_STOP
		FROM
		(
			SELECT	dbo.uf_NAV_AccountingPeriodYear(period_start)	AS YR
					, dbo.uf_NAV_AccountingPeriodNo(period_start) AS Period_No
					, dbo.uf_NAV_AccountingPeriodYear(GETDATE()) AS Current_YR
					, dbo.uf_NAV_AccountingPeriodNo(GETDATE()) AS Current_Period
					, period_start	AS Period_Start
					, period_stop	AS Period_Stop
					, period_start AS WE_START
					, DATEADD(DAY, 6, period_start) AS WE_STOP
			FROM dbo.uv_NAV_AccountingPeriods
		) A
		WHERE (YEAR(GETDATE()) = YR AND Period_No BETWEEN Current_Period - 2 AND Current_Period)
			OR (CASE WHEN Current_Period - 2 < 1 THEN YEAR(GETDATE()) - 1 END = YR 
				AND Period_No BETWEEN CASE WHEN Current_Period - 2 < 1 THEN Current_Period + 12 - 2 END AND Current_Period + 12)


		UNION ALL
		SELECT	Period_No
				, Period_Start
				, Period_Stop
				, DATEADD(d, 7, WE_START) AS WE_START
 				, DATEADD(DAY, 7, WE_STOP) AS WE_STOP
		FROM CTE  
		WHERE WE_STOP < Period_Stop
	)

	INSERT INTO @TBL_WE
		SELECT	Period_No
				, Period_Start
				, Period_Stop
				, WE_START
				, WE_STOP
		FROM CTE

	--	SELECT * FROM #TBL_WE ORDER BY WE_START

	--INSERT INTO @TBL_FINAL
		SELECT	P.Period_No
				, P.WE_START AS WE
				, CASE WHEN R.Service_type = 'AUDIO' THEN 100
					WHEN R.Service_type = 'MMP' THEN 200
					WHEN R.Service_type = 'NESS' THEN 300
					WHEN R.Service_type = 'CLEARANCE' THEN 400
					WHEN R.Service_type = 'PROSVCS' THEN 1000
					WHEN R.Service_type = 'DATASVCS' THEN 2000
					WHEN R.Service_type = 'OTHER' THEN 3000 END AS Service_Sort
				, R.Service_type AS Service_Type
				, SUM(R.RPR_revenue) AS RPR_revenue
		FROM dbo.RPR_WO_DailyLog R
			INNER JOIN @TBL_WE P ON P.Period_Start <= R.service_date
								AND P.Period_Stop >= R.service_date
								AND P.WE_START = CONVERT(DATETIME, CONVERT(DATE, R.Log_Entry))
		WHERE R.[Status] NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST', 'CANCELLED')
		GROUP BY P.Period_No
				, P.WE_START
				, R.Service_type

		UNION ALL
		SELECT	Period_No
				, WE
				, Service_Sort
				, Service_Type
				, ROUND(SUM(RPR_revenue), 0) AS RPR_revenue
		FROM
		(
			SELECT	P.Period_No
					, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS WE
					, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
						WHEN WOH.service_type = 'MMP' THEN 200
						WHEN WOH.service_type = 'NESS' THEN 300
						WHEN WOH.service_type = 'CLEARANCE' THEN 400
						WHEN WOH.service_type = 'PROSVCS' THEN 1000
						WHEN WOH.service_type = 'DATASVCS' THEN 2000
						WHEN WOH.service_type = 'OTHER' THEN 3000 END AS Service_Sort
					, WOH.service_type AS Service_Type
					, WOH.No_ AS WOH_No
					, CASE WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
						THEN dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
						ELSE dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END AS RPR_revenue
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN 
					(
						SELECT	DISTINCT Period_No
								, Period_Start
								, Period_Stop
						FROM @TBL_WE 
						WHERE Period_No = dbo.uf_NAV_AccountingPeriodNo(GETDATE())
					) P ON S.Service_Date BETWEEN P.Period_Start AND P.Period_Stop
			WHERE S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST', 'CANCELLED')

			UNION ALL
			SELECT	P.Period_No
					, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS WE
					, 400 AS Service_Sort
					, 'CLEARANCE' AS Service_Type
					, WOH.No_ AS WOH_No
					, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
			FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN 
					(
						SELECT	DISTINCT Period_No
								, Period_Start
								, Period_Stop
						FROM @TBL_WE
						WHERE Period_No = dbo.uf_NAV_AccountingPeriodNo(GETDATE())
					) P ON S.Service_Date BETWEEN P.Period_Start AND P.Period_Stop
			WHERE S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST', 'CANCELLED')
				AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')			

		) B
		GROUP BY Period_No
				, WE
				, Service_Sort
				, Service_Type
		ORDER BY Period_No
				, WE_START
				, Service_Sort
--	RETURN
--END
--GO