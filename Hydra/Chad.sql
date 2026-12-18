DECLARE @PARM_BATCHID	VARCHAR(20)
SET @PARM_BATCHID	= '4366002'

SELECT	EventID
		, Batch_ID
		, ClientID
		, ClientName
		, PriorityName
		, TestType
		, TestCount
		, DATAPIPE_TEST_CT
		, TestDate
		, MAX_TEST_DATE
		, BatchEndDate
		, CurrentStateDateTime
		, WE
		, EntityID
		, CurrentFlowStateID
		, BaseStateID
		, BaseStateName
		, EntityCreatedDateTime
		, X.Service_Type
		, COALESCE(ElapsedNumber, 0) AS ElapsedNumber
		, CONVERT(VARCHAR, dbo.uf_EXM_ProcessingDaysElapsed(EntityCreatedDateTime, GetDate())) + ' ' + TargetGoalUnits  AS ElapsedText
		, EntityTypeID
		, COALESCE(GoalNumber, 0) AS GoalNumber
		, GoalText
		, (GoalNumber - ElapsedNumber) AS RemainingNumber
		, S.WO_Status
FROM 
(
	SELECT	B.Company_No AS ClientID
			, O2.ORG_NAME AS ClientName
			, CONVERT(VARCHAR(20), P.PrecedenceOrder) + ' - ' + P.[Name] AS PriorityName
			, E.Table_Ref AS TestType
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
			, E.ID AS EntityID
			, COALESCE(B.WO_No, 'B' + E.Batch_ID) AS EventID
			, E.Batch_ID
			, B.[Start] AS BatchStartDate
			, B.[Stop] AS BatchEndDate
			, CASE WHEN WOH.service_type = 'DATASVCS' THEN WOH.[Service End Date] ELSE COALESCE(T.MAX_TEST_DATE, B.[Stop]) END AS TestDate
			, T.MAX_TEST_DATE
			, S.CreatedDateTime AS CurrentStateDateTime
			, CASE WHEN S.BaseStateID = 33 
					THEN DATEADD(WEEK, DATEDIFF(WEEK, 0, S.CreatedDateTime), -2) 
					ELSE CONVERT(DATETIME, DATEADD(d, - DATEPART(dw, S.CreatedDateTime) + 7, CONVERT(DATE, S.CreatedDateTime))) END AS WE
			, S.CurrentFlowStateID
			, S.BaseStateID
			, S.BaseStateName
			, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), B.Stop) AS EntityCreatedDateTime
			, WOH.service_type AS Service_Type
			, dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), B.Stop), GetDate()) AS ElapsedNumber
			, COALESCE(ETG.TargetGoalUnits, 'Days') AS TargetGoalUnits
			, E.EntityTypeID
			, COALESCE(ETG.TargetGoal, 20) as GoalNumber
			, CONVERT(VARCHAR(10), COALESCE(ETG.TargetGoal, 20)) + ' ' + COALESCE(ETG.TargetGoalUnits, 'Days') AS GoalText
		FROM dbo.EXMFLW_Entities E
			INNER JOIN
				(
					SELECT	EntityID
							, CurrentFlowStateID
							, CreatedDateTime
							, BaseStateID
							, BaseStateName
					FROM
					(
						SELECT	S.EntityID
								, S.CurrentFlowStateID
								, S.PreviousFlowStateID
								, S.CreatedDateTime
								, BS.ID AS BaseStateID
								, BS.Name AS BaseStateName
								, ROW_NUMBER() OVER (PARTITION BY S.EntityID ORDER BY S.CreatedDateTime DESC) AS CurrentState
						FROM dbo.EXMFLW_EntityStateHistory S
							INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					) Y
					WHERE Y.CurrentState = 1
						--AND Y.BaseStateID <> 33
				) S ON S.EntityID = E.ID 
			--INNER JOIN dbo.EXMFLW_FlowStates FS 
			--INNER JOIN dbo.EXMFLW_BaseStates CurrentBS ON CurrentBS.ID = FS.BaseStateID
			--		ON FS.ID = S.CurrentFlowStateID

			--INNER JOIN dbo.EXMFLW_FlowStates PS 
			--INNER JOIN dbo.EXMFLW_BaseStates PreviousBS ON PreviousBS.ID = PS.BaseStateID
			--		ON PS.ID = S.PreviousFlowStateID

			INNER JOIN dbo.Batch B ON E.Batch_ID = B.Batch_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = B.Company_No
			LEFT OUTER JOIN dbo.EXMFLW_EntityPriorities P ON E.[PriorityID] = P.ID
			LEFT OUTER JOIN dbo.EXMFLW_EntityTimelinessGoals ETG ON ETG.Org2_ID = B.Company_No
															AND  ETG.EntityTypeID = E.EntityTypeID
															AND ETG.Deleted = 0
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
	INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = X.EventID COLLATE SQL_Latin1_General_CP1_CI_AS
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_

WHERE ClientID NOT IN ('100000', '100001', '100882')
	AND YEAR(TestDate) = 2015
	AND MONTH(TestDate) between 1 and 9
	and BaseStateID <> 33
	--AND TestType = 'HEARING'
--	AND S.WO_Status = 'CLOSED'
order by testdate


