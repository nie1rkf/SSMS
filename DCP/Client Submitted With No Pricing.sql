select	WOH.No_ AS  WO_No, woh.[Account Administrator]
		, WOL.Type, WOL.No_, WOL.Description, wol.[Billing Option], Price, [No_ Completed], Amount
from dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												--AND WOL.Type = 'PANEL'
												--AND WOL.No_ IN ('00200')
	INNER JOIN dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
where [Account Administrator] = 'LHOADLEY'-- 'JESSICA.BUTLER'
and service_type = 'DATASVCS'
AND [Service Start Date] >= '1/1/2024'
AND C.[Company No_] = '112936'
AND WOL.Price = 0
and wol.[No_ Completed] > 0
and wol.[Billing Option] <> 'CANCELLED'