select	yr, mon, sum(tic_ct) as tic_ct, sum(billing_mins) as billing_mins
from
(
select	year(jt.report_date) as yr
		, month(jt.report_date) as mon
		, count(distinct jt.JOB_TICKET_ID) as tic_ct
		, sum(tn.BILLING_MINUTES) as billing_mins
from dbo.JOB_TICKET jt
	inner join dbo.TECH_NOTE tn on tn.JOB_TICKET_ID = jt.JOB_TICKET_ID
where SUBJECT like '%tableau%'
group by year(jt.report_date)
		, month(jt.report_date)

union
select	year(TECH_NOTE_DATE) as yr
		, month(TECH_NOTE_DATE) as mon
		, count(distinct JOB_TICKET_ID) as tic_ct
		, sum(BILLING_MINUTES) as billing_mins
from dbo.TECH_NOTE
where NOTE_TEXT like '%tableau%'
group by year(TECH_NOTE_DATE)
		, month(TECH_NOTE_DATE)
) x
group by yr, mon
order by yr, mon