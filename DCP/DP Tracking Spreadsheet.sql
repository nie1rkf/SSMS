
DECLARE @PARM_CLIENTID AS VARCHAR(12)
DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME
DECLARE @PARM_TESTS AS INT
DECLARE @PARM_MAIL AS INT
DECLARE @PARM_EVENTID AS VARCHAR(20)
DECLARE @PARM_BATCHID AS VARCHAR(20)
DECLARE @PARM_CLOSED	VARCHAR(20)

--SET @PARM_CLIENTID = '100500'
SET @PARM_START = '1/1/2017'
SET @PARM_STOP = '1/31/2017'
--SET @PARM_TESTS = 1
SET @PARM_MAIL = 1
--SET @PARM_EVENTID = '333393'
--SET @PARM_BATCHID = '410613'
SET @PARM_CLOSED = 'CLOSED'


IF OBJECT_ID('tempdb..#TBL_START') IS NOT NULL
    DROP TABLE #TBL_START

CREATE TABLE #TBL_START
(
	WO_No						VARCHAR(20)
	, BATCH_ID					VARCHAR(20)
	, SERVICE_TYPE				VARCHAR(20)
	, WO_Status					VARCHAR(20)
	, START						DATETIME
	, STOP						DATETIME
	, ORG2_ID					VARCHAR(30)
	, ORG2_NAME					VARCHAR(30)
	, ORG9_NAME					VARCHAR(30)
	, ORG9_CITY					VARCHAR(30)
	, ORG9_STATE				VARCHAR(30)
	, Date_Received_DCP			DATETIME
	, DCP_Owner					VARCHAR(20)
	, Total_Participants		INT
	, Min_Mailroom_Recvd_Date	DATETIME
	, Max_Mailroom_Recvd_Date	DATETIME
	, Mailroom_Recvd_Date		VARCHAR(50)
)

IF OBJECT_ID('tempdb..#TBL_MAIL_EMPLOYEES') IS NOT NULL
    DROP TABLE #TBL_MAIL_EMPLOYEES

