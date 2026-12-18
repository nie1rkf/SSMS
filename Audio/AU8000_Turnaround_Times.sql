DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = '1/1/2025'
SET @PARM_STOP = '12/31/2025'

/*
--============================================================================================================================================================
-- XM_DataPipe_P1
--============================================================================================================================================================
DECLARE @VAR_CurrentDate	DATETIME
SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DisplayName'))
DROP TABLE #TBL_DisplayName;

CREATE TABLE #TBL_DisplayName
(
	DisplayName	VARCHAR(250)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EntityID				INT
	, WO_No					VARCHAR(20)
	, Category				VARCHAR(20)
	, ESH_CreatedDateTime	DATETIME
	, CurrentFlowStateID	INT
	, BaseStateID			INT
	, BaseStateName			VARCHAR(100)
	, EOH_CreatedDateTime	DATETIME
	, DisplayName			VARCHAR(250)
)

INSERT INTO #TBL_DisplayName
	VALUES('Audiology Review Team')
			, ('Angie Torres')
			, ('Cindy Bloyer')
			, ('Cassie Ford')
			, ('Diane Bachman')
			, ('Marjorie Grantham')
			, ('Tami Thompson')
			, ('Isabelle Moreland')

INSERT INTO #TBL_TEMP
	SELECT	E.ID AS EntityID
			, B.WO_No
			, CASE WHEN B.Company_No IN ('110543', '100500') AND WOL.Type = 'TEST' AND WOL.No_ = '5033' THEN 'Test 5033 (UP & IP)' ELSE 'Non-UNIT' END AS Category
			, ESH1.CreatedDateTime AS ESH_CreatedDateTime
			, ESH1.CurrentFlowStateID
			, ESH1.BaseStateID
			, ESH1.BaseStateName
			, NULL AS EOH_CreatedDateTime
			, NULL AS DisplayName
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B 
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE Latin1_General_100_CI_AS
																				AND WOL.Type = 'TEST'
																				AND WOL.No_ = '5033'
			ON B.BATCH_ID = E.Batch_ID
				AND B.Source_Type <> 'UNIT'
		INNER JOIN 
			(
				SELECT	ESH.EntityID
						, ESH.CurrentFlowStateID
						, BS.ID		AS BaseStateID
						, BS.Name	AS BaseStateName
						, MAX(ESH.CreatedDateTime) AS CreatedDateTime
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
															AND BS.ID IN (19, 20, 33) -- Pending Initial Assignment (Audio Review);Initially Assigned (Audio Review);Completed
						ON FS.ID = ESH.CurrentFlowStateID
				GROUP BY ESH.EntityID
						, ESH.CurrentFlowStateID
						, BS.ID
						, BS.Name
			) ESH1 ON ESH1.EntityID = E.ID
		INNER JOIN 
			(
				SELECT EOH.EntityID
					, EOH.CreatedDateTime
					, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, EOH.CreatedDateTime), 1, 0) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
					, CASE	WHEN UA.DisplayName NOT IN (SELECT DisplayName FROM #TBL_DisplayName)
						THEN 'Cassie Ford' ELSE UA.DisplayName END AS DisplayName
				FROM dbo.EXMFLW_EntityOwnershipHistory EOH
					INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
			) EOH1 ON EOH1.EntityID = ESH1.EntityID
				AND ESH1.CreatedDateTime BETWEEN EOH1.CreatedDateTime AND EOH1.LEAD_CreatedDateTime
	WHERE CONVERT(DATETIME, CONVERT(DATE, ESH1.CreatedDateTime)) BETWEEN @PARM_START AND @PARM_STOP
		AND E.EntityTypeID = 2 -- HEARING Entity

UPDATE T
SET EOH_CreatedDateTime = EOH.CreatedDateTime
	, DisplayName = EOH.DisplayName
FROM #TBL_TEMP T
	INNER JOIN 
		(
			SELECT EOH.EntityID
					, EOH.CreatedDateTime
					, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, EOH.CreatedDateTime), 1, 0) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
					, CASE	WHEN UA.DisplayName NOT IN (SELECT DisplayName FROM #TBL_DisplayName) 
							THEN 'Cassie Ford' ELSE UA.DisplayName END AS DisplayName
			FROM dbo.EXMFLW_EntityOwnershipHistory EOH
				INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
				INNER JOIN #TBL_TEMP T1 ON T1.EntityID = EOH.EntityID
		) EOH ON EOH.EntityID = T.EntityID
			AND T.ESH_CreatedDateTime BETWEEN EOH.CreatedDateTime AND EOH.LEAD_CreatedDateTime
	
	--SELECT * FROM #TBL_TEMP order by ESH_CreatedDateTime

SELECT	X.Yr
		, X.Qtr
		, X.Period_No
		, X.PeriodMonth
		, X.EntityID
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
		, CASE WHEN X.Completed_DateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(X.Pending_DateTime, COALESCE(X.Completed_DateTime, @VAR_CurrentDate)) <= 7 THEN 1 ELSE 0 END AS Reviewed_Within_7Days
		, CASE WHEN X.Completed_DateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(X.Pending_DateTime, COALESCE(X.Completed_DateTime, @VAR_CurrentDate)) <= 14 THEN 1 ELSE 0 END AS Reviewed_Within_14Days
		, CASE WHEN X.Completed_DateTime IS NOT NULL THEN 1 ELSE 0 END AS Review_Completed
		, COALESCE(X.Completed_DisplayName, X.Assigned_DisplayName, REPLACE(X.Pending_DisplayName, ' Review', '')) AS  DisplayName

FROM
(
	SELECT	D.AccountingPeriodYear AS Yr
			, 'Q' + CONVERT(VARCHAR(1), D.AccountingPeriodQuarter) AS Qtr
			, D.AccountingPeriodNumber AS Period_No
			, CASE D.AccountingPeriodNumber
				WHEN 1 THEN 'Jan'
				WHEN 2 THEN 'Feb'
				WHEN 3 THEN 'Mar'
				WHEN 4 THEN 'Apr'
				WHEN 5 THEN 'May'
				WHEN 6 THEN 'Jun'
				WHEN 7 THEN 'Jul'
				WHEN 8 THEN 'Aug'
				WHEN 9 THEN 'Sep'
				WHEN 10 THEN 'Oct'
				WHEN 11 THEN 'Nov'
				WHEN 12 THEN 'Dec' END AS PeriodMonth
			, A.EntityID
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
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATETIME, CONVERT(DATE, A.ESH_CreatedDateTime)) 
		LEFT OUTER JOIN #TBL_TEMP B ON B.EntityID = A.EntityID
									AND B.BaseStateID = 20
		LEFT OUTER JOIN #TBL_TEMP C ON C.EntityID = A.EntityID
									AND C.BaseStateID = 33
	WHERE A.BaseStateID = 19
) X
*/
/*
--============================================================================================================================================================
-- XM_DataPipe_P2
--============================================================================================================================================================
DECLARE @VAR_CurrentDate	DATETIME
SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DisplayName'))
DROP TABLE #TBL_DisplayName;

CREATE TABLE #TBL_DisplayName
(
	DisplayName	VARCHAR(250)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EntityID				INT
	, WO_No					VARCHAR(20)
	, Category				VARCHAR(20)
	, ESH_CreatedDateTime	DATETIME
	, CurrentFlowStateID	INT
	, BaseStateID			INT
	, BaseStateName			VARCHAR(100)
	, EOH_CreatedDateTime	DATETIME
	, DisplayName			VARCHAR(250)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Yr		INT
	, Qtr		VARCHAR(5)
	, Period_No	INT
	, PeriodMonth	VARCHAR(5)
	, DisplayName	VARCHAR(250) 
	, EntityID		INT
	, Category_Sort	INT
	, Category		VARCHAR(20)
	, Review_Count_7	INT
	, Review_Count_14	INT
	, Review_Count_Greater_14	INT
)

INSERT INTO #TBL_DisplayName
	VALUES('Audiology Review Team')
			, ('Angie Torres')
			, ('Cindy Bloyer')
			, ('Cassie Ford')
			, ('Diane Bachman')
			, ('Marjorie Grantham')
			, ('Tami Thompson')
			, ('Isabelle Moreland')

INSERT INTO #TBL_TEMP
	SELECT	E.ID AS EntityID
			, B.WO_No
			, CASE WHEN B.Company_No IN ('110543', '100500') AND WOL.Type = 'TEST' AND WOL.No_ = '5033' THEN 'Test 5033 (UP & IP)' ELSE 'Non-UNIT' END AS Category
			, ESH1.CreatedDateTime AS ESH_CreatedDateTime
			, ESH1.CurrentFlowStateID
			, ESH1.BaseStateID
			, ESH1.BaseStateName
			, NULL AS EOH_CreatedDateTime
			, NULL AS DisplayName
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B 
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE Latin1_General_100_CI_AS
																				AND WOL.Type = 'TEST'
																				AND WOL.No_ = '5033'
			ON B.BATCH_ID = E.Batch_ID
				AND B.Source_Type <> 'UNIT'
		INNER JOIN 
			(
				SELECT	ESH.EntityID
						, ESH.CurrentFlowStateID
						, BS.ID		AS BaseStateID
						, BS.Name	AS BaseStateName
						, MAX(ESH.CreatedDateTime) AS CreatedDateTime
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
															AND BS.ID IN (19, 20, 33) -- Pending Initial Assignment (Audio Review);Initially Assigned (Audio Review);Completed
						ON FS.ID = ESH.CurrentFlowStateID
				GROUP BY ESH.EntityID
						, ESH.CurrentFlowStateID
						, BS.ID
						, BS.Name
			) ESH1 ON ESH1.EntityID = E.ID
		INNER JOIN 
			(
				SELECT EOH.EntityID
						, EOH.CreatedDateTime
						, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, EOH.CreatedDateTime), 1, 0) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
						, CASE	WHEN UA.DisplayName NOT IN (SELECT DisplayName FROM #TBL_DisplayName) 
							THEN 'Cassie Ford' ELSE UA.DisplayName END AS DisplayName
				FROM dbo.EXMFLW_EntityOwnershipHistory EOH
					INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
			) EOH1 ON EOH1.EntityID = ESH1.EntityID
				AND ESH1.CreatedDateTime BETWEEN EOH1.CreatedDateTime AND EOH1.LEAD_CreatedDateTime
	WHERE CONVERT(DATETIME, CONVERT(DATE, ESH1.CreatedDateTime)) BETWEEN @PARM_START AND @PARM_STOP
		AND E.EntityTypeID = 2 -- HEARING Entity

UPDATE T
SET EOH_CreatedDateTime = EOH.CreatedDateTime
	, DisplayName = EOH.DisplayName
FROM #TBL_TEMP T
	INNER JOIN 
		(
			SELECT EOH.EntityID
					, EOH.CreatedDateTime
					, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, EOH.CreatedDateTime), 1, 0) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
					, CASE	WHEN UA.DisplayName NOT IN (SELECT DisplayName FROM #TBL_DisplayName) 
							THEN 'Cassie Ford' ELSE UA.DisplayName END AS DisplayName
			FROM dbo.EXMFLW_EntityOwnershipHistory EOH
				INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
				INNER JOIN #TBL_TEMP T1 ON T1.EntityID = EOH.EntityID
		) EOH ON EOH.EntityID = T.EntityID
			AND T.ESH_CreatedDateTime BETWEEN EOH.CreatedDateTime AND EOH.LEAD_CreatedDateTime

INSERT INTO #TBL_FINAL
	SELECT	D.AccountingPeriodYear AS Yr
			, 'Q' + CONVERT(VARCHAR(1), D.AccountingPeriodQuarter) AS Qtr
			, D.AccountingPeriodNumber AS Period_No
			, CASE D.AccountingPeriodNumber
				WHEN 1 THEN 'Jan'
				WHEN 2 THEN 'Feb'
				WHEN 3 THEN 'Mar'
				WHEN 4 THEN 'Apr'
				WHEN 5 THEN 'May'
				WHEN 6 THEN 'Jun'
				WHEN 7 THEN 'Jul'
				WHEN 8 THEN 'Aug'
				WHEN 9 THEN 'Sep'
				WHEN 10 THEN 'Oct'
				WHEN 11 THEN 'Nov'
				WHEN 12 THEN 'Dec' END AS PeriodMonth
			, C.DisplayName
			, T.EntityID
			--, t.WO_No
			--, T.ESH_CreatedDateTime as t_ESH_CreatedDateTime
			--, C.ESH_CreatedDateTime	as c_ESH_CreatedDateTime
			, CASE WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=7 THEN 1 
						WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=14 THEN 2 ELSE 3 END AS Category_Sort
			, CASE WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=7 THEN 'Reviewed 7 Days' 
						WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime,  @VAR_CurrentDate)) <=14 THEN 'Reviewed 14 Days' ELSE 'Reviewed > 14 Days' END AS Category
			, CASE	WHEN C.ESH_CreatedDateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=7 THEN 1 ELSE 0 END AS Review_Count_7
			, CASE	WHEN C.ESH_CreatedDateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime,  @VAR_CurrentDate)) <=14 THEN 1 ELSE 0 END AS Review_Count_14
			, CASE	WHEN C.ESH_CreatedDateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime,  @VAR_CurrentDate)) > 14 THEN 1 ELSE 0 END AS Review_Count_Greater_14
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATE, T.ESH_CreatedDateTime)
		INNER JOIN
			(
				SELECT	EntityID
						, DisplayName
						, CONVERT(DATETIME, CONVERT(DATE, ESH_CreatedDateTime)) AS ESH_CreatedDateTime
				FROM #TBL_TEMP 
				WHERE BaseStateID = 33
				) C ON C.EntityID = T.EntityID
	WHERE T.BaseStateID = 19

SELECT	X.Yr
		, X.Qtr
		, X.Period_No
		, X.PeriodMonth
		, X.DisplayName
		, T1.Total_Count
		, X.Category_Sort
		, X.Category
		, X.Review_Count
FROM
(
	SELECT	Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category
			, SUM(Review_Count_7)	AS Review_Count
	FROM #TBL_FINAL
	WHERE Category_Sort = 1
	GROUP BY Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category

	UNION ALL
	SELECT	Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, 2 AS Category_Sort
			, 'Reviewed 14 Days' AS Category
			, SUM(Review_Count_14) AS Review_Count
	FROM #TBL_FINAL
	WHERE Category_Sort IN (1, 2)
	GROUP BY Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName

	UNION ALL	
	SELECT	Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category
			, SUM(Review_Count_Greater_14)	AS Review_Count
	FROM #TBL_FINAL
	WHERE Category_Sort = 3
	GROUP BY Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category
) X
	INNER JOIN
		(
			SELECT	Yr
					, Period_No
					, DisplayName
					, COUNT(EntityID) AS Total_Count
			FROM #TBL_FINAL
			GROUP BY Yr
					, Period_No
					, DisplayName
		) T1 ON T1.Yr = X.Yr
			AND T1.Period_No = X.Period_No
			AND T1.DisplayName = X.DisplayName
ORDER BY X.Yr
		, X.Period_No
		, X.DisplayName
		, X.Category_Sort
*/
/*
--============================================================================================================================================================
-- XM_DataPipe_P3
--============================================================================================================================================================
DECLARE @VAR_CurrentDate	DATETIME
SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EntityID				INT
	, WO_No					VARCHAR(20)
	, Category				VARCHAR(20)
	, ESH_CreatedDateTime	DATETIME
	, CurrentFlowStateID	INT
	, BaseStateID			INT
	, BaseStateName			VARCHAR(100)
	, EOH_CreatedDateTime	DATETIME
	, DisplayName			VARCHAR(250)
)

INSERT INTO #TBL_TEMP
	SELECT	E.ID AS EntityID
			, B.WO_No
			, CASE WHEN B.Company_No IN ('110543', '100500') AND WOL.Type = 'TEST' AND WOL.No_ = '5033' THEN 'Test 5033 (UP & IP)' ELSE 'Non-UNIT' END AS Category
			, ESH1.CreatedDateTime AS ESH_CreatedDateTime
			, ESH1.CurrentFlowStateID
			, ESH1.BaseStateID
			, ESH1.BaseStateName
			, NULL AS EOH_CreatedDateTime
			, NULL AS DisplayName
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B 
				LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = B.WO_No COLLATE Latin1_General_100_CI_AS
																				AND WOL.Type = 'TEST'
																				AND WOL.No_ = '5033'
			ON B.BATCH_ID = E.Batch_ID
				AND B.Source_Type <> 'UNIT'
		INNER JOIN 
			(
				SELECT	ESH.EntityID
						, ESH.CurrentFlowStateID
						, BS.ID		AS BaseStateID
						, BS.Name	AS BaseStateName
						, MAX(ESH.CreatedDateTime) AS CreatedDateTime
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
															AND BS.ID IN (19, 20, 33) -- Pending Initial Assignment (Audio Review);Initially Assigned (Audio Review);Completed
						ON FS.ID = ESH.CurrentFlowStateID
				GROUP BY ESH.EntityID
						, ESH.CurrentFlowStateID
						, BS.ID
						, BS.Name
			) ESH1 ON ESH1.EntityID = E.ID
		INNER JOIN 
			(
				SELECT EOH.EntityID
					, EOH.CreatedDateTime
					, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, EOH.CreatedDateTime), 1, 0) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
					, CASE	WHEN UA.DisplayName NOT IN (SELECT DisplayName FROM #TBL_TEMP) 
						THEN 'Cassie Ford' ELSE UA.DisplayName END AS DisplayName
				FROM dbo.EXMFLW_EntityOwnershipHistory EOH
					INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
			) EOH1 ON EOH1.EntityID = ESH1.EntityID
				AND ESH1.CreatedDateTime BETWEEN EOH1.CreatedDateTime AND EOH1.LEAD_CreatedDateTime
	WHERE CONVERT(DATETIME, CONVERT(DATE, ESH1.CreatedDateTime)) BETWEEN @PARM_START AND @PARM_STOP
		AND E.EntityTypeID = 2 -- HEARING Entity

UPDATE T
SET EOH_CreatedDateTime = EOH.CreatedDateTime
	, DisplayName = EOH.DisplayName
FROM #TBL_TEMP T
	INNER JOIN 
		(
			SELECT EOH.EntityID
					, EOH.CreatedDateTime
					, COALESCE(NULLIF(LEAD(DATEADD(SECOND, -1, EOH.CreatedDateTime), 1, 0) OVER (PARTITION BY EOH.EntityID ORDER BY EOH.ID), '19000101'), GETDATE()) AS LEAD_CreatedDateTime
					, CASE	WHEN UA.DisplayName NOT IN (SELECT DisplayName FROM #TBL_TEMP) 
						THEN 'Cassie Ford' ELSE UA.DisplayName END AS DisplayName
			FROM dbo.EXMFLW_EntityOwnershipHistory EOH
				INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
				INNER JOIN #TBL_TEMP T1 ON T1.EntityID = EOH.EntityID
		) EOH ON EOH.EntityID = T.EntityID
			AND T.ESH_CreatedDateTime BETWEEN EOH.CreatedDateTime AND EOH.LEAD_CreatedDateTime

--SELECT * FROM #TBL_TEMP

SELECT	D.AccountingPeriodYear AS Yr
		, 'Q' + CONVERT(VARCHAR(1), D.AccountingPeriodQuarter) AS Qtr
		, D.AccountingPeriodNumber AS Period_No
		, CASE D.AccountingPeriodNumber
			WHEN 1 THEN 'Jan'
			WHEN 2 THEN 'Feb'
			WHEN 3 THEN 'Mar'
			WHEN 4 THEN 'Apr'
			WHEN 5 THEN 'May'
			WHEN 6 THEN 'Jun'
			WHEN 7 THEN 'Jul'
			WHEN 8 THEN 'Aug'
			WHEN 9 THEN 'Sep'
			WHEN 10 THEN 'Oct'
			WHEN 11 THEN 'Nov'
			WHEN 12 THEN 'Dec' END AS PeriodMonth
		, C.DisplayName
		, 'In' AS Category
		, COUNT(T.EntityID) AS Review_Count
FROM #TBL_TEMP T
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATE, T.ESH_CreatedDateTime)
	INNER JOIN
		(
			SELECT	EntityID
					, DisplayName
			FROM #TBL_TEMP 
			WHERE BaseStateID = 33
			) C ON C.EntityID = T.EntityID
WHERE T.BaseStateID = 19
GROUP BY D.AccountingPeriodYear
		, D.AccountingPeriodQuarter
		, D.AccountingPeriodNumber
		, C.DisplayName
	
UNION ALL
SELECT	D.AccountingPeriodYear AS Yr
		, 'Q' + CONVERT(VARCHAR(1), D.AccountingPeriodQuarter) AS Qtr
		, D.AccountingPeriodNumber AS Period_No
		, CASE D.AccountingPeriodNumber
			WHEN 1 THEN 'Jan'
			WHEN 2 THEN 'Feb'
			WHEN 3 THEN 'Mar'
			WHEN 4 THEN 'Apr'
			WHEN 5 THEN 'May'
			WHEN 6 THEN 'Jun'
			WHEN 7 THEN 'Jul'
			WHEN 8 THEN 'Aug'
			WHEN 9 THEN 'Sep'
			WHEN 10 THEN 'Oct'
			WHEN 11 THEN 'Nov'
			WHEN 12 THEN 'Dec' END AS PeriodMonth
		, DisplayName
		, 'Out' AS Category
		, COUNT(T.EntityID) AS Review_Count
FROM #TBL_TEMP T
	INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATE, T.ESH_CreatedDateTime)
WHERE T.BaseStateID = 33
GROUP BY D.AccountingPeriodYear
		, D.AccountingPeriodQuarter
		, D.AccountingPeriodNumber
		, T.DisplayName

*/

