DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_BATCHID		VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_CATEGORY		INT

SET @PARM_CLIENTID = '102457'
--SET @PARM_FACILITYID = '238378'
SET @PARM_ONE_FACILITY = '9999'
--SET @PARM_EVENTID = '344172'
--SET @PARM_BATCHID = '416157'
SET @PARM_START = '1/1/2022'
SET @PARM_STOP = '12/31/2025'
SET @PARM_CATEGORY = 0

IF OBJECT_ID('tempdb..#TBL_EVENTID') IS NOT NULL
    DROP TABLE #TBL_EVENTID

CREATE TABLE #TBL_EVENTID
(
	EMPLOYEE_ID	VARCHAR(25)
	, EVENT_ID	VARCHAR(20)
	, BATCH_ID	VARCHAR(20)
	, TEST_DATE	DATETIME
	, TEST		VARCHAR(5)
)

IF OBJECT_ID('tempdb..#TBL_BATCHID') IS NOT NULL
    DROP TABLE #TBL_BATCHID

CREATE TABLE #TBL_BATCHID
(
	EMPLOYEE_ID	VARCHAR(25)
	, EVENT_ID	VARCHAR(20)
	, BATCH_ID	VARCHAR(20)
	, TEST_DATE	DATETIME
	, TEST		VARCHAR(5)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID	VARCHAR(25)
	, EVENT_ID	VARCHAR(20)
	, BATCH_ID	VARCHAR(20)
	, TEST_DATE	DATETIME
	, TEST		VARCHAR(5)
)

IF OBJECT_ID('tempdb..#TBL_FinalReport') IS NOT NULL
    DROP TABLE #TBL_FinalReport

CREATE TABLE #TBL_FinalReport
(
	EMPLOYEE_ID					VARCHAR(25)
	, LNF_NAME					VARCHAR(255)
	, USE_ID					VARCHAR(25)
	, USE_ID_VALUE				VARCHAR(25)
	, ORG2_ID					VARCHAR(12)
	, ORG2_NAME					VARCHAR(50)
	, ORG9_ID					VARCHAR(12)
	, ORG9_NAME					VARCHAR(50)
	, WO_No						VARCHAR(20)
	, BATCH_ID					VARCHAR(20)
	, ITEMTYPE					VARCHAR(50)
	, TESTDATETIME				DATETIME
	, C_Date_Completed			DATETIME
	, MRF_Date_Completed		DATETIME
	, ServiceDateTime			DATETIME
	, FitTestType				VARCHAR(50)
	, FitPassFail				VARCHAR(255)
	, FitResults				VARCHAR(255)
	, Level_ID					INT
	, ClearanceLevelTitle		VARCHAR(100)
	, ClearancePriorToFitTest	VARCHAR(120)
)

