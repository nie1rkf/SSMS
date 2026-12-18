SELECT	WO_No
		, BATCH_ID
		, WOH_Service_Date
		, BATCH_STOP_DATE
		, Source_Type
		, Source_Detail
		, BaseStateName
FROM
(
	SELECT	WOH.No_ AS WO_No
			, B.BATCH_ID
			, COALESCE(NULLIF(WOH.[Service End Date], '1/1/1753'), WOH.[Service Start Date]) AS WOH_Service_Date
			, B.Stop AS BATCH_STOP_DATE
			, B.Source_Type
			, B.Source_Detail
			, BaseStateName
			,CASE	WHEN WOH.Lost <> 0 THEN 'LOST'
					WHEN WOH.Closed <> 0 THEN 'CLOSED'
					WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
					WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
					WHEN WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
					WHEN WOH.Requested <> 0 AND WOH.Verbal <> 0 AND WOH.Booked = 0 THEN 'VERBAL'
					WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED'
				/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
					WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
					ELSE 'OPEN' END AS WO_Status

	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN
			( 
				SELECT Batch_ID
						, BS1.Name AS BaseStateName
				FROM
				(
					SELECT E.Batch_ID
							, MAX(BS.ID) AS MAX_ID
					FROM dbo.EXMFLW_Entities E
						INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
						INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
						LEFT OUTER JOIN dbo.EXMFLW_TransitionRules TR ON TR.ID = ESH.TransitionID
						INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					GROUP BY E.Batch_ID	
					HAVING MAX(BS.ID) <=3
				) T
					INNER JOIN dbo.EXMFLW_BaseStates BS1 ON BS1.ID = T.MAX_ID
			) B1 ON B1.Batch_ID = B.BATCH_ID

	WHERE WOH.[Service End Date] BETWEEN '1/1/2014' AND DATEADD(d, -30, GETDATE())
		AND B.Source_Type <> 'ONLINE'
) T
WHERE WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN')
ORDER BY WOH_Service_Date
--SELECT E.Batch_ID
--		, MAX(BS.ID) AS MAX_ID
--FROM dbo.EXMFLW_Entities E
--	INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
--	INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
--	LEFT OUTER JOIN dbo.EXMFLW_TransitionRules TR ON TR.ID = ESH.TransitionID
--	INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
--GROUP BY E.Batch_ID	
--HAVING MAX(BS.ID) <=3
--ORDER BY Batch_ID

SELECT *
FROM dbo.EXMFLW_Entities E
WHERE E.Batch_ID = '4295373'

SELECT *
FROM dbo.BATCH E
WHERE E.Batch_ID = '4295373'

SELECT *
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
WHERE No_ = '325442'


