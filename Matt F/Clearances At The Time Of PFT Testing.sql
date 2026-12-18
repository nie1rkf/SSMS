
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
	, PFTResults				VARCHAR(255)
	, Level_ID					INT
	, ClearanceDate			DATETIME
	, ClearanceCompletedDate	DATETIME
	, ClearancePriorToPFT		VARCHAR(120)
)

INSERT INTO #TBL_FINAL
	SELECT	S.EMPLOYEE_ID
			, B.WO_No AS EVENT_ID
			, S.BATCH_ID
			, S.TEST_DATE AS TEST_DATE
			, 'S' AS TEST
	FROM dbo.SPIROMETRY S
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = S.BATCH_ID
	WHERE S.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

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

--SELECT * FROM #TBL_FINAL where EMPLOYEE_ID = '16269800'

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
			, NULL			AS PFTResults
			, C.Level_ID	AS Level_ID	
			, NULL			AS ClearanceDate
			, NULL			AS ClearanceCompletedDate
			, NULL			AS ClearancePriorToPFT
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
	SELECT	S.EMPLOYEE_ID				AS EMPLOYEE_ID
			, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, CASE WHEN O2.USE_ID = 'EID' THEN 'Employee ID' ELSE O2.USE_ID END USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID	
				WHEN O2.USE_ID = 'GID' THEN  SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE S.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.ORG2_ID					AS ORG2_ID		
			, O2.ORG_NAME				AS ORG2_NAME				
			, P.ORG9_ID					AS ORG9_ID
			, O9.ORG_NAME				AS ORG9_NAME
			, E.EVENT_ID				AS WO_No
			, 'Spirometry'				AS ItemType				
			, S.TEST_DATE + S.TEST_TIME AS TESTDATETIME			
			, NULL						AS C_Date_Completed		
			, NULL						AS MRF_Date_Completed	
			, S.TEST_DATE + S.TEST_TIME AS ServiceDateTime		
			, CASE WHEN X.FEV_TEST_RESULT >= .55 AND X.FVC_TEST_RESULT >= .5 AND  X.QCT_CT = 0 THEN 'P' ELSE 'F' END AS PFTResults
			, NULL AS Level_ID
			, NULL AS ClearanceDate	
			, NULL AS ClearanceCompletedDate	
			, NULL AS ClearancePriorToPFT
		FROM dbo.SPIROMETRY S
			INNER JOIN
				(
					SELECT	DISTINCT EMPLOYEE_ID, EVENT_ID, BATCH_ID
					FROM #TBL_FINAL
					WHERE TEST = 'S' 
				) E ON E.EMPLOYEE_ID = S.EMPLOYEE_ID 
					AND E.BATCH_ID = S.BATCH_ID
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
				INNER JOIN
					(
						SELECT	S.EMPLOYEE_ID
								, S.TEST_DATE + S.TEST_TIME AS TEST_DATETIME
								-- FEV_1_PercentPredicted
								, CONVERT(DEC(10,4), ROUND(SS.FEV_1 / SP.FEV_1, 4)) AS FEV_TEST_RESULT
								-- FVC_PercentPredicted
								, CONVERT(DEC(10,4), ROUND(SS.FVC / SP.FVC, 4))	AS FVC_TEST_RESULT
								, COALESCE(QCT_CT, 0) AS QCT_CT
						FROM dbo.SPIROMETRY S
							LEFT OUTER JOIN dbo.SPIROEFFORT SP	ON SP.EMPLOYEE_ID = S.EMPLOYEE_ID
																AND SP.TEST_DATE = S.TEST_DATE
																AND SP.TEST_TIME = S.TEST_TIME
																AND SP.EFFORT_NUM = 'P'
							LEFT OUTER JOIN dbo.SPIROEFFORT SS	ON SS.EMPLOYEE_ID = S.EMPLOYEE_ID
																AND SS.TEST_DATE = S.TEST_DATE
																AND SS.TEST_TIME = S.TEST_TIME
																AND SS.EFFORT_NUM = 'S'
							LEFT OUTER JOIN 
								(
									SELECT	EMPLOYEE_ID
											, TEST_DATE
											, TEST_TIME
											, COUNT(*) AS QCT_CT
									FROM dbo.EXM_OptionsXref
									WHERE table_ref = 'SPIROMETRY'
										AND option_id NOT IN ('1142', '1243', '1271', '1272', '1273', '1274', '1277', '1278')  -- QCS Codes to Exclude
										/*
										1142 - Does Not Meet NIOSH Criteria
										1243 - Spirometry efforts do not meet NIOSH criteria
										1271 - Unable to obtain more than 1 valid effort
										1272 - Unable to obtain more than 2 valid efforts
										1273 - Unable to obtain more than 3 valid efforts, standards not met
										1274 - Unable to obtain more than 4 valid efforts, standards not met
										1277 - Unable to obtain more than 5 valid efforts, standards not met
										1278 - Unable to obtain more than 6 valid efforts, standards not met
										*/
									GROUP BY EMPLOYEE_ID
											, TEST_DATE
											, TEST_TIME
								) EO ON EO.EMPLOYEE_ID = S.EMPLOYEE_ID
									AND EO.TEST_DATE = S.TEST_DATE
									AND EO.TEST_TIME = S.TEST_TIME
				) X ON X.EMPLOYEE_ID = S.EMPLOYEE_ID
					AND X.TEST_DATETIME = S.TEST_DATE + S.TEST_TIME

 	--SELECT * FROM #TBL_FinalReport WHERE Employee_ID = '14896318'

