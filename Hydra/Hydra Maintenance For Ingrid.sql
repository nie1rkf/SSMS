		DECLARE @PARM_WO VARCHAR(20)
		SET @PARM_WO = '744355'

		SELECT	TOP 100 B.WO_No
				, woh.service_type
				, WOH.[Service End Date]
				, B.Name_Owner
				, BS.Name
				, BS.State_Comparison_Weight
				, UA.DisplayName 
				, b.Date_Received_DCP
				, B.Company_No
				, E.*
				, b.*
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
			LEFT OUTER JOIN EXM_NAVISION.dbo.[examinetics$work order header] woh on woh.no_ = b.WO_No collate Latin1_General_100_CI_AS
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
			INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
		WHERE 1=1
			and B.WO_No = @PARM_WO
			--and e.Batch_ID IN ('5129037')
			--AND E.Table_Ref in ('batch')
			--and  UA.DisplayName  = 'Clearance Review Production Scheduling'
		ORDER BY E.Batch_ID, E.Table_Ref, E.CreatedDateTime
		--order by E.CreatedDateTime desc

/*
DECLARE @VAR_Entity INT
SET @VAR_Entity = 1694625

delete FROM dbo.EXMFLW_EntityQueues				WHERE EntityID =  @VAR_Entity
delete FROM dbo.EXMFLW_EntityStateHistory		WHERE EntityID =  @VAR_Entity
delete FROM dbo.EXMFLW_EntityOwnershipHistory	WHERE EntityID =  @VAR_Entity
delete FROM dbo.EXMFLW_EntityPriorityHistory	WHERE EntityID =  @VAR_Entity
delete FROM dbo.EXMFLW_Entities					WHERE id = @VAR_Entity

*/
--================================================================================================
DECLARE @PARM_ENTITYID	INT
set @PARM_ENTITYID = 1697392
--1695174
--1697392

select bs.id, bs.Name, fs.BaseWorkflowID, fs.BaseStateID, eoh.*
from dbo.EXMFLW_EntityStateHistory eoh
	inner join dbo.EXMFLW_FlowStates fs
			inner join dbo.EXMFLW_BaseStates bs on bs.id = fs.BaseStateID
		on fs.id = eoh.CurrentFlowStateID
where EntityID in (@PARM_ENTITYID)
order by EntityID, CreatedDateTime

select top 1000 ua.id, ua.DisplayName, eoh.*, E.*
from dbo.EXMFLW_EntityOwnershipHistory eoh
	inner join dbo.EXMFLW_UserAccounts ua on ua.id = eoh.OwnerUserAccountID
	LEFT OUTER JOIN dbo.EXMFLW_Entities E ON E.ID = EOH.EntityID
where EntityID in (@PARM_ENTITYID)
order by EntityID, EOH.CreatedDateTime

select * from dbo.EXMFLW_EntityQueues where EntityID in (@PARM_ENTITYID) --and QueueID = 2

--================================================================================================

/*

DELETE
--select *
from dbo.EXMFLW_EntityStateHistory
WHERE id in (29561899
, 29561902
, 29561905
)

DELETE
--SELECT *
from dbo.EXMFLW_EntityOwnershipHistory
WHERE id in (6576233
, 6576231
, 6576229

)

DELETE from dbo.EXMFLW_EntityQueues where id in (2421516, 2421514, 2421512) --and QueueID = 2

*/
--SELECT * FROM dbo.EXMFLW_UserAccounts WHERE DisplayName LIKE '%SAM%'
--UPDATE dbo.EXMFLW_EntityOwnershipHistory
--SET OwnerUserAccountID = 266
--WHERE ID IN (6518813)

--insert into dbo.EXMFLW_EntityOwnershipHistory (EntityID, OwnerUserAccountID, OwnerDateTime, AssignerUserAccountID, Notes_Comments, CreatedDateTime, CreatedName, Deleted)
--values (1427494, 273, getdate(), -1, null, getdate(), SYSTEM_USER, 0)
--	 , (1427495, 273, getdate(), -1, null, getdate(), SYSTEM_USER, 0)
--	 , (1427496, 273, getdate(), -1, null, getdate(), SYSTEM_USER, 0)

--	select * from dbo.EXMFLW_UserAccounts order by id desc
/*
--SELECT *
--FROM dbo.BATCH
--WHERE DESCRIPTION = 'FDT2-UnitAudioUpload'

	SELECT	B.WO_No
			, B.Name_Owner
			, BS.Name
			--, BS.State_Comparison_Weight
			, UA.DisplayName 
			--, b.Date_Received_DCP
			, B.DESCRIPTION
			, B.Date_Created
			, B.Start
			, B.Stop
			--, E.*
			, b.*
	--SELECT DISTINCT B.WO_No
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
		INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
		INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
	WHERE B.WO_No IN (SELECT WO_No
						FROM dbo.BATCH
						WHERE DESCRIPTION = 'FDT2-UnitAudioUpload')
		AND B.WO_No NOT IN ('324647', '609838')
		AND B.Start < '7/28/2024'
		--AND B.WO_No = '683776'
		--and e.Batch_ID IN ('4936128')
		--AND E.Table_Ref = 'HEARING'
		--and BS.name = 'Credit Hold'
		--and b.Name_Owner = 'AMANDA.SINCLAIR'
	ORDER BY B.WO_No,  B.Date_Created
	*/





	select * from dbo.batch where BATCH_id = '5117936'