	DECLARE @VAR_CurrentDate	DATETIME
	DECLARE @PARM_START			DATETIME
	DECLARE @PARM_STOP			DATETIME

	SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	SET @PARM_START		= DATEADD(WEEK, -1, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @VAR_CurrentDate), @VAR_CurrentDate))
	SET @PARM_STOP		= DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, @VAR_CurrentDate), @VAR_CurrentDate))
/*
	--SELECT @PARM_START, @PARM_STOP
SELECT	Company
		, Facility
		, EMPLOYEE_ID
		, LAST_NAME
		, FIRST_NAME
		, TEST_DATE
		, MAX([Shift Retest Needed]			) AS [Shift Retest Needed]
		, MAX([Other Audio Retest Needed]	) AS [Other Audio Retest Needed]
		, MAX([Reviewed No Action]			) AS [Reviewed No Action]
FROM 
(
	SELECT	DISTINCT O2.ORG_NAME AS Company
			, O9.ORG_NAME	AS Facility
			, P.EMPLOYEE_ID	AS EMPLOYEE_ID
			, P.LAST_NAME	AS LAST_NAME
			, P.FIRST_NAME	AS FIRST_NAME
			, H.TEST_DATE	AS TEST_DATE
			, CASE WHEN MRI.TYPE_ID IN (12, 13, 57, 58) THEN 'X' END AS [Shift Retest Needed]
				 --12	Recordable Shift
				 --13	Standard Threshold Shift
				 --57	Recordable/reportable pending receipt of retest
				 --58	Recordable/reportable pending receipt of valid retest
			, CASE WHEN MRI.TYPE_ID IN (16, 30) THEN 'X' END AS [Other Audio Retest Needed]
				 --16	Incomplete Test
				 --30	Retest
			, CASE WHEN MRI.TYPE_ID NOT IN (12, 13, 57, 58, 16, 30) THEN 'X' END AS [Reviewed No Action]
	FROM dbo.HEARING H
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
				INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
			ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		INNER JOIN  dbo.BATCH B ON H.BATCH_ID = B.BATCH_ID
							AND B.Source_Type = 'ONLINE'
							AND B.Source_Detail LIKE '%XMPORTAL%'
							AND B.Source_Detail LIKE '%examinetics.com%'
		INNER JOIN dbo.EXM_MedicalReviewIssues MRI 
				INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Review_Issue_ID = MRI.Issue_ID
															AND MRF.Review_Status= 2 -- Complete
															AND MRF.Review_Action= 2 -- Employer Notification
				INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_ID = MRI.Type_ID
			ON MRI.Employee_ID = H.EMPLOYEE_ID
				AND MRI.Test_Date = H.TEST_DATE
				AND MRI.Test_Time = H.TEST_TIME
	WHERE CONVERT(DATETIME, CONVERT(DATE, MRF.Review_Date)) BETWEEN @PARM_START AND @PARM_STOP
	and p.EMPLOYEE_ID = '2347103'
) X
GROUP BY Company
		, Facility
		, EMPLOYEE_ID
		, LAST_NAME
		, FIRST_NAME
		, TEST_DATE
ORDER BY LAST_NAME, FIRST_NAME
*/
	SELECT	O2.ORG_NAME		AS Company
			, O9.ORG_NAME	AS Facility
			, P.EMPLOYEE_ID	AS EMPLOYEE_ID
			, P.LAST_NAME	AS LAST_NAME
			, P.FIRST_NAME	AS FIRST_NAME
			, H.TEST_DATE	AS TEST_DATE
			, H.TEST_TYPE	AS TEST_TYPE
			, BS.Name		AS BaseStateName
	FROM dbo.HEARING H
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
				INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
			ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		INNER JOIN  dbo.BATCH B ON H.BATCH_ID = B.BATCH_ID
							AND B.Source_Type = 'ONLINE'
							AND B.Source_Detail LIKE '%XMPORTAL%'
							AND B.Source_Detail LIKE '%examinetics.com%'
		INNER JOIN dbo.EXMFLW_Entities E 
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
			ON E.Batch_ID = H.BATCH_ID
			AND E.Table_Ref = 'HEARING'
	WHERE H.TEST_DATE > '1/1/2026'
		AND E.CurrentBaseStateID <> 33
		AND P.EMPLOYEE_ID = '23393959' 



