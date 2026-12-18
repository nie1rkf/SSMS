DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = DATEADD(WEEK, -1, DATEADD(DAY, - DATEPART(DW, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
SET @PARM_STOP	= DATEADD(DAY, 7 - DATEPART(DW, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
    DROP TABLE #TBL_TEMP

CREATE TABLE #TBL_TEMP
(
	EntityID			INT
	, Table_Ref			VARCHAR(128)
	, Batch_ID			VARCHAR(208)
	, DCP_ID			INT
	, DCP_Name			VARCHAR(250)
	, StartDate			DATETIME
	, EndDate			DATETIME
	, ESH_StartDate		DATETIME
	, ESH_EndDate		DATETIME
	, BaseStateID		INT
	, BaseStateName		VARCHAR(100)
	, Routed_CT			INT
	, Routed			DATETIME
	, Pending_CT		INT
	, Pending			DATETIME
	, Assigned_CT		INT
	, Assigned			DATETIME
	, Start_Review_CT	INT
	, Start_Review		DATETIME
	, Completed_CT		INT
	, Completed			DATETIME
	, Rt_Scheduler_CT	INT
	, Rt_Scheduler		DATETIME
	, Gen_Reports_CT	INT
	, Gen_Reports		DATETIME
	, Recycled_CT		INT
	, Recycled			DATETIME
)

INSERT INTO #TBL_TEMP
	SELECT	T.EntityID			
			, T.Table_Ref			
			, T.Batch_ID
			, EOH.DCP_ID		
			, EOH.DCP_NAME
			, EOH.StartDate
			, EOH.EndDate
			, T.ESH_StartDate		
			, T.ESH_EndDate		
			, T.BaseStateID		
			, T.BaseStateName		
			, T.Routed_CT			
			, T.Routed			
			, T.Pending_CT		
			, T.Pending			
			, T.Assigned_CT		
			, T.Assigned			
			, T.Start_Review_CT	
			, T.Start_Review		
			, T.Completed_CT		
			, T.Completed			
			, T.Rt_Scheduler_CT	
			, T.Rt_Scheduler		
			, T.Gen_Reports_CT	
			, T.Gen_Reports		
			, T.Recycled_CT	
			, T.Recycled		
		FROM
		(
			SELECT	E.ID AS EntityID
					, E.Table_Ref
					, E.Batch_ID
					, DATEADD(ms, -DATEPART(ms, ESH.CreatedDateTime), ESH.CreatedDateTime) AS ESH_StartDate
					, LEAD(DATEADD(s, -1, DATEADD(ms, -DATEPART(ms, ESH.CreatedDateTime), ESH.CreatedDateTime))) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) AS ESH_EndDate
					--, ESH.CreatedDateTime AS ESH_StartDate
					--, LEAD(ESH.CreatedDateTime) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) AS ESH_EndDate
					, BS.ID	AS BaseStateID
					, BS.Name	AS BaseStateName
					, CASE WHEN BS.id = 17 THEN 1 ELSE 0 END AS Routed_CT
					, CASE WHEN BS.id = 17 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Routed
					, CASE WHEN BS.id = 24 THEN 1 ELSE 0 END AS Pending_CT
					, CASE WHEN BS.id = 24 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Pending
					, CASE WHEN BS.id = 25 THEN 1 ELSE 0 END AS Assigned_CT
					, CASE WHEN BS.id = 25 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Assigned
					, CASE WHEN BS.id = 77 THEN 1 ELSE 0 END AS Start_Review_CT
					, CASE WHEN BS.id = 77 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Start_Review
					, CASE WHEN BS.id = 26 THEN 1 ELSE 0 END AS Completed_CT
					, CASE WHEN BS.id = 26 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Completed
					, CASE WHEN BS.id = 40 THEN 1 ELSE 0 END AS Rt_Scheduler_CT
					, CASE WHEN BS.id = 40 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Rt_Scheduler
					, CASE WHEN BS.id = 27 THEN 1 ELSE 0 END AS Gen_Reports_CT
					, CASE WHEN BS.id = 27 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Gen_Reports
					, CASE WHEN BS.id = 71 THEN 1 ELSE 0 END AS Recycled_CT
					, CASE WHEN BS.id = 71 THEN CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) END AS Recycled
			FROM dbo.EXMFLW_BaseFlows BF
				INNER JOIN dbo.EXMFLW_Entities E ON E.EntityTypeID = BF.EntityTypeID
												AND E.BaseWorkflowID = BF.ID
				INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
				INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
													--AND FS.ProcessingSegmentID = 3
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID				
													AND BS.id  IN (17, 24, 25, 26, 40, 27, 71, 77)
			WHERE BF.EntityTypeID = 14 -- EXM_Clearance
				AND BF.Deleted = 0
				AND CONVERT(DATE, ESH.CreatedDateTime) BETWEEN @PARM_START AND @PARM_STOP
		) T
			LEFT OUTER JOIN 
				(
					SELECT	EH.EntityID
							, UA.ID				AS DCP_ID
							, UA.DisplayName	AS DCP_NAME
							, DATEADD(ms, -DATEPART(ms, EH.OwnerDateTime), EH.OwnerDateTime) AS StartDate
							, LEAD(DATEADD(s, -1, DATEADD(ms, -DATEPART(ms, EH.OwnerDateTime), EH.OwnerDateTime))) OVER (PARTITION BY EH.EntityID ORDER BY EH.OwnerDateTime) AS EndDate
							--, EH.OwnerDateTime AS StartDate
							--, LEAD(EH.OwnerDateTime) OVER (PARTITION BY EH.EntityID ORDER BY EH.OwnerDateTime) AS EndDate
					FROM dbo.EXMFLW_EntityOwnershipHistory EH
						INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EH.OwnerUserAccountID
				) EOH ON EOH.EntityID = T.EntityID
					AND (T.ESH_StartDate BETWEEN EOH.StartDate AND EOH.EndDate)
		WHERE EOH.DCP_ID IS NOT NULL

SELECT	A.DCP_ID
		, A.DCP_Name
		, A.WE
		, A.DTE
		--, SUM(A.Routed)			AS Routed
		--, SUM(A.Pending)		AS Pending
		, SUM(A.Assigned)		AS Assigned
		, SUM(A.Start_Review)	AS Start_Review
		, SUM(A.Completed)		AS Completed
		, SUM(A.Rt_Scheduler)	AS Rt_Scheduler
		, SUM(A.Gen_Reports)	AS Gen_Reports
		, SUM(A.Recycled)		AS Recycled
		, SUM(COALESCE(B.Not_Completed, 0)) AS Not_Completed
FROM
(
	SELECT	DCP_ID
			, DCP_Name
			, DATEADD(DAY, 7 - DATEPART(DW, CONVERT(DATETIME, CONVERT(DATE, StartDate))), CONVERT(DATETIME, CONVERT(DATE, StartDate))) AS WE
			, CONVERT(DATETIME, CONVERT(DATE, StartDate)) AS DTE
			, EntityID
			, SUM([17])	AS Routed
			, SUM([24])	AS Pending
			, SUM([25])	AS Assigned
			, SUM([77])	AS Start_Review
			, SUM([26])	AS Completed
			, SUM([40])	AS Rt_Scheduler
			, SUM([27])	AS Gen_Reports
			, SUM([71])	AS Recycled
	FROM #TBL_TEMP
	PIVOT (COUNT(Batch_ID) FOR BaseStateID IN ([17], [24], [25], [26], [40], [27], [71], [77])) P
	--WHERE EntityID = 224184
	GROUP BY DCP_ID
			, DCP_Name
			, DATEADD(DAY, 7 - DATEPART(DW, CONVERT(DATETIME, CONVERT(DATE, StartDate))), CONVERT(DATETIME, CONVERT(DATE, StartDate)))
			, CONVERT(DATETIME, CONVERT(DATE, StartDate))
			, EntityID
) A
	LEFT OUTER JOIN
		(
			SELECT	EntityID
				, 1 AS Not_Completed			
			FROM #TBL_TEMP				
			GROUP BY EntityID
			HAVING MAX(Completed) IS NULL
				AND MAX(Gen_Reports) IS NULL
		) B ON B.EntityID = A.EntityID
WHERE A.DCP_ID IN (51, 62, 49, 8, 14)
GROUP BY A.DCP_ID
		, A.DCP_Name
		, A.WE
		, A.DTE
ORDER BY A.DCP_Name
		, A.DTE