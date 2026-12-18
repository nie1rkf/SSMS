--========================================
-- Invalid Zip Codes
--========================================
SELECT HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, * FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = '18745331'

/*
UPDATE dbo.PERSONNEL
SET HOME_STATE_PROV = 'AL'
	, HOME_CITY = 'SEMMES'
	, MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
WHERE EMPLOYEE_ID = '18745331'
*/

--========================================
-- Invalid Invalid Characters In Names
--========================================
SELECT LAST_NAME, FIRST_NAME, MIDDLE_NAME, * FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = '14126084'

/*
UPDATE dbo.PERSONNEL
SET LAST_NAME = 'GARCIA'
	, FIRST_NAME = 'URIEL'
	, MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
WHERE EMPLOYEE_ID = '14126084'
*/

--========================================
-- Invalid HEARING Thresholds
--========================================
select * from dbo.EXMFLW_Entities where Batch_ID = '4689544'

SELECT * FROM dbo.HEARING WHERE EMPLOYEE_ID = '18697912' AND YEAR(TEST_DATE) = 1990
/*
UPDATE dbo.HEARING
SET LEFT_3KHZ = 5
	, MOD_DATE_TIME = GETDATE()
	, MOD_USR_NAME = SYSTEM_USER
WHERE EMPLOYEE_ID = '18697912'
	AND YEAR(TEST_DATE) = 1990
	AND TEST_DATE = '2016-09-28 00:00:00.000'
	AND TEST_TIME = '1900-01-01 03:00:00.000'

*/
/*
exec dbo.EXM_EMPLOYEE_MERGE_v2 '18738704', '16293722'

select * 
from dbo.EXM_EMPLOYEE_FEED_103984
where LOG_ID = (select max(id) from dbo.EXM_EMPLOYEE_FEED_log_103984)
	and SECOND_ID = '00869364'

select * 
from dbo.PERSONNEL
where ORG2_ID = '103984'
	and SECOND_ID = '00869364'
*/

--insert into dbo.EXMDTK_BusinessRuleBatchLog (Employee_ID, Table_Ref, User_ID)
--values 
--  ('1874870', 'HEARING', 'doris.johnson')
--, ('1910071', 'HEARING', 'doris.johnson')
--, ('1934625', 'HEARING', 'doris.johnson')
--, ('1954242', 'HEARING', 'doris.johnson')
--, ('1956372', 'HEARING', 'doris.johnson')
--, ('1981708', 'HEARING', 'doris.johnson')
--, ('1983059', 'HEARING', 'doris.johnson')
