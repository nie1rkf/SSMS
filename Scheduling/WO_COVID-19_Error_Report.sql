DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET	@PARM_START	= '4/26/2020'
SET @PARM_STOP	= '5/30/2020'
/*
SELECT	WOH.No_					AS WO_No
		, WOH.[Account Administrator]	AS CSC
		, WOL.WOL_UNIT_Days			AS [Unit Days]
		, WOL.WOL_UNIT_Amount		AS [Unit Amount]
		, WOL.WOL_OHS_Days			AS [Tech Days]
		, WOL.WOL_OHS_Amount		AS [Tech Amount]
		, WOL.WOL_UNIT_Amount + WOL.WOL_OHS_Amount AS [WO Amount]
		, COALESCE(RSE.UNIT_CT, 0)		AS [No Units]
		, COALESCE(RSE.OHS_CT, 0)		AS [No Techs]
		, COALESCE(RSE.RSE_UNIT_Days, 0) AS [RSE Unit Days]
		, COALESCE(RSE.RSE_OHS_Days, 0) AS [RSE Tech Days]
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	-- RSE_OHS_Days & RSE_UNIT_Days
	LEFT OUTER JOIN
		(
			SELECT 	WO_No
					, SUM(OHS_CT) AS OHS_CT
					, CONVERT(DEC(10,1), SUM(RSE_UNIT_Days))	AS RSE_UNIT_Days
					, SUM(UNIT_CT) AS UNIT_CT
					, CONVERT(DEC(10,1), SUM(RSE_OHS_Days))		AS RSE_OHS_Days
			FROM
			(
				SELECT	WO_No
						, COUNT(DISTINCT CASE WHEN RSE_Type = 1 THEN RSE_No END) AS OHS_CT
						, CASE WHEN RSE_Type = 1 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_OHS_Days
						, COUNT(DISTINCT CASE WHEN RSE_Type = 2 THEN RSE_No END) AS UNIT_CT
						, CASE WHEN RSE_Type = 2 THEN SUM(CASE WHEN Shift_Duration <= Contract_Day THEN 0.5 ELSE 1.0 END) ELSE 0 END AS RSE_UNIT_Days
				FROM
				(
					SELECT	RSE.[Work Order No_] AS WO_No
							, RSE.Type AS RSE_Type
							, RSE.No_ AS RSE_No
							, NULLIF(RSE.Date, '1/1/1753') AS Shift_Day
							, CC.HDAY_Hrs AS Contract_Day
							, SUM(CASE WHEN RSE.[screening_stop] = RSE.[screening_start] 
										AND DATEPART(HOUR, RSE.[screening_start]) = 0 
										AND DATEPART(MINUTE, RSE.[screening_start]) = 0
									THEN DATEPART(HOUR, DATEADD(minute, DATEPART(MINUTE, RSE.[screening_stop]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_stop]), 0))
											- DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_start]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_start]), 0))) 
										+ (DATEPART(MINUTE, DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_stop]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_stop]), 0))
											- DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_start]), DATEADD(hour, DATEPART(HOUR, RSE.[screening_start]), 0))) / 60.0) 
										+ (DATEPART(SECOND, DATEADD(minute, DATEPART(MINUTE, RSE.[screening_stop]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_stop]), 0))
											- DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_start]), DATEADD(hour, DATEPART(HOUR, RSE.[screening_start]), 0))) / 3600.0) + 24
									ELSE DATEPART(HOUR, DATEADD(minute, DATEPART(MINUTE, RSE.[screening_stop]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_stop]), 0))
											- DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_start]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_start]), 0))) 
										+ (DATEPART(MINUTE, DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_stop]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_stop]), 0))
											- DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_start]), DATEADD(hour, DATEPART(HOUR, RSE.[screening_start]), 0))) / 60.0) 
										+ (DATEPART(SECOND, DATEADD(minute, DATEPART(MINUTE, RSE.[screening_stop]), DATEADD(HOUR, DATEPART(HOUR, RSE.[screening_stop]), 0))
											- DATEADD(MINUTE, DATEPART(MINUTE, RSE.[screening_start]), DATEADD(hour, DATEPART(HOUR, RSE.[screening_start]), 0))) / 3600.0) END) AS Shift_Duration
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH	
								INNER JOIN MIS_Reports.dbo.Tableau_DimContracts CC ON CC.Customer_No = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
							ON WOH.No_ = RSE.[Work Order No_]
								AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
					WHERE RSE.Purpose = 'SHIFT'
						AND RSE.No_ <> ''
					GROUP BY RSE.[Work Order No_]
						, RSE.Type
						, RSE.No_
						, RSE.Date
						, CC.HDAY_Hrs
				) A
				GROUP BY WO_No
						, RSE_Type
			) B
			GROUP BY B.WO_No
		) RSE ON RSE.WO_No = WOH.No_

	-- WOL_OHS_Days & WOL_Unit_Days
	INNER JOIN
		(
			SELECT	WO_No
					, WE
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days + WOL_Unit_Days_WKND))	AS WOL_UNIT_Days
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days * WOL_Unit_Price) + SUM(WOL_Unit_Days_WKND * WOL_Unit_Price_WKND))	AS WOL_Unit_Amount
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days + WOL_OHS_Days_12 + WOL_OHS_Days_WKND + WOL_OHS_Days_WKND_12)) AS WOL_OHS_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days * WOL_OHS_Price) + SUM(WOL_OHS_Days_12 * WOL_OHS_Price_12) + SUM(WOL_OHS_Days_WKND * WOL_OHS_Price_WKND) + SUM(WOL_OHS_Days_WKND_12 * WOL_OHS_Price_WKND_12)) AS WOL_OHS_Amount
			FROM
			(
				SELECT	WO_No
						, WOL_Item
						, CASE WHEN WOL_Item LIKE '%WKND%' THEN 'WE' ELSE '' END AS WE
						
						, CASE	WHEN WOL_Item = 'COVID SCREENING'	THEN WOL_BestLineItemTotal ELSE 0 END AS WOL_Unit_Days
						, CASE	WHEN WOL_Item = 'COVID SCRN WKND'	THEN WOL_BestLineItemTotal ELSE 0 END AS WOL_Unit_Days_WKND

						, CASE	WHEN WOL_Item = 'COVID TECH'			THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
						, CASE	WHEN WOL_Item = 'COVID TECH 12'			THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days_12
						, CASE	WHEN WOL_Item = 'COVID TECH WKND'		THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days_WKND
						, CASE	WHEN WOL_Item = 'COVID TECH WKND 12'	THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days_WKND_12

						, CASE	WHEN WOL_Item = 'COVID SCREENING'		THEN Price ELSE 0 END AS WOL_Unit_Price
						, CASE	WHEN WOL_Item = 'COVID SCRN WKND'		THEN Price ELSE 0 END AS WOL_Unit_Price_WKND

						, CASE	WHEN WOL_Item = 'COVID TECH'			THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price
						, CASE	WHEN WOL_Item = 'COVID TECH 12'			THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price_12
						, CASE	WHEN WOL_Item = 'COVID TECH WKND'		THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price_WKND		
						, CASE	WHEN WOL_Item = 'COVID TECH WKND 12'	THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price_WKND_12	
						, Price
				FROM
				(
					SELECT	WOH.No_ AS WO_No
							, S.WO_Status
							, WOL.Type AS WOL_Type
							, WOL.No_ AS WOL_Item
							, WOL.Price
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
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
						LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Charge Code] CHARGE ON CHARGE.Code = WOL.No_
					WHERE WOL.Type = 'CHARGE'
						AND WOL.No_ LIKE '%COVID%'
				) T
				where Price = 0
			) B	
			GROUP BY B.WO_No
		) WOL ON WOL.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	--AND WOH.No_ = '550211'
	--AND WOH.[Account Administrator] LIKE 'DOUG.DOWN'
ORDER BY WOH.[Service Start Date]

--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Charge Code]


--UPDATE EXM_NAVISION.dbo.[Examinetics$Charge Code]
--SET days = 1
--WHERE Code IN ('COVID SCREENING', 'COVID SCRN WKND')
*/

