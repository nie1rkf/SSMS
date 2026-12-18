DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

-- Period 4
--SET @PARM_START	= '2015-03-29 00:00:00.000' 
--SET @PARM_STOP	= '2015-04-25 00:00:00.000'

-- Period 5
--SET @PARM_START	= '2015-04-26 00:00:00.000' 
--SET @PARM_STOP	= '2015-05-23 00:00:00.000'

-- Period 6
SET @PARM_START	= '2015-05-24 00:00:00.000' 
SET @PARM_STOP	= '2015-06-27 00:00:00.000'


--SELECT * FROM MIS_Reports.dbo.uv_NAV_AccountingPeriods WHERE period_name = 'Period 6 2015'
/*
--UPDATE WOL
--SET WOL.gl_account_no = GL.[G_L Account No_]
--	, WOL.department_code = GL.[Global Dimension 2 Code]
SELECT	WOL.[Work Order No_]			AS WO_No
		, WOL.[Invoice No_]				AS WOL_Invoice_No
		, WOL.gl_account_no				AS WOL_GL_Account
		, GL.[G_L Account No_]			AS GL_GL_Account
		, WOL.department_code			AS WOL_Department_Code
		, GL.[Global Dimension 2 Code]	AS GL_Department_Code
FROM dbo.[Examinetics$Work Order Line] WOL
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOL.[Work Order No_]
	LEFT OUTER JOIN dbo.[Examinetics$G_L Entry] GL ON GL.[Document No_] = WOL.[Invoice No_]
												AND (GL.[G_L Account No_] = WOL.[gl_account_no] OR WOL.[gl_account_no] = '')
												AND (GL.[Global Dimension 2 Code] = WOL.[department_code] OR WOL.[department_code] = '')
												AND GL.[Gen_ Posting Type] = 2
												AND GL.[Document Type] = 2
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND WOL.[Invoice No_] <> ''
	AND (WOL.[gl_account_no] = ''
		OR WOL.[department_code] = '')
*/

SELECT	WO_no
		, service_type
		, service_sort
		, service_period
		, service_year
		, Service_Date
		, WO_Status
		, RPR_revenue
		, SUM(RPR_Billed_Previous_Period)	AS RPR_Billed_Previous_Period
		, SUM(RPR_Billed_Current_Period)	AS RPR_Billed_Current_Period
		, SUM(RPR_Billed_Next_Period)		AS RPR_Billed_Next_Period
		, SUM(RPR_Billed)					AS RPR_Billed
		, SUM(RPR_Not_Billed)				AS RPR_Not_Billed
