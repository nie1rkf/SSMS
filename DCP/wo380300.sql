;WITH CTE
AS
(
	SELECT	FS.BaseWorkflowID
			, FS.ProcessingSegmentID
			, FS.ID AS FlowStateID
			, FST.TargetFlowStateID
	FROM dbo.EXMFLW_FlowStates FS
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST ON FST.FlowStateID = FS.ID
		INNER JOIN dbo.EXMFLW_ProcessingSegmentMetricPoints MP ON MP.BaseWorkflowID = FS.BaseWorkflowID
															AND MP.ProcessingSegmentID = FS.ProcessingSegmentID
															AND MP.StartFlowStateID = FS.ID
	UNION ALL
	SELECT	FS.BaseWorkflowID
			, FS.ProcessingSegmentID
			, FS.ID AS FlowStateID
			, FST.TargetFlowStateID
	FROM dbo.EXMFLW_FlowStates FS
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST ON FST.FlowStateID = FS.ID
		INNER JOIN CTE ON CTE.BaseWorkflowID = FS.BaseWorkflowID
						AND CTE.ProcessingSegmentID = FS.ProcessingSegmentID
						AND CTE.TargetFlowStateID = FST.FlowStateID
)

	--SELECT	DisplayName
	--		, Owner_StartDate
	--		, ESH_StartDate
	--		, ESH_EndDate
	--		, Owner_EndDate
	--		, Batch_ID
	--		, BaseStateName
	--		, COALESCE(SUM([BLOODSAMPLE]), 0)	AS [BLOODSAMPLE]
	--		, COALESCE(SUM([EXM_CLEARANCE]), 0)	AS [CLEARANCE]
	--		, COALESCE(SUM([CVISIT]), 0)		AS [CVISIT]
	--		, COALESCE(SUM([ECG]), 0)			AS [ECG]
	--		, COALESCE(SUM([HEARING]), 0)		AS [HEARING]
	--		, COALESCE(SUM([ILOX]), 0)			AS [ILOX]
	--		, COALESCE(SUM([QUESTIONNAIRE]), 0)	AS [QUESTIONNAIRE]
	--		, COALESCE(SUM([RESPFIT]), 0)		AS [RESPFIT]
	--		, COALESCE(SUM([SPIROMETRY]), 0)	AS [SPIROMETRY]
	--		, COALESCE(SUM([URINESAMPLE]), 0)	AS [URINESAMPLE]
	--		, COALESCE(SUM([VISION]), 0)		AS [VISION]
	--		, COALESCE(SUM([XRAY]), 0)			AS [XRAY]
	--		, COALESCE(SUM([SPIROMETRY]), 0) + COALESCE(SUM([CVISIT]), 0) + COALESCE(SUM([RESPFIT]), 0)
	--		  + COALESCE(SUM([EXM_CLEARANCE]), 0) + COALESCE(SUM([XRAY]), 0) + COALESCE(SUM([URINESAMPLE]), 0)	
	--		  + COALESCE(SUM([HEARING]), 0) + COALESCE(SUM([ECG]), 0) + COALESCE(SUM([ILOX]), 0)			
	--		  + COALESCE(SUM([QUESTIONNAIRE]), 0) + COALESCE(SUM([VISION]), 0) + COALESCE(SUM([BLOODSAMPLE]), 0) AS TOT_TIME
	--FROM
	--(
			SELECT	X.EntityID
				, Batch_ID
				, TEST_Category
				, UA.DisplayName
				--, UA.LastName
				--, UA.FirstName
				, EOH.StartDate AS Owner_StartDate
				, ESH_StartDate AS Base_StartDate
				, BaseStateName
				, ESH_EndDate	AS Base_EndDate
				, EOH.EndDate	AS Owner_EndDate
				, ROUND(dbo.uf_EXM_ProcessingTimeElapsed(ESH_StartDate, CASE WHEN EOH.EndDate < ESH_EndDate THEN EOH.EndDate ELSE ESH_EndDate END), 0) AS ESH_Time_Diff_MINS
				, ROUND(dbo.uf_EXM_ProcessingTimeElapsed(ESH_StartDate, CASE WHEN EOH.EndDate < ESH_EndDate THEN EOH.EndDate ELSE ESH_EndDate END) / 60, 2) AS ESH_Time_Diff_HRS
		FROM
		(
			SELECT	E.ID AS EntityID
					, E.Batch_ID
					, E.Table_Ref AS TEST_Category
					, BS.Name AS BaseStateName
					, ESH.CreatedDateTime AS ESH_StartDate
					, CASE WHEN ESH.CurrentFlowStateID = B.EndFlowStateID THEN ESH.CreatedDateTime
						ELSE LEAD(DATEADD(ms, -1, ESH.CreatedDateTime)) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) END AS ESH_EndDate
			FROM dbo.EXMFLW_Entities E
				INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
				INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
													AND FS.Deleted = 0
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
													AND BS.Deleted = 0
				INNER JOIN
					(
						SELECT DISTINCT BaseWorkflowID
								, ProcessingSegmentID
								, FlowStateID
						FROM CTE
					) C ON C.BaseWorkflowID = FS.BaseWorkflowID
						AND C.ProcessingSegmentID = FS.ProcessingSegmentID
						AND C.FlowStateID = FS.ID
				LEFT OUTER JOIN
					(
						SELECT	DISTINCT BaseWorkflowID
								, ProcessingSegmentID
								, StartFlowStateID
						FROM dbo.EXMFLW_ProcessingSegmentMetricPoints
					) A ON A.BaseWorkflowID = FS.BaseWorkflowID
						AND A.ProcessingSegmentID = FS.ProcessingSegmentID
						AND A.StartFlowStateID = FS.ID
				LEFT OUTER JOIN
					(
						SELECT	DISTINCT BaseWorkflowID
								, ProcessingSegmentID
								, EndFlowStateID
						FROM dbo.EXMFLW_ProcessingSegmentMetricPoints
					) B ON B.BaseWorkflowID = FS.BaseWorkflowID
						AND B.ProcessingSegmentID = FS.ProcessingSegmentID
						AND B.EndFlowStateID = FS.ID
			WHERE E.EntityTypeID NOT IN (1)
				AND FS.ProcessingSegmentID IS NOT NULL
					AND E.Batch_ID IN ('4417649', '4418012', '4418025', '4418245', '4418495', '4419120', '4419127', '4419332', '4419369', '4419376', '4419658', '4419661'
										, '4419866', '4419885', '4419983', '4419984', '4419985')
		) X
			LEFT OUTER JOIN
				(
					SELECT	EntityID
							, OwnerUserAccountID
							, OwnerDateTime AS StartDate
							, LEAD(DATEADD(ms, -1, OwnerDateTime)) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime) AS EndDate
					FROM dbo.EXMFLW_EntityOwnershipHistory
				) EOH ON EOH.EntityID = X.EntityID
					AND (X.ESH_StartDate BETWEEN EOH.StartDate AND EOH.EndDate
							OR X.ESH_EndDate BETWEEN EOH.StartDate AND EOH.EndDate
							OR (X.ESH_StartDate >= EOH.StartDate AND EOH.EndDate IS NULL)
							OR (X.ESH_EndDate >= EOH.StartDate AND EOH.EndDate IS NULL))
			LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
													AND UA.Type = 1
													AND UA.Deleted = 0
		WHERE OwnerUserAccountID = 52
	--) A
	--	PIVOT
	--	(
	--		SUM(ESH_Time_Diff_MINS) FOR TEST_Category IN ([SPIROMETRY], [CVISIT], [RESPFIT], [EXM_CLEARANCE], [XRAY], [URINESAMPLE]
	--													, [HEARING], [ECG], [ILOX], [QUESTIONNAIRE], [VISION], [BLOODSAMPLE])
	--	) P

	--GROUP BY DisplayName
	--		, LastName
	--		, FirstName
	--		, Owner_StartDate
	--		, ESH_StartDate
	--		, ESH_EndDate
	--		, Owner_EndDate
	--		, Batch_ID
	--		, BaseStateName
--SELECT	A.ID
--		, A.OwnerDateTime
--		, LEAD(DATEADD(s, -1, A.OwnerDateTime)) OVER (PARTITION BY A.EntityID ORDER BY A.OwnerDateTime) AS EndDate
--		, B.DisplayName

--FROM dbo.EXMFLW_EntityOwnershipHistory A
--	INNER JOIN dbo.EXMFLW_UserAccounts B ON B.ID = A.OwnerUserAccountID
--WHERE EntityID = 273555
--ORDER BY OwnerDateTime