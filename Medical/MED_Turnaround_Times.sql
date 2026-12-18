DECLARE @PARM_YR	INT
SET @PARM_YR = 2021


DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME
DECLARE @VAR_CurrentDate	DATETIME

SET @PARM_START = (SELECT DISTINCT AccountingPeriodYearStartDate  FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_YR)
SET @PARM_STOP = (SELECT DISTINCT AccountingPeriodYearStopDate  FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodYear = @PARM_YR)
SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @PARM_START = '12/27/2020'
SET @PARM_STOP	= '1/30/2021'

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
	, OwnerUserAccountID	INT
	, DisplayName			VARCHAR(250)
	, Clearance_Count		INT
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
	, Review_Count_5	INT
	, Review_Count_10	INT
	, Review_Count_Greater_10	INT
	, Clearance_Count		INT
)


SELECT *
FROM
(		SELECT	99999999 AS EntityID
				, B.WO_No
				, C.Batch_ID
				, 'Medical Clearances' AS Category
				, C.Test_Date AS ESH_CreatedDateTime	
				, 9999 AS CurrentFlowStateID	
				, 25	AS BaseStateID			
				, 'Initially Assigned' AS BaseStateName			
				, C.Test_Date AS EOH_CreatedDateTime	
				, 9999 AS OwnerUserAccountID	
				, F.Reviewer_Name AS DisplayName			
				--, COUNT(C.EMPLOYEE_ID) AS Clearance_Count
				, C.Employee_ID
				, C.Test_Date
		FROM dbo.EXM_Clearance C
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
			INNER JOIN dbo.EXM_MedicalReviewFindings F ON F.Employee_ID = C.Employee_ID 
												AND F.Test_Date = C.Test_Date 
												AND F.Test_Time = C.Test_Time 
												AND F.Review_Category_ID = C.Review_Category_ID
		WHERE C.Review_Category_ID <> 15
			--AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
			AND C.Test_Date BETWEEN @PARM_START AND @PARM_STOP
			AND F.Reviewer_Role = 2
			AND B.Source_Type = 'ONLINE'
			AND CHARINDEX('OnClear', Source_Detail) > 0
		--GROUP BY B.WO_No					
		--		, C.Batch_ID
		--		, C.Test_Date
		--		, F.Reviewer_Name


		UNION ALL
		SELECT	99999999 AS EntityID
				, B.WO_No					
				, C.Batch_ID
				, 'Medical Clearances' AS Category
				, C.Test_Date AS ESH_CreatedDateTime	
				, 9999 AS CurrentFlowStateID	
				, 25	AS BaseStateID			
				, 'Initially Assigned' AS BaseStateName			
				, C.Test_Date AS EOH_CreatedDateTime	
				, 9999 AS OwnerUserAccountID	
				, F.Name_Creator AS DisplayName			
				--, COUNT(C.EMPLOYEE_ID) AS Clearance_Count
				, C.Employee_ID
				, C.Test_Date
		FROM dbo.EXM_Clearance C
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
			INNER JOIN dbo.EXM_MedicalReviewFindings F ON F.Employee_ID = C.Employee_ID 
												AND F.Test_Date = C.Test_Date 
												AND F.Test_Time = C.Test_Time 
												AND F.Review_Category_ID = C.Review_Category_ID
		WHERE C.Review_Category_ID <> 15
			--AND F.Review_Date BETWEEN @PARM_START AND @PARM_STOP
			AND C.Test_Date BETWEEN @PARM_START AND @PARM_STOP
			AND F.Reviewer_Role = 1
			AND F.Name_Creator IS NOT NULL
			AND B.Source_Type = 'ONLINE'
			AND CHARINDEX('OnClear', Source_Detail) > 0
		--GROUP BY B.WO_No					
		--		, C.Batch_ID
		--		, C.Test_Date
		--		, F.Name_Creator
) X
WHERE WO_No = '564125'

SELECT C.Batch_ID, F.*
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
	INNER JOIN dbo.EXM_MedicalReviewFindings F ON F.Employee_ID = C.Employee_ID 
									AND F.Test_Date = C.Test_Date 
									AND F.Test_Time = C.Test_Time 
									AND F.Review_Category_ID = C.Review_Category_ID

WHERE B.WO_No = '564125'
AND F.Reviewer_Role <> 0
--AND F.Reviewer_Name <> 'Kent W. Peterson, M.D.'
--SELECT * FROM DBO.BATCH WHERE WO_No = '564125'


	UPDATE dbo.EXM_MedicalReviewFindings
	SET Name_Creator = 'Debra Jonas, RN'
	WHERE CHARINDEX('<dj>', ReviewComments) > 0
		AND Review_Date BETWEEN '1/1/2019' AND '2021-07-25 00:00:00.000'
		AND Reviewer_Role = 1
		AND Name_Creator IS NULL

SELECT *
FROM dbo.EXM_MedicalReviewFindings
WHERE CHARINDEX('<', ReviewComments) > 0
	AND CHARINDEX('>', ReviewComments) > 0	
	--	AND Review_Date = '2021-01-06 00:00:00.000'
		AND Reviewer_Role = 1
		AND Name_Creator IS NULL
		AND Review_Date BETWEEN '1/1/2019' AND '2021-07-25 00:00:00.000'

