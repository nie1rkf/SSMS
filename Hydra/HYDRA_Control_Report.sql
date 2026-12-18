DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = DATEADD (D, (7 - DatePart (DW, CONVERT(DATE, GETDATE()))) - 6, CONVERT(DATE, GETDATE()))
SET @PARM_STOP	= DATEADD (D, 7 - DatePart (DW, CONVERT(DATE, GETDATE())), CONVERT(DATE, GETDATE()))

SET @PARM_START		= '6/19/2016'
SET @PARM_STOP		= '6/25/2016'

DECLARE @TBL_FINAL TABLE
(
	OwnerUserAccountID	INT
	, DisplayName		VARCHAR(250)
	, LastName			VARCHAR(250)
	, FirstName			VARCHAR(250)
	, DTE				DATETIME
	, Batch_ID			VARCHAR(20)
	, BaseStateName		VARCHAR(100)
	, BLOODSAMPLE		DEC(10,2)
	, CLEARANCE			DEC(10,2)
	, CVISIT			DEC(10,2)
	, ECG				DEC(10,2)
	, HEARING			DEC(10,2)
	, ILOX				DEC(10,2)
	, QUESTIONNAIRE		DEC(10,2)
	, RESPFIT			DEC(10,2)
	, SPIROMETRY		DEC(10,2)
	, URINESAMPLE		DEC(10,2)
	, VISION			DEC(10,2)
	, XRAY				DEC(10,2)
	, TOT_TIME			DEC(10,2)
)

