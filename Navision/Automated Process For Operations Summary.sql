DECLARE @PARM_EVENTID VARCHAR(20)
SET @PARM_EVENTID = '294052'

-- XM_Import_Data
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME


SET @PARM_START = '8/18/2013'
-- SET @PARM_START = DATEADD(d, DATEPART(dw, GETDATE()) - 14, GETDATE())
SET @PARM_STOP = CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(hh, -48, GETDATE()), 101))

DECLARE @TBL_TEST_CTS TABLE
(
	IMPORTDATE				DATETIME
	, LASTIMPORTDATE		DATETIME
	, WO_No					VARCHAR(20)
	, IMPORTSTATUS			VARCHAR(25)
	, ORG2_ID				VARCHAR(12)
	, BATCH_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, Total_Participants	INT
	, Total_Tests			INT
)

DECLARE @TBL_FINAL TABLE
(
	OHS_ID					VARCHAR(25)
	, OHS_NAME				VARCHAR(30)
	, WO_No					VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, ORG2_ID				VARCHAR(12)
	, ImportStatus			VARCHAR(25)
	, SERVICE_TYPE			VARCHAR(25)
	, ImportDate			DATETIME
	, TEST_DATE				DATETIME
	, Total_Participants	INT
	, Total_Tests			INT
	, LAG_DAYS				INT
)

-----------------------------------------------------------------------
-- Insert all processed WO's and lag times
-----------------------------------------------------------------------
INSERT INTO @TBL_TEST_CTS
	SELECT	CONVERT(VARCHAR(10), I.LastImportDate, 101) AS ImportDate
			, I.LastImportDate
			, I.WorkOrder AS WO_No
			, I.ImportStatus
			, H.BATCH_ID
			, H.ORG2_ID
			, H.TEST_DATE	
			, COUNT(DISTINCT H.EMPLOYEE_ID) AS Total_Participants
			, COUNT(H.EMPLOYEE_ID) AS Total_Tests
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.HEARING H ON H.BATCH_ID = I.BatchId
	WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	GROUP BY I.LastImportDate
			, I.WorkOrder
			, I.ImportStatus
			, H.BATCH_ID
			, H.ORG2_ID
			, H.TEST_DATE	
 
-- SELECT * FROM @TBL_TEST_CTS WHERE WO_No = @PARM_EVENTID

INSERT INTO @TBL_FINAL
	SELECT	RES.No_ AS OHS_ID
			, RES.Name AS OHS_NAME
			, H.WO_No
			, H.BATCH_ID
			, H.ORG2_ID
			, H.IMPORTSTATUS
			, WOH.service_type AS SERVICE_TYPE
			, H.IMPORTDATE
			, H.TEST_DATE
			, H.Total_Participants
			, H.Total_Tests
			, DATEDIFF(d, H.TEST_DATE, CONVERT(DATETIME, CONVERT(VARCHAR(10), H.LASTIMPORTDATE, 101))) AS LAG_DAYS
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN 
			(
				SELECT	DISTINCT No_ AS OHS_ID
						, [Work Order No_] AS WO_No
						, Date
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
				WHERE TYPE = 1
					AND  PURPOSE = 'SHIFT'
					AND No_ <> ''
			) RSE ON RSE.WO_No = WOH.No_
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Resource] RES ON RES.No_ = RSE.OHS_ID 
		INNER JOIN @TBL_TEST_CTS H ON H.WO_No = RSE.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
									AND H.TEST_DATE = RSE.Date 

INSERT INTO @TBL_FINAL
	SELECT	CASE WHEN RES.No_ IS NULL THEN '100000' ELSE RES.No_ END AS OHS_ID
			, CASE WHEN RES.Name IS NULL THEN 'Not Assigned' ELSE RES.Name END AS OHS_NAME
			, WOH.No_ AS WO_No
			, NULL AS BATCH_ID
			, O.COMPANY AS ORG2_ID
			, 'Not Sent' AS ImportStatus
			, WOH.service_type AS SERVICE_TYPE
			, NULL AS ImportDate
			, NULL AS TEST_DATE
			, 0 AS Total_Participants
			, 0 AS Total_Tests
			, DATEDIFF(d, WOH.[Service Start Date], GETDATE()) AS LAG_DAYS
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		LEFT OUTER JOIN 
			(
				SELECT	DISTINCT No_ AS OHS_ID
						, [Work Order No_] AS WO_No
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
				WHERE TYPE = 1
					AND PURPOSE = 'SHIFT'
					AND No_ <> ''
			) RSE ON RSE.WO_No = WOH.No_
		LEFT OUTER JOIN  EXAM_PROD.dbo.[Examinetics$Resource] RES ON RES.No_ = RSE.OHS_ID
		LEFT OUTER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE (WOH.[Service Start Date] >= '8/18/2013' AND WOH.[Service End Date] <= @PARM_STOP) --AND WOH.[Service End Date] <> ('1/1/1753')))
		AND B.WO_No IS NULL
		AND WOH.Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.Cancelled <> 1
		AND WOH.service_type IN ('AUDIO')

