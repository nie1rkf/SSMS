
SELECT	WOH.No_							AS WO_No
		, WOH.[Account Administrator]	AS AE
		, C.[Company No_]				AS Company_No
		, C.[Company Name]				AS Company_Name
		, WOH.[Customer No_]			AS Customer_No
		, WOH.[Customer Name]			AS Customer_Name
		, S.Service_Start_Date			AS Service_Start_Date
		, S.Service_End_Date			AS Service_End_Date
		, S.WO_Status					AS WO_Status
		, WOL.Type						AS WOL_Type
		, WOL.No_						AS WOL_Panel
		, WOL.Description				AS WOL_Description
		, WOL.[No_ Scheduled]			AS WOL_Scheduled
		, RSE.OHS_ID					AS OHS_ID
		, RSE.OHS_NAME					AS OHS_NAME
		, RSE.RSE_Date					AS RSE_Date
		, RSE.RSE_Start_Time			AS RSE_Start_Time
		, RSE.RSE_Stop_Time				AS RSE_Stop_Time
		, RSE.RSE_Duration				AS RSE_Duration
		, RSE.RSE_OverNight				AS RSE_OverNight
		, DP.TEST_CATEGORY				AS TEST_CATEGORY
FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
	INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
															AND WOL.Type IN ('PANEL', 'TEST')
	LEFT OUTER JOIN
		(
			SELECT	[Work Order No_]	AS WO_No
					, No_				AS OHS_ID
					, Description		AS OHS_NAME
					, Date				AS RSE_Date
					, [Start Time]		AS RSE_Start_Time
					, [Stop Time]		AS RSE_Stop_Time
					, Duration			AS RSE_Duration
					, CASE WHEN [Stop Time] < [Start Time] THEN 1 ELSE 0 END AS RSE_OverNight
			FROM EXAM_PROD.dbo.[Examinetics$Resource Schedule Entry]
			WHERE Type = 1
				AND Purpose = 'SHIFT'
		) RSE ON RSE.WO_No = WOH.No_
	LEFT OUTER JOIN
		(
			SELECT	P.panel_no
					, T.dp_table AS TEST_CATEGORY
			FROM EXAM_PROD.dbo.Examinetics$panel P
				INNER JOIN EXAM_PROD.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
				INNER JOIN EXAM_PROD.dbo.Examinetics$test T ON T.test_no = PL.test_no
			WHERE T.dp_table <> '' 
		) DP ON DP.panel_no = WOL.No_
WHERE C.[Company No_] = '111225'
	AND S.Service_Start_Date > '1/1/2015' --BETWEEN '4/1/2015' AND GETDATE()
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
	AND WOH.No_ = '358347' and DP.TEST_CATEGORY = 'RESPFIT'
--) T
--PIVOT
--(
--	COUNT(TEST_CATEGORY) FOR TEST_CATEGORY IN ([BLOODRESULT], [CVISIT], [ECG], [EXM_Clearance], [HEARING], [ILOX], [RESPFIT], [SPIROMETRY], [URINERESULT], [VISION], [XRAY])
--) P
ORDER BY S.Service_Start_Date

--SELECT distinct dp_table
--FROM EXAM_PROD.dbo.Examinetics$test
--WHERE Type = 1
--	AND Purpose = 'SHIFT'
--	AND Purpose = 'SHIFT'
--	AND WO_no = '358347'



DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START = (SELECT CASE WHEN DATEPART(DW, GETDATE()) = 2 
								THEN DATEADD(d, -4, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))) 
								ELSE DATEADD(d, -2, CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101))) END)
