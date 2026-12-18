SELECT	WOH.No_ AS WO_No
		, C.[Company Name] AS Company
		, C.[Company No_] AS Client_No
		, WOH.[Customer Name] AS Facility
		, CASE WHEN WOH.[Service Start Date] = WOH.[Service End Date] THEN CONVERT(VARCHAR(10), WOH.[Service End Date], 101)
			ELSE CONVERT(VARCHAR(5), WOH.[Service Start Date], 101) + ' - ' + CONVERT(VARCHAR(10), WOH.[Service End Date], 101) END AS TEST_DATES
		, T.Date_Received_DCP
		, T.BaseStateName
		, T.DisplayName
		, DATEDIFF(DAY, WOH.[Service End Date], GETDATE()) AS AGING
		, CASE WHEN DATEDIFF(DAY, WOH.[Service End Date], GETDATE()) > 21 THEN '#ffff00' END AS BACKGROUND_COLOR
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.[Examinetics$Customer] C ON C.No_ = WOH.[Customer No_] 
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	LEFT OUTER JOIN 
		(
			SELECT	B1.WO_No
					, MAX(B1.Date_Received_DCP) AS Date_Received_DCP
					, E1.CurrentOwnerID
					, E1.CurrentOwnerDateTime
					, E1.CurrentBaseStateID
					, UA.DisplayName
					, BS.Name AS BaseStateName
			FROM DataPipe_PROD.dbo.BATCH B1
				INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E1 ON E1.Batch_ID = B1.BATCH_ID
																		AND E1.Table_Ref	 = 'BATCH'
				INNER JOIN
					(
						SELECT	B.WO_No
								, MIN(E.CurrentOwnerDateTime) AS MIN_CurrentOwnerDateTime
						FROM DataPipe_PROD.dbo.BATCH B
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
																		AND E.Table_Ref	 = 'BATCH'
						GROUP BY B.WO_No
					) X ON X.WO_No = B1.WO_No
						AND X.MIN_CurrentOwnerDateTime = E1.CurrentOwnerDateTime
				INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E1.CurrentBaseStateID
				INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts UA ON UA.ID = E1.CurrentOwnerID
			GROUP BY  B1.WO_No
					, E1.CurrentOwnerID
					, E1.CurrentOwnerDateTime
					, E1.CurrentBaseStateID
					, UA.DisplayName
					, BS.Name

		) T ON T.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
WHERE WOH.service_type IN ('MMP', 'XRAY')
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')
	AND DATEDIFF(DAY, WOH.[Service End Date], GETDATE()) >= 0
ORDER BY WOH.[Service End Date]