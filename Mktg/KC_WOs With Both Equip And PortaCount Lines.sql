select	WO_No
		
from
(
	select woh.No_ as WO_No
			, wol.Type
			, wol.No_
			, wol.Description
	from dbo.[Examinetics$Work Order Header] woh
		inner join dbo.uv_WO_Status s on s.wo_no = woh.no_
		inner join dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.no_
														and charindex('porta', wol.No_) > 0
	where year(s.service_date) = 2021
	union all
	select woh.No_ as WO_No
			, wol.Type
			, wol.No_
			, wol.Description
	from dbo.[Examinetics$Work Order Header] woh
		inner join dbo.uv_WO_Status s on s.wo_no = woh.no_
		inner join dbo.[Examinetics$Work Order Line] wol on wol.[Work Order No_] = woh.no_
														and charindex('equip', wol.No_) > 0
	where year(s.service_date) = 2021
) x
group by WO_No
having count(*) > 1