-- SELECT * FROM @TBL_FINAL WHERE WO_No = @PARM_EVENTID 

-----------------------------------------------------------------------
--  Additional code for creating test that have not been uploaded within a testing date range
-----------------------------------------------------------------------

DECLARE @TBL_DATES TABLE
(
	WO_No					VARCHAR(20)
	, SERVICE_START_DATE	DATETIME
	, SERVICE_END_DATE		DATETIME
	, TEST_DAYS				INT
	, CT_DAYS_UPLOADED		INT
)

DECLARE @TBL_TESTS_DATES TABLE
(
	WO_No					VARCHAR(20)
	, WO_TEST_DATE			DATETIME
)

INSERT INTO @TBL_DATES
	SELECT	DISTINCT WOH.No_ AS WO_No
			, WOH.[Service Start Date] AS SERVICE_START_DATE
			, WOH.[Service End Date] AS SERVICE_END_DATE
			, DATEDIFF(d, WOH.[Service Start Date], CASE WHEN WOH.[Service End Date] > @PARM_STOP THEN @PARM_STOP - 1 ELSE WOH.[Service End Date] END) + 1 AS TEST_DAYS
			, COUNT(I.WorkOrder) AS CT_DAYS_UPLOADED
	FROM dbo.EXM_FDI_Import I
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = I.WorkOrder COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
		AND I.ImportStatus IN ('Processed')
		AND I.BatchId IS NOT NULL
		AND WOH.Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.Cancelled <> 1
		AND WOH.service_type IN ('AUDIO')
	GROUP BY WOH.No_
			, WOH.[Service Start Date]
			, WOH.[Service End Date]
--			, DATEDIFF(d, WOH.[Service Start Date], CASE WHEN WOH.[Service End Date] > @PARM_STOP - 1 THEN @PARM_STOP ELSE WOH.[Service End Date] END)

--SELECT * FROM @TBL_DATES WHERE WO_No = @PARM_EVENTID

DELETE 
FROM @TBL_DATES 
WHERE TEST_DAYS = CT_DAYS_UPLOADED
	OR TEST_DAYS < CT_DAYS_UPLOADED

DECLARE @CT INT
DECLARE @WO_No VARCHAR(20)
DECLARE @TEST_DAYS INT
DECLARE @LOOPING INT

SET @CT = (SELECT COUNT(WO_No) AS CT FROM @TBL_DATES)

WHILE @CT > 0
BEGIN	
	SET @WO_No = (SELECT TOP 1 WO_No FROM @TBL_DATES)
	SET @TEST_DAYS = (SELECT TEST_DAYS FROM (SELECT DISTINCT WO_No, TEST_DAYS FROM @TBL_DATES) T WHERE WO_No = @WO_No)
	
	SET @LOOPING = 0
	WHILE @TEST_DAYS > @LOOPING
	BEGIN
		INSERT INTO @TBL_TESTS_DATES
			SELECT	WO_No				
					, DATEADD(D, @LOOPING, SERVICE_START_DATE) AS WO_TEST_DATE
			FROM 
			(
				SELECT	DISTINCT WO_No				
						, SERVICE_START_DATE
						, SERVICE_END_DATE	
				FROM @TBL_DATES
			) T
			WHERE WO_No = @WO_No
 		
		SET @LOOPING = @LOOPING + 1
	END

	DELETE FROM @TBL_DATES WHERE WO_No = @WO_No
	SET @CT = (SELECT COUNT(WO_No) AS CT FROM @TBL_DATES)
END

-- SELECT * FROM @TBL_TESTS_DATES WHERE WO_No = @PARM_EVENTID

