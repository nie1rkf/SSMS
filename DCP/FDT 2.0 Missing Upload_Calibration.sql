		SELECT	DISTINCT WOH.No_ AS WO_No
				, WOH.[Customer No_]		AS ORG9_ID
				, WOH.[Customer Name]			AS ORG9_NAME
				, WOH.[Service Start Date]
				, WOH.[Service End Date]
				, WOH.service_type
				, S.WO_Status
				, M.WorkOrder
				, HC.WorkOrderNo
				, WOL.[No_ Scheduled]
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN [EXM_NAVISION].[dbo].[uv_WO_Line] WOL ON WOL.[Work Order No_] = WOH.No_
														AND WOL.Test_Category = 'AUDIO'
														AND WOL.[No_ Scheduled] > 0
			left outer JOIN DataTransferAccumulator.dbo.Manifest M 
					INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
																AND P.CreatedDateTime > '2024-07-28 00:00:00.000'
																AND P.ProcessedName = 'HearingConservationCompleted'	
					INNER JOIN DataTransferAccumulator.dbo.HearingTestResults HTR ON HTR.PayloadID = M.PayloadID
					LEFT OUTER JOIN dbo.EXM_AudiometerDailyValidation HC ON HC.WorkOrderNo = M.WorkOrder
				ON M.WorkOrder = WOH.No_ COLLATE Latin1_General_100_CI_AS	 
WHERE WOH.service_type in ('AUDIO', 'AUDIO NT')
	AND WOH.[Service Start Date] >= '7/28/2024' AND WOH.[Service End Date] <= '9/30/2024'
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND (M.WorkOrder IS NULL OR HC.WorkOrderNo IS NULL)

	SELECT * FROM dbo.BATCH WHERE WO_NO = '665709'
	select * from DataTransferAccumulator.dbo.Manifest where WorkOrder = '665709'

