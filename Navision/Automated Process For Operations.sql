-- XM_Import_Data
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_GROUP		VARCHAR(20)
DECLARE @PARM_EVENTID	VARCHAR(20)

SET @PARM_START = (SELECT CASE WHEN DATEPART(DW, GETDATE()) = 2 
								THEN DATEADD(d, -3, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))) 
								ELSE DATEADD(d, -1, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))) END)
SET @PARM_START = CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(d, DATEPART(dw, GETDATE()) - 28, GETDATE()), 101))
SET @PARM_START = '1/1/2014'

SET @PARM_STOP = CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101)) + '04:45'
--SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD("d", -2, GETDATE()), 101))
SET @PARM_GROUP = 'AE'
SET @PARM_EVENTID = '306365'
--SELECT @PARM_START, @PARM_STOP

IF OBJECT_ID('tempdb..#TBL_IMPORTED') IS NOT NULL
    DROP TABLE #TBL_IMPORTED

CREATE TABLE #TBL_IMPORTED
(
	IMPORTDATE				DATETIME
	, WO_No					VARCHAR(20)
	, IMPORTSTATUS			VARCHAR(25)
	, TEST_TYPE				VARCHAR(50)
	, BATCH_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, Total_Participants	INT
	, Total_Tests			INT
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	SERVICE_START_DATE	DATETIME
	, SERVICE_END_DATE	DATETIME
	, IMPORTSTATUS		VARCHAR(25)
	, WO_No				VARCHAR(20)
	, ORG2_ID			VARCHAR(12)
	, ORG2_NAME			VARCHAR(50)
	, ORG9_ID			VARCHAR(12)
	, ORG9_NAME			VARCHAR(50)
	, AE				VARCHAR(65)
	, OHS_ID			VARCHAR(25)
	, OHS_NAME			VARCHAR(30)
	, SERVICE_TYPE		VARCHAR(25)
	, TEST_TYPE			VARCHAR(50)
	, WO_STATUS			VARCHAR(25)
	, Invoiced			INT
	, RSE_DATE			DATETIME
)

-----------------------------------------------------------------------
-- Insert all imported and processed WO's 
-----------------------------------------------------------------------
INSERT INTO #TBL_IMPORTED
 	SELECT	CONVERT(VARCHAR(10), MAX(I.LastImportDate), 101) AS ImportDate
			, I.WorkOrder AS WO_No
			, I.ImportStatus
			, 'Hearing' AS TEST_TYPE
			, H.BATCH_ID
			, H.TEST_DATE
			, COUNT(DISTINCT H.EMPLOYEE_ID) AS Total_Participants
			, COUNT(H.EMPLOYEE_ID) AS Total_Tests
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.HEARING H ON H.BATCH_ID = I.BatchId
	WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	GROUP BY I.WorkOrder
			, I.ImportStatus
			, I.ORG2_ID
			, H.BATCH_ID
			, H.TEST_DATE	
 
	UNION ALL
 	SELECT	CONVERT(VARCHAR(10), MAX(I.LastImportDate), 101) AS ImportDate
			, I.WorkOrder AS WO_No
			, I.ImportStatus
			, I.ImportType AS TEST_TYPE
			, R.BATCH_ID
			, R.START_DATE
			, COUNT(DISTINCT R.EMPLOYEE_ID) AS Total_Participants
			, COUNT(R.EMPLOYEE_ID) AS Total_Tests
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.RESPFIT R ON R.BATCH_ID = I.BatchId
	WHERE R.START_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND I.ImportType = 'RESPFIT'
	GROUP BY I.WorkOrder
			, I.ImportStatus
			, I.ORG2_ID
			, I.ImportType
			, R.BATCH_ID
			, R.START_DATE	

 -----------------------------------------------------------------------
