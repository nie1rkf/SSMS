SELECT	DISTINCT WOH.No_ AS WO_No	
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
											AND WOL.Type <> 'CHARGE'
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT WO_No
						, TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE W.[No_ Scheduled] > 0 
							AND W.[No_ Serviced] = 0 
							AND W.TYPE = 'PANEL'
							AND T.dp_table IN ('HEARING')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE W.[No_ Scheduled] > 0 
							AND W.[No_ Serviced] = 0 
							AND W.TYPE = 'TEST'
							AND T.dp_table IN ('HEARING')
				) A
			) WOL1 ON WOL1.WO_No = WOH.No_

WHERE WOH.[Service Start Date] BETWEEN DATEADD(MONTH, -6, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	AND WOH.service_type = 'AUDIO'
	AND WOL1.WO_No IS NULL