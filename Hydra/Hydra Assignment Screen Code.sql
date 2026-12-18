USE [DataPipe_PROD]
GO

declare	@intPi_QueueID			Int
declare	@bitPi_ShowApproved		Bit

set @intPi_QueueID = 1
set @bitPi_ShowApproved = 0

	--DECLARE @intPi_QueueID	Int; DECLARE @bitPi_ShowApproved	Bit; SET @intPi_QueueID = 2; SET @bitPi_ShowApproved = 0

	SELECT	Q.ID AS QueueEntityID,
			COALESCE(B.WO_NO, 'B' + B.Batch_ID) as EventID,
			E.Batch_ID,
			B.[Start] AS BatchStartDate,
			B.[Stop] AS BatchEndDate,
			B.source_Type,
			B.Company_No AS ClientID,
			co.ORG_NAME as ClientName,
			E.[PriorityID],
			CAST(P.PrecedenceOrder AS VarChar(20)) + ' - ' + P.[Name] AS PriorityName,
			E.Table_Ref AS TestType,
			CASE WHEN E.Table_Ref = 'BATCH' THEN COALESCE(B.Blood_Sample_Tests_Expected, 0) + COALESCE(B.Clinic_Visit_Tests_Expected, 0) 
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
				ELSE 0 END AS TestCount,
			E.ID AS EntityID,
			E.BaseWorkflowID,
			Q.OwnerUserAccountID,
			U.DisplayName as 'UserRoleName',
			CASE WHEN Q.AssignmentApproved IS NULL THEN 'No' ELSE Q.AssignmentApproved END as Approved,
			bs.Name as StateName, 
			bs.ID as BaseStateID,
			e.CurrentFlowStateDateTime as StateDateTime,
			dbo.uf_EXM_ProcessingDaysElapsed(e.CurrentFlowStateDateTime, GetDate()) AS DaysElapsed,
			B.Source_Type AS BatchSourceType
		FROM EXMFLW_Entities E with (nolock)
			INNER JOIN Batch B with (nolock) ON E.Batch_ID = B.Batch_ID
			LEFT OUTER join EXM_ORGINFO co with (nolock) on b.Company_No = co.org_id
			JOIN EXMFLW_FlowStates fs with (nolock) 
					join EXMFLW_BaseStates bs with (nolock) on bs.id = fs.BaseStateID
				on fs.id = e.CurrentFlowStateID --  S.CurrentFlowStateID 
			JOIN EXMFLW_EntityQueues Q with (nolock) ON E.ID = Q.EntityID 
			LEFT OUTER JOIN EXMFLW_UserAccounts U with (nolock) on U.id = q.OwnerUserAccountID 
			LEFT OUTER JOIN EXMFLW_EntityPriorities P with (nolock) ON E.[PriorityID] = P.ID
		WHERE Q.QueueID = @intPi_QueueID
			AND ((@bitPi_ShowApproved = 1 OR @bitPi_ShowApproved IS NULL)
					OR (@bitPi_ShowApproved = 0 AND AssignmentApproved IS NULL))
order by E.ID


