DECLARE @PARM_START		DATETIME
DECLARE	@PARM_STOP		DATETIME
DECLARE @PARM_SERVICES	VARCHAR(20)

SET @PARM_START		= '8/1/2020'	
SET	@PARM_STOP		= '9/26/2020'
SET @PARM_SERVICES	= 'AUDIO'

DECLARE @VAR_CurrentDate	DATETIME
SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Entities'))
DROP TABLE #TBL_Entities;

CREATE TABLE #TBL_Entities
(
	 WO_No					VARCHAR(20)
	, Company_No			VARCHAR(30)
	, Company_Name			VARCHAR(50)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(50)
	, WO_Status				VARCHAR(20)
	, EntityID				INT
	, Service_Type			VARCHAR(20)
	, Batch_ID				VARCHAR(20)
	, Service_Date			DATETIME
	, DCP_Received_Date		DATETIME
)

	IF OBJECT_ID('tempdb..#TBL_FlowStates') IS NOT NULL
		DROP TABLE #TBL_FlowStates

	CREATE TABLE #TBL_FlowStates
	(
		PK					INT
		, FlowStateID		INT
		, BaseNameID		INT
		, BaseFlowName		VARCHAR(100)
		, BaseWorkflowID	INT
		, BaseWorkName		VARCHAR(128)
	)

INSERT INTO #TBL_Entities
	SELECT	WOH.No_					AS WO_No
			, C.[Company No_]		AS Company_No
			, C.[Company Name]		AS Company_Name
			, WOH.[Customer No_]	AS Customer_No
			, WOH.[Customer Name]	AS Customer_Name
			, S.WO_Status			AS WO_Status
			, E.ID					AS EntityID
			, CASE WHEN E.Table_Ref = 'EXM_CLEARANCE' THEN 'CLEARANCE' ELSE E.Table_Ref END AS Service_Type
			, E.Batch_ID			AS Batch_ID
			, S.Service_Date		AS Service_Date
			, B.Date_Received_DCP	AS DCP_Received_Date
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.BATCH B
				INNER JOIN dbo.EXMFLW_Entities E ON E.BATCH_ID = B.Batch_ID
												AND E.EntityTypeID NOT IN (1, 8)
			ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'VERBAL', 'REQUESTED')
		AND WOH.[Account Administrator] <> 'SVCDATA.CREATEWO'
		--AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		AND WOH.service_type IN (@PARM_SERVICES)

SELECT	 UA.DCP_Processor
		, E.WO_No					
		, E.Company_No			
		, E.Company_Name			
		, E.Customer_No			
		, E.Customer_Name			
		, E.WO_Status				
		, COALESCE(E.Service_Type, 'NO UPLOAD') AS Service_Type
		, E.Batch_ID				
		, E.Service_Date			
		, E.DCP_Received_Date
		, CASE WHEN E.Service_Date > COALESCE(E.DCP_Received_Date, @VAR_CurrentDate) THEN 0 ELSE dbo.uf_EXM_ProcessingDaysElapsed(E.Service_Date,  E.DCP_Received_Date) END AS Field_To_DCP_Recvd
		
		, ESH3.Assigned_Date
		, CASE	WHEN E.DCP_Received_Date IS NULL AND ESH3.Assigned_Date IS NOT NULL THEN dbo.uf_EXM_ProcessingDaysElapsed(E.Service_Date , ESH3.Assigned_Date) 
				WHEN E.DCP_Received_Date IS NULL AND ESH3.Assigned_Date IS NULL THEN NULL
				ELSE dbo.uf_EXM_ProcessingDaysElapsed(E.DCP_Received_Date, ESH3.Assigned_Date) END AS DCP_Recvd_To_DCP_Assigned
		
		, ESH75.Process_Start_Date
		, CASE WHEN ESH3.Assigned_Date IS NULL THEN NULL ELSE dbo.uf_EXM_ProcessingDaysElapsed(ESH3.Assigned_Date , ESH75.Process_Start_Date) END AS DCP_Assigned_To_DCP_Processing

		, ESH16.Audiology_Review_Date
		, CASE WHEN ESH75.Process_Start_Date IS NULL OR E.Service_Type <> 'HEARING' THEN NULL ELSE dbo.uf_EXM_ProcessingDaysElapsed(ESH75.Process_Start_Date, ESH16.Audiology_Review_Date) END AS DP_Processing_To_Audiology

		, ESH17.ProSvcs_Review_Date
		, CASE WHEN ESH17.ProSvcs_Review_Date IS NULL THEN NULL ELSE dbo.uf_EXM_ProcessingDaysElapsed(ESH75.Process_Start_Date, ESH17.ProSvcs_Review_Date) END AS DP_Processing_To_ProSvcs

		, ESH65.QC_Review_Date
		, CASE WHEN ESH65.QC_Review_Date IS NULL THEN NULL ELSE dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(ESH16.Audiology_Review_Date, ESH17.ProSvcs_Review_Date, ESH75.Process_Start_Date), ESH65.QC_Review_Date) END AS DP_Processing_To_QAQC

		, ESH18.To_Mail_Coord_Date
		, CASE WHEN ESH18.To_Mail_Coord_Date IS NULL THEN NULL ELSE dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(ESH65.QC_Review_Date, ESH16.Audiology_Review_Date, ESH17.ProSvcs_Review_Date, ESH75.Process_Start_Date), ESH18.To_Mail_Coord_Date) END AS QC_To_Mail_Coord

		, ESH22.Mailing_Date
		, CASE	WHEN ESH18.To_Mail_Coord_Date IS NULL AND ESH22.Mailing_Date IS NULL THEN NULL 
				WHEN ESH18.To_Mail_Coord_Date IS NULL AND ESH22.Mailing_Date IS NOT NULL THEN dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(ESH65.QC_Review_Date, ESH17.ProSvcs_Review_Date, ESH16.Audiology_Review_Date, ESH75.Process_Start_Date) , ESH22.Mailing_Date)
				ELSE dbo.uf_EXM_ProcessingDaysElapsed(ESH18.To_Mail_Coord_Date, COALESCE(ESH22.Mailing_Date, @VAR_CurrentDate)) END AS Mail_Coord_To_Mail

		, dbo.uf_EXM_ProcessingDaysElapsed(E.Service_Date, COALESCE(ESH22.Mailing_Date, @VAR_CurrentDate)) AS AGING

