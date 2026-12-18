DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_MAIL		INT
DECLARE @PARM_EVENTID	VARCHAR(20)
DECLARE @PARM_BATCHID	VARCHAR(20)
DECLARE @PARM_CLOSED	VARCHAR(20)
DECLARE @PARM_DCPName	VARCHAR(20)

SET @PARM_START = '5/1/2021'
SET @PARM_STOP = '5/31/2021' --DATEADD(MONTH, 6, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
--SET @PARM_MAIL = 1
--SET @PARM_EVENTID = '441376'
--SET @PARM_BATCHID = '4308101'
SET @PARM_CLOSED = 'CLOSED'
SET @PARM_DCPName	= 'ALYSON.DOWNING'

IF OBJECT_ID('tempdb..#TBL_START') IS NOT NULL
    DROP TABLE #TBL_START

CREATE TABLE #TBL_START
(
	WO_No					VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, Source_Type			VARCHAR(20)
	, Source_Detail			VARCHAR(100)
	, Service_Type			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, Service_Date			DATETIME
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Batch_Start_Date		DATETIME
	, Batch_End_Date		DATETIME
	, ORG2_ID				VARCHAR(30)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_NAME				VARCHAR(50)
	, ORG9_CITY				VARCHAR(30)
	, ORG9_STATE			VARCHAR(30)
	, Date_Received_DCP		DATETIME
	, DCP_Owner				VARCHAR(20)
	, Total_Participants	INT
	, MMP_Participants		INT
	, Hearing_Participants	INT
	, Hearing_Tests			INT
	, Hearing_Tests_Keyed	INT
	, Hearing_Tests_Import	INT
	, Hearing_Date_Mailed	DATETIME
	, Hearing_Date_Reviewed	DATETIME
	, Hearing_Comments		VARCHAR(500)
	, Multiphasic_Comments	VARCHAR(500)
)

IF OBJECT_ID('tempdb..#TBL_QC_DATES') IS NOT NULL
    DROP TABLE #TBL_QC_DATES

CREATE TABLE #TBL_QC_DATES
(
	BATCH_ID	VARCHAR(20)
	, QC_DATE	DATETIME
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

IF OBJECT_ID('tempdb..#TBL_SORTING') IS NOT NULL
    DROP TABLE #TBL_SORTING

CREATE TABLE #TBL_SORTING
(
	BS_ID	INT
	, GROUPBY	INT
	, SORT_ID	INT
	, BS_Name	VARCHAR(100)
)

INSERT INTO #TBL_SORTING
	SELECT	ID AS ID
			, 1 AS GROUPBY
			, ROW_NUMBER() OVER (ORDER BY ID DESC) AS SORT_ID
			, Name AS BS_Name
	FROM dbo.EXMFLW_BaseStates
	WHERE ID IN (2, 3, 75, 4, 36, 5, 6, 7, 8, 9, 10, 11, 12, 13, 38, 14, 39, 17, 41, 76, 64, 65, 16, 37)
	ORDER BY ID

INSERT INTO #TBL_SORTING
		(BS_ID, GROUPBY, SORT_ID, BS_Name)
	VALUES	  (33, 0, 11, 'Completed')
			, (28, 0, 12, 'Pending Mailing (Mailroom)')
			, (80, 0, 13, 'Mailing Started (Mailroom)')
			, (29, 0, 14, 'Mailing Date Entered (Mailroom)')
			, (30, 0, 15, 'Shipment Preparation Complete')
			, (31, 0, 16, 'Pending Shipment to Client')
			, (66, 0, 20, 'Pending QAQC Review')
			, (78, 0, 21, 'Review Started (QAQC)')
			, (69, 0, 22, 'Counts Reconcilled to Navision (QAQC)')
			, (68, 0, 23, 'Verification of Report Counts Completed (QAQC)')
			, (67, 0, 24, 'Preparation of Reports for Mailing Completed (QAQC)')
			, (18, 0, 25, 'Routed to DCP Mail Coordinator')
			, (73, 0, 26, 'Assigned for Reprocessing (QAQC)')
			, (24, 0, 30, 'Pending Initial Assignment (Clearance Review)')
			, (25, 0, 31, 'Initially Assigned (Clearance Review)')
			, (77, 0, 32, 'Review Started (Clearance Review)')
			, (26, 0, 33, 'Clearance Review Completed')
			, (40, 0, 34, 'Routed to Production Scheduler (Clearance Review)')
			, (27, 0, 35, 'Clearance Reports Generated')
			, (42, 0, 36, 'Routed to Batch Owner (Clearance Review)')
			, (19, 0, 40, 'Pending Initial Assignment (Audio Review)')
			, (20, 0, 41, 'Initially Assigned (Audio Review)')
			, (79, 0, 42, 'Review Started (Audio Review)')
			, (21, 0, 43, 'Audiology Review Completed')
			, (22, 0, 44, 'Mailing Date Entered (Audio Review)')
			, (23, 0, 45, 'Counts Reconcilled to Navision (Audio Review)')

----------------------------------------------------------------------------------------------------------------
-- Get all availabe batches within the date ranges + append WO's that have Received Date but no WO in DataPipe
----------------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_START
	SELECT	WOH.No_						AS WO_No														
			, B.BATCH_ID				AS BATCH_ID
			, B.Source_Type				AS Source_Type
			, B.Source_Detail			AS Source_Detail
			, WOH.service_type			AS SERVICE_TYPE
			, S.WO_Status				AS WO_Status
			, S.Service_Date			AS Service_Date
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, B.Start					AS Batch_Start_Date	
			, B.Stop					AS Batch_End_Date	
			, C.[Company No_]			AS ORG2_ID
			, C.[Company Name]			AS ORG2_NAME
			, C.Name					AS ORG9_NAME
			, C.City					AS ORG9_CITY
			, C.County					AS ORG9_STATE
			, B.Date_Received_DCP		AS Date_Received_DCP
			, B.Name_Owner				AS DCP_Owner
			, COALESCE(B.MMP_Total_Participants, B.Hearing_Total_Participants, 0) AS Total_Participants
			, COALESCE(B.MMP_Total_Participants, 0)	AS MMP_Participants
			, COALESCE(B.Hearing_Total_Participants, 0) AS Hearing_Participants
			, COALESCE(B.Hearing_Tests_Expected, 0) AS Hearing_Tests
			, B.Hearing_Tests_Keyed
			, B.Hearing_Tests_Imported
			, B.Hearing_Date_Mailed
			, B.Hearing_Date_Reviewed
			, B.Hearing_Comments
			, B.Multiphasic_Comments
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN
			(
				SELECT	DISTINCT [Work Order No_] AS WO_No
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				WHERE No_ <> '5034'
			) WOL ON WOL.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer C ON C.No_ = WOH.[Customer No_] 
		INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE S.Service_Start_Date BETWEEN @PARM_START AND @PARM_STOP
		AND (B.SOURCE_DETAIL NOT LIKE ('OnClear%') OR B.SOURCE_DETAIL IS NULL)
		AND ((COALESCE(B.Hearing_Total_Participants, B.Hearing_Tests_Expected, B.Hearing_Tests_Keyed, B.Hearing_Tests_Imported, 0) > 0 
				AND (B.Hearing_Date_QC_Completed IS NULL OR CONVERT(DATE, B.Hearing_Date_QC_Completed) = CONVERT(DATE, GETDATE())))
			OR COALESCE(B.Hearing_Total_Participants, B.Hearing_Tests_Expected, B.Hearing_Tests_Keyed, B.Hearing_Tests_Imported, 0) = 0)
		AND ((WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED') AND @PARM_CLOSED IS NULL)
			OR (WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED') AND @PARM_CLOSED = 'CLOSED'))
		AND C.[Company No_] <> '100882' -- OLD NISOURCE - DO NOT USE
--and WOH.No_	 = @PARM_EVENTID

--SELECT * FROM #TBL_START  WHERE WO_No = '530085'

INSERT INTO #TBL_QC_DATES
	SELECT	BATCH_ID
			, MAX(QC_DATE) AS QC_DATE
	FROM
	(
		SELECT	T.BATCH_ID
				, B.Blood_Sample_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.Blood_Sample_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.Clinic_Visit_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.Clinic_Visit_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.ECG_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.ECG_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.ILOX_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.ILOX_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.RespFit_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.RespFit_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.Spirometry_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.Spirometry_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.Urine_Sample_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.Urine_Sample_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.Vision_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.Vision_Date_QC_Completed IS NOT NULL

		UNION ALL
		SELECT	T.BATCH_ID
				, B.XRay_Date_QC_Completed AS QC_DATE
		FROM #TBL_START T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		WHERE B.XRay_Date_QC_Completed IS NOT NULL
	) X
	GROUP BY BATCH_ID

--	SELECT * FROM #TBL_QC_DATES

--========================================================================================
-- Gather MAIL_DATE
--========================================================================================
INSERT INTO #TBL_MAIL_EMPLOYEES
	SELECT DISTINCT T.EMPLOYEE_ID, 'Hearing' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.HEARING T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'Hearing'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'CVisit'	AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.CVISIT T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'CVisit'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'Blood'	AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.BLOODSAMPLE T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'BloodSample'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'Urine' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.URINESAMPLE T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'UrineSample'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'Spiro' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.SPIROMETRY T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'Spirometry'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'Vision'	AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.VISION T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'Vision'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'ECG' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.ECG T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'ECG'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'ILOX' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.ILOX T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'ILOX'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'XRay' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.XRAY T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'XRay'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'RespFit' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.RESPFIT T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'RespFit'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'Questionnaire' AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.QUESTIONNAIRE T
		INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE QC.TABLE_REF = 'Questionnaire'

	UNION ALL
	SELECT DISTINCT T.EMPLOYEE_ID, 'Clear'	AS TABLE_REF, T.BATCH_ID, COALESCE(B.WO_No, 'B' + B.BATCH_ID), MAIL_DATE
	FROM dbo.EXM_Clearance T
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
		INNER JOIN #TBL_START W ON W.BATCH_ID = B.BATCH_ID
		LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND QC.EVENT_ID = B.WO_No
												AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
	WHERE (QC.TABLE_REF LIKE '%Clearance')
	--  3/3/2015 - RKF - Don't remember why the below criteria was in place but it eliminated any of the other
	--					 17 different clearance Table Ref from the dbo.EXM_QCRulesLastRun table
		--AND B.SOURCE_TYPE IN ('ONLINE'))
		--OR QC.TABLE_REF = 'RespiratorClearance'

 --SELECT * FROM #TBL_MAIL_EMPLOYEES  WHERE EVENT_ID = @PARM_EVENTID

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
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Hearing_Tests_Expected, 0) > 0
			AND Hearing_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'CVisit' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Clinic_Visit_Tests_Expected, 0) > 0
			AND Clinic_Visit_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Blood' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Blood_Sample_Tests_Expected, 0) > 0
			AND Blood_Sample_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Urine' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Urine_Sample_Tests_Expected, 0) > 0
			AND Urine_Sample_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Spiro' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Spirometry_Tests_Expected, 0) > 0
			AND Spirometry_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'Vision' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(Vision_Tests_Expected, 0) > 0
			AND Vision_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'ECG' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(ECG_Tests_Expected, 0) > 0
			AND ECG_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'ILOX' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(ILOX_Tests_Expected, 0) > 0
			AND ILOX_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'XRay' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(XRay_Tests_Expected, 0) > 0
			AND XRay_Date_QC_Completed IS NULL

		UNION ALL
		SELECT	WO_No AS EVENT_ID
				, BATCH_ID		
				, 'RespFit' AS TABLE_REF		
				, NULL AS MAIL_DATE
		FROM dbo.BATCH
		WHERE START >= @PARM_START AND STOP <= @PARM_STOP
			AND COALESCE(RespFit_Tests_Expected, 0) > 0
			AND RespFit_Date_QC_Completed IS NULL
	) T

--SELECT * FROM #TBL_BATCHES  WHERE EVENT_ID = @PARM_EVENTID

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

--SELECT * FROM #TBL_QC_FINAL  WHERE EVENT_ID = @PARM_EVENTID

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
SET F.TEST_LIST = T.TEST_LIST
	, F.MAIL_PARTIAL  = 1
FROM #TBL_QC_FINAL F
INNER JOIN #TBL_QC_PARTIAL T ON T.EVENT_ID = F.EVENT_ID
							AND T.BATCH_ID = F.BATCH_ID

--SELECT * FROM #TBL_QC_FINAL WHERE EVENT_ID = @PARM_EVENTID

--========================================================================================
-- Main Query
--========================================================================================
SELECT	WO_No
		, BATCH_ID
		, PriorityID
		, PriorityName
		, ORG2_NAME
		, ORG9_CITY
		, ORG9_STATE
		, Service_Start_Date
		, Service_End_Date
		, Service_Type
		, Batch_Start_Date	
		, Batch_End_Date	
		, Source_Type
		, Source_Detail
		, Name_Owner
		, Date_Received_DCP
		, BaseStateID
		, StateName
		, StateName_Sort
		--, SORT_ID
		, CurrentStateDateTime
		, Total_Participants
		, MMP_Participants
		, CASE WHEN DCP_Segment_Group = 1 THEN MMP_Participants ELSE 0 END AS MMP_Participants_Count
		, Hearing_Participants
		, Hearing_Tests
		, Hearing_Tests_Keyed
		, CASE WHEN DCP_Segment_Group = 1 AND (Hearing_Tests_Import IS NULL OR Hearing_Tests_Import = 0) 
				THEN COALESCE(Hearing_Tests_Keyed, Hearing_Tests) ELSE 0 END AS Hearing_Tests_Keyed_Count
		, Hearing_Tests_Import
		, CASE WHEN DCP_Segment_Group = 1 AND Hearing_Tests_Import > 0 THEN 1 ELSE 0 END AS Hearing_Tests_Import_Count
		, QC_DATE
		, MAIL_DATE
		, MAIL_PARTIAL	
		, TEST_LIST
		, COMMENTS
		, DCP_Segment_Group
FROM
(
	SELECT	W.WO_No
			, W.BATCH_ID
			, FLW.PriorityID
			, P.[Name] AS PriorityName
			, W.ORG2_NAME
			, W.ORG9_CITY
			, W.ORG9_STATE
			, W.Service_Start_Date
			, W.Service_End_Date
			, W.Service_Type
			, W.Batch_Start_Date	
			, W.Batch_End_Date	
			, W.Source_Type
			, W.Source_Detail
			-- Pending QAQC Review goes to the QAQC process (ZACH.KIRMSE at this time)
			, CASE WHEN FLW.CurrentBaseStateID = 66 THEN 'ZACH.KIRMSE' ELSE COALESCE(W.DCP_Owner, UA.SAMAccountName) END AS Name_Owner
			, W.Date_Received_DCP
			, FLW.CurrentBaseStateID AS BaseStateID
			, BS.Name AS StateName
			, BS.State_Comparison_Weight AS StateName_Sort
			, SORT.SORT_ID
			, FLW.CurrentFlowStateDateTime AS CurrentStateDateTime
			, W.Total_Participants
			, W.MMP_Participants
			, W.Hearing_Participants
			, W.Hearing_Tests
			, W.Hearing_Tests_Keyed
			, W.Hearing_Tests_Import
			, Q.QC_DATE
			, COALESCE(T.MAIL_DATE, W.Hearing_Date_Mailed, W.Hearing_Date_Reviewed) AS MAIL_DATE
			, T.MAIL_PARTIAL	
			, T.TEST_LIST		
			, CASE	WHEN W.Hearing_Comments IS NULL		AND W.Multiphasic_Comments IS NULL		THEN ''
					WHEN W.Hearing_Comments IS NULL		AND W.Multiphasic_Comments IS NOT NULL	THEN Multiphasic_Comments
					WHEN W.Hearing_Comments IS NOT NULL AND W.Multiphasic_Comments IS NULL		THEN Hearing_Comments
					WHEN W.Hearing_Comments IS NOT NULL AND W.Multiphasic_Comments IS NOT NULL	THEN 'ADP: ' + W.Hearing_Comments + CHAR(10) + CHAR(13) + 'MMP: ' + W.Multiphasic_Comments END AS COMMENTS
			, SORT.GROUPBY AS DCP_Segment_Group
	FROM #TBL_START W
		LEFT OUTER JOIN #TBL_QC_FINAL T ON T.BATCH_ID = W.BATCH_ID
		LEFT OUTER JOIN #TBL_QC_DATES Q ON Q.BATCH_ID = W.BATCH_ID
		LEFT OUTER JOIN	dbo.EXMFLW_Entities FLW 
				INNER JOIN dbo.EXMFLW_EntityPriorities P ON P.ID = FLW.[PriorityID]
				INNER JOIN dbo.EXMFLW_BaseStates BS 
						INNER JOIN #TBL_SORTING SORT ON SORT.BS_ID = BS.ID
					ON BS.ID = FLW.CurrentBaseStateID
				INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = FLW.CurrentOwnerID
			ON FLW.Batch_ID = W.BATCH_ID
				AND FLW.Table_Ref = 'BATCH'
) T
--where Name_Owner = 'Helene.Taylor'
--AND (MAIL_DATE IS NULL
--OR (MAIL_DATE IS NOT NULL AND MAIL_PARTIAL = 1))
--AND BaseStateID IN (28, 33)
where WO_No = '558981'
order by BATCH_ID
--WHERE (((1 IN (@PARM_MAIL)															-- All Batches regardless of Mail Date
--		OR (2 IN (@PARM_MAIL) AND MAIL_DATE IS NULL)								-- Batches with no Mail Dates
--		OR (3 IN (@PARM_MAIL) AND MAIL_DATE IS NOT NULL AND MAIL_PARTIAL = 1)		-- Batches with Partial Mail Dates
--		OR (4 IN (@PARM_MAIL) AND MAIL_DATE IS NOT NULL AND MAIL_PARTIAL IS NULL))	-- Batches with Completed Mail Dates
--		AND Name_Owner NOT IN ('cbloyer', 'cford', 'dbachman', 'DCPMgmtTeam', 'Tthompson', 'cpalmer'))
--	OR (5 IN (@PARM_MAIL) AND BaseStateID = 2										-- Batches that have "Pending Initial Assignment"
--			AND Service_Type NOT IN ('DATASVCS', 'PROSVCS', 'OTHER', 'NESS')
--			AND Name_Owner NOT IN ('cbloyer', 'cford', 'dbachman', 'Tthompson', 'cpalmer')))
--	AND (@PARM_DCPName = 'ALL' OR Name_Owner = @PARM_DCPName)
ORDER BY Name_Owner
		, DCP_Segment_Group
		, PriorityID
		, Batch_Start_Date