--	3.	Update the effective clearance column
	UPDATE #TBL_FinalReport 
	SET ClearancePriorToPFT = (CASE WHEN FR.ItemType = 'Spirometry' THEN
									(SELECT TOP 1 ECL.Title 
										FROM EXM_Clearance EC
												INNER JOIN EXM_ClearanceLevels ECL ON EC.Level_ID = ECL.Level_ID
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											AND EC.Date_Completed < FR.ServiceDateTime
										ORDER BY EC.Test_Date + EC.Test_Time DESC) ELSE NULL END)
		, ClearanceDate = (CASE WHEN FR.ItemType = 'Spirometry' THEN
									(SELECT TOP 1 EC.Test_Date
										FROM EXM_Clearance EC
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											AND EC.Test_Date <= CONVERT(DATETIME, CONVERT(DATE, FR.ServiceDateTime))
										ORDER BY EC.Test_Date + EC.Test_Time DESC) ELSE NULL END)
		, ClearanceCompletedDate = (CASE WHEN FR.ItemType = 'Spirometry' THEN
									(SELECT TOP 1 EC.Date_Completed 
										FROM EXM_Clearance EC
										WHERE EC.Employee_ID = FR.Employee_ID
											AND EC.Review_Category_ID = 2
											AND EC.Date_Completed <= FR.ServiceDateTime
										ORDER BY EC.Test_Date + EC.Test_Time DESC) ELSE NULL END)
		FROM #TBL_FinalReport FR

 --SELECT * FROM #TBL_FinalReport WHERE Employee_ID = '1002580'

--	4.	Return the final results
select *
from
(
	SELECT	R.Employee_ID AS XID
			, R.LNF_NAME
			, R.Org2_ID
			, Org2_Name
			, R.Org9_ID
			, R.Org9_Name
			, R.WO_No
			, R.ItemType
			, CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) AS TestDate
			, R.ClearanceDate
			, R.ClearanceCompletedDate
			, R.ClearancePriorToPFT
			, R.PFTResults
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) = R.ClearanceDate THEN 1 ELSE 0 END AS TestEqualClearTest
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) <= R.ClearanceCompletedDate THEN 1 ELSE 0 END AS TestBeforeEqualClearCompleteDate
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) > '4/26/2025' THEN 1 ELSE 0 END AS After20250417
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) BETWEEN '1/1/2025' AND '4/1/2025' THEN 1 ELSE 0 END AS Between20250101And202050401
			, CASE WHEN ClearancePriorToPFT is null THEN 1 ELSE 0 END AS NoClearanceCompleteDate
	FROM #TBL_FinalReport R
	WHERE R.ItemType = 'Spirometry'
	and R.ClearanceDate is not null
) x
where Between20250101And202050401 = 1
--and XID = '16270162'

-- After20250417 - 2894
-- Between20250101And202050401 - 2752

select c.Employee_ID, c.Test_Date as ClearanceTestDate , c.Date_Completed
		, x.TestDate
		, x.ClearanceDate
		, x.ClearanceCompletedDate
		, x.ClearancePriorToPFT
from dbo.EXM_Clearance c
inner join 
(
SELECT *
		
FROM
(
	SELECT	R.Employee_ID AS XID
			, R.LNF_NAME
			, R.Org2_ID
			, Org2_Name
			, R.Org9_ID
			, R.Org9_Name
			, R.WO_No
			, R.ItemType
			, CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) AS TestDate
			, R.ClearanceDate
			, R.ClearanceCompletedDate
			, R.ClearancePriorToPFT
			, R.PFTResults
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) = R.ClearanceDate THEN 1 ELSE 0 END AS TestBeforeEqualClearTest
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) <= R.ClearanceCompletedDate THEN 1 ELSE 0 END AS TestBeforeEqualClearCompleteDate
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) > '4/26/2025' THEN 1 ELSE 0 END AS After20250417
			, CASE WHEN CONVERT(DATETIME, CONVERT(DATE, R.TestDateTime)) BETWEEN '1/1/2025' AND '4/1/2025' THEN 1 ELSE 0 END AS Between20250101And202050401
			, CASE WHEN ClearancePriorToPFT is null THEN 1 ELSE 0 END AS NoClearance
	FROM #TBL_FinalReport R
	WHERE R.ItemType = 'Spirometry'
) X
WHERE NoClearance = 1
) x on x.XID = c.Employee_ID
where Review_Category_ID = 2		
and Employee_ID = '23285107'
order by Employee_ID, Test_Date, Date_Completed

--select *
--from dbo.EXM_Clearance
--where Employee_ID = '23285107'
--	and Review_Category_ID = 2

--select b.Source_Type, count(*) Count
--from dbo.EXM_Clearance c
--	inner join dbo.BATCH b on b.batch_id = c.batch_id
--where c.test_date between '1/1/2025' and  '4/1/2025'
--	and c.Review_Category_ID = 2
--group by b.Source_Type