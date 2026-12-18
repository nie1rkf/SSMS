
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

--SET @PARM_EVENTID	= '422673'
SET @PARM_START		= '1/1/2018'
SET @PARM_STOP		= '10/10/2018'

--=====================================================================================================================================
--	Marked Confined Space Not Clearance Level A
--=====================================================================================================================================
/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CONFINED'))
DROP TABLE #TBL_CONFINED;

CREATE TABLE #TBL_CONFINED
(
	PANEL_No			VARCHAR(2)
	, PANEL_DESCRIPTION	VARCHAR(50)
)

INSERT INTO #TBL_CONFINED
VALUES
  ('A', 'Confined')
, ('B', 'Standard Resp')
, ('C', 'Hex Chrome Standard')
, ('D', 'Hex Chrome Confined')
, ('E', 'Upgrade to Confined')
, ('F', 'Upgrade to Standard Resp')
, ('G', 'New/Renewal Hex Chrome')
, ('H', 'New/Renewal Hex Chrome Confined')
, ('I', 'New/Renewal Standard Resp')
, ('J', 'New/Renewal Confined Space')
, ('K', 'Audio Only - Quick Base Unknown')

SELECT	P.EMPLOYEE_ID
		, P.SECOND_ID
		, P.LAST_NAME
		, P.FIRST_NAME
		, P.ORG9_ID
		, O9.ORG_NAME
		, T.PANEL_No
		, A.PANEL_DESCRIPTION
		, T.WO_No
		, WOH.[Primary Unit No_] AS UNIT_No
		, T.LOG_TEST_DATE AS TEST_DATE
		, DATEDIFF(MONTH, C.Test_Date + C.Test_Time, T.LOG_TEST_DATE) AS CLEARANCE_MONTHS_CERTIFICATION
		, CLT.Title AS Target_Clearance_Level
		, CL.Title AS Clearance_Level
FROM dbo.PERSONNEL P
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
	INNER JOIN  [FRAMAURO\DELTA].DataPipe_PROD.dbo.SWA_DialyLogs T 
			INNER JOIN dbo.#TBL_CONFINED A ON A.PANEL_No = T.PANEL_No
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.WO_No COLLATE Latin1_General_100_CI_AS
		ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
	LEFT OUTER JOIN dbo.EXM_Clearance C
	INNER JOIN dbo.EXM_ClearanceLevels CLT ON CLT.Review_Category_ID = C.Review_Category_ID
										AND CLT.Level_ID = C.Target_Minimum_Level_ID
	INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
										AND CL.Level_ID = C.Level_ID
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, Review_Category_ID
						, MAX(Test_Date + Test_Time) AS MAX_TestDateTime
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY EMPLOYEE_ID
						, Review_Category_ID
			) M ON M.Employee_ID = C.Employee_ID
				AND M.MAX_TestDateTime = C.Test_Date + C.Test_Time
				AND M.Review_Category_ID = C.Review_Category_ID			
			ON C.Employee_ID = P.EMPLOYEE_ID
				AND C.Level_ID <> 4
WHERE ((WOH.No_ = @PARM_EVENTID OR @PARM_EVENTID IS NULL)
	AND (T.LOG_TEST_DATE BETWEEN @PARM_START AND @PARM_STOP OR (@PARM_START IS NULL AND @PARM_STOP IS NULL)))
	AND T.PANEL_No IN ('A', 'D', 'E', 'H', 'J')
	AND (C.Level_ID <> 4 OR DATEDIFF(MONTH, C.Test_Date + C.Test_Time, T.LOG_TEST_DATE) <= 36)
ORDER BY O9.ORG_NAME
		, P.LAST_NAME
		, P.FIRST_NAME
*/
--=====================================================================================================================================
--	Vitals And PFT Not Clearance Level A
--=====================================================================================================================================

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CVISIT'))
DROP TABLE #TBL_CVISIT;