FROM
(
	SELECT	WOH.No_ AS WO_no
			, WOH.service_type
			, CASE WHEN WOH.service_type = 'AUDIO' THEN 100
				WHEN WOH.service_type = 'MMP' THEN 200
				WHEN WOH.service_type = 'NESS' THEN 300
				WHEN WOH.service_type = 'CLEARANCE' THEN 400
				WHEN WOH.service_type = 'PROSVCS' THEN 1000
				WHEN WOH.service_type = 'DATASVCS' THEN 2000
				WHEN WOH.service_type = 'OTHER' THEN 3000 END AS service_sort
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
			, CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) = 1 
					THEN YEAR(DATEADD(day, 30, S.Service_Date)) 
					ELSE YEAR(S.Service_Date) END AS service_year
			, S.Service_Date
			, INV.Invoice_Date
			, S.WO_Status
			, COALESCE(CASE	WHEN WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER') 
					THEN MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'NON') 
					ELSE MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) END, 0) AS RPR_revenue
			, COALESCE(CASE WHEN INV.Invoice_Date < @PARM_start THEN COALESCE(INV.RPR_Billed, 0) END, 0) AS RPR_Billed_Previous_Period
			, COALESCE(CASE WHEN INV.Invoice_Date BETWEEN @PARM_start AND @PARM_stop THEN COALESCE(INV.RPR_Billed, 0) END, 0)AS RPR_Billed_Current_Period
			, COALESCE(CASE WHEN INV.Invoice_Date > @PARM_stop THEN COALESCE(INV.RPR_Billed, 0) END, 0) AS RPR_Billed_Next_Period
			, COALESCE(INV.RPR_Billed, 0) AS RPR_Billed
			, COALESCE(NONINV.RPR_Not_Billed, 0) AS RPR_Not_Billed
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	W.[Work Order No_] AS WO_No
						, GL.[Posting Date] AS Invoice_Date
						, SUM(W.Amount)	AS RPR_Billed
				FROM dbo.[Examinetics$Work Order Line] W
					LEFT OUTER JOIN dbo.[Examinetics$G_L Entry] GL ON GL.[Document No_] = W.[Invoice No_]
															AND GL.[G_L Account No_] = W.[gl_account_no]
															AND GL.[Global Dimension 2 Code] = W.[department_code]
															AND GL.[Gen_ Posting Type] = 2
															AND GL.[Document Type] = 2
				WHERE W.[Invoice No_] <> ''
					AND NOT (W.[Type] = 'PANEL' AND W.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
					AND NOT (W.[Type] = 'TEST'	AND W.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST'))
				GROUP BY [Work Order No_]
						, GL.[Posting Date]
				HAVING  SUM(W.Amount) > 0
			) INV ON INV.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	W.[Work Order No_] AS WO_No
						, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal(W.[Work Order No_], W.[Line No_]) * W.Price) AS RPR_Not_Billed
				FROM dbo.[Examinetics$Work Order Line] W
					INNER JOIN dbo.[Examinetics$Work Order Header] W1 ON W1.No_ = W.[Work Order No_]
				WHERE W.[Billing Option] IN ('BILLABLE')
					AND W.[Invoice No_] = ''
					AND (W1.service_type = 'MMP'
						OR 	(W1.service_type <> 'MMP'				
					AND NOT (W.[Type] = 'PANEL'	AND W.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
					AND NOT (W.[Type] = 'TEST'	AND W.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST'))))
				GROUP BY [Work Order No_]
			) NONINV ON NONINV.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST')

	UNION ALL
	SELECT	WOH.No_ AS WO_no
			, 'CLEARANCE'	AS service_type
			, 400			AS service_sort
			, MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) AS service_period
			, CASE	WHEN MIS_Reports.dbo.uf_NAV_AccountingPeriodNo(S.Service_Date) = 1 
					THEN YEAR(DATEADD(day, 30, S.Service_Date)) 
					ELSE YEAR(S.Service_Date) END AS service_year
			, S.Service_Date
			, INV.Invoice_Date
			, S.WO_Status
			, COALESCE(dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0) AS RPR_revenue
			, COALESCE(CASE WHEN INV.Invoice_Date < @PARM_start THEN COALESCE(INV.RPR_Billed, 0) END, 0) AS RPR_Billed_Previous_Period
			, COALESCE(CASE WHEN INV.Invoice_Date BETWEEN @PARM_start AND @PARM_stop THEN COALESCE(INV.RPR_Billed, 0) END, 0)AS RPR_Billed_Current_Period
			, COALESCE(CASE WHEN INV.Invoice_Date > @PARM_stop THEN COALESCE(INV.RPR_Billed, 0) END, 0) AS RPR_Billed_Next_Period
			, COALESCE(INV.RPR_Billed, 0) AS RPR_Billed
			, COALESCE(NONINV.RPR_Not_Billed, 0) AS RPR_Not_Billed
	FROM dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	W.[Work Order No_] AS WO_No
						, GL.[Posting Date] AS Invoice_Date
						, SUM(W.Amount)	AS RPR_Billed
				FROM dbo.[Examinetics$Work Order Line] W
					LEFT OUTER JOIN dbo.[Examinetics$G_L Entry] GL ON GL.[Document No_] = W.[Invoice No_]
															AND GL.[G_L Account No_] = W.[gl_account_no] 
															AND GL.[Global Dimension 2 Code] = W.[department_code]
															AND GL.[Gen_ Posting Type] = 2
															AND GL.[Document Type] = 2
				WHERE W.[Invoice No_] <> ''
					AND ((W.[Type] = 'PANEL'AND W.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
						OR (W.[Type] = 'TEST' AND W.[No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
				GROUP BY [Work Order No_]
						, GL.[Posting Date]
				HAVING  SUM(W.Amount) > 0
			) INV ON INV.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, SUM(MIS_Reports.dbo.uf_NAV_WOL_BestLineItemTotal([Work Order No_], [Line No_]) * Price) AS RPR_Not_Billed
				FROM dbo.[Examinetics$Work Order Line]
				WHERE [Billing Option] IN ('BILLABLE')
					AND [Invoice No_] = ''					
					AND (([Type] = 'PANEL'	AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'PANEL'))
						OR ([Type] = 'TEST' AND [No_] IN (SELECT clearance_item FROM MIS_Reports.dbo.uv_NAV_CON_Clearance WHERE compare = 'TEST')))
				GROUP BY [Work Order No_]
			) NONINV ON NONINV.WO_No = WOH.No_
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO','NESS','DATASVCS','PROSVCS','OTHER')			
		AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST')
) T
WHERE RPR_revenue > 0
	--AND WO_No = @PARM_WO
	--AND service_type = 'MMP'
GROUP BY WO_no
		, service_type
		, service_sort
		, service_period
		, service_year
		, Service_Date
		, WO_Status
		, RPR_revenue