/*
INSERT INTO #TBL_TEMP
	SELECT  E.ID AS EntityID
			, B.WO_No
			, 'Medical Clearances' AS Category
			, ESH1.CreatedDateTime AS ESH_CreatedDateTime
			, ESH1.CurrentFlowStateID
			, ESH1.BaseStateID
			, REPLACE(ESH1.BaseStateName, ' (Clearance Review)', '') AS BaseStateName
			, EOH1.CreatedDateTime AS EOH_CreatedDateTime
			, EOH1.OwnerUserAccountID
			, EOH1.DisplayName
			, C.Clearance_Count
	FROM dbo.EXMFLW_Entities E
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
		INNER JOIN
			(
				SELECT	Batch_ID
						, COUNT(*) AS Clearance_Count
				FROM dbo.EXM_Clearance 
				GROUP BY Batch_ID
			) C ON C.Batch_ID = B.Batch_ID 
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
							WHERE CurrentFlowStateID = 1236 --Pending Initial Assignment (Clearance Review)
							GROUP BY EntityID
						) M ON M.EntityID = ESH.EntityID
							AND M.MAX_ID <= ESH.ID
					INNER JOIN dbo.EXMFLW_FlowStates FS
							INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID
															AND BS.ID IN (24, 25, 26, 40, 42)	-- Pending Initial Assignment (Clearance Review);Initially Assigned (Clearance Review);Clearance Review Completed
																								-- Routed to Production Scheduler (Clearance Review);Routed to Batch Owner (Clearance Review)
						ON FS.ID = ESH.CurrentFlowStateID
							AND FS.ProcessingSegmentID = 3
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
						, EOH.OwnerUserAccountID
						, UA.Type
						, UA.DisplayName
				FROM dbo.EXMFLW_EntityOwnershipHistory EOH
					INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = EOH.OwnerUserAccountID
			) EOH1 ON EOH1.EntityID = ESH1.EntityID
				AND ESH1.CreatedDateTime BETWEEN EOH1.CreatedDateTime AND EOH1.LEAD_CreatedDateTime
	WHERE CONVERT(DATETIME, CONVERT(DATE, EOH1.CreatedDateTime)) BETWEEN @PARM_START AND @PARM_STOP
		AND E.EntityTypeID = 14 -- CLEARANCE Entity
		
		--AND b.WO_No = '521117'
		----and EOH1.CreatedDateTime between   '12/27/2020' AND  '1/30/2021'
		--and EOH1.DisplayName = 'AMBER WALLACE'

--	SELECT * FROM #TBL_TEMP ORDER BY ESH_CreatedDateTime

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
			, COALESCE(C.DisplayName, T.DisplayName) AS DisplayName
			, T.EntityID
			, CASE WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=5 THEN 1 
						WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=10 THEN 2 ELSE 3 END AS Category_Sort
			, CASE WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=5 THEN 'Reviewed 5 Days' 
						WHEN dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime,  @VAR_CurrentDate)) <=10 THEN 'Reviewed 10 Days' ELSE 'Reviewed > 10 Days' END AS Category
			, CASE	WHEN C.ESH_CreatedDateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime, @VAR_CurrentDate)) <=5 THEN 1 ELSE 0 END AS Review_Count_5
			, CASE	WHEN C.ESH_CreatedDateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime,  @VAR_CurrentDate)) <=10 THEN 1 ELSE 0 END AS Review_Count_10
			, CASE	WHEN C.ESH_CreatedDateTime IS NOT NULL AND dbo.uf_EXM_ProcessingDaysElapsed(CONVERT(DATETIME, CONVERT(DATE, T.ESH_CreatedDateTime)), COALESCE(C.ESH_CreatedDateTime,  @VAR_CurrentDate)) > 10 THEN 1 ELSE 0 END AS Review_Count_Greater_10
			, T.Clearance_Count
	FROM #TBL_TEMP T
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATE, T.ESH_CreatedDateTime)
		LEFT OUTER JOIN
			(
				SELECT	EntityID
						, DisplayName
						, CONVERT(DATETIME, CONVERT(DATE, ESH_CreatedDateTime)) AS ESH_CreatedDateTime
				FROM #TBL_TEMP
				WHERE BaseStateID = 26
			) C ON C.EntityID = T.EntityID
	WHERE T.BaseStateID = 25
--SELECT * FROM #TBL_FINAL
	
SELECT	X.Yr
		, X.Qtr
		, X.Period_No
		, X.PeriodMonth
		, X.DisplayName
		, T1.Total_Count
		, T1.Total_Clearance_Count
		, X.Category_Sort
		, X.Category
		, X.Review_Count
		, X.Clearance_Count
FROM
(
	SELECT	Yr
			, Qtr
			, Period_No
			, PeriodMonth
			, DisplayName
			, Category_Sort
			, Category
			, SUM(Review_Count_5)	AS Review_Count
			, SUM(Clearance_Count) AS Clearance_Count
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
			, 'Reviewed 10 Days' AS Category
			, SUM(Review_Count_10) AS Review_Count
			, SUM(Clearance_Count) AS Clearance_Count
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
			, SUM(Review_Count_Greater_10)	AS Review_Count
			, SUM(Clearance_Count) AS Clearance_Count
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
					, SUM(Clearance_Count) AS Total_Clearance_Count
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