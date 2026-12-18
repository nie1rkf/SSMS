select b.WO_No, woh.[Service Start Date], woh.[Service End Date], woh.service_type, COUNT(r.employee_id) as QNFT_Test
		, b1.WO_No
		, woh1.[Service Start Date], woh1.[Service End Date], woh1.service_type, COUNT(c.Employee_ID) AS Clearance_Test
		, DATEDIFF(day,  woh1.[Service Start Date], woh.[Service Start Date]) as Dys
from dbo.RESPFIT r
	inner join dbo.BATCH b on b.BATCH_ID = r.BATCH_ID
	inner join EXM_NAVISION.[dbo].[Examinetics$Work Order Header] woh on woh.no_ = b.WO_No collate Latin1_General_100_CI_AS
	left outer join dbo.EXM_Clearance c 
			inner join dbo.BATCH b1 on b1.BATCH_ID = c.BATCH_ID
			inner join EXM_NAVISION.[dbo].[Examinetics$Work Order Header] woh1 on woh1.no_ = b1.WO_No collate Latin1_General_100_CI_AS
		on c.Employee_ID = r.EMPLOYEE_ID
			and c.Test_Date  > '1/1/2024'
			and c.Review_Category_ID = 2
where r.START_DATE > '1/1/2024'
	and charindex('QNFT', TEST_TYPE) > 0
	and b.WO_No <> '324647'
	--and b.WO_No = '521160'
group by b.WO_No, woh.[Service Start Date], woh.[Service End Date], woh.service_type
		, b1.WO_No, woh1.[Service Start Date], woh1.[Service End Date], woh1.service_type
order by b.WO_No, woh.[Service Start Date]
