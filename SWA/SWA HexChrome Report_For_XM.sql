SELECT	SWA.EMPLOYEE_ID
		, P.SECOND_ID
		, P.LAST_NAME
		, P.FIRST_NAME
		, P.ORG9_ID
		, O9.ORG_NAME
		, TD.DESCRIPTION AS DEPARTMENT
		, PD.DESCRIPTION AS JOB
		, B.WO_No
		, C.Test_Date AS Clearance_Date
		, C.Status AS Clearance_Status
		, C.Level_ID
		, CL.Title AS Clearance_Level
		, C1.Test_Date AS Last_RespClr_Test
		, CASE WHEN YEAR(C1.Test_Date) <> 2019 THEN 'Y' ELSE 'N' END Quest_Needed
FROM dbo.EXMPGM_PersProgramGroup SWA
	INNER JOIN dbo.EXMPGM_ProgramGroup PG
			INNER JOIN dbo.EXMPGM_Program PGM ON PGM.ID = PG.ProgramID
		ON PG.ID = SWA.ProgramGroupID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = SWA.EMPLOYEE_ID
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
	LEFT OUTER JOIN dbo.EXM_Clearance C 
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
		LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
			ON C.Employee_ID = P.EMPLOYEE_ID
				AND YEAR(C.Test_Date) = 2019
				AND C.Review_Category_ID = 13
	LEFT OUTER JOIN dbo.EXM_Clearance C1 
		INNER JOIN
			(
				SELECT Employee_ID
						, MAX(TEST_DATE + Test_Time) AS MAX_TEST_DATE_TIME
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY Employee_ID
			) M ON M.Employee_ID = C1.Employee_ID
				AND M.MAX_TEST_DATE_TIME = C1.Test_Date + C1.Test_Time
		LEFT OUTER JOIN dbo.EXM_ClearanceLevels CL1 ON CL1.Review_Category_ID = C1.Review_Category_ID
											AND CL1.Level_ID = C1.Level_ID
			ON C1.Employee_ID = P.EMPLOYEE_ID
				AND C1.Review_Category_ID = 2
	LEFT JOIN dbo.PERSTASK PT 
			LEFT JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
		ON PT.EMPLOYEE_ID = P.EMPLOYEE_ID
			AND (GETDATE() BETWEEN PT.FROM_DATE AND PT.TO_DATE OR GETDATE() >= PT.FROM_DATE AND PT.TO_DATE IS NULL)	
	LEFT JOIN dbo.PERSPOSITION PP 
			LEFT JOIN dbo.POSITIONDEF AS PD ON PD.POSITION_ID = PP.POSITION_ID
		ON PP.EMPLOYEE_ID = P.EMPLOYEE_ID
			AND (GETDATE() BETWEEN PP.FROM_DATE AND PP.TO_DATE OR GETDATE() >= PP.FROM_DATE AND PP.TO_DATE IS NULL)	
WHERE PGM.ID = 1
	AND PG.ID = 2 
	--AND SWA.Deleted = 0
	AND (C.Level_ID <> 47 OR C.Level_ID IS NULL)
	AND C.Status IS NOT NULL
	AND YEAR(C1.Test_Date) = 2019
ORDER BY B.WO_No
		, P.LAST_NAME
		, P.FIRST_NAME