CREATE TABLE #TBL_MAIL_EMPLOYEES
(
	EMPLOYEE_ID	VARCHAR(25)
	, TABLE_REF	VARCHAR(128)
	, BATCH_ID	VARCHAR(20)
	, EVENT_ID	VARCHAR(20)
	, MAIL_DATE	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_BATCHES') IS NOT NULL
    DROP TABLE #TBL_BATCHES

CREATE TABLE #TBL_BATCHES
(
	EVENT_ID	VARCHAR(20)
	, BATCH_ID	VARCHAR(20)	
	, TABLE_REF	VARCHAR(128)	
	, MAIL_DATE	DATETIME
)

IF OBJECT_ID('tempdb..#TBL_QC') IS NOT NULL
    DROP TABLE #TBL_QC

CREATE TABLE #TBL_QC
(
	EVENT_ID		VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, TABLE_REF		VARCHAR(128)
	, MAIL_DATE		DATETIME
)

IF OBJECT_ID('tempdb..#TBL_QC_PARTIAL') IS NOT NULL
    DROP TABLE #TBL_QC_PARTIAL

CREATE TABLE #TBL_QC_PARTIAL
(
	EVENT_ID		VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, MAIL_DATE		DATETIME
	, TEST_LIST		VARCHAR(8000)
)

IF OBJECT_ID('tempdb..#TBL_QC_FINAL') IS NOT NULL
    DROP TABLE #TBL_QC_FINAL

CREATE TABLE #TBL_QC_FINAL
(
	EVENT_ID		VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, MAIL_DATE		DATETIME
	, MAIL_PARTIAL	INT
	, TEST_LIST		VARCHAR(8000)
)

----------------------------------------------------------------------------------------------------------------
-- Get all availabe batches within the date ranges + append WO's that have Received Date but no WO in DataPipe
----------------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_START
	SELECT	WO_No
			, BATCH_ID
			, SERVICE_TYPE
			, WO_Status
			, START
			, STOP
			, ORG2_ID
			, ORG2_NAME
			, ORG9_NAME
			, ORG9_CITY
			, ORG9_STATE
			, Date_Received_DCP
			, DCP_Owner
			, Total_Participants
			, MIN_MAILROOM_RECVD_DATE
			, MAX_MAILROOM_RECVD_DATE
			, CASE	WHEN MIN_MAILROOM_RECVD_DATE = MAX_MAILROOM_RECVD_DATE
					THEN CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101)
					ELSE CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101) + ' - ' + CONVERT(VARCHAR(10), MAX_MAILROOM_RECVD_DATE, 101) END AS Mailroom_Recvd_Date
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, B.BATCH_ID
				, WOH.service_type
				, WOH.[Service Start Date]	AS START
				, WOH.[Service End Date]	AS STOP
				, C.[Company No_]	AS ORG2_ID
				, C.[Company Name]	AS ORG2_NAME
				, C.Name			AS ORG9_NAME
				, C.City			AS ORG9_CITY
				, C.County			AS ORG9_STATE
				, COALESCE(B.MMP_Total_Participants, B.Hearing_Total_Participants) AS Total_Participants
				, WMN.MIN_MAILROOM_RECVD_DATE
				, WMX.MAX_MAILROOM_RECVD_DATE
				, B.Date_Received_DCP
				, B.Name_Owner AS DCP_Owner
				, S.WO_Status
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_] 
			INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MIN(received_date) AS MIN_MAILROOM_RECVD_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMN ON WMN.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(received_date) AS MAX_MAILROOM_RECVD_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMX ON WMX.WO_No = WOH.No_
		WHERE WOH.[Service Start Date] >= @PARM_START AND WOH.[Service End Date] <= @PARM_STOP
			AND (B.SOURCE_DETAIL NOT LIKE ('OnClear%') OR B.SOURCE_DETAIL IS NULL)
			AND ((S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED') AND @PARM_CLOSED IS NULL)
				OR (S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') AND @PARM_CLOSED = 'CLOSED'))
	) R
	WHERE (R.ORG2_ID = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
		AND R.ORG2_ID <> '100882' -- OLD NISOURCE - DO NOT USE
--and WO_No = @PARM_EVENTID

--SELECT * FROM #TBL_START -- WHERE WO_No = @PARM_EVENTID

INSERT INTO #TBL_START
	SELECT	WO_No
			, BATCH_ID
			, SERVICE_TYPE
			, WO_Status
			, START
			, STOP
			, ORG2_ID
			, ORG2_NAME
			, ORG9_NAME
			, ORG9_CITY
			, ORG9_STATE
			, NULL AS Date_Received_DCP
			, NULL AS DCP_Owner
			, 0  AS Total_Participants
			, MIN_MAILROOM_RECVD_DATE
			, MAX_MAILROOM_RECVD_DATE
			, CASE	WHEN MIN_MAILROOM_RECVD_DATE = MAX_MAILROOM_RECVD_DATE
					THEN CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101)
					ELSE CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101) + ' - ' + CONVERT(VARCHAR(10), MAX_MAILROOM_RECVD_DATE, 101) END AS Mailroom_Recvd_Date
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, NULL AS BATCH_ID
				, WOH.service_type
				, WOH.[Service Start Date]	AS START
				, WOH.[Service End Date]	AS STOP
				, C.[Company No_]	AS ORG2_ID
				, C.[Company Name]	AS ORG2_NAME
				, C.Name			AS ORG9_NAME
				, C.City			AS ORG9_CITY
				, C.County			AS ORG9_STATE
				, WMN.MIN_MAILROOM_RECVD_DATE
				, WMX.MAX_MAILROOM_RECVD_DATE
				, S.WO_Status
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_] 
			INNER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MIN(received_date) AS MIN_MAILROOM_RECVD_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMN ON WMN.WO_No = WOH.No_
			INNER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(received_date) AS MAX_MAILROOM_RECVD_DATE
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMX ON WMX.WO_No = WOH.No_
		WHERE WOH.[Service Start Date] >= @PARM_START AND WOH.[Service End Date] <= @PARM_STOP
			AND WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT DISTINCT WO_No FROM #TBL_START) 
			AND ((WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED') AND @PARM_CLOSED IS NULL)
				OR (WO_Status IN ('OPEN', 'LOST', 'CANCELLED') AND @PARM_CLOSED = 'CLOSED'))
	) R
	WHERE (R.ORG2_ID = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
		AND R.ORG2_ID <> '100882' -- OLD NISOURCE - DO NOT USE
	
--SELECT * FROM #TBL_START WHERE WO_No = @PARM_EVENTID

--========================================================================================
-- Gather MAIL_DATE
--========================================================================================
IF @PARM_TESTS = 1 OR @PARM_TESTS IS NULL
BEGIN
	INSERT INTO #TBL_MAIL_EMPLOYEES
		SELECT DISTINCT T.EMPLOYEE_ID, 'Hearing'		AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + B.BATCH_ID), MAIL_DATE
		FROM dbo.HEARING T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Hearing'
