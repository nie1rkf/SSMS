select *
from dbo.EXM_EMPLOYEE_FEED_111225
where EMPLOYEE_ID = '2200488'
where LAST_NAME = 'lovett'

select *
from EXM_ORGINFO
where ORG_ID = '223954'


select *
from dbo.EXM_EMPLOYEE_FEED_111225
where SECOND_ID like '%9699%'

select *
from PERSONNEL
where EMPLOYEE_ID in ('2200488', '2187925')

select *
from DataPipe_MOD.dbo.MOD
where EMPLOYEE_ID = '2200488'
order by MOD_DATE_TIME desc

select *
from HEARing
where EMPLOYEE_ID = '2187925' --'2200488' '2187925'
order by TEST_DATE desc

select *
from dbo.EXM_FDI_Hearing
where Employee_ID = '002200488'

select *
from dbo.EXM_FDI_Import
where ImportId = 'A0CB2E57-9DEE-4410-8497-09FF9B3CA055'

select * from BATCH where BATCH_ID = '273400'

select *
from HEARing
where EMPLOYEE_ID = '2200488' --'2200488' '2187925'
order by TEST_DATE desc
