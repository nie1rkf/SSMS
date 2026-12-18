select *
from
(
select 'BASF' AS Source, ID, [EMPLOYEE_ID] AS XID, SECOND_ID AS EID, LAST_NAME, FIRST_NAME, [TEST_DATE_DT], [TEST_TIME_DT], [L_500HZ], [L_1KHZ], [L_2KHZ], [L_3KHZ], [L_4KHZ], [L_6KHZ], [L_8KHZ], [R_500HZ], [R_1KHZ], [R_2KHZ], [R_3KHZ], [R_4KHZ], [R_6KHZ], [R_8KHZ]
from dbo.EXMCDF_DataImport_BASF
where id in (9815193




)



union all
select 'Hydra' AS Source, b.ID, h.EMPLOYEE_ID AS XID, p.SECOND_ID AS EID, p.LAST_NAME, p.FIRST_NAME, h.TEST_DATE, h.TEST_TIME, [LEFT_500HZ], [LEFT_1KHZ], [LEFT_2KHZ], [LEFT_3KHZ], [LEFT_4KHZ], [LEFT_6KHZ], [LEFT_8KHZ], [RIGHT_500HZ], [RIGHT_1KHZ], [RIGHT_2KHZ], [RIGHT_3KHZ], [RIGHT_4KHZ], [RIGHT_6KHZ], [RIGHT_8KHZ]
from dbo.HEARING h
	inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = h.EMPLOYEE_ID
	inner join dbo.EXMCDF_DataImport_BASF b on b.EMPLOYEE_ID = h.EMPLOYEE_ID
											and b.TEST_DATE_DT  = h.TEST_DATE
											and b.TEST_TIME_DT = h.TEST_TIME
											and b.id in  (9815193


)


) x
order by LAST_NAME, FIRST_NAME, tEST_DATE_DT, Source

--SELECT * 
--FROM dbo.EXMCDF_DataImport_BASF 
--WHERE EMPLOYEE_ID = '18346165'
--AND TEST_DATE_DT = '7/27/2022'
--ORDER BY ID DESC

--update dbo.HEARING
--set MOD_DATE_TIME = GETDATE()
--	, MOD_USR_NAME = SYSTEM_USER
--	, RIGHT_1KHZ = 5
----select * from dbo.HEARING
--where EMPLOYEE_ID = '19193134'
--	and test_date = '12/7/2021'
--	and test_time = '1900-01-01 03:00:00.000'

