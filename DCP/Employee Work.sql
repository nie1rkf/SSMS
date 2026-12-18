IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ENTITIES'))
DROP TABLE #TBL_ENTITIES;

CREATE TABLE #TBL_ENTITIES
(
	WO_No					VARCHAR(20)
	, Batch_ID				VARCHAR(20)
	, Start_Date			DATETIME
	, End_Date				DATETIME
	, Client_ID				VARCHAR(12)
	, Client				VARCHAR(50)
	, Priority				VARCHAR(50)
	, Table_Ref				VARCHAR(128)
	, DCP_Processor_ID		INT
	, DCP_Processor			VARCHAR(250)
	, BaseStateID			INT
	, Last_Action_Logged	VARCHAR(250)
	, Last_Action_Date		DATETIME
	, WorkFlow_Started		DATETIME
	, Elapsed				INT
	, Source				VARCHAR(20)
	, RankByElapsed			INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TESTS'))
DROP TABLE #TBL_TESTS;

CREATE TABLE #TBL_TESTS
(
	WO_No		VARCHAR(20)
	, BATCH_ID	VARCHAR(20)
	, Table_Ref	VARCHAR(128)
	, CT		INT
)

INSERT INTO #TBL_ENTITIES
	SELECT	B.WO_No					AS WO_No
			, E.Batch_ID		AS Batch_ID
			, B.Start			AS Start_Date
			, B.Stop			AS End_Date
			, B.Company_No		AS Client_ID
			, O2.ORG_NAME		AS Client
			, CONVERT(VARCHAR(1), EP.ID) + '-' + EP.Name AS Priority
			, E.Table_Ref		AS Table_Ref
			, UA.ID				AS DCP_Processor_ID
			, UA.DisplayName	AS DCP_Processor
			, BS.ID				AS BaseStateID
			, BS.Name			AS Last_Action_Logged
			, CONVERT(DATETIME, CONVERT(DATE, E.CurrentFlowStateDateTime))	AS Last_Action_Date
			, CONVERT(DATETIME, CONVERT(DATE, M.MAX_CreatedDateTime))	AS WorkFlow_Started
			, dbo.uf_EXM_ProcessingDaysElapsed(M.MAX_CreatedDateTime, GETDATE()) AS Elapsed
			, B.Source_Type		AS Source
			, DENSE_RANK() OVER (PARTITION BY UA.DisplayName ORDER BY dbo.uf_EXM_ProcessingDaysElapsed(M.MAX_CreatedDateTime, GETDATE()) desc) AS RankByElapsed
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B on B.BATCH_ID = E.Batch_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = B.Company_No
		INNER JOIN dbo.EXMFLW_EntityPriorities EP ON EP.ID = E.PriorityID
		INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
		INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
		LEFT OUTER JOIN
			(
				SELECT	B1.WO_No
						, MAX(CONVERT(DATETIME, CONVERT(DATE, E1.CreatedDateTime))) AS MAX_CreatedDateTime
				FROM dbo.EXMFLW_Entities E1
					INNER JOIN dbo.BATCH B1 on B1.BATCH_ID = E1.Batch_ID
				GROUP BY B1.WO_No
			) M ON M.WO_No = B.WO_No
				--AND M.MAX_CreatedDateTime = CONVERT(DATETIME, CONVERT(DATE, E.CreatedDateTime))
	WHERE E.CurrentBaseStateID NOT IN (33, 34, 81)
		AND UA.ID NOT IN (7, 14, 15, 18, 21, 20, 44, 48, 64, 221)
		--AND dbo.uf_EXM_ProcessingDaysElapsed(E.CreatedDateTime, GETDATE()) > 20

--select * from #TBL_ENTITIES WHERE WO_No = '556252'

INSERT INTO #TBL_TESTS
	SELECT	E.WO_No
			, E.BATCH_ID
			, E.Table_Ref
			, T.CT
	FROM
	(
		SELECT	WO_No
				, BATCH_ID
				, Table_Ref
				, CT
		FROM
		(
			SELECT	WO_No
					, BATCH_ID
					, 0												AS BATCH
					, COALESCE(Blood_Sample_Tests_Expected, 0)		AS BLOODSAMPLE
					, COALESCE(Clinic_Visit_Tests_Expected, 0)		AS CVISIT
					, COALESCE(ECG_Tests_Expected, 0)				AS ECG
					, COALESCE(Resp_Clearance_Tests_Expected, 0) + COALESCE(Other_Clearance_Tests_Expected, 0)	AS EXM_CLEARANCE
					, COALESCE(Hearing_Tests_Expected, 0)			AS HEARING
					, COALESCE(ILOX_Tests_Expected, 0)				AS ILOX
					, COALESCE(Questionnaire_Tests_Expected, 0)		AS QUESTIONNAIRE
					, COALESCE(RespFit_Tests_Expected, 0)			AS RESPFIT
					, COALESCE(Spirometry_Tests_Expected, 0)		AS SPIROMETRY
					, COALESCE(Urine_Sample_Tests_Expected, 0)		AS URINESAMPLE
					, COALESCE(Vision_Tests_Expected, 0)			AS VISION
					, COALESCE(XRay_Tests_Expected, 0)				AS XRAY
			FROM dbo.BATCH B
		) B
		UNPIVOT
		(
			CT FOR Table_Ref IN 
					(BATCH, BLOODSAMPLE, CVISIT, ECG, EXM_CLEARANCE, HEARING, ILOX
					, QUESTIONNAIRE, RESPFIT, SPIROMETRY, URINESAMPLE, VISION, XRAY)
		) X
		WHERE CT > 0
			OR Table_Ref = 'BATCH'
	) T
		INNER JOIN #TBL_ENTITIES E ON E.BATCH_ID = T.Batch_ID
								AND E.Table_Ref = T.Table_Ref


UPDATE T
SET T.CT = X.CT
FROM #TBL_TESTS T
	INNER JOIN
		(
			SELECT	BATCH_ID
					, SUM(CT) AS CT
			FROM #TBL_TESTS
			WHERE Table_Ref <> 'BATCH'
			GROUP BY BATCH_ID
		) X ON X.BATCH_ID = T.BATCH_ID
WHERE Table_Ref = 'BATCH'

--SELECT DCP.Last_Action_Date AS Last_Week_Action_Date, X.Last_Action_Date AS This_Week_Action_Date
--		, dcp.Status as DCP_Status, X.Last_Action_Logged

--		, *
----select *
--FROM dbo.zzz_DCP_WorkLog DCP
--	LEFT OUTER JOIN
--		(



--insert INTO dbo.zzz_DCP_WorkLog
			SELECT	E.DCP_Processor
					, E.WO_No					
					--, E.Batch_ID				
					, E.Start_Date			
					, E.End_Date				
					, E.Client_ID				
					, E.Client				
					, E.Priority				
					, E.Table_Ref
					, SUM(T.CT) AS Test_Count
					, E.Last_Action_Logged	AS Status
					, CONVERT(DATETIME, CONVERT(DATE, E.Last_Action_Date)) AS Last_Action_Date
					, E.WorkFlow_Started		
					, E.Elapsed				
					, E.Source
					, E.RankByElapsed
					--, E.WO_No + '|' + E.Batch_ID + '|' + E.Table_Ref + '|' + E.DCP_Processor + '|' + E.Last_Action_Logged + '|' + CONVERT(VARCHAR(10), CONVERT(DATETIME, CONVERT(DATE, E.Last_Action_Date)), 101) AS CompStr
					, CASE	WHEN E.Elapsed > 30 THEN '#ff0000'
							WHEN E.Elapsed BETWEEN 21 AND 30 THEN '#ff9500'
							WHEN E.Elapsed BETWEEN 11 AND 20 THEN '#ffff00' END Processor_Color
			FROM #TBL_ENTITIES E
				INNER JOIN #TBL_TESTS T ON T.WO_No = E.WO_No
									AND T.BATCH_ID = E.Batch_ID
									AND T.Table_Ref = E.Table_Ref
				--INNER JOIN 
				--	(
				--		SELECT	WO_No
				--				, MAX(LOG_ID) AS MAX_LOG_ID
				--		FROM dbo.zzz_DCP_WorkLog
				--		GROUP BY WO_No
				--	) X ON X.WO_No = E.WO_No
		WHERE RankByElapsed <= 5
			AND E.Table_Ref = 'BATCH'
		GROUP BY E.DCP_Processor
				, E.WO_No					
				, E.Start_Date			
				, E.End_Date				
				, E.Client_ID				
				, E.Client				
				, E.Priority				
				, E.Table_Ref
				, E.Last_Action_Logged
				, CONVERT(DATETIME, CONVERT(DATE, E.Last_Action_Date))
				, E.WorkFlow_Started		
				, E.Elapsed				
				, E.Source
				, E.RankByElapsed
				, CASE	WHEN E.Elapsed > 30 THEN '#ff0000'
						WHEN E.Elapsed BETWEEN 21 AND 30 THEN '#ff9500'
						WHEN E.Elapsed BETWEEN 11 AND 20 THEN '#ffff00' END
		ORDER BY E.DCP_Processor
				, E.Elapsed DESC
				, E.Priority
				, E.WO_No

--	) X ON X.WO_No = DCP.WO_No
--WHERE DCP.WO_No = X.WO_No
--	AND DCP.Batch_ID = X.Batch_ID
--	AND DCP.Table_Ref = X.Table_Ref
--	--AND (DCP.Last_Action_Date <> X.Last_Action_Date or X.Last_Action_Date is null)
--	AND  dcp.Status <> X.Last_Action_Logged
--ORDER BY DCP.DCP_Processor
--		, DCP.Elapsed DESC
--		, DCP.Priority
--		, DCP.WO_No
--		, DCP.BATCH_ID


--select	*
--		, WO_No + '|' + Batch_ID + '|' + Table_Ref + '|' + DCP_Processor + '|' + Status + '|' + CONVERT(VARCHAR(10), CONVERT(DATETIME, CONVERT(DATE, Last_Action_Date)), 101) AS CompStr

--INTO dbo.zzz_DCP_WorkLog_NEW
--FROM dbo.zzz_DCP_WorkLog


--select * FROM dbo.zzz_DCP_WorkLog
/*
insert INTO dbo.zzz_DCP_WorkLog
			SELECT	MAX_LOG_ID + 1 AS LOG_ID
					, GETDATE() AS QueryDate
					, E.DCP_Processor
					, E.WO_No					
					, E.Batch_ID				
					, E.Start_Date			
					, E.End_Date				
					, E.Client_ID				
					, E.Client				
					, E.Priority				
					, E.Table_Ref
					, T.CT
					, E.Last_Action_Logged	AS Status
					, CONVERT(DATETIME, CONVERT(DATE, E.Last_Action_Date)) AS Last_Action_Date
					, E.WorkFlow_Started		
					, E.Elapsed				
					, E.Source
					, E.RankByElapsed
					, E.WO_No + '|' + E.Batch_ID + '|' + E.Table_Ref + '|' + E.DCP_Processor + '|' + E.Last_Action_Logged + '|' + CONVERT(VARCHAR(10), CONVERT(DATETIME, CONVERT(DATE, E.Last_Action_Date)), 101) AS CompStr
			FROM #TBL_ENTITIES E
				INNER JOIN #TBL_TESTS T ON T.WO_No = E.WO_No
									AND T.BATCH_ID = E.Batch_ID
									AND T.Table_Ref = E.Table_Ref
				INNER JOIN 
					(
						SELECT	WO_No
								, MAX(LOG_ID) AS MAX_LOG_ID
						FROM dbo.zzz_DCP_WorkLog
						GROUP BY WO_No
					) X ON X.WO_No = E.WO_No
		ORDER BY E.DCP_Processor
				, E.Elapsed DESC
				, E.Priority
				, E.WO_No
				, E.BATCH_ID
*/
/*
SELECT DISTINCT B.DCP_Processor
		, B.WO_No
		, B.Client_ID
		, B.Client
		, B.Priority
		, B.Status
		, B.Last_Action_Date
		, B.Elapsed
		, A.WO_No
		, A.Client_ID
		, A.Client
		, A.Priority
		, A.Status
		, A.Last_Action_Date
		, A.Elapsed
from dbo.zzz_DCP_WorkLog A
	INNER JOIN 
		(
			SELECT	WO_No
					, MAX(LOG_ID) AS MAX_LOG_ID
			FROM dbo.zzz_DCP_WorkLog
			GROUP BY WO_No
		) X ON X.WO_No = A.WO_No
	LEFT OUTER JOIN dbo.zzz_DCP_WorkLog B ON B.WO_No = A.WO_No
										AND B.Batch_ID = A.Batch_ID
										AND B.Table_Ref = A.Table_Ref
										AND B.LOG_ID = X.MAX_LOG_ID
										--AND B.CompStr = A.CompStr
										
WHERE A.LOG_ID = 1
	AND A.CompStr = B.CompStr
	--AND A.RankByElapsed <= 5
	AND A.Table_Ref = 'BATCH'
ORDER BY B.DCP_Processor, B.Elapsed DESC
*/

--SELECT *
--from dbo.zzz_DCP_WorkLog A
--WHERE DCP_Processor = 'Brandon Byers'
--AND LOG_ID = 2
--AND RankByElapsed <= 5
--ORDER BY Elapsed DESC
