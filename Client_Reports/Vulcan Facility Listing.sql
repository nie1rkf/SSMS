select distinct ORG9_NAME as [DemoFeed Plant name]
		, ClientCode as DemoFeed_ClientCode
		, REG_AGENCY  as [DemoFeed Reg Agency]
		, c.No_ as NAV_No
		, c.Name as NAV_Customer_Name
		, c.Client_Code AS NAV_Client_Code
		, c.Inactive	AS NAV_Inactive
from dbo.EXM_EMPLOYEE_FEED_112936 t
	left outer join EXM_NAVISION.dbo.Examinetics$Contact c on c.Client_Code = t.ClientCode collate Latin1_General_100_CI_AS
where LOG_ID = (select max(id) from dbo.EXM_EMPLOYEE_FEED_log_112936)
--and right(ClientCode, 6) = '100000'
order by ORG9_NAME

select max(id) from dbo.EXM_EMPLOYEE_FEED_log_112936

select ORG9_NAME, ClientCode, REG_AGENCY
		, LTRIM(RTRIM(CASE WHEN REG_AGENCY IS NOT NULL THEN LEFT(REG_AGENCY, 1) + ClientCode ELSE ClientCode END))

from dbo.EXM_EMPLOYEE_FEED_112936

where LOG_ID = (select max(id) from dbo.EXM_EMPLOYEE_FEED_log_112936)
and CHARINDEX('100000', ClientCode ) > 0
