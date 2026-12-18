/*
-- XM_Import_Data
DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT CASE WHEN DATEPART(DW, GETDATE()) <= 2 
								THEN DATEADD(d, -4, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))) 
								ELSE DATEADD(d, -2, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))) END)
SET @PARM_STOP = CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101)) + '04:45'

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	LastImportDate	DATETIME
	, TEST_DATE	DATETIME
	, ImportType	VARCHAR(20)
	, ImportStatus	VARCHAR(20)
	, WorkOrder	VARCHAR(20)
	, BatchId		VARCHAR(20)
	, ORG2_ID		VARCHAR(12)
	, ORG_NAME	VARCHAR(50)
	, SET_CODE	VARCHAR(30)
	, Total_Participants	INT
	, Total_Tests	INT
	, Tech		VARCHAR(40)
	, Exception	VARCHAR(8000)
)

IF OBJECT_ID('tempdb..#TBL_XRAY_CT') IS NOT NULL
    DROP TABLE #TBL_XRAY_CT

CREATE TABLE #TBL_XRAY_CT
(
	WorkOrder	VARCHAR(20)
	, BatchId		VARCHAR(20)
	, ImportStatus	VARCHAR(25)
	, CT		INT
	, TOTAL		INT
)

---------------------------------------------------------------------------------------------------------	
-- Audio
---------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_FINAL
	-- ImportStatus = 'Exception'
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'Audio' AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, 'There are ' + CONVERT(VARCHAR(10), EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		INNER JOIN
			(
				SELECT	I.WorkOrder
						, I.BatchId
						, COUNT(H.EMPLOYEE_ID) AS EXCEPTION_CT
				FROM dbo.EXM_FDI_Hearing H
					INNER JOIN dbo.EXM_FDI_Personnel P ON P.ImportId = H.ImportId
								AND P.Employee_ID = H.Employee_ID
					INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = H.ImportId
				WHERE P.ImportStatus = 'EXCEPTION'
					AND H.ImportStatus IS NULL
				GROUP BY I.WorkOrder
						, I.BatchId
			) T ON T.WorkOrder = I.WorkOrder
				AND T.BatchId = I.BatchId
	
	-- ImportStatus = 'Processed'
	UNION ALL
	SELECT	LastImportDate		
			, TEST_DATE			
			, ImportType		
			, ImportStatus		
			, WorkOrder			
			, BatchId			
			, ORG2_ID			
			, ORG_NAME			
			, SET_CODE			
			, Total_Participants
			, Total_Tests
			, Tech	
			, Exception
	FROM
	(
		SELECT	I.LastImportDate
				, I.TestingDate AS TEST_DATE
				, 'Audio' AS ImportType
				, I.ImportStatus
				, I.WorkOrder
				, I.BatchId
				, I.ORG2_ID
				, O2.ORG_NAME
				, O2.SET_CODE
				, COALESCE(S.Total_Participants, 0) AS Total_Participants
				, COALESCE(S.Total_Tests, 0) AS Total_Tests
				, NULL AS Tech
				, NULL AS Exception
		FROM dbo.EXM_FDI_Import I
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
			INNER JOIN 
				(
					SELECT	ImportId
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(Employee_ID) AS Total_Tests
					FROM dbo.EXM_FDI_Hearing 
					GROUP BY ImportId
				) S ON S.ImportId = I.ImportId
		WHERE I.ImportStatus IN ('Processed')
			AND I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
			AND I.ImportType = 'SprintWare'
	) T
	WHERE Total_Tests > 0

---------------------------------------------------------------------------------------------------------	
-- Respfit
---------------------------------------------------------------------------------------------------------
	-- ImportStatus = 'Exception'
INSERT INTO #TBL_FINAL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'Respfit' AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, 'There are ' + CONVERT(VARCHAR(10), EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		INNER JOIN
			(
				SELECT	I.WorkOrder
						, I.BatchId
						, COUNT(R.EMPLOYEE_ID) AS EXCEPTION_CT
				FROM dbo.EXM_FDI_RespFit R
					INNER JOIN dbo.EXM_FDI_Personnel P ON P.ImportId = R.ImportId
							AND P.Employee_ID = R.Employee_ID
					INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = R.ImportId
				WHERE P.ImportStatus = 'EXCEPTION'
					AND R.ImportStatus IS NULL
				GROUP BY I.WorkOrder
						, I.BatchId
			) T ON T.WorkOrder = I.WorkOrder
				AND T.BatchId = I.BatchId
	
	-- ImportStatus = 'Processed'
	UNION ALL
	SELECT	LastImportDate		
			, TEST_DATE			
			, ImportType		
			, ImportStatus		
			, WorkOrder			
			, BatchId			
			, ORG2_ID			
			, ORG_NAME			
			, SET_CODE			
			, Total_Participants
			, Total_Tests
			, Tech	
			, Exception
	FROM
	(
		SELECT	I.LastImportDate
				, I.TestingDate AS TEST_DATE
				, 'Respfit' AS ImportType
				, I.ImportStatus
				, I.WorkOrder
				, I.BatchId
				, I.ORG2_ID
				, O2.ORG_NAME
				, O2.SET_CODE
				, COALESCE(S.Total_Participants, 0) AS Total_Participants
				, COALESCE(S.Total_Tests, 0) AS Total_Tests
				, NULL AS Tech
				, NULL AS Exception
		FROM dbo.EXM_FDI_Import I
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
			INNER JOIN 
				(
					SELECT	ImportId
							, COUNT(DISTINCT Employee_ID) AS Total_Participants
							, COUNT(Employee_ID) AS Total_Tests
					FROM dbo.EXM_FDI_RespFit
					GROUP BY ImportId
				) S ON S.ImportId = I.ImportId
		WHERE I.ImportStatus IN ('Processed')
			AND I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
			AND I.ImportType = 'RespFit'
	) T

---------------------------------------------------------------------------------------------------------	
-- XRay
---------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_XRAY_CT
	SELECT	I.WorkOrder
			, I.BatchId
			, XWP.ImportStatus
			, COUNT(XWP.ImportStatus) AS CT
			, 0 AS TOTAL
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_FDI_Xray_WorksheetParticipant XWP on XWP.ImportId = I.ImportId
	WHERE XWP.ImportStatus IN ('Processed')
		AND I.LastImportDate BETWEEN  '8/18/2013' AND @PARM_STOP
		AND I.BatchId IS NOT NULL
	GROUP BY I.WorkOrder
			, I.BatchId
			, XWP.ImportStatus

UPDATE X
SET TOTAL = T.TOTAL
FROM #TBL_XRAY_CT X
	INNER JOIN 
		(
			SELECT	I.WorkOrder
					, I.BatchId
					, COUNT(XWP.ImportStatus) AS TOTAL
			FROM dbo.EXM_FDI_Import I
				INNER JOIN dbo.EXM_FDI_Xray_WorksheetParticipant XWP on XWP.ImportId = I.ImportId
			WHERE I.ImportType = 'Xray'
				AND XWP.ImportStatus NOT IN ('Staged', 'Staging')
			GROUP BY I.WorkOrder
					, I.BatchId
		) T ON T.WorkOrder = X.WorkOrder
			AND T.BatchId = X.BatchId
WHERE X.ImportStatus = 'Processed'

--SELECT * FROM @TBL_XRAY_CT WHERE WorkOrder = @PARM_EVENTID

INSERT INTO #TBL_FINAL
	-- ImportStatus = 'Exception' from dbo.EXM_FDI_Xray_WorksheetParticipant
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'XRay' AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, 'There are ' + CONVERT(VARCHAR(10), T.EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		INNER JOIN
			(
				SELECT	I.WorkOrder
						, I.BatchId
						, COUNT(XWP.EMPLOYEEID) AS EXCEPTION_CT
				FROM dbo.EXM_FDI_Xray_WorksheetParticipant XWP
					INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = XWP.ImportId
				WHERE XWP.ImportStatus = 'EXCEPTION'
				GROUP BY I.WorkOrder
						, I.BatchId
			) T ON T.WorkOrder = I.WorkOrder
				AND T.BatchId = I.BatchId

	-- ImportStatus = 'Exception' from dbo.EXM_FDI_Xray_Image
	UNION ALL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'XRay' AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, 'There are ' + CONVERT(VARCHAR(10), EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		INNER JOIN
			(
				SELECT	I.WorkOrder
						, I.BatchId
						, COUNT(XWP.EMPLOYEEID) AS EXCEPTION_CT
				FROM dbo.EXM_FDI_Xray_Image XWP
					INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = XWP.ImportId
				WHERE XWP.ImportStatus = 'EXCEPTION'
				GROUP BY I.WorkOrder
						, I.BatchId
			) T ON T.WorkOrder = I.WorkOrder
				AND T.BatchId = I.BatchId

	-- ImportStatus = 'Partially Processed'
	UNION ALL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'XRay' AS ImportType
			, 'Partially Processed' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, X.CT AS Total_Participants
			, X.TOTAL AS Total_Tests
			, I.Tech
			, CONVERT(VARCHAR(10), CONVERT(DEC(5,1), ((X.CT / (X.TOTAL * 1.0)) * 100))) + '%'
				+ CASE WHEN (X.CT / X.TOTAL) < 1 THEN ' Completed.  Missing ' + CONVERT(VARCHAR(5), X.TOTAL - X.CT) + ' Exam.' ELSE '' END AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN #TBL_XRAY_CT X ON X.WorkOrder = I.WorkOrder
							AND X.BatchId = I.BatchId
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
	WHERE X.CT < X.TOTAL

	-- ImportStatus = 'Processed'
	UNION ALL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'XRay' AS ImportType
			, 'Processed' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, X.CT AS Total_Participants
			, X.TOTAL AS Total_Tests
			, NULL AS Tech
			, CONVERT(VARCHAR(10), CONVERT(DEC(5,1), ((X.CT / (X.TOTAL * 1.0)) * 100))) + '%'
				+ CASE WHEN (X.CT / X.TOTAL) < 1 THEN ' Completed.  Missing ' + CONVERT(VARCHAR(5), X.TOTAL - X.CT) + ' Exam.' ELSE '' END AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN #TBL_XRAY_CT X ON X.WorkOrder = I.WorkOrder
							AND X.BatchId = I.BatchId
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
		LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
	WHERE I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
		AND X.CT = X.TOTAL

---------------------------------------------------------------------------------------------------------	
-- Vision
---------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_FINAL
	-- ImportStatus = 'Exception' 
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'Vision' AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, 'There are ' + CONVERT(VARCHAR(10), T.EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		INNER JOIN
			(
				SELECT	I.WorkOrder
						, I.BatchId
						, COUNT(V.Employee_ID) AS EXCEPTION_CT
				FROM dbo.EXM_FDI_Vision V
					INNER JOIN dbo.EXM_FDI_Personnel P ON P.ImportId = V.ImportId
							AND P.Employee_ID = V.Employee_ID
					INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = V.ImportId
				WHERE P.ImportStatus IN ('EXCEPTION', 'ERROR')
					AND V.ImportStatus IS NULL
				GROUP BY I.WorkOrder
						, I.BatchId
			) T ON T.WorkOrder = I.WorkOrder
				AND T.BatchId = I.BatchId
/*
	-- ImportStatus = 'Processed'
	UNION ALL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'Vision' AS ImportType
			, I.ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, COALESCE(V.Total_Participants, 0) AS Total_Participants
			, COALESCE(V.Total_Tests, 0) AS Total_Tests
			, NULL AS Tech
			, NULL AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
		INNER JOIN 
			(
				SELECT	ImportId
						, COUNT(DISTINCT Employee_ID) AS Total_Participants
						, COUNT(Employee_ID) AS Total_Tests
				FROM dbo.EXM_FDI_Vision 
				GROUP BY ImportId
			) V ON V.ImportId = I.ImportId
	WHERE I.ImportStatus IN ('Processed')
		AND I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
*/
---------------------------------------------------------------------------------------------------------	
-- CVISIT
---------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_FINAL
	-- ImportStatus = 'Exception' 
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'CVisit' AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, 'There are ' + CONVERT(VARCHAR(10), T.EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		INNER JOIN
			(
				SELECT	I.WorkOrder
						, I.BatchId
						, COUNT(CV.Employee_ID) AS EXCEPTION_CT
				FROM dbo.EXM_FDI_CVisit CV
					INNER JOIN dbo.EXM_FDI_Personnel P ON P.ImportId = CV.ImportId
							AND P.Employee_ID = CV.Employee_ID
					INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = CV.ImportId
				WHERE P.ImportStatus IN ('EXCEPTION', 'ERROR')
					AND CV.ImportStatus IS NULL
				GROUP BY I.WorkOrder
						, I.BatchId
			) T ON T.WorkOrder = I.WorkOrder
				AND T.BatchId = I.BatchId
/*
	-- ImportStatus = 'Processed'
	UNION ALL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'CVisit' AS ImportType
			, I.ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, COALESCE(CV.Total_Participants, 0) AS Total_Participants
			, COALESCE(CV.Total_Tests, 0) AS Total_Tests
			, NULL AS Tech
			, NULL AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
		INNER JOIN 
			(
				SELECT	ImportId
						, COUNT(DISTINCT Employee_ID) AS Total_Participants
						, COUNT(Employee_ID) AS Total_Tests
				FROM dbo.EXM_FDI_CVisit 
				GROUP BY ImportId
			) CV ON CV.ImportId = I.ImportId
	WHERE I.ImportStatus IN ('Processed')
		AND I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
*/
---------------------------------------------------------------------------------------------------------	
-- Spiro
---------------------------------------------------------------------------------------------------------
INSERT INTO #TBL_FINAL
	-- ImportStatus = 'Exception' 
	SELECT  I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'Spiro' AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, 'There are ' + CONVERT(VARCHAR(10), T.EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
		INNER JOIN
			(
				SELECT	FS.ImportId 
					, COUNT(FS.Employee_ID) AS EXCEPTION_CT
				FROM dbo.EXM_FDI_Spiro FS
					INNER JOIN dbo.EXM_FDI_Personnel fP ON FP.ImportId = FS.ImportId
									AND FP.Employee_ID = FS.Employee_ID
					INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FS.ImportId
				WHERE FP.ImportStatus IN ('EXCEPTION', 'ERROR')
					AND FS.ImportStatus IS NULL
				GROUP BY FS.ImportId 
			) T ON	T.ImportId = I.ImportId
/*
	-- ImportStatus = 'Processed'
	UNION ALL
	SELECT  I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'Spiro' AS ImportType
			, I.ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, COALESCE(S.Total_Participants, 0) AS Total_Participants
			, COALESCE(S.Total_Tests, 0) AS Total_Tests
			, NULL AS Tech
			, NULL AS Exception
	FROM dbo.EXM_FDI_Import I
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
			INNER JOIN 
				(
					SELECT	ImportId
							, COUNT(distinct Employee_ID) AS Total_Participants
							, COUNT(Employee_ID) AS Total_Tests
					FROM dbo.EXM_FDI_Spiro 
					WHERE COALESCE(Calibration, 0) <> 'True'
					GROUP BY ImportId
				) S ON S.ImportId = I.ImportId
	WHERE I.ImportStatus IN ('Processed')
			AND I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
*/
---------------------------------------------------------------------------------------------------------	
-- -- ImportStatus = 'Load Failed' for all ImportTypes
---------------------------------------------------------------------------------------------------------	
INSERT INTO #TBL_FINAL
	-- ImportStatus = All but XRAY
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, CASE WHEN I.ImportType = 'SprintWare' THEN 'Audio' ELSE I.ImportType END AS ImportType
			, I.ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, I.Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
	WHERE I.OriginalImportDate >= @PARM_START AND I.LastImportDate <= @PARM_STOP
		AND I.ImportStatus IN ('Load Failed')

	-- ImportStatus = XRAY
	UNION ALL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, 'XRay' AS ImportType
			, I.ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Tech
			, I.Exception
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.EXM_FDI_Xray_WorksheetParticipant XWP on XWP.ImportId = I.ImportId
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
					AND O2.ORG_ID NOT IN ('100000', '100001')
	WHERE I.OriginalImportDate >= @PARM_START AND I.LastImportDate <= @PARM_STOP
		AND I.ImportStatus IN ('Load Failed')
			
SELECT	*
FROM #TBL_FINAL
--WHERE WorkOrder = @PARM_EVENTID
ORDER BY ImportStatus
		, ImportType
		, CONVERT(DATE, LastImportDate)
		, ORG_NAME
		, WorkOrder
		, BatchId

*/

---------------------------------------------------------------------------------------------------------
-- XM_Test Exceptions
---------------------------------------------------------------------------------------------------------	
-- Audio
---------------------------------------------------------------------------------------------------------
SELECT  *
FROM
(
	SELECT	I.ImportId
			, 'Audio' AS TEST_CATEGORY
			, COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
			, FP.LAST_NAME + ', ' + FP.FIRST_NAME AS LNF_NAME
			, T.ORG2_ID
			, O2.ORG_NAME	
			, CONVERT(VARCHAR(10), I.LastImportDate, 101) AS DISPLAY_DATE
			, I.LastImportDate
			, I.WorkOrder
			, I.BatchId
			, I.Tech
			, T.ImportStatus
			, COALESCE(T.Exception, FP.Exception) AS EXCEPTION
			, T.Exception AS TEST_EXCEPTION
			, FP.Exception AS PERSONNEL_EXCEPTION
	FROM dbo.EXM_FDI_Hearing T
		INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
						AND FP.Employee_ID = T.Employee_ID
		INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
		LEFT OUTER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
						AND O2.ORG_ID NOT IN ('100000', '100001')
	WHERE FP.ImportStatus = 'EXCEPTION'
		AND T.ImportStatus IS NULL
		AND I.ImportStatus = 'Processed'

	---------------------------------------------------------------------------------------------------------
	-- Respfit
	---------------------------------------------------------------------------------------------------------
	UNION ALL
	SELECT	DISTINCT I.ImportId
			, 'Respfit' AS TEST_CATEGORY
			, COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
			, FP.LAST_NAME + ', ' + FP.FIRST_NAME AS LNF_NAME
			, I.ORG2_ID
			, O2.ORG_NAME	
			, CONVERT(VARCHAR(10), I.LastImportDate, 101) AS DISPLAY_DATE
			, I.LastImportDate
			, I.WorkOrder
			, I.BatchId
			, I.Tech
			, T.ImportStatus
			, COALESCE(T.Exception, FP.Exception) AS EXCEPTION
			, T.Exception AS TEST_EXCEPTION
			, FP.Exception AS PERSONNEL_EXCEPTION
	FROM dbo.EXM_FDI_RespFit T
		INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
						AND FP.Employee_ID = T.Employee_ID
		INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
		LEFT OUTER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
						AND O2.ORG_ID NOT IN ('100000', '100001')
	WHERE (T.ImportStatus = 'EXCEPTION' OR FP.ImportStatus = 'EXCEPTION') --or  T.ImportStatus IS NULL
		AND I.ImportStatus = 'Processed'
		AND COALESCE(T.Exception, FP.Exception) NOT LIKE '%duplicate%'


	---------------------------------------------------------------------------------------------------------	
	-- XRay
	---------------------------------------------------------------------------------------------------------
	UNION ALL
	SELECT	I.ImportId
			, 'XRay' AS TEST_CATEGORY
			, XWP.EmployeeID
			, XWP.LastName + ', ' + XWP.FirstName AS LNF_NAME
			, I.ORG2_ID
			, O2.ORG_NAME	
			, CONVERT(VARCHAR(10), I.LastImportDate, 101) AS DISPLAY_DATE
			, I.LastImportDate
			, I.WorkOrder
			, I.BatchId
			, I.Tech
			, XWP.ImportStatus
			, ExceptionMessage AS EXCEPTION
			, XWP.Exception AS TEST_EXCEPTION
			, NULL AS PERSONNEL_EXCEPTION
	FROM dbo.EXM_FDI_Xray_WorksheetParticipant XWP
		INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = XWP.ImportId
		LEFT OUTER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
						AND O2.ORG_ID NOT IN ('100000', '100001')
	WHERE XWP.ImportStatus = 'EXCEPTION'
		AND I.BatchId IS NOT NULL
		AND I.ImportStatus = 'Processed'
/*
	---------------------------------------------------------------------------------------------------------
	-- Vision
	---------------------------------------------------------------------------------------------------------
	UNION ALL
	SELECT	DISTINCT I.ImportId
			, 'Vision' AS TEST_CATEGORY
			, COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
			, FP.LAST_NAME + ', ' + FP.FIRST_NAME AS LNF_NAME
			, I.ORG2_ID
			, O2.ORG_NAME	
			, CONVERT(VARCHAR(10), I.LastImportDate, 101) AS DISPLAY_DATE
			, I.LastImportDate
			, I.WorkOrder
			, I.BatchId
			, I.Tech
			, T.ImportStatus
			, COALESCE(T.Exception, FP.Exception) AS EXCEPTION
			, T.Exception AS TEST_EXCEPTION
			, FP.Exception AS PERSONNEL_EXCEPTION
	FROM dbo.EXM_FDI_Vision T
		INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
						AND FP.Employee_ID = T.Employee_ID
		INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
		LEFT OUTER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
						AND O2.ORG_ID NOT IN ('100000', '100001')
	WHERE (T.ImportStatus = 'EXCEPTION' OR FP.ImportStatus IN ('EXCEPTION')) --or  T.ImportStatus IS NULL
		AND I.ImportStatus = 'Processed'

	---------------------------------------------------------------------------------------------------------
	-- CVisit
	---------------------------------------------------------------------------------------------------------
	UNION ALL
	SELECT	DISTINCT I.ImportId
			, 'CVisit' AS TEST_CATEGORY
			, COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
			, FP.LAST_NAME + ', ' + FP.FIRST_NAME AS LNF_NAME
			, I.ORG2_ID
			, O2.ORG_NAME	
			, CONVERT(VARCHAR(10), I.LastImportDate, 101) AS DISPLAY_DATE
			, I.LastImportDate
			, I.WorkOrder
			, I.BatchId
			, T.ImportStatus
			, I.Tech
			, COALESCE(T.Exception, FP.Exception) AS EXCEPTION
			, T.Exception AS TEST_EXCEPTION
			, FP.Exception AS PERSONNEL_EXCEPTION
	FROM dbo.EXM_FDI_CVisit T
		INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = T.ImportId
						AND FP.Employee_ID = T.Employee_ID
		INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = T.ImportId
		LEFT OUTER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
						AND O2.ORG_ID NOT IN ('100000', '100001')
	WHERE (T.ImportStatus = 'EXCEPTION' OR FP.ImportStatus IN ('EXCEPTION'))
		AND I.ImportStatus = 'Processed'

	---------------------------------------------------------------------------------------------------------
	-- Spiro
	---------------------------------------------------------------------------------------------------------
	UNION ALL
	SELECT  I.ImportId
			, 'Spiro' AS TEST_CATEGORY
			, COALESCE(FP.XID, FP.Second_ID) AS Employee_ID
			, FP.LAST_NAME + ', ' + FP.FIRST_NAME AS LNF_NAME
			, I.ORG2_ID
			, O2.ORG_NAME   
			, CONVERT(VARCHAR(10), I.LastImportDate, 101) AS DISPLAY_DATE
			, I.LastImportDate
			, I.WorkOrder
			, I.BatchId
			, I.Tech
			, FS.ImportStatus
			, CASE	WHEN FP.ImportStatus NOT IN ('VERIFIED','FOUND','CREATED') 
					THEN COALESCE('Person:(' + NULLIF(FP.Exception, 0) + ')', 0) ELSE '' END
				+ CASE	WHEN FS.ImportStatus = 'EXCEPTION' AND FS.Exception = '[MISSING DATA]' 
						THEN 'Test:(Must enter test from PDF)' ELSE COALESCE('Test:('   + NULLIF(FS.Exception, 0) + ')', 0) END AS EXCEPTION 					
			, FS.Exception AS TEST_EXCEPTION
			, FP.Exception AS PERSONNEL_EXCEPTION
	FROM dbo.EXM_FDI_Spiro FS
			INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FS.ImportId
											AND FP.Employee_ID = FS.Employee_ID
			INNER JOIN dbo.EXM_FDI_Import I ON I.ImportId = FS.ImportId
			LEFT OUTER JOIN dbo.SPIROMETRY S ON S.EMPLOYEE_ID = FP.XID
											AND S.TEST_DATE = FS.TestDate
											--AND S.TEST_TIME = FS.TestTime
			LEFT OUTER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
						AND O2.ORG_ID NOT IN ('100000', '100001')
			INNER JOIN
				(
					SELECT	ImportId
					FROM 
					(
						SELECT	ImportId
								, Filepath
								, ROW_NUMBER() OVER (PARTITION BY REVERSE(LEFT(REVERSE(Filepath), CHARINDEX('\', REVERSE(Filepath)) - 1)) ORDER BY Originalimportdate DESC) AS ROWNO
						FROM dbo.EXM_FDI_Import
						WHERE COALESCE(Filepath, 0) <> ''
							AND Filepath NOT LIKE '[a-z]:\'
							AND ImportType = 'Mobilecapture '
							AND CHARINDEX('\', REVERSE(Filepath)) > 0
					) T1
					WHERE ROWNO = 1
				) lastLOAD on lastLOAD.ImportId = FS.ImportId

	WHERE (FS.ImportStatus = 'EXCEPTION' OR FP.ImportStatus IN ('EXCEPTION'))
		AND I.ImportStatus = 'Processed'
		AND S.EMPLOYEE_ID IS NULL
*/
) T
ORDER BY TEST_CATEGORY
		, WorkOrder
		, LNF_NAME
---------------------------------------------------------------------------------------------------------

/*
DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME

SET @PARM_START = '8/18/2013'
SET @PARM_STOP = CONVERT(DATETIME, CONVERT(VARCHAR(10), DATEADD(d, -2, GETDATE()), 101))
-- SET @PARM_STOP = '8/20/2013'
*/
/*
---------------------------------------------------------------------------------------------------------
-- XM_WO_No_Batches
---------------------------------------------------------------------------------------------------------
DECLARE @TBL_DATES TABLE
(
	WO_No					VARCHAR(20)
	, SERVICE_START_DATE	DATETIME
	, SERVICE_END_DATE		DATETIME
	, TEST_DAYS				INT
	, CT_DAYS_UPLOADED		INT
)

DECLARE @TBL_TESTS_DATES TABLE
(
	WO_No					VARCHAR(20)
	, WO_TEST_DATE			DATETIME
)

DECLARE @TBL_TEMP TABLE
(
	WO_No					VARCHAR(20)
	, AE					VARCHAR(65)
	, SERVICE_TYPE			VARCHAR(20)
	, STATUS				VARCHAR(20)
	, SERVICE_START_DATE	DATETIME
	, SERVICE_END_DATE		DATETIME
	, ORG9_ID				VARCHAR(20)
	, ORG9_NAME				VARCHAR(30)
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ImportStatus			VARCHAR(25)
	, WO_TEST_DATE			DATETIME
	, RF					INT
)

DECLARE #TBL_FINAL TABLE
(
	WO_No					VARCHAR(20)
	, AE					VARCHAR(65)
	, SERVICE_TYPE			VARCHAR(20)
	, STATUS				VARCHAR(20)
	, SERVICE_START_DATE	DATETIME
	, SERVICE_END_DATE		DATETIME
	, ORG9_ID				VARCHAR(20)
	, ORG9_NAME				VARCHAR(30)
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ImportStatus			VARCHAR(25)
	, WO_TEST_DATE			DATETIME
	, RF					INT
	, RSE_WO_No				VARCHAR(20)
	, RSE_DATE				DATETIME
	, H_WO_No				VARCHAR(20)
	, H_BATCH_ID			VARCHAR(20)
	, H_TEST_DATE			DATETIME
)

INSERT INTO @TBL_DATES
	SELECT	DISTINCT WOH.No_ AS WO_No
			, WOH.[Service Start Date] AS SERVICE_START_DATE
			, WOH.[Service End Date] AS SERVICE_END_DATE
			, DATEDIFF(d, WOH.[Service Start Date], CASE WHEN WOH.[Service End Date] > @PARM_STOP THEN @PARM_STOP - 1 ELSE WOH.[Service End Date] END) + 1 AS TEST_DAYS
			, COUNT(I.WorkOrder) AS CT_DAYS_UPLOADED
	FROM dbo.EXM_FDI_Import I
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = I.WorkOrder COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE I.LastImportDate BETWEEN  @PARM_START AND @PARM_STOP
		AND I.ImportStatus IN ('Processed')
		AND I.BatchId IS NOT NULL
		AND WOH.Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.service_type IN ('AUDIO')
	GROUP BY WOH.No_
			, WOH.[Service Start Date]
			, WOH.[Service End Date]
			, DATEDIFF(d, WOH.[Service Start Date], CASE WHEN WOH.[Service End Date] > @PARM_STOP THEN @PARM_STOP - 1 ELSE WOH.[Service End Date] END)

--SELECT * FROM @TBL_DATES WHERE WO_No = @PARM_EVENTID

DELETE 
FROM @TBL_DATES 
WHERE TEST_DAYS = CT_DAYS_UPLOADED
	OR TEST_DAYS < CT_DAYS_UPLOADED

DECLARE @CT INT
DECLARE @WO_No VARCHAR(20)
DECLARE @TEST_DAYS INT
DECLARE @LOOPING INT

SET @CT = (SELECT COUNT(WO_No) AS CT FROM @TBL_DATES)

WHILE @CT > 0
BEGIN	
	SET @WO_No = (SELECT TOP 1 WO_No FROM @TBL_DATES)
	SET @TEST_DAYS = (SELECT TEST_DAYS FROM (SELECT DISTINCT WO_No, TEST_DAYS FROM @TBL_DATES) T WHERE WO_No = @WO_No)
	
	SET @LOOPING = 0
	WHILE @TEST_DAYS > @LOOPING
	BEGIN
		INSERT INTO @TBL_TESTS_DATES
			SELECT	WO_No				
					, DATEADD(D, @LOOPING, SERVICE_START_DATE) AS WO_TEST_DATE
			FROM 
			(
				SELECT	DISTINCT WO_No				
						, SERVICE_START_DATE
						, SERVICE_END_DATE	
				FROM @TBL_DATES
			) T
			WHERE WO_No = @WO_No
 		
		SET @LOOPING = @LOOPING + 1
	END

	DELETE FROM @TBL_DATES WHERE WO_No = @WO_No
	SET @CT = (SELECT COUNT(WO_No) AS CT FROM @TBL_DATES)
END

 --SELECT * FROM @TBL_TESTS_DATES WHERE WO_No = @PARM_EVENTID

DECLARE @TBL_TESTS TABLE
(
	WO_No		VARCHAR(20)
	, BATCH_ID	VARCHAR(20)
	, TEST_DATE	DATETIME
)

INSERT INTO @TBL_TESTS
	SELECT	DISTINCT I.WorkOrder AS WO_No
			, H.BATCH_ID
			, H.TEST_DATE	
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.HEARING H ON H.BATCH_ID = I.BatchId
	WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

	UNION ALL
	SELECT	DISTINCT I.WorkOrder AS WO_No
			, R.BATCH_ID
			, R.START_DATE	
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.RESPFIT R ON R.BATCH_ID = I.BatchId
	WHERE R.START_DATE BETWEEN @PARM_START AND @PARM_STOP

	UNION ALL
	SELECT	DISTINCT I.WorkOrder AS WO_No
			, X.BATCH_ID
			, X.TEST_DATE	
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.XRAY X ON X.BATCH_ID = I.BatchId
	WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

	UNION ALL
	SELECT	DISTINCT I.WorkOrder AS WO_No
			, V.BATCH_ID
			, V.TEST_DATE	
	FROM dbo.EXM_FDI_Import I
		INNER JOIN dbo.VISION V ON V.BATCH_ID = I.BatchId
	WHERE V.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

--SELECT * FROM @TBL_TESTS WHERE WO_No = @PARM_EVENTID

DECLARE @TBL_RSE TABLE
(
	WO_No	VARCHAR(20)
	, DATE	DATETIME
)

INSERT INTO @TBL_RSE
	SELECT	DISTINCT WOH.No_
			, RSE.Date
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WOH.No_
	WHERE WOH.[Service Start Date] >= @PARM_START --AND WOH.[Service End Date] <= @PARM_STOP)
		AND RSE.TYPE = 1
		AND RSE.PURPOSE = 'SHIFT'
		AND RSE.No_ <> ''

--SELECT * FROM @TBL_RSE WHERE WO_No = @PARM_EVENTID

INSERT INTO @TBL_TEMP
	SELECT WOH.No_
			, WOH.[Account Administrator] AS AE
			, WOH.service_type
			, WOH.Status
			, WOH.[Service Start Date]
			, WOH.[Service End Date]
			, WOH.[Customer No_]
			, WOH.[Customer Name]
			, O.COMPANY
			, O.COMPANY_NAME
			, 'Not Sent' AS ImportStatus	
			, WOH.[Service Start Date] AS WO_TEST_DATE
			, 0 AS RF
	FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
		LEFT OUTER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE (WOH.[Service Start Date] BETWEEN '8/18/2013' AND DATEADD(d, -1, GETDATE())
			AND DATEADD(d, 1, WOH.[Service End Date]) < GETDATE()) --AND WOH.[Service End Date] <> ('1/1/1753')))
		AND B.WO_No IS NULL
		AND WOH.Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.Cancelled <> 1
		AND WOH.service_type IN ('AUDIO')

INSERT INTO @TBL_TEMP
	SELECT	DISTINCT T.WO_No				
			, WOH.[Account Administrator] AS AE
			, WOH.service_type AS SERVICE_TYPE
			, WOH.Status AS STATUS
			, WOH.[Service Start Date]
			, WOH.[Service End Date]
			, WOH.[Customer No_] AS ORG9_ID
			, WOH.[Customer Name] AS ORG9_NAME
			, O.COMPANY AS ORG2_ID
			, O.COMPANY_NAME AS ORG2_NAME
			, 'Not Sent' AS ImportStatus
			, T.WO_TEST_DATE
			, NULL AS RF
	FROM @TBL_TESTS_DATES T 
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
		INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = WOH.[Customer No_] COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE T.WO_TEST_DATE BETWEEN @PARM_START AND @PARM_STOP

--SELECT * FROM @TBL_TEMP WHERE WO_No = @PARM_EVENTID

INSERT INTO #TBL_FINAL
	SELECT	T.WO_No				
			, T.AE				
			, T.SERVICE_TYPE		
			, T.STATUS			
			, T.SERVICE_START_DATE
			, T.SERVICE_END_DATE	
			, T.ORG9_ID			
			, T.ORG9_NAME			
			, T.ORG2_ID			
			, T.ORG2_NAME			
			, T.ImportStatus		
			, T.WO_TEST_DATE		
			, T.RF				
			, RSE.WO_No AS RSE_WO_No			
			, RSE.DATE AS RSE_DATE			
			, H.WO_No AS H_WO_No			
			, H.BATCH_ID AS H_BATCH_ID		
			, H.TEST_DATE AS H_TEST_DATE		
FROM @TBL_TEMP T
	LEFT OUTER JOIN @TBL_RSE RSE ON RSE.WO_No = T.WO_No
							AND RSE.DATE = T.WO_TEST_DATE
	LEFT OUTER JOIN @TBL_TESTS H ON H.WO_No = T.WO_No
										AND H.TEST_DATE = T.WO_TEST_DATE

 --SELECT * FROM #TBL_FINAL WHERE WO_No = @PARM_EVENTID

UPDATE F
SET H_WO_No = R.WO_No
	, H_BATCH_ID = R.BATCH_ID
	, H_TEST_DATE = R.TEST_DATE
FROM #TBL_FINAL F
	INNER JOIN
		(
			SELECT	DISTINCT H.ORG2_ID
					, T.WO_No
					, H.BATCH_ID
					, H.TEST_DATE
			FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_FINAL T ON T.ORG2_ID = H.ORG2_ID
										AND T.WO_No = B.WO_No
										AND T.WO_TEST_DATE = H.TEST_DATE
		) R ON R.ORG2_ID = R.ORG2_ID
			AND R.WO_No = F.WO_No
			AND R.TEST_DATE = F.WO_TEST_DATE
			AND F.H_BATCH_ID IS NULL

SELECT * 
FROM #TBL_FINAL 
WHERE (RSE_DATE IS NOT NULL OR RF = 0)
	AND H_TEST_DATE IS NULL
--and WO_No = @PARM_EVENTID
--and ae = 'AHEADY'
ORDER BY AE, WO_No
*/
