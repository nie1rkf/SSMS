--==========================================================================================================================================================================
-- XM_DataPipe
--==========================================================================================================================================================================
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
		SELECT	CASE WHEN E.Table_Ref = 'QUESTIONNAIRE' THEN COALESCE(T.TestSubType, 'QUESTIONNAIRE_NOT_PROCESSED') ELSE E.Table_Ref END AS TestType
				, CASE WHEN WOH.service_type = 'DATASVCS' THEN WOH.[Service End Date] ELSE COALESCE(B.Stop, WOH.[Service End Date]) END AS TestDate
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
						AND Y.BaseStateID <> 34
				) S ON S.EntityID = E.ID 
			INNER JOIN dbo.Batch B ON E.Batch_ID = B.Batch_ID
								AND B.Company_No NOT IN ('100000', '100001', '100882')
								AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)
			LEFT OUTER JOIN [EXM_NAVISION].dbo.[Examinetics$Work Order Header] WOH ON WOH.[No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS

			LEFT OUTER JOIN
				(
					SELECT	CASE WHEN TestType LIKE 'QUESTIONNAIRE%' THEN 'QUESTIONNAIRE' ELSE TestType END AS TestType
							, CASE WHEN TestType LIKE 'QUESTIONNAIRE%' THEN TestType END AS TestSubType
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
						SELECT	'QUESTIONNAIRE_AUDIO' AS TestType
								, BATCH_ID
								, MAX(APPLY_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.QUESTIONNAIRE
						WHERE QUESTIONNAIRE_ID LIKE ('AUDIO%') OR QUESTIONNAIRE_ID LIKE ('OCHEARING%')
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'QUESTIONNAIRE_RESPFIT' AS TestType
								, BATCH_ID
								, MAX(APPLY_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.QUESTIONNAIRE
						WHERE QUESTIONNAIRE_ID LIKE ('RESPCLR%')
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'QUESTIONNAIRE_OTHER' AS TestType
								, BATCH_ID
								, MAX(APPLY_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.QUESTIONNAIRE
						WHERE QUESTIONNAIRE_ID LIKE ('GENERAL%') OR QUESTIONNAIRE_ID LIKE ('%HEALTH%')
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
	WHERE YEAR(TestDate) IN (2015, 2016)
		AND YEAR(RPT_WE) IN (2016)
		AND RPT_WE > CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))) 
		--AND TestType = 'HEARING'

--SELECT * FROM #TBL_TEMP

; WITH CTE
AS
(
	SELECT	TestType				
			, CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, CONVERT(DATE, TestDate)) + 7, CONVERT(DATE, TestDate)))	AS RPT_WE
			, CONVERT(DATETIME, CONVERT(DATE, TestDate)) AS TestDate				
			, COALESCE(DATAPIPE_TEST_CT, TestCount) AS TestCount
			, Batch_ID
	FROM #TBL_TEMP 

	UNION ALL
	SELECT	CTE.TestType				
			, DATEADD(d, 7, CTE.RPT_WE) AS RPT_WE
			, CTE.TestDate
			, CTE.TestCount
			, CTE.Batch_ID
	FROM CTE
		INNER JOIN #TBL_TEMP T ON T.Batch_ID = CTE.Batch_ID
							AND T.TestType = CTE.TestType
	WHERE DATEADD(d, 7, CTE.RPT_WE) <= T.RPT_WE
)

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

	SELECT	T.TestType		
			, T.RPT_YR		
			, T.RPT_MON		
			, T.RPT_MonName	
			, T.RPT_WE		
			, T.TestYR		
			, T.TestMon		
			, T.TestMonName
			, SUM(T.TestCount) AS TestCount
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
	FROM #TBL_FINAL T
	GROUP BY T.TestType		
			, T.RPT_YR		
			, T.RPT_MON		
			, T.RPT_MonName	
			, T.RPT_WE		
			, T.TestYR		
			, T.TestMon		
			, T.TestMonName


