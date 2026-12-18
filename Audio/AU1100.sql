
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_REVIEWDATE	INT

SET @PARM_START		= '1/1/2021'
SET @PARM_STOP		= '12/31/2021'
SET @PARM_REVIEWDATE	= 1


IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	WO_No				VARCHAR(20)
	, BATCH_ID			VARCHAR(20)
	, TEST_CT			INT
	, IMPORTED_KEYED	VARCHAR(5)
	, BATCH_START_DATE	DATETIME
	, DCP_RECVD_DATE	DATETIME
	, KEYED_DATE		DATETIME
	, REVIEW_DATE		DATETIME
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	WO_No					VARCHAR(20)
	, TEST_DATE				DATETIME
	, BATCH_ID				VARCHAR(20)
	, WO_OWNER				VARCHAR(65)
	, ORG2_ID				VARCHAR(20)
	, ORG2_NAME				VARCHAR(30)
	, ORG9_ID				VARCHAR(20)
	, ORG9_NAME				VARCHAR(30)
	, TEST_CT				INT
	, IMPORTED_KEYED		VARCHAR(5)
	, BATCH_START_DATE		DATETIME
	, DCP_RECVD_DATE		DATETIME
	, KEYED_DATE			DATETIME
	, REVIEW_DATE			DATETIME
	, FUTURE_TEST_DATE		DATETIME
	, PREV_TEST_DATE		DATETIME
)

INSERT INTO #TBL_TEMP
	SELECT	COALESCE(B.WO_No, 'B' + B.BATCH_ID)						AS WO_No
			, B.BATCH_ID											AS BATCH_ID
			, COALESCE(H.TEST_CT, B.Hearing_Tests_Expected)			AS TEST_CT
			, CASE WHEN B.Hearing_Tests_Imported > 0 THEN 'I'
					WHEN B.Hearing_Tests_Keyed > 0 THEN 'K' END		AS IMPORTED_KEYED
			, B.Start												AS BATCH_START_DATE
			, B.Date_Received_DCP									AS DCP_RECVD_DATE
			, B.Hearing_Date_Keyed									AS KEYED_DATE
			, B.Hearing_Date_Reviewed								AS REVIEW_DATE
	FROM dbo.BATCH B
		LEFT OUTER JOIN
			(
				SELECT	BATCH_ID
						, COUNT(*) AS TEST_CT
				FROM dbo.HEARING 
				GROUP BY BATCH_ID
			) H ON H.BATCH_ID = B.BATCH_ID
	WHERE B.Historical = 1
		AND B.Start BETWEEN @PARM_START AND @PARM_STOP
		AND ((B.Hearing_Date_Reviewed IS NULL AND @PARM_REVIEWDATE = 0)
			OR @PARM_REVIEWDATE = 1)
	
-- SELECT * FROM #TBL_TEMP WHERE WO_No = '420230'

INSERT INTO #TBL_FINAL
	SELECT	T.WO_No									AS WO_No
			, WOH.[Service End Date]				AS TEST_DATE
			, T.BATCH_ID							AS BATCH_ID
			, WOH.[Account Administrator]			AS WO_OWNER
			, O9.[Company No_]						AS ORG2_ID
			, O9.[Company Name]						AS ORG2_NAME
			, O9.No_								AS ORG9_ID
			, O9.Name								AS ORG9_NAME
			, T.TEST_CT								AS TEST_CT
			, T.IMPORTED_KEYED						AS IMPORTED_KEYED
			, T.BATCH_START_DATE					AS BATCH_START_DATE
			, T.DCP_RECVD_DATE						AS DCP_RECVD_DATE	
			, T.KEYED_DATE							AS KEYED_DATE		
			, T.REVIEW_DATE							AS REVIEW_DATE
			, (	SELECT TOP 1 [Service Start Date] 
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] 
				WHERE [Customer No_] = O9.No_
					AND [Service End Date] >= WOH.[Service End Date]
					AND service_type IN ('AUDIO', 'MMP', 'XRAY')
				ORDER BY [Service Start Date]) AS FUTURE_TEST_DATE
			, (	SELECT TOP 1 [Service Start Date] 
				FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] 
				WHERE [Customer No_] = O9.No_
					AND [Service End Date] < WOH.[Service End Date]
					AND service_type IN ('AUDIO', 'MMP', 'XRAY')
				ORDER BY [Service Start Date] DESC) AS PREV_TEST_DATE
	FROM #TBL_TEMP T
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact O9 ON O9.No_ = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
	where O9.[Company No_] = '112128'
SELECT * 
		, COALESCE(FUTURE_TEST_DATE, PREV_TEST_DATE) AS RECENT_NEXT_TEST_DATE
FROM #TBL_FINAL 
ORDER BY WO_No
