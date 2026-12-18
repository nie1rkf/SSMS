/*
DECLARE @TimeFrame	VARCHAR(20)
SET @TimeFrame = 'Yesterday'
SET @TimeFrame = 'This Week'
SET @TimeFrame = 'Last Week'
--SET @TimeFrame = 'This Month'
--SET @TimeFrame = 'Last Month'

DECLARE @varStartDate	DATETIME
DECLARE @varEndDate		DATETIME

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DATES'))
DROP TABLE #TBL_DATES;

CREATE TABLE #TBL_DATES
(
	TimeFrame	VARCHAR(20)
	, StartDate	DATETIME
	, EndDate	DATETIME
)

INSERT INTO #TBL_DATES
	SELECT	'Yesterday'	AS TimeFrame
			, CASE	WHEN DATEPART(WEEKDAY, GETDATE()) = 2 THEN DATEADD(DAY, -3, GETDATE()) ELSE DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) END AS StartDate
			, CASE	WHEN DATEPART(WEEKDAY, GETDATE()) = 2 THEN DATEADD(DAY, -3, GETDATE()) ELSE DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) END AS EndDate
	UNION ALL
	SELECT	'This Week'	AS TimeFrame
			, DATEADD(DAY, -DATEPART(WEEKDAY, GETDATE()) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AS StartDate
			, DATEADD(DAY, 7 - DATEPART(WEEKDAY, GETDATE()), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AS EndDate

	UNION ALL
	SELECT	'Last Week'	AS TimeFrame
			, DATEADD(WEEK, -1, DATEADD(DAY, -DATEPART(WEEKDAY, GETDATE()) + 1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))) AS StartDate
			, DATEADD(WEEK, -1, DATEADD(DAY, 7 - DATEPART(WEEKDAY, GETDATE()), CONVERT(DATETIME, CONVERT(DATE, GETDATE())))) AS EndDate

	UNION ALL
	SELECT	'This Month' AS TimeFrame
			, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()), 0) AS StartDate
			, DATEADD (DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) + 1, 0)) AS EndDate

	UNION ALL
	SELECT	'Last Month' AS TimeFrame
			, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0) AS StartDate
			, DATEADD(DAY, -(DAY(GETDATE())), CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AS EndDate

SELECT	@TimeFrame = TimeFrame
		, @varStartDate = StartDate
		, @varEndDate = EndDate
FROM #TBL_DATES
WHERE TimeFrame = @TimeFrame

--SELECT @varStartDate, @varEndDate
*/

DECLARE @PARM_WO	VARCHAR(20)
SET @PARM_WO = '593658'

SELECT	T.DCP_Processor
		, T.WO_No
		, T.Batch_ID
		, T.Test_Category
		, T.Service_Type
		, T.Service_Date
		, T.NAV_Received_Date
		, T.Date_Received_DCP
		, T.START_OwnerDateTime
		, T.END_OwnerDateTime
		, T.EOH_CreatedDateTime
		, T.BaseStateName
		, T.BaseStateOrder
		, Z.Emp_CT
		, Z.Test_CT
FROM
(
	SELECT	DISTINCT E.ID AS EntityID
			, EOS1.OwnerUserAccountID
			, EOS1.DisplayName AS DCP_Processor
			, EOS1.START_OwnerDateTime
			, EOS1.END_OwnerDateTime
			, B.WO_No
			, E.Batch_ID
			, E.Table_Ref AS Test_Category
			, WOH.service_type AS Service_Type
			, WOH.[Service End Date] AS Service_Date
			, WOH.received_date AS NAV_Received_Date
			, B.Date_Received_DCP
			, EOH.CreatedDateTime AS  EOH_CreatedDateTime
			--, CASE WHEN BS.Abbreviation IN ('PEND-INIT-ASGN-ARVW', 'INIT-ASGN-AUD-RVW', 'RTE-AUDIO-REVIEW', 'PEND-QAQC', 'PEND-MAIL-MR') THEN 'Completed' ELSE BS.Name END AS BaseStateName
			--, CASE WHEN BS.Abbreviation IN ('PEND-INIT-ASGN-ARVW', 'INIT-ASGN-AUD-RVW', 'RTE-AUDIO-REVIEW', 'PEND-QAQC', 'PEND-MAIL-MR') THEN 9990 ELSE BS.State_Comparison_Weight END AS BaseStateOrder
			, BS.Name AS BaseStateName
			, BS.State_Comparison_Weight AS BaseStateOrder
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.EXMFLW_EntityStateHistory EOH
				INNER JOIN dbo.EXMFLW_FlowStates FS
						INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
					ON FS.ID = EOH.CurrentFlowStateID
			ON E.ID = EOH.EntityID
		INNER JOIN dbo.BATCH B 
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No
		ON B.BATCH_ID = E.Batch_ID	
		INNER JOIN 
			(
				SELECT	EOS.EntityID
						, EOS.OwnerUserAccountID
						, UA.DisplayName
						, EOS.CreatedDateTime AS START_OwnerDateTime
						, COALESCE(DATEADD(MILLISECOND, -3, LEAD(EOS.CreatedDateTime) OVER (PARTITION BY EOS.EntityID ORDER BY EOS.CreatedDateTime)), GETDATE()) AS END_OwnerDateTime
				FROM dbo.EXMFLW_EntityOwnershipHistory EOS
					INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOS.OwnerUserAccountID
			) EOS1 ON EOS1.EntityID = EOH.EntityID
				AND EOH.CreatedDateTime BETWEEN EOS1.START_OwnerDateTime AND EOS1.END_OwnerDateTime
	WHERE E.EntityTypeID <> 1
		AND E.CurrentBaseStateID NOT IN (34, 81)
		--AND B.WO_No = @PARM_WO
		AND YEAR(E.CurrentFlowStateDateTime) >=2021
) T
	INNER JOIN 
		(
			SELECT X1.Batch_ID
					, COUNT(DISTINCT X1.EMPLOYEE_ID) AS Emp_CT
					, COUNT(X1.EMPLOYEE_ID) AS Test_CT
			FROM
			(
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.BLOODSAMPLE X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'BLOOD'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.CVISIT X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'CVISIT'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.ECG X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'ECG'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.EXM_CLEARANCE X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'EXM_CLEARANCE'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.HEARING X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'HEARING'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.ILOX X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'ILOX'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.QUESTIONNAIRE X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'QUESTIONNAIRE'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.RESPFIT X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'RESPFIT'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.SPIROMETRY X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'SPIROMETRY'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.URINESAMPLE X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'URINESAMPLE'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.VISION X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'VISION'
				UNION
				SELECT X.EMPLOYEE_ID, X.BATCH_ID
				FROM dbo.XRAY X
					INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = X.BATCH_ID
											AND E.Table_Ref = 'XRAY'
			) X1 
			GROUP BY X1.Batch_ID
		) Z ON Z.BATCH_ID = T.BATCH_ID
ORDER BY T.Batch_ID
		, T.Test_Category
		, T.BaseStateOrder

