select C.regulatory_agency, WOH.No_ AS WO_No, C.[Company No_], C.[Company Name], [Customer No_], [Customer Name], Service_Start_Date, Service_End_Date
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]

WHERE WOH.[Service Start Date] BETWEEN '6/6/2021' AND '6/12/2021'
	AND WOH.service_type = 'AUDIO'
	AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'REQUESTED', 'VERBAL')
	AND C.regulatory_agency = 'MSHA'