--select distinct e.WO_No
FROM #TBL_Entities E
	LEFT OUTER JOIN 
		(	
			SELECT	WO_No
					, BATCH_ID
					, DCP_Processor_ID
					, DCP_Processor
			FROM
			(	
				SELECT DISTINCT B.WO_No
						, B.BATCH_ID
						, E.CurrentBaseStateID
						, BS.Name AS BaseStateName
						, BS.State_Comparison_Weight
						, UA.ID AS DCP_Processor_ID
						, UA.DisplayName AS DCP_Processor
						, ROW_NUMBER() OVER (PARTITION BY B.WO_No, B.BATCH_ID ORDER BY BS.State_Comparison_Weight) AS ROWNO
				FROM dbo.BATCH B
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
													AND E.Table_Ref = 'BATCH'
					INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
					INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
			) X
			WHERE ROWNO = 1
		) UA ON UA.WO_No = E.WO_No
			AND UA.BATCH_ID = E.BATCH_ID

	-- 3 - Initially Assigned (DCP)
	LEFT OUTER JOIN 
		(
			SELECT	ESH.EntityID
					, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS Assigned_Date
			FROM dbo.EXMFLW_EntityStateHistory ESH
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
												AND BS.ID = 3
				ON FS.ID = ESH.CurrentFlowStateID
			
		) ESH3 ON ESH3.EntityID = E.EntityID
		
	-- 75 - Processing Started (DCP)
	LEFT OUTER JOIN 
		(
			SELECT	ESH.EntityID
					, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS Process_Start_Date
			FROM dbo.EXMFLW_EntityStateHistory ESH
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
												AND BS.ID = 75
				ON FS.ID = ESH.CurrentFlowStateID
			
		) ESH75 ON ESH75.EntityID = E.EntityID

	-- 16=Routed to Audiology Review
	LEFT OUTER JOIN 
		(
			SELECT	ESH.EntityID
					, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS Audiology_Review_Date
			FROM dbo.EXMFLW_EntityStateHistory ESH
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
												AND BS.ID = 16
				ON FS.ID = ESH.CurrentFlowStateID
			
		) ESH16 ON ESH16.EntityID = E.EntityID

	-- 17=Routed to Clearance Review
	LEFT OUTER JOIN 
		(
			SELECT	ESH.EntityID
					, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS ProSvcs_Review_Date
			FROM dbo.EXMFLW_EntityStateHistory ESH
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
												AND BS.ID = 17
				ON FS.ID = ESH.CurrentFlowStateID
		) ESH17 ON ESH17.EntityID = E.EntityID

	-- 65=Routed to QAQC Team
	LEFT OUTER JOIN 
		(
			SELECT	ESH.EntityID
					, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS QC_Review_Date
			FROM dbo.EXMFLW_EntityStateHistory ESH
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
												AND BS.ID = 65
				ON FS.ID = ESH.CurrentFlowStateID
		) ESH65 ON ESH65.EntityID = E.EntityID

	-- 18 = Routed to DCP Mail Coordinator
	LEFT OUTER JOIN 
		(
			SELECT	ESH.EntityID
					, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS To_Mail_Coord_Date
			FROM dbo.EXMFLW_EntityStateHistory ESH
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
												AND BS.ID = 18
				ON FS.ID = ESH.CurrentFlowStateID
		) ESH18 ON ESH18.EntityID = E.EntityID

	-- 22 = Mailing Date Entered (Audio Review); 29 = Mailing Date Entered (Mailroom)
	LEFT OUTER JOIN 
		(
			SELECT	ESH.EntityID
					, CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) AS Mailing_Date
			FROM dbo.EXMFLW_EntityStateHistory ESH
				INNER JOIN dbo.EXMFLW_FlowStates FS
				INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
												AND BS.Deleted = 0
												AND BS.ID IN (22, 29)
				ON FS.ID = ESH.CurrentFlowStateID
		) ESH22 ON ESH22.EntityID = E.EntityID
where e.WO_No = '504066'
--ORDER BY E.Service_Date 
