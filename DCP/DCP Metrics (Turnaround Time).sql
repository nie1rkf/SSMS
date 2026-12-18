DECLARE @PARM_PERIOD	VARCHAR(31)
SET @PARM_PERIOD = 'Period 4 2026'

DECLARE @PARM_START	 DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)
SET @PARM_STOP = (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @PARM_PERIOD)

DECLARE @VAR_CurrentDate	DATETIME
SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Entities'))
DROP TABLE #TBL_Entities;

CREATE TABLE #TBL_Entities
(
	EntityID				INT
	, WO_No					VARCHAR(20)
	, Batch_ID				VARCHAR(20)
	, Service_Type			VARCHAR(20)
	, Test_Category_Sort	INT
	, Test_Category			VARCHAR(20)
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
	SELECT	E.ID			AS EntityID
			, WOH.No_		AS WO_No
			, E.Batch_ID	AS Batch_ID
			, WOH.service_type AS Service_Type
			, CASE E.Table_Ref
				WHEN 'BLOODSAMPLE'		THEN 1
				WHEN 'EXM_CLEARANCE'	THEN 2
				WHEN 'CVISIT'			THEN 3
				WHEN 'HEARING'			THEN 4
				WHEN 'ILOX'				THEN 5
				WHEN 'QUESTIONNAIRE'	THEN 6
				WHEN 'RESPFIT'			THEN 7
				WHEN 'SPIROMETRY'		THEN 8
				WHEN 'URINESAMPLE'		THEN 9
				WHEN 'VISION'			THEN 10
				WHEN 'XRAY'				THEN 11 ELSE 0 END AS Test_Category_Sort
			, CASE E.Table_Ref
				WHEN 'BLOODSAMPLE'		THEN 'Blood'
				WHEN 'CVISIT'			THEN 'Vitals'
				WHEN 'HEARING'			THEN 'Audio'
				WHEN 'ILOX'				THEN 'Ilox'
				WHEN 'QUESTIONNAIRE'		THEN 'Quest'
				WHEN 'RESPFIT'			THEN 'RespFit'
				WHEN 'SPIROMETRY'		THEN 'PFT'
				WHEN 'URINESAMPLE'		THEN 'Urine'
				WHEN 'VISION'			THEN 'Vision'
				WHEN 'XRAY'				THEN 'Xray'
				WHEN 'EXM_CLEARANCE'	THEN 'Clear' ELSE E.Table_Ref END AS Test_Category
			, S.Service_Date		AS Service_Date
			, B.Date_Received_DCP	AS DCP_Received_Date
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		LEFT OUTER JOIN dbo.BATCH B
				INNER JOIN dbo.EXMFLW_Entities E ON E.BATCH_ID = B.Batch_ID
												AND E.EntityTypeID NOT IN (1, 8)
			ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	WHERE 1=1
		--and S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
		--AND S.Service_Date < DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		--AND S.WO_Status NOT IN ('CANCELLED', 'LOST', 'OPEN', 'VERBAL', 'REQUESTED')
		--AND WOH.[Account Administrator] <> 'SVCDATA.CREATEWO'
		--AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
		and woh.No_ = '655990'


SELECT	COALESCE(E.Test_Category, 'NO UPLOAD') AS Test_Category
		, E.Test_Category_Sort
		, E.Service_Type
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

		, ESH65.QC_Review_Date
		, CASE WHEN ESH65.QC_Review_Date IS NULL THEN NULL ELSE dbo.uf_EXM_ProcessingDaysElapsed(ESH75.Process_Start_Date, ESH65.QC_Review_Date) END AS DP_Processing_To_QAQC

		, ESH18.To_Mail_Coord_Date
		, CASE WHEN ESH18.To_Mail_Coord_Date IS NULL THEN NULL ELSE dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(ESH65.QC_Review_Date, ESH75.Process_Start_Date), ESH18.To_Mail_Coord_Date) END AS QC_To_Mail_Coord

		, ESH22.Mailing_Date
		, CASE	WHEN ESH18.To_Mail_Coord_Date IS NULL AND ESH22.Mailing_Date IS NULL THEN NULL 
				WHEN ESH18.To_Mail_Coord_Date IS NULL AND ESH22.Mailing_Date IS NOT NULL THEN dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(ESH65.QC_Review_Date, ESH75.Process_Start_Date) , ESH22.Mailing_Date)
				ELSE dbo.uf_EXM_ProcessingDaysElapsed(ESH18.To_Mail_Coord_Date, COALESCE(ESH22.Mailing_Date, @VAR_CurrentDate)) END AS Mail_Coord_To_Mail

		, dbo.uf_EXM_ProcessingDaysElapsed(E.Service_Date, COALESCE(ESH22.Mailing_Date, @VAR_CurrentDate)) AS AGING
FROM #TBL_Entities E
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
	where e.Batch_ID = '4993348'
ORDER BY E.Service_Date