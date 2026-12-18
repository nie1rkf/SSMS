DECLARE @VAR_CurrentDate	DATETIME
SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ENTITIES'))
DROP TABLE #TBL_ENTITIES;

CREATE TABLE #TBL_ENTITIES
(
	EntityID				INT
	, Company_No			VARCHAR(20)
	, WO_No					VARCHAR(20)
	, Category				VARCHAR(20)
	, ESH_ID				INT
	, ESH_CreatedDateTime	DATETIME
	, CurrentFlowStateID	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EntityID				INT
	, Company_No			VARCHAR(20)
	, WO_No					VARCHAR(20)
	, Category				VARCHAR(20)
	, CurrentFlowStateID	INT
	, ESH_CreatedDateTime	DATETIME
	, EOH_CreatedDateTime	DATETIME
	, BaseStateID			INT
	, BaseStateName			VARCHAR(100)
	, DisplayName			VARCHAR(250)
)

INSERT INTO #TBL_ENTITIES
	SELECT	E.ID AS EntityID
			, B.Company_No
			, B.WO_No
			, CASE WHEN B.Company_No IN ('110543', '100500') AND WOL.Type = 'TEST' AND WOL.No_ = '5033' THEN 'Test 5033 (UP & IP)' ELSE 'Non-UNIT' END AS Category
			, ESH.ID AS ESH_ID
			, ESH.CreatedDateTime AS ESH_CreatedDateTime
			, ESH.CurrentFlowStateID
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B 
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE Latin1_General_100_CI_AS
																				AND WOL.Type = 'TEST'
																				AND WOL.No_ = '5033'
			ON B.BATCH_ID = E.Batch_ID
				AND B.Source_Type <> 'UNIT'
		INNER JOIN dbo.EXMFLW_EntityStateHistory ESH 
			INNER JOIN
				(
					SELECT	EntityID
							, MAX(ID) AS MAX_ID
					FROM dbo.EXMFLW_EntityStateHistory
					WHERE CurrentFlowStateID = 1346 --Pending Initial Assignment (Audio Review)
					GROUP BY EntityID
				) M ON M.EntityID = ESH.EntityID
					AND M.MAX_ID <= ESH.ID
			ON ESH.EntityID = E.ID
	WHERE CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime)) >= '12/27/2020'
		AND E.EntityTypeID = 2 -- HEARING Entity

--SELECT * FROM #TBL_ENTITIES
INSERT INTO #TBL_TEMP
	SELECT	E.EntityID
			, E.Company_No
			, E.WO_No
			, E.Category
			, E.CurrentFlowStateID
			, E.ESH_CreatedDateTime
			, EOH1.CreatedDateTime AS EOH_CreatedDateTime
			, ESH1.BaseStateID
			, ESH1.BaseStateName
			, EOH1.DisplayName
	FROM #TBL_ENTITIES E
		INNER JOIN 
			(
				SELECT	ESH.ID
						, ESH.EntityID
						, ESH.CreatedDateTime
						, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, ESH.CreatedDateTime), 1, 0) OVER (PARTITION BY ESH.EntityID ORDER BY ESH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
						, ESH.CurrentFlowStateID
						, BS.ID		AS BaseStateID
						, BS.Name	AS BaseStateName
				FROM dbo.EXMFLW_EntityStateHistory ESH
					INNER JOIN
						(
							SELECT	EntityID
									, MAX(ID) AS MAX_ID
							FROM dbo.EXMFLW_EntityStateHistory
							WHERE CurrentFlowStateID = 1346 --Pending Initial Assignment (Audio Review)
							GROUP BY EntityID
						) M ON M.EntityID = ESH.EntityID
							AND M.MAX_ID <= ESH.ID
					INNER JOIN dbo.EXMFLW_FlowStates FS
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
						ON FS.ID = ESH.CurrentFlowStateID
				WHERE BS.ID IN (19, 20, 33) -- Pending Initial Assignment (Audio Review);Initially Assigned (Audio Review);Completed
			) ESH1 
				INNER JOIN 
					(
						SELECT EOH.EntityID
								, EOH.CreatedDateTime
								, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, EOH.CreatedDateTime), 1, 0) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
								, EOH.OwnerUserAccountID
								, UA.DisplayName
						FROM dbo.EXMFLW_EntityOwnershipHistory EOH
							INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
					) EOH1 ON EOH1.EntityID = ESH1.EntityID
						AND ESH1.CreatedDateTime BETWEEN EOH1.CreatedDateTime AND EOH1.LEAD_CreatedDateTime
				ON ESH1.EntityID = E.EntityID
					AND ESH1.CreatedDateTime = E.ESH_CreatedDateTime