;WITH CTE
AS
(
	SELECT	FS.BaseWorkflowID
			, FS.ProcessingSegmentID
			, FS.ID AS FlowStateID
			, FST.TargetFlowStateID
	FROM dbo.EXMFLW_FlowStates FS
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST ON FST.FlowStateID = FS.ID
		INNER JOIN dbo.EXMFLW_ProcessingSegmentMetricPoints MP ON MP.BaseWorkflowID = FS.BaseWorkflowID
															AND MP.ProcessingSegmentID = FS.ProcessingSegmentID
															AND MP.StartFlowStateID = FS.ID
	UNION ALL
	SELECT	FS.BaseWorkflowID
			, FS.ProcessingSegmentID
			, FS.ID AS FlowStateID
			, FST.TargetFlowStateID
	FROM dbo.EXMFLW_FlowStates FS
		INNER JOIN dbo.EXMFLW_FlowStateTransitions FST ON FST.FlowStateID = FS.ID
		INNER JOIN CTE ON CTE.BaseWorkflowID = FS.BaseWorkflowID
						AND CTE.ProcessingSegmentID = FS.ProcessingSegmentID
						AND CTE.TargetFlowStateID = FST.FlowStateID
)
/*
 --INSERT INTO @TBL_FINAL
	SELECT	OwnerUserAccountID
			, DisplayName
			, LastName
			, FirstName
			, CONVERT(DATE, ESH_StartDate) AS DTE
			, Batch_ID
			, BaseStateName
			, COALESCE(SUM([BLOODSAMPLE]), 0)	AS [BLOODSAMPLE]
			, COALESCE(SUM([EXM_CLEARANCE]), 0)	AS [CLEARANCE]
			, COALESCE(SUM([CVISIT]), 0)		AS [CVISIT]
			, COALESCE(SUM([ECG]), 0)			AS [ECG]
			, COALESCE(SUM([HEARING]), 0)		AS [HEARING]
			, COALESCE(SUM([ILOX]), 0)			AS [ILOX]
			, COALESCE(SUM([QUESTIONNAIRE]), 0)	AS [QUESTIONNAIRE]
			, COALESCE(SUM([RESPFIT]), 0)		AS [RESPFIT]
			, COALESCE(SUM([SPIROMETRY]), 0)	AS [SPIROMETRY]
			, COALESCE(SUM([URINESAMPLE]), 0)	AS [URINESAMPLE]
			, COALESCE(SUM([VISION]), 0)		AS [VISION]
			, COALESCE(SUM([XRAY]), 0)			AS [XRAY]
			, COALESCE(SUM([SPIROMETRY]), 0) + COALESCE(SUM([CVISIT]), 0) + COALESCE(SUM([RESPFIT]), 0)
			  + COALESCE(SUM([EXM_CLEARANCE]), 0) + COALESCE(SUM([XRAY]), 0) + COALESCE(SUM([URINESAMPLE]), 0)	
			  + COALESCE(SUM([HEARING]), 0) + COALESCE(SUM([ECG]), 0) + COALESCE(SUM([ILOX]), 0)			
			  + COALESCE(SUM([QUESTIONNAIRE]), 0) + COALESCE(SUM([VISION]), 0) + COALESCE(SUM([BLOODSAMPLE]), 0) AS TOT_TIME
	FROM
	(
*/	
		--SELECT	X.EntityID
		--		, UA.ID AS OwnerUserAccountID
		SELECT  UA.DisplayName
				, UA.LastName
				, UA.FirstName
				, X.WO_No
				, X.Batch_ID
				, EOH.StartDate
				, EOH.EndDate
				--, X.ESH_StartDate
				--, X.ESH_EndDate
				--, X.A_StartFlowStateID
				--, X.C_FlowStateID
				--, X.B_EndFlowStateID
				, X.BaseStateName
				, X.TEST_Category
				, dbo.uf_EXM_ProcessingTimeElapsed(CASE WHEN EOH.StartDate > X.ESH_StartDate THEN EOH.StartDate ELSE X.ESH_StartDate END, CASE WHEN EOH.EndDate < X.ESH_EndDate THEN EOH.EndDate ELSE X.ESH_EndDate END) AS ESH_Time_Diff_MINS
				, ROUND(dbo.uf_EXM_ProcessingTimeElapsed(CASE WHEN EOH.StartDate > X.ESH_StartDate THEN EOH.StartDate ELSE X.ESH_StartDate END, CASE WHEN EOH.EndDate < X.ESH_EndDate THEN EOH.EndDate ELSE X.ESH_EndDate END) / 60, 2) AS ESH_Time_Diff_HRS
		FROM
		(
			SELECT	E.ID AS EntityID
					, b1.WO_No
					, E.Batch_ID
					, E.Table_Ref AS TEST_Category
					, BS.Name AS BaseStateName
					, ESH.CreatedDateTime	AS ESH_StartDate
					, A.StartFlowStateID	AS A_StartFlowStateID
					, B.EndFlowStateID		AS B_EndFlowStateID
					, C.FlowStateID			AS C_FlowStateID
					, CASE WHEN ESH.CurrentFlowStateID = B.EndFlowStateID THEN ESH.CreatedDateTime
						ELSE LEAD(DATEADD(ms, -1, ESH.CreatedDateTime)) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.CreatedDateTime) END AS ESH_EndDate
			FROM dbo.EXMFLW_Entities E
				inner join dbo.BATCH b1 on b1.BATCH_ID = E.Batch_ID
				INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
				INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
													AND FS.Deleted = 0
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
													AND BS.Deleted = 0
				INNER JOIN
					(
						SELECT DISTINCT BaseWorkflowID
								, ProcessingSegmentID
								, FlowStateID
						FROM CTE
					) C ON C.BaseWorkflowID = FS.BaseWorkflowID
						AND C.ProcessingSegmentID = FS.ProcessingSegmentID
						AND C.FlowStateID = FS.ID
				LEFT OUTER JOIN
					(
						SELECT	DISTINCT BaseWorkflowID
								, ProcessingSegmentID
								, StartFlowStateID
						FROM dbo.EXMFLW_ProcessingSegmentMetricPoints
					) A ON A.BaseWorkflowID = FS.BaseWorkflowID
						AND A.ProcessingSegmentID = FS.ProcessingSegmentID
						AND A.StartFlowStateID = FS.ID

				LEFT OUTER JOIN
					(
						SELECT	DISTINCT BaseWorkflowID
								, ProcessingSegmentID
								, EndFlowStateID
						FROM dbo.EXMFLW_ProcessingSegmentMetricPoints
					) B ON B.BaseWorkflowID = FS.BaseWorkflowID
						AND B.ProcessingSegmentID = FS.ProcessingSegmentID
						AND B.EndFlowStateID = FS.ID

			WHERE E.EntityTypeID NOT IN (1)
				AND FS.ProcessingSegmentID IS NOT NULL
				and b1.wo_no in ('486093', '525083', '492802')

		) X
			inner JOIN
				(
					SELECT	EntityID
							, OwnerUserAccountID
							, OwnerDateTime AS StartDate
							, LEAD(OwnerDateTime) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime) AS EndDate
							--, LEAD(DATEADD(ms, -1, OwnerDateTime)) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime) AS EndDate
					FROM dbo.EXMFLW_EntityOwnershipHistory
				) EOH ON EOH.EntityID = X.EntityID
					AND (X.ESH_StartDate BETWEEN EOH.StartDate AND EOH.EndDate
							OR X.ESH_EndDate BETWEEN EOH.StartDate AND EOH.EndDate
							OR (X.ESH_StartDate >= EOH.StartDate AND EOH.EndDate IS NULL)
							OR (X.ESH_EndDate >= EOH.StartDate AND EOH.EndDate IS NULL))
			LEFT OUTER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
		where UA.ID = 194
		--WHERE UA.Type = 1
		--	AND UA.Deleted = 0
		--	AND OwnerUserAccountID = 101
		order by WO_No, Batch_ID, EndDate