INSERT INTO @TBL_FINAL
	SELECT	RES.No_ AS OHS_ID
			, RES.Name AS OHS_NAME
			, WOH.No_ AS WO_No
			, F.BATCH_ID
			, O.COMPANY AS ORG2_ID
			, 'Not Sent' AS ImportStatus
			, WOH.service_type AS SERVICE_TYPE
			, F.ImportDate
			, T.WO_TEST_DATE
			, COALESCE(F.Total_Participants, 0) AS Total_Participants
			, COALESCE(F.Total_Tests, 0) AS Total_Tests
			, DATEDIFF(d, WOH.[Service Start Date], GETDATE()) AS LAG_DAYS
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN 
			(
				SELECT	DISTINCT No_ AS OHS_ID
						, [Work Order No_] AS WO_No
						, Date
				FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
				WHERE TYPE = 1
					AND  PURPOSE = 'SHIFT'
					AND No_ <> ''
			) RSE ON RSE.WO_No = WOH.No_
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Resource] RES ON RES.No_ = RSE.OHS_ID
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN @TBL_TESTS_DATES T ON T.WO_No = RSE.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
										AND T.WO_TEST_DATE = RSE.Date
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT WO_No
						, BATCH_ID
						, ORG2_ID
						, ImportDate
						, TEST_DATE
						, Total_Participants
						, Total_Tests
						, LAG_DAYS
				FROM @TBL_FINAL
				WHERE ImportDate IS NOT NULL
			) F ON F.WO_No = T.WO_No
				AND F.TEST_DATE = T.WO_TEST_DATE
	WHERE T.WO_TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND F.BATCH_ID IS NULL

--select * from @TBL_FINAL WHERE WO_No = @PARM_EVENTID

UPDATE F
SET IMPORTDATE = R.IMPORTDATE
	, BATCH_ID = R.BATCH_ID
	, IMPORTSTATUS = 'Mailed'
	, Total_Participants = R.Total_Participants
	, Total_Tests = R.Total_Tests
	, LAG_DAYS = R.LAG_DAYS
--select *
FROM @TBL_FINAL F
	INNER JOIN
		(
			SELECT	H.ORG2_ID
					, H.TEST_DATE
					, CONVERT(VARCHAR(10), COALESCE(B.Date_Received_DCP, B.Hearing_Date_Keyed, B.Hearing_Date_Imported, B.Hearing_Date_QC_Completed, GETDATE()), 101) AS IMPORTDATE
					, COALESCE(B.Date_Received_DCP, B.Hearing_Date_Keyed, B.Hearing_Date_Imported, B.Hearing_Date_QC_Completed, GETDATE()) AS LASTIMPORTDATE
					, H.BATCH_ID
					, COUNT(DISTINCT H.EMPLOYEE_ID) AS Total_Participants
					, COUNT(H.EMPLOYEE_ID) AS Total_Tests
					, DATEDIFF(d, H.TEST_DATE, CONVERT(DATETIME, CONVERT(VARCHAR(10), COALESCE(B.Date_Received_DCP, B.Hearing_Date_Keyed, B.Hearing_Date_Imported, B.Hearing_Date_QC_Completed, GETDATE()), 101))) AS LAG_DAYS
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN @TBL_FINAL T ON T.ORG2_ID = H.ORG2_ID
										AND T.TEST_DATE = H.TEST_DATE
										AND T.BATCH_ID IS NULL
			GROUP BY H.ORG2_ID
					, COALESCE(B.Date_Received_DCP, B.Hearing_Date_Keyed, B.Hearing_Date_Imported, B.Hearing_Date_QC_Completed, GETDATE())
					, H.BATCH_ID
					, H.TEST_DATE
		) R ON R.ORG2_ID = F.ORG2_ID
			AND R.TEST_DATE = F.TEST_DATE
			AND F.BATCH_ID IS NULL

--select * from @TBL_FINAL WHERE IMPORTSTATUS = 'Mailed'

SELECT	OHS_ID
		, OHS_NAME
		, SERVICE_TYPE
		, IMPORTSTATUS
		, COUNT(IMPORTSTATUS) AS IMPORTSTATUS_CT
		, SUM(Total_Participants) AS Total_Participants
		, SUM(Total_Tests) AS Total_Tests
		, AVG(CASE WHEN LAG_DAYS  < 0 THEN CONVERT(DEC(6,2), 0) ELSE CONVERT(DEC(6,2), LAG_DAYS) END) AS LAG_DAYS
FROM @TBL_FINAL
GROUP BY OHS_ID
		, OHS_NAME
		, SERVICE_TYPE
		, IMPORTSTATUS
ORDER BY OHS_NAME

