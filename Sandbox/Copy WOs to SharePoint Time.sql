select	Start_Execute_DateTime
		, End_Execute_DateTime
		, datediff(SECOND, Start_Execute_DateTime, End_Execute_DateTime)
from dbo.NAV_WO_Dispositions_V2
where convert(datetime, convert(date, Start_Execute_DateTime)) = '5/4/2017'
	and SentRpt = 1
order by id

select	Start_Execute_DateTime
		, End_Execute_DateTime
		, datediff(SECOND, Start_Execute_DateTime, End_Execute_DateTime)
from dbo.NAV_WO_Dispositions_V2
where convert(datetime, convert(date, Start_Execute_DateTime)) = '5/8/2017'
	and SentRpt = 1
order by id

select DTE
		, CT
		, min_Execute_DateTime
		, mAX_Execute_DateTime
		, (datediff(SECOND, min_Execute_DateTime, mAX_Execute_DateTime) * 1.0)/ 60 AS Duration
		, (datediff(SECOND, min_Execute_DateTime, mAX_Execute_DateTime) * 1.0) /CT  as Per_CT
FROM
(
	select	convert(datetime, convert(date, Start_Execute_DateTime)) as DTE
			, count(*) as CT 
			, min(Start_Execute_DateTime) as min_Execute_DateTime
			, max(End_Execute_DateTime) as max_Execute_DateTime
			--, datediff(SECOND, Start_Execute_DateTime, End_Execute_DateTime)
	from dbo.NAV_WO_Dispositions_V2
	where SentRpt = 1
	--where convert(datetime, convert(date, Start_Execute_DateTime)) = '5/4/2017'
	group by convert(datetime, convert(date, Start_Execute_DateTime))
) T
where DTE > '4/2/2017'
order by DTE
