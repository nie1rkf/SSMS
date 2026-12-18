DECLARE @PARM_BATCHID	VARCHAR(20)
SET @PARM_BATCHID	= '4366002'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TestType				VARCHAR(128)
	, TestDate				DATETIME
	, TestCount				INT
	, DATAPIPE_TEST_CT		INT
	, RPT_WE				DATETIME
	, CurrentStateDateTime	DATETIME
	, BaseStateID			INT
	, BaseStateName			VARCHAR(100)
	, Batch_ID				VARCHAR(20)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	TestType		VARCHAR(128)
	, RPT_YR		INT
	, RPT_MON		INT
	, RPT_MonName	VARCHAR(3)
	, RPT_WE		DATETIME
	, TestYR		INT
	, TestMon		INT
	, TestMonName	VARCHAR(3)
	, TestCount		INT
	, Batch_ID		VARCHAR(20)
)

INSERT INTO #TBL_TEMP
	SELECT	TestType				
			, TestDate				
			, TestCount				
			, DATAPIPE_TEST_CT		
			, RPT_WE				
			, CurrentStateDateTime	
			, BaseStateID			
			, BaseStateName			
			, Batch_ID				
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
				, CASE	WHEN S.BaseStateID = 33 
						THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, S.CreatedDateTime), -2) 
						ELSE CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, GETDATE()) + 7, CONVERT(DATE, GETDATE()))) END AS RPT_WE

				, S.CreatedDateTime AS CurrentStateDateTime
				, S.BaseStateID
				, S.BaseStateName
				, E.Batch_ID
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
						AND Y.BaseStateID <> 33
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
			AND S.BaseStateID <> 34
	) X
	WHERE YEAR(TestDate) IN (2015, 2016)
		AND YEAR(RPT_WE) IN (2016)
		AND RPT_WE > CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))) 
		AND BaseStateID <> 33
		--and TestType = 'BLOODSAMPLE'

	SELECT * FROM #TBL_TEMP	ORDER BY TestDate, TestCount
/*
;WITH CTE
AS
(
	SELECT	TestType
			, YEAR(DATEADD(d, - DATEPART(dw, CONVERT(DATE, TestDate)) + 7, CONVERT(DATE, TestDate))) AS RPT_YR				
			, MONTH(DATEADD(d, - DATEPART(dw, CONVERT(DATE, TestDate)) + 7, CONVERT(DATE, TestDate))) AS RPT_MON			
			, CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, CONVERT(DATE, TestDate)) + 7, CONVERT(DATE, TestDate)))	AS RPT_WE
			--, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS TestDate				
			, SUM(COALESCE(DATAPIPE_TEST_CT, TestCount)) AS TestCount
			--, Batch_ID
	FROM #TBL_TEMP 
	WHERE TestType = 'BLOODSAMPLE'
	GROUP BY TestType
			, YEAR(DATEADD(d, - DATEPART(dw, CONVERT(DATE, TestDate)) + 7, CONVERT(DATE, TestDate)))
			, MONTH(DATEADD(d, - DATEPART(dw, CONVERT(DATE, TestDate)) + 7, CONVERT(DATE, TestDate)))
			, CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, CONVERT(DATE, TestDate)) + 7, CONVERT(DATE, TestDate)))

	UNION ALL
	SELECT	CTE.TestType				
			, YEAR(DATEADD(d, 7, CTE.RPT_WE)) AS RPT_YR
			, MONTH(DATEADD(d, 7, CTE.RPT_WE)) AS RPT_MON
			, DATEADD(d, 7, CTE.RPT_WE) AS RPT_WE
			--, CTE.TestDate
			, CTE.TestCount
			--, CTE.Batch_ID
	FROM CTE
		INNER JOIN #TBL_TEMP T ON T.TestType = CTE.TestType
							AND T.RPT_WE = CTE.RPT_WE
							--AND T.Batch_ID = CTE.Batch_ID
	WHERE DATEADD(d, 7, CTE.RPT_WE) <= T.RPT_WE
)

--SELECT TestType
--		, RPT_YR
--		, RPT_MON
--		, SUM(TestCount) AS TestCount
--FROM
--(
	--SELECT	DISTINCT TestType
	--		, RPT_YR
	--		, RPT_MON
	--		, RPT_WE
	--		, TestCount AS TestCount
	SELECT *
	FROM CTE 
	WHERE TestType = 'BLOODSAMPLE' 
	ORDER BY RPT_YR
			, RPT_MON
			, RPT_WE
) T
GROUP BY TestType
		, RPT_YR
		, RPT_MON
ORDER BY RPT_YR
		, RPT_MON

INSERT INTO #TBL_FINAL
	SELECT	TestType
			, YEAR(RPT_WE) AS RPT_YR
			, MONTH(RPT_WE) AS RPT_MON
			, LEFT(DATENAME(MONTH, RPT_WE), 3) AS RPT_MonName
			, RPT_WE
			, YEAR(DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))) AS TestYR
			, MONTH(DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))) AS TestMon
			, LEFT(DATENAME(MONTH, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))), 3) AS TestMonName
			, TestCount
			, Batch_ID
	FROM CTE

SELECT	TestType		
		, RPT_YR		
		, RPT_MON		
		, RPT_MonName	
		, RPT_WE		
		, TestYR		
		, TestMon		
		, TestMonName	
		, SUM(TestCount) AS TestCount
		, STUFF(
				(	SELECT ', ' + Batch_ID
					FROM #TBL_FINAL
					WHERE TestType = T.TestType 
						AND RPT_WE = T.RPT_WE
						AND TestYR = T.TestYR
						AND TestMon = T.TestMon
					ORDER BY Batch_ID
					FOR XML PATH('')),1,1,''
				) AS Batch_ID_LIST
SELECT *
FROM #TBL_FINAL T
where TestType = 'BLOODSAMPLE'
GROUP BY TestType		
		, RPT_YR		
		, RPT_MON		
		, RPT_MonName	
		, RPT_WE		
		, TestYR		
		, TestMon		
		, TestMonName	
ORDER BY TestType
		, RPT_WE DESC
		, TestYR
		, TestMon

*/