
SELECT	EntityID
		, Batch_ID
		, Table_Ref
		, PriorityName
		, UserRoleName
		, StateName
		, CurrentStateDateTime
FROM 
(
	SELECT	E.ID AS EntityID
			, E.Batch_ID
			, E.Table_Ref
			, P.[Name] AS PriorityName
			, UA.DisplayName AS UserRoleName
			, BS.Name AS StateName
			, S.CreatedDateTime AS CurrentStateDateTime
		FROM dbo.EXMFLW_Entities E
			LEFT OUTER JOIN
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
					--WHERE X.CurrentOwner = 1
				) O ON O.EntityID = E.ID

			LEFT OUTER JOIN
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
					--WHERE Y.CurrentState = 1
				) S ON S.EntityID = E.ID 

			INNER JOIN dbo.Batch B ON E.Batch_ID = B.Batch_ID
			LEFT JOIN dbo.EXMFLW_EntityPriorities P ON E.[PriorityID] = P.ID
			LEFT JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
			LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = O.OwnerUserAccountID
	WHERE E.Table_Ref <> 'BATCH'
		AND E.Batch_ID IN ('4326873', '4326874')
	) X

--order by CurrentStateDateTime

/*
SELECT	OwnerUserAccountID
		, DisplayName
		, CONVERT(DATE, ESH_StartDate) AS DTE
		, EntityID
		, Batch_ID
		, BaseStateID
		, BaseStateName
		, COALESCE(SUM([SPIROMETRY]), 0)	AS [SPIROMETRY]
		, COALESCE(SUM([CVISIT]), 0)		AS [CVISIT]
		, COALESCE(SUM([RESPFIT]), 0)		AS [RESPFIT]
		, COALESCE(SUM([EXM_CLEARANCE]), 0)	AS [EXM_CLEARANCE]
		, COALESCE(SUM([XRAY]), 0)			AS [XRAY]
		, COALESCE(SUM([URINESAMPLE]), 0)	AS [URINESAMPLE]
		, COALESCE(SUM([HEARING]), 0)		AS [HEARING]
		, COALESCE(SUM([ECG]), 0)			AS [ECG]
		, COALESCE(SUM([ILOX]), 0)			AS [ILOX]
		, COALESCE(SUM([QUESTIONNAIRE]), 0)	AS [QUESTIONNAIRE]
		, COALESCE(SUM([VISION]), 0)		AS [VISION]
		, COALESCE(SUM([BLOODSAMPLE]), 0)	AS [BLOODSAMPLE]
		, COALESCE(SUM([SPIROMETRY]), 0) + COALESCE(SUM([CVISIT]), 0) + COALESCE(SUM([RESPFIT]), 0)
		  + COALESCE(SUM([EXM_CLEARANCE]), 0) + COALESCE(SUM([XRAY]), 0) + COALESCE(SUM([URINESAMPLE]), 0)	
		  + COALESCE(SUM([HEARING]), 0) + COALESCE(SUM([ECG]), 0) + COALESCE(SUM([ILOX]), 0)			
		  + COALESCE(SUM([QUESTIONNAIRE]), 0) + COALESCE(SUM([VISION]), 0) + COALESCE(SUM([BLOODSAMPLE]), 0) AS TOT_TIME
FROM
(
	SELECT	X.EntityID
			, Batch_ID
			, TEST_Category
			, CurrentFlowStateID
			, BaseStateID
			, BaseStateName
			, ESH_StartDate
			, ESH_EndDate
			--, CONVERT(DEC(10,1), ROUND(((DATEDIFF(ms, ESH_StartDate,  CASE WHEN EOH.EndDate < ESH_EndDate THEN EOH.EndDate ELSE ESH_EndDate END)) * 1.0) / 1000, 1)) AS ESH_Time_Diff_SECS
			, dbo.uf_EXM_ProcessingTimeElapsed(ESH_StartDate, CASE WHEN EOH.EndDate < ESH_EndDate THEN EOH.EndDate ELSE ESH_EndDate END) AS ESH_Time_Diff_MINS
			--, CONVERT(DEC(10,2), ROUND((((DATEDIFF(ms, ESH_StartDate,  CASE WHEN EOH.EndDate < ESH_EndDate THEN EOH.EndDate ELSE ESH_EndDate END)) * 1.0) / 1000) / 3600, 2)) AS ESH_Time_Diff_Hrs
			, CONVERT(DEC(10,2), ROUND(dbo.uf_EXM_ProcessingTimeElapsed(ESH_StartDate, CASE WHEN EOH.EndDate < ESH_EndDate THEN EOH.EndDate ELSE ESH_EndDate END) / 60, 2)) AS ESH_Time_Diff_Hrs
			, EOH.OwnerUserAccountID
			, UA.DisplayName
			, EOH.StartDate
			, EOH.EndDate
			, DATEDIFF(s, StartDate, EndDate) AS Owner_Time_Diff
	FROM
	(
		SELECT	E.ID AS EntityID
				, E.Batch_ID
				, E.Table_Ref AS TEST_Category
				, ESH.CurrentFlowStateID
				, FS.ProcessingSegmentID
				, BS.ID AS BaseStateID
				, BS.Name AS BaseStateName
				, ESH.CreatedDateTime AS ESH_StartDate
				, LEAD(DATEADD(ms, -1, ESH.CreatedDateTime)) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) AS ESH_EndDate
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
			INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
												AND FS.ProcessingSegmentID = 1
												AND FS.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
		WHERE FS.ProcessingSegmentID = 1
			--AND E.CreatedDateTime BETWEEN DATEADD(d, -7, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))))
			--							AND DATEADD(d, 7, DATEADD(d, - DATEPART(dw, GETDATE()), CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))))
			AND E.EntityTypeID NOT IN (1)
			--AND BS.ID NOT IN (1, 2, 3)
			--and e.Batch_ID = '4318002'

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
	WHERE UA.Type = 1
		AND UA.Deleted = 0
	-- ESH_EndDate IS NOT NULL
) A
	PIVOT
	(
		SUM(ESH_Time_Diff_MINS) FOR TEST_Category IN ([SPIROMETRY], [CVISIT], [RESPFIT], [EXM_CLEARANCE], [XRAY], [URINESAMPLE]
													, [HEARING], [ECG], [ILOX], [QUESTIONNAIRE], [VISION], [BLOODSAMPLE])
	) P
--WHERE BaseStateID NOT IN (3, 5)
--	--AND OwnerUserAccountID = 47
GROUP BY OwnerUserAccountID
		, DisplayName
		, CONVERT(DATE, ESH_StartDate)
		, ESH_StartDate
		, EntityID
		, Batch_ID
		, BaseStateID
		, BaseStateName

--HAVING COALESCE(SUM([SPIROMETRY]), 0) + COALESCE(SUM([CVISIT]), 0) + COALESCE(SUM([RESPFIT]), 0)
--		+ COALESCE(SUM([EXM_CLEARANCE]), 0) + COALESCE(SUM([XRAY]), 0) + COALESCE(SUM([URINESAMPLE]), 0)	
--		+ COALESCE(SUM([HEARING]), 0) + COALESCE(SUM([ECG]), 0) + COALESCE(SUM([ILOX]), 0)			
--		+ COALESCE(SUM([QUESTIONNAIRE]), 0) + COALESCE(SUM([VISION]), 0) + COALESCE(SUM([BLOODSAMPLE]), 0) < 20

ORDER BY DisplayName
		, CONVERT(DATE, ESH_StartDate)
		, Batch_ID
		, EntityID
		, ESH_StartDate

*/
/*

		SELECT	E.ID AS EntityID
				, E.Batch_ID
				, E.Table_Ref AS TEST_Category
				, ESH.CurrentFlowStateID
				, FS.ProcessingSegmentID
				, FS.BaseWorkflowID
				, BS.ID AS BaseStateID
				, BS.Name AS BaseStateName
				, ESH.CreatedDateTime AS ESH_StartDate
				, LEAD(DATEADD(ms, -1, ESH.CreatedDateTime)) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) AS ESH_EndDate
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
			INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
												AND FS.ProcessingSegmentID = 1
												AND FS.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
		WHERE FS.ProcessingSegmentID = 1
			--AND E.CreatedDateTime BETWEEN DATEADD(d, -7, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))))
			--							AND DATEADD(d, 7, DATEADD(d, - DATEPART(dw, GETDATE()), CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))))
			AND E.EntityTypeID NOT IN (1)
			and e.id = 204
			--AND BS.ID NOT IN (1, 2, 3)
			--and e.Batch_ID = '4318002'

*/

