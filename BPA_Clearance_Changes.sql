SELECT	C.Employee_ID
		, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
		, COALESCE(B.WO_No, 'B' + C.BATCH_ID) AS WO_No
		, C.Batch_ID
		, C.Test_Date + C.Test_Time AS TEST_DATETIME
		, CL.Title AS Target_Minimum_Level
		, MRF.BEFORE_MRF_Level
		, CL1.Title AS Current_Level
		--, MRF1.AFTER_MRF_Level
FROM EXM_Clearance C
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
	INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
										AND CL.Level_ID = C.Target_Minimum_Level_ID
	INNER JOIN dbo.EXM_ClearanceLevels CL1 ON CL1.Review_Category_ID = C.Review_Category_ID
										AND CL1.Level_ID = C.Level_ID
	LEFT OUTER JOIN
		(
			SELECT MR.Employee_ID
					, MR.Test_Date + MR.Test_Time AS TEST_DATETIME
					, MR.Review_Action AS BEFORE_MRF_Review_Action
					, CL.Title AS BEFORE_MRF_Level
					, MAX(MR.Finding_ID) AS ID
			FROM EXM_MedicalReviewFindings MR
				INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = MR.Review_Category_ID
													AND CL.Level_ID = MR.Review_Action
			WHERE MR.Clearance_Effective_Level_Flag = 0
				AND MR.Review_Category_ID = 2
			GROUP BY MR.Employee_ID
					, MR.Test_Date + MR.Test_Time
					, MR.Review_Action
					, CL.Title
		) MRF ON MRF.Employee_ID = C.Employee_ID
			AND MRF.TEST_DATETIME = C.Test_Date + C.Test_Time
	LEFT OUTER JOIN
		(
			SELECT MR.Employee_ID
					, MR.Test_Date + MR.Test_Time AS TEST_DATETIME
					, MR.Review_Action AS AFTER_MRF_Review_Action
					, CL.Title AS AFTER_MRF_Level
					, MAX(MR.Finding_ID) AS ID
			FROM EXM_MedicalReviewFindings MR
				INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = MR.Review_Category_ID
													AND CL.Level_ID = MR.Review_Action
			WHERE MR.Clearance_Effective_Level_Flag = 1
				AND MR.Review_Category_ID = 2
			GROUP BY MR.Employee_ID
					, MR.Test_Date + MR.Test_Time
					, MR.Review_Action
					, CL.Title
		) MRF1 ON MRF1.Employee_ID = C.Employee_ID
			AND MRF1.TEST_DATETIME = C.Test_Date + C.Test_Time
WHERE C.org2_id = '111151'
	AND C.Test_Date > '1/1/2014'
	AND C.Review_Category_ID = 2
	AND MRF.BEFORE_MRF_Review_Action IS NOT NULL
	AND MRF.BEFORE_MRF_Review_Action <> C.Level_ID
ORDER BY C.Employee_ID

--SELECT *
--FROM EXM_Clearance C
--WHERE C.org2_id = '111151'
--	AND C.Test_Date > '1/1/2014'
--	AND C.Review_Category_ID = 2

--SELECT * FROM EXM_MedicalReviewFindings WHERE Employee_ID = '14357792' AND Review_Category_ID = 2
