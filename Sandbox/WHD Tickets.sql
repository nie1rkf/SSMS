USE DataPipe_PROD

select *
from dbo.PERSONNEL
where SECOND_ID = '968927'


exec dbo.EXM_EMPLOYEE_MERGE_v2 '19054128', '18847055'


update dbo.PERSONNEL
set MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
	, HOME_STATE_PROV = NULL
	--, HOME_STATE_PROV = 'WV'
where EMPLOYEE_ID in (
 '19060780'
, '19060891'
, '19060932'
, '19060936'
, '19061457'
, '19061462')

-- select top 1000 * from dbo.EXMDTK_BusinessRuleBatchLog order by id desc

--update dbo.hearing
--set MOD_DATE_TIME = GETDATE()
--	, MOD_USR_NAME = SYSTEM_USER
--	, RIGHT_1KHZ = 25
--where EMPLOYEE_ID = '19056662'
--and TEST_DATE = '03/31/2021'
/*
select *
from 
update dbo.hearing
set LEFT_500HZ =	case when LEFT_500HZ = -1 then 0	else LEFT_500HZ end
	, LEFT_1kHZ =	case when LEFT_1kHZ = -1 then 0		else LEFT_1kHZ end
	, LEFT_2KHZ =	case when LEFT_2KHZ = -1 then 0		else LEFT_2KHZ end
	, LEFT_3KHZ =	case when LEFT_3KHZ = -1 then 0		else LEFT_3KHZ end
	, LEFT_4kHZ =	case when LEFT_4kHZ = -1 then 0		else LEFT_4kHZ end
	, LEFT_6kHZ =	case when LEFT_6kHZ = -1 then 0		else LEFT_6kHZ end
	, LEFT_8kHZ =	case when LEFT_8kHZ = -1 then 0		else LEFT_8kHZ end
	, right_500HZ = case when right_500HZ = -1 then 0	else right_500HZ end
	, right_1kHZ =	case when right_1kHZ  = -1 then 0	else right_1kHZ  end
	, right_2kHZ =	case when right_2kHZ  = -1 then 0	else right_2kHZ  end
	, right_3kHZ =	case when right_3kHZ  = -1 then 0	else right_3kHZ  end
	, right_4kHZ =	case when right_4kHZ  = -1 then 0	else right_4kHZ  end
	, right_6kHZ =	case when right_6kHZ  = -1 then 0	else right_6kHZ  end
	, right_8kHZ =	case when right_8kHZ  = -1 then 0	else right_8kHZ  end
where 
 (employee_id = '17784185'	and test_date = '5/13/2021')
or (employee_id = '19054255'	and test_date = '5/13/2021')
or (employee_id = '19056662'	and test_date = '3/31/2021')
or (employee_id = '19056367'	and test_date = '5/19/2021')
or (employee_id = '16261940'	and test_date = '5/20/2021')
or (employee_id = '3324557'		and test_date = '5/20/2021')
or (employee_id = '3324568'		and test_date = '5/20/2021')
or (employee_id = '3325368'		and test_date = '5/20/2021')
or (employee_id = '14974123'	and test_date = '5/19/2021')
or (employee_id = '14974989'	and test_date = '5/19/2021')
or (employee_id = '16261936'	and test_date = '5/19/2021')
or (employee_id = '3324559'		and test_date = '5/19/2021')
or (employee_id = '3324593'		and test_date = '5/19/2021')
or (employee_id = '3324603'		and test_date = '5/19/2021')
or (employee_id = '3324615'		and test_date = '5/19/2021' and test_time = '1900-01-01 07:16:00.000')
or (employee_id = '3324625'		and test_date = '5/19/2021')
or (employee_id = '3324636'		and test_date = '5/19/2021')
or (employee_id = '3324638'		and test_date = '5/19/2021')
or (employee_id = '3324798'		and test_date = '5/19/2021')
or (employee_id = '3324862'		and test_date = '5/19/2021')
or (employee_id = '3325753'		and test_date = '5/19/2021')
*/

--delete from dbo.hearing where employee_id = '1101464' and test_date = '05/19/2021'
--delete from dbo.hearing where employee_id = '19057004'and test_date = '05/18/2021'
--delete from dbo.hearing where employee_id = '19057005'and test_date = '05/18/2021'
--delete from dbo.hearing where employee_id = '14950301'and test_date = '05/19/2021'