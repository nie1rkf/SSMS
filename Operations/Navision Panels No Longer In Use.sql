SELECT P.panel_no AS Panel_No
		, P.description AS Panel_Description
		, NULLIF(P.active_date, '1/1/1753') AS active_date
		, NULLIF(P.inactive_date, '1/1/1753') AS inactive_date
FROM dbo.Examinetics$panel P
	LEFT OUTER JOIN
		(
			SELECT	DISTINCT WOL.No_ AS Panel_No
			FROM dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type = 'PANEL'
			WHERE WOH.[Service Start Date] BETWEEN '1/1/2013' AND '12/31/2017'
		) X ON X.Panel_No = P.panel_no

WHERE X.Panel_No IS NULL
ORDER BY P.panel_no