--where e.EntityID = 832432
order by E.EntityID, e.ESH_CreatedDateTime 		

SELECT	X.EntityID
		, X.Company_No
		, X.WO_No
		, X.Category
		, X.Pending_DateTime
		, X.Pending_BaseStateName
		, X.Pending_DisplayName
		, dbo.uf_EXM_ProcessingDaysElapsed(X.Pending_DateTime, COALESCE(X.Assigned_DateTime, @VAR_CurrentDate)) AS Pending_To_Assigned
		, X.Assigned_DateTime
		, X.Assigned_BaseStateName
		, X.Assigned_DisplayName
		, dbo.uf_EXM_ProcessingDaysElapsed(COALESCE(X.Assigned_DateTime, @VAR_CurrentDate), COALESCE(X.Completed_DateTime, @VAR_CurrentDate)) AS Assigned_To_Completed
		, X.Completed_DateTime
		, X.Completed_BaseStateName
		, X.Completed_DisplayName
		, dbo.uf_EXM_ProcessingDaysElapsed(X.Pending_DateTime, COALESCE(X.Completed_DateTime, @VAR_CurrentDate)) AS Pending_To_Completed
		, COALESCE(X.Completed_DisplayName, X.Assigned_DisplayName, REPLACE(X.Pending_DisplayName, ' Review', '')) AS  DisplayName
		, D.AccountingPeriodNumber
		, CASE D.AccountingPeriodNumber
			WHEN 1 THEN 'Jan'
			WHEN 2 THEN 'Feb'
			WHEN 3 THEN 'mar'
			WHEN 4 THEN 'Apr'
			WHEN 5 THEN 'May'
			WHEN 6 THEN 'Jun'
			WHEN 7 THEN 'Jul'
			WHEN 8 THEN 'Aug'
			WHEN 9 THEN 'Sep'
			WHEN 10 THEN 'Oct'
			WHEN 11 THEN 'Nov'
			WHEN 12 THEN 'Dec' END AS PeriodMonth
		, 'Q' + CONVERT(VARCHAR(1), D.AccountingPeriodQuarter) AS Qtr

FROM
(
	SELECT	A.EntityID
			, A.Company_No
			, A.WO_No
			, A.Category
			, CONVERT(DATETIME, CONVERT(DATE, A.ESH_CreatedDateTime)) AS Pending_DateTime
			, A.BaseStateName AS Pending_BaseStateName
			, A.DisplayName	  AS Pending_DisplayName
			, CONVERT(DATETIME, CONVERT(DATE, B.ESH_CreatedDateTime)) AS Assigned_DateTime
			, B.BaseStateName	AS Assigned_BaseStateName
			, B.DisplayName		AS Assigned_DisplayName
			, CONVERT(DATETIME, CONVERT(DATE, C.ESH_CreatedDateTime)) AS Completed_DateTime
			, C.BaseStateName	AS Completed_BaseStateName
			, C.DisplayName		AS Completed_DisplayName

	FROM #TBL_TEMP A
		LEFT OUTER JOIN #TBL_TEMP B ON B.EntityID = A.EntityID
									AND B.BaseStateID = 20
		LEFT OUTER JOIN #TBL_TEMP C ON C.EntityID = A.EntityID
									AND C.BaseStateID = 33
	WHERE A.BaseStateID = 19
) X
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = COALESCE(X.Completed_DateTime, X.Assigned_DateTime, X.Pending_DateTime)
