SELECT	Yr
		, Mon
		, WO_No
		, eCaptureImported
		, SaluxImported
		, DMS_eCaptureHarvest
		, DMS_SaluxHarvest
		, eCaptureKey
		, SaluxKey
		, eCaptureImported + SaluxImported + DMS_eCaptureHarvest + DMS_SaluxHarvest + eCaptureKey + SaluxKey AS Total
FROM
(
	SELECT YEAR(TEST_DATE) as Yr
			, MONTH(TEST_DATE) as Mon
			, B.WO_No
			, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 AND CHARINDEX('[LJ]', P.Tech) = 0 AND (COALESCE(I.MAKE_MODEL, '') <> 'SALUX' AND CHARINDEX('SAL', COALESCE(EXMI.EQUIP_ID, '')) = 0 AND CHARINDEX('SALUX', COALESCE(H.T0, '')) = 0) THEN 1 ELSE 0 END)	AS eCaptureImported
			, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 AND CHARINDEX('[LJ]', P.Tech) = 0 AND (COALESCE(I.MAKE_MODEL, '') = 'SALUX' OR CHARINDEX('SAL', COALESCE(EXMI.EQUIP_ID, '')) > 0 OR CHARINDEX('SALUX', COALESCE(H.T0, '')) > 0) THEN 1 ELSE 0 END)		AS SaluxImported
			, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 AND CHARINDEX('[LJ]', P.Tech) > 0 AND (COALESCE(I.MAKE_MODEL, '') <> 'SALUX' AND CHARINDEX('SAL', COALESCE(EXMI.EQUIP_ID, '')) = 0 AND CHARINDEX('SALUX', COALESCE(H.T0, '')) = 0) THEN 1 ELSE 0 END)	AS DMS_eCaptureHarvest
			, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 AND CHARINDEX('[LJ]', P.Tech) > 0 AND (COALESCE(I.MAKE_MODEL, '') = 'SALUX' OR CHARINDEX('SAL', COALESCE(EXMI.EQUIP_ID, '')) > 0 OR CHARINDEX('SALUX', COALESCE(H.T0, '')) > 0) THEN 1 ELSE 0 END)		AS DMS_SaluxHarvest
			, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) = 0 AND B.Source_Type = 'UNIT' AND (COALESCE(I.MAKE_MODEL, '') <> 'SALUX' AND CHARINDEX('SAL', COALESCE(EXMI.EQUIP_ID, '')) = 0 AND CHARINDEX('SALUX', COALESCE(H.T0, '')) = 0) THEN 1 ELSE 0 END)			AS eCaptureKey
			, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) = 0 AND B.Source_Type = 'UNIT' AND (COALESCE(I.MAKE_MODEL, '') = 'SALUX' OR CHARINDEX('SAL', COALESCE(EXMI.EQUIP_ID, '')) > 0 OR CHARINDEX('SALUX', COALESCE(H.T0, '')) > 0) THEN 1 ELSE 0 END)				AS SaluxKey
			, SUM(CASE WHEN WOH.service_type = 'DATASVCS' AND B.Source_Type <> 'UNIT' THEN 1 ELSE 0 END) AS ClientKey
	FROM dbo.HEARING H
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
																--AND WOH.service_type = 'AUDIO'
		INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = H.EMPLOYEE_ID
										AND ID.Record_Date = H.TEST_DATE
										AND ID.Record_Time = H.TEST_TIME
		LEFT OUTER JOIN dbo.EXM_FDI_Import P ON P.WorkOrder = B.WO_No
											AND P.BatchId = B.BATCH_ID
		LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = H.INSTRUMENT_ID
		LEFT OUTER JOIN dbo.EXM_INSTRUMENT EXMI ON EXMI.INSTRUMENT_ID = H.EXM_Instrument_ID
		
	WHERE H.TEST_DATE >= '1/1/2023' --'10/1/2021'
		AND WOH.service_type <> 'ON DEMAND'
		AND B.Source_Type <> 'ONLINE'
		and b.WO_No = '648531' --'660127'
	GROUP BY YEAR(TEST_DATE)
			, MONTH(TEST_DATE)
			, B.WO_No
) X

--select *
--from dbo.INSTRUMENT
--where INSTRUMENT_ID in (
--select distinct INSTRUMENT_ID
--from dbo.hearing h
--	inner join dbo.BATCH b on b.BATCH_ID = h.BATCH_ID
--where b.WO_No = '531813')