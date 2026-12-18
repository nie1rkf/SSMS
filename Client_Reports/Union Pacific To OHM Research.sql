select *
from dbo.PERSONNEL
where ORG2_ID = '100500'
--and employee_id = '23975323'
and SECOND_ID IN ('00536012')
--and LAST_NAME = 'Mey'
order by LAST_NAME, FIRST_NAME

SELECT * FROM dbo.EXM_EMPLOYEE_FEED_100500 WHERE EmployeeLastName = 'BEN' AND EmployeeFirstName = 'Gary'

select BIRTH_DATE, * from dbo.PERSONNEL where org2_id = '100500' and last_name like '%esparza%' order by FIRST_NAME
update dbo.PERSONNEL
set MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
	, SECOND_ID = '00271786'
where EMPLOYEE_ID = '24528012'

exec dbo.EXM_EMPLOYEE_MERGE '24528012', '1883034'

--select * from dbo.BATCH where BATCH_ID = '5126825'
--select *
--from dbo.hearing
--where EMPLOYEE_ID = '23545009'
select *
from dbo.hearing c
	inner join dbo.BATCH b on b.BATCH_ID = c.Batch_ID
where b.WO_No = '715765'
and Test_Date = '3/5/2026'
--and Employee_ID = '23242028'
order by Test_Time

--select *
--from dbo.HEARATTCH
--where EMPLOYEE_ID = '24355977'

select DISTINCT
		-- P.EMPLOYEE_ID, P.SECOND_ID, P.LAST_NAME, P.FIRST_NAME
		s.Employee_ID
		, S.Record_Date, s.Record_Time, s.Log_DateTime
		, CONVERT(VARCHAR(10), CONVERT(DATETIME, CONVERT(DATE, EL.Start_DateTime)), 101) AS Sent_Date
		--, rl.*
		--, rl.FileName
		, replace(replace(RL.FileName, '_AUDIONOTIF', ''), '_AUDIO', '') + '.pgp' AS FileName_MOD
		--, RL.FileName
from dbo.EXMCDF_START s
	--INNER JOIN
	--	(	
	--		SELECT Employee_ID, MAX(S1.ID) AS MAX_ID
	--		FROM dbo.EXMCDF_START S1
	--			inner join dbo.EXMCDF_Control c1 on c1.Client_Org2 = s1.ORG2_id
	--		WHERE C1.ID = 40
	--			AND S1.Record_Type_ID = 47
	--		GROUP BY Employee_ID, Record_Date, Record_Time
	--	) M ON M.MAX_ID = S.ID
	left outer joIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = s.Employee_ID
	inner join dbo.EXMCDF_Control c on c.Client_Org2 = s.ORG2_id
	left outer join dbo.EXMCDF_Record_Log RL on RL.Record_id = S.ID
	left outer join dbo.EXMCDF_Execute_Log EL on EL.ID = RL.Execute_Log_ID
where C.ID = 40
--AND S.Record_Type_ID = 177
--and s.Log_DateTime >= '1/1/2025'
and s.Employee_ID in ('24496396') --('1896403') -- ('24496396')-- ('24508787')
order by s.Record_Date


and rl.FileName is not null
and rl.FileName not like 'UnionPacific_ExamResults_AUDIONOTIF%'
and rl.FileName not in ('Test Type was O', 'Test Type was X')
order by p.Employee_ID, s.Record_Date, s.Record_Time
--and p.SECOND_ID in ('00231076', '00213076')
--and year(s.record_date) = 2025

select BIRTH_DATE, *
from dbo.PERSONNEL
where org2_id = '100500'
and SECOND_ID in ('00426865', '0Omnr666')

select * from dbo.HEARING where EMPLOYEE_ID = '23231267'
select * from dbo.EXMCDF_START where EMPLOYEE_ID = '1897854'
select * from dbo.BATCH where batch_id = '5060791'
select * from dbo.EXM_EMPLOYEE_MERGE_LOG where Destin_EMPLOYEE_ID = '1896403'

--	exec dbo.EXM_EMPLOYEE_MERGE '24295598', '1955163'

update dbo.PERSONNEL
set MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
	, SECOND_ID = '00426865'
where EMPLOYEE_ID = '24295598'


UnionPacific_ExamResults_20260626095438263_00019.xml.pgp

select * from dbo.PERSONNEL where ORG2_ID = '102363' and WORK_EMAIL is null
select * from dbo.PERSONNEL where ORG2_ID = '102363' and HOME_ADDRESS is null and EMPLOYMENT_STATUS = 'Active'


select *
from dbo.BATCH
where Company_No = '100001'
and Source_Type = 'unit'
and DESCRIPTION like '%mobile%'
order by Date_Created desc