--	1.	Identify all exams (Event_ID/Employee_ID combinations) that have data that meets the selection criteria
IF @PARM_EVENTID IS NOT NULL
BEGIN
	IF @PARM_CATEGORY <> 2 -- 0 OR 1 for EXM_Clearance
	BEGIN
		INSERT INTO #TBL_EVENTID
			SELECT	C.EMPLOYEE_ID
					, COALESCE(WO_No, 'B' + C.BATCH_ID) AS EVENT_ID
					, C.BATCH_ID
					, C.TEST_DATE
					, 'C' AS TEST
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
			WHERE P.ORG2_ID = @PARM_CLIENTID
				AND (WO_No = @PARM_EVENTID OR (LEFT(@PARM_EVENTID, 1) = 'B' AND C.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', '')))
				AND	Review_Category_ID = 2
	END
	IF @PARM_CATEGORY <> 1 -- 0 OR 2 for RespFit
	BEGIN
		INSERT INTO #TBL_EVENTID
			SELECT	R.EMPLOYEE_ID
					, COALESCE(WO_No, 'B' + R.BATCH_ID) AS EVENT_ID
					, R.BATCH_ID
					, R.START_DATE AS TEST_DATE
					, 'R' AS TEST
			FROM dbo.RespFit R
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.Employee_ID
			WHERE P.ORG2_ID = @PARM_CLIENTID
				AND (WO_No = @PARM_EVENTID OR (LEFT(@PARM_EVENTID, 1) = 'B' AND R.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', '')))
	END

	IF @PARM_BATCHID IS NOT NULL
	BEGIN
		INSERT INTO #TBL_BATCHID
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST
			FROM #TBL_EVENTID
			WHERE BATCH_ID = @PARM_BATCHID
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_BATCHID
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST
			FROM #TBL_EVENTID
	END
	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST
			FROM #TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST
			FROM #TBL_BATCHID
	END
END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	IF @PARM_CATEGORY <> 2 -- 0 OR 1 for EXM_Clearance
	BEGIN
		INSERT INTO #TBL_BATCHID
			SELECT	C.EMPLOYEE_ID
					, COALESCE(WO_No, 'B' + C.BATCH_ID) AS EVENT_ID
					, C.BATCH_ID
					, C.TEST_DATE
					, 'C' AS TEST
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
			WHERE P.ORG2_ID = @PARM_CLIENTID
				AND C.BATCH_ID = @PARM_BATCHID
				AND	Review_Category_ID = 2
	END
	IF @PARM_CATEGORY <> 1 -- 0 OR 2 for RespFit
	BEGIN
		INSERT INTO #TBL_BATCHID
			SELECT	R.EMPLOYEE_ID
					, COALESCE(WO_No, 'B' + R.BATCH_ID) AS EVENT_ID
					, R.BATCH_ID
					, R.START_DATE AS TEST_DATE
					, 'R' AS TEST
			FROM dbo.RespFit R
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.Employee_ID
			WHERE P.ORG2_ID = @PARM_CLIENTID
				AND R.BATCH_ID = @PARM_BATCHID
	END

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST
			FROM #TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST
			FROM #TBL_BATCHID
	END
END
ELSE
BEGIN
	IF @PARM_CATEGORY <> 2 -- 0 OR 1 for EXM_Clearance
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST
			FROM
			(
				SELECT	C.EMPLOYEE_ID
						, ROW_NUMBER() OVER (PARTITION BY C.EMPLOYEE_ID ORDER BY TEST_DATE + TEST_TIME DESC) AS ROWNO
						, COALESCE(WO_No, 'B' + C.BATCH_ID) AS EVENT_ID
						, C.BATCH_ID
						, C.TEST_DATE
						, 'C' AS TEST
				FROM dbo.EXM_Clearance C
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
				WHERE P.ORG2_ID = @PARM_CLIENTID
					AND C.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
					AND	Review_Category_ID = 2
			) C1
			WHERE ROWNO = 1
	END
	IF @PARM_CATEGORY <> 1 -- 0 OR 2 for RespFit
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	R.EMPLOYEE_ID
					, COALESCE(WO_No, 'B' + R.BATCH_ID) AS EVENT_ID
					, R.BATCH_ID
					, R.START_DATE AS TEST_DATE
					, 'R' AS TEST
			FROM dbo.RespFit R
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.Employee_ID
			WHERE P.ORG2_ID = @PARM_CLIENTID
				AND R.START_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
END

--SELECT * FROM #TBL_EVENTID
--SELECT * FROM #TBL_BATCHID
--SELECT * FROM #TBL_FINAL WHERE Employee_ID = '14500581'

--	1.	Collect all the clearance results for the candidate exams
INSERT INTO #TBL_FinalReport
	SELECT	C.EMPLOYEE_ID				AS EMPLOYEE_ID
			, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, CASE WHEN O2.USE_ID = 'EID' THEN 'Employee ID' ELSE O2.USE_ID END USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID	
				WHEN O2.USE_ID = 'GID' THEN  SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE C.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.ORG2_ID					AS ORG2_ID		
			, O2.ORG_NAME				AS ORG2_NAME				
			, P.ORG9_ID					AS ORG9_ID
			, O9.ORG_NAME				AS ORG9_NAME
			, E.EVENT_ID				AS WO_No
			, C.BATCH_ID				AS BATCH_ID	
			, CASE WHEN C.Level_ID = 8 THEN 'No Clearance' ELSE 'Clearance' END AS ItemType
			, C.TEST_DATE + C.TEST_TIME AS TestDateTime
			, C.Date_Completed			AS C_Date_Completed		
			, MRF.Date_Completed		AS MRF_Date_Completed	
			, CASE	WHEN C.Status IN ('NEW','INIT', 'RULES','PLHCP','PHYS') OR C.Status IS NULL 
				THEN C.Test_Date + C.Test_Time
				ELSE MRF.Date_Completed END AS Service_DateTime
			, NULL			AS FitTestType			
			, NULL			AS FitPassFail			
			, NULL			AS FitResults
			, C.Level_ID		AS Level_ID	
			, CS.MODIFIED_STATUS AS ClearanceLevelTitle
			, NULL			AS ClearancePriorToFitTest
		FROM dbo.EXM_Clearance C
			LEFT OUTER JOIN dbo.vw_EXM_ClearanceStatus CS ON CS.Employee_ID = C.Employee_ID
							AND CS.Test_Date = C.Test_Date
							AND CS.Test_Time = C.Test_Time
							AND CS.Review_Category_ID = C.Review_Category_ID
			INNER JOIN 
				(
					SELECT	DISTINCT EMPLOYEE_ID, EVENT_ID, BATCH_ID
					FROM #TBL_FINAL
					WHERE TEST = 'C' 
				) E ON E.EMPLOYEE_ID = C.EMPLOYEE_ID 
					AND E.BATCH_ID = C.BATCH_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
			LEFT OUTER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, TEST_DATE + TEST_TIME AS TEST_DATETIME
							, MAX(Review_Date) AS Date_Completed
					FROM dbo.EXM_MedicalReviewFindings
					WHERE Review_Category_ID = 2
					GROUP BY EMPLOYEE_ID
							, TEST_DATE + TEST_TIME
				) MRF ON MRF.EMPLOYEE_ID = C.EMPLOYEE_ID
					AND MRF.TEST_DATETIME = C.Test_Date + C.Test_Time
		WHERE C.Review_Category_ID = 2

--	2.	Collect all the respirator fit results for the candidate exams
	UNION ALL
	SELECT	R.EMPLOYEE_ID				AS EMPLOYEE_ID
			, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, CASE WHEN O2.USE_ID = 'EID' THEN 'Employee ID' ELSE O2.USE_ID END USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID	
				WHEN O2.USE_ID = 'GID' THEN  SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE R.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.ORG2_ID					AS ORG2_ID		
			, O2.ORG_NAME				AS ORG2_NAME				
			, P.ORG9_ID					AS ORG9_ID
			, O9.ORG_NAME				AS ORG9_NAME
			, E.EVENT_ID				AS WO_No
			, R.BATCH_ID				AS BATCH_ID	
			, 'Fit Test'				AS ItemType				
			, R.START_DATE + R.START_TIME AS TESTDATETIME			
			, NULL						AS C_Date_Completed		
			, NULL						AS MRF_Date_Completed	
			, R.START_DATE + R.START_TIME AS ServiceDateTime		
			, CASE	WHEN P.ORG2_ID = '111225' AND NULLIF(R.Test_Type, 'NONE') IS NULL THEN 'Declination'
					WHEN R.Test_Type LIKE 'QNFT%' THEN 'Quantitative'
					WHEN R.Test_Type LIKE 'QLFT%' THEN 'Qualitative' END AS FitTestType
			, CASE	WHEN P.ORG2_ID = '111225' AND NULLIF(R.Test_Type, 'NONE') IS NULL THEN ''
					WHEN R.Overall_Evaluation = 'T' THEN 'Passed'
					WHEN R.Overall_Evaluation = 'F' THEN 'Failed' END AS FitPassFail
			, COALESCE(PPE.Description, 'Not Tested'/*E1.DESCRIPTION*/)  AS FitResults
			, NULL AS Level_ID
			, NULL AS ClearanceLevelTitle	
			, NULL AS ClearancePriorToFitTest
		FROM dbo.RespFit R
			INNER JOIN
				(
					SELECT	DISTINCT EMPLOYEE_ID, EVENT_ID, BATCH_ID
					FROM #TBL_FINAL
					WHERE TEST = 'R' 
				) E ON E.EMPLOYEE_ID = R.EMPLOYEE_ID 
					AND E.BATCH_ID = R.BATCH_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.EMPLOYEE_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
			LEFT OUTER JOIN PPE PPE ON PPE.PPE_ID = R.PPE_ID
			LEFT OUTER JOIN 
				(
					SELECT	DISTINCT EX.EMPLOYEE_ID
							, EX.TEST_DATE
							, STUFF((	SELECT CHAR(10) + DESCRIPTION
										FROM dbo.EXM_OptionsXref A 
											INNER JOIN dbo.EXM_Options B ON B.OPTION_TYPE = A.OPTION_TYPE
																		AND B.OPTION_ID = A.OPTION_ID
										WHERE A.EMPLOYEE_ID = EX.EMPLOYEE_ID
											AND A.TEST_DATE	= EX.TEST_DATE
											AND A.TABLE_REF = 'RESPFIT'
											--AND A.OPTION_TYPE = 'QCS_FIT'
										FOR XML PATH('')),1,1,''
									) AS DESCRIPTION
					FROM dbo.EXM_OptionsXref EX 
					WHERE EX.TABLE_REF = 'RESPFIT'
				) E1 ON E1.EMPLOYEE_ID = R.EMPLOYEE_ID
					AND E1.TEST_DATE = R.START_DATE

-- SELECT * FROM @tblFinalReport WHERE Employee_ID = '14445844'

--	3.	Update the effective clearance comuln
	UPDATE #TBL_FinalReport 
	SET ClearancePriorToFitTest = (
			CASE	WHEN	FR.ItemType = 'CLEARANCE' THEN NULL
					WHEN	FR.ItemType = 'FIT TEST' THEN
								(SELECT TOP 1 ECL.Title 
										FROM EXM_Clearance EC
												INNER JOIN EXM_ClearanceLevels ECL ON EC.Level_ID = ECL.Level_ID
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											AND EC.Date_Completed < FR.ServiceDateTime
										ORDER BY EC.Test_Date + EC.Test_Time DESC) 
								+ ' (' 
								+ CONVERT(VARCHAR(10), (SELECT TOP 1 EC.Date_Completed 
										FROM EXM_Clearance EC
											--INNER JOIN EXM_ClearanceLevels ECL ON EC.Level_ID = ECL.Level_ID
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											AND EC.Date_Completed < FR.ServiceDateTime
										ORDER BY EC.Test_Date + EC.Test_Time DESC), 101)
								+ ')'
								 + (SELECT TOP 1 EC.batch_id
										FROM EXM_Clearance EC
												INNER JOIN EXM_ClearanceLevels ECL ON EC.Level_ID = ECL.Level_ID
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											AND EC.Date_Completed < FR.ServiceDateTime
										ORDER BY EC.Test_Date + EC.Test_Time DESC) 
					ELSE NULL
			END)
		FROM #TBL_FinalReport FR

-- SELECT * FROM @tblFinalReport WHERE Employee_ID = '14445844'

--	4.	Return the final results

--select ITEMTYPE, b.Source_Type AS RespFit_Source
--		, x.Source_Type as Clearance_Source
--		, COUNT(*) ct
select x.*, b.WO_No, b.BATCH_ID, b.Source_Type, b.Source_Detail, b.DESCRIPTION, b.Date_Created
from 
(
SELECT	R.Employee_ID
		, R.LNF_NAME
		, R.USE_ID
		, R.USE_ID_VALUE
		, R.Org2_ID
		, Org2_Name
		, R.Org9_ID
		, R.Org9_Name
		, R.WO_No
		, R.Batch_ID	
		, R.ItemType
		, R.TestDateTime
		, R.C_Date_Completed
		, R.MRF_Date_Completed
		, R.ServiceDateTime
		, R.ClearancePriorToFitTest
		, R.FitTestType
		, R.FitPassFail
		, R.FitResults
		, R.Level_ID
		, R.ClearanceLevelTitle
		, p.EMPLOYMENT_STATUS
		
		, (SELECT TOP 1 EC.batch_id
			FROM EXM_Clearance EC
			WHERE EC.Employee_ID = r.Employee_ID
				AND EC.Review_Category_ID = 2
				AND EC.Date_Completed < r.ServiceDateTime
			ORDER BY EC.Test_Date + EC.Test_Time DESC)  as clearance_batch
		, (SELECT TOP 1 b.Source_Type
			FROM EXM_Clearance EC
				inner join dbo.BATCH b on b.BATCH_ID = EC.Batch_ID
			WHERE EC.Employee_ID = r.Employee_ID
				AND EC.Review_Category_ID = 2
				AND EC.Date_Completed < r.ServiceDateTime
			ORDER BY EC.Test_Date + EC.Test_Time DESC)  as Source_Type
		, (SELECT TOP 1 b.Source_Detail
			FROM EXM_Clearance EC
				inner join dbo.BATCH b on b.BATCH_ID = EC.Batch_ID
			WHERE EC.Employee_ID = r.Employee_ID
				AND EC.Review_Category_ID = 2
				AND EC.Date_Completed < r.ServiceDateTime
			ORDER BY EC.Test_Date + EC.Test_Time DESC)  as Source_Detail

FROM #TBL_FinalReport R
	inner join dbo.PERSONNEL p on p.EMPLOYEE_ID = R.EMPLOYEE_ID
						and p.EMPLOYMENT_STATUS = 'active'
--order by LNF_NAME
--where CHARINDEX('B', WO_No) = 0
--AND R.ClearancePriorToFitTest is null
) x
	inner join dbo.BATCH b on b.BATCH_ID = x.BATCH_ID
where x.Source_Type not in ('ONLINE', 'UNIT', 'CLIENT')
--and x.Source_Detail <> 'client submitted'
--and x.EMPLOYMENT_STATUS = 'active'
--where  ClearancePriorToFitTest is not null
	--where b.Source_Type = '3RD_PARTY'
	--and x.Source_Type = '3RD_PARTY'
	AND x.ITEMTYPE = 'Fit Test'


--group by ITEMTYPE, b.Source_Type, x.Source_Type
--order by LNF_NAME
--select ITEMTYPE, b.Source_Type AS RespFit_Source
--		, x.Source_Type as Clearance_Source


--select * from dbo.EXM_Clearance where employee_id = '19502047'
--select * from dbo.RESPFIT where employee_id = '19502047'

----select * from dbo.BATCH where BATCH_ID = '4932998'

--SELECT 9145+2426+1482 +107