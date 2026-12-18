DECLARE @vchPi_UserID INT
DECLARE @intPi_ProcessingSegmentID INT
DECLARE @intPi_SuppressTerminalEntities INT

SET @intPi_SuppressTerminalEntities = 0

SELECT	EventID
		, Batch_ID
		, BatchStartDate
		, BatchEndDate
		, ClientID
		, ClientName
		, [PriorityID]
		, PriorityName
		, TestType
		, TestCount
		, EntityID
		, BaseWorkflowID
		, OwnerUserAccountID
		, UserRoleName
		, OwnerType
		, StateName
		, CurrentStateDateTime
		, EntityCreatedDateTime
		, COALESCE(ElapsedNumber, 0) AS ElapsedNumber
		, CONVERT(VARCHAR, dbo.uf_EXM_ProcessingDaysElapsed(EntityCreatedDateTime, GetDate())) + ' ' + TargetGoalUnits  AS ElapsedText
		, CurrentFlowStateID
		, EntityTypeID
		, COALESCE(GoalNumber, 0) AS GoalNumber
		, GoalText
		, (GoalNumber - ElapsedNumber) AS RemainingNumber
FROM 
(
	SELECT	B.Company_No AS ClientID
			, O2.ORG_NAME AS ClientName
			, E.[PriorityID]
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
			, E.ID AS EntityID
			, COALESCE(B.WO_No, 'B' + E.Batch_ID) AS EventID
			, E.Batch_ID
			, B.[Start] AS BatchStartDate
			, B.[Stop] AS BatchEndDate
			, E.BaseWorkflowID
			, O.OwnerUserAccountID
			, UA.DisplayName AS UserRoleName
			, UA.[Type] AS OwnerType
			, BS.Name AS StateName
			, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), B.Stop) AS EntityCreatedDateTime
			, dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), B.Stop), GetDate()) AS ElapsedNumber
			, COALESCE(ETG.TargetGoalUnits, 'Days') AS TargetGoalUnits
			, S.CurrentFlowStateID
			, E.EntityTypeID
			, COALESCE(ETG.TargetGoal, 20) as GoalNumber
			, CONVERT(VARCHAR(10), COALESCE(ETG.TargetGoal, 20)) + ' ' + COALESCE(ETG.TargetGoalUnits, 'Days') AS GoalText
			, S.CreatedDateTime AS CurrentStateDateTime
		FROM dbo.EXMFLW_Entities E
			INNER JOIN
				(
					SELECT	EntityID
							, OwnerUserAccountID
					FROM
					(
						SELECT	ROW_NUMBER() OVER (PARTITION BY EntityID ORDER BY OwnerDateTime DESC) AS CurrentOwner
								, EntityID
								, OwnerUserAccountID
						FROM dbo.EXMFLW_EntityOwnershipHistory
					) X
					WHERE X.CurrentOwner = 1
				) O ON O.EntityID = E.ID

			INNER JOIN
				(
					SELECT	EntityID
							, CurrentFlowStateID
							, CreatedDateTime
					FROM
					(
						SELECT	EntityID
								, CurrentFlowStateID
								, CreatedDateTime
								, ROW_NUMBER() OVER (PARTITION BY EntityID ORDER BY CreatedDateTime DESC) AS CurrentState
						FROM dbo.EXMFLW_EntityStateHistory
					) Y
					WHERE Y.CurrentState = 1
				) S ON S.EntityID = E.ID 

			INNER JOIN dbo.Batch B ON E.Batch_ID = B.Batch_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = B.Company_No
			LEFT JOIN dbo.EXMFLW_EntityPriorities P ON E.[PriorityID] = P.ID
			LEFT JOIN dbo.EXMFLW_EntityTimelinessGoals ETG ON ETG.Org2_ID = B.Company_No
														AND  ETG.EntityTypeID = E.EntityTypeID
														AND ETG.Deleted = 0
			LEFT JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
			LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = O.OwnerUserAccountID
			LEFT JOIN [EXAM_PROD].dbo.[Examinetics$Work Order Header] WOH ON WOH.[No_] = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
	) X


