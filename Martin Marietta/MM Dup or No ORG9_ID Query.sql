SELECT	CASE WHEN T.ProcessedStatus & 128 = 128 THEN 'Duplicate Client Codes'
			WHEN T.ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END AS CATEGORY
		, T.ClientCode
		, C.Inactive
		, C.No_ AS NAVISION_Cust_No
		, C.Name AS NAVISION_Cust_Name
		, T.Division
		, T.DivisionDescription
		, T.District
		, T.DistrictDescription
		, T.ORG9_NAME AS MM_Feed_Facility_Name
		, T.ORG9_Address
		, T.ORG9_City
		, T.ORG9_State
		, T.ORG9_ZipCode
		, COUNT(*) AS EMP_CT
		, H.TEST_CT
FROM dbo.EXM_EMPLOYEE_FEED_100813 T
	LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.Client_Code = T.ClientCode COLLATE SQL_Latin1_General_CP1_CI_AS
	LEFT OUTER JOIN
		(
			SELECT	ORG9_ID
					, COUNT(*) AS TEST_CT
			FROM dbo.HEARING
			WHERE ORG2_ID = '100813'
			GROUP BY ORG9_ID
		) H on H.ORG9_ID = C.No_ COLLATE Latin1_General_100_CI_AS
WHERE T.LOG_ID = (SELECT MAX(LOG_ID) FROM dbo.EXM_EMPLOYEE_FEED_100813)
	AND (T.ProcessedStatus & 128 = 128 OR T.ProcessedStatus & 32 = 32)
GROUP BY CASE	WHEN T.ProcessedStatus & 128 = 128 THEN 'Duplicate Client Codes'
				WHEN T.ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, T.ClientCode
		, C.Inactive
		, C.No_
		, C.Name
		, T.Division
		, T.DivisionDescription
		, T.District
		, T.DistrictDescription
		, T.ORG9_NAME
		, T.ORG9_Address
		, T.ORG9_City
		, T.ORG9_State
		, T.ORG9_ZipCode
		, H.TEST_CT
ORDER BY case when T.ProcessedStatus & 128 = 128 then 'Duplicate Client Codes'
			WHEN T.ProcessedStatus & 32 = 32 THEN 'No ORG9_ID in NAV' END
		, T.ORG9_NAME
		, COALESCE(H.TEST_CT, 0) DESC