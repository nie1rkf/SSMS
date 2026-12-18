select distinct woh.No_, [Account Administrator], WOH.service_type
		, CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 and woh.Cancelled = 0 and woh.Lost = 0 THEN 'REPORTED' ELSE S.WO_Status END as WO_Status
		, T.BaseStateName
		--, wol.[No_ Scheduled]
		--, wol.[No_ Serviced]
		--, wol.invoice_ready
		--, wol.[No_ Completed]
		--, WOl.Type, WOL.No_, WOL.Description, WOL.[Billing Option]
		, (SELECT COUNT(*) FROM dbo.hearing Q INNER JOIN dbo.BATCH B ON B.BATCH_ID= Q.BATCH_ID WHERE B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS) AS HEARING_Ct
		, (SELECT COUNT(*) FROM dbo.RESPFIT Q INNER JOIN dbo.BATCH B ON B.BATCH_ID= Q.BATCH_ID WHERE B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS) AS RESPFIT_Ct
		, (SELECT COUNT(*) FROM dbo.SPIROMETRY Q INNER JOIN dbo.BATCH B ON B.BATCH_ID= Q.BATCH_ID WHERE B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS) AS PFT_Ct
		, (SELECT COUNT(*) FROM dbo.CVISIT Q INNER JOIN dbo.BATCH B ON B.BATCH_ID= Q.BATCH_ID WHERE B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS) AS CVISIT_Ct
		, (SELECT COUNT(*) FROM dbo.VISION Q INNER JOIN dbo.BATCH B ON B.BATCH_ID= Q.BATCH_ID WHERE B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS) AS Vision_Ct

--select woh.No_, [Account Administrator]
--		, sum(wol.[No_ Scheduled]) as no_Scheduled
--		, sum(wol.[No_ Serviced]) as no_serviced
--		, sum(wol.[invoice_ready]) as [invoice_ready]
--		, sum(wol.[No_ Completed]) as no_completed

--UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
--SET Serviced			= 1
--	, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
--	, Reported			= 1
--	, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
--	, Closed			= 1
--	, date_closed		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
--	, Status			= 'CLOSED'
--	, Modified_Date		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
--	, Modified_By		= SYSTEM_USER

From EXM_NAVISION.dbo.[Examinetics$Work Order Header] woh
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER joiN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
														--and  WOl.Type <> 'charge'
	LEFT OUTER JOIN
		(
			SELECT WO_No
					, BaseStateName
			FROM
			(
				SELECT DISTINCT B.WO_No
						, BS.Name AS BaseStateName
						, BS.State_Comparison_Weight
						, ROW_NUMBER() OVER (PARTITION BY B.WO_No ORDER BY BS.State_Comparison_Weight) AS ROWNO
				FROM DataPipe_PROD.dbo.BATCH B
					INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
						ON E.Batch_ID = B.BATCH_ID
							--AND (E.Table_Ref = 'BATCH' AND BS.ID NOT IN (17, 24, 25, 77, 26)
							--	OR  E.Table_Ref <> 'BATCH' AND BS.ID IN (17, 24, 25, 77, 26))
			) X
			WHERE ROWNO = 1
		) T ON T.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
where year(s.Service_Date) = 2023
	and month(s.Service_Date) in (6)
	and  CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 and woh.Cancelled = 0 and woh.Lost = 0 THEN 'REPORTED' ELSE S.WO_Status END NOT IN ('CLOSED', 'LOST', 'CANCELLED') --, 'REPORTED') --, 'OPEN', 'REQUESTED')
	--AND CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 and woh.Cancelled = 0 and woh.Lost = 0 THEN 'REPORTED' ELSE S.WO_Status END <> 'open'
	--AND CASE WHEN WOH.Reported = 1 AND woh.Closed = 0 and woh.Cancelled = 0 and woh.Lost = 0 THEN 'REPORTED' ELSE S.WO_Status END = 'REPORTED'
	AND t.BaseStateName = 'Completed'
	--AND t.BaseStateName = 'Pending QAQC Review'
ORDER BY  woh.No_
	--and t.BaseStateName not in ('Completed', 'Pending Initial Assignment (DCP)', 'Initially Assigned (DCP)')
--group by woh.No_, [Account Administrator]
--having sum(wol.[No_ Serviced]) =  sum(wol.[No_ Completed])

/*
UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
SET Serviced			= 1
	, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
	, Reported			= 1
	, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
	, Closed			= 1
	, date_closed		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
	, Status			= 'CLOSED'
	, Modified_Date		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	, Modified_By		= SYSTEM_USER
where No_ in (
*/