--==========================================================================================================================================================================
-- XM_Charts
--==========================================================================================================================================================================
IF OBJECT_ID('tempdb..#TBL_TEST_TYPES') IS NOT NULL
    DROP TABLE #TBL_TEST_TYPES

CREATE TABLE #TBL_TEST_TYPES
(
	TestType			VARCHAR(128)
	, Chart_Grouping	INT
	, Series_Color		VARCHAR(20)
)

INSERT INTO #TBL_TEST_TYPES (TestType, Chart_Grouping, Series_Color)
	VALUES	('BLOODSAMPLE', 1, 'Red')
			, ('CVISIT', 2, 'Blue')
			, ('ECG', 1, 'Magenta')
			, ('EXM_CLEARANCE', 2, 'Red')
			, ('HEARING', 3, 'Red')
			, ('ILOX', 1, 'Blue')
			, ('QUESTIONNAIRE_AUDIO', 4, 'Magenta')
			, ('QUESTIONNAIRE_RESPFIT', 4, 'Blue')
			, ('QUESTIONNAIRE_OTHER', 4, 'Lime')
			, ('QUESTIONNAIRE_NOT_PROCESSED', 4, 'Red')
			, ('RESPFIT', 2, 'Lime')
			, ('SPIROMETRY', 2, 'Gold')
			, ('URINESAMPLE', 1, 'Gold')
			, ('VISION', 1, 'Lime')
			, ('XRAY', 1, 'Aqua')

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	TestType				VARCHAR(128)
	, RPT_MONTH				DATETIME
	, RPT_YR				INT
	, RPT_MON				INT
	, TEST_MONTH			DATETIME
	, TEST_YR				INT
	, TEST_MON				INT
	, TestCount				INT
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	TestType		VARCHAR(128)
	, RPT_MONTH		DATETIME
	, RPT_YR		INT
	, RPT_MON		INT
	, RPT_MonName	VARCHAR(3)
	, TestCount		INT
)

INSERT INTO #TBL_TEMP
	SELECT	TestType
			, CONVERT(DATETIME, CONVERT(VARCHAR(2), MONTH(RPT_WE)) +'/01/' + CONVERT(VARCHAR(4), YEAR(RPT_WE))) AS RPT_MONTH
			, YEAR(RPT_WE) AS RPT_YR
			, MONTH(RPT_WE) AS RPT_MON
			, CONVERT(DATETIME, CONVERT(VARCHAR(2), MONTH(CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))))) 
				+'/01/' 
				+ CONVERT(VARCHAR(4), YEAR(CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate)))))) AS TEST_MONTH
			, YEAR(CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate)))) AS TEST_YR
			, MONTH(CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate)))) AS TEST_MON
			, SUM(COALESCE(DATAPIPE_TEST_CT, TestCount)) AS TestCount
	FROM
	(
		SELECT	CASE WHEN E.Table_Ref = 'QUESTIONNAIRE' THEN COALESCE(T.TestSubType, 'QUESTIONNAIRE_NOT_PROCESSED') ELSE E.Table_Ref END AS TestType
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
						AND Y.BaseStateID <> 34
				) S ON S.EntityID = E.ID 
			INNER JOIN dbo.Batch B ON E.Batch_ID = B.Batch_ID
								AND B.Company_No NOT IN ('100000', '100001', '100882')
								AND ((B.Historical = 0 AND @PARM_Historical = 0) OR @PARM_Historical = 1)
			LEFT OUTER JOIN [EXM_NAVISION].dbo.[Examinetics$Work Order Header] WOH ON WOH.[No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS

			LEFT OUTER JOIN
				(
					SELECT	CASE WHEN TestType LIKE 'QUESTIONNAIRE%' THEN 'QUESTIONNAIRE' ELSE TestType END AS TestType
							, CASE WHEN TestType LIKE 'QUESTIONNAIRE%' THEN TestType END AS TestSubType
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
						SELECT	'QUESTIONNAIRE_AUDIO' AS TestType
								, BATCH_ID
								, MAX(APPLY_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.QUESTIONNAIRE
						WHERE QUESTIONNAIRE_ID LIKE ('AUDIO%') OR QUESTIONNAIRE_ID LIKE ('OCHEARING%')
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'QUESTIONNAIRE_RESPFIT' AS TestType
								, BATCH_ID
								, MAX(APPLY_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.QUESTIONNAIRE
						WHERE QUESTIONNAIRE_ID LIKE ('RESPCLR%')
						GROUP BY BATCH_ID

						UNION ALL
						SELECT	'QUESTIONNAIRE_OTHER' AS TestType
								, BATCH_ID
								, MAX(APPLY_DATE) AS MAX_TEST_DATE
								, COUNT(EMPLOYEE_ID) AS DATAPIPE_TEST_CT
						FROM dbo.QUESTIONNAIRE
						WHERE QUESTIONNAIRE_ID LIKE ('GENERAL%') OR QUESTIONNAIRE_ID LIKE ('%HEALTH%')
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
	WHERE YEAR(CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate)))) IN (2015, 2016)
		AND YEAR(RPT_WE) IN (2016)
		AND RPT_WE > CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))) 