--============================================================================================================================================================
-- XM_WREs
--============================================================================================================================================================
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Yr					INT
	, Qtr				VARCHAR(5)
	, Period_No			INT
	, PeriodMonth		VARCHAR(5)
	, DisplayName		VARCHAR(250)
	, Employee_ID		VARCHAR(20)
	, Category_Sort		INT
	, Category			VARCHAR(20)
	, Review_Count_7	INT
	, Review_Count_14	INT
	, Review_Count_Greater_14 INT
)

INSERT INTO #TBL_TEMP
	SELECT	X.Yr
			, X.Qtr
			, X.Period_No
			, X.PeriodMonth
			, X.DisplayName
			, X.Employee_ID
			, CASE	WHEN X.Lapse_Days <=7	THEN 1 
					WHEN X.Lapse_Days <=14	THEN 2 ELSE 3 END AS Category_Sort
			, CASE	WHEN X.Lapse_Days <=7	THEN 'Reviewed 7 Days' 
					WHEN X.Lapse_Days <=14	THEN 'Reviewed 14 Days' ELSE 'Reviewed > 14 Days' END AS Category
			, CASE	WHEN X.Lapse_Days <=7	THEN 1 ELSE 0 END AS Review_Count_7
			, CASE	WHEN X.Lapse_Days <=14	THEN 1 ELSE 0 END AS Review_Count_14
			, CASE	WHEN X.Lapse_Days > 14	THEN 1 ELSE 0 END AS Review_Count_Greater_14
	FROM
	(
		SELECT DISTINCT D.AccountingPeriodYear AS Yr
				, 'Q' + CONVERT(VARCHAR(1), D.AccountingPeriodQuarter) AS Qtr
				, D.AccountingPeriodNumber AS Period_No
				, CASE D.AccountingPeriodNumber
					WHEN 1 THEN 'Jan'
					WHEN 2 THEN 'Feb'
					WHEN 3 THEN 'Mar'
					WHEN 4 THEN 'Apr'
					WHEN 5 THEN 'May'
					WHEN 6 THEN 'Jun'
					WHEN 7 THEN 'Jul'
					WHEN 8 THEN 'Aug'
					WHEN 9 THEN 'Sep'
					WHEN 10 THEN 'Oct'
					WHEN 11 THEN 'Nov'
					WHEN 12 THEN 'Dec' END AS PeriodMonth
				, CASE WHEN NULLIF(MRF.Reviewer_Name, '')  IS NULL THEN MRF.Reviewer_Name ELSE
						CASE WHEN MRF.Reviewer_Name = 'ISABELLE MORELAND Au.D., CCC-A' THEN 'Isabelle Moreland'
							ELSE LEFT(MRF.Reviewer_Name, CHARINDEX(',', MRF.Reviewer_Name) - 1) END END AS DisplayName
				, H.EMPLOYEE_ID
				, H.TEST_DATE
				, EH.Date_Work_Relatedness_Evaluation_Received		AS WRE_Received_Date_RAW
				, W.Audiology_Received_Date
				, CASE WHEN W.Audiology_Received_Date IS NULL OR W.Audiology_Received_Date <= EH.Date_Work_Relatedness_Evaluation_Received THEN EH.Date_Work_Relatedness_Evaluation_Received ELSE W.Audiology_Received_Date END AS WRE_Received_Date_ADJ
				, CONVERT(DATETIME, CONVERT(DATE, MRF.Review_Date)) AS Review_Date
				, dbo.uf_EXM_ProcessingDaysElapsed(CASE WHEN W.Audiology_Received_Date IS NULL OR W.Audiology_Received_Date <= EH.Date_Work_Relatedness_Evaluation_Received THEN EH.Date_Work_Relatedness_Evaluation_Received ELSE W.Audiology_Received_Date END, COALESCE(CONVERT(DATETIME, CONVERT(DATE, MRF.Review_Date)), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))) AS Lapse_Days
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
								AND EH.TEST_DATE = H.TEST_DATE
								AND EH.TEST_TIME = H.TEST_TIME
								AND EH.Date_Work_Relatedness_Evaluation_Received IS NOT NULL
			INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Employee_ID = H.EMPLOYEE_ID
								AND MRF.Test_Date = H.TEST_DATE
								AND MRF.Test_Time = H.TEST_TIME
			INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATETIME, CONVERT(DATE, MRF.Review_Date))
			LEFT OUTER JOIN
				(
					SELECT	E.Batch_ID
						, MAX(CONVERT(DATETIME, CONVERT(DATE, ESH.CreatedDateTime))) AS Audiology_Received_Date
					FROM dbo.EXMFLW_Entities E
						INNER JOIN dbo.EXMFLW_EntityStateHistory ESH
								INNER JOIN dbo.EXMFLW_FlowStates FS
									INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
								ON FS.ID = ESH.CurrentFlowStateID
							ON ESH.EntityID = E.ID
								AND ESH.CurrentFlowStateID = 1345
					WHERE E.EntityTypeID = 2
					GROUP BY E.Batch_ID
				) W ON W.Batch_ID = H.BATCH_ID
		WHERE CONVERT(DATETIME, CONVERT(DATE, MRF.Review_date)) BETWEEN @PARM_START AND @PARM_STOP
			AND MRF.Review_Status = 2
			AND MRF.Review_Action = 2
			AND MRF.Reviewer_Role = 3
			--and MRF.Reviewer_Name = 'Cassie Ford, M.A. CCC-A'
			--and h.EMPLOYEE_ID = '17691770'
	) X


	/*

select * from #TBL_TEMP where Employee_ID = '16268112'
--WHERE DisplayName = 'Cassie Ford' 
--	AND PeriodMonth = 'Jun'
--order by Employee_ID

SELECT	X.Yr
		, X.Qtr
		, X.Period_No
		, X.PeriodMonth
		, X.DisplayName
		, T1.Total_Count
		, X.Category_Sort
		, X.Category
		, X.Review_Count
FROM
(
	SELECT	Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category
			, SUM(Review_Count_7)	AS Review_Count
	FROM #TBL_TEMP
	WHERE Category_Sort = 1
	GROUP BY Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category

	UNION ALL
	SELECT	Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, 2 AS Category_Sort
			, 'Reviewed 14 Days' AS Category
			, SUM(Review_Count_14) AS Review_Count
	FROM #TBL_TEMP
	WHERE Category_Sort IN (1, 2)
	GROUP BY Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName

	UNION ALL	
	SELECT	Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category
			, SUM(Review_Count_Greater_14)	AS Review_Count
	FROM #TBL_TEMP
	WHERE Category_Sort = 3
	GROUP BY Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category
) X
	INNER JOIN
		(
			SELECT	Yr
					, Period_No
					, DisplayName
					, COUNT(Employee_ID) AS Total_Count
			FROM #TBL_TEMP
			GROUP BY Yr
					, Period_No
					, DisplayName
		) T1 ON T1.Yr = X.Yr
			AND T1.Period_No = X.Period_No
			AND T1.DisplayName = X.DisplayName
ORDER BY X.Yr
		, X.Period_No
		, X.DisplayName
		, X.Category_Sort

*/
			SELECT	Yr
					, Period_No
					, DisplayName
					, COUNT(distinct Employee_ID) AS Total_Count
			--select Employee_ID
			FROM #TBL_TEMP
			where Period_No = 11
			and DisplayName = 'Tami Thompson'
			--and Employee_ID = '16268112'
			GROUP BY Yr
					, Period_No
					, DisplayName
