with cte
as
(
	select woh.[Customer No_]
			, woh.[Customer Name]
			, woh.No_ as wo_no
			, woh.[Service Start Date]
			, woh.[Service End Date]
			, DATEDIFF(day, [Service Start Date], [Service End Date]) + 1 as diff
			, woh.[Service Start Date] as TEST_DATE
	from EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
		inner join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = woh.No_
		inner join EXM_NAVISION.dbo.Examinetics$Contact c on c.No_ = woh.[Customer No_]
	where c.[Company No_] = '102427'
		and year(s.Service_Date) = 2019
		and s.WO_Status not in ('lost', 'Cancelled')
		and woh.service_type in ('audio', 'mmp', 'xray')
		--and woh.[Customer No_] = '157716'

	union all
	select [Customer No_]
			, [Customer Name]
			, wo_no
			, [Service Start Date]
			, [Service End Date]
			, diff
			, dateadd(day, 1, TEST_DATE) as TEST_DATE
	from cte
	where dateadd(day, 1, TEST_DATE) <= [Service End Date]
)

select	cte.[Customer No_]
		, cte.[Customer Name]
		, cte.wo_no
		, cte.[Service Start Date]
		, cte.[Service End Date]
		, cte.TEST_DATE
		, coalesce(EMP_ct, 0) AS EMP_CT
		, coalesce(test_ct, 0) AS TEST_CT
from cte
	left outer join
		(
			select	b.WO_No
					, h.TEST_DATE
					, count(DISTINCT h.EMPLOYEE_ID) as EMP_ct
					, count(h.EMPLOYEE_ID) as test_ct
					--, h.EMPLOYEE_ID
			from dbo.HEARING h
				inner join dbo.BATCH b on b.batch_id = h.BATCH_ID
			where h.ORG2_ID = '102427'
				and year(h.TEST_DATE) = 2019
			group by b.WO_No
					, h.TEST_DATE
		) h1 on h1.WO_No = cte.wo_no collate Latin1_General_100_CI_AS
			and h1.TEST_DATE = cte.TEST_DATE
where coalesce(test_ct, 0) > 0
--where cte.wo_no = '502325'and EMPLOYEE_ID = '18138913'
order by wo_no --, EMPLOYEE_ID
