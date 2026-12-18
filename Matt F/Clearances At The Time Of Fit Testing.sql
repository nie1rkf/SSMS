
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_CATEGORY		INT

SET @PARM_START = '1/1/2025'
SET @PARM_STOP = '12/31/2025'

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
	, ITEMTYPE					VARCHAR(50)
	, TESTDATETIME				DATETIME
	, C_Date_Completed			DATETIME
	, MRF_Date_Completed		DATETIME
	, ServiceDateTime			DATETIME
	, FitTestType				VARCHAR(50)
	, FitPassFail				VARCHAR(255)
	, FitResults				VARCHAR(255)
	, HalfFull					VARCHAR(20)
	, Level_ID					INT
	, ClearanceLevelTitle		VARCHAR(100)
	, ClearancePriorToFitTest	VARCHAR(120)
	, LastClearanceDate			DATETIME
	, LastClearanceCompletedDate DATETIME
)

INSERT INTO #TBL_FINAL
	SELECT	R.EMPLOYEE_ID
			, B.WO_No AS EVENT_ID
			, R.BATCH_ID
			, R.START_DATE AS TEST_DATE
			, 'R' AS TEST
	FROM dbo.RESPFIT R
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
	WHERE R.START_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'XRAY', 'MMP', 'SSO')

INSERT INTO #TBL_FINAL
	SELECT	C.EMPLOYEE_ID
			, COALESCE(WO_No, 'B' + C.BATCH_ID) AS EVENT_ID
			, C.BATCH_ID
			, C.TEST_DATE
			, 'C' AS TEST
	FROM dbo.EXM_Clearance C
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		INNER JOIN #TBL_FINAL T ON T.EMPLOYEE_ID = C.Employee_ID
		INNER JOIN
			(
				SELECT	Employee_ID
						, MAX(Test_Date + Test_Time) AS MAX_TestDateTime
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY Employee_ID
			) M ON M.Employee_ID = C.Employee_ID
				AND M.MAX_TestDateTime = C.Test_Date + C.Test_Time
	WHERE Review_Category_ID = 2

--SELECT * FROM #TBL_FINAL where EMPLOYEE_ID = '20717664'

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
			, CASE WHEN C.Level_ID = 8 THEN 'No Clearance' ELSE 'Clearance' END AS ItemType
			, C.TEST_DATE + C.TEST_TIME AS TestDateTime
			, C.Date_Completed			AS C_Date_Completed		
			, MRF.Date_Completed		AS MRF_Date_Completed	
			, CASE	WHEN C.Status IN ('NEW','INIT', 'RULES','PLHCP') OR C.Status IS NULL 
				THEN C.Test_Date + C.Test_Time
				ELSE MRF.Date_Completed END AS Service_DateTime
			, NULL			AS FitTestType			
			, NULL			AS FitPassFail			
			, NULL			AS FitResults
			, NULL			AS HalfFull
			, C.Level_ID	AS Level_ID	
			, CS.MODIFIED_STATUS AS ClearanceLevelTitle
			, NULL			AS ClearancePriorToFitTest
			, NULL			AS LastClearanceDate
			, NULL			AS LastClearanceCompletedDate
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
			, CASE PPE.T2
				WHEN 'H' THEN 'Half'
				WHEN 'F' THEN 'Full' END AS HalfFull
			, NULL AS Level_ID
			, NULL AS ClearanceLevelTitle	
			, NULL AS ClearancePriorToFitTest
			, NULL AS LastClearanceDate
			, NULL AS LastClearanceCompletedDate
		FROM dbo.RESPFIT R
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

 	--SELECT * FROM #TBL_FinalReport WHERE Employee_ID = '14896318'

