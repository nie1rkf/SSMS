select woh.[Customer No_]
		, woh.[Customer Name]
		, c.regulatory_agency
		, woh.[Service City]
		, woh.[Service State]
		, woh.No_ as WO_No
		, YEAR(woh.[Service Start Date]) as YR
		, woh.[Service Start Date]
		, woh.[Service End Date]
		, woh.service_type
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
where c.[Company No_] = '100813'
	and year([Service Start Date]) between 2018 and 2020
	and s.WO_Status not in ('lost', 'cancelled')
	and woh.service_type in ('audio', 'xray', 'mmp')