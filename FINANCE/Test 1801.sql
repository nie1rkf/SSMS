select	woh.No_ as WO_No
		, woh.[Service Start Date]
		, woh.[Service End Date]
		, woh.service_type
		, wol.Type
		, wol.no_
		, wol.Description
		, MIS_Reports.[dbo].[uf_NAV_WOL_BestLineItemTotal](woh.No_, wol.[Line No_]) as No_Serviced
		, wol.Price
		, wol.Amount
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.No_
												and wol.no_ = '1810'



