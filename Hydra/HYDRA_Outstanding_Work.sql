IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TestType				VARCHAR(128)
	, RPT_YR				INT
	, RPT_MON				INT
	, RPT_MonName			VARCHAR(5)
	, RPT_WE				DATETIME
	, TestDate				DATETIME
	, TestCount				INT
	, CurrentStateDateTime	DATETIME
	, BaseStateID			INT
	, BaseStateName			VARCHAR(100)
	, Batch_ID				VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	TestType				
			, YEAR(TestDate) AS RPT_YR				
			, MONTH(TestDate) AS RPT_MON			
			, LEFT(DATENAME(MONTH, TestDate), 3) AS RPT_MonName
			, CONVERT(DATETIME, CONVERT(DATE, DATEADD(d, - DATEPART(dw, TestDate) + 7, TestDate))) AS RPT_WE
			, TestDate				
			, COALESCE(DATAPIPE_TEST_CT, TestCount) AS TestCount
			--, DATAPIPE_TEST_CT AS TestCount
			, CurrentStateDateTime	
			, BaseStateID			
			, BaseStateName			
			, Batch_ID				
	FROM
	(
		SELECT	ET.Table_Ref AS TestType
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
				, S.CreatedDateTime AS CurrentStateDateTime
				, S.BaseStateID
				, S.BaseStateName
				, E.Batch_ID
		FROM dbo.EXMFLW_EntityTypes ET
			INNER JOIN dbo.EXMFLW_Entities E ON E.EntityTypeID = ET.ID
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
						AND Y.BaseStateID NOT IN (33, 34)
				) S ON S.EntityID = E.ID 
			INNER JOIN dbo.Batch B ON B.Batch_ID = E.Batch_ID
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
	) X
	WHERE YEAR(TestDate) IN (2017)
		--and TestType = 'QUESTIONNAIRE'

UPDATE T
SET T.TestType = 'QUEST_HEARING'
FROM #TBL_TEMP T
	INNER JOIN 
		(
			SELECT DISTINCT BATCH_ID
			FROM dbo.HEARING
		) H ON H.BATCH_ID = T.Batch_ID
WHERE TestType = 'QUESTIONNAIRE'

UPDATE T
SET T.TestType = 'QUEST_RESPFIT'
FROM #TBL_TEMP T
	INNER JOIN 
		(
			SELECT DISTINCT BATCH_ID
			FROM dbo.RESPFIT
		) H ON H.BATCH_ID = T.Batch_ID
WHERE TestType = 'QUESTIONNAIRE'

UPDATE T
SET T.TestType = 'QUEST_OTHER'
FROM #TBL_TEMP T
WHERE TestType = 'QUESTIONNAIRE'

SELECT	CASE T.TestType
			WHEN 'QUEST_HEARING'	THEN 'Quest_Hearing'
			WHEN 'QUEST_OTHER'		THEN 'Quest_Other'
			WHEN 'QUEST_RESPFIT'	THEN 'Quest_RespFit' 
			ELSE T.TestType END AS TestType
		, T.RPT_YR				
		, T.RPT_MON				
		, T.RPT_MonName			
		, T.BaseStateID			
		, T.BaseStateName			
		, SUM(T.TestCount) AS TestCount
		, LTRIM(RTRIM(STUFF(
				(	SELECT ', ' + Batch_ID
					FROM #TBL_TEMP
					WHERE TestType = T.TestType 
						AND RPT_YR = T.RPT_YR
						AND RPT_MON = T.RPT_MON
						AND BaseStateID = T.BaseStateID
					ORDER BY Batch_ID
					FOR XML PATH('')),1,1,''
				))) AS Batch_ID_LIST
FROM #TBL_TEMP T
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.Batch_ID
	LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.No_ = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
GROUP BY T.TestType				
		, T.RPT_YR				
		, T.RPT_MON				
		, T.RPT_MonName			
		, T.BaseStateID			
		, T.BaseStateName			
ORDER BY T.TestType
		, T.RPT_YR
		, T.RPT_MON
		, T.BaseStateID

/*
-- Closed WO's That Have Tests In DataPipe
-- The WO’s are CLOSED in Navision but not completed in Hydra and there are tests in DataPipe for those batches.
-- Chances there is no missing data on these.

SELECT	CASE T.TestType
			WHEN 'QUEST_HEARING'	THEN 'Quest_Hearing'
			WHEN 'QUEST_OTHER'		THEN 'Quest_Other'
			WHEN 'QUEST_RESPFIT'	THEN 'Quest_RespFit' 
			ELSE T.TestType END AS TestType
		, T.RPT_YR				
		, T.RPT_MON				
		, T.RPT_MonName			
		, T.BaseStateID			
		, T.BaseStateName			
		, T.TestCount AS DATEPIPE_TestCount
		, T.Batch_ID
FROM #TBL_TEMP T
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.Batch_ID
	LEFT OUTER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			 ON WOH.No_ = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
WHERE S.WO_Status = 'CLOSED'
	AND TestCount IS NOT NULL
	AND RPT_YR = 2015
ORDER BY T.TestType
		, T.RPT_YR
		, T.RPT_MON
		, T.BaseStateID
*/