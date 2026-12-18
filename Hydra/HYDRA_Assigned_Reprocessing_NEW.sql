DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START   = '1/1/2022'
SET @PARM_STOP    = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

--SELECT	X.WO_No
--		, X.BATCH_ID
--		, X.EntityID
--		, X.Table_Ref
--		, X.CreatedDateTime
--		, X.Notes_Comments
--		, X.BaseStateID
--		, X.BaseStateName
--		, EOH.OwnerUserAccountID		AS Current_OwnerUserAccountID
--		, UA.DisplayName				AS Current_OwnerName
--		, EOH.StartDate					AS Current_OwnerStartDate
--		, EOH.EndDate					AS Current_OwnerEndDate
--		, EOH.PREV_OwnerUserAccountID	AS PREV_OwnerUserAccountID
--		, UA1.DisplayName				AS PREV_OwnerName
SELECT UA.DisplayName, COUNT(*) CT
FROM
(
SELECT	B.WO_No
		, B.BATCH_ID
		, ESH.EntityID
		, E.Table_Ref
		, ESH.CreatedDateTime
		, LAG(ESH.Notes_Comments) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.ID) AS Notes_Comments
		, BS.ID		AS BaseStateID
		, BS.Name	AS BaseStateName
FROM dbo.EXMFLW_EntityStateHistory ESH
	INNER JOIN dbo.EXMFLW_FlowStates FS 
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
											AND BS.ID IN (37, 70, 71, 72)
		ON FS.ID = ESH.CurrentFlowStateID
	INNER JOIN dbo.EXMFLW_Entities E
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
		ON E.ID = ESH.EntityID
			AND E.EntityTypeID <> 1
WHERE ESH.CreatedDateTime BETWEEN @PARM_START AND @PARM_STOP
--AND B.WO_No = '581640'
--AND E.ID = 942906
) X

	INNER JOIN
		(
			SELECT	A.EntityID
					, A.OwnerUserAccountID
					, A.StartDate
					, A.EndDate
					, A.CreatedDateTime
					, B.PREV_OwnerUserAccountID
					, B.PREV_OwnerDateTime
			FROM
			(
				SELECT	EntityID
						, OwnerUserAccountID
						, OwnerDateTime  AS StartDate
						, LEAD(DATEADD(ms, -3, OwnerDateTime)) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime) AS EndDate
						, CreatedDateTime
				FROM dbo.EXMFLW_EntityOwnershipHistory 
			) A

					INNER JOIN
						(
							SELECT	EntityID
									, OwnerUserAccountID
									, CreatedDateTime
									, LAG(OwnerUserAccountID) OVER (PARTITION BY EntityID ORDER BY ID) AS PREV_OwnerUserAccountID
									, LAG(OwnerDateTime) OVER (PARTITION BY EntityID ORDER BY ID) AS PREV_OwnerDateTime
							FROM dbo.EXMFLW_EntityOwnershipHistory 
						) B ON B.EntityID = A.EntityID
							AND B.OwnerUserAccountID = A.OwnerUserAccountID
							AND B.CreatedDateTime = A.CreatedDateTime
		) EOH ON EOH.EntityID = X.EntityID
			AND EOH.CreatedDateTime = X.CreatedDateTime
	INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
	INNER JOIN dbo.EXMFLW_UserAccounts UA1 ON UA1.ID = EOH.PREV_OwnerUserAccountID
GROUP BY UA.DisplayName