--===================================================================================================================
-- WO's with no NO CHARGES
--===================================================================================================================
SELECT	WOH.No_					AS WO_No
		, WOH.[Account Administrator] AS CSC
		, S.WO_Status			AS WO_Status
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer Name]	AS Customer_Name
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, WOL.No_				AS Comment
		, 'NO CHARGES'			AS ErrorCode
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
WHERE YEAR(S.Service_Date) = 2020
	AND YEAR(S.Service_Date) >= 3
	AND WOL.Type = 'CHARGE'
	AND WOL.No_ LIKE '%COVID%'
	AND Price = 0

--===================================================================================================================
-- WO's with Service Dates NOT IN 2020
--===================================================================================================================
UNION ALL
SELECT	DISTINCT WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, S.WO_Status			AS WO_Status
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer Name]	AS Customer_Name
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, CONVERT(VARCHAR(10), S.Service_Date, 101) AS Comment
		, 'Service Date NOT IN 2020' AS ErrorCode
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND WOL.No_ LIKE '%COVID%'
WHERE YEAR(S.Service_Date) <> 2020
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')

--===================================================================================================================
-- WO's with incorrect Service Types
--===================================================================================================================
UNION ALL
SELECT	DISTINCT WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, S.WO_Status			AS WO_Status
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer Name]	AS Customer_Name
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, COALESCE(NULLIF(WOH.service_type, ''), 'NO') + ' Service Type' AS Comment
		, 'Wrong Service Type' AS ErrorCode
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND WOL.No_ LIKE '%COVID%'
WHERE YEAR(S.Service_Date) = 2020
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
	AND WOH.service_type <> 'COVID'