END

IF @PARM_TESTS = 2 OR @PARM_TESTS IS NULL
BEGIN
	INSERT INTO #TBL_MAIL_EMPLOYEES
		SELECT DISTINCT T.EMPLOYEE_ID, 'CVisit'		AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.CVISIT T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'CVisit'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Blood'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.BLOODSAMPLE T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'BloodSample'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Urine'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.URINESAMPLE T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'UrineSample'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Spiro'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.SPIROMETRY T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Spirometry'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Vision'		AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.VISION T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Vision'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'ECG'			AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.ECG T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'ECG'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'ILOX'			AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.ILOX T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'ILOX'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'XRay'			AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.XRAY T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'XRay'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'RespFit'		AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.RESPFIT T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'RespFit'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Clear'	AS TABLE_REF, T.BATCH_ID, W.WO_No, MAIL_DATE
		FROM dbo.EXM_Clearance T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			INNER JOIN #TBL_START W ON W.BATCH_ID = B.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE (QC.TABLE_REF LIKE '%Clearance')
		--  3/3/2015 - RKF - Don't remember why the below criteria was in place but it eliminated any of the other
		--		 17 different clearance Table Ref from the dbo.EXM_QCRulesLastRun table
			--AND B.SOURCE_TYPE IN ('ONLINE'))
			--OR QC.TABLE_REF = 'RespiratorClearance'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Questionnaire'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.QUESTIONNAIRE T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Questionnaire'
END

 --SELECT * FROM #TBL_MAIL_EMPLOYEES WHERE EVENT_ID = @PARM_EVENTID

INSERT INTO #TBL_BATCHES
	SELECT	EVENT_ID
			, BATCH_ID		
			, TABLE_REF		
			, MAIL_DATE
	FROM
	(
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Hearing' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Hearing_Tests_Expected, 0) > 0
			AND Hearing_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'CVisit' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Clinic_Visit_Tests_Expected, 0) > 0
			AND Clinic_Visit_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Blood' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Blood_Sample_Tests_Expected, 0) > 0
			AND Blood_Sample_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Urine' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Urine_Sample_Tests_Expected, 0) > 0
			AND Urine_Sample_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Spiro' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Spirometry_Tests_Expected, 0) > 0
			AND Spirometry_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Vision' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Vision_Tests_Expected, 0) > 0
			AND Vision_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'ECG' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(ECG_Tests_Expected, 0) > 0
			AND ECG_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'ILOX' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(ILOX_Tests_Expected, 0) > 0
			AND ILOX_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'XRay' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(XRay_Tests_Expected, 0) > 0
			AND XRay_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'RespFit' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(RespFit_Tests_Expected, 0) > 0
			AND RespFit_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Questionnaire' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE (COMPANY_NO = @PARM_CLIENTID OR @PARM_CLIENTID IS NULL)
			AND START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Questionnaire_Tests_Expected, 0) > 0
			AND Questionnaire_Date_QC_Completed IS NULL
	) T

