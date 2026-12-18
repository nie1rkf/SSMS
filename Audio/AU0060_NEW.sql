
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME


SET @PARM_CLIENTID	= '110390'
SET @PARM_START	= DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0)
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF OBJECT_ID('tempdb..#TBL_MRT') IS NOT NULL
	DROP TABLE #TBL_MRT

CREATE TABLE #TBL_MRT
(
	MRT_Type_ID		INT
	, MRT_Message	VARCHAR(100)
	, MRT_Column	VARCHAR(25)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID			VARCHAR (25)
	, LNF_NAME			VARCHAR (250)
	, USE_ID_VALUE		VARCHAR(25) 
	, ORG2_ID			VARCHAR(12)
	, ORG2_NAME			VARCHAR(50) 
	, ORG9_ID			VARCHAR(12) 
	, ORG9_NAME			VARCHAR(50) 
	, TEST_DATE			DATETIME 
	, TEST_DATETIME		DATETIME 
	, MRT_Column		VARCHAR(25)
	, Review_Type_Name	VARCHAR(100)
	, EARS_AFFECTED		VARCHAR(20)
)

INSERT INTO #TBL_MRT (MRT_Type_ID, MRT_Message, MRT_Column)
VALUES	(1, 'Medical Evaluation', 'MED_TAG')
		, (2, 'Asymmetrical Loss (New): Retest Recommended', 'ASYM_TAG')
		, (3, 'Medical Evaluation, Second Notice', 'MED_TAG')
		, (4, 'Asymmetric Loss, Second Notice', 'ASYM_TAG')
		, (22, 'Dizziness Referral', 'MED_TAG')
		, (23, 'Tinnitus Referral', 'MED_TAG')
		, (24, 'Earaches/Ear Drainage Referral', 'MED_TAG')
		, (31, 'Family Physician', 'MED_TAG')
		, (36, 'Asymmetrical Loss (Longstanding) : Medical Evaluation Recommended', 'ASYM_TAG')
		, (46, 'Progressive Low Frequency loss', 'MED_TAG')
		, (50, 'Second Completed Medical Evaluation Override', 'MED_TAG')


INSERT INTO #TBL_FINAL 
	SELECT	H.EMPLOYEE_ID
			, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, P.SECOND_ID AS USE_ID_VALUE
			, P.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, P.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, H.TEST_DATE
			, H.TEST_DATE + ' ' + H.TEST_TIME AS TEST_DATETIME
			, MRT.MRT_Column
			, MRI.Review_Type_Name
			, CASE MR.Hearing_EARS_AFFECTED
				WHEN 'LEFT' THEN 'Left'
				WHEN 'RIGHT' THEN 'Right'
				ELSE 'Both' END AS EARS_AFFECTED
	FROM dbo.HEARING H
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
			INNER JOIN dbo.EXM_MedicalReviewIssues MR 
				INNER JOIN #TBL_MRT MRT ON MRT.MRT_Type_ID = MR.Type_ID
				INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRI ON MRI.Review_Type_ID = MR.Type_ID
				INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = MR.EMPLOYEE_ID 
															AND MR.TEST_DATE = MR.TEST_DATE 
															AND MRF.TEST_TIME = MR.TEST_TIME
															AND MRF.Review_Issue_ID = MR.Issue_ID
															AND MRF.Review_Action = 2
															AND MRF.Review_Status = 2
					ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
						AND MR.TEST_DATE = H.TEST_DATE 
						AND MR.TEST_TIME = H.TEST_TIME	
	WHERE H.ORG2_ID = @PARM_CLIENTID
		AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

--SELECT	* FROM #TBL_FINAL WHERE EMPLOYEE_ID = '15063933' ORDER BY TEST_DATETIME -- '15063933'

--====================================================================================================================================================================
SELECT	EMPLOYEE_ID
		, LNF_NAME
		, USE_ID_VALUE
		, ORG2_ID
		, ORG9_ID
		, TEST_DATETIME
		, Review_Type_Name
		, [MED_TAG], [ASYM_TAG]
FROM
(
	SELECT	EMPLOYEE_ID
			, LNF_NAME
			, USE_ID_VALUE
			, ORG2_ID
			, ORG9_ID
			, TEST_DATETIME
			, MRT_Column
			, Review_Type_Name
			, EARS_AFFECTED
	FROM #TBL_FINAL
) T
PIVOT
(
	MAX(EARS_AFFECTED) FOR MRT_Column IN ([MED_TAG], [ASYM_TAG])
) P
ORDER BY LNF_NAME, TEST_DATETIME

