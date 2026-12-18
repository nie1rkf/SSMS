SELECT	Dys
		--, WO_No
		, COUNT(*) AS WO_CT
		, AVG(No_Scheduled) AS AVG_No_Scheduled
FROM
(
	SELECT	WOH.WO_No
			, DATEDIFF(DAY, [Service Start Date], WOH.[Service End Date]) + 1 AS Dys
			, CONVERT(INT, WOL.MAX_No_Scheduled) AS No_Scheduled
			, OHS.WOL_OHS_Days
	FROM dbo.uv_WO_Header WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.WO_No
		INNER JOIN
			(
				SELECT	[Work Order No_] AS WO_No
						, MAX([No_ Scheduled]) AS MAX_No_Scheduled
				FROM dbo.uv_WO_LINE
				WHERE Type IN ('PANEL', 'TEST')
				GROUP BY [Work Order No_]
			) WOL ON WOL.WO_No = WOH.WO_No
		INNER JOIN dbo.uv_WOL_OHS_Unit_Days OHS ON OHS.WO_No = WOH.WO_No
	WHERE S.WO_Status NOT IN ('LOST', 'CANCELLED')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
		AND S.Service_Date BETWEEN '1/1/2024' AND '12/31/2024'
		AND DATEDIFF(DAY, [Service Start Date], WOH.[Service End Date]) + 1 = 1
		AND WOL.MAX_No_Scheduled < 30
) X
WHERE Dys <= 5
GROUP BY Dys
ORDER BY DYS DESC