--		and TestType = 'HEARING'
	GROUP BY TestType
			, YEAR(RPT_WE)
			, MONTH(RPT_WE)
			, YEAR(CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))))
			, MONTH(CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, TestDate) + 7, CONVERT(DATE, TestDate))))

--SELECT * FROM #TBL_TEMP

;WITH CTE
AS
(
	SELECT	TestType
			, TEST_MONTH AS RPT_MONTH
			, TEST_MONTH
			, TestCount
	FROM #TBL_TEMP

	UNION ALL
	SELECT	CTE.TestType
			, DATEADD(MONTH, 1, CTE.RPT_MONTH) AS RPT_MONTH
			, CTE.TEST_MONTH
			, CTE.TestCount
	FROM CTE
		INNER JOIN #TBL_TEMP T ON T.TestType = CTE.TestType
							AND  T.TEST_MONTH = CTE.TEST_MONTH
							AND T.TestCount = CTE.TestCount
	where CTE.RPT_MONTH < T.RPT_MONTH
)

INSERT INTO #TBL_FINAL
	SELECT	TestType
			, RPT_MONTH
			, YEAR(RPT_MONTH) AS RPT_YR
			, MONTH(RPT_MONTH) AS RPT_MON
			, LEFT(DATENAME(MONTH, RPT_MONTH), 3) AS RPT_MonName
			, SUM(TestCount) AS TestCount
	FROM CTE 
	GROUP BY TestType
			, RPT_MONTH

--SELECT * FROM #TBL_FINAL

SELECT	T.TestType		
		, T.RPT_YR		
		, T.RPT_MON		
		, T.RPT_MonName	
		, SUM(T.TestCount) AS TestCount
		, ROUND(A.MAX_TestCount / 4, 0) AS Interval
		, A.MAX_TestCount
		, TT.Chart_Grouping
		, TT.Series_Color
FROM #TBL_FINAL T
	INNER JOIN #TBL_TEST_TYPES TT ON TT.TestType = T.TestType
	INNER JOIN
		(
			SELECT	Chart_Grouping
					, MAX(TestCounT) AS MAX_TestCount
			FROM
			(
				SELECT	TT1.Chart_Grouping
						, T1.TestType
						, T1.RPT_MONTH
						, SUM(T1.TestCount) AS TestCount
				FROM #TBL_FINAL T1
					INNER JOIN #TBL_TEST_TYPES TT1 ON TT1.TestType = T1.TestType
				GROUP BY TT1.Chart_Grouping	
						, T1.TestType
						, T1.RPT_MONTH
			) X
			GROUP BY Chart_Grouping		
		) A ON A.Chart_Grouping = TT.Chart_Grouping
GROUP BY T.TestType		
		, T.RPT_YR		
		, T.RPT_MON		
		, T.RPT_MonName	
		, TT.Chart_Grouping
		, TT.Series_Color
		, A.MAX_TestCount