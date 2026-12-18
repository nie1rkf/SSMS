SELECT	INTERVAL
		--, Service_Date
		, SUM(RPR_Revenue) AS RPR_Revenue
		--, RPR_Revenue
FROM
(
	select	CASE	WHEN S.Service_Date BETWEEN '11/24/2016' AND DATEADD(DAY, 30, '11/24/2016')		THEN '30'
					WHEN S.Service_Date BETWEEN DATEADD(DAY, 30, '11/24/2016') AND DATEADD(DAY, 60, '11/24/2016')		THEN '60'
					WHEN S.Service_Date BETWEEN DATEADD(DAY, 60, '11/24/2016') AND DATEADD(DAY, 90, '11/24/2016')		THEN '90'
					WHEN S.Service_Date BETWEEN DATEADD(DAY, 90, '11/24/2016') AND DATEADD(DAY, 120, '11/24/2016')	THEN '120'
					ELSE '>120'
					END AS INTERVAL
			, S.Service_Date
			, MIS_Reports.dbo.uf_NAV_WO_RPRRevenue(WOH.No_, 1, 0) AS RPR_Revenue
	from dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	where S.Service_Date >= '11/24/2016'
		and service_type = 'AUDIO'
		and Source = 'CINTAS'
		--AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
		AND S.WO_Status IN ('OPEN')
) X	
--WHERE INTERVAL IS NULL
GROUP BY INTERVAL
ORDER BY INTERVAL DESC