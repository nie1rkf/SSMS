UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
SET service_type = 'SSO'
WHERE No_ IN (
SELECT DISTINCT WO_No
FROM
(
	select	WOH.NO_ AS WO_No
			, STUFF((SELECT	DISTINCT '|' + TEST_CATEGORY
					FROM
					(
						SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE  (W.[No_ Scheduled] > 0 /* AND W.[No_ Serviced] = 0 */ AND W.[Billing Option] = 'BILLABLE')
							AND W.TYPE IN ('PANEL')
							AND T.dp_table NOT IN ('QUESTIONNAIRE', '')
							AND W.[Work Order No_] = WOH.No_

						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE (W.[No_ Scheduled] > 0 /* AND W.[No_ Serviced] = 0 */ AND W.[Billing Option] = 'BILLABLE')
							AND W.TYPE IN ('TEST')
							AND T.dp_table NOT IN ('QUESTIONNAIRE', '')
							AND W.[Work Order No_] = WOH.No_
					) A
						FOR XML PATH('')),1,1,''
					) AS TEST_CATEGORY
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN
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
					WHERE  (W.[No_ Scheduled] > 0 /* AND W.[No_ Serviced] = 0 */ AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('PANEL')
						AND T.dp_table NOT IN ('QUESTIONNAIRE', '')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
						, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE (W.[No_ Scheduled] > 0 /* AND W.[No_ Serviced] = 0 */ AND W.[Billing Option] = 'BILLABLE')
						AND W.TYPE IN ('TEST')
						AND T.dp_table NOT IN ('QUESTIONNAIRE', '')
				) A
			) WOL ON WOL.WO_No = WOH.No_
where woh.[Service Start Date] >= '11/1/2025'
	and s.WO_Status not in ('LOST', 'CLOSED')
	and woh.service_type in ('AUDIO', 'AUDIO NT')
) X
WHERE TEST_CATEGORY NOT LIKE '%HEARING%')