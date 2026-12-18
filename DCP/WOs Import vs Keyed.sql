SELECT	I.ImportType
		, B.WO_No
		, YEAR(TEST_DATE) as Yr
		, MONTH(TEST_DATE) as Mon
		--select distinct CreatedByHostName, CreatedBy
		--, ID.Employee_id
		--, ID.Record_Date
		--, P.Tech
		--, ID.CreatedByHostName
		--, ID.CreatedBy
		--, CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 AND CHARINDEX('DCP02090', ID.CreatedByHostName) = 0 AND CHARINDEX('[LJ]', P.Tech) = 0 THEN 1 ELSE 0 END as Imported 
		--, CASE WHEN (CHARINDEX('DCP02090', ID.CreatedByHostName) > 0 OR CHARINDEX('[LJ]', P.Tech) > 0) AND CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 THEN 1 ELSE 0 END AS Harvest
		--, CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) = 0 AND CHARINDEX('DCP02090', ID.CreatedByHostName) = 0 /* AND CHARINDEX('[LJ]', P.Tech) = 0 */THEN 1 ELSE 0 END as Keyed
		, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 AND CHARINDEX('DCP02090', ID.CreatedByHostName) = 0 AND CHARINDEX('[LJ]', P.Tech) = 0 THEN 1 ELSE 0 END) as Imported
		, SUM(CASE WHEN CHARINDEX('DCP02090', ID.CreatedByHostName) > 0 OR CHARINDEX('[LJ]', P.Tech) > 0 THEN 1 ELSE 0 END) AS Harvest
		, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) = 0 AND CHARINDEX('DCP02090', ID.CreatedByHostName) = 0 AND CHARINDEX('[LJ]', P.Tech) = 0 THEN 1 ELSE 0 END) as Keyed
FROM dbo.hearing H
	INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = H.EMPLOYEE_ID
									AND ID.Record_Date = H.TEST_DATE
									AND ID.Record_Time = H.TEST_TIME
	INNER JOIN dbo.BATCH B
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH on woh.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
															AND WOH.service_type = 'AUDIO'
		INNER JOIN dbo.EXM_FDI_Import P ON P.WorkOrder = B.WO_No
										AND P.BatchId = B.BATCH_ID
		INNER JOIN
			(
				SELECT distinct WorkOrder, importType
				FROM dbo.EXM_FDI_Import
				WHERE ImportType in ('eCapture', 'SprintWare')
			) I on I.WorkOrder = B.WO_No
	ON B.BATCH_ID = H.BATCH_ID
WHERE ((YEAR(TEST_DATE) = 2021 AND MONTH(TEST_DATE) IN (10, 11, 12))
	OR YEAR(TEST_DATE) = 2022)
	--AND CHARINDEX('[LJ]', P.Tech) > 0
	--AND B.WO_No = '571100'
GROUP BY I.ImportType
		, B.WO_No
		, YEAR(TEST_DATE)
		, MONTH(TEST_DATE)
		--, P.Tech

--SELECT * FROM dbo.EXM_FDI_Import WHERE WorkOrder = '571100'



SELECT	I.ImportType
		, B.WO_No
		, YEAR(TEST_DATE) as Yr
		, MONTH(TEST_DATE) as Mon
		, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) > 0 AND CHARINDEX('DCP02090', ID.CreatedByHostName) = 0 AND CHARINDEX('[LJ]', P.Tech) = 0 THEN 1 ELSE 0 END) as Imported
		, SUM(CASE WHEN CHARINDEX('DCP02090', ID.CreatedByHostName) > 0 OR CHARINDEX('[LJ]', P.Tech) > 0 THEN 1 ELSE 0 END) AS Harvest
		, SUM(CASE WHEN CHARINDEX('EXAM-PRODSERVIC', ID.CreatedByHostName) = 0 AND CHARINDEX('DCP02090', ID.CreatedByHostName) = 0 AND CHARINDEX('[LJ]', P.Tech) = 0 THEN 1 ELSE 0 END) as Keyed
FROM dbo.hearing H
	INNER JOIN dbo.EXM_Hearing_Test_ID ID ON ID.Employee_id = H.EMPLOYEE_ID
									AND ID.Record_Date = H.TEST_DATE
									AND ID.Record_Time = H.TEST_TIME
	INNER JOIN dbo.BATCH B
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH on woh.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
															AND WOH.service_type = 'AUDIO'
		INNER JOIN dbo.EXM_FDI_Import P ON P.WorkOrder = B.WO_No
										AND P.BatchId = B.BATCH_ID
		INNER JOIN
			(
				SELECT distinct WorkOrder, importType
				FROM dbo.EXM_FDI_Import
				WHERE ImportType in ('eCapture', 'SprintWare')
			) I on I.WorkOrder = B.WO_No
	ON B.BATCH_ID = H.BATCH_ID
WHERE ((YEAR(TEST_DATE) = 2021 AND MONTH(TEST_DATE) IN (10, 11, 12))
	OR YEAR(TEST_DATE) = 2022)
GROUP BY I.ImportType
		, B.WO_No
		, YEAR(TEST_DATE)
		, MONTH(TEST_DATE)
