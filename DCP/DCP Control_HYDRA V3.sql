DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_BATCHID	VARCHAR(20)

SET @PARM_START		= '6/19/2016'
SET @PARM_STOP		= '6/25/2016'
--SET @PARM_BATCHID	= '4298622'
IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
   DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	EntityID				INT
	, OwnerUserAccountID	INT
	, HydraOwner			VARCHAR(250)
	, StartDate				DATETIME
	, EndDate				DATETIME
)

IF OBJECT_ID('tempdb..#TBL_HydraTime') IS NOT NULL
   DROP TABLE #TBL_HydraTime

CREATE TABLE #TBL_HydraTime
(
	EntityID				INT
	, OwnerUserAccountID	INT
	, HydraOwner			VARCHAR(250)
	, DTE					DATETIME
	, ElapsedTime			DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
   DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	WE						DATETIME
	, EntityID				INT
	, Batch_ID				VARCHAR(20)
	, Table_Ref				VARCHAR(128)
	, Table_Ref1			VARCHAR(128)
	, OwnerUserAccountID	INT
	, HydraOwner			VARCHAR(250)
	, DTE					DATETIME
	, TestCount				INT
	, ElapsedTime			DEC(10,2)
	, BaseFlowID			INT
	, StateName				VARCHAR(100)
)

INSERT INTO #TBL_TEMP
	SELECT	EntityID
			, OwnerUserAccountID
			, HydraOwner
			, StartDate
			, EndDate
	FROM
	(				
		SELECT	EOH.EntityID
				, EOH.OwnerUserAccountID
				, UA.DisplayName AS HydraOwner
				, EOH.OwnerDateTime AS StartDate
				, COALESCE(LEAD(EOH.OwnerDateTime) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.OwnerDateTime), EOH.OwnerDateTime) AS EndDate
			FROM dbo.EXMFLW_EntityOwnershipHistory EOH
				INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
	) T
	WHERE CONVERT(DATE, T.StartDate) >= @PARM_START AND CONVERT(DATE, T.EndDate) <= @PARM_STOP
		AND T.EntityID = 191580

SELECT	EntityID
		, CurrentFlowStateID
		, PreviousFlowStateID
		, CreatedDateTime AS EOH_StartDate
		, COALESCE(LEAD(CreatedDateTime) OVER (PARTITION BY EntityID ORDER BY CreatedDateTime), CreatedDateTime) AS EndDate
FROM dbo.EXMFLW_EntityStateHistory
WHERE EntityID = 191580
ORDER BY CreatedDateTime

;WITH CTE
AS
(
	SELECT DISTINCT EntityID				
		   , OwnerUserAccountID	
		   , HydraOwner			
		   , CONVERT(DATETIME, CONVERT(DATE, StartDate)) AS START_DTE
		   , CONVERT(DATETIME, CONVERT(DATE, EndDate)) AS END_DTE
		   , StartDate
		   , EndDate
	FROM #TBL_TEMP

	UNION ALL
	SELECT EntityID				
		   , OwnerUserAccountID	
		   , HydraOwner			
		   , DATEADD(DAY, 1, START_DTE) AS START_DTE
		   , END_DTE
		   , StartDate
		   , EndDate
	FROM CTE
	WHERE DATEADD(DAY, 1, START_DTE) <= CONVERT(DATETIME, CONVERT(DATE, END_DTE)) 
)

