select distinct S.WO_No, s.WO_Status, s.Service_Start_Date, s.Service_End_Date --, rse.*
	--, (select distinct No_ from dbo.[Examinetics$Resource Schedule Entry] rse where rse.[Work Order No_] = woh.No_ and rse.Date = woh.[Service Start Date] and rse.purpose = 'SHIFT' and rse.Type = 2) as UNIT
	--, (select distinct Description from dbo.[Examinetics$Resource Schedule Entry] rse where rse.[Work Order No_] = woh.No_ and rse.Date = woh.[Service Start Date] and rse.purpose = 'SHIFT' and rse.Type = 1) as OHS
	, STUFF((	SELECT distinct ';' + No_
				from dbo.[Examinetics$Resource Schedule Entry] rse
				where rse.[Work Order No_] = woh.No_ 
					and rse.Date = woh.[Service Start Date] 
					and rse.purpose = 'SHIFT' 
					and rse.Type = 2
					FOR XML PATH('')),1,1,''
				) AS UNIT
	, STUFF((	SELECT distinct ';' + Description
				from dbo.[Examinetics$Resource Schedule Entry] rse
				where rse.[Work Order No_] = woh.No_ 
					and rse.Date = woh.[Service Start Date] 
					and rse.purpose = 'SHIFT' 
					and rse.Type = 1
					FOR XML PATH('')),1,1,''
				) AS OHS_LIST

from dbo.[Examinetics$Work Order Header] woh
	inner join dbo.uv_WO_Status s on s.WO_No = woh.No_
	left outer join dbo.[Examinetics$Resource Schedule Entry] rse on rse.[Work Order No_] = woh.No_
														and rse.Date = woh.[Service Start Date]
														--and rse.purpose = 'SHIFT'
where [Account Administrator] = 'JEANA.ENSLEY'
and year([Service Start Date]) = 2020
and s.WO_Status NOT in ('CLOSED', 'LOST', 'CANCELLED')
order by s.Service_Start_Date