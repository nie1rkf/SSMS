UPDATE dbo.EXMFLW_EntityQueues 
SET [OwnerUserAccountID] = 266
	, [AssignmentApproved] = 'Yes'
where EntityID IN (	SELECT ID 
					FROM dbo.EXMFLW_Entities 

--UPDATE dbo.BATCH
--SET Name_Owner = 'SAMUEL.ATHEY'
WHERE Batch_ID IN (
 '4869636'
, '4880654'
, '4850890'
, '4873433'
, '4877158'
, '4861724'
, '4871365'
, '4880322'

))

EXEC [dbo].[up_EXMFLW_Transition_PendingInitialAssignmentDCPToInitiallyAssignedDCP]

