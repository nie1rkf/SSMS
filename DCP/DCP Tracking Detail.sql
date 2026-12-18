--select * from batch where wo_no = '286461'

DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_START = '7/1/2017'
SET @PARM_STOP = '9/1/2016'

DECLARE @TBL_BATCH TABLE
(
	PK						INT
	, CATEGORY				VARCHAR(10)
	, WO_No					VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, NAME					VARCHAR(30)
	, CITY					VARCHAR(30)
	, STATE					VARCHAR(30)
	, SOURCE_TYPE			VARCHAR(20)
	, SOURCE				VARCHAR(100)
	, FIRST_TEST_DATE		DATETIME
	, LAST_TEST_DATE		DATETIME
	, Name_Owner			VARCHAR(20)
	, Date_Received_DCP		DATETIME
	, Total_Participants	INT
)

DECLARE @TBL_NAVISION TABLE
(	
	PK						INT
	, CATEGORY				VARCHAR(10)
	, WO_No					VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, NAME					VARCHAR(30)
	, CITY					VARCHAR(30)
	, STATE					VARCHAR(30)
	, SOURCE_TYPE			VARCHAR(20)
	, SOURCE				VARCHAR(100)
	, FIRST_TEST_DATE		DATETIME
	, LAST_TEST_DATE		DATETIME
	, Name_Owner			VARCHAR(20)
	, Date_Received_DCP		DATETIME
	, Total_Participants	INT
)

INSERT INTO @TBL_BATCH
	SELECT	1 AS PK
			, CASE WHEN MMP_Total_Participants > 0 AND  Hearing_Total_Participants > 0 THEN 'Audio/MMP'
				WHEN Hearing_Total_Participants > 0 THEN 'Audio' 
				WHEN MMP_Total_Participants > 0 THEN 'MMP' END AS CATEGORY
			, COALESCE(WO_No, 'B' + BATCH_ID) AS WO_No
			, BATCH_ID AS DP_BATCH_ID
			, C.Name AS NAME
			, C.City AS CITY
			, C.County AS STATE
			, B.Source_Type AS DP_SOURCE_TYPE
			, Source_Detail AS SOURCE
			, START AS FIRST_TEST_DATE
			, STOP AS LAST_TEST_DATE
			, CASE WHEN Name_Owner IS NULL THEN 'Not Assigned' ELSE Name_Owner END AS Name_Owner
			, Date_Received_DCP
			, B.MMP_Total_Participants AS Total_Participants
	FROM dbo.BATCH B
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_CI_AS
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_] 
	WHERE STOP BETWEEN @PARM_START AND @PARM_STOP
		AND B.MMP_Total_Participants > 0

--SELECT * FROM @TBL_BATCH where Name_Owner = 'FBohannon'

INSERT INTO @TBL_NAVISION
	SELECT	2 AS PK
			, 'MMP' AS CATEGORY
			, WOH.No_ AS WO_No
			, BATCH_NO AS BATCH_ID
			, C.Name AS NAME
			, C.City AS CITY
			, C.County AS STATE
			, BH.Source_Type AS SOURCE_TYPE
			, BH.Source AS SOURCE
			, first_test_date AS FIRST_TEST_DATE
			, last_test_date AS LAST_TEST_DATE
			, CASE WHEN mmp_owner = '' THEN 'Not Assigned' ELSE mmp_owner END AS Name_Owner
			, xm_dpreceived_date AS Date_Received_DCP
			, BH.MMP_Total_Participants AS Total_Participants
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$batch_header] BH ON BH.workorder_no = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_] 
	WHERE first_test_date > = @PARM_START AND last_test_date <= @PARM_STOP
		AND BH.MMP_Total_Participants > 0

INSERT INTO @TBL_NAVISION
	SELECT	2 AS PK
			, 'Audio' AS CATEGORY
			, WOH.No_ AS WO_No
			, BATCH_NO AS BATCH_ID
			, C.Name AS NAME
			, C.City AS CITY
			, C.County AS STATE
			, BH.Source_Type AS SOURCE_TYPE
			, BH.Source AS SOURCE
			, first_test_date AS FIRST_TEST_DATE
			, last_test_date AS LAST_TEST_DATE
			, CASE WHEN mmp_owner = '' THEN 'Not Assigned' ELSE mmp_owner END AS Name_Owner
			, xm_dpreceived_date AS Date_Received_DCP
			, BH.xm_total_tests AS Total_Participants
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$batch_header] BH ON BH.workorder_no = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_] 
	WHERE first_test_date > = @PARM_START AND last_test_date <= @PARM_STOP
		AND BH.xm_total_tests > 0


-- SELECT * FROM @TBL_NAVISION

SELECT * 
FROM @TBL_BATCH 
UNION ALL
SELECT * 
FROM @TBL_NAVISION 
--WHERE WO_No = '250466'
ORDER BY PK, Name_Owner, WO_No