INSERT INTO #TBL_HydraTime
	SELECT	EntityID
			, OwnerUserAccountID
			, HydraOwner
			, DTE
			, SUM(ElapsedTime) AS ElapsedTime
	FROM
	(
		SELECT	EntityID
				, OwnerUserAccountID
				, HydraOwner
				, START_DTE AS DTE
				, ROUND(dbo.uf_EXM_ProcessingTimeElapsed(CASE	WHEN START_DTE = CONVERT(DATETIME, CONVERT(DATE, StartDate)) THEN StartDate
																WHEN START_DTE > StartDate THEN START_DTE END
														, CASE	WHEN START_DTE = CONVERT(DATETIME, CONVERT(DATE, END_DTE))  THEN EndDate
																WHEN START_DTE < EndDate THEN DATEADD(SECOND, -1, DATEADD(DAY, 1, DATEADD(DAY, DATEDIFF(DAY, 0, START_DTE), 0))) END
														) / 60, 2) AS ElapsedTime
		FROM CTE
		WHERE DATEPART(WEEKDAY, START_DTE) != 1 
			AND DATEPART(WEEKDAY, START_DTE) != 7
	) C
	GROUP BY EntityID
			, OwnerUserAccountID
			, HydraOwner
			, DTE
OPTION (MAXRECURSION 0)

SELECT *
FROM #TBL_HydraTime
ORDER BY HydraOwner
		, DTE

INSERT INTO #TBL_FINAL
	SELECT	CONVERT(DATETIME, CONVERT(DATE, DATEADD(DAY, 7 - DATEPART(WEEKDAY, OH.DTE), OH.DTE))) AS WE
			, E.ID AS EntityID
			, E.Batch_ID
			, E.Table_Ref
			, E.Table_Ref + CONVERT(VARCHAR(5), DENSE_RANK() OVER (PARTITION BY E.Table_Ref ORDER BY E.Table_Ref)) AS Table_Ref1
			, OH.OwnerUserAccountID
			, OH.HydraOwner
			, OH.DTE
			, CASE	E.Table_Ref 
					WHEN 'BLOODSAMPLE'		THEN COALESCE(B.Blood_Sample_Tests_Expected, 0)
					WHEN 'CVISIT'			THEN COALESCE(B.Clinic_Visit_Tests_Expected, 0)
					WHEN 'ECG'				THEN COALESCE(B.ECG_Tests_Expected, 0)
					WHEN 'HEARING'			THEN COALESCE(B.Hearing_Tests_Expected, 0)
					WHEN 'ILOX'				THEN COALESCE(B.ILOX_Tests_Expected, 0)
					WHEN 'QUESTIONNAIRE'	THEN COALESCE(B.Questionnaire_Tests_Expected, 0)
					WHEN 'RESPFIT'			THEN COALESCE(B.RespFit_Tests_Expected, 0)
					WHEN 'SPIROMETRY'		THEN COALESCE(B.Spirometry_Tests_Expected, 0)
					WHEN 'URINESAMPLE'		THEN COALESCE(B.Urine_Sample_Tests_Expected, 0)
					WHEN 'VISION'			THEN COALESCE(B.Vision_Tests_Expected, 0)
					WHEN 'XRAY'				THEN COALESCE(B.XRay_Tests_Expected, 0)
					WHEN 'EXM_CLEARANCE'	THEN (COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0))
					ELSE 0 END AS TestCount
			, OH.ElapsedTime
			, ESH.BaseFlowID
			, ESH.StateName
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
		INNER JOIN
			(
				SELECT	A.EntityID
						, A.CurrentFlowStateID
						, BS.ID	AS BaseFlowID
						, BS.NAME AS StateName
				FROM dbo.EXMFLW_EntityStateHistory A
					INNER JOIN
						(
							SELECT	EntityID
									, MAX(CreatedDateTime) AS MAX_CreatedDateTime
							FROM dbo.EXMFLW_EntityStateHistory
							GROUP BY EntityID
						) M ON M.EntityID = A.EntityID
							AND M.MAX_CreatedDateTime = A.CreatedDateTime
					INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = A.CurrentFlowStateID
					INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
			) ESH ON ESH.EntityID = E.ID
		INNER JOIN #TBL_HydraTime OH ON OH.EntityID = E.ID
	WHERE E.Table_Ref <> 'BATCH'
		--AND E.ID = 191580