--SELECT * FROM #TBL_BATCHES WHERE EVENT_ID = @PARM_EVENTID

INSERT INTO #TBL_QC 
	SELECT	EVENT_ID		 
			, BATCH_ID		
			, TABLE_REF		
			, MAX(MAIL_DATE) AS MAIL_DATE
	FROM #TBL_MAIL_EMPLOYEES
	WHERE MAIL_DATE IS NOT NULL
	GROUP BY EVENT_ID		 
			, BATCH_ID		
			, TABLE_REF
	
	UNION ALL
	SELECT	DISTINCT EVENT_ID		 
			, BATCH_ID		
			, TABLE_REF		
			, MAIL_DATE
	FROM #TBL_MAIL_EMPLOYEES
	WHERE MAIL_DATE IS NULL

	UNION
	SELECT	EVENT_ID		 
			, BATCH_ID		
			, TABLE_REF		
			, MAIL_DATE
	FROM #TBL_BATCHES

--SELECT * FROM #TBL_QC WHERE EVENT_ID = @PARM_EVENTID

INSERT INTO #TBL_QC_FINAL
	SELECT	EVENT_ID
			, BATCH_ID
			, MAIL_DATE
			, NULL AS MAIL_PARTIAL
			, NULL AS TEST_LIST
	FROM
	(
		SELECT	DISTINCT EVENT_ID
				, BATCH_ID
				, MAX(MAIL_DATE) AS MAIL_DATE
		FROM #TBL_QC T
		WHERE MAIL_DATE IS NOT NULL
		GROUP BY EVENT_ID
				, BATCH_ID
	) F

--SELECT * FROM #TBL_QC_FINAL WHERE EVENT_ID = @PARM_EVENTID

INSERT INTO #TBL_QC_PARTIAL
	SELECT	EVENT_ID
			, BATCH_ID
			, MAIL_DATE
			, TEST_LIST
	FROM
	(
		SELECT	DISTINCT EVENT_ID
				, BATCH_ID
				, MAIL_DATE
				, STUFF(
							(	SELECT ', ' + TABLE_REF
								FROM #TBL_QC 
								WHERE EVENT_ID = T.EVENT_ID
									AND BATCH_ID = T.BATCH_ID
									AND MAIL_DATE IS NULL
								FOR XML PATH('')
							),1,1,''
						) AS TEST_LIST
		FROM #TBL_QC T
		WHERE MAIL_DATE IS NULL
	) F

--SELECT * FROM #TBL_QC_PARTIAL WHERE EVENT_ID = @PARM_EVENTID

UPDATE F
SET F.TEST_LIST = T.TEST_LIST, F.MAIL_PARTIAL  = 1
FROM #TBL_QC_FINAL F
INNER JOIN #TBL_QC_PARTIAL T ON T.EVENT_ID = F.EVENT_ID
							AND T.BATCH_ID = F.BATCH_ID

--SELECT * FROM #TBL_QC_FINAL WHERE EVENT_ID = @PARM_EVENTID

--========================================================================================
-- Main Query
--========================================================================================

