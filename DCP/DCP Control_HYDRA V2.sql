DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_BATCHID	VARCHAR(20)

SET @PARM_START		= '6/19/2016'
SET @PARM_STOP		= '6/25/2016'
--SET @PARM_BATCHID	= '4298622'

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
   DROP TABLE #TBL_TEMP

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
   DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_TEMP
(
	EntityID				INT
	, OwnerUserAccountID	INT
	, StartDate				DATETIME
	, EndDate				DATETIME
)

CREATE TABLE #TBL_FINAL
(
	EntityID				INT
	, Batch_ID				VARCHAR(20)
	, Table_Ref				VARCHAR(128)
	, Table_Ref1			VARCHAR(128)
	, OwnerUserAccountID	INT
	, DisplayName			VARCHAR(250)
	, StartDate				DATETIME
	, EndDate				DATETIME
	, TestCount				INT
	, ElapsedTime			DEC(10,2)
	, BaseFlowID			INT
	, StateName				VARCHAR(100)
)

INSERT INTO #TBL_TEMP
	SELECT	EntityID
			, OwnerUserAccountID
			, StartDate
			, EndDate
	FROM
	(
		SELECT	EntityID
				, OwnerUserAccountID
				, OwnerDateTime AS StartDate
				--, COALESCE(LEAD(DATEADD(ms, -2, OwnerDateTime)) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime), OwnerDateTime) AS EndDate
				, COALESCE(LEAD(OwnerDateTime) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime), OwnerDateTime) AS EndDate
		FROM dbo.EXMFLW_EntityOwnershipHistory
	) T
	WHERE CONVERT(DATE, T.EndDate) BETWEEN @PARM_START AND @PARM_STOP
		AND T.EntityID = 191580

--SELECT * FROM #TBL_TEMP ORDER BY StartDate

INSERT INTO #TBL_FINAL
	SELECT	T.EntityID
			, B.BATCH_ID
			, T.Table_Ref
			, T.Table_Ref + CONVERT(VARCHAR(5), DENSE_RANK() OVER (PARTITION BY T.Table_Ref ORDER BY Table_Ref)) AS Table_Ref1
			, T.OwnerUserAccountID
			, UA.DisplayName
			, T.StartDate
			, T.EndDate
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
			, ROUND((ElapsedTime * 1.0) / 60, 2) AS ElapsedTime
			, BS.ID	AS BaseFlowID
			, BS.NAME AS StateName
	FROM dbo.BATCH B
		INNER JOIN
			(
				SELECT	E.ID AS EntityID
						, E.Batch_ID
						, E.Table_Ref
						, A.OwnerUserAccountID
						, CONVERT(DATE, MIN(A.StartDate)) AS StartDate
						, CONVERT(DATE, MAX(A.EndDate)) AS EndDate
						, SUM(dbo.uf_EXM_ProcessingTimeElapsed(A.StartDate, A.EndDate)) AS ElapsedTime
				FROM dbo.EXMFLW_Entities E
					INNER JOIN
						(	
							SELECT	EOH1.EntityID
									, EOH1.OwnerUserAccountID
									, EOH1.StartDate
									, EOH1.EndDate
							FROM
							(
								SELECT	EOH.EntityID
										, EOH.OwnerUserAccountID
										, EOH.OwnerDateTime AS StartDate
										, COALESCE(LEAD(DATEADD(ms, -2, EOH.OwnerDateTime)) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.OwnerDateTime), EOH.OwnerDateTime) AS EndDate
								FROM dbo.EXMFLW_EntityOwnershipHistory EOH
									INNER JOIN 
										(
											SELECT DISTINCT EntityID
											FROM #TBL_TEMP 
										) T ON T.EntityID = EOH.EntityID
							) EOH1
								INNER JOIN #TBL_TEMP T1 ON T1.EntityID = EOH1.EntityID
														AND T1.OwnerUserAccountID = EOH1.OwnerUserAccountID
							WHERE CONVERT(DATE, EOH1.EndDate) < @PARM_STOP
						) A ON A.EntityID = E.ID
				WHERE E.Table_Ref <> 'BATCH'
				GROUP BY E.ID
						, E.Batch_ID
						, E.Table_Ref
						, A.OwnerUserAccountID
			) T ON T.Batch_ID = B.BATCH_ID
			LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = T.OwnerUserAccountID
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
				) S ON S.EntityID = T.EntityID 
			LEFT OUTER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = S.CurrentFlowStateID
			LEFT OUTER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID

--	SELECT * FROM #TBL_FINAL 

SELECT	CONVERT(DATE, DATEADD(d, 7 - DATEPART(dw, EndDate), EndDate)) AS WE
		, StartDate
		, EndDate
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
		--, StateName
		, STUFF(
				(	SELECT DISTINCT ', ' + StateName
					FROM #TBL_FINAL 
					WHERE Batch_ID = A.BATCH_ID 
					FOR XML PATH('')),1,1,''
				) AS StateName
FROM
(
	SELECT	EndDate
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
			--, StateName
	FROM
	(
		SELECT	EndDate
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
		FROM #TBL_FINAL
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
	GROUP BY EndDate
			, StartDate
			, BATCH_ID
			, OwnerUserAccountID
			, DisplayName
			, BaseFlowID
			, StateName
) A
--where Batch_ID = @PARM_BATCHID
GROUP BY EndDate
		, StartDate
		, BATCH_ID
		, OwnerUserAccountID
		, DisplayName
		--, StateName
ORDER BY DisplayName
		, EndDate