/*	) A
		PIVOT
		(
			SUM(ESH_Time_Diff_MINS) FOR TEST_Category IN ([SPIROMETRY], [CVISIT], [RESPFIT], [EXM_CLEARANCE], [XRAY], [URINESAMPLE]
														, [HEARING], [ECG], [ILOX], [QUESTIONNAIRE], [VISION], [BLOODSAMPLE])
		) P
	WHERE OwnerUserAccountID <> 91
	GROUP BY OwnerUserAccountID
			, DisplayName
			, LastName
			, FirstName
			, CONVERT(DATE, ESH_StartDate)
			, Batch_ID
			, BaseStateName

	--HAVING COALESCE(SUM([SPIROMETRY]), 0) + COALESCE(SUM([CVISIT]), 0) + COALESCE(SUM([RESPFIT]), 0)
	--		+ COALESCE(SUM([EXM_CLEARANCE]), 0) + COALESCE(SUM([XRAY]), 0) + COALESCE(SUM([URINESAMPLE]), 0)	
	--		+ COALESCE(SUM([HEARING]), 0) + COALESCE(SUM([ECG]), 0) + COALESCE(SUM([ILOX]), 0)			
	--		+ COALESCE(SUM([QUESTIONNAIRE]), 0) + COALESCE(SUM([VISION]), 0) + COALESCE(SUM([BLOODSAMPLE]), 0) > 0

INSERT INTO @TBL_FINAL
	SELECT	0					AS OwnerUserAccountID	
			, 'Overall Total'	AS DisplayName		
			, '0'				AS LastName
			, '0'				AS FirstName			
			, DTE				AS DTE
			, CONVERT(VARCHAR(20), COUNT(DISTINCT Batch_ID)) AS Batch_ID
			, CASE WHEN HEARING  > 0 THEN 'AUDIO' ELSE 'MMP' END AS BaseStateName		
			, COALESCE(SUM([BLOODSAMPLE]), 0)	AS [BLOODSAMPLE]
			, COALESCE(SUM([CLEARANCE]), 0)		AS [CLEARANCE]
			, COALESCE(SUM([CVISIT]), 0)		AS [CVISIT]
			, COALESCE(SUM([ECG]), 0)			AS [ECG]
			, COALESCE(SUM([HEARING]), 0)		AS [HEARING]
			, COALESCE(SUM([ILOX]), 0)			AS [ILOX]
			, COALESCE(SUM([QUESTIONNAIRE]), 0)	AS [QUESTIONNAIRE]
			, COALESCE(SUM([RESPFIT]), 0)		AS [RESPFIT]
			, COALESCE(SUM([SPIROMETRY]), 0)	AS [SPIROMETRY]
			, COALESCE(SUM([URINESAMPLE]), 0)	AS [URINESAMPLE]
			, COALESCE(SUM([VISION]), 0)		AS [VISION]
			, COALESCE(SUM([XRAY]), 0)			AS [XRAY]
			, COALESCE(SUM(TOT_TIME), 0)		AS TOT_TIME		
	FROM @TBL_FINAL
	GROUP BY DTE
			, CASE WHEN HEARING  > 0 THEN 'AUDIO' ELSE 'MMP' END

SELECT *
FROM @TBL_FINAL
WHERE OwnerUserAccountID = 101
ORDER BY LastName
		, FirstName
		, DTE
		, Batch_ID
*/