--===================================================================================================================
-- WO's with TBD Is Checked
--===================================================================================================================
UNION ALL
SELECT	WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, S.WO_Status			AS WO_Status
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer Name]	AS Customer_Name
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, 'TBA' AS Comment
		, 'TBD Is Checked' AS ErrorCode
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND WOL.No_ LIKE '%COVID%'
WHERE YEAR(S.Service_Date) = 2020
	AND YEAR(S.Service_Date) >= 3
	AND WOH.[Final Screening Times TBD] <> 0

--===================================================================================================================
-- WO's with No UNIT
--===================================================================================================================
UNION ALL
SELECT	COALESCE(W.WO_No, R.WO_No) AS WO_No
		, COALESCE(W.CSC, R.CSC) AS CSC
		, COALESCE(W.WO_Status, R.WO_Status) AS WO_Status
		, COALESCE(W.Company_Name, R.Company_Name) AS Company_Name
		, COALESCE(W.Customer_Name, R.Customer_Name) AS Customer_Name
		, CONVERT(INT, COALESCE(W.RPR_revenue, R.RPR_revenue)) AS RPR_revenue
		, CASE	WHEN W.NUT = 0 AND R.WO_No IS NULL THEN 'No UNIT' 
				WHEN W.WO_No IS NULL THEN 'No SCREENING' END AS Comment
		, CASE	WHEN W.NUT = 0 AND R.WO_No IS NULL THEN 'No UNIT Scheduled' 
				WHEN W.WO_No IS NULL THEN 'UNIT Scheduled But No WOL' END AS ErrorCode
FROM
(
	SELECT	WOH.No_ AS WO_No
			, WOH.[Account Administrator] AS CSC
			, S.WO_Status			AS WO_Status
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer Name]	AS Customer_Name
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
			, WOL.No_ AS WOL_Item
			, WOH.NUT_program AS NUT
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	WHERE YEAR(S.Service_Date) = 2020
		AND YEAR(S.Service_Date) >= 3
		AND WOL.Type = 'CHARGE'
		AND WOL.No_ IN ('COVID SCREENING', 'COVID SCRN WKND')
		AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
) W
	FULL OUTER JOIN
		(
			SELECT	DISTINCT RSE.[Work Order No_] AS WO_No
					, WOH.[Account Administrator] AS CSC
					, S.WO_Status			AS WO_Status
					, C.[Company Name]		AS Company_Name
					, WOH.[Customer Name]	AS Customer_Name
					, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_revenue
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
						INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
						INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																					AND WOL.Type = 'CHARGE'
																					AND WOL.No_ LIKE '%COVID%'
					ON WOH.No_ = RSE.[Work Order No_]
			WHERE YEAR(RSE.Date) = 2020
				AND YEAR(RSE.Date) >= 3
				AND RSE.Purpose = 'SHIFT'
				AND RSE.Type = 2
				AND RSE.No_ <> ''
		) R ON R.WO_No = W.WO_No
WHERE CASE	WHEN W.NUT = 0 AND R.WO_No IS NULL THEN 'No UNIT Scheduled' 
			WHEN W.WO_No IS NULL THEN 'UNIT Scheduled But No WOL' END IS NOT NULL

