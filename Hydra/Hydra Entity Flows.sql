SELECT	DISTINCT A.EntityID
		, A.TEST_Category
		, A.Service_Type
		, A.WO_No
		, A.Batch_ID
		, A.Service_End_Date
		, A.Date_Received_DCP
		, A.CreatedDateTime
		, A.BaseStateID
		, A.BaseState
		, A.State_Comparison_Weight
		, B.OwnerUserAccountID
		, B.EOH_StartDate
		, CASE	WHEN B.EOH_EndDate IS NULL AND A.BaseStateID <> 33 THEN GETDATE()
				WHEN B.EOH_EndDate IS NULL AND A.BaseStateID = 33 THEN DATEADD(MINUTE, 10, A.CreatedDateTime)
				ELSE B.EOH_EndDate  END AS EOH_EndDate
		, B.DisplayName AS DCP_Name
FROM
(
		SELECT	E.ID AS EntityID
				, WOH.service_type AS Service_Type
				, COALESCE(B.WO_No, 'B' + E.Batch_ID) AS WO_No
				, E.Batch_ID
				, E.Table_Ref AS TEST_Category
				, WOH.[Service End Date] AS Service_End_Date
				, B.Date_Received_DCP
				, ESH.CreatedDateTime
				, BS.ID AS BaseStateID
				, BS.Name AS BaseState
				, BS.State_Comparison_Weight
		FROM dbo.EXMFLW_Entities E
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN dbo.EXMFLW_EntityStateHistory ESH 
					INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
													AND FS.Deleted = 0
					INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
													AND BS.Deleted = 0
				ON ESH.EntityID = E.ID
		WHERE E.EntityTypeID <> 1
) A
	INNER JOIN
		(
			SELECT	EOH.EntityID
					, EOH.OwnerUserAccountID
					, EOH.OwnerDateTime AS EOH_StartDate
					, DATEADD(MILLISECOND, -3, LEAD(EOH.OwnerDateTime) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.OwnerDateTime)) AS EOH_EndDate
					, UA.DisplayName
			FROM dbo.EXMFLW_EntityOwnershipHistory EOH
				INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
													AND UA.Deleted = 0

		) B ON B.EntityID = A.EntityID
			AND A.CreatedDateTime BETWEEN B.EOH_StartDate AND CASE	WHEN B.EOH_EndDate IS NULL AND A.BaseStateID <> 33 THEN GETDATE()
																	WHEN B.EOH_EndDate IS NULL AND A.BaseStateID = 33 THEN DATEADD(MINUTE, 10, A.CreatedDateTime)
																	ELSE B.EOH_EndDate END
WHERE YEAR(A.Service_End_Date) = 2021
	--and a.WO_No = '419367'
ORDER BY A.TEST_Category, A.Batch_ID, A.CreatedDateTime
