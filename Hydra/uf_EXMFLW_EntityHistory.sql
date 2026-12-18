SELECT	E.ID AS EntityID
		, EventDateTime
		, EntityEvent
		, EventDetails
		, EventNotesComments
FROM dbo.EXMFLW_Entities E
	INNER JOIN
		(
			SELECT	A.EntityID
					, A.OwnerDateTime AS EventDateTime
					, 'Ownership changed' AS EntityEvent
					, UA.DisplayName AS EventDetails
					, A.Notes_Comments AS EventNotesComments
			FROM dbo.EXMFLW_EntityOwnershipHistory A
				LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = A.OwnerUserAccountID

			UNION ALL
			SELECT	A.EntityID
					, A.PriorityDateTime AS EventDateTime
					, 'Priority changed' AS EntityEvent
					, EP.[Name] AS EventDetails
					, A.Notes_Comments AS EventNotesComments
			FROM dbo.EXMFLW_EntityPriorityHistory A
				LEFT OUTER JOIN dbo.EXMFLW_EntityPriorities EP ON EP.ID = A.PriorityID

			UNION ALL
			SELECT	A.EntityID
					, A.BaseFlowDateTime AS EventDateTime
					, 'Base flow changed' AS EntityEvent
					, BF.[Name] AS EventDetails
					, A.Notes_Comments AS EventNotesComments
			FROM dbo.EXMFLW_EntityBaseFlowHistory A
				INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = A.BaseFlowID

			UNION ALL
			SELECT	A.EntityID
					, A.CreatedDateTime AS EventDateTime
					, 'Comment entered' AS EntityEvent
					, UA.DisplayName AS EventDetails
					, A.COmment_Text AS EventNotesComments
			FROM dbo.EXMFLW_EntityComments A
				LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = A.LoggerUserAccountID

			UNION ALL
			SELECT	A.EntityID
					, A.CreatedDateTime AS EventDateTime
					, 'State changed' AS EntityEvent
					, COALESCE(BS1.Name, 'Unknown') AS EventDetails
					, A.Notes_Comments AS EventNotesComments
				FROM dbo.EXMFLW_EntityStateHistory A
					LEFT JOIN dbo.EXMFLW_FlowStates FS1
							INNER JOIN dbo.EXMFLW_BaseStates BS1 ON BS1.ID = FS1.BaseStateID
						ON FS1.ID = A.CurrentFlowStateID
		) X ON X.EntityID = E.ID