--===================================================================================================================
-- Tech Work > 8 HRS But WOL Does Not Show COVID TECH 12 or COVID TECH WKND 12
--===================================================================================================================
UNION ALL
SELECT	DISTINCT WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, S.WO_Status			AS WO_Status
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer Name]	AS Customer_Name
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, CASE	WHEN R.COVID_TECH_12 = 0 AND R.COVID_TECH > 0 AND CHARINDEX('12', WOL.No_) > 0 THEN 'Need COVID TECH or COVID TECH WKND' 
				WHEN R.COVID_TECH_12 > 0 AND R.COVID_TECH = 0 AND CHARINDEX('12', WOL.No_) = 0 THEN 'Need COVID TECH 12 or COVID TECH WKND 12' END AS Comment
		, CASE	WHEN R.COVID_TECH_12 = 0 AND R.COVID_TECH > 0 AND CHARINDEX('12', WOL.No_) > 0 THEN 'Tech Work <= 8 HRS But WOL Shows COVID TECH 12 or COVID TECH WKND 12'
				WHEN R.COVID_TECH_12 > 0 AND R.COVID_TECH = 0 AND CHARINDEX('12', WOL.No_) = 0 THEN 'Tech Work > 8 HRS But WOL Does Not Show COVID TECH 12 or COVID TECH WKND 12' END	AS ErrorCode
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'CHARGE'
																AND CHARINDEX('COVID TECH', WOL.No_) > 0
	INNER JOIN
		(
			SELECT	WO_No
					, SUM(COVID_TECH_12) AS COVID_TECH_12
					, SUM(COVID_TECH) AS COVID_TECH
			FROM
			(
				SELECT	WO_No
						, Res_no
						, Description
						, Date AS DTE
						, SUM(duration_actual - break_time) AS Shift_Duration
						, CASE WHEN SUM(duration_actual - break_time) > 8 THEN 1 ELSE 0 END AS 'COVID_TECH_12'
						, CASE WHEN SUM(duration_actual - break_time) <= 8 THEN 1 ELSE 0 END AS 'COVID_TECH'
				FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts
				WHERE YEAR(Date) = 2020
					AND MONTH(Date) >= 3
					AND Purpose = 'SHIFT'
					AND Type = 1
					AND Res_no <> ''
				GROUP BY WO_No
						, Res_no
						, Description
						, Date
			) A
			GROUP BY WO_No
		) R ON R.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = 2020
	AND YEAR(S.Service_Date) >= 3
	AND ((R.COVID_TECH_12 = 0 AND R.COVID_TECH > 0 AND CHARINDEX('12', WOL.No_) > 0)
		OR (R.COVID_TECH_12 > 0 AND R.COVID_TECH = 0 AND CHARINDEX('12', WOL.No_) = 0))

--===================================================================================================================
-- Tech(s) Worked WE But Need COVID SCRN WKND, COVID TECH WKND or COVID TECH WKND 12
--===================================================================================================================
UNION ALL
SELECT	DISTINCT WOH.No_ AS WO_No
		, WOH.[Account Administrator] AS CSC
		, S.WO_Status			AS WO_Status
		, C.[Company Name]		AS Company_Name
		, WOH.[Customer Name]	AS Customer_Name
		, CONVERT(INT, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0)) AS RPR_revenue
		, WOL.No_
		, 'Tech(s) Worked WE But Need COVID SCRN WKND, COVID TECH WKND or COVID TECH WKND 12'
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT DISTINCT [Work Order No_] AS WO_No
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
			WHERE CHARINDEX('WKND', No_) > 0
		) W ON W.WO_No = WOH.No_
	INNER JOIN
		(
			SELECT	WO_No
					, SUM(CASE WHEN DATEPART(WEEKDAY, Date) IN (1, 7) THEN 1 ELSE 0 END) AS WE
			FROM EXM_NAVISION.dbo.uv_SQL_RSE_SplitShifts
			WHERE YEAR(Date) = 2020
				AND MONTH(Date) >= 3
				AND Purpose = 'SHIFT'
				AND Type = 1
				AND Res_no <> ''
			GROUP BY WO_No
		) R ON R.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = 2020
	AND YEAR(S.Service_Date) >= 3
	AND WOL.Type = 'CHARGE'
	AND CHARINDEX('COVID TECH', WOL.No_) > 0
	AND R.WE > 0
	AND W.WO_No IS NULL
