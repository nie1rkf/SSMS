SELECT WO_No
		--, Batch_ID
		--, BaseFlowName
		, DisplayName
		, DTE
		, BaseStateName
		--, Processing_Mins
		, CONVERT(DEC(10,2), ROUND(AVG((Processing_Mins * 1.0) / 60), 2)) AS Processing_Hrs
		, CONVERT(DEC(10,2), ROUND(AVG(((Processing_Mins * 1.0) / 60) / 7.50), 2)) AS Processing_Days
FROM
(
	SELECT ESH.EntityID
			, B.WO_No
			, E.Batch_ID
			, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS DTE 
			, ESH.CreatedDateTime
			, LEAD(DATEADD(ms, -1, ESH.CreatedDateTime)) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) AS ESH_EndDate
			, dbo.uf_EXM_ProcessingTimeElapsed(ESH.CreatedDateTime, LEAD(DATEADD(ms, -1, ESH.CreatedDateTime)) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime)) AS Processing_Mins
			, BF.Name AS BaseFlowName
			, CASE FS.ProcessingSegmentID
				WHEN 2	THEN 'Audiology'
				WHEN 3	THEN 'Clearance'
				WHEN 7	THEN 'QAQC' 
				ELSE DisplayName END AS DisplayName
			--, UA.DisplayName
			, BS.Name AS BaseStateName
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
		INNER JOIN dbo.EXMFLW_EntityStateHistory ESH 
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
												AND BF.Deleted = 0
						INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					ON FS.ID = ESH.CurrentFlowStateID
				INNER JOIN dbo.EXMFLW_EntityOwnershipHistory EOH
						INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
					ON EOH.EntityID = ESH.EntityID
						AND EOH.CreatedDateTime = ESH.CreatedDateTime
		ON ESH.EntityID = E.ID
	WHERE YEAR(E.CreatedDateTime) = 2021
		AND E.EntityTypeID <> 1
		--AND E.EntityTypeID = 4
		--AND E.ID = 860445
		AND B.WO_No = '539261'
) X
WHERE Processing_Mins > 0
GROUP BY WO_No
		--, Batch_ID
		--, BaseFlowName
		, DisplayName
		, BaseStateName
		, DTE
ORDER BY DTE


--SELECT EOH.EntityID, EOH.OwnerUserAccountID, EOH.CreatedDateTime, UA.*
--FROM dbo.EXMFLW_EntityOwnershipHistory EOH
--	INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
--WHERE EOH.EntityID = 860445
--ORDER BY EOH.ID



--SELECT fs.ID, fs.BaseWorkflowID, BF.Name, fs.ProcessingSegmentID, bs.id, bs.Name, bs.State_Comparison_Weight
--FROM dbo.EXMFLW_FlowStates FS
--	INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
--									AND BF.Deleted = 0
--	INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
--WHERE FS.ReentryPoint = 1
--and fs.BaseWorkflowID <> 1
--order by BaseWorkflowID 

--SELECT * FROM dbo.EXMFLW_BaseFlows WHERE ID IN (SELECT DISTINCT BaseWorkflowID
--FROM dbo.EXMFLW_FlowStates FS
	
--WHERE ProcessingSegmentID = 7)


--SELECT * FROM dbo.EXMFLW_ProcessingSegments