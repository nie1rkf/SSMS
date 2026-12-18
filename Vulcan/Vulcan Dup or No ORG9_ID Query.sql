select	case when ProcessedStatus & 1024 = 1024 then 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END AS CATEGORY
		, ClientCode
		, C.Inactive
		, C.No_ as NAVISION_Cust_No
		, C.Name AS NAVISION_Cust_Name
		, ORG9_NAME as Vulcan_Feed_Facility_Name
		, COUNT(*) AS EMP_CT
		, H.TEST_CT
from dbo.EXM_EMPLOYEE_FEED_112936 T
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.Client_Code = T.ClientCode COLLATE SQL_Latin1_General_CP1_CI_AS
													and c.Inactive = 0
	LEFT OUTER JOIN
		(
			select ORG9_ID
					, count(*) as TEST_CT
			from hearing
			WHERE ORG2_ID = '112936'
			GROUP BY ORG9_ID
		) h on h.ORG9_ID = c.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
where LOG_ID = (select max(log_id) from dbo.EXM_EMPLOYEE_FEED_112936)
and (ProcessedStatus & 1024 = 1024
or ProcessedStatus & 32 = 32)
GROUP BY case when ProcessedStatus & 1024 = 1024 then 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, ClientCode
		, C.Inactive
		, C.No_
		, C.Name
		, ORG9_NAME
		, H.TEST_CT
ORDER BY case when ProcessedStatus & 1024 = 1024 then 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, ORG9_NAME
		, COALESCE(TEST_CT, 0) DESC


/*
declare @customer_no	varchar(30)
declare @customer_name	varchar(30)
declare @Client_Code	varchar(30)

set @customer_no	= '255208'
set @customer_name	= 'Polk'
set @Client_Code	= '102930'

--select	Client_Code, Inactive, *
--from EXM_NAVISION.dbo.Examinetics$Contact c
--where [Company No_] = '112936'
--	and Type = 2
--	--and Client_Code = '101295'
--	and Name like '%' + @customer_name + '%'

update c
set c.Client_Code = @Client_Code
	, c.Inactive = 0
from EXM_NAVISION.dbo.Examinetics$Contact c
where [Company No_] = '112936'
	and Type = 2
	and No_ = @customer_no

update dbo.EXM_EMPLOYEE_FEED_112936
set ORG9_ID = @customer_no
	, ProcessedStatus = ProcessedStatus - 32
where LOG_ID = (select max(log_id) from dbo.EXM_EMPLOYEE_FEED_112936)
	and ClientCode = @Client_Code
	and ProcessedStatus & 32 = 32

select *
from dbo.EXM_EMPLOYEE_FEED_112936 T
where LOG_ID = (select max(log_id) from dbo.EXM_EMPLOYEE_FEED_112936)
	--and ((ProcessedStatus & 1024 = 1024
	--or ProcessedStatus & 32 = 32))
	and ClientCode = @Client_Code

*/