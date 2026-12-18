SELECT	WOH.No_ AS WO_No
		, B.WO_No AS BATCH_WO_No
		, CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END AS WO_Status
		, WOL.Type AS WOL_Type
		, WOL.No_ AS WOL_No
		, CASE WHEN WOL.Type = 'CHARGE' AND WOL.No_ = 'NOTE' THEN RIGHT(WOL.Description, 7) ELSE WOL.Description END AS WOL_BATCH_ID
		, B.BATCH_ID AS BATCH_BATCH_ID
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												AND WOL.Type = 'CHARGE'
												AND WOL.No_ = 'NOTE'
	LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
WHERE WOH.[Account Administrator] = 'SVCDATA.CREATEWO'
	AND S.Service_Start_Date = '10/1/2022'
	AND S.Service_End_Date = '10/31/2022'
	AND CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END NOT IN ('CLOSED')
	AND (B.BATCH_ID <> RIGHT(WOL.Description, 7) COLLATE Latin1_General_100_CI_AS
		OR B.BATCH_ID IS NULL)

SELECT	WOH.No_ AS WO_No
		, B.WO_No AS BATCH_WO_No
		, CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END AS WO_Status
		, WOL.Type AS WOL_Type
		, WOL.No_ AS WOL_No
		, CASE WHEN WOL.Type = 'CHARGE' AND WOL.No_ = 'NOTE' THEN RIGHT(WOL.Description, 7) ELSE WOL.Description END AS WOL_BATCH_ID
		, B.BATCH_ID AS BATCH_BATCH_ID
FROM dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
												AND WOL.Type = 'CHARGE'
												AND WOL.No_ = 'NOTE'
	LEFT OUTER JOIN DataPipe_PROD.dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
WHERE WOH.[Account Administrator] = 'SVCDATA.CREATEWO'
	AND S.Service_Start_Date = '10/1/2022'
	AND S.Service_End_Date = '12/31/2022'
	AND CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END NOT IN ('CLOSED')
	--AND (B.BATCH_ID <> RIGHT(WOL.Description, 7) COLLATE Latin1_General_100_CI_AS
	--	OR B.BATCH_ID IS NULL)