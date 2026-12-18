DECLARE @PARM_START_LY	DATETIME
DECLARE @PARM_STOP_LY	DATETIME
DECLARE @PARM_START_TY	DATETIME
DECLARE @PARM_STOP_TY	DATETIME

SET @PARM_START_LY	= '12/28/2014'
SET @PARM_STOP_LY	= '12/26/2015'
SET @PARM_START_TY	= '12/27/2015'
SET @PARM_STOP_TY	= '12/31/2016'

;WITH CTE
AS
(
	SELECT	UNIT_No
			, UNIT_Type
			, Yr
			, Period
	FROM
	(
		SELECT	No_ AS UNIT_No
				, unit_type AS UNIT_Type
				, 2015 AS Yr
				, 1 AS Period
		FROM EXAM_PROD.dbo.[Examinetics$Fixed Asset]
		WHERE Blocked = 0
			AND Inactive = 0
			AND [Resource Type] = 2
			AND [Resource Group No_] <> ''

		UNION ALL
		SELECT	No_ AS UNIT_No
				, unit_type AS UNIT_Type
				, 2016 AS Yr
				, 1 AS Period
		FROM EXAM_PROD.dbo.[Examinetics$Fixed Asset]
		WHERE Blocked = 0
			AND Inactive = 0
			AND [Resource Type] = 2
			AND [Resource Group No_] <> ''
	) T1

	UNION ALL
	SELECT	UNIT_No
		, UNIT_Type
		, Yr
		, Period + 1 AS Period
	FROM CTE
	WHERE Period < 12
)

SELECT	CTE.UNIT_Type
		, CTE.UNIT_No
		, CTE.Yr
		, CTE.Period
		, T.RPR_Revenue
		, T.Unit_Days
		, T.OHS_Days
		, T.WO_No
FROM CTE
	LEFT OUTER JOIN
		(
			SELECT	Yr
					, Period
					, UNIT_No
					, CONVERT(DEC(10,1), SUM(Unit_Days))	AS Unit_Days
					, CONVERT(DEC(10,1), SUM(OHS_Days))		AS OHS_Days
					--, CONVERT(INT, ROUND(dbo.uf_NAV_RSE_Revenue(UNIT_No, NULL, PeriodStart, PeriodStop), 0)) AS RPR_Revenue
					, CONVERT(INT, ROUND(dbo.uf_NAV_WO_RPRRevenue_Clearance(WO_no, 'OPEN', NULL, 'ALL'), 0)) AS RPR_revenue
					, WO_No
			FROM
			(
				SELECT	DISTINCT R1.[Work Order No_] AS WO_No
						, dbo.uf_NAV_AccountingPeriodYear(R1.Date) AS Yr
						, dbo.uf_NAV_AccountingPeriodNo(R1.Date) AS Period
						, dbo.uf_NAV_AccountingPeriodStart(R1.Date) AS PeriodStart
						, dbo.uf_NAV_AccountingPeriodStop(R1.Date) AS PeriodStop
						, R1.No_ AS UNIT_No
						, dbo.uf_NAV_WOL_TotalDayRates(R1.[Work Order No_]) AS Unit_Days
						--, WOL.Unit_Days
						, dbo.uf_NAV_WOL_TotalOHSReq_Actual(R1.[Work Order No_]) AS OHS_Days
						--, OHS.OHS_Days
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] R1
/*					INNER JOIN
						(
							SELECT WO_No
									, SUM(Unit_Days) AS Unit_Days
							FROM
							(
								SELECT	[Work Order No_] AS WO_No
										, SUM(COALESCE(dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) *
														 CASE WHEN LEFT(No_, 4) = 'DAY-' THEN 1.0 ELSE 0.5 END, 0)) AS Unit_Days
								FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
								WHERE Type = 'CHARGE'
									AND (LEFT(No_, 4) = 'DAY-' OR LEFT(No_, 5) = 'HDAY-')
								GROUP BY [Work Order No_]

								UNION ALL
								SELECT	[Work Order No_] AS WO_No
										, SUM(COALESCE(dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]), 0)) AS Unit_Days
								FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
								WHERE Type = 'CHARGE' 
									AND No_ = 'XRAY MOBILE'
								GROUP BY [Work Order No_]
							) X
							GROUP BY WO_No
						) WOL ON WOL.WO_No = R1.[Work Order No_]
				
					INNER JOIN
						(
							SELECT	WO_No
									, SUM(OHS_Days) AS OHS_Days
							FROM
							(
								SELECT	WO_No
										, CASE WHEN OHS_Days = 0 THEN XRAY_OHS_Days ELSE OHS_Days END AS OHS_Days
								FROM
								(
									SELECT	[Work Order No_] AS WO_No
									, COALESCE((SELECT SUM(COALESCE(CHARGE.OHS_day * dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * CASE WHEN LEFT(No_, 4) = 'DAY-' THEN 1.0 ELSE 0.5 END, 0))
										FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] A
											INNER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = A.No_
										WHERE A.Type = 'CHARGE'
											AND CHARGE.OHS_day > 0
											AND (LEFT(No_, 4) = 'DAY-' OR LEFT(No_, 5) = 'HDAY-')
											AND A.[Work Order No_] = WOL.[Work Order No_]
										), 0) AS OHS_Days
									, COALESCE((SELECT SUM(COALESCE(CHARGE.OHS_day * dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * CASE WHEN No_ = 'XRAY MOBILE' THEN 1.0 ELSE 0 END, 0))
										FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] A
												INNER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = A.No_
										WHERE A.Type = 'CHARGE'
											AND CHARGE.OHS_day > 0
											AND No_ = 'XRAY MOBILE'
											AND A.[Work Order No_] = WOL.[Work Order No_]), 0) AS XRAY_OHS_Days
									FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
											INNER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
									WHERE WOL.Type = 'CHARGE'
										AND CHARGE.OHS_day > 0
										AND (LEFT(No_, 4) = 'DAY-' OR LEFT(No_, 5) = 'HDAY-' OR No_ = 'XRAY MOBILE')
									GROUP BY [Work Order No_]
								) Z
								UNION ALL
								SELECT	[Work Order No_] AS WO_No
										, SUM(COALESCE(CHARGE.OHS_day * dbo.uf_NAV_WOL_BestLineItemTotal(WOL.[Work Order No_], WOL.[Line No_]), 0)) AS OHS_Days
								FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
									INNER JOIN EXAM_PROD.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
								WHERE WOL.Type = 'CHARGE'
									AND CHARGE.OHS_day > 0
									AND CHARINDEX(dbo.uf_NAV_Charge_ExtraTechCode(), WOL.No_) = 1
								GROUP BY [Work Order No_]
							) S
							GROUP BY WO_No
						) OHS ON OHS.WO_No = R1.[Work Order No_] 
*/				WHERE R1.Date BETWEEN @PARM_START_LY AND @PARM_STOP_TY
					AND R1.Type = 2
					AND R1.No_ <> ''
			) X
			GROUP BY Yr
					, Period
					, PeriodStart
					, PeriodStop
					, UNIT_No
					, WO_No
	) T ON T.Yr = CTE.Yr
		AND T.Period = CTE.Period
		AND T.UNIT_No = CTE.UNIT_No
ORDER BY CTE.UNIT_Type DESC
		, CTE.UNIT_No
		, Yr
		, Period
