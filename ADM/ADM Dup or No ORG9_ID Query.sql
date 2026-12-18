select	case when ProcessedStatus & 1024 = 1024 then 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END AS CATEGORY
		, T.Client_Code
		, C.Inactive	
		, C.No_ as NAVISION_Cust_No
		, C.Name AS NAVISION_Cust_Name
		, FACILITY_NAME as Vulcan_Feed_Facility_Name
		, COUNT(*) AS EMP_CT
		--, H.TEST_CT
from dbo.EXM_EMPLOYEE_FEED_110697 T
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.Client_Code = T.Client_Code COLLATE SQL_Latin1_General_CP1_CI_AS
													AND C.[Company No_] = '110697'
													and c.Inactive = 0
where LOG_ID = (select max(log_id) from dbo.EXM_EMPLOYEE_FEED_110697)
and (ProcessedStatus & 1024 = 1024
or ProcessedStatus & 32 = 32)
GROUP BY case when ProcessedStatus & 1024 = 1024 then 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, T.CLIENT_CODE
		, C.Inactive
		, C.No_
		, C.Name
		, FACILITY_NAME
ORDER BY case when ProcessedStatus & 1024 = 1024 then 'Duplicate Client Codes'
			WHEN ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, FACILITY_NAME


