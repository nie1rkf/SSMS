
	DECLARE @intPi_EntityID	Int
	SET @intPi_EntityID = 77

	SELECT	E.ID AS EntityID
			, E.EntityTypeID
			, ET.[Name] AS EntityTypeName
			, COALESCE(E.Table_Ref, 'Unknown') AS EntityTableRef
			, CASE WHEN E.Table_Ref = 'BATCH' THEN NULL ELSE E.Employee_ID END  AS EntityEmployeeID
			, CASE WHEN E.Table_Ref = 'BATCH' THEN NULL ELSE E.Record_Date END AS EntityTestDate
			, CASE WHEN E.Table_Ref = 'BATCH' THEN NULL ELSE E.Record_Time END AS EntityTestTime
			, E.Batch_ID AS EntityBatchID
			, COALESCE(B.WO_No, 'B' +  E.BATCH_ID) AS EntityEventID
			, E.[Description] AS EntityDescription
			, E.CreatedDateTime AS EntityCreatedDAteTime
			, E.CreatedName AS EntityCreatedName
			, E.Deleted AS EntityDeleted
			, E.DeletedDateTime AS EntityDeletedDateTime
			, E.DeletedName AS EntityDeletedName
			, E.BaseWorkflowID as EntityWorkflowID
			, E.[PriorityID]
			, P.[Name] AS PriorityName
			, BF.[Name] AS EntityWorkflowName
			, S.CurrentFlowStateID AS CurrentFlowStateID
			, O.CurrentOwnerType
			, O.CurrentOwnerID AS CurrentOwnerID_NEW
		FROM EXMFLW_Entities E
			INNER JOIN dbo.EXMFLW_EntityTypes ET ON ET.ID = E.EntityTypeID
			INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = E.BaseWorkflowID
			LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
			INNER JOIN EXMFLW_EntityPriorities P ON E.[PriorityID] = P.ID
			LEFT OUTER JOIN
				(
					SELECT	EntityID
							, CurrentFlowStateID
					FROM
					(
						SELECT	ROW_NUMBER() OVER (PARTITION BY EntityID ORDER BY CreatedDateTime DESC) AS CurrentState
								, EntityID
								, CurrentFlowStateID
			 			FROM dbo.EXMFLW_EntityStateHistory
						WHERE Deleted = 0
					) Y
					WHERE Y.CurrentState = 1
				) S ON S.EntityID = E.ID
			LEFT OUTER JOIN
				(
					SELECT	EntityID
							, [Type] AS CurrentOwnerType
							, OwnerUserAccountID AS CurrentOwnerID
					FROM
					(
						SELECT	ROW_NUMBER() OVER (PARTITION BY EOH.EntityID ORDER BY EOH.CreatedDateTime DESC) AS CurrentState
								, EOH.EntityID
								, U.[Type]
								, EOH.OwnerUserAccountID
			 			FROM dbo.EXMFLW_EntityOwnershipHistory EOH
			 				INNER JOIN EXMFLW_USerAccounts U ON EOH.OwnerUserAccountID = U.ID
						WHERE EOH.Deleted = 0
					) Y
					WHERE Y.CurrentState = 1
				) O ON O.EntityID = E.ID

	
	
		--WHERE E.ID = 1995 --@intPi_EntityID



			--SELECT	TOP 1 CurrentFlowStateID
			-- 	FROM EXMFLW_EntityStateHistory
			-- 	WHERE EntityID = 1995
			-- 		AND Deleted = 0
			-- 	ORDER BY CreatedDateTime DESC
