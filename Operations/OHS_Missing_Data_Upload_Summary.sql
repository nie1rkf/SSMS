-----------------------------------------------------------------------
--  OHS_Missing_Data_Upload_Summary_Email Report to AE's
-----------------------------------------------------------------------
DECLARE @VAR_CurrentDate	DATETIME
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @PARM_START = DATEADD(MONTH, -12, @VAR_CurrentDate)
SET @PARM_STOP = DATEADD(DAY, -3, @VAR_CurrentDate)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	CSC_Name		VARCHAR(100)
	, OHS_NAME		VARCHAR(100)
	, WO_No			VARCHAR(20)
	, WO_ENDDATE	DATETIME
	, Service_Type	VARCHAR(20)
	, TEST_CATEGORY VARCHAR(20)
	, TEST_NAME		VARCHAR(20)
	, Lapse_Days	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP1'))
DROP TABLE #TBL_TEMP1;

CREATE TABLE #TBL_TEMP1
(
	CSC_Name		VARCHAR(100)
	, OHS_NAME		VARCHAR(100)
	, WO_No			VARCHAR(100)
	, WO_ENDDATE	DATETIME
	, Service_Type	VARCHAR(20)
	, TEST_NAME		VARCHAR(800)
	, Reason		VARCHAR(100)
	, Lapse_Days	INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	ROW_No			INT
	, CSC_Sort		INT
	, CSC_Name		VARCHAR(100)
	, OHS_NAME		VARCHAR(100)
	, WO_No			VARCHAR(20)
	, WO_ENDDATE	DATETIME
	, TEST_NAME		VARCHAR(800)
	, Lapse_Days	INT
	, Reason		VARCHAR(100)
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT T.CSC_Name
			, T.OHS_NAME
			, T.WO_No
			, T.WO_ENDDATE
			, T.Service_Type
			, T.TEST_CATEGORY
			, T.TEST_NAME
			, DATEDIFF(DAY, T.WO_ENDDATE, @VAR_CurrentDate) AS Lapse_Days
	FROM
	(
		SELECT	WOH.No_							AS WO_No
				, WOH.[Account Administrator]	AS CSC_Name
				, RSE.OHS_NAME					AS OHS_NAME
				, WOH.[Service End Date]		AS WO_ENDDATE
				, WOH.service_type				AS Service_Type
				, WOL.TEST_CATEGORY				AS TEST_CATEGORY
				, CASE	WOL.TEST_CATEGORY
						WHEN 'HEARING'		THEN 'Audio'
						WHEN 'RESPFIT'		THEN 'RespFit' 
						WHEN 'CVISIT'		THEN 'Vitals' 
						WHEN 'SPIROMETRY'	THEN 'PFT' 
						WHEN 'VISION'		THEN 'Vision' END AS TEST_NAME
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN
				(
					SELECT	DISTINCT WO_No
							, TEST_CATEGORY
					FROM
					(
						SELECT	W.[Work Order No_] AS WO_No
								, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
							INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
						WHERE W.[No_ Scheduled] > 0 
							AND W.[No_ Serviced] = 0 
							AND W.TYPE = 'PANEL'
							AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

						UNION ALL
						SELECT	W.[Work Order No_] AS WO_No
								, T.dp_table AS TEST_CATEGORY
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
							INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE W.[No_ Scheduled] > 0 
							AND W.[No_ Serviced] = 0
							AND W.TYPE = 'TEST'
							AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')
							AND T.test_no <> '2391'
					) A
				) WOL ON WOL.WO_No = WOH.No_
			INNER JOIN 
				(
					SELECT	DISTINCT No_		AS OHS_ID
							, Description		AS OHS_NAME
							, [Work Order No_]	AS WO_No
					FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R
					WHERE R.TYPE = 1
						AND R.No_ <> ''
						AND R.PURPOSE = 'SHIFT'
				) RSE ON RSE.WO_No = WOH.No_
		WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
			AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
			AND WOH.service_type IN ('AUDIO', 'AUDIO NT',  'SSO', 'MMP', 'XRAY')
			AND C.[Company No_] <>  '100010'
	) T

--SELECT * FROM #TBL_TEMP

INSERT INTO #TBL_TEMP1
		SELECT	DISTINCT T.CSC_Name	
				, T.OHS_NAME
				, T.WO_No
				, T.WO_ENDDATE
				, T.Service_Type
				, T.TEST_NAME
				, 'Upload' AS Reason
				, T.Lapse_Days
		FROM #TBL_TEMP T
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT 'HEARING' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.HEARING X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
				UNION ALL
 				SELECT	DISTINCT 'RESPFIT' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.RESPFIT X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)

 				UNION ALL
				SELECT	DISTINCT 'CVISIT' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.CVISIT X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)

 				UNION ALL
				SELECT	DISTINCT 'SPIROMETRY' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.SPIROMETRY X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)

  				UNION ALL
 				SELECT	DISTINCT 'VISION' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.VISION X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
			) X ON X.WO_No = T.WO_No
				AND X.TEST_CATEGORY = T.TEST_CATEGORY		WHERE X.WO_No IS NULL

UNION ALL
SELECT	DISTINCT T.CSC_Name	
		, T.OHS_NAME
		, T.WO_No
		, T.WO_ENDDATE
		, T.Service_Type
		, T.TEST_NAME
		, 'DataPack' AS Reason
		, T.Lapse_Days
FROM #TBL_TEMP T
	LEFT OUTER JOIN dbo.BATCH B ON B.WO_No = T.WO_No
	INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
								AND E.Table_Ref = T.TEST_CATEGORY
WHERE DATEADD(DAY, 10, T.WO_ENDDATE) <= @VAR_CurrentDate
	AND T.Service_Type NOT IN ('MMP', 'XRAY')
	AND T.TEST_CATEGORY <> 'HEARING'
	AND B.Date_Received_DCP IS NULL

--SELECT * FROM #TBL_TEMP1

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT DENSE_RANK() OVER (ORDER BY R.CSC_Name, R.OHS_NAME) AS ROW_No
			, 0 AS CSC_Sort
			, R.CSC_Name	
			, R.OHS_NAME
			, R.WO_No
			, R.WO_ENDDATE
			, STUFF((	SELECT DISTINCT ';' + TEST_NAME
						FROM #TBL_TEMP1
						WHERE CSC_Name = R.CSC_Name
							AND OHS_NAME = R.OHS_NAME
							AND WO_No = R.WO_No
						FOR XML PATH('')),1,1,''
						) AS TEST_NAME
			, R.Lapse_Days
			, STUFF((	SELECT DISTINCT ';' + Reason
						FROM #TBL_TEMP1
						WHERE CSC_Name = R.CSC_Name
							AND OHS_NAME = R.OHS_NAME
							AND WO_No = R.WO_No
						FOR XML PATH('')),1,1,''
						) AS Reason
	FROM #TBL_TEMP1 R

DECLARE @MAX_CT	INT
SET @MAX_CT = (SELECT COUNT(DISTINCT CSC_Name + '|' + OHS_NAME) FROM #TBL_FINAL)

UPDATE T
SET T.CSC_Sort = C.CSC_Sort
FROM #TBL_FINAL T
	INNER JOIN
		(
			SELECT	CSC_Name
					, ROW_No
					, CASE WHEN ROW_No <= ROUND((@MAX_CT / 2) + 0.5, 0) THEN 1 ELSE 2 END AS CSC_Sort
			FROM #TBL_FINAL
		) C ON C.CSC_Name = T.CSC_Name
			AND C.ROW_No = T.ROW_No

SELECT * FROM #TBL_FINAL