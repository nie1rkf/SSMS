--SELECT *
--FROM dbo.EXMFLW_UserAccounts
--WHERE Department = 'Medical'
--	AND Deleted = 0

--SELECT *
--FROM dbo.EXMFLW_UserAccounts
--ORDER BY DisplayName

--UPDATE dbo.EXMFLW_UserAccounts
--SET Deleted = 1
--WHERE ID = 14

DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_SWITCH	INT

SET @PARM_START = DATEADD(YEAR, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) + 1, 0))
--SET @PARM_START = '1/1/2025'
SET @PARM_STOP = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) + 1, 0))

IF OBJECT_ID('tempdb..#TBL_ChartColor') IS NOT NULL
	DROP TABLE #TBL_ChartColor

CREATE TABLE #TBL_ChartColor
(
	ID				INT
	, ChartColor	VARCHAR(50)
)

IF OBJECT_ID('tempdb..#TBL_CLEARANCES') IS NOT NULL
	DROP TABLE #TBL_CLEARANCES

CREATE TABLE #TBL_CLEARANCES
(
	BATCH_ID		VARCHAR(20)
	, CATEGORY		VARCHAR(5)
	, Nurse			VARCHAR(100)
	, ROW_No		INT
	, IN_DATE		DATETIME
	, OUT_DATE		DATETIME
	, TESTS			INT
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	YR					INT
	, MON_NO			INT
	, [MONTH]			VARCHAR(25)
	, Nurse				VARCHAR(100)
	, Nurse_Color		VARCHAR(50)
	, Participants_CT	INT
	, Resp_CT			INT
	, Other_CT			INT
	, Clearances_CT		INT
)

INSERT INTO #TBL_ChartColor
	VALUES (1, '#800000')		-- Maroon
			, (2, '#32CD32')	-- Purple
			, (3, '#FF0000')		-- Red
			, (4, '#191970')	-- MidnightBlue
			, (5, '#008000')	-- Green
			, (6, '#8a2ae2')	-- Blue Violet
			, (7, '#008080')	-- Teal
			, (8, '#ff7f50')	-- Coral
			, (9, '#696969')	-- Dim Gray
			, (10, '#cd5c5c')	-- Indian Red

INSERT INTO #TBL_CLEARANCES
	SELECT	T.BATCH_ID	
			, T.CATEGORY
			, T.Nurse
			, N.ROW_No
			, MAX(T.IN_DATE) AS IN_DATE
			, MAX(T.OUT_DATE) AS OUT_DATE
			, SUM(T.TESTS) AS TESTS
	FROM
	(
		SELECT	BATCH_ID
				, 'R' AS CATEGORY
				, Resp_Clearance_Date_Marked_For_Review AS IN_DATE
				, Resp_Clearance_Date_Review_Completed AS OUT_DATE
				, COALESCE(B.Resp_Clearance_Tests_Keyed, 0) + COALESCE(B.Resp_Clearance_Tests_Imported, 0) AS TESTS
				, COALESCE(B.Resp_Clearance_Name_Keyer, B.Resp_Clearance_Name_Importer) AS Nurse
		FROM BATCH B
		WHERE COALESCE(B.Resp_Clearance_Date_Review_Completed, B.Resp_Clearance_Date_Marked_For_Review, B.START) BETWEEN @PARM_START AND @PARM_STOP
			AND ((COALESCE(B.Resp_Clearance_Tests_Keyed, 0) + COALESCE(B.Resp_Clearance_Tests_Imported, 0) > 0
			AND (@PARM_SWITCH = 1 OR @PARM_SWITCH IS NULL))

			OR (B.Resp_Clearance_Date_Marked_For_Review IS NOT NULL
				AND B.Resp_Clearance_Date_Review_Completed IS NULL
				AND (@PARM_SWITCH = 2 OR @PARM_SWITCH IS NULL)))
		
		UNION ALL
		SELECT	BATCH_ID
				, 'O' AS CATEGORY
				, Other_Clearance_Date_Marked_For_Review AS IN_DATE
				, Other_Clearance_Date_Review_Completed AS OUT_DATE
				, COALESCE(B.Other_Clearance_Tests_Keyed, 0)  + COALESCE(B.Other_Clearance_Tests_Imported, 0) AS TESTS
				, COALESCE(B.Other_Clearance_Name_Keyer, B.Other_Clearance_Name_Importer) AS Nurse
		FROM BATCH B
		WHERE COALESCE(B.Resp_Clearance_Date_Review_Completed, B.Resp_Clearance_Date_Marked_For_Review, B.START) BETWEEN @PARM_START AND @PARM_STOP
			AND ((COALESCE(B.Other_Clearance_Tests_Keyed, 0)  + COALESCE(B.Other_Clearance_Tests_Imported, 0) > 0
			AND (@PARM_SWITCH = 1 OR @PARM_SWITCH IS NULL))
			
			OR 	(B.Other_Clearance_Date_Marked_For_Review IS NOT NULL
				AND B.Other_Clearance_Date_Review_Completed IS NULL
				AND (@PARM_SWITCH = 2 OR @PARM_SWITCH IS NULL)))
	) T
		INNER JOIN 
			(
				SELECT SAMAccountName
						, ROW_NUMBER() OVER (ORDER BY SAMAccountName) AS ROW_No
				FROM dbo.EXMFLW_UserAccounts
				WHERE Department = 'Medical'
					AND Deleted = 0
			) N ON N.SAMAccountName = T.Nurse
	GROUP BY T.BATCH_ID
			, T.CATEGORY
			, T.Nurse
			, n.ROW_No

