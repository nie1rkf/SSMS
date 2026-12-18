DECLARE @PARM_BATCHID	VARCHAR(20)
SET @PARM_BATCHID	= '4366002'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TestType				VARCHAR(128)
	, MMYY					DATETIME
	, TestCount				INT
)

IF OBJECT_ID('tempdb..#TBL_MMYY') IS NOT NULL
    DROP TABLE #TBL_MMYY

CREATE TABLE #TBL_MMYY
(
	TestType				VARCHAR(128)
	, MMYY					DATETIME
)

INSERT INTO #TBL_TEMP
	SELECT	TestType				
			, DATEADD(MONTH, DATEDIFF(MONTH, 0, TestDate), 0) AS MMYY
			, COALESCE(SUM(COALESCE(DATAPIPE_TEST_CT, TestCount)), 0) AS TestCount
	FROM
	(
		SELECT	E.Table_Ref AS TestType
				, CASE WHEN WOH.service_type = 'DATASVCS' THEN WOH.[Service End Date] ELSE COALESCE(T.MAX_TEST_DATE, B.Stop) END AS TestDate
				, CASE WHEN E.Table_Ref = 'BATCH' THEN COALESCE(B.Blood_Sample_Tests_Expected, 0) + COALESCE(B.Clinic_Visit_Tests_Expected, 0) 
						+ COALESCE(B.ECG_Tests_Expected, 0) + COALESCE(B.Hearing_Tests_Expected, 0) + COALESCE(B.ILOX_Tests_Expected, 0)
						+ COALESCE(B.Questionnaire_Tests_Expected, 0) + COALESCE(B.RespFit_Tests_Expected, 0) + COALESCE(B.Spirometry_Tests_Expected, 0)
						+ COALESCE(B.Urine_Sample_Tests_Expected, 0) + COALESCE(B.Vision_Tests_Expected, 0) + COALESCE(B.XRay_Tests_Expected, 0)
						+ COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0)
					WHEN E.Table_Ref = 'BLOODSAMPLE' THEN COALESCE(B.Blood_Sample_Tests_Expected, 0)
					WHEN E.Table_Ref = 'CVISIT' THEN COALESCE(B.Clinic_Visit_Tests_Expected, 0)
					WHEN E.Table_Ref = 'ECG' THEN COALESCE(B.ECG_Tests_Expected, 0)
					WHEN E.Table_Ref = 'HEARING' THEN COALESCE(B.Hearing_Tests_Expected, 0)
					WHEN E.Table_Ref = 'ILOX' THEN COALESCE(B.ILOX_Tests_Expected, 0)
					WHEN E.Table_Ref = 'QUESTIONNAIRE' THEN COALESCE(B.Questionnaire_Tests_Expected, 0)
					WHEN E.Table_Ref = 'RESPFIT' THEN COALESCE(B.RespFit_Tests_Expected, 0)
					WHEN E.Table_Ref = 'SPIROMETRY' THEN COALESCE(B.Spirometry_Tests_Expected, 0)
					WHEN E.Table_Ref = 'URINESAMPLE' THEN COALESCE(B.Urine_Sample_Tests_Expected, 0)
					WHEN E.Table_Ref = 'VISION' THEN COALESCE(B.Vision_Tests_Expected, 0)
					WHEN E.Table_Ref = 'XRAY' THEN COALESCE(B.XRay_Tests_Expected, 0)
					WHEN E.Table_Ref = 'EXM_CLEARANCE' THEN (COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0))
					ELSE 0 END AS TestCount
				, T.DATAPIPE_TEST_CT
		FROM dbo.EXMFLW_Entities E
			INNER JOIN
				(
					SELECT	EntityID
							, CreatedDateTime
							, BaseStateID
							, BaseStateName
					FROM
					(
						SELECT	S.EntityID
								, S.CreatedDateTime
								, BS.ID AS BaseStateID
								, BS.Name AS BaseStateName
								, ROW_NUMBER() OVER (PARTITION BY S.EntityID ORDER BY S.CreatedDateTime DESC) AS CurrentState
						FROM dbo.EXMFLW_EntityStateHistory S
							INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					) Y
					WHERE Y.CurrentState = 1
				) S ON S.EntityID = E.ID 
			INNER JOIN dbo.Batch B ON E.Batch_ID = B.Batch_ID
								AND B.Company_No NOT IN ('100000', '100001', '100882')
			LEFT OUTER JOIN [EXAM_PROD].dbo.[Examinetics$Work Order Header] WOH ON WOH.[No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS

			LEFT OUTER JOIN
				(
					SELECT	TestType
							, BATCH_ID
							, MAX_TEST_DATE
							, DATAPIPE_TEST_CT
					FROM
					(
						SELECT	'BLOODSAMPLE' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.BLOODSAMPLE
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'CVISIT' AS TestType
								, BATCH_ID
								, MAX(VISIT_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.CVISIT
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'ECG' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.ECG
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'EXM_CLEARANCE' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.EXM_CLEARANCE
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'HEARING' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.HEARING
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'ILOX' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.ILOX
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'QUESTIONNAIRE' AS TestType
								, BATCH_ID
								, MAX(APPLY_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.QUESTIONNAIRE
						GROUP BY BATCH_ID


						UNION ALL
						SELECT	'RESPFIT' AS TestType
								, BATCH_ID
								, MAX(START_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.RESPFIT
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'SPIROMETRY' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.SPIROMETRY
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'URINESAMPLE' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.URINESAMPLE
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'VISION' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.VISION
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'XRAY' AS TestType
								, BATCH_ID
								, MAX(TEST_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.XRAY
						GROUP BY BATCH_ID
					) A
				) T ON T.TestType = E.Table_Ref
					AND T.BATCH_ID = E.Batch_ID
		WHERE E.EntityTypeID <> 1
			AND S.BaseStateID NOT IN (33, 34)
	) X
	WHERE YEAR(TestDate) IN (2015, 2016)
		--and TestType = 'BLOODSAMPLE'
	GROUP BY TestType				
			, DATEADD(MONTH, DATEDIFF(MONTH, 0, TestDate), 0)

;WITH DATES
AS
(
	SELECT TestType
			, MIN(MMYY) AS MMYY
			, MAX(MMYY) AS MAX_MMYY
	FROM #TBL_TEMP A
	GROUP BY TestType
	
	UNION ALL
	SELECT	TestType
			, DATEADD(MONTH, 1, MMYY) AS MMYY
			, MAX_MMYY
	FROM DATES
	WHERE DATEADD(MONTH, 1, MMYY) <= MAX_MMYY

)

INSERT INTO #TBL_MMYY
	SELECT	TestType
			, MMYY	
	FROM DATES

SELECT	A.TestType
		, A.MMYY
		, YEAR(A.MMYY) AS YR
		, LEFT(DATENAME(MONTH, A.MMYY), 3) AS MonName
		, (SELECT SUM(TestCount) FROM #TBL_TEMP WHERE TestType = A.TestType AND MMYY <= A.MMYY)  AS RunningTotal
FROM #TBL_MMYY A
ORDER BY TestType
		, MMYY
