DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '9/1/2014'
SET @PARM_STOP	= '10/31/2014'

DECLARE @PARM_STARTDAY	DATETIME
DECLARE @PARM_ENDDAY	DATETIME

SET @PARM_STARTDAY = '1/1/1900 07:30:00'
SET @PARM_ENDDAY = '1/1/1900 15:30:00'

DECLARE @TBL_TEMP TABLE
(
	EntityID				INT
	, Batch_ID				VARCHAR(20)
	, Table_Ref				VARCHAR(128)
	, Table_Ref1			VARCHAR(128)
	, OwnerUserAccountID	INT
	, DisplayName			VARCHAR(250)
	, StartDate				DATETIME
	, EndDate				DATETIME
	, BatchDate				DATETIME
	, TestCount				INT
	, ElapsedTime			DEC(10,2)
	, BaseFlowID			INT
	, StateName				VARCHAR(100)
)

INSERT INTO @TBL_TEMP
	SELECT	EntityID
			, Batch_ID
			, Table_Ref
			, Table_Ref1
			, OwnerUserAccountID
			, DisplayName
			, CONVERT(DATE, StartDate) AS StartDate
			, CONVERT(DATE, EndDate) AS EndDate
			, CONVERT(DATE, EndDate) AS BatchDate
			, TestCount
			, (ElapsedTime * 1.0) / 60 AS ElapsedTime
			--, (dbo.uf_EXM_ProcessingTimeElapsed(StartDate, EndDate) * 1.0) / 60 AS ElapsedTime
			, BaseFlowID
			, StateName
	FROM
	(
		SELECT	T.EntityID
				, B.BATCH_ID
				, T.Table_Ref
				, T.Table_Ref + CONVERT(VARCHAR(5), DENSE_RANK() OVER (PARTITION BY T.Table_Ref ORDER BY Table_Ref)) AS Table_Ref1
				, T.OwnerUserAccountID
				, UA.DisplayName
				, T.StartDate
				, CASE	WHEN T.EndDate IS NULL AND T.BaseFlowID = 33 THEN T.CreatedDateTime 
						WHEN T.EndDate IS NULL AND T.BaseFlowID <> 33 THEN GETDATE() ELSE T.EndDate END AS EndDate
				, dbo.uf_EXM_ProcessingDaysElapsed(T.StartDate, CASE WHEN T.EndDate IS NULL AND T.BaseFlowID = 33 THEN T.CreatedDateTime 
																	 WHEN T.EndDate IS NULL AND T.BaseFlowID <> 33 THEN GETDATE() ELSE T.EndDate END) AS ElapsedDays
				, dbo.uf_EXM_ProcessingTimeElapsed(T.StartDate, CASE WHEN T.EndDate IS NULL AND T.BaseFlowID = 33 THEN T.CreatedDateTime 
																	 WHEN T.EndDate IS NULL AND T.BaseFlowID <> 33 THEN GETDATE() ELSE T.EndDate END) AS ElapsedTime
				, CASE	WHEN T.Table_Ref = 'BLOODSAMPLE'	THEN COALESCE(B.Blood_Sample_Tests_Expected, 0)
						WHEN T.Table_Ref = 'CVISIT'			THEN COALESCE(B.Clinic_Visit_Tests_Expected, 0)
						WHEN T.Table_Ref = 'ECG'			THEN COALESCE(B.ECG_Tests_Expected, 0)
						WHEN T.Table_Ref = 'HEARING'		THEN COALESCE(B.Hearing_Tests_Expected, 0)
						WHEN T.Table_Ref = 'ILOX'			THEN COALESCE(B.ILOX_Tests_Expected, 0)
						WHEN T.Table_Ref = 'QUESTIONNAIRE'	THEN COALESCE(B.Questionnaire_Tests_Expected, 0)
						WHEN T.Table_Ref = 'RESPFIT'		THEN COALESCE(B.RespFit_Tests_Expected, 0)
						WHEN T.Table_Ref = 'SPIROMETRY'		THEN COALESCE(B.Spirometry_Tests_Expected, 0)
						WHEN T.Table_Ref = 'URINESAMPLE'	THEN COALESCE(B.Urine_Sample_Tests_Expected, 0)
						WHEN T.Table_Ref = 'VISION'			THEN COALESCE(B.Vision_Tests_Expected, 0)
						WHEN T.Table_Ref = 'XRAY'			THEN COALESCE(B.XRay_Tests_Expected, 0)
						WHEN T.Table_Ref = 'EXM_CLEARANCE'	THEN (COALESCE(B.Resp_Clearance_Tests_Expected, 0) + COALESCE(B.Other_Clearance_Tests_Expected, 0))
						ELSE 0 END AS TestCount
				, BaseFlowID
				, StateName

		FROM dbo.BATCH B
			LEFT OUTER JOIN
				(
					SELECT	E.ID AS EntityID
							, E.Batch_ID
							, E.Table_Ref
							, EOH.OwnerUserAccountID
							, OwnerDateTime AS StartDate
							, LEAD(DATEADD(s, -1, EOH.OwnerDateTime)) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.OwnerDateTime) AS EndDate
							, S.CreatedDateTime
							, BS.ID	AS BaseFlowID
							, BS.NAME AS StateName
					FROM dbo.EXMFLW_Entities E
						LEFT OUTER JOIN dbo.EXMFLW_EntityOwnershipHistory EOH ON EOH.EntityID = E.ID
						LEFT OUTER JOIN
							(
								SELECT	EntityID
										, CurrentFlowStateID
										, CreatedDateTime
								FROM
								(
									SELECT	EntityID
											, CurrentFlowStateID
											, CreatedDateTime
											, ROW_NUMBER() OVER (PARTITION BY EntityID ORDER BY CreatedDateTime DESC) AS CurrentState
									FROM dbo.EXMFLW_EntityStateHistory
								) Y
								WHERE Y.CurrentState = 1
							) S ON S.EntityID = E.ID 
						LEFT OUTER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
						LEFT OUTER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					WHERE E.Table_Ref NOT IN('BATCH')
				) T ON T.BATCH_ID = B.BATCH_ID
					LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = T.OwnerUserAccountID
														--AND UA.Type = 1
			WHERE CONVERT(DATE, T.StartDate) BETWEEN @PARM_START AND @PARM_STOP
		) F
	WHERE EntityID IS NOT NULL
		AND OwnerUserAccountID IS NOT NULL
	--AND EntityID  in (19481, 19771)
	AND BATCH_ID = '4295342'
	and OwnerUserAccountID = 46 
	ORDER BY DisplayName
			, BatchDate
			, BATCH_ID