SELECT	WO_No
		, BATCH_ID
		, PriorityName
		, BATCH_TYPE
		, WO_Status
		, ORG2_ID
		, ORG2_NAME
		, ORG9_NAME
		, ORG9_CITY
		, ORG9_STATE
		, START
		, STOP
		, Source_Type
		, Source_Detail
		, Min_Mailroom_Recvd_Date
		, Mailroom_Recvd_Date
		, Name_Owner
		, Date_Received_DCP
		, StateID
		, StateName
		, CurrentStateDateTime
		, Hearing_Total_Participants
		, Hearing_Tests_Expected
		, MMP_Total_Participants
		, MMP_Expected_Tests
		, Total_Participants
		, Blood_Samples
		, Clinic_Visit
		, ECG
		, Hearing
		, ILOX
		, Questionnaire
		, RespFit
		, Spirometry
		, Urine_Sample
		, Vision
		, XRay
		, Resp_Clearance
		, Other_Clearance
		, Blood_Sample_Date_QC_Completed
		, Clinic_Visit_Date_QC_Completed
		, ECG_Date_QC_Completed
		, Hearing_Date_QC_Completed
		, ILOX_Date_QC_Completed
		, Questionnaire_Date_QC_Completed
		, RespFit_Date_QC_Completed
		, Spirometry_Date_QC_Completed
		, Urine_Sample_Date_QC_Completed
		, Vision_Date_QC_Completed
		, XRay_Date_QC_Completed
		, Hearing_Name_Preformed
		, Hearing_Name_Reviewer
		, Hearing_Date_Reviewed
		, Hearing_Date_Mailed
		, T_MAILDATE
		, MAIL_DATE
		, MAIL_PARTIAL	
		, TEST_LIST
		, AUDIO_FIELD_TO_MAILROOM_DAYS		
		, AUDIO_MAILROOM_TO_DCP_DAYS
		, AUDIO_DCP_TO_QC_DAYS
		, AUDIO_QC_TO_MAILED_DAYS
		, MMP_FIELD_TO_MAILROOM_DAYS
		, MMP_MAILROOM_TO_DCP_DAYS
		, MMP_DCP_TO_QC_DAYS
		, MMP_QC_TO_MAILED_DAYS
		, COMMENTS
