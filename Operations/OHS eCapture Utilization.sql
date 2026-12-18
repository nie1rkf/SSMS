DECLARE @PARM_PERIOD VARCHAR(50)
SET @PARM_PERIOD = 'Period 5 2021'

DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_STOP	= (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)

SELECT	OHS_ID
		, OHS_Name
		, PeriodName
		, WeekOf
		, WO_No
		, Service_Days
		, COALESCE(P.SprintWare, 0) AS SprintWare
		, COALESCE(P.eCapture, 0) AS eCapture
		, COALESCE(P.[No Upload], 0) AS [No Upload]
FROM
(
	SELECT	T.OHS_ID
			, T.OHS_Name
			, T.PeriodName
			, T.WeekOf
			, T.WO_No
			, COUNT(T.Service_Days) AS Service_Days		
			, COALESCE(I.ImportType, 'No Upload') AS ImportType
			--, CASE WHEN COALESCE(I.ImportDays, 0) > T.Service_Days THEN T.Service_Days ELSE COALESCE(I.ImportDays, 0) END AS ImportDays
			, SUM(COALESCE(I.Batch_ImportDays, 0)) AS ImportDays
	FROM
	(
		SELECT	DISTINCT RSE.No_ AS OHS_ID
				, RSE.Description AS OHS_Name
				, D.AccountingPeriodName AS PeriodName
				, D.WeekOf
				, RSE.[Work Order No_] AS WO_No
				, RSE.Date AS Service_Days
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
																AND RSE.Purpose = 'SHIFT'
																AND RSE.Type = 1	
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = RSE.Date
			INNER JOIN
				(
					SELECT	DISTINCT WO_No
							, TEST_CATEGORY
					FROM
					(
						SELECT	W.[Work Order No_] AS WO_No
								, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE W.[No_ Scheduled] > 0
							AND W.TYPE = 'PANEL'
							AND T.dp_table IN ('HEARING')

						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
								, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE W.[No_ Scheduled] > 0
							AND W.TYPE = 'TEST'
							AND T.dp_table IN ('HEARING')
					) A
				) WOL ON WOL.WO_No = WOH.No_
		WHERE D.WeekOf BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED', 'LOST', 'CANCELLED')
			AND WOH.service_type = 'AUDIO'
	) T
		LEFT OUTER JOIN
			(
				SELECT	A.WorkOrder AS WO_No
						, A.ImportType
						, B.Start AS Batch_TestingDate
						, COUNT(DISTINCT A.TestingDate) AS ImportDays
						, COUNT(DISTINCT B.Start) AS Batch_ImportDays
				FROM DataPipe_PROD.dbo.EXM_FDI_Import A
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.BatchId
				WHERE A.ImportType IN ('eCapture', 'SprintWare')
				GROUP BY A.WorkOrder
						, A.ImportType
						, B.Start
			) I ON I.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS
				AND I.Batch_TestingDate = T.Service_Days
	GROUP BY T.OHS_ID
			, T.OHS_Name
			, T.PeriodName
			, T.WeekOf
			, T.WO_No
			, COALESCE(I.ImportType, 'No Upload')
) X
PIVOT (SUM(ImportDays) FOR ImportType IN ([eCapture], [SprintWare], [No Upload])) P
ORDER BY OHS_Name, WeekOf
