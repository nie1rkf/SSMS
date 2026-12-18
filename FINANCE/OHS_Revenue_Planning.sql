DECLARE @PARM_START_LY	DATETIME
DECLARE @PARM_STOP_LY	DATETIME
DECLARE @PARM_START_TY	DATETIME
DECLARE @PARM_STOP_TY	DATETIME

SET @PARM_START_LY	= '12/28/2014'
SET @PARM_STOP_LY	= '12/26/2015'
SET @PARM_START_TY	= '12/27/2015'
SET @PARM_STOP_TY	= '12/31/2016'

SELECT	X.Yr
		, X.Period
		, X.OHS_ID
		, X.UNIT_No
		, X.OHS_NAME
		, X.PeriodStart
		, X.PeriodStop
		, CONVERT(INT, ROUND(SUM(R.RPR_Revenue), 0)) AS RPR_Revenue
		, X.WO_No
FROM
(
	SELECT	DISTINCT R1.[Work Order No_] AS WO_No
			, dbo.uf_NAV_AccountingPeriodYear(R1.Date) AS Yr
			, dbo.uf_NAV_AccountingPeriodNo(R1.Date) AS Period
			, dbo.uf_NAV_AccountingPeriodStart(R1.Date) AS PeriodStart
			, dbo.uf_NAV_AccountingPeriodStop(R1.Date) AS PeriodStop
			, R1.No_ AS OHS_ID
			, R1.Description AS OHS_NAME
			, U.UNIT_No
	FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] R1
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = R1.[Work Order No_]
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = R1.[Work Order No_]
		INNER JOIN
			(
				SELECT	WO_No
						, MAX(UNIT_No) AS UNIT_No
				FROM
				(
					SELECT	DISTINCT WOH.No_ AS WO_No
							, CASE WHEN R2.Type = 1 THEN 'NUT' ELSE R2.No_ END AS UNIT_No
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
						INNER JOIN EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] R2 ON R2.[Work Order No_] = WOH.No_
					WHERE (R2.Type = 2 OR (R2.Type = 1 and WOH.NUT_program = 1))
				) UU
				GROUP BY WO_No
			) U ON U.WO_No = R1.[Work Order No_]
	WHERE R1.Date BETWEEN @PARM_START_LY AND @PARM_STOP_TY
		AND R1.Type = 1
		AND R1.No_ <> ''
		AND R1.Purpose = 'SHIFT'
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.service_type IN ('AUDIO', 'MMP')
) X
	INNER JOIN
		(
						
			SELECT	A.Yr
					, A.Period
					, A.WO_No
					, A.OHS_ID
					, A.OHSHours
					, B.TOTALHours
					, C.RPR_Revenue as Revenue
					, (C.RPR_Revenue * A.OHSHours) / B.TOTALHours AS RPR_Revenue
			FROM
			(
						SELECT	dbo.uf_NAV_AccountingPeriodYear(Date) AS Yr
								, dbo.uf_NAV_AccountingPeriodNo(Date) AS Period
								, [Work Order No_] AS WO_No	
								, No_ AS OHS_ID
								, SUM(Duration) AS OHSHours
						FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
						WHERE Purpose = 'SHIFT'
							AND Type = 1
						GROUP BY dbo.uf_NAV_AccountingPeriodYear(Date)
								, dbo.uf_NAV_AccountingPeriodNo(Date)
								, [Work Order No_]
								, No_
			) A
				INNER JOIN
					(
						SELECT	[Work Order No_] AS WO_No
								, SUM(Duration) AS TOTALHours
						FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] AS RSE
						WHERE Purpose = 'SHIFT'
							AND Type = 1
						GROUP BY [Work Order No_]
					) B ON B.WO_No = A.WO_No
				INNER JOIN
					(
						SELECT	WO_No
								, COALESCE(INV_RPR_Revenue, 0) + COALESCE(NON_INV_RPR_Revenue, 0)  AS RPR_Revenue
						FROM	
						(
							SELECT	DISTINCT [Work Order No_] AS WO_No
									, (SELECT SUM(Amount)
										FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
										WHERE [Work Order No_] = W.[Work Order No_]
											AND [Invoice No_] <> '') AS INV_RPR_Revenue
									, (SELECT SUM(dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price)
										FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL
											INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOL.[Work Order No_]
										WHERE [Billing Option] IN ('BILLABLE')
											AND ([Invoice No_] = '' AND S.WO_Status <> 'CLOSED')
											AND S.WO_Status IN ('SERVICED', 'SCHEDULED')
											AND WOL.[Work Order No_] = W.[Work Order No_]
										GROUP BY [Work Order No_]) AS NON_INV_RPR_Revenue
							FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] W
						) T
					) C ON C.WO_No = A.WO_No
		) R ON R.WO_No = X.WO_No
			AND R.OHS_ID = X.OHS_ID
			AND R.Yr = X.Yr
			AND R.Period = X.Period
GROUP BY X.Yr
		, X.Period
		, X.PeriodStart
		, X.PeriodStop
		, X.OHS_ID
		, X.OHS_NAME
		, X.WO_No
		, UNIT_No
ORDER BY OHS_NAME
		, Yr
		, Period

--SELECT dbo.uf_NAV_WO_RPRRevenue('372307', 0, 0)
--SELECT dbo.uf_NAV_WO_RPRRevenue_Split('336949', 0, '2015-04-26 00:00:00.000', '2015-05-23 23:59:59.000', NULL, '100948')
--SELECT * FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] WHERE [Work Order No_] = '329327' and purpose = 'SHIFT' and type = 1
--SELECT * FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WHERE NO_ = '325030'