SET @PARM_STOP = CONVERT(DATETIME, CONVERT(VARCHAR(10), GETDATE(), 101)) + '04:45'

	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, CASE WHEN I.ImportType = 'SprintWare' THEN 'Audio' ELSE I.ImportType END AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, 'There are ' + CONVERT(VARCHAR(10), EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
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
	WHERE I.ORG2_ID = '111225'

	-- ImportStatus = 'Load Failed'
	UNION ALL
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
			, I.Exception
	FROM dbo.EXM_FDI_Import I
		LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
	WHERE I.OriginalImportDate > '1/1/2015' -->= @PARM_START AND I.LastImportDate <= @PARM_STOP
		AND I.ImportStatus NOT IN ('Processed', 'Loaded', 'Processing', 'Archived Failure', 'Staged', 'Staging')
		AND I.ImportType = 'SprintWare'
		AND I.ORG2_ID = '111225'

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
			, Exception
	FROM
	(
		SELECT	I.LastImportDate
				, I.TestingDate AS TEST_DATE
				, CASE WHEN I.ImportType = 'SprintWare' THEN 'Audio' ELSE I.ImportType END AS ImportType
				, I.ImportStatus
				, I.WorkOrder
				, I.BatchId
				, I.ORG2_ID
				, O2.ORG_NAME
				, O2.SET_CODE
				, COALESCE(B.MMP_Total_Participants, Hearing_Total_Participants, 0) AS Total_Participants
				, COALESCE(Hearing_Tests_Imported, 0) AS Total_Tests
				, NULL AS Exception
		FROM dbo.EXM_FDI_Import I
			LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
		WHERE I.ImportStatus IN ('Processed')
			AND I.LastImportDate > '1/1/2015' --BETWEEN  @PARM_START AND @PARM_STOP
			AND I.ImportType = 'SprintWare'
			AND I.ORG2_ID = '111225'
	) T
	WHERE Total_Tests > 0

	-- ImportStatus = 'Exception'
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, I.ImportType AS ImportType
			, 'Exception' AS ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, 'There are ' + CONVERT(VARCHAR(10), EXCEPTION_CT) + ' Test Records That Have Exceptions' AS Exception
	FROM dbo.EXM_FDI_Import I
		LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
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
	WHERE I.ORG2_ID = '111225'
	
	-- ImportStatus = 'Load Failed'
	UNION ALL
	SELECT	I.LastImportDate
			, I.TestingDate AS TEST_DATE
			, I.ImportType AS ImportType
			, I.ImportStatus
			, I.WorkOrder
			, I.BatchId
			, I.ORG2_ID
			, O2.ORG_NAME
			, O2.SET_CODE
			, NULL AS Total_Participants
			, NULL AS Total_Tests
			, I.Exception
	FROM dbo.EXM_FDI_Import I
		LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
	WHERE I.OriginalImportDate > '1/1/2015' -->= @PARM_START AND I.LastImportDate <= @PARM_STOP
		AND I.ImportStatus NOT IN ('Processed', 'Loaded', 'Processing', 'Archived Failure', 'Staged', 'Staging')
		AND I.ImportType = 'RespFit'
		AND I.ORG2_ID = '111225'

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
			, Exception
	FROM
	(
		SELECT	I.LastImportDate
				, I.TestingDate AS TEST_DATE
				, I.ImportType AS ImportType
				, I.ImportStatus
				, I.WorkOrder
				, I.BatchId
				, I.ORG2_ID
				, O2.ORG_NAME
				, O2.SET_CODE
				, COALESCE(B.MMP_Total_Participants, Hearing_Total_Participants, 0) AS Total_Participants
				, COALESCE(RespFit_Tests_Imported, 0) AS Total_Tests
				, NULL AS Exception
		FROM dbo.EXM_FDI_Import I
			LEFT OUTER JOIN dbo.BATCH B ON B.BATCH_ID = I.BatchId
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = I.ORG2_ID
		WHERE I.ImportStatus IN ('Processed')
			AND I.LastImportDate > '1/1/2015' --BETWEEN  @PARM_START AND @PARM_STOP
			AND I.ImportType = 'RespFit'
			AND I.ORG2_ID = '111225'
	) T

	SELECT B.Date_Received_DCP
			, R.*
	FROM dbo.RESPFIT R
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
	WHERE R.ORG2_ID = '111225'
		AND R.START_DATE > '1/1/2015'

	SELECT * FROM dbo.EXM_FDI_Import I WHERE I.Org2_ID = '111225' AND I.OriginalImportDate > '1/1/2015'


