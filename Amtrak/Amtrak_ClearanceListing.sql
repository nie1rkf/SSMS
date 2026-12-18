
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME

SET @PARM_CLIENTID = '102293'
--SET @PARM_FACILITYID = '238378'
SET @PARM_START = '1/1/2026'
SET @PARM_STOP = '12/31/2026'

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID	VARCHAR(25)
	, WO_No		VARCHAR(20)
	, TEST_DATE	DATETIME
	, TEST_TIME	DATETIME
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
	, PersArea					VARCHAR(30)
	, HOME_ADDRESS				VARCHAR(250)
	, CSZ_Address				VARCHAR(250)
	, ITEMTYPE					VARCHAR(50)
	, WO_No						VARCHAR(20)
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

INSERT INTO #TBL_FINAL
	SELECT	EMPLOYEE_ID
			, WO_No
			, Test_Date
			, Test_Time
			, TEST
	FROM
	(
		SELECT	C.EMPLOYEE_ID
				, COALESCE(WO_No, 'B' + C.BATCH_ID) AS WO_No
				, C.Test_Date
				, C.Test_Time
				, 'C' AS TEST
				, ROW_NUMBER() OVER (PARTITION BY C.EMPLOYEE_ID ORDER BY TEST_DATE + TEST_TIME DESC) AS ROWNO
		FROM dbo.EXM_Clearance C
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
		WHERE P.ORG2_ID = @PARM_CLIENTID
			--AND P.ORG9_ID IN (@PARM_FACILITYID)
			AND C.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
			AND	Review_Category_ID = 2
	) C1
	WHERE ROWNO = 1

	UNION ALL
	SELECT	R.EMPLOYEE_ID
			, COALESCE(WO_No, 'B' + R.BATCH_ID) AS WO_No
			, R.START_DATE AS Test_Date
			, R.START_TIME AS Test_Time
			, 'R' AS TEST
	FROM dbo.RespFit R
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.Employee_ID
	WHERE P.ORG2_ID = @PARM_CLIENTID
		--AND P.ORG9_ID IN (@PARM_FACILITYID)
		AND R.START_DATE BETWEEN @PARM_START AND @PARM_STOP

	--SELECT * FROM #TBL_FINAL

