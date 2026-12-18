SELECT	CASE WHEN T.ProcessedStatus & 128 = 128 THEN 'Duplicate Client Codes'
			WHEN T.ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END AS CATEGORY
		, T.ClientCode
		, C.Inactive
		, C.No_ AS NAVISION_Cust_No
		, C.Name AS NAVISION_Cust_Name
		, T.LOCATION
		, COUNT(*) AS EMP_CT
FROM dbo.EXM_EMPLOYEE_FEED_110544 T
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.Client_Code = T.ClientCode COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE T.LOG_ID = (SELECT MAX(LOG_ID) FROM dbo.EXM_EMPLOYEE_FEED_110544)
	AND (T.ProcessedStatus & 128 = 128 OR T.ProcessedStatus & 32 = 32)
GROUP BY CASE	WHEN T.ProcessedStatus & 128 = 128 THEN 'Duplicate Client Codes'
				WHEN T.ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, T.ClientCode
		, C.Inactive
		, C.No_
		, C.Name
		, T.LOCATION
ORDER BY case when T.ProcessedStatus & 128 = 128 then 'Duplicate Client Codes'
			WHEN T.ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, T.LOCATION