SELECT	WE					
		, EntityID			
		, Batch_ID			
		, OwnerUserAccountID
		, HydraOwner		
		, DTE			
		, BaseFlowID		
		, StateName
		, SUM(BLOODSAMPLE	 ) AS BLOODSAMPLE	
		, AVG(BLOODSAMPLE1	 ) AS BLOODSAMPLE1
		, SUM(CVISIT		 ) AS CVISIT
		, AVG(CVISIT1		 ) AS CVISIT1
		, SUM(ECG			 ) AS ECG		
		, AVG(ECG1			 ) AS ECG1		
		, SUM(HEARING		 ) AS HEARING
		, AVG(HEARING1		 ) AS HEARING1
		, SUM(ILOX			 ) AS ILOX
		, AVG(ILOX1			 ) AS ILOX1
		, SUM(QUESTIONNAIRE	 ) AS QUESTIONNAIRE
		, AVG(QUESTIONNAIRE1 ) AS QUESTIONNAIRE1
		, SUM(RESPFIT		 ) AS RESPFIT	
		, AVG(RESPFIT1		 ) AS RESPFIT1	
		, SUM(SPIROMETRY	 ) AS SPIROMETRY		
		, AVG(SPIROMETRY1	 ) AS SPIROMETRY1		
		, SUM(URINESAMPLE	 ) AS URINESAMPLE
		, AVG(URINESAMPLE1	 ) AS URINESAMPLE1
		, SUM(VISION		 ) AS VISION
		, AVG(VISION1		 ) AS VISION1
		, SUM(XRAY			 ) AS XRAY
		, AVG(XRAY1			 ) AS XRAY1
		, SUM(EXM_CLEARANCE	 ) AS EXM_CLEARANCE
		, AVG(EXM_CLEARANCE1 ) AS EXM_CLEARANCE1
		, CONVERT(DEC(10,2),
				CASE WHEN 
				(CASE	WHEN COALESCE(SUM(BLOODSAMPLE	) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(CVISIT		) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(ECG			) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(HEARING		) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(ILOX			) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(QUESTIONNAIRE	) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(RESPFIT		) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(SPIROMETRY	) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(URINESAMPLE	) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(VISION		) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(XRAY			) , 0) > 0 THEN 1 ELSE 0 END
				+ CASE	WHEN COALESCE(SUM(EXM_CLEARANCE	) , 0) > 0 THEN 1 ELSE 0 END
					) = 0 THEN 0 ELSE

				 (COALESCE(SUM(BLOODSAMPLE		) , 0)
					+ COALESCE(SUM(CVISIT			) , 0)
					+ COALESCE(SUM(ECG				) , 0)
					+ COALESCE(SUM(HEARING			) , 0)
					+ COALESCE(SUM(ILOX				) , 0)
					+ COALESCE(SUM(QUESTIONNAIRE	) , 0)	
					+ COALESCE(SUM(RESPFIT			) , 0)
					+ COALESCE(SUM(SPIROMETRY		) , 0)
					+ COALESCE(SUM(URINESAMPLE		) , 0)
					+ COALESCE(SUM(VISION			) , 0)
					+ COALESCE(SUM(XRAY				) , 0)
					+ COALESCE(SUM(EXM_CLEARANCE	) , 0))
				/  
				(CASE	WHEN COALESCE(SUM(BLOODSAMPLE	) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(CVISIT		) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(ECG			) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(HEARING		) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(ILOX			) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(QUESTIONNAIRE	) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(RESPFIT		) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(SPIROMETRY	) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(URINESAMPLE	) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(VISION		) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(XRAY			) , 0) > 0 THEN 1 ELSE 0 END
					+ CASE	WHEN COALESCE(SUM(EXM_CLEARANCE	) , 0) > 0 THEN 1 ELSE 0 END)
			  END) AS AVG_TIME
		, COALESCE(SUM(BLOODSAMPLE		) , 0)
			+ COALESCE(SUM(CVISIT			) , 0)
			+ COALESCE(SUM(ECG				) , 0)
			+ COALESCE(SUM(HEARING			) , 0)
			+ COALESCE(SUM(ILOX				) , 0)
			+ COALESCE(SUM(QUESTIONNAIRE	) , 0)	
			+ COALESCE(SUM(RESPFIT			) , 0)
			+ COALESCE(SUM(SPIROMETRY		) , 0)
			+ COALESCE(SUM(URINESAMPLE		) , 0)
			+ COALESCE(SUM(VISION			) , 0)
			+ COALESCE(SUM(XRAY				) , 0)
			+ COALESCE(SUM(EXM_CLEARANCE	) , 0) AS TOTAL_TIME

