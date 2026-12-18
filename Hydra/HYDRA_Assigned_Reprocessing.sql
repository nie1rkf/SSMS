DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START   = DATEADD(DAY, -1, CONVERT(DATE, GETDATE()))
SET @PARM_STOP    = DATEADD(MILLISECOND, -2, DATEADD(DAY, 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
SET @PARM_START   = DATEADD(d, -1, CONVERT(DATE, dateadd(month, -2,GETDATE())))
SET @PARM_STOP    = dateadd(MS, -2, dateadd(d, 1, convert(datetime,CONVERT(DATE, dateadd(month, -2,GETDATE())))))
SET @PARM_START   = '1/1/2022'
SET @PARM_STOP    = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
--select @PARM_START, @PARM_STOP
---------------------------------------------------------------------------------------------------------------------
--  Entities currently in "Assigned for Reprocessing" status
---------------------------------------------------------------------------------------------------------------------
SELECT	E.ID AS EntityID
		, B.WO_No
		, E.Batch_ID
		, O2.ORG_NAME
		, P.PriorityID
		, P.PriorityName
		, CASE WHEN P.PREV_PriorityID IS NULL THEN 0 ELSE P.PREV_PriorityID END AS PREV_PriorityID
		, CASE WHEN P.PREV_PriorityName IS NULL THEN 'N/A' ELSE P.PREV_PriorityName END AS PREV_PriorityName
		, E.Table_Ref AS TEST_CATEGORY
		, EOH.OwnerUserAccountID		AS Current_OwnerUserAccountID
		, UA.DisplayName				AS Current_OwnerName
		, EOH.StartDate					AS Current_OwnerStartDate
		, EOH.EndDate					AS Current_OwnerEndDate
		, EOH.PREV_OwnerUserAccountID	AS PREV_OwnerUserAccountID
		, UA1.DisplayName				AS PREV_OwnerName
		, ESH.CreatedDateTime AS ESH_CreatedDateTime
		, DATEDIFF(hh, EOH.StartDate, CASE WHEN EOH.EndDate IS NULL THEN GETDATE() ELSE EOH.EndDate END) AS ElapsedHours
		, BS.NAME AS StateName
FROM dbo.EXMFLW_Entities E
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = B.Company_No
	INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
	INNER JOIN
		(
			SELECT	EntityID
					, MAX(CreatedDateTime) AS MAX_CreatedDateTime
			FROM dbo.EXMFLW_EntityStateHistory
			GROUP BY EntityID
		) M ON M.EntityID = ESH.EntityID
			AND M.MAX_CreatedDateTime = ESH.CreatedDateTime
	INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
	INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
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
		) EOH ON EOH.EntityID = ESH.EntityID
			AND EOH.CreatedDateTime = ESH.CreatedDateTime
	INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
	INNER JOIN dbo.EXMFLW_UserAccounts UA1 ON UA1.ID = EOH.PREV_OwnerUserAccountID
	-- Query the Current and Previous Priorities for each Entity
	INNER JOIN
		(
			SELECT	EPH.EntityID
					, EPH.PriorityDateTime
					, EPH.PriorityID
					, EP.Name AS PriorityName
					, EPH.PREV_PriorityDateTime
					, EPH.PREV_PriorityID
					, EP1.Name AS PREV_PriorityName
			FROM
			(
				SELECT	E.EntityID
						, E.PriorityDateTime
						, E.PriorityID
						, LEAD(E.PriorityDateTime) OVER (PARTITION BY E.EntityID ORDER BY E.PriorityDateTime DESC) AS PREV_PriorityDateTime
						, LEAD(E.PriorityID) OVER (PARTITION BY E.EntityID ORDER BY E.PriorityDateTime DESC) AS PREV_PriorityID
				FROM dbo.EXMFLW_EntityPriorityHistory E
			) EPH
				INNER JOIN
					(
						SELECT	EntityID
								, MAX(PriorityDateTime) AS MAX_PriorityDateTime
						FROM dbo.EXMFLW_EntityPriorityHistory
						GROUP BY EntityID
					) M ON M.EntityID = EPH.EntityID
						AND M.MAX_PriorityDateTime = EPH.PriorityDateTime
				INNER JOIN dbo.EXMFLW_EntityPriorities EP ON EP.ID = EPH.PriorityID
				LEFT OUTER JOIN dbo.EXMFLW_EntityPriorities EP1 ON EP1.ID = EPH.PREV_PriorityID
		) P ON P.EntityID = E.ID
WHERE BS.ID = 37
ORDER BY E.Batch_ID