-- Insert all WO's that were manually processed
-----------------------------------------------------------------------
INSERT INTO #TBL_IMPORTED
 	SELECT	CONVERT(VARCHAR(10), H.TEST_DATE, 101)	AS ImportDate
			, COALESCE(B.WO_No, 'B' + H.BATCH_ID)	AS WO_No
			, 'Manual Upload' AS ImportStatus
			, 'Hearing' AS TEST_TYPE
			, H.BATCH_ID
			, H.TEST_DATE
			, COUNT(DISTINCT H.EMPLOYEE_ID) AS Total_Participants
			, COUNT(H.EMPLOYEE_ID) AS Total_Tests
	FROM dbo.HEARING H
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
		LEFT OUTER JOIN #TBL_IMPORTED T ON T.BATCH_ID = H.BATCH_ID
										AND T.TEST_TYPE = 'Hearing'
	WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND T.Total_Participants IS NULL
  	GROUP BY CONVERT(VARCHAR(10), H.TEST_DATE, 101)
			, COALESCE(B.WO_No, 'B' + H.BATCH_ID)
			, H.BATCH_ID
			, H.TEST_DATE

	UNION ALL
	SELECT	CONVERT(VARCHAR(10), R.START_DATE, 101)	AS ImportDate
			, COALESCE(B.WO_No, 'B' + R.BATCH_ID)	AS WO_No
			, 'Manual Upload' AS ImportStatus
			, 'RespFit' AS TEST_TYPE
			, R.BATCH_ID
			, R.START_DATE
			, COUNT(DISTINCT R.EMPLOYEE_ID) AS Total_Participants
			, COUNT(R.EMPLOYEE_ID) AS Total_Tests
	FROM dbo.RESPFIT R
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
		LEFT OUTER JOIN #TBL_IMPORTED T ON T.BATCH_ID = R.BATCH_ID
										AND T.TEST_TYPE = 'RESPFIT'
	WHERE R.START_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND T.Total_Participants IS NULL
  	GROUP BY CONVERT(VARCHAR(10), R.START_DATE, 101)
			, COALESCE(B.WO_No, 'B' + R.BATCH_ID)
			, R.BATCH_ID
			, R.START_DATE

 -----------------------------------------------------------------------
-- Insert all WO's where there so not data but a Batch has been created
-----------------------------------------------------------------------
 INSERT INTO #TBL_IMPORTED
	 SELECT	CONVERT(VARCHAR(10), B.START, 101)	AS ImportDate
			, COALESCE(B.WO_No, 'B' + B.BATCH_ID)	AS WO_No
			, 'DataPack Recvd' AS ImportStatus
			, 'Hearing' AS TEST_TYPE
			, B.BATCH_ID
			, B.START
			, B.RespFit_Tests_Expected AS Total_Participants
			, B.RespFit_Tests_Expected AS Total_Tests
	FROM BATCH B
		INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
										AND E.Table_Ref = 'Hearing'
		LEFT OUTER JOIN #TBL_IMPORTED T ON T.BATCH_ID = B.BATCH_ID
										AND T.TEST_TYPE = 'Hearing'
	WHERE B.START BETWEEN @PARM_START AND @PARM_STOP
		AND B.Hearing_Tests_Expected > 0
		AND T.Total_Participants IS NULL

	UNION ALL
	SELECT	CONVERT(VARCHAR(10), B.START, 101)	AS ImportDate
			, COALESCE(B.WO_No, 'B' + B.BATCH_ID)	AS WO_No
			, 'DataPack Recvd' AS ImportStatus
			, 'RespFit' AS TEST_TYPE
			, B.BATCH_ID
			, B.START
			, B.RespFit_Tests_Expected AS Total_Participants
			, B.RespFit_Tests_Expected AS Total_Tests
	FROM BATCH B
		INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
										AND E.Table_Ref = 'RESPFIT'
		LEFT OUTER JOIN #TBL_IMPORTED T ON T.BATCH_ID = B.BATCH_ID
										AND T.TEST_TYPE = 'RESPFIT'
	WHERE B.START BETWEEN @PARM_START AND @PARM_STOP
		AND B.RespFit_Tests_Expected > 0
		AND T.Total_Participants IS NULL

 --SELECT * FROM #TBL_IMPORTED WHERE WO_No = @PARM_EVENTID