--	1.	Collect all the clearance results for the candidate exams
INSERT INTO #TBL_FinalReport
	SELECT	C.EMPLOYEE_ID				AS EMPLOYEE_ID
			, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, CASE WHEN O2.USE_ID = 'EID' THEN 'Emp ID' ELSE O2.USE_ID END USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID	
				WHEN O2.USE_ID = 'GID' THEN  SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE C.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.ORG2_ID					AS ORG2_ID		
			, O2.ORG_NAME				AS ORG2_NAME				
			, P.ORG9_ID					AS ORG9_ID
			, O9.ORG_NAME				AS ORG9_NAME
			, O9.ClientCode				AS PersArea
			, P.HOME_ADDRESS			AS HOME_ADDRESS
			, NULLIF(P.HOME_CITY, '') + ', ' + NULLIF(P.HOME_STATE_PROV, '') + ' ' + NULLIF(P.HOME_ZIP_PC, '') AS CSZ_Address
			, CASE WHEN C.Level_ID = 8 THEN 'No Clearance' ELSE 'Clearance' END AS ItemType
			, T.WO_No					AS WO_No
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
					SELECT	DISTINCT EMPLOYEE_ID, WO_No, TEST_DATE, TEST_TIME
					FROM #TBL_FINAL
					WHERE TEST = 'C' 
				) T ON T.EMPLOYEE_ID = C.EMPLOYEE_ID 
					AND T.TEST_DATE = C.Test_Date
					AND T.TEST_TIME = C.Test_Time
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
			, CASE WHEN O2.USE_ID = 'EID' THEN 'Emp ID' ELSE O2.USE_ID END USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID	
				WHEN O2.USE_ID = 'GID' THEN  SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE R.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.ORG2_ID					AS ORG2_ID		
			, O2.ORG_NAME				AS ORG2_NAME				
			, P.ORG9_ID					AS ORG9_ID
			, O9.ORG_NAME				AS ORG9_NAME
			, O9.ClientCode				AS PersArea
			, P.HOME_ADDRESS			AS HOME_ADDRESS
			, NULLIF(P.HOME_CITY, '') + ', ' + NULLIF(P.HOME_STATE_PROV, '') + ' ' + NULLIF(P.HOME_ZIP_PC, '') AS CSZ_Address
			, 'Fit Test'				AS ItemType	
			, T.WO_No					AS WO_No
			, R.START_DATE + R.START_TIME AS TESTDATETIME			
			, NULL						AS C_Date_Completed		
			, NULL						AS MRF_Date_Completed	
			, R.START_DATE + R.START_TIME AS ServiceDateTime		
			, CASE	WHEN R.Test_Type LIKE 'QNFT%' THEN 'Quantitative'
					WHEN R.Test_Type LIKE 'QLFT%' THEN 'Qualitative' END AS FitTestType
			, CASE	WHEN R.Overall_Evaluation = 'T' THEN 'Passed'
					WHEN R.Overall_Evaluation = 'F' THEN 'Failed' END AS FitPassFail
			, COALESCE(PPE.Description, 'Not Tested'/*E1.DESCRIPTION*/)  AS FitResults
			, NULL AS Level_ID
			, NULL AS ClearanceLevelTitle	
			, NULL AS ClearancePriorToFitTest
		FROM dbo.RespFit R
			INNER JOIN
				(
					SELECT	DISTINCT EMPLOYEE_ID, WO_No, TEST_DATE, TEST_TIME
					FROM #TBL_FINAL
					WHERE TEST = 'R' 
				) T ON T.EMPLOYEE_ID = R.EMPLOYEE_ID 
					AND T.TEST_DATE = R.START_DATE
					AND T.TEST_TIME = R.START_TIME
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
					ELSE NULL
			END)
		FROM #TBL_FinalReport FR

-- SELECT * FROM @tblFinalReport WHERE Employee_ID = '14445844'

--	4.	Return the final results
SELECT	R.Employee_ID
		, R.LNF_NAME
		, R.USE_ID
		, R.USE_ID_VALUE
		, R.Org2_ID
		, Org2_Name
		, R.Org9_ID
		, R.Org9_Name
		, R.PersArea
		, R.HOME_ADDRESS
		, R.CSZ_Address
		, TD.DESCRIPTION AS DEPARTMENT
		, PD.DESCRIPTION AS JOB
		, JD.DESCRIPTION AS CostCenter
		, R.WO_No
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
FROM #TBL_FinalReport R
	LEFT JOIN dbo.PERSPOSITION PP ON PP.EMPLOYEE_ID = R.EMPLOYEE_ID
								AND (R.TestDateTime BETWEEN PP.FROM_DATE AND PP.TO_DATE
									OR R.TestDateTime >= PP.FROM_DATE AND PP.TO_DATE IS NULL)	
	LEFT JOIN dbo.POSITIONDEF PD ON PD.POSITION_ID = PP.POSITION_ID
	LEFT JOIN dbo.PERSTASK PT ON PT.EMPLOYEE_ID = R.EMPLOYEE_ID
							AND (R.TestDateTime BETWEEN PT.FROM_DATE AND PT.TO_DATE
								OR R.TestDateTime >= PT.FROM_DATE AND PT.TO_DATE IS NULL)	
	LEFT JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
	LEFT JOIN dbo.PERSJOB JT ON JT.EMPLOYEE_ID = R.EMPLOYEE_ID
							AND (R.TestDateTime BETWEEN PT.FROM_DATE AND PT.TO_DATE
								OR R.TestDateTime >= PT.FROM_DATE AND PT.TO_DATE IS NULL)	
	LEFT JOIN dbo.JOBDEF JD ON JD.JOB_ID = JT.JOB_ID

ORDER BY R.LNF_NAME
		, R.USE_ID_VALUE
		, R.ServiceDateTime
		, R.ItemType