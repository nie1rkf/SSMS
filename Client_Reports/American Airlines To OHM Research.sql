select *
from dbo.PERSONNEL
where ORG2_ID = '164579'
--and employee_id = '24464973'
--and SECOND_ID IN ('00971612')
and SECOND_ID like '%654243%'
--and LAST_NAME = 'GOMEZ'
order by LAST_NAME, FIRST_NAME

update dbo.PERSONNEL
set MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
	, SECOND_ID = '00971612'
where EMPLOYEE_ID = '24606917'

select *
from dbo.EXM_ORGINFO
where COMPANY = '164579'
and ORG_NAME like '%envoy%'
and ORG_NAME like '%lax%'

select *-- p.SECOND_ID AS EMPLOYEE_ID, p.LAST_NAME, p.FIRST_NAME, TEST_DATE, TEST_TIME, TEST_TYPE
from dbo.hearing h
	inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = h.EMPLOYEE_ID
where h.employee_id = '22757775'
order by TEST_DATE desc

select DISTINCT P.SECOND_ID, P.LAST_NAME, P.FIRST_NAME, Record_Date, s.Log_DateTime, CONVERT(VARCHAR(10), CONVERT(DATETIME, CONVERT(DATE, EL.Start_DateTime)), 101) AS Sent_Date
	, rl.*
from dbo.EXMCDF_START s
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = s.Employee_ID
	inner join dbo.EXMCDF_Control c on c.Client_Org2 = s.ORG2_id
	left outer join dbo.EXMCDF_Record_Log RL on RL.Record_id = S.ID
	left outer join dbo.EXMCDF_Execute_Log EL on EL.ID = RL.Execute_Log_ID
where s.Employee_ID in ('22757775')

and EL.Start_DateTime is not null
and Record_Date >= '1/1/2025'
and rl.FileName = '3RD_PARTY or OTHER or CLIENT'
order by s.Record_Date
ORDER BY LAST_NAME, FIRST_NAME


select * from dbo.batch where BATCH_ID = '4970847'
\\mercator\CDF\OutGoing\AmericanAirlines\PremiseHealth\HEARING_20261025_030011.csv

select *
from dbo.exm_hearing_test_id
where employee_id = '23264232'