SELECT * FROM @TBL_TEMP


--select * FROM dbo.EXMFLW_EntityStateHistory where EntityID = 11549
--select * from dbo.EXMFLW_EntityOwnershipHistory where EntityID = 11549

SELECT	CONVERT(DATE, DATEADD(d, 7 - DATEPART(dw, MAX(BatchDate)), MAX(BatchDate))) AS WE
		, MAX(BatchDate) AS BatchDate
		, MIN(StartDate) AS StartDate
		, BATCH_ID
		, OwnerUserAccountID
		, DisplayName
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
		, CASE WHEN 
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
			  
			  END AS AVG_TIME
		, BaseFlowID
		, StateName
FROM
(
	SELECT	BatchDate
			, StartDate
			, BATCH_ID
			, OwnerUserAccountID
			, DisplayName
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
			, BaseFlowID
			, StateName
	FROM
	(
		SELECT	BatchDate
				, StartDate
				, BATCH_ID
				, OwnerUserAccountID
				, DisplayName
				, Table_Ref
				, Table_Ref1
				, TestCount
				, ElapsedTime
				, BaseFlowID
				, StateName
		FROM @TBL_TEMP
	) X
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
	GROUP BY BatchDate
			, StartDate
			, BATCH_ID
			, OwnerUserAccountID
			, DisplayName
			, BaseFlowID
			, StateName
) A
GROUP BY BATCH_ID
		, OwnerUserAccountID
		, DisplayName
		, BaseFlowID
		, StateName
ORDER BY StartDate
--ORDER BY DisplayName
--		, BatchDate
--		, StartDate