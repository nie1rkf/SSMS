select	woh.No_ as WO_No
		, woh.[Customer No_]
		, woh.[Customer Name]
		, woh.[Service Address]
		, woh.[Service City]
		, woh.[Service State]
		, woh.[Service Post Code]
		, s.Service_Start_Date
		, s.Service_End_Date
		, rse.Unit_No
from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
	inner join 
		(
			select	distinct [Work Order No_] as WO_No
					, No_ as Unit_No
			from dbo.[Examinetics$Resource Schedule Entry] 
			where Type = 2
				and Purpose = 'shift'
		) rse on rse.WO_No = woh.No_
where c.[Company No_] = '104320'
	and service_type not in ('lost', 'cancelled')
	and year(s.Service_Date) = 2019
order by s.Service_Start_Date