SELECT *
FROM
(
--====================================================================================================================================
	-- 1 - # of EE's invited to take the survey
	SELECT	1 AS CATEGORY
			, 'EES Invited' AS CATEGORY_HEADING
			, 'Invited' AS Result
			, 'EE Invited' AS Worksheet_Tab
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE

	-- 2 - # of EEs who have completed questionnaire
	UNION ALL
	SELECT	2 AS CATEGORY
			, 'EEs Completed' AS CATEGORY_HEADING
			, 'Completed' AS Result
			, REPLACE(REPLACE(PGE.DEPARTMENT, 'Operations', ''), 'Information Technology', 'IT') + ' Completed' AS Worksheet_Tab
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates WHERE DEPARTMENT = PGE.DEPARTMENT) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = PGE.EMPLOYEE_ID
									AND P.WORK_FREQUENCY IS NULL
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = PGE.EMPLOYEE_ID

	-- 3 - # of EEs who been cleared
	UNION ALL
	SELECT	3 AS CATEGORY
			, 'EEs Cleared' AS CATEGORY_HEADING
			, 'Cleared' AS Result
			, REPLACE(REPLACE(PGE.DEPARTMENT, 'Operations', ''), 'Information Technology', 'IT') + ' Cleared' AS Worksheet_Tab
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates WHERE DEPARTMENT = PGE.DEPARTMENT) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = PGE.EMPLOYEE_ID
									AND P.WORK_FREQUENCY IS NULL
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = PGE.EMPLOYEE_ID
	WHERE C.Level_ID <= C.Target_Minimum_Level_ID

	-- 4 - # of EEs who been Deferred
	UNION ALL
	SELECT	4 AS CATEGORY
			, 'EEs Not Cleared' AS CATEGORY_HEADING
			, 'Deferred' AS Result
			, REPLACE(REPLACE(PGE.DEPARTMENT, 'Operations', ''), 'Information Technology', 'IT') + ' Deferred' AS Worksheet_Tab
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates WHERE DEPARTMENT = PGE.DEPARTMENT) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = PGE.EMPLOYEE_ID
									AND P.WORK_FREQUENCY IS NULL
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = PGE.EMPLOYEE_ID
	WHERE C.Level_ID > C.Target_Minimum_Level_ID

	-- 5 - # of EEs who have not completed the questionnaire
	UNION ALL
	SELECT	5 AS CATEGORY
			, 'EEs Partially Completed' AS CATEGORY_HEADING
			, PQ.Status AS Result
			, REPLACE(REPLACE(PGE.DEPARTMENT, 'Operations', ''), 'Information Technology', 'IT') + ' Partially Completed' AS Worksheet_Tab
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates WHERE DEPARTMENT = PGE.DEPARTMENT) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
 	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		INNER JOIN OnClear_Prod.dbo.PERSONNEL_clone P ON P.HOME_EMAIL = PGE.WORK_EMAIL
													AND P.QOrderID = '8970'
		INNER JOIN OnClear_Prod.dbo.QOrderParticipants QPAR 
				INNER JOIN OnClear_Prod.[dbo].ParticipantQues PQ ON PQ.QOrderID = QPAR.QOrderID
															AND PQ.ParticipantID = QPAR.ParticipantID
			ON QPAR.QOrderID = P.QOrderID
				AND QPAR.ParticipantID = P.SECOND_ID
/*
	-- 6 - # Care On Site who been Cleared
	UNION ALL
	SELECT	top 1 6 AS CATEGORY
			, 'Care OnSite Cleared' AS CATEGORY_HEADING
			, 'Cleared' AS Result
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates WHERE DEPARTMENT = PGE.DEPARTMENT) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = PGE.EMPLOYEE_ID
									AND P.WORK_FREQUENCY IS NULL
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = PGE.EMPLOYEE_ID
	WHERE C.Level_ID <= C.Target_Minimum_Level_ID

	-- 7 - # Care On Site who been Deferred
	UNION ALL
	SELECT	top 1 7 AS CATEGORY
			, 'Care OnSite Not Cleared' AS CATEGORY_HEADING
			, 'Deferred' AS Result
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates WHERE DEPARTMENT = PGE.DEPARTMENT) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = PGE.EMPLOYEE_ID
									AND P.WORK_FREQUENCY IS NULL
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = PGE.EMPLOYEE_ID
	WHERE C.Level_ID > C.Target_Minimum_Level_ID
*/

--====================================================================================================================================
	-- 6 - # of EEs who have NOT completed questionnaire
	UNION ALL
	SELECT	6 AS CATEGORY
			, 'EEs NOT Completed' AS CATEGORY_HEADING
			, 'Not Completed' AS Result
			, REPLACE(REPLACE(PGE.DEPARTMENT, 'Operations', ''), 'Information Technology', 'IT') + ' Not Completed' AS Worksheet_Tab
			, PGE.EMPLOYEE_ID
			, PGE.SECOND_ID AS EID
			, PGE.LAST_NAME
			, PGE.FIRST_NAME
			, PGE.DEPARTMENT
			, PGE.SUPERVISOR_NAME
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates WHERE DEPARTMENT = PGE.DEPARTMENT) AS TOT_CT
			, (SELECT COUNT(SECOND_ID) FROM dbo.EXMADHOC_PGEFire_EMailCandidates) AS TOTAL_CT
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		LEFT JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = PGE.EMPLOYEE_ID
									AND P.WORK_FREQUENCY IS NULL
	WHERE P.Employee_ID IS NULL

--====================================================================================================================================
	-- 9 - Names of EEs who were not invited but who competed the questionnaire and cleared
	UNION ALL
	SELECT	9 AS CATEGORY
			, 'EEs Not Invited But Competed The Questionnaire And Cleared' AS CATEGORY_HEADING
			, 'Not Invited But Cleared' AS Result
			, 'Not Invited But Cleared' AS Worksheet_Tab
			, P.EMPLOYEE_ID
			, P.SECOND_ID AS EID
			, P.LAST_NAME
			, P.FIRST_NAME
			, 'Unknown' AS DEPARTMENT
			, 'Unknown' AS SUPERVISOR_NAME
			, 0 AS TOT_CT
			, 0 AS TOTAL_CT
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = '163397'
		AND P.WORK_FREQUENCY = 'N'
		AND C.Level_ID < C.Target_Minimum_Level_ID

	-- 10 - Names of EEs who were not invited but who competed the questionnaire and were not cleared
	UNION ALL
	SELECT	10 AS CATEGORY
			, 'EEs Not Invited But Competed The Questionnaire And Not Cleared' AS CATEGORY_HEADING
			, 'Not Invited But Not Cleared' AS Result
			, 'Not Invited But Not Cleared' AS Worksheet_Tab
			, P.EMPLOYEE_ID
			, P.SECOND_ID AS EID
			, P.LAST_NAME
			, P.FIRST_NAME
			, 'Unknown' AS DEPARTMENT
			, 'Unknown' AS SUPERVISOR_NAME
			, 0 AS TOT_CT
			, 0 AS TOTAL_CT
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = '163397'
		AND P.WORK_FREQUENCY = 'N'
		AND C.Level_ID > C.Target_Minimum_Level_ID

) X
WHERE DEPARTMENT NOT IN ('Regular')
ORDER BY CATEGORY, SUPERVISOR_NAME, LAST_NAME, FIRST_NAME


--SELECT DISTINCT DEPARTMENT FROM dbo.EXMADHOC_PGEFire_EMailCandidates 