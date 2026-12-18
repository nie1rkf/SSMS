select *
from
(
select woh.no_
		, woh.[Service Start Date]
		, STUFF(
				(SELECT	DISTINCT '|' + TEST_CATEGORY
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'PANEL'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT', 'VISION')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'TEST'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT', 'VISION')
				) A
					WHERE WO_No = woh.No_
					FOR XML PATH('')),1,1,''
				) AS TEST_CATEGORY
				, wol.Description

from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = woh.No_
	left outer join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
																and wol.Type = 'charge'
																and wol.no_ = 'HCP BINDER'
where service_type = 'audio nt'
	and s.WO_Status not in ('lost', 'cancelled')
) x
where CHARINDEX('hearing', TEST_CATEGORY) = 0
order by [Service Start Date]