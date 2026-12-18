--select * from [dbo].[EXMFLW_BaseStates] where id  in (16, 19, 20, 21)
SELECT	DisplayName
		, CONVERT(DEC(10,2), ROUND(AVG(Routed_Pending), 2))			AS Routed_Pending
		, CONVERT(DEC(10,2), ROUND(AVG(Pending_Assigned), 2))		AS Pending_Assigned
		, CONVERT(DEC(10,2), ROUND(AVG(Assigned_Start_Review), 2))	AS Assigned_Start_Review
		, CONVERT(DEC(10,2), ROUND(AVG(Start_Review_Completed), 2))	AS Start_Review_Completed
		, COUNT(Not_Completed)										AS Not_Completed
FROM
(
	SELECT	EID
			, Table_Ref
			, Batch_ID
			, OwnerUserAccountID
			, DisplayName
			, StartDate
			, EndDate
			, Routed
			, Pending
			, (DATEDIFF(MINUTE, Routed, Pending) * 1.0) / 60 AS Routed_Pending
			, Assigned
			, (DATEDIFF(MINUTE, Pending, Assigned) * 1.0) / 60 AS Pending_Assigned
			, Start_Review
			, (DATEDIFF(MINUTE, Assigned, COALESCE(Start_Review, GETDATE())) * 1.0) / 60 AS Assigned_Start_Review
			, Completed
			, (DATEDIFF(MINUTE, Start_Review, COALESCE(Completed, GETDATE())) * 1.0) AS Start_Review_Completed
			, CASE WHEN Completed IS NULL THEN '*' END AS Not_Completed
	FROM
	(
		SELECT	EID
				, Table_Ref
				, Batch_ID
				, MAX(Routed)		AS Routed
				, MAX(Pending)		AS Pending
				, MAX(Assigned)		AS Assigned
				, MAX(Start_Review)	AS Start_Review
				, MAX(Completed)	AS Completed
		FROM
		(
			SELECT	E.ID AS EID
					, E.Table_Ref
					, E.Batch_ID
					, ESH.CreatedDateTime
					, CASE WHEN BS.id = 16 THEN CONVERT(DATETIME, CONVERT(VARCHAR(16), ESH.CreatedDateTime, 120)) END AS Routed
					, CASE WHEN BS.id = 19 THEN CONVERT(DATETIME, CONVERT(VARCHAR(16), ESH.CreatedDateTime, 120)) END AS Pending
					, CASE WHEN BS.id = 20 THEN CONVERT(DATETIME, CONVERT(VARCHAR(16), ESH.CreatedDateTime, 120)) END AS Assigned
					, CASE WHEN BS.id = 79 THEN CONVERT(DATETIME, CONVERT(VARCHAR(16), ESH.CreatedDateTime, 120)) END AS Start_Review
					, CASE WHEN BS.id = 21 THEN CONVERT(DATETIME, CONVERT(VARCHAR(16), ESH.CreatedDateTime, 120)) END AS Completed
			FROM dbo.EXMFLW_Entities E
				INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
				INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
									AND B.Source_Type <> 'UNIT'
			WHERE E.Table_Ref = 'HEARING'
				AND BS.id  in (16, 19, 20, 21, 79)
				--AND E.Batch_ID = '4370497'
		) X
		GROUP BY EID
				, Table_Ref
				, Batch_ID
		HAVING MAX(Routed) >= '1/1/2016'
	) T
		LEFT OUTER JOIN 
			(
				SELECT	EH.EntityID
						, EH.OwnerUserAccountID
						, UA.DisplayName
						, EH.OwnerDateTime AS StartDate
						, LEAD(DATEADD(s, -1, EH.OwnerDateTime)) OVER (PARTITION BY EH.EntityID ORDER BY EH.OwnerDateTime) AS EndDate
				FROM dbo.EXMFLW_EntityOwnershipHistory EH
					INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EH.OwnerUserAccountID
					INNER JOIN 
						(
							SELECT	EntityID
									, MAX(OwnerDateTime) AS MAX_OwnerDateTime
							FROM dbo.EXMFLW_EntityOwnershipHistory
							GROUP BY EntityID
						) A ON A.EntityID = EH.EntityID
							AND A.MAX_OwnerDateTime = EH.OwnerDateTime
			) EOH ON EOH.EntityID = T.EID
				AND (Pending BETWEEN StartDate AND EndDate 
					OR (Pending <= StartDate AND EndDate IS NULL))
) F
GROUP BY DisplayName
--ORDER BY Routed

--select * from dbo.EXMFLW_BaseStates where id  in (16, 19, 20, 21, 79)