-----------------------------------------------------------------------
--  Insert WO's where tests do not exists
-----------------------------------------------------------------------
INSERT INTO #TBL_FINAL
	SELECT	SERVICE_START_DATE
			, SERVICE_END_DATE
			, IMPORTSTATUS
			, WO_No
			, ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, AE
			, OHS_ID
			, OHS_NAME
			, SERVICE_TYPE
			, TEST_TYPE
			, WO_Status
			, Invoiced
			, RSE_DATE
	FROM
	(
		SELECT	WOH.[Service Start Date]		AS SERVICE_START_DATE
				, WOH.[Service End Date]		AS SERVICE_END_DATE
				, 'Not Sent'					AS ImportStatus
				, WOH.No_						AS WO_No
				, C.[Company No_]				AS ORG2_ID
				, C.[Company Name]				AS ORG2_NAME
				, WOH.[Customer No_]			AS ORG9_ID
				, WOH.[Customer Name]			AS ORG9_NAME
				, WOH.[Account Administrator]	AS AE
				, CASE WHEN RSE.OHS_ID = '' OR RSE.OHS_ID IS NULL THEN '100000' ELSE RSE.OHS_ID END AS OHS_ID
				, CASE WHEN RES.Name IS NULL THEN 'Not Assigned' ELSE RES.Name END AS OHS_NAME
				, WOH.service_type	AS SERVICE_TYPE
				, CASE	WHEN WOL.AUDIO_TEST = 'Hearing' AND WOL.FIT_TEST IS NULL THEN WOL.AUDIO_TEST
						WHEN WOL.AUDIO_TEST IS NULL AND WOL.FIT_TEST = 'Fit' THEN WOL.FIT_TEST
						WHEN WOL.AUDIO_TEST = 'Hearing' AND WOL.FIT_TEST = 'Fit' THEN WOL.AUDIO_TEST + '\' + WOL.FIT_TEST END AS TEST_TYPE
				, S.WO_Status
				, WOH.Invoiced
				, RSE.Date	AS RSE_DATE
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXAM_PROD.dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_]
			INNER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(CASE	WHEN No_ IN ('1100','00001','00002','00003','00004','00005','00006','00507','00504','00501','00502') THEN 'Hearing' END) AS AUDIO_TEST
							, MAX(CASE	WHEN No_ IN ('1930','1940','00021','00022','00505','00501','00502','00503','00504', '8100') THEN 'Fit' END) AS FIT_TEST
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line] 
					WHERE TYPE IN ('PANEL', 'TEST')
					GROUP BY [Work Order No_]
				) WOL ON WOL.WO_No = WOH.No_
			LEFT OUTER JOIN 
				(
					SELECT	DISTINCT No_ AS OHS_ID
							, [Work Order No_]
							, Date
					FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
					WHERE TYPE = 1
						AND PURPOSE = 'SHIFT'
						--AND No_ <> ''
				) RSE ON RSE.[Work Order No_] = WOH.No_
			LEFT OUTER JOIN  EXAM_PROD.dbo.[Examinetics$Resource] RES ON RES.No_ = RSE.OHS_ID
			LEFT OUTER JOIN #TBL_IMPORTED X ON X.WO_No = RSE.[Work Order No_] COLLATE SQL_Latin1_General_CP1_CI_AS
										AND X.TEST_DATE = RSE.Date
		WHERE WOH.[Service Start Date] >= @PARM_START AND WOH.[Service End Date] <= @PARM_STOP
			AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
			AND X.TEST_DATE IS NULL
		 --AND WOH.No_ = @PARM_EVENTID
	) T
	WHERE T.TEST_TYPE IS NOT NULL
		
--SELECT * FROM #TBL_FINAL WHERE WO_No = @PARM_EVENTID

SELECT	DISTINCT WO_No
		, IMPORTSTATUS
		, ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, AE
		, OHS_ID
		, OHS_NAME
		, SERVICE_TYPE
		, TEST_TYPE
		, WO_STATUS
		, Invoiced
		, SERVICE_START_DATE
		, SERVICE_END_DATE
 		, STUFF(
				(	SELECT ', ' + CONVERT(VARCHAR(10), COALESCE(SERVICE_END_DATE, RSE_DATE), 101)
					FROM #TBL_FINAL
					WHERE OHS_ID = T.OHS_ID 
						AND WO_No = T.WO_No
					ORDER BY COALESCE(SERVICE_END_DATE, RSE_DATE)
					FOR XML PATH('')),1,1,''
				) AS TEST_DATE_LIST
 		, CASE WHEN @PARM_GROUP = 'AE' THEN AE
			WHEN @PARM_GROUP = 'TECH' THEN OHS_NAME END AS GROUP_OPTION
 FROM #TBL_FINAL T 
 --WHERE WO_No = @PARM_EVENTID 
 ORDER BY AE
		, OHS_NAME
		, SERVICE_END_DATE


DROP TABLE #TBL_IMPORTED
DROP TABLE #TBL_FINAL