FROM
(
	SELECT	W.WO_No
			, W.BATCH_ID
			, FLW.PriorityName
			, CASE WHEN B.Description = 'Automated Unit Audio Import' THEN 'A' ELSE 'M' END AS BATCH_TYPE
			, W.WO_Status
			, B.COMPANY_NO AS ORG2_ID
			, W.ORG2_NAME
			, W.ORG9_NAME
			, W.ORG9_CITY
			, W.ORG9_STATE
			, W.START
			, W.STOP
			, B.Source_Type
			, B.Source_Detail
			, W.Min_Mailroom_Recvd_Date
			, W.Max_Mailroom_Recvd_Date
			, W.Mailroom_Recvd_Date
			, COALESCE(W.DCP_Owner, FLW.UserRoleName) AS Name_Owner
			, W.Date_Received_DCP
			, FLW.StateID
			, FLW.StateName
			, FLW.CurrentStateDateTime
			, COALESCE(B.Hearing_Total_Participants, 0) AS Hearing_Total_Participants
			, COALESCE(B.MMP_Total_Participants, 0) AS MMP_Total_Participants
			, COALESCE(B.MMP_Total_Participants, B.Hearing_Total_Participants) AS Total_Participants  -- Per Linda
			, COALESCE(Hearing_Tests_Expected, 0 ) AS Hearing_Tests_Expected
			, COALESCE(Blood_Sample_Tests_Expected, 0 ) + COALESCE(Clinic_Visit_Tests_Expected, 0 )		+ COALESCE(ECG_Tests_Expected, 0 ) +
				COALESCE(ILOX_Tests_Expected, 0 )		+ COALESCE(Questionnaire_Tests_Expected, 0 )	+ COALESCE(RespFit_Tests_Expected, 0 ) +
				COALESCE(Spirometry_Tests_Expected, 0 ) + COALESCE(Urine_Sample_Tests_Expected, 0 )		+ COALESCE(Vision_Tests_Expected, 0 ) +
				COALESCE(XRay_Tests_Expected, 0 )		+ COALESCE(Resp_Clearance_Tests_Expected, 0 )	+ COALESCE(Other_Clearance_Tests_Expected, 0 ) AS MMP_Expected_Tests

			, COALESCE(Blood_Sample_Tests_Expected, 0) AS Blood_Samples
			, COALESCE(Clinic_Visit_Tests_Expected, 0) AS Clinic_Visit
			, COALESCE(ECG_Tests_Expected, 0) AS ECG
			, COALESCE(Hearing_Tests_Expected, 0) AS Hearing
			, COALESCE(ILOX_Tests_Expected, 0) AS ILOX
			, COALESCE(Questionnaire_Tests_Expected, 0) AS Questionnaire
			, COALESCE(RespFit_Tests_Expected, 0) AS RespFit
			, COALESCE(Spirometry_Tests_Expected, 0) AS Spirometry
			, COALESCE(Urine_Sample_Tests_Expected, 0) AS Urine_Sample
			, COALESCE(Vision_Tests_Expected, 0) AS Vision
			, COALESCE(XRay_Tests_Expected, 0) AS XRay
			, COALESCE(Resp_Clearance_Tests_Expected, 0) AS Resp_Clearance
			, COALESCE(Other_Clearance_Tests_Expected, 0) AS Other_Clearance
			, B.Blood_Sample_Date_QC_Completed
			, B.Clinic_Visit_Date_QC_Completed
			, B.ECG_Date_QC_Completed
			, B.Hearing_Date_QC_Completed
			, B.ILOX_Date_QC_Completed
			, B.Questionnaire_Date_QC_Completed
			, B.RespFit_Date_QC_Completed
			, B.Spirometry_Date_QC_Completed
			, B.Urine_Sample_Date_QC_Completed
			, B.Vision_Date_QC_Completed
			, B.XRay_Date_QC_Completed
			, COALESCE(B.Hearing_Name_Importer, B.Hearing_Name_Keyer) AS Hearing_Name_Preformed
			, B.Hearing_Name_Reviewer
			, B.Hearing_Date_Reviewed
			, B.Hearing_Date_Mailed
			, T.MAIL_DATE AS T_MAILDATE
			, COALESCE(T.MAIL_DATE, B.Hearing_Date_Mailed, B.Hearing_Date_Reviewed) AS MAIL_DATE
			, MAIL_PARTIAL	
			, TEST_LIST		
			, CASE	WHEN COALESCE(B.Hearing_Total_Participants, 0) > 0 
					THEN DATEDIFF(d, B.STOP, CASE	WHEN W.Min_Mailroom_Recvd_Date IS NOT NULL THEN W.Min_Mailroom_Recvd_Date
													WHEN W.Min_Mailroom_Recvd_Date IS NULL AND W.Date_Received_DCP IS NOT NULL THEN W.Date_Received_DCP
													WHEN W.Min_Mailroom_Recvd_Date IS NULL AND W.Date_Received_DCP IS NULL AND COALESCE(B.Hearing_Date_Mailed, B.Hearing_Date_Reviewed, T.MAIL_DATE) IS NOT NULL THEN COALESCE(B.Hearing_Date_Mailed, B.Hearing_Date_Reviewed, T.MAIL_DATE)
													ELSE GETDATE() END)
					ELSE 0 END AS AUDIO_FIELD_TO_MAILROOM_DAYS
			, CASE	WHEN COALESCE(B.Hearing_Total_Participants, 0) > 0 
					THEN DATEDIFF(d, COALESCE(W.Min_Mailroom_Recvd_Date, B.STOP)
									, CASE	WHEN W.Date_Received_DCP IS NULL AND COALESCE(B.Hearing_Date_Mailed, B.Hearing_Date_Reviewed, T.MAIL_DATE) IS NOT NULL THEN COALESCE(B.Hearing_Date_Mailed, B.Hearing_Date_Reviewed, T.MAIL_DATE)
											ELSE  COALESCE(W.Date_Received_DCP, GETDATE()) END) 
					ELSE 0 END AS AUDIO_MAILROOM_TO_DCP_DAYS
			, CASE	WHEN COALESCE(B.Hearing_Total_Participants, 0) > 0 
					THEN DATEDIFF(d, COALESCE(W.Date_Received_DCP, B.STOP), COALESCE(B.Hearing_Date_QC_Completed, GETDATE()))
					ELSE 0 END AS AUDIO_DCP_TO_QC_DAYS
			, CASE	WHEN COALESCE(B.Hearing_Total_Participants, 0) > 0
					THEN DATEDIFF(d, B.Hearing_Date_QC_Completed,  COALESCE(B.Hearing_Date_Mailed, B.Hearing_Date_Reviewed, GETDATE()))
					ELSE 0 END AS AUDIO_QC_TO_MAILED_DAYS

			, CASE	WHEN COALESCE(B.MMP_Total_Participants, 0) + COALESCE(B.Hearing_Total_Participants, 0) = 0 OR COALESCE(B.MMP_Total_Participants, 0)> 0
					THEN DATEDIFF(d, B.STOP, CASE	WHEN W.Min_Mailroom_Recvd_Date IS NOT NULL THEN W.Min_Mailroom_Recvd_Date
													WHEN W.Min_Mailroom_Recvd_Date IS NULL AND W.Date_Received_DCP IS NOT NULL THEN W.Date_Received_DCP
													WHEN W.Date_Received_DCP IS NULL AND T.MAIL_DATE IS NOT NULL THEN T.MAIL_DATE
													ELSE GETDATE() END)
					ELSE 0 END AS MMP_FIELD_TO_MAILROOM_DAYS
			, CASE	WHEN COALESCE(B.MMP_Total_Participants, 0) + COALESCE(B.Hearing_Total_Participants, 0) = 0 OR COALESCE(B.MMP_Total_Participants, 0)> 0
					THEN DATEDIFF(d, COALESCE(W.Min_Mailroom_Recvd_Date, B.STOP)
									, CASE	WHEN W.Date_Received_DCP IS NULL AND T.MAIL_DATE IS NOT NULL THEN T.MAIL_DATE 
											ELSE COALESCE(W.Date_Received_DCP, GETDATE())	 END)
					ELSE 0 END AS MMP_MAILROOM_TO_DCP_DAYS
			, CASE	WHEN COALESCE(B.MMP_Total_Participants, 0) + COALESCE(B.Hearing_Total_Participants, 0) = 0 OR COALESCE(B.MMP_Total_Participants, 0)> 0
					THEN DATEDIFF(d, COALESCE(W.Date_Received_DCP, B.STOP), COALESCE(B.Blood_Sample_Date_QC_Completed, B.Clinic_Visit_Date_QC_Completed, B.ECG_Date_QC_Completed, B.ILOX_Date_QC_Completed, B.Questionnaire_Date_QC_Completed, B.RespFit_Date_QC_Completed, B.Spirometry_Date_QC_Completed, B.Urine_Sample_Date_QC_Completed, B.Vision_Date_QC_Completed, B.XRay_Date_QC_Completed, GETDATE()))
					ELSE 0 END AS MMP_DCP_TO_QC_DAYS
			, CASE	WHEN COALESCE(B.MMP_Total_Participants, 0) + COALESCE(B.Hearing_Total_Participants, 0) = 0 OR COALESCE(B.MMP_Total_Participants, 0)> 0
					THEN 
					CASE WHEN MAIL_PARTIAL = 1 
						 THEN DATEDIFF(d, COALESCE(B.Blood_Sample_Date_QC_Completed, B.Clinic_Visit_Date_QC_Completed, B.ECG_Date_QC_Completed, B.ILOX_Date_QC_Completed, B.Questionnaire_Date_QC_Completed, B.RespFit_Date_QC_Completed, B.Spirometry_Date_QC_Completed, B.Urine_Sample_Date_QC_Completed, B.Vision_Date_QC_Completed, B.XRay_Date_QC_Completed, W.Date_Received_DCP, B.STOP),  GETDATE()) 
						 ELSE DATEDIFF(d, COALESCE(B.Blood_Sample_Date_QC_Completed, B.Clinic_Visit_Date_QC_Completed, B.ECG_Date_QC_Completed, B.ILOX_Date_QC_Completed, B.Questionnaire_Date_QC_Completed, B.RespFit_Date_QC_Completed, B.Spirometry_Date_QC_Completed, B.Urine_Sample_Date_QC_Completed, B.Vision_Date_QC_Completed, B.XRay_Date_QC_Completed, W.Date_Received_DCP, B.STOP),  COALESCE(T.MAIL_DATE, GETDATE())) END
						 ELSE 0 END AS MMP_QC_TO_MAILED_DAYS
			, CASE WHEN Hearing_Comments IS NULL AND Multiphasic_Comments IS NULL THEN ''
				WHEN Hearing_Comments IS NULL AND Multiphasic_Comments IS NOT NULL THEN Multiphasic_Comments
				WHEN Hearing_Comments IS NOT NULL AND Multiphasic_Comments IS NULL THEN Hearing_Comments
				WHEN Hearing_Comments IS NOT NULL AND Multiphasic_Comments IS NOT NULL THEN 'ADP: ' + Hearing_Comments + CHAR(10) + CHAR(13) + 'MMP: ' + Multiphasic_Comments END AS COMMENTS
	FROM dbo.BATCH B
		INNER JOIN #TBL_START W ON W.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN #TBL_QC_FINAL T ON T.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN	
			(
				SELECT	Batch_ID
						, PriorityName
						, UserRoleName
						, StateID
						, StateName
						, CurrentStateDateTime
				FROM 
				(
					SELECT	E.Batch_ID
							, P.[Name] AS PriorityName
							, UA.DisplayName AS UserRoleName
							, BS.ID AS StateID
							, BS.Name AS StateName
							, S.CreatedDateTime AS CurrentStateDateTime
						FROM dbo.EXMFLW_Entities E
							LEFT OUTER JOIN	
								(
									SELECT	EntityID
											, OwnerUserAccountID
									FROM
									(
										SELECT	ROW_NUMBER() OVER (PARTITION BY EntityID ORDER BY OwnerDateTime DESC) AS CurrentOwner
												, EntityID
												, OwnerUserAccountID
										FROM dbo.EXMFLW_EntityOwnershipHistory
									) X
									WHERE X.CurrentOwner = 1
								) O ON O.EntityID = E.ID

							LEFT OUTER JOIN	
								(
									SELECT	EntityID
											, CurrentFlowStateID
											, CreatedDateTime
									FROM
									(
										SELECT	EntityID
												, CurrentFlowStateID
												, CreatedDateTime
												, ROW_NUMBER() OVER (PARTITION BY EntityID ORDER BY CreatedDateTime DESC) AS CurrentState
										FROM dbo.EXMFLW_EntityStateHistory
									) Y
									WHERE Y.CurrentState = 1
								) S ON S.EntityID = E.ID 
							LEFT JOIN dbo.EXMFLW_EntityPriorities P ON E.[PriorityID] = P.ID
							LEFT JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
							LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = O.OwnerUserAccountID
						WHERE E.Table_Ref = 'BATCH'
					) X
			) FLW ON FLW.Batch_ID = B.BATCH_ID
) T
WHERE (@PARM_TESTS IS NULL
		OR (@PARM_TESTS = 1 AND Hearing_Total_Participants > 0) 
		OR (@PARM_TESTS = 2 AND (MMP_Total_Participants > 0 OR MMP_Total_Participants + Hearing_Total_Participants = 0)))
	AND ((1 IN (@PARM_MAIL)	AND StateID = 2)										-- Batches with "Pending Initial Assignment (DCP)" as the Hydra State
		OR (2 IN (@PARM_MAIL) AND MAIL_DATE IS NULL)								-- Batches with no Mail Dates
		OR (3 IN (@PARM_MAIL) AND MAIL_DATE IS NOT NULL AND MAIL_PARTIAL = 1)		-- Batches with Partial Mail Dates
		OR (4 IN (@PARM_MAIL) AND MAIL_DATE IS NOT NULL AND MAIL_PARTIAL IS NULL))	-- Batches with Completed Mail Dates
--AND WO_No = @PARM_EVENTID
--AND SOURCE_TYPE = 'ONLINE'
--AND Name_Owner = 'chotchkiss'
ORDER BY WO_No