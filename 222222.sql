USE [DataPipe_PROD]
GO
DECLARE @PARM_DATE			DATETIME
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_DATE	= '6/25/2018' --CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @PARM_START = DATEADD(WEEK, -2, DATEADD(DAY, 1 - DATEPART(WEEKDAY, @PARM_DATE), @PARM_DATE))
SET @PARM_STOP	= DATEADD(WEEK, -2, DATEADD(MINUTE, -1, DATEADD(DAY , 7 - DATEPART(WEEKDAY, @PARM_DATE) + 1, @PARM_DATE)))
--SELECT @PARM_START, @PARM_STOP

--select dateadd(week, 4, '1/15/2018')

IF OBJECT_ID('tempdb..#TBL_Client_Exceptions') IS NOT NULL
	DROP TABLE #TBL_Client_Exceptions

CREATE TABLE #TBL_Client_Exceptions
(
	ORG2_ID		VARCHAR(12)
	, ORG2_NAME	VARCHAR(50)
)

INSERT INTO #TBL_Client_Exceptions (ORG2_ID)
	VALUES
 ('103984')
, ('102457')
, ('100500')
, ('100813')
, ('110543')
, ('103145')
, ('104038')
, ('110803')
, ('100692')
, ('110697')
, ('111225')
, ('110525')
, ('113733')
, ('113125')
, ('113669')
, ('111246')
, ('161411')
, ('161347')
, ('113734')

UPDATE T
SET T.ORG2_NAME = O.ORG_NAME
FROM #TBL_Client_Exceptions T
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG2_ID
	
-- SELECT * FROM #TBL_Client_Exceptions

-- INSERT new WO's from the week specified above (@PARM_DATE)
INSERT INTO [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling (ORG2_ID, ORG9_ID, WO_No, Service_End_Date, Report_Execution_Date)
	SELECT	C.[Company No_]			AS ORG2_ID
			, WOC.[Customer No_]	AS ORG9_ID
			, WOH.No_				AS WO_No
			, WOH.[Service End Date] AS Service_End_Date
			, @PARM_DATE			AS Report_Execution_Date
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN
			(
				SELECT	WL.[Work Order No_] AS WO_No
						, SUM(WL.[No_ Completed]) AS Audio_Completed
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WL
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$panel] P ON P.panel_no = WL.No_
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$panel_line] PL ON PL.panel_no = P.panel_no
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$test] T ON T.test_no = PL.test_no
																	AND T.dp_table = 'HEARING'
				WHERE WL.TYPE = 'PANEL'
				GROUP BY WL.[Work Order No_]
				HAVING SUM(WL.[No_ Completed]) > 0

				UNION ALL
				SELECT	WL.[Work Order No_] AS WO_No
						, SUM(WL.[No_ Completed]) AS Audio_Completed
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WL
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$test] T ON T.test_no = WL.No_
																	AND T.dp_table = 'HEARING'
				WHERE WL.TYPE = 'TEST'
				GROUP BY WL.[Work Order No_]
				HAVING SUM(WL.[No_ Completed]) > 0
			) P ON P.WO_No = WOH.No_
	WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'CANCELLED', 'LOST')
		AND C.[Company No_] NOT IN (SELECT ORG2_ID COLLATE Latin1_General_100_CI_AS FROM #TBL_Client_Exceptions)


-- INSERT ORG9_ID's that received tests under the new WOs that were not included in the [Examinetics$Work Order Customers] table
-- But have tests in DataPipe under those WOs
INSERT INTO [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling (ORG2_ID, ORG9_ID, WO_No, Service_End_Date, Report_Execution_Date)
	SELECT DISTINCT WRE.ORG2_ID, H1.ORG9_ID, H1.WO_No, WRE.Service_End_Date, WRE.Report_Execution_Date
	FROM [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling WRE
		INNER JOIN 
			(
				SELECT DISTINCT H.ORG9_ID
						, B.WO_No
						, H.BATCH_ID
				FROM dbo.HEARING H
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			) H1 ON H1.WO_No = WRE.WO_No
	WHERE H1.ORG9_ID NOT IN (SELECT DISTINCT ORG9_ID FROM [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling WHERE Report_Sent IS NULL)
		AND WRE.Report_Sent IS NULL

-- INSERT the facilities that had PENDINGs from the last time they were processed and are due to be sent to the client 
-- After 4 weeks from the last communication
INSERT INTO [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling (ORG2_ID, ORG9_ID, WO_No, Service_End_Date, Report_Execution_Date)
	SELECT	A.ORG2_ID, A.ORG9_ID, A.WO_No, A.Service_End_Date, @PARM_DATE
	FROM [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling A
		INNER JOIN 
			(
				SELECT	ORG2_ID
						, ORG9_ID
						, MAX(Report_Execution_Date) AS MAX_Report_Execution_Date
				FROM [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling S
				WHERE Report_Sent IN (1, 2) -- 0 = NO PENDING, 1 = First time PENDING, 2 = Repeat every 30 days PENDING, 3 = All PENDING has been completed
				--and ORG9_ID = '154981'
				GROUP BY ORG2_ID
						, ORG9_ID
				HAVING DATEADD(WEEK, 4, MAX(Report_Execution_Date)) <= @PARM_DATE
			) B ON B.ORG2_ID = A.ORG2_ID
				AND B.ORG9_ID = A.ORG9_ID
				AND B.MAX_Report_Execution_Date = A.Report_Execution_Date
		LEFT OUTER JOIN
			(
				SELECT	ORG2_ID
						, ORG9_ID
						, WO_No
				FROM [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling
				WHERE Report_Sent = 3
			) S ON S.ORG2_ID = A.ORG2_ID
				AND S.ORG9_ID = A.ORG9_ID
				AND S.WO_No = A.WO_No
	WHERE A.Report_Sent IN (1, 2) -- 0 = NO PENDING, 1 = First time PENDING, 2 = Repeat every 30 days PENDING, 3 = All PENDING has been completed
		AND S.ORG9_ID IS NULL
	

/*	
select *
--DELETE
	FROM [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling
WHERE Report_Execution_Date = '4/2/2018'
--WHERE ORG9_ID = '154981'
where Report_Sent is null
--ORDER BY ID
				SELECT	ORG2_ID
						, ORG9_ID
						, MAX(Report_Execution_Date) AS MAX_Report_Execution_Date
				FROM [FRAMAURO\DELTA].DataPipe_Prod.dbo.EXM_WRE_Scheduling
				WHERE Report_Sent IN (1, 2) -- 0 = NO PENDING, 1 = First time PENDING, 2 = Repeat every 30 days PENDING, 3 = All PENDING has been completed
				AND ORG9_ID = '154981'
				GROUP BY ORG2_ID
						, ORG9_ID
*/

