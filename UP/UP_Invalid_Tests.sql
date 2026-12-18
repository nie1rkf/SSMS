DECLARE @PARM_WO	VARCHAR(20)
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

--SET @PARM_WO		= '723361'
SET @PARM_START		= '3/2/2025'
SET @PARM_STOP		= '3/8/2025'

IF OBJECT_ID('tempdb..#TBL_EVENTID') IS NOT NULL
    DROP TABLE #TBL_EVENTID

CREATE TABLE #TBL_EVENTID
(
	EMPLOYEE_ID	VARCHAR (25)
	, WO_No		VARCHAR(20)
	, Source	VARCHAR(20)
	, TEST_DATE	DATETIME
	, TEST_TIME	DATETIME
	, TEST_TYPE	VARCHAR(20)
	, TESTER	VARCHAR(200)
)


IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID	VARCHAR (25)
	, WO_No		VARCHAR(20)
	, Source	VARCHAR(20)
	, TEST_DATE	DATETIME
	, TEST_TIME	DATETIME
	, TEST_TYPE	VARCHAR(20)
	, TESTER	VARCHAR(200)
)


IF @PARM_WO IS NOT NULL
BEGIN
	INSERT INTO #TBL_EVENTID
		SELECT	H.EMPLOYEE_ID
				, B.WO_No
				, CASE	WHEN B.Source_Type = '3RD_PARTY' AND (Source_Detail = 'LHI Feed' OR CHARINDEX('Acuity', Source_Detail) > 0) THEN 'Acuity'
						WHEN B.Source_Type IN ('CLIENT', 'ONLINE')  AND CHARINDEX('XMPORTAL', Source_Detail) > 0 THEN 'OHN' 
						WHEN B.Source_Type = 'SALUX ON-DEMAND' THEN 'Salux'	END AS Source
				, H.TEST_DATE
				, H.TEST_TIME
				, H.TEST_TYPE
				, CASE WHEN CHARINDEX('|', T1) = 0 THEN H.T1 ELSE LEFT(H.T1, CHARINDEX('|', T1) - 2) END AS TESTER
		FROM dbo.HEARING H
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		WHERE H.ORG2_ID = '100500'
			AND B.WO_No = @PARM_WO

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT EMPLOYEE_ID, WO_No, Source, TEST_DATE, TEST_TIME, TEST_TYPE, TESTER
			FROM #TBL_EVENTID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT EMPLOYEE_ID, WO_No, Source, TEST_DATE, TEST_TIME, TEST_TYPE, TESTER
			FROM #TBL_EVENTID
	END
END
ELSE
BEGIN
	INSERT INTO #TBL_FINAL
		SELECT	H.EMPLOYEE_ID
				, B.WO_No
				, CASE	WHEN B.Source_Type = '3RD_PARTY' AND (Source_Detail = 'LHI Feed' OR CHARINDEX('Acuity', Source_Detail) > 0) THEN 'Acuity'
						WHEN B.Source_Type IN ('CLIENT', 'ONLINE')  AND CHARINDEX('XMPORTAL', Source_Detail) > 0 THEN 'OHN' 
						WHEN B.Source_Type = 'SALUX ON-DEMAND' THEN 'Salux'	END AS Source
				, H.TEST_DATE
				, H.TEST_TIME
				, H.TEST_TYPE
				, CASE WHEN CHARINDEX('|', T1) = 0 THEN H.T1 ELSE LEFT(H.T1, CHARINDEX('|', T1) - 2) END AS TESTER
		FROM dbo.HEARING H
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			INNER JOIN dbo.EXM_MedicalReviewIssues MRI 
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
				ON MRI.Employee_ID = H.EMPLOYEE_ID
					AND MRI.Test_Date = H.TEST_DATE
					AND MRI.Test_Time = H.TEST_TIME
					AND MRI.Review_Category_ID = 15
					--AND MRI.Type_ID IN (7, 15) -- 15-Inconsistent test; 7-Switched ears
					AND MRI.Type_ID IN (16, 33, 30, 7, 12, 13, 57, 58) -- See below of what audiology review messages are accepted on the report
		WHERE H.ORG2_ID = '100500'
			AND MRF.Review_Date BETWEEN @PARM_START AND @PARM_STOP
			AND MRF.Review_Action = 2
			AND MRF.Review_Status = 2
END

--select * from #TBL_FINAL

SELECT P.LAST_NAME + ', ' + P.FIRST_NAME AS LNF_NAME
		, P.SECOND_ID AS EID
		, P.EMPLOYEE_ID AS XID
		, TD.DESCRIPTION + '/' + PD.DESCRIPTION AS CRAFT
		, T.TEST_DATE
		, T.TEST_TYPE
		, T.TESTER
		, CONVERT(DATETIME, CONVERT(DATE, MRF.Review_Date)) AS Review_Date
		, MRI.Hearing_Ears_Affected
		, MRI.Type_ID
		, MRT.Review_Type_Name 
			+ CASE WHEN MRI.Type_ID IN (12, 13) THEN
					CASE WHEN T.TEST_TYPE = 'V' THEN '-Validation Test Conducted' ELSE '-No Validation Test' END
				ELSE '' END AS Review_Type_Name
		, NULLIF(MRF.ReviewComments, '') AS ReviewComments
		, T.Source
		, T.WO_No
FROM #TBL_FINAL T
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	INNER JOIN dbo.EXM_MedicalReviewIssues MRI 
			INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
													AND MRF.Review_Action = 2
													AND MRF.Review_Status = 2
			INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_ID = MRI.Type_ID
			ON MRI.Employee_ID = T.EMPLOYEE_ID
				AND MRI.Test_Date = T.TEST_DATE
				AND MRI.Test_Time = T.TEST_TIME
				AND MRI.Review_Category_ID = 15
				--AND MRI.Type_ID IN (7, 15) -- 15-Inconsistent test; 7-Switched ears
				AND MRI.Type_ID IN (16, 33, 30, 7, 12, 13, 57, 58) -- See below of what audiology review messages are accepted on the report
	LEFT JOIN dbo.PERSPOSITION PP ON PP.EMPLOYEE_ID = P.EMPLOYEE_ID
								AND (GETDATE() BETWEEN PP.FROM_DATE AND PP.TO_DATE
									OR GETDATE() >= PP.FROM_DATE AND PP.TO_DATE IS NULL)	
	LEFT JOIN dbo.POSITIONDEF PD ON PD.POSITION_ID = PP.POSITION_ID

	LEFT JOIN dbo.PERSTASK PT ON PT.EMPLOYEE_ID = P.EMPLOYEE_ID
							AND (GETDATE() BETWEEN PT.FROM_DATE AND PT.TO_DATE
								OR GETDATE() >= PT.FROM_DATE AND PT.TO_DATE IS NULL)	
	LEFT JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
ORDER BY P.LAST_NAME + ', ' + P.FIRST_NAME

/*
16	- Incomplete Test
33	- Abnormal Baseline
30	- Retest
7	- Switched Ears
12	- Recordable Shift
13	- Standard Threshold Shift
57	- Recordable/reportable pending receipt of retest
58	- Recordable/reportable pending receipt of valid retest
*/