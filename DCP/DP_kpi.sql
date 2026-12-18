--SELECT *
--FROM dbo.EXMFLW_BaseStates
DECLARE @PARM_PERIOD VARCHAR(31)
SET @PARM_PERIOD = 'Period 5 2021'

DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET	@PARM_STOP	= (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ENTITIES'))
DROP TABLE #TBL_ENTITIES;

CREATE TABLE #TBL_ENTITIES
(
	FullDate				DATETIME
	, BaseStateName			VARCHAR(100)
	, OwnerUserAccountID	INT
	, DisplayName			VARCHAR(100)
	, WO_No					VARCHAR(20)
	, Batch_ID				VARCHAR(20)
	, EntityID				INT
	, ESH_CreatedDateTime	DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_START'))
DROP TABLE #TBL_START;

CREATE TABLE #TBL_START
(
	FullDate				DATETIME
	, BaseStateName			VARCHAR(100)
	, OwnerUserAccountID	INT
	, DisplayName			VARCHAR(100)
	, WO_No					VARCHAR(20)
	, Batch_ID				VARCHAR(20)
	, EntityID				INT
	, ESH_CreatedDateTime	DATETIME
	, TEST_CATEGORY			VARCHAR(20)
	, TEST_CT				INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_COMPLETED'))
DROP TABLE #TBL_COMPLETED;

CREATE TABLE #TBL_COMPLETED
(
	BaseStateName			VARCHAR(100)
	, OwnerUserAccountID	INT
	, DisplayName			VARCHAR(100)
	, WO_No					VARCHAR(20)
	, Batch_ID				VARCHAR(20)
	, EntityID				INT
	, ESH_CreatedDateTime	DATETIME
	, TEST_CATEGORY			VARCHAR(20)
	, TEST_CT				INT
)

INSERT INTO #TBL_ENTITIES
	SELECT	D.FullDate
			, X.BaseStateName			
			, X.OwnerUserAccountID	
			, X.DisplayName			
			, X.WO_No					
			, X.Batch_ID				
			, X.EntityID				
			, X.ESH_CreatedDateTime	
	FROM MIS_Reports.dbo.Tableau_DimDate D
		LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA --ON UA.ID IN (229, 45, 128, 222, 193, 179, 122, 63, 234, 216, 214)
			LEFT OUTER JOIN
				(
					SELECT	BS.Name AS BaseStateName		
							, EOH.OwnerUserAccountID
							, UA.DisplayName		
							, B.WO_No				
							, E.Batch_ID			
							, E.ID AS EntityID			
							, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS ESH_CreatedDateTime
					FROM dbo.EXMFLW_Entities E 
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
						INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
						INNER JOIN dbo.EXMFLW_FlowStates FS 
								INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
																AND BS.Deleted = 0
																AND BS.ID = 3
							ON FS.ID = ESH.CurrentFlowStateID
						INNER JOIN dbo.EXMFLW_EntityOwnershipHistory EOH ON EOH.EntityID = E.ID
																AND EOH.CreatedDateTime = ESH.CreatedDateTime
						INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
														AND UA.ID NOT IN (18)
					WHERE E.Table_Ref = 'BATCH'
				) X ON X.OwnerUserAccountID = UA.ID
					AND X.ESH_CreatedDateTime = D.FullDate
	WHERE D.FullDate BETWEEN @PARM_START AND @PARM_STOP
		AND D.DayNumberOfWeek NOT IN (1,7)
		AND D.Holiday = 0

--select * from #TBL_ENTITIES

INSERT INTO #TBL_START
	SELECT	T.FullDate
			, T.BaseStateName			
			, T.OwnerUserAccountID	
			, T.DisplayName			
			, T.WO_No
			, T.Batch_ID
			, T.EntityID
			, T.ESH_CreatedDateTime
			, H.TEST_CATEGORY
			, SUM(TEST_CT) AS TEST_CT
	FROM #TBL_ENTITIES T
		LEFT OUTER JOIN
			(
				SELECT	WO_No
						, BATCH_ID
						, TEST_CATEGORY
						, COUNT(*) TEST_CT
				FROM
				(
					SELECT	EMPLOYEE_ID, 'BLOODSAMPLE' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.BLOODSAMPLE X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	EMPLOYEE_ID, 'CVISIT' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.CVISIT X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	EMPLOYEE_ID, 'CLEARANCE' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.EXM_Clearance X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
					UNION ALL
					SELECT	 EMPLOYEE_ID, 'ECG' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.ECG X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
					UNION ALL
					SELECT	 EMPLOYEE_ID, 'HEARING' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.HEARING X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	 EMPLOYEE_ID, 'ILOX' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.ILOX X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	
					UNION ALL
					SELECT	 EMPLOYEE_ID, 'QUESTIONNAIRE' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.QUESTIONNAIRE X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

					UNION ALL
					SELECT	 EMPLOYEE_ID, 'RESPFIT' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.RESPFIT X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
					UNION ALL
					SELECT	 EMPLOYEE_ID, 'SPIROMETRY' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.SPIROMETRY X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
					UNION ALL
					SELECT	 EMPLOYEE_ID, 'URINESAMPLE' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.URINESAMPLE X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
					UNION ALL
					SELECT	 EMPLOYEE_ID, 'VISION' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.VISION X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
					UNION ALL
					SELECT	 EMPLOYEE_ID, 'XRAY' AS TEST_CATEGORY, B.WO_No, X.BATCH_ID
					FROM dbo.XRAY X
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				) X
				GROUP BY WO_No
						, BATCH_ID
						, TEST_CATEGORY
			) H ON H.WO_No = T.WO_No
				AND H.BATCH_ID = T.Batch_ID
	WHERE H.TEST_CATEGORY IS NOT NULL
	GROUP BY T.FullDate
			, T.BaseStateName			
			, T.OwnerUserAccountID	
			, T.DisplayName			
			, T.WO_No					
			, t.Batch_ID
			, T.EntityID
			, T.ESH_CreatedDateTime
			, H.TEST_CATEGORY

--select * from dbo.BATCH where WO_No = '524071' order by BATCH_ID

INSERT INTO #TBL_COMPLETED
	SELECT	'Completed' AS BaseStateName			
			, E.OwnerUserAccountID	
			, E.DisplayName			
			, E.WO_No					
			, E.Batch_ID				
			, E.EntityID				
			, ESH.MAX_CreatedDateTime AS ESH_CreatedDateTime
			, E.TEST_CATEGORY
			, E.TEST_CT
	FROM #TBL_START E
		LEFT OUTER JOIN
			(
				SELECT	ESH.EntityID
						, CONVERT(DATETIME, CONVERT(DATE, M.MAX_CreatedDateTime)) AS MAX_CreatedDateTime
						--ESH.ID AS ESH_ID
						--, ESH.CurrentFlowStateID
						--, M.*
						, BS.ID AS BaseStateID
						, BS.Name AS BaseStateName
				FROM dbo.EXMFLW_EntityStateHistory ESH
					INNER JOIN
						(
							SELECT ESH1.EntityID
									, MAX(ESH1.CreatedDateTime) AS MAX_CreatedDateTime
							FROM dbo.EXMFLW_EntityStateHistory ESH1
								INNER JOIN dbo.EXMFLW_FlowStates FS1 ON FS1.ID = ESH1.CurrentFlowStateID
																AND FS1.ProcessingSegmentID = 1
							GROUP BY ESH1.EntityID
						) M ON M.EntityID = ESH.EntityID
							AND M.MAX_CreatedDateTime = ESH.CreatedDateTime
					INNER JOIN dbo.EXMFLW_FlowStates FS 
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
															AND BS.Deleted = 0
						ON FS.ID = ESH.CurrentFlowStateID
			) ESH ON ESH.EntityID = E.EntityID
	WHERE ESH.BaseStateID IN (65, 16)

--SELECT * FROM #TBL_START

--SELECT * FROM #TBL_COMPLETED

	SELECT	S.FullDate
			, S.BaseStateName
			, S.OwnerUserAccountID
			, S.DisplayName
			, COALESCE(S.CreatedDateTime, S.FullDate) AS START_CreatedDateTime
			, COALESCE(S.WO_CT, 0)		AS WO_CT
			, COALESCE(S.Entity_CT, 0)	AS Entity_CT
			, COALESCE(S.TEST_CT, 0)	AS TEST_CT

			, COALESCE(E.BaseStateName, 'Completed') AS BaseStateName
			, COALESCE(E.OwnerUserAccountID, S.OwnerUserAccountID) AS OwnerUserAccountID
			, COALESCE(E.DisplayName, S.DisplayName) AS DisplayName
			, COALESCE(E.CreatedDateTime, S.FullDate) AS END_CreatedDateTime
			, COALESCE(E.WO_CT, 0)		AS WO_CT
			, COALESCE(E.Entity_CT, 0)	AS Entity_CT
			, COALESCE(E.TEST_CT, 0)	AS TEST_CT
FROM 
(
	SELECT	FullDate
			, BaseStateName
			, OwnerUserAccountID
			, DisplayName
			, ESH_CreatedDateTime AS CreatedDateTime
			, COUNT(DISTINCT WO_No) AS WO_CT
			, COUNT(EntityID) AS Entity_CT
			, SUM(TEST_CT) AS TEST_CT
	FROM #TBL_START
	GROUP BY FullDate
			, BaseStateName
			, OwnerUserAccountID
			, DisplayName
			, ESH_CreatedDateTime
) S 
	LEFT OUTER JOIN
		(
			SELECT	BaseStateName
					, OwnerUserAccountID
					, DisplayName
					, ESH_CreatedDateTime AS CreatedDateTime
					, COUNT(DISTINCT WO_No) AS WO_CT
					, COUNT(EntityID) AS Entity_CT
					, SUM(TEST_CT) AS TEST_CT
			FROM #TBL_COMPLETED
			GROUP BY BaseStateName
					, OwnerUserAccountID
					, DisplayName
					, ESH_CreatedDateTime
		) E ON E.CreatedDateTime = S.FullDate
			AND E.OwnerUserAccountID = S.OwnerUserAccountID
--WHERE S.OwnerUserAccountID = 214
	order by s.FullDate, S.DisplayName

--SELECT * FROM #TBL_ENTITIES WHERE OwnerUserAccountID = 45 ORDER BY ESH_CreatedDateTime

SELECT *
FROM dbo.EXMFLW_UserAccounts
WHERE Type = 1
	AND Deleted = 0
ORDER BY DisplayName

