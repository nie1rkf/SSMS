SELECT *
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] A
	INNER JOIN
		(
			SELECT [Work Order No_]
					, MAX([Line No_]) AS MAX_Line
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
			WHERE Type = 'PANEL'
				AND No_ = '00024'
				AND Description = 'RespCLR - Online Questionnaire'
			GROUP BY [Work Order No_]
		) B ON B.[Work Order No_] = A.[Work Order No_]
			AND B.MAX_Line = A.[Line No_]
WHERE A.[Work Order No_] IN (
SELECT WOL.[Work Order No_]
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_NO = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
														AND C.[Company No_] NOT IN ('100030', '100000', '100001')
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
																AND WOL.No_ = '00024'
																AND CHARINDEX('INFORM', WOL.Description) = 0
																--and WOL.Description = 'RespCLR - Inform Jan 2026'
		WHERE WOH.service_type = 'MEDREVIEW'
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
GROUP BY  WOL.[Work Order No_]
HAVING COUNT(*) > 1)
