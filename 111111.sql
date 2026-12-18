
select *
from PERSONNEL
where EMPLOYEE_ID in (
 '15442026'
, '15442186'
, '15441741'
, '16204814'
, '15442118'
, '15442105'
, '16584004'
, '15442200'
, '16585464'
)

select * from EXM_ORGINFO where ORG_ID = '271392'
-- 480948, 4556335

--exec dbo.up_EXM_EmployeeMove '15442186', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
--exec dbo.up_EXM_EmployeeMove '15441741', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
--exec dbo.up_EXM_EmployeeMove '16204814', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
--exec dbo.up_EXM_EmployeeMove '15442118', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
--exec dbo.up_EXM_EmployeeMove '15442105', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
--exec dbo.up_EXM_EmployeeMove '16584004', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
--exec dbo.up_EXM_EmployeeMove '15442200', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
--exec dbo.up_EXM_EmployeeMove '16585464', '102140', '250025', '112736', '271392', 'Move AND make BATCH_IDs NULL. I will fix them.'
exec up_EXM_GetEmployeeTestList '15442026'
exec up_EXM_GetEmployeeTestList '15442186'
exec up_EXM_GetEmployeeTestList '15441741'
exec up_EXM_GetEmployeeTestList '16204814'
exec up_EXM_GetEmployeeTestList '15442118'
exec up_EXM_GetEmployeeTestList '15442105'
exec up_EXM_GetEmployeeTestList '16584004'
exec up_EXM_GetEmployeeTestList '15442200'
exec up_EXM_GetEmployeeTestList '16585464'
