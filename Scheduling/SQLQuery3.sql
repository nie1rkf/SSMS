DECLARE @PARM_PERIOD	VARCHAR(31)
SET @PARM_PERIOD	= 'Period 8 2020'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT period_start FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT period_stop FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = @PARM_PERIOD)
--SELECT  @PARM_START, @PARM_STOP	

SELECT R.*
		, CASE WHEN R.Purpose = 'SHIFT' THEN WOL.WOL_OHS_Days ELSE 0 END AS WOL_OHS_Days
		, CASE WHEN DATEPART(WEEKDAY, DTE) NOT IN (1,7) THEN WOL.CSC END AS CSC
		, WOL.RSE_CT
FROM
(
	-- RSE_OHS_Days & RSE_UNIT_Days
	SELECT	RSE_No
			, WO_No
			, DTE
			, Purpose
			, CASE Purpose
				WHEN 'SHIFT' THEN 'S' 
				WHEN 'TRAVEL' THEN 'TV' 
				WHEN 'DRIVE' THEN 'D' END AS Purpose_Label
			, SUM(Duration_Actual - Break_Time) as Duration_Actual
			, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
				CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= Contract_Day THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS RSE_PROD_Days
			, Unit_No
	FROM
	(
		SELECT	RSE.No_ AS RSE_No
				, NULLIF(RSE.[Work Order No_], 'NON-WO TIME') AS WO_No
				, RSE.Date AS DTE
				, RSE.Purpose
				, CC.HDAY_Hrs AS Contract_Day
				, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[start_Actual], RSE.[stop_Actual]), 0)) AS Duration_Actual
				, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.break_time), 0)) AS Break_Time
				, SUM(COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0)) AS Screening_Hrs
				, STUFF((SELECT	DISTINCT '|' + Description 
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
						WHERE [Work Order No_] = RSE.[Work Order No_]
							AND [Date] = RSE.[Date]
							AND Purpose = 'SHIFT'
							AND Type = 2
							AND No_ <> ''
						FOR XML PATH('')),1,1,'') AS Unit_No
		FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.No_ = RSE.[Work Order No_]
					AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY', 'COTTON DUST', 'COVID')
					AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
			INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
			AND RSE.No_ <> ''
			AND RSE.Type = 1
			AND RSE.No_ = '101872'
		GROUP BY RSE.No_
				, RSE.[Work Order No_]
				, RSE.Date
				, RSE.Purpose
				, CC.HDAY_Hrs
	) A
	GROUP BY RSE_No
			, WO_No
			, DTE
			, Purpose
			, Contract_Day
			, Unit_No
) R
	-- WOL_OHS_Days & WOL_Unit_Days
	LEFT OUTER JOIN
		(
			SELECT	WO_No
					, CSC
					, RSE_CT
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days))		AS WOL_OHS_Days
			FROM
			(
				SELECT	WO_No
						, CSC
						, RSE_CT
						, CASE	WHEN WOL_Item LIKE '%DAY-%' OR WOL_Item IN ('XRAY MOBILE', 'TECH FEE') OR WOL_Item LIKE 'COVID TECH%'
								THEN CASE WHEN WOL_Item LIKE 'HDAY-%' THEN (WOL_BestLineItemTotal * Charge_OHS_day) * .5 ELSE WOL_BestLineItemTotal * Charge_OHS_day END ELSE 0 END AS WOL_OHS_Days
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, WOH.[Account Administrator] AS CSC
							, S.WO_Status
							, WOL.No_ AS WOL_Item
							, ISNULL(	-- if the WO is invoiced or closed and the line has a price, then use the Invoiced or Completed value
										CASE	WHEN (WOH.Invoiced = 0 AND WOH.Closed = 0) OR (WOL.Price <= 0) THEN NULL
												WHEN WOL.[No_ Invoiced] > 0 THEN WOL.[No_ Invoiced] 
												ELSE WOL.[No_ Completed] END 
										, CASE	WHEN (WOL.[No_ Completed] > 0) THEN WOL.[No_ Completed]
												WHEN (WOL.[No_ Invoiced] > 0) THEN WOL.[No_ Invoiced]
												WHEN (WOL.invoice_ready > 0) THEN WOL.invoice_ready
												WHEN (WOL.[No_ Serviced] > 0) THEN WOL.[No_ Serviced]
												WHEN (WOL.[No_ Scheduled] > 0) THEN WOL.[No_ Scheduled] ELSE WOL.[No_ Sold]	END) AS WOL_BestLineItemTotal
							, CHARGE.OHS_day AS Charge_OHS_day
							, RSE.RSE_CT
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
						LEFT OUTER JOIN
							(
								SELECT	[Work Order No_] AS WO_No
										, COUNT(DISTINCT No_) AS RSE_CT
								FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
								WHERE No_ <> ''
									AND Purpose = 'SHIFT'	
									AND Type = 1
								GROUP BY [Work Order No_]
							) RSE ON RSE.WO_No = WOL.[Work Order No_]
					WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
						AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
						AND  WOL.Type = 'CHARGE'
				) T
			) B	
			GROUP BY B.WO_No
					, B.CSC
					, B.RSE_CT
		) WOL ON WOL.WO_No = R.WO_No
ORDER BY DTE, Purpose

/*
		SELECT	RSE_No
				, WO_No
				, DTE
				, Purpose
				, CASE Purpose
					WHEN 'SHIFT' THEN 'S' 
					WHEN 'TRAVEL' THEN 'TV' 
					WHEN 'DRIVE' THEN 'D' END AS Purpose_Label
				, SUM(Duration_Actual - Break_Time) as Duration_Actual
				, CASE WHEN COALESCE(SUM(Screening_Hrs), 0) > 0 THEN 
					CASE WHEN COALESCE(SUM(Screening_Hrs), 0) <= HalfDay_Contract THEN 0.5 ELSE 1.0 END ELSE 0.0 END AS PROD_Days 
				, Unit_No
				, CSC
		FROM
		(
			SELECT	DISTINCT RSE.No_ AS RSE_No
					, RSE.[Date] AS DTE
					, NULLIF(RSE.[Work Order No_], 'NON-WO TIME') AS WO_No
					, RSE.Purpose
					, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[start_Actual], RSE.[stop_Actual]), 0) AS Duration_Actual
					, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDecimal(RSE.break_time), 0) AS Break_Time
					, COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0) AS Screening_Hrs
					, CASE WHEN COALESCE(MIS_Reports.dbo.uf_NAV_TimeDuration(RSE.[screening_start], RSE.[screening_stop]), 0) > 0 THEN CC.HDAY_Hrs ELSE 0 END AS HalfDay_Contract
					, STUFF((SELECT	DISTINCT '|' + Description 
							FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
							WHERE [Work Order No_] = WOH.No_
								AND [Date] = RSE.[Date]
								AND Purpose = 'SHIFT'
								AND Type = 2
								AND No_ <> ''
							FOR XML PATH('')),1,1,'') AS Unit_No
					, CASE WHEN WOH.No_ = 'NON-WO TIME' OR RSE.Purpose <> 'SHIFT' THEN '' ELSE WOH.[Account Administrator] END AS CSC
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					ON WOH.No_ = RSE.[Work Order No_]
				INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
			WHERE RSE.Date BETWEEN @PARM_START AND @PARM_STOP
				AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
				--AND RSE.Purpose IN ('SHIFT', 'TRAVEL', 'DRIVE')
				AND RSE.Type = 1
				AND RSE.No_ <> ''
		) A
		GROUP BY RSE_No
				, WO_No
				, DTE
				, Purpose
				, HalfDay_Contract
				, Unit_No
				, CSC
*/