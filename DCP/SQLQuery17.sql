SELECT	DATEADD(DAY, - DATEPART(WEEKDAY, WOH.[Service End Date]) + 1, WOH.[Service End Date]) AS WeekOf
		, WOH.No_ AS WO_No
		, WOH.[Service End Date] AS Service_Date
		, CASE WHEN I.WorkOrder IS NOT NULL THEN 'Yes' ELSE 'No' END AS Upload
		, H1.Equipment
		, H1.TEST_CT
		, RSE.Tech_Name
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN 
		(
			SELECT DISTINCT [Work Order No_] AS WO_No
					, Description AS Tech_Name
			FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
			WHERE Date >= '1/1/2023'
				AND Type = 1
				AND No_ <> ''
				AND CHARINDEX('Group', Description) = 0
		) RSE ON RSE.WO_No = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT DISTINCT WorkOrder
			FROM dbo.EXM_FDI_Import
		) I ON I.WorkOrder = WOH.No_ COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN
		(
			SELECT B.WO_No
				, CASE	WHEN COALESCE(I.MAKE_MODEL, EXMI.EQUIP_ID, H.T0) IS NULL THEN 'No Equipment Entered'
						WHEN CHARINDEX('SALUX', COALESCE(I.MAKE_MODEL, EXMI.EQUIP_ID, H.T0)) > 0 THEN 'SALUX'
						ELSE 'MI-5000' END AS Equipment
					, COUNT(*) AS TEST_CT
			FROM dbo.HEARING H 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = H.INSTRUMENT_ID
				LEFT OUTER JOIN dbo.EXM_INSTRUMENT EXMI ON EXMI.INSTRUMENT_ID = H.EXM_Instrument_ID
			WHERE H.TEST_DATE >= '1/1/2023'
			GROUP BY B.WO_No
					, CASE	WHEN COALESCE(I.MAKE_MODEL, EXMI.EQUIP_ID, H.T0) IS NULL THEN 'No Equipment Entered'
							WHEN CHARINDEX('SALUX', COALESCE(I.MAKE_MODEL, EXMI.EQUIP_ID, H.T0)) > 0 THEN 'SALUX'
							ELSE 'MI-5000' END
		) H1 ON H1.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
WHERE WOH.[Service End Date] BETWEEN '6/25/2023' AND '7/1/2023'
	AND WOH.service_type IN ('AUDIO')
	AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED')
	AND (CASE WHEN I.WorkOrder IS NOT NULL THEN 'Yes' ELSE 'No' END = 'Yes' AND COALESCE(H1.TEST_CT, 0) > 0
		OR CASE WHEN I.WorkOrder IS NOT NULL THEN 'Yes' ELSE 'No' END = 'No')
ORDER BY RSE.Tech_Name
		, WOH.[Service End Date]
