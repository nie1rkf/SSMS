
use DataPipe_PROD

--begin transaction 

IF exists (SELECT  * FROM tempdb.dbo.sysobjects o
    WHERE o.xtype in ('U')  
		AND o.id = object_id(N'tempdb..#TEMP_INS'))
DROP TABLE #TEMP_INS;

SELECT	distinct b.WO_No
		,  E.ID	AS EntityID
		, NEW.FSID					AS CurrentFlowStateID
		, ESH.CurrentFlowStateID	AS PreviousFlowStateID
		, GETDATE()					AS CreatedDateTime
		, 'SystemMaintenance'		AS CreatedName
		, 'Closed as part of uncompleted legacy entity cleanup: COMPLETED'  AS Comment
		, E.CurrentBaseStateID
		, s.WO_Status
		, Q.AssignmentApproved
		, Q.OwnerUserAccountID
		, bs.Name
INTO #TEMP_INS 	  
FROM dbo.EXMFLW_Entities E 
	INNER JOIN dbo.EXMFLW_BaseFlows CBF on CBF.ID = E.BaseWorkflowID
	INNER JOIN dbo.EXMFLW_EntityQueues Q ON Q.EntityID = E.ID
	INNER JOIN 
		(
			SELECT	EntityID
					, MAX(ID) LAID 
			FROM dbo.EXMFLW_EntityStateHistory
			WHERE Deleted = 0
			GROUP BY EntityID
		) LA ON LA.EntityID = E.ID
	INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.ID = LA.LAID
	INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
	INNER JOIN dbo.EXMFLW_BaseStates bs ON bs.id = fs.BaseStateID
	inner JOIN dbo.BATCH B 
			left outer join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = B.WO_No collate Latin1_General_100_CI_AS
		ON B.BATCH_ID = E.Batch_ID
	INNER JOIN
		(
			SELECT	BF.ID AS BFID
					, FS.ID AS FSID
					, BF.Name AS BFName
					, BS.ID AS BSID
					, BS.Name BSName
			FROM dbo.EXMFLW_BaseFlows BF
				INNER JOIN dbo.EXMFLW_FlowStates FS ON fs.BaseWorkflowID = BF.ID
				INNER JOIN  dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID 
			WHERE BS.ID IN (33)
		) NEW ON NEW.BFID = E.BaseWorkflowID 
where NEW.FSID <> ESH.CurrentFlowStateID
and bs.id not in (33, 34, 66)
AND E.Batch_ID = '4685125'
--and b.WO_No in ('
--select * From #Temp_ins

--	select * from EXMFLW_Entities where id = 763263
--select * from EXMFLW_EntityStateHistory where EntityID in (801485, 801600) order by id
insert into EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, createdDateTime, CreatedName, Notes_Comments ) 
select distinct EntityID, CurrentFlowStateID, PreviousFlowStateID, createdDateTime, CreatedName , Comment
 from #TEMP_INS

-- commit 
-- rollback 

SELECT *
FROM dbo.EXMFLW_FlowStates FS
	INNER JOIN dbo.EXMFLW_BaseStates bs ON bs.id = fs.BaseStateID
WHERE FS.ID = 1351


SELECT	distinct E.ID	AS EntityID
		, E.CurrentBaseStateID
		, s.WO_Status
		, s.WO_No
		, E.*
		, Q.AssignmentApproved
		, Q.OwnerUserAccountID
--SELECT DISTINCT s.WO_No
--UPDATE Q
--SET Q.AssignmentApproved = 'Yes'
--	, Q.OwnerUserAccountID = CASE WHEN Q.OwnerUserAccountID IS NULL THEN 18 ELSE Q.OwnerUserAccountID END
FROM dbo.EXMFLW_Entities E 
	INNER JOIN dbo.EXMFLW_BaseFlows CBF on CBF.ID = E.BaseWorkflowID
	INNER JOIN dbo.EXMFLW_EntityQueues Q ON Q.EntityID = E.ID
	inner JOIN dbo.BATCH B 
			left outer join EXM_NAVISION.dbo.uv_WO_Status s on s.WO_No = B.WO_No collate Latin1_General_100_CI_AS
		ON B.BATCH_ID = E.Batch_ID
WHERE Q.AssignmentApproved IS NULL
and year(E.CreatedDateTime) = 2019
and month(E.CreatedDateTime) = 12
--ORDER BY Batch_ID, CreatedDateTime