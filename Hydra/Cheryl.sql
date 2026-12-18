DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '1/1/2017'
SET @PARM_STOP	= '2/21/2017'

SELECT	WOH.No_						AS WO_No
		, B.BATCH_ID				AS BATCH_ID
		, WOH.[Service Start Date]	AS Service_Start_Date
		, WOH.[Service End Date]	AS Service_End_Date
		, WOH.Service_Type			AS Service_Type
		, R.*
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
	INNER JOIN
		(
			SELECT	E.Batch_ID
					, P.[Name] AS PriorityName
					, O.OwnerUserAccountID
					, UA.SAMAccountName AS UserRoleName
					, BS.ID AS BaseFlowID
					, BS.Name AS BaseStateName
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
						WHERE X.CurrentOwner = 1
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
						WHERE Y.CurrentState = 1
					) S ON S.EntityID = E.ID 
				LEFT JOIN dbo.EXMFLW_EntityPriorities P ON E.[PriorityID] = P.ID
				LEFT JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
				LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = O.OwnerUserAccountID
			) R ON R.Batch_ID = B.BATCH_ID
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	-- Filtered down to Pending Initial Assignment (DCP) in this example
	AND R.BaseFlowID = 2
ORDER BY UserRoleName