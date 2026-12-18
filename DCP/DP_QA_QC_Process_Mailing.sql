DECLARE @PARM_START		DATETIME
DECLARE	@PARM_STOP		DATETIME
DECLARE @PARM_OWNER		INT -- 0 = ALL
DECLARE @PARM_MailDate	INT	-- 0 = Don't include completed Mail Dates; 1 = Include completed Mail Dates

SET @PARM_START		= '1/1/2017'	
SET	@PARM_STOP		= '9/1/2017'
SET @PARM_OWNER		= 0
SET @PARM_MailDate	= 0

	IF OBJECT_ID('tempdb..#TBL_FlowStates') IS NOT NULL
		DROP TABLE #TBL_FlowStates

	CREATE TABLE #TBL_FlowStates
	(
		PK					INT
		, FlowStateID		INT
		, BaseNameID		INT
		, BaseFlowName		VARCHAR(100)
		, BaseWorkflowID	INT
		, BaseWorkName		VARCHAR(100)
	)

	IF OBJECT_ID('tempdb..#TBL_START') IS NOT NULL
		DROP TABLE #TBL_START

	CREATE TABLE #TBL_START
	(	
		Batch_EntityID				INT
		, EntityID					INT
		, OwnerUserAccountID		INT
		, DCP_Processor				VARCHAR(250)
		, ORG2_ID					VARCHAR(20)
		, ORG2_NAME					VARCHAR(50)
		, ORG9_ID					VARCHAR(20)
		, ORG9_NAME					VARCHAR(50)
		, Service_Type				VARCHAR(20)
		, WO_No						VARCHAR(20)
		, Batch_ID					VARCHAR(20)
		, WO_Status					VARCHAR(20)
		, Service_End_Date			DATETIME
		, DCP_Received				DATETIME
		, Processing_Started_DCP	DATETIME
		, QAQC_Date					DATETIME
		, Mail_Date					DATETIME
		, TTL_Parts					INT
		, Comment_Text				VARCHAR(MAX)
	)

	INSERT INTO #TBL_FlowStates
		SELECT	1 AS PK
				, FS.ID		AS FlowStateID
				, BS.ID		AS BaseNameID
				, BS.Name	AS BaseFlowName
				, FS.BaseWorkflowID
				, BF.Name	AS BaseWorkName
		FROM dbo.EXMFLW_FlowStates FS
			INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
												AND BF.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
		WHERE BS.ID = 75 -- Processing Started (DCP)
			AND FS.Deleted = 0

		UNION ALL
		SELECT 2 AS PK
				, FS.ID		AS FlowStateID
				, BS.ID		AS BaseNameID
				, BS.Name	AS BaseFlowName
				, FS.BaseWorkflowID
				, BF.Name	AS BaseWorkName
		FROM dbo.EXMFLW_FlowStates FS
			INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
												AND BF.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
		WHERE BS.ID = 65 -- Routed to QAQC Team
			AND FS.Deleted = 0

		UNION ALL
		SELECT 3 AS PK
				, FS.ID		AS FlowStateID
				, BS.ID		AS BaseNameID
				, BS.Name	AS BaseFlowName
				, FS.BaseWorkflowID
				, BF.Name	AS BaseWorkName
		FROM dbo.EXMFLW_FlowStates FS
			INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
												AND BF.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
		WHERE BS.ID = 18 -- Routed to DCP Mail Coordinator
			AND FS.Deleted = 0

		UNION ALL
		SELECT 2 AS PK
				, FS.ID		AS FlowStateID
				, BS.ID		AS BaseNameID
				, BS.Name	AS BaseFlowName
				, FS.BaseWorkflowID
				, BF.Name	AS BaseWorkName
		FROM dbo.EXMFLW_FlowStates FS
			INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
												AND BF.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
		WHERE BS.ID = 16 -- Routed to Audiology Review

		UNION ALL
		SELECT 3 AS PK
				, FS.ID		AS FlowStateID
				, BS.ID		AS BaseNameID
				, BS.Name	AS BaseFlowName
				, FS.BaseWorkflowID
				, BF.Name	AS BaseWorkName
		FROM dbo.EXMFLW_FlowStates FS
			INNER JOIN dbo.EXMFLW_BaseFlows BF ON BF.ID = FS.BaseWorkflowID
												AND BF.Deleted = 0
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
		WHERE BS.ID = 22 -- Mailing Date Entered (Audio Review)

	 --SELECT * FROM #TBL_FlowStates

	INSERT INTO #TBL_START
		SELECT	A.Batch_EntityID
				, A.EntityID
				, EOH.OwnerUserAccountID
				, UA.DisplayName
				, C.[Company No_]	AS ORG2_ID
				, C.[Company Name]	AS ORG2_NAME
				, C.No_				AS ORG9_ID
				, C.Name			AS ORG9_NAME
				, A.Service_Type
				, B.WO_No
				, A.Batch_ID
				, S.WO_Status
				, S.Service_End_Date
				, CONVERT(DATETIME, CONVERT(DATE, B.Date_Received_DCP)) AS DCP_Received
				, A.Processing_Started_DCP
				, NULL AS QAQC_Date
				, NULL AS Mail_Date
				, COALESCE(B.MMP_Total_Participants, 0) + COALESCE(B.Hearing_Total_Participants, 0) AS TTL_Parts
				, EC.Comment_Text
		FROM
		(
			SELECT	Batch_EntityID
					, EntityID
					, Service_Type
					, Batch_ID
					, MIN(Processing_Started_DCP) AS Processing_Started_DCP
			FROM
			(
				SELECT	(SELECT ID FROM dbo.EXMFLW_Entities WHERE Batch_ID = E.Batch_ID AND EntityTypeID = 1) AS Batch_EntityID
						, E.ID AS EntityID
						, CASE WHEN E.Table_Ref = 'HEARING' THEN 'Audio' ELSE 'MMP' END AS Service_Type
						, E.Batch_ID
						, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS Processing_Started_DCP
				FROM dbo.EXMFLW_Entities E
					INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.ID
					INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
														AND FS.Deleted = 0
					INNER JOIN #TBL_FlowStates T ON T.FlowStateID = FS.ID
												AND T.BaseWorkflowID = FS.BaseWorkflowID
												AND T.PK = 1
				WHERE E.EntityTypeID NOT IN (1, 8)  -- Do not include Batch (1) or Questionnarie (8)
					AND CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) BETWEEN @PARM_START AND @PARM_STOP
			) X
			GROUP BY Batch_EntityID
					, EntityID
					, Service_Type
					, Batch_ID
		) A
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = A.Batch_ID
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
					ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
			INNER JOIN
				(
					SELECT	EntityID
							, OwnerUserAccountID
							, OwnerDateTime AS StartDate
							, LEAD(DATEADD(ms, -1, OwnerDateTime)) OVER (PARTITION BY EntityID ORDER BY OwnerDateTime) AS EndDate
					FROM dbo.EXMFLW_EntityOwnershipHistory
				) EOH ON EOH.EntityID = A.EntityID
					AND A.Processing_Started_DCP BETWEEN EOH.StartDate AND EOH.EndDate
			INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
												--AND UA.ProcessingSegmentID = 1
			LEFT OUTER JOIN dbo.EXMFLW_EntityComments EC ON EC.EntityID = A.Batch_EntityID
		WHERE (EOH.OwnerUserAccountID IN (@PARM_OWNER) OR 0 IN (@PARM_OWNER))

	--SELECT * FROM #TBL_START

	UPDATE T
	SET T.QAQC_Date = A.QAQC_Date
	FROM #TBL_START T
		INNER JOIN
			(
				SELECT	E.EntityID
						, MIN(CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime))) AS QAQC_Date
				FROM #TBL_START E
					INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.EntityID
					INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
														AND FS.Deleted = 0
					INNER JOIN #TBL_FlowStates T ON T.FlowStateID = FS.ID
												AND T.BaseWorkflowID = FS.BaseWorkflowID
												AND T.PK = 2
				GROUP BY E.EntityID
			) A ON A.EntityID = T.EntityID

	UPDATE T
	SET T.Mail_Date = A.Mail_Date
	FROM #TBL_START T
		INNER JOIN
			(
				SELECT	E.EntityID
						, MIN(CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime))) AS Mail_Date
				FROM #TBL_START E
					INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.EntityID = E.EntityID
					INNER JOIN dbo.EXMFLW_FlowStates FS ON FS.ID = ESH.CurrentFlowStateID
														AND FS.Deleted = 0
					INNER JOIN #TBL_FlowStates T ON T.FlowStateID = FS.ID
												AND T.BaseWorkflowID = FS.BaseWorkflowID
												AND T.PK = 3
				GROUP BY E.EntityID
			) A ON A.EntityID = T.EntityID

	SELECT	OwnerUserAccountID
			, DCP_Processor		
			, ORG2_ID			
			, ORG2_NAME			
			, ORG9_ID			
			, ORG9_NAME			
			, Service_Type		
			, WO_No
			, WO_Status
			, MIN(Service_End_Date) AS Service_End_Date
			, MIN(DCP_Received) AS DCP_Received
			, CASE WHEN MIN(Service_End_Date) > COALESCE(MIN(DCP_Received), GETDATE()) THEN 0 ELSE DATEDIFF(DAY, MIN(Service_End_Date), COALESCE(MIN(DCP_Received), GETDATE())) END AS Field_To_DCP_Recvd
			, MIN(Processing_Started_DCP)	AS Processing_Started_DCP
			, DATEDIFF(DAY, MIN(DCP_Received), COALESCE(MIN(Processing_Started_DCP), GETDATE())) AS DCP_Recvd_To_DCP_Processing
			, MIN(QAQC_Date)		AS QAQC_Date			
			, DATEDIFF(DAY, MIN(Processing_Started_DCP), COALESCE(MIN(QAQC_Date), GETDATE())) AS DCPToQC
			, MIN(Mail_Date)		AS Mail_Date
			, DATEDIFF(DAY, MIN(QAQC_Date), COALESCE(MIN(Mail_Date), GETDATE())) AS QCToMail
			, SUM(TTL_Parts)		AS TTL_Parts		
			, Comment_Text
	FROM #TBL_START
	--WHERE WO_No = '335483'
	GROUP BY OwnerUserAccountID
			, DCP_Processor		
			, ORG2_ID			
			, ORG2_NAME			
			, ORG9_ID			
			, ORG9_NAME			
			, Service_Type		
			, WO_No				
			, WO_Status
			, Comment_Text
	HAVING (MIN(Mail_Date) IS NULL AND @PARM_MailDate = 0) OR @PARM_MailDate = 1
	ORDER BY Service_End_Date
	--HAVING MIN(DCP_StartDate) IS NULL

