
DECLARE @PARM_EMPLOYMENT_STATUS VARCHAR(12)
SET @PARM_EMPLOYMENT_STATUS = 'Active'


SELECT	EMPLOYEE_ID
		, Last_Name
		, First_Name
		, Client
		, Second_ID
		, ERROR
FROM
(
	SELECT	DISTINCT P.EMPLOYEE_ID											AS EMPLOYEE_ID
			, COALESCE(P.LAST_NAME, '')								AS Last_Name
			, COALESCE(P.FIRST_NAME, '')							AS First_Name
			, COALESCE(CO.ORG_NAME, '') + ' (' + P.ORG2_ID + ') '	AS Client
			, COALESCE(P.SECOND_ID, '')								AS Second_ID
			, 'on ' + CONVERT(VARCHAR(10), EL.Start_DateTime, 121) + ' at ' + CONVERT(VARCHAR(5), EL.Start_DateTime, 114)   
				+ ', had a Null or duplicated second_id (Current Value:' + COALESCE(P.SECOND_ID, 'NULL') + ')'
				+ ' preventing the ' + RT.Name + ' test on ' + CONVERT(VARCHAR(27), S.Record_Date + S.Record_Time, 121) 
				+ ' from being communicated to the client.'			AS ERROR
	FROM dbo.EXMCDF_Record_Log L 
		INNER JOIN dbo.EXMCDF_Execute_Log EL ON EL.ID  = L.Execute_Log_ID
		INNER JOIN dbo.EXMCDF_Start S ON S.ID = L.Record_id
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID 
		INNER JOIN dbo.EXMCDF_Record_Type RT ON RT.ID = S.Record_Type_ID 
		INNER JOIN dbo.ORGINFO CO ON CO.ORG_INFO_ID = P.ORG2_ID 
	WHERE L.Record_Execute_Status & 4 = 4 
		AND L.Record_Execute_Status & 11 = 0  
		AND L.ID = (SELECT MAX(L2.ID) 
					FROM dbo.EXMCDF_Record_Log L2 
						INNER JOIN dbo.EXMCDF_Start S2 ON S2.ID = L2.Record_id
					WHERE S2.Employee_ID = S.Employee_ID
						AND S2.Record_Date = S.Record_Date
						AND S2.Record_Time = S.Record_Time
						AND S2.Record_Type_ID = S.Record_Type_ID)
		AND (P.EMPLOYMENT_STATUS = @PARM_EMPLOYMENT_STATUS OR @PARM_EMPLOYMENT_STATUS IS NULL)
		AND YEAR(CONVERT(DATETIME, CONVERT(DATE, S.Log_DateTime))) = YEAR(DATEADD(MONTH, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))

	UNION ALL
	SELECT	DISTINCT P.EMPLOYEE_ID											AS EMPLOYEE_ID
			, COALESCE(P.LAST_NAME, '')								AS Last_Name
			, COALESCE(P.FIRST_NAME, '')							AS First_Name
			, COALESCE(CO.ORG_NAME, '') + ' (' + P.ORG2_ID + ') '	AS Client
			, COALESCE(P.SECOND_ID, '')								AS Second_ID
			, 'has a bad BATCH_ID preventing the ' + RT.Name + ' test on ' + CONVERT(VARCHAR(27), S.Record_Date + S.Record_Time, 121)
				+ ' from being communicated to the client.'			AS ERROR
	FROM dbo.EXMCDF_Record_Log L 
		INNER JOIN dbo.EXMCDF_Start S ON S.ID = L.Record_id
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID 
		INNER JOIN dbo.EXMCDF_Record_Type RT ON RT.ID = S.Record_Type_ID 
		INNER JOIN dbo.ORGINFO CO ON CO.ORG_INFO_ID = P.ORG2_ID 
	WHERE L.Record_Execute_Status & 48 = 16 
		AND L.Record_Execute_Status & 11 = 0  
		AND L.ID = (SELECT MAX(L2.id) 
					FROM dbo.EXMCDF_Record_Log L2 
						INNER JOIN dbo.EXMCDF_Start S2 ON S2.ID = L2.Record_id
					WHERE S2.Employee_ID = S.Employee_ID
						AND S2.Record_Date = S.Record_Date
						AND S2.Record_Time = S.Record_Time
						AND S2.Record_Type_ID = S.Record_Type_ID)
		AND (P.EMPLOYMENT_STATUS = @PARM_EMPLOYMENT_STATUS OR @PARM_EMPLOYMENT_STATUS IS NULL)
		AND YEAR(CONVERT(DATETIME, CONVERT(DATE, S.Log_DateTime))) = YEAR(DATEADD(MONTH, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
) X
WHERE CHARINDEX('104038', Client) = 0
ORDER BY CLIENT
		, Last_name
		, First_Name	