FROM
(
	SELECT	WE					
			, EntityID			
			, Batch_ID			
			, OwnerUserAccountID
			, HydraOwner		
			, DTE
			, BaseFlowID		
			, StateName			
			, MAX(BLOODSAMPLE)		AS BLOODSAMPLE	
			, MAX(BLOODSAMPLE1)		AS BLOODSAMPLE1
			, MAX(CVISIT)			AS CVISIT
			, MAX(CVISIT1)			AS CVISIT1
			, MAX(ECG)				AS ECG		
			, MAX(ECG1)				AS ECG1		
			, MAX(HEARING)			AS HEARING
			, MAX(HEARING1)			AS HEARING1
			, MAX(ILOX)				AS ILOX
			, MAX(ILOX1)			AS ILOX1
			, MAX(QUESTIONNAIRE)	AS QUESTIONNAIRE
			, MAX(QUESTIONNAIRE1)	AS QUESTIONNAIRE1
			, MAX(RESPFIT)			AS RESPFIT	
			, MAX(RESPFIT1)			AS RESPFIT1	
			, MAX(SPIROMETRY)		AS SPIROMETRY		
			, MAX(SPIROMETRY1)		AS SPIROMETRY1		
			, MAX(URINESAMPLE)		AS URINESAMPLE
			, MAX(URINESAMPLE1)		AS URINESAMPLE1
			, MAX(VISION)			AS VISION
			, MAX(VISION1)			AS VISION1
			, MAX(XRAY)				AS XRAY
			, MAX(XRAY1)			AS XRAY1
			, MAX(EXM_CLEARANCE)	AS EXM_CLEARANCE
			, MAX(EXM_CLEARANCE1)	AS EXM_CLEARANCE1
	FROM #TBL_FINAL X
		PIVOT (MIN(ElapsedTime) FOR Table_Ref IN (	[BLOODSAMPLE]
													, [CVISIT]
													, [ECG]
													, [HEARING]
													, [ILOX]
													, [QUESTIONNAIRE]
													, [SPIROMETRY]
													, [RESPFIT]		
													, [URINESAMPLE]
													, [VISION]
													, [XRAY]
													, [EXM_CLEARANCE])) AS PVT

		PIVOT (MIN(TestCount) FOR Table_Ref1 IN (	[BLOODSAMPLE1]
													, [CVISIT1]
													, [ECG1]
													, [HEARING1]
													, [ILOX1]
													, [QUESTIONNAIRE1]
													, [SPIROMETRY1]
													, [RESPFIT1]		
													, [URINESAMPLE1]
													, [VISION1]
													, [XRAY1]
													, [EXM_CLEARANCE1])) AS PVT

	GROUP BY WE					
			, EntityID			
			, Batch_ID			
			, OwnerUserAccountID
			, HydraOwner		
			, DTE			
			, BaseFlowID		
			, StateName			
) F
GROUP BY WE					
		, EntityID			
		, Batch_ID			
		, OwnerUserAccountID
		, HydraOwner		
		, DTE			
		, BaseFlowID		
		, StateName
ORDER BY HydraOwner
		, DTE