CREATE TABLE #TBL_CVISIT
(
	EMPLOYEE_ID	VARCHAR(25)
	, WO_No		VARCHAR(20)
	, TEST_DATE	DATETIME
	, CVISIT	VARCHAR(5)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PFT'))
DROP TABLE #TBL_PFT;

CREATE TABLE #TBL_PFT
(
	EMPLOYEE_ID	VARCHAR(25)
	, WO_No		VARCHAR(20)
	, TEST_DATE	DATETIME
	, PFT		VARCHAR(5)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CLEARANCE'))
DROP TABLE #TBL_CLEARANCE;

CREATE TABLE #TBL_CLEARANCE
(
	EMPLOYEE_ID			VARCHAR(25)
	, TEST_DATE			DATETIME
	, Date_Completed	DATETIME
	, Target_Clearance_Level	VARCHAR(100)
	, Clearance_Level	VARCHAR(100)
)

INSERT INTO #TBL_CVISIT
	SELECT	A.EMPLOYEE_ID
			, B.WO_No
			, A.VISIT_DATE AS TEST_DATE
			, 'Yes' AS CVISIT
	FROM dbo.CVISIT A
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, MAX(VISIT_DATE + VISIT_TIME) AS MAX_TestDateTime
				FROM dbo.CVISIT
				GROUP BY EMPLOYEE_ID
			) M ON M.EMPLOYEE_ID = A.EMPLOYEE_ID
				AND M.MAX_TestDateTime = A.VISIT_DATE + A.VISIT_TIME
	WHERE A.ORG2_ID = '111225'
		AND YEAR(A.VISIT_DATE) = YEAR(GETDATE())

--SELECT * FROM #TBL_CVISIT

INSERT INTO #TBL_PFT
	SELECT	A.EMPLOYEE_ID
			, B.WO_No
			, A.TEST_DATE
			, 'Yes' AS PFT
	FROM dbo.SPIROMETRY A
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.BATCH_ID
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, MAX(TEST_DATE + TEST_TIME) AS MAX_TestDateTime
				FROM dbo.SPIROMETRY
				GROUP BY EMPLOYEE_ID
			) M ON M.EMPLOYEE_ID = A.EMPLOYEE_ID
				AND M.MAX_TestDateTime = A.TEST_DATE + A.TEST_TIME
	WHERE ORG2_ID = '111225'
		AND YEAR(A.TEST_DATE) = YEAR(GETDATE())

--SELECT * FROM #TBL_PFT

INSERT INTO #TBL_CLEARANCE
	SELECT	A.EMPLOYEE_ID
			, A.TEST_DATE
			, A.Date_Completed
			, CLT.Title AS Target_Clearance_Level
			, CASE WHEN A.Level_ID = 8 THEN 'Admin Def' ELSE CL.Title END AS Clearance_Level
	FROM dbo.EXM_Clearance A
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, Review_Category_ID
						, MAX(Test_Date + Test_Time) AS MAX_TestDateTime
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY EMPLOYEE_ID
						, Review_Category_ID
			) M ON M.Employee_ID = A.Employee_ID
				AND M.MAX_TestDateTime = A.Test_Date + A.Test_Time
				AND M.Review_Category_ID = A.Review_Category_ID
		INNER JOIN dbo.EXM_ClearanceLevels CLT ON CLT.Review_Category_ID = A.Review_Category_ID
											AND CLT.Level_ID = A.Target_Minimum_Level_ID
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = A.Review_Category_ID
											AND CL.Level_ID = A.Level_ID
	WHERE A.ORG2_ID = '111225'
		--AND DATEDIFF(MONTH, A.Test_Date + A.Test_Time, GETDATE()) <= 36
		AND A.Level_ID <> 4

SELECT	P.EMPLOYEE_ID
		, P.SECOND_ID	AS SECOND_ID
		, P.LAST_NAME
		, P.FIRST_NAME
		, O9.ORG_NAME
		, CV.WO_No
		, CV.CVISIT	
		, CV.TEST_DATE	AS CV_TEST_DATE
		, S.PFT
		, S.TEST_DATE	AS PFT_TEST_DATE
		, C.Target_Clearance_Level
		, C.Clearance_Level
		, C.TEST_DATE	AS CLR_TEST_DATE
		, DATEDIFF(MONTH, C.TEST_DATE, COALESCE(CV.TEST_DATE, S.TEST_DATE)) AS CLR_MONTHS
FROM dbo.PERSONNEL P
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
	INNER JOIN #TBL_CVISIT CV ON CV.EMPLOYEE_ID = P.EMPLOYEE_ID
	INNER JOIN #TBL_PFT S ON S.EMPLOYEE_ID = P.EMPLOYEE_ID
	INNER JOIN #TBL_CLEARANCE C ON C.EMPLOYEE_ID = P.EMPLOYEE_ID
WHERE (CV.WO_No = @PARM_EVENTID OR S.WO_No = @PARM_EVENTID)
	OR (CV.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		OR S.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		OR (@PARM_START IS NULL AND @PARM_STOP IS NULL))
ORDER BY O9.ORG_NAME
		, P.LAST_NAME
		, P.FIRST_NAME