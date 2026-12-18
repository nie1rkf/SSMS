--SELECT *
--FROM dbo.PERSONNEL
--WHERE SECOND_ID = '02045096'


INSERT INTO dbo.EXMCDF_Start (Employee_ID, Record_Date, Record_Time, ORG2_id, org9_id, Record_Type_ID, Record_Status_ID, Log_DateTime, Log_UserName)
	SELECT	Z.Employee_ID
			, Z.Record_Date
			, Z.Record_Time
			, Z.ORG2_id
			, Z.org9_id
			, Z.Record_Type_ID
			, 2 AS Record_Status_ID
			, GETDATE() AS Log_DateTime
			, 'REQUEUE_AUDIO_REVIEW' AS Log_UserName
	FROM
	(
		SELECT	S.Employee_ID
				, P.LAST_NAME
				, P.FIRST_NAME
				, S.Record_Date
				, S.Record_Time
				, S.ORG2_id
				, S.org9_id
				, O9.ORG_NAME
				, S.Record_Type_ID
				, LS.LastID
				, M.ID
		FROM dbo.EXMCDF_Start S
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
			INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = S.org9_id
			INNER JOIN -- LS Latest Start Record
				(
					SELECT MAX(S1.id) AS LastID
					FROM dbo.EXMCDF_Start S1
					GROUP BY S1.Employee_ID
							, S1.Record_Date
							, S1.Record_Time
							, S1.Record_Type_ID
							, COALESCE(S1.Itemreference, '')
				) LS ON LS.LastID = S.ID 
			LEFT OUTER JOIN
				(
					SELECT ID
					FROM dbo.EXMCDF_Start 
					WHERE Log_UserName = 'REQUEUE_AUDIO_REVIEW'
						AND Record_Status_ID = 2
				) M ON M.ID = LS.LastID
		WHERE S.ORG2_id = '110654'
			AND S.Record_Type_ID = 47
			AND YEAR(S.Record_Date) = 2021
			AND M.ID IS NULL
			--AND S.Employee_ID = '3705199'
	) Z
		LEFT OUTER JOIN
			(
				SELECT  DISTINCT MR.EMPLOYEE_ID
						, MR.TEST_DATE
						, MR.TEST_TIME
						, MR.Type_ID
						, MRT.Review_Type_Name
						, MF.Review_Date
				FROM dbo.EXM_MedicalReviewIssues MR
					INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
				WHERE MR.review_category_id = 15
					AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53, 54, 57, 58, 59, 60, 61, 62, 63) 
					AND MF.REVIEW_ACTION = 2 
					AND MF.REVIEW_STATUS = 2
			) X ON X.Employee_ID = Z.Employee_ID
				AND X.TEST_DATE = Z.Record_Date
				AND  X.TEST_TIME = Z.Record_Time
	WHERE X.Employee_ID IS NOT NULL
		--AND Z.Employee_ID NOT IN ('3692788')

--SELECT *
--FROM dbo.EXMCDF_Start
--WHERE Employee_ID = '16091043'