--SELECT DISTINCT Table_Ref
--FROM dbo.EXMFLW_Entities E
--WHERE CreatedDateTime BETWEEN DATEADD(d, -7, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))))
--							AND DATEADD(d, 0, DATEADD(d, - DATEPART(dw, GETDATE()), CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))))
--	AND E.EntityTypeID NOT IN (1)
--SELECT	E.ID AS EntityID
--		, E.Batch_ID
--		, E.Table_Ref AS TEST_Category
--		, ESH.CurrentFlowStateID
--		, ESH.CreatedDateTime AS ESH_StartDate
--		, LEAD(DATEADD(ms, -1, ESH.CreatedDateTime)) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) AS ESH_EndDate
--FROM dbo.EXMFLW_Entities E
--	INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
--WHERE E.ID IN (70057)

--SELECT	EntityID
--		, OwnerUserAccountID
--		, UA.DisplayName
--		, OwnerDateTime AS StartDate
--		, LEAD(DATEADD(ms, -1, OwnerDateTime)) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime) AS EndDate
--		, datediff(hour, '2015-02-24 07:52:14.880', '2015-02-26 15:58:12.900') as diff
--FROM dbo.EXMFLW_EntityOwnershipHistory EOH
--	INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
--WHERE EntityID = 70057
--ORDER BY OwnerDateTime

--SELECT	UA.ID
--		, UA.DisplayName
--FROM dbo.EXMFLW_UserAccounts UA
--WHERE ProcessingSegmentID = 1
--	AND Type = 1
--	AND Deleted = 0

--SELECT * 
--FROM dbo.EXMFLW_FlowStates FS
--	INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
--WHERE FS.ProcessingSegmentID = 1
--	AND FS.BaseWorkflowID = 9
--ORDER BY FS.BaseStateID
--SELECT * FROM [dbo].[EXMFLW_BaseFlows]