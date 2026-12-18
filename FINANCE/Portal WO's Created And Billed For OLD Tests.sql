select woh.No_ as WO_No
		, S.WO_Status
		, C.[Company No_]
		, C.[Company Name]
		, WOH.[Customer No_]
		, WOH.[Customer Name]
		, B.Date_Created
		, WOL.Type
		, WOL.No_
		, WOL.Description
		, WOL.[No_ Completed]
		, WOL.Price
		, WOL.Amount
		, WOL.[Invoice No_]
		, WOL.[No_ Invoiced]
from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	inner join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = woh.No_
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	inner join EXM_NAVISION.dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
															--AND WOL.[Invoice No_] <> ''
															AND WOL.Price <> 0
	inner join dbo.BATCH b on b.WO_No = woh.No_ COLLATE Latin1_General_100_CI_AS
						and b.Date_Received_DCP = '4/19/2021'
						and CHARINDEX('xmportal', b.Source_Detail) > 0
						and year(b.Date_Created ) <> 2021
ORDER BY C.[Company Name], WOH.[Customer Name]