--	SELECT * FROM #TBL_CLEARANCES

INSERT INTO #TBL_FINAL
	SELECT	YR
			, MON_NO
			, [MONTH]
			, Nurse
			, C.ChartColor AS Nurse_Color
			, SUM([# Of Participants]) AS Participants_CT
			, SUM([# Of Resp] 		 ) AS Resp_CT
			, SUM([# Of Other]		 ) AS Other_CT
			, SUM([# Of Clearances]	 ) AS Clearances_CT
	FROM
	(
		SELECT	YEAR(COALESCE(C.OUT_DATE, C.IN_DATE, B.START)) AS YR
			, MONTH(COALESCE(C.OUT_DATE, C.IN_DATE, B.START)) AS MON_NO
			, DATENAME(MONTH, COALESCE(C.OUT_DATE, C.IN_DATE, B.START)) AS [MONTH]
			, C.Nurse
			, C.ROW_No
			, COALESCE(B.MMP_Total_Participants, 0) AS [# Of Participants]
			, CASE WHEN C.CATEGORY = 'R' THEN TESTS ELSE 0 END AS [# Of Resp] 
			, CASE WHEN C.CATEGORY = 'O' THEN TESTS ELSE 0 END AS [# Of Other]
			, COALESCE(C.TESTS, 0) AS [# Of Clearances]
		FROM dbo.BATCH B
			LEFT OUTER JOIN #TBL_CLEARANCES C ON C.BATCH_ID = B.BATCH_ID
		WHERE (COALESCE(C.OUT_DATE, C.IN_DATE, B.START) >= @PARM_START AND COALESCE(C.OUT_DATE, C.IN_DATE, B.START) <= @PARM_STOP)
			AND (((C.TESTS > 0
				OR COALESCE(B.Special_Notifications_Performed, 0) > 0
				OR COALESCE(B.DOT_Clearances_Performed, 0) > 0
				OR COALESCE(B.PMD_Letters_Performed, 0) > 0)
				AND (@PARM_SWITCH = 1 OR @PARM_SWITCH IS NULL))
			
			OR ((C.IN_DATE IS NOT NULL AND C.OUT_DATE IS NULL AND C.TESTS  > 0)
				AND (@PARM_SWITCH = 2 OR @PARM_SWITCH IS NULL)))
	) X
		INNER JOIN #TBL_ChartColor C ON C.ID = X.ROW_No
	WHERE X.Nurse IS NOT NULL
	GROUP BY YR
			, MON_NO
			, [MONTH]
			, Nurse
			, C.ChartColor
--SELECT *
--FROM #TBL_FINAL
--ORDER BY YR
--		, MON_NO

;WITH CTE
AS
(
	SELECT	YR					
			, MON_NO			
			, [MONTH]			
			, Nurse
			, Nurse_Color
			, CONVERT(DEC(10,1), ROUND(((LAG(Participants_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Participants_CT) * 1.0) / 2, 1)) AS Lag_Participants_CT
			, Participants_CT
			, CONVERT(DEC(10,1), ROUND(((LEAD(Participants_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Participants_CT) * 1.0) / 2, 1)) AS Lead_Participants_CT

			, CONVERT(DEC(10,1), ROUND(((LAG(Resp_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Resp_CT) * 1.0) / 2, 1)) AS Lag_Resp_CT
			, Resp_CT			
			, CONVERT(DEC(10,1), ROUND(((LEAD(Resp_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Resp_CT) * 1.0) / 2, 1)) AS Lead_Resp_CT
			, CONVERT(DEC(10,1), ROUND(((LAG(Other_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Other_CT) * 1.0) / 2, 1)) AS Lag_Other_CT
			, Other_CT			
			, CONVERT(DEC(10,1), ROUND(((LEAD(Other_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Other_CT) * 1.0) / 2, 1)) AS Lead_Other_CT
			, CONVERT(DEC(10,1), ROUND(((LAG(Clearances_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Clearances_CT) * 1.0) / 2, 1)) AS Lag_Clearances_CT
			, Clearances_CT		
			, CONVERT(DEC(10,1), ROUND(((LEAD(Clearances_CT) OVER (PARTITION BY Nurse ORDER BY YR, MON_NO) + Clearances_CT) * 1.0) / 2, 1)) AS Lead_Clearances_CT
	FROM #TBL_FINAL


)
SELECT *
FROM
(
SELECT	YR					
		, MON_NO			
		, [MONTH]			
		, Nurse
		, Nurse_Color
		, 1 AS Type
		, Lag_Participants_CT	AS Participants_CT
		, Lag_Resp_CT			AS Resp_CT
		, Lag_Other_CT			AS Other_CT
		, Lag_Clearances_CT		AS Clearances_CT
FROM CTE
UNION ALL
SELECT	YR					
		, MON_NO			
		, [MONTH]			
		, Nurse
		, Nurse_Color
		, 2 AS Type
		, Participants_CT	AS Participants_CT
		, Resp_CT			AS Resp_CT
		, Other_CT			AS Other_CT
		, Clearances_CT		AS Clearances_CT
FROM CTE
UNION ALL
SELECT	YR					
		, MON_NO			
		, [MONTH]			
		, Nurse
		, Nurse_Color
		, 3 AS Type
		, Lead_Participants_CT	AS Participants_CT
		, Lead_Resp_CT			AS Resp_CT
		, Lead_Other_CT			AS Other_CT
		, Lead_Clearances_CT	AS Clearances_CT
FROM CTE
) T
where Nurse = 'debbie.jonas'
ORDER BY YR, MON_NO, Type

