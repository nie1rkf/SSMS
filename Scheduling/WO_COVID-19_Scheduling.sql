
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '12/27/2020'
SET @PARM_STOP	= '1/30/2021'

SELECT	C.[Company No_]				AS [Client No]
		, C.[Company Name]			AS [Client Name]
		, WOH.[Customer No_]		AS [Customer No]
		, WOH.[Customer Name]		AS [Customer Name]
		, WOH.[Service City]		AS [City]
		, WOH.[Service State]		AS [ST]
		, WOH.No_					AS WO_No
		, WOH.[Account Administrator]	AS CSC
		, WOH.[Service Start Date]	AS [Service Start]
		, WOH.[Service End Date]	AS [Service End]
		, D.AccountingPeriodNumber	AS Period
		, D.AccountingPeriodWeek - M.MIN_AccountingPeriodWeek + 1 AS Wk
		, 'P'  + CONVERT(VARCHAR(2), D.AccountingPeriodNumber) + '-Wk' + CONVERT(VARCHAR(4), D.AccountingPeriodWeek - M.MIN_AccountingPeriodWeek + 1) AS Wk_Label
		, WOL.WOL_UNIT_Days			AS [Unit Days]
		, WOL.WOL_UNIT_Amount		AS [Unit Amount]
		, WOL.WOL_OHS_Days			AS [Tech Days]
		, WOL.WOL_OHS_Amount		AS [Tech Amount]
		--, WOL.WOL_UNIT_Amount + WOL.WOL_OHS_Amount AS [WO Amount]
		, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS [WO Amount]
		, INV.Invoice_No			AS [Invoice No]
		, INV.Invoice_Date			AS [Invoice Date]
		, INV.Posting_Date			AS [Posting_Date]
		, COALESCE(RSE.UNIT_CT, 0)		AS [No Units]
		, COALESCE(RSE.OHS_CT, 0)		AS [No Techs]
		, COALESCE(RSE.RSE_UNIT_Days, 0) AS [RSE Unit Days]
		, COALESCE(RSE.RSE_OHS_Days, 0) AS [RSE Tech Days]
		, S.WO_Status					AS [WO Status]
		--, WOL.WE						AS WE
		, STUFF((	SELECT DISTINCT ';' + Description
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
					WHERE [Work Order No_] = WOH.No_
						AND Purpose = 'SHIFT'
						AND No_ <> ''
						AND Type = 1
					FOR XML PATH('')),1,1,''
				) AS Tech_List

FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D 
			INNER JOIN 
				(
					SELECT	AccountingPeriodYear
							, AccountingPeriodNumber
							, MIN(AccountingPeriodWeek) AS MIN_AccountingPeriodWeek
					FROM MIS_Reports.dbo.Tableau_DimDate
					GROUP BY AccountingPeriodYear
							, AccountingPeriodNumber
				) M ON M.AccountingPeriodYear = D.AccountingPeriodYear
					AND M.AccountingPeriodNumber = D.AccountingPeriodNumber
		ON D.FullDate = WOH.[Service Start Date]
	LEFT OUTER JOIN
		(
			SELECT	I.WO_No
					, I.Customer_No
					, I.Invoice_No
					, I.Invoice_Date
					, P.Posting_Date
			FROM
			(
				SELECT	DISTINCT WOL.[Work Order No_] AS WO_No
						, SIH.[Bill-to Customer No_] AS Customer_No
						, WOL.[Invoice No_] AS Invoice_No
						, SIH.[Posting Date] AS Invoice_Date
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL
					INNER JOIN dbo.[Examinetics$Sales Invoice Header] SIH ON SIH.[No_] = WOL.[Invoice No_]
			) I
				LEFT OUTER JOIN
					(
						SELECT	 CLE.[Customer No_] AS Customer_No
								, CLE.[Document No_] AS Invoice_No
								, X.Posting_Date
						FROM dbo.[Examinetics$Cust_ Ledger Entry] CLE
							INNER JOIN
								(
									SELECT	B.[Customer No_]	AS Customer_No
											, B.[Cust_ Ledger Entry No_] AS CLEN
											, B.[Posting Date]	AS Posting_Date
									FROM dbo.[Examinetics$Detailed Cust_ Ledg_ Entry] B
									WHERE B.[Entry Type] = 2
										AND B.[Document Type] = 1
							) X ON X.Customer_No = CLE.[Customer No_]
								AND X.CLEN = CLE.[Entry No_]
					) P ON P.Invoice_No = I.Invoice_No
						AND P.Customer_No = I.Customer_No
		) INV ON INV.WO_No = WOH.No_
			AND INV.Customer_No = WOH.[Customer No_]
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
					--, WE
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days + WOL_Unit_Days_WKND))	AS WOL_UNIT_Days
					, CONVERT(DEC(10,1), SUM(WOL_Unit_Days * WOL_Unit_Price) + SUM(WOL_Unit_Days_WKND * WOL_Unit_Price_WKND))	AS WOL_Unit_Amount
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days + WOL_OHS_Days_12 + WOL_OHS_Days_WKND + WOL_OHS_Days_WKND_12)) AS WOL_OHS_Days
					, CONVERT(DEC(10,1), SUM(WOL_OHS_Days * WOL_OHS_Price) + SUM(WOL_OHS_Days_12 * WOL_OHS_Price_12) + SUM(WOL_OHS_Days_WKND * WOL_OHS_Price_WKND) + SUM(WOL_OHS_Days_WKND_12 * WOL_OHS_Price_WKND_12)) AS WOL_OHS_Amount
			FROM
			(
				SELECT	WO_No
						--, CASE WHEN WOL_Item LIKE '%WKND%' THEN 'WE' ELSE '' END AS WE
						
						, CASE	WHEN WOL_Item = 'COVID SCREENING'	THEN WOL_BestLineItemTotal ELSE 0 END AS WOL_Unit_Days
						, CASE	WHEN WOL_Item = 'COVID SCRN WKND'	THEN WOL_BestLineItemTotal ELSE 0 END AS WOL_Unit_Days_WKND

						, CASE	WHEN WOL_Item = 'COVID TECH' 		THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days
						, CASE	WHEN WOL_Item = 'COVID TECH 12'		THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days_12
						, CASE	WHEN WOL_Item = 'COVID TECH WKND'		THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days_WKND
						, CASE	WHEN WOL_Item = 'COVID TECH WKND 12'	THEN WOL_BestLineItemTotal * Charge_OHS_day ELSE 0 END AS WOL_OHS_Days_WKND_12

						, CASE	WHEN WOL_Item = 'COVID SCREENING'		THEN Price ELSE 0 END AS WOL_Unit_Price
						, CASE	WHEN WOL_Item = 'COVID SCRN WKND'		THEN Price ELSE 0 END AS WOL_Unit_Price_WKND

						, CASE	WHEN WOL_Item = 'COVID TECH'		THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price
						, CASE	WHEN WOL_Item = 'COVID TECH 12'		THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price_12
						, CASE	WHEN WOL_Item = 'COVID TECH WKND'		THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price_WKND		
						, CASE	WHEN WOL_Item = 'COVID TECH WKND 12'	THEN Price * Charge_OHS_day ELSE 0 END AS WOL_OHS_Price_WKND_12	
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
						AND WOL.No_ IN ('COVID SCREENING', 'COVID SCRN WKND', 'COVID TECH', 'COVID TECH WKND', 'COVID TECH 12', 'COVID TECH WKND 12')
				) T
			) B	
			GROUP BY B.WO_No
					--, B.WE
		) WOL ON WOL.WO_No = WOH.No_
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED')
ORDER BY WOH.[Service Start Date]