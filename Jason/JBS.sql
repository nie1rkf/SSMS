select year(h.test_date) as Yr
		, count(*) CT
from dbo.BATCH b
	inner join dbo.hearing h on h.BATCH_ID = b.BATCH_ID

where b.Company_No = '111564'
	and year(h.test_date) >= 2013
	and CHARINDEX('xmportal', source_detail) > 0
group by year(h.test_date)


SELECT YEAR(WOH.[Service Start Date]) AS Yr
		, COUNT(WOL.[Work Order No_]) AS CT
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
														AND WOL.Type = 'TEST' 
														AND WOL.No_ = '5070'
														AND WOL.[Billing Option] <> 'CANCELLED'
WHERE YEAR(WOH.[Service Start Date]) >= 2013
	AND WOH.service_type IN ('DATASVCS', 'PROSVCS')
	--AND NULLIF(WOH.date_reported, '17530101') IS NULL
	AND C.[Company No_] = '111564'
GROUP BY YEAR(WOH.[Service Start Date])