USE [MIS_Reports]
GO

/****** Object:  View [dbo].[uv_BI_Audiology_WRE]    Script Date: 2/8/2024 10:39:25 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




CREATE VIEW [dbo].[uv_BI_Audiology_BetterThanTest]
AS
	SELECT	P.ORG2_ID		AS Company_No
			, O2.ORG_NAME	AS Company_Name
			, P.ORG9_ID		AS Customer_No
			, O9.ORG_NAME	AS Customer_Name
			, H.EMPLOYEE_ID
			, P.LAST_NAME
			, P.FIRST_NAME
			, B.WO_No
			, H.BATCH_ID
			, H.TEST_DATE
			, H.TEST_TIME
			, H.TEST_TYPE
			, B.Source_Type
			, MRT.Review_Type_Name
			, MRI.Hearing_Ears_Affected
			, MRF.Reviewer_Name
			, HRA.description AS Review_Action
			, HAS.description AS Review_Status
	FROM DATAPIPE_PROD.dbo.HEARING H
		LEFT OUTER JOIN
			(
				SELECT	EMPLOYEE_ID
				FROM DATAPIPE_PROD.dbo.HEARING
				WHERE YEAR(TEST_DATE) >= 2023
				GROUP BY EMPLOYEE_ID
				HAVING COUNT(*) > 2
			) T ON T.EMPLOYEE_ID = H.EMPLOYEE_ID
		INNER JOIN DATAPIPE_PROD.dbo.PERSONNEL P 
				INNER JOIN DATAPIPE_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
				INNER JOIN DATAPIPE_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
			ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
		INNER JOIN DATAPIPE_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
							AND B.Source_Type = 'SALUX ON-DEMAND'
		INNER JOIN DATAPIPE_PROD.dbo.EXM_MedicalReviewIssues MRI ON MRI.Employee_ID = H.EMPLOYEE_ID
												AND MRI.Test_Date= H.TEST_DATE
												AND MRI.Test_Time = H.TEST_TIME
												AND MRI.Type_ID = 11
		INNER JOIN DATAPIPE_PROD.dbo.EXM_MedicalReviewFindings MRF ON MRF.Review_Issue_ID = MRI.Issue_ID
		INNER JOIN DATAPIPE_PROD.dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_ID = MRI.Type_ID
		INNER JOIN DATAPIPE_PROD.dbo.EXM_Options HRA ON HRA.option_type = 'HEAR_REVIEW_ACTION'
									AND HRA.option_id = MRF.Review_Action
		INNER JOIN DATAPIPE_PROD.dbo.EXM_Options HAS ON HAS.option_type = 'HEAR_ACTION_STATUS'
									AND HAS.option_id = MRF.Review_Status
	WHERE H.TEST_DATE BETWEEN DATEADD(MONTH, -6, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		AND H.TEST_TYPE <> 'X'
		AND T.EMPLOYEE_ID IS NOT NULL
GO
