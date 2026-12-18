DECLARE @PARM_YR	INT
DECLARE @PARM_MONTH	INT
SET @PARM_YR	= 2022
SET @PARM_MONTH	= 1

SELECT	WOH.No_						AS WO_No
		, WOH.[service start date]	AS Start_Date
		, WOH.[service end date]	AS End_Date
		, WOL.[Description]			AS Description
		, WOL.WOL_No				AS WOL_No
		, WOH.[Customer No_]		AS Customer_No
		, WOH.[Customer Name]		AS Customer_Name
		, WOL.Scheduled				AS Scheduled
		, WOL.Serviced				AS Serviced
		, WOL.Completed				AS Completed
		, WOL.Amount				AS Amount
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN
		(
			SELECT	WO_No
					, WOL_No
					, Description
					, SUM(Scheduled)	AS Scheduled
					, SUM(Serviced)		AS Serviced
					, SUM(Completed)	AS Completed
					, SUM(Amount)		AS Amount
			FROM
			(
				SELECT	W.[Work Order No_]	AS WO_No
						, W.No_				AS WOL_No
						, W.[Description]	AS Description
						, W.[No_ Scheduled] AS Scheduled
						, W.[No_ Serviced]	AS Serviced
						, W.[No_ Completed] AS Completed
						, W.Amount			AS Amount
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
					INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
				WHERE W.[No_ Serviced] > 0
					AND W.TYPE = 'PANEL'
					AND T.dp_table IN ('ILOX', 'XRAY')

				UNION ALL
				SELECT	W.[Work Order No_]	AS WO_No
						, W.No_				AS WOL_No
						, W.[Description]	AS Description
						, W.[No_ Scheduled] AS Scheduled
						, W.[No_ Serviced]	AS Serviced
						, W.[No_ Completed] AS Completed
						, W.Amount			AS Amount
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
					INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
				WHERE W.[No_ Serviced] > 0
					AND W.TYPE = 'TEST'
					AND T.dp_table IN ('ILOX', 'XRAY')
			) A
			GROUP BY WO_No
					, WOL_No
					, Description
		) WOL ON WOL.WO_No = WOH.No_
WHERE YEAR(S.Service_Date) = @PARM_YR
	AND Month(S.Service_Date) = @PARM_MONTH
	AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST', 'CANCELLED')

