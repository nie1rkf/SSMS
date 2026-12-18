SELECT	D.AccountingPeriodName AS Period
		, WOH.No_ AS WO_No
		, S.Service_Date
		, S.WO_Status
		, WOH.[Account Administrator]
		, woh.Invoiced
		--, WOL.Line_CT
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
	--LEFT OUTER JOIN
	--	(
	--		SELECT	[Work Order No_] AS WO_No
	--				, COUNT([Line No_]) AS Line_CT
	--		FROM dbo.[Examinetics$Work Order Line]
	--		GROUP BY [Work Order No_]
	--	) WOL ON WOL.WO_No = WOH.No_
WHERE D.AccountingPeriodYear = 2020
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED', 'OPEN', 'REQUESTED', 'VERBAL')
	AND WOH.[Account Administrator] = 'SVCDATA.CREATEWO'
	--AND WOL.Line_CT IS NULL
ORDER BY S.Service_Date