--	3.	Update the effective clearance column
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
			, LastClearanceDate = (CASE WHEN FR.ItemType = 'FIT TEST' THEN
									(SELECT TOP 1 EC.Test_Date
										FROM EXM_Clearance EC
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											--AND EC.Test_Date <= CONVERT(DATETIME, CONVERT(DATE, FR.ServiceDateTime))
										ORDER BY EC.Test_Date + EC.Test_Time DESC) ELSE NULL END)
			, LastClearanceCompletedDate = (CASE WHEN FR.ItemType = 'FIT TEST' THEN
									(SELECT TOP 1 CONVERT(DATETIME, CONVERT(DATE, EC.Date_Completed))
										FROM EXM_Clearance EC
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											--AND CONVERT(DATETIME, CONVERT(DATE, EC.Date_Completed)) <= CONVERT(DATETIME, CONVERT(DATE, FR.ServiceDateTime))
										ORDER BY EC.Test_Date + EC.Test_Time DESC) ELSE NULL END)
			, ClearanceLevelTitle = (CASE WHEN	FR.ItemType = 'FIT TEST' THEN 
									(SELECT TOP 1 CASE WHEN ECL.Title = 'Administratively Deferred' THEN 'Admin Def' ELSE ECL.Title END
										FROM EXM_Clearance EC
												INNER JOIN EXM_ClearanceLevels ECL ON EC.Level_ID = ECL.Level_ID
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											--AND EC.Date_Completed < FR.ServiceDateTime
										ORDER BY EC.Test_Date + EC.Test_Time DESC) ELSE NULL END)

		FROM #TBL_FinalReport FR

 --SELECT * FROM dbo.EXM_Clearance  WHERE Employee_ID = '23166226'

 --SELECT * FROM #TBL_FinalReport  WHERE Employee_ID = '23166226'

--	4.	Return the final results
SELECT *
		, STUFF((	SELECT DISTINCT '|' + Description
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
					WHERE [Work Order No_] = X.WO_No COLLATE Latin1_General_100_CI_AS
						AND Type = 1
						AND Purpose = 'SHIFT'
						AND CHARINDEX('TECH', Description) = 0
						AND CHARINDEX('Nurse', Description) = 0
						AND CHARINDEX('XRAY', Description) = 0
					FOR XML PATH('')),1,1,'') AS Tech
		, CASE	WHEN X.NoClearanceCompleteDate = 1 THEN 'No Clearance At The Time Of Testing'
				WHEN CHARINDEX('Admin', X.ClearancePriorToFitTest) > 0 THEN 'Clearance Deferred'
				WHEN X.FitTestDate = X.LastClearanceDate THEN 'Clearance At The Time Of Testing'
				WHEN X.FitTestDate >= CONVERT(DATETIME, CONVERT(DATE, X.LastClearanceCompletedDate)) THEN 
				CASE WHEN DATEDIFF(DAY, X.LastClearanceCompletedDate, X.FitTestDate) < 365 THEN 'Clearance Less Than 1 Year' 
						ELSE 'Clearance ' + CONVERT(VARCHAR(10), ROUND(DATEDIFF(DAY, CONVERT(DATETIME, CONVERT(DATE, X.LastClearanceCompletedDate)), X.FitTestDate) / 365, 0)) + ' Year(s)' END END AS LastClearance

FROM 
(
	SELECT	DISTINCT R.Employee_ID AS XID
			, R.LNF_NAME
			, R.Org2_ID
			, Org2_Name
			, R.Org9_ID
			, R.Org9_Name
			, R.WO_No
			, R.ItemType
			, CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) AS FitTestDate
			--, R.ServiceDateTime
			, R.ClearancePriorToFitTest
			, R.FitTestType
			, R.FitPassFail
			, R.FitResults
			, R.HalfFull
			--, R.Level_ID
			, R.ClearanceLevelTitle
			, R.LastClearanceDate
			, R.LastClearanceCompletedDate
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) = R.LastClearanceDate THEN 1 ELSE 0 END AS TestEqualClearTest
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) <= R.LastClearanceCompletedDate THEN 1 ELSE 0 END AS TestBeforeEqualClearCompleteDate
			, CASE WHEN ClearancePriorToFitTest is null THEN 1 ELSE 0 END AS NoClearanceCompleteDate
	FROM #TBL_FinalReport R
	WHERE R.ItemType = 'Fit Test'
	--and EMPLOYEE_ID = '23166226'
) x
ORDER BY LNF_NAME
