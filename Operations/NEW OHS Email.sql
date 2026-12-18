--	select * from exm_navision.dbo.examinetics$resource where name like '%gilley%'
/*
DECLARE @PARM_OHS_ID	VARCHAR(25)
SET @PARM_OHS_ID = '102386'
SET @PARM_OHS_ID = '100848'

-----------------------------------------------------------------------
--  OHS_Missing_Data_Upload_Email
-----------------------------------------------------------------------
DECLARE @VAR_CurrentDate	DATETIME
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @PARM_START = DATEADD(MONTH, -6, @VAR_CurrentDate)
SET @PARM_STOP = DATEADD(DAY, -1, @VAR_CurrentDate)

--select @PARM_START, @PARM_STOP

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WOs'))
DROP TABLE #TBL_WOs;

CREATE TABLE #TBL_WOs
(
	WO_No					VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME				VARCHAR(50)
	, Service_Type			VARCHAR(30)
	, CSC_Name				VARCHAR(65)
	, OHS_ID				VARCHAR(25)
	, OHS_NAME				VARCHAR(30)
	, OHS_FIRST_NAME		VARCHAR(30)
	, TEST_CATEGORY			VARCHAR(40)
	, TEST_NAME				VARCHAR(40)
	, Lapse_Days			INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_UploadsDataPack'))
DROP TABLE #TBL_UploadsDataPack;

CREATE TABLE #TBL_UploadsDataPack
(
	WO_No			VARCHAR(20)
	, TEST_CATEGORY	VARCHAR(20)
	, Reason		VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	WO_No					VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME				VARCHAR(50)
	, Service_Type			VARCHAR(30)
	, CSC_Name				VARCHAR(65)
	, OHS_ID				VARCHAR(25)
	, OHS_NAME				VARCHAR(30)
	, OHS_FIRST_NAME		VARCHAR(30)
	, TEST_CATEGORY			VARCHAR(40)
	, TEST_NAME				VARCHAR(40)
	, Lapse_Days			INT
)

-----------------------------------------------------------------------
--  Insert ALL WO's within Date Range
-----------------------------------------------------------------------
INSERT INTO #TBL_WOs
	SELECT	WOH.No_							AS WO_No
			, S.Service_Start_Date			AS Service_Start_Date
			, S.Service_End_Date			AS Service_End_Date
			, C.[Company No_]				AS ORG2_ID
			, C.[Company Name]				AS ORG2_NAME
			, WOH.[Customer No_]			AS ORG9_ID
			, WOH.[Customer Name]			AS ORG9_NAME
			, WOH.service_type				AS Service_Type
			, WOH.[Account Administrator]	AS CSC_Name
			, RSE.OHS_ID					AS OHS_ID
			, RSE.OHS_NAME					AS OHS_NAME
			, RSE.OHS_FIRST_NAME			AS OHS_FIRST_NAME
			, WOL.TEST_CATEGORY				AS TEST_CATEGORY
			, CASE	WOL.TEST_CATEGORY
					WHEN 'HEARING'		THEN 'Audio'
					WHEN 'RESPFIT'		THEN 'RespFit' 
					WHEN 'CVISIT'		THEN 'Vitals' 
					WHEN 'ILOX'			THEN 'ILOX' 
					WHEN 'SPIROMETRY'	THEN 'PFT' 
					WHEN 'BLOODRESULT'	THEN 'Blood' 
					WHEN 'URINERESULT'	THEN 'Urine' 
					WHEN 'VISION'		THEN 'Vision' END AS TEST_NAME
			, DATEDIFF(DAY, S.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AS Lapse_Days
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
							AND T.dp_table IN ('HEARING', 'CVISIT', 'ILOX', 'SPIROMETRY', 'VISION', 'RESPFIT', 'BLOODRESULT', 'URINERESULT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE W.[No_ Scheduled] > 0 
							AND W.[No_ Serviced] = 0 
							AND W.TYPE = 'TEST'
							AND T.dp_table IN ('HEARING', 'CVISIT', 'ILOX', 'SPIROMETRY', 'VISION', 'RESPFIT', 'BLOODRESULT', 'URINERESULT')
							AND T.test_no <> '2391'
				) A
			) WOL ON WOL.WO_No = WOH.No_
		INNER JOIN
			(
				SELECT	DISTINCT R.No_	AS OHS_ID
						, R.Description	AS OHS_NAME
						, COALESCE(NULLIF(LTRIM(RTRIM(E.[First Name])), ''), R.Description)	AS OHS_FIRST_NAME
						, R.[Work Order No_]	AS WO_No
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R
					LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.no_ = R.No_
				WHERE R.TYPE = 1
					AND R.No_ <> ''
					AND R.PURPOSE = 'SHIFT'
			) RSE ON RSE.WO_No = WOH.No_
	WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		--AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY')
		AND RSE.OHS_ID = @PARM_OHS_ID

	--SELECT * FROM #TBL_WOs

-----------------------------------------------------------------------
--  Display all WO's not Imported or residing in the Hearing table
-----------------------------------------------------------------------
INSERT INTO #TBL_UploadsDataPack
	SELECT	T.WO_No
			, T.TEST_CATEGORY
			, 'Upload' AS Reason
	FROM #TBL_WOs T
		LEFT OUTER JOIN
			(
  				SELECT	DISTINCT 'BLOODSAMPLE' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.BLOODSAMPLE X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
				UNION ALL
				SELECT	DISTINCT 'HEARING' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.HEARING X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
				UNION ALL
 				SELECT	DISTINCT 'RESPFIT' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.RESPFIT X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)

 				UNION ALL
				SELECT	DISTINCT 'CVISIT' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.CVISIT X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)

   				UNION ALL
				SELECT	DISTINCT 'ILOX' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.ILOX X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)

 				UNION ALL
				SELECT	DISTINCT 'SPIROMETRY' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.SPIROMETRY X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)

  				UNION ALL
 				SELECT	DISTINCT 'URINESAMPLE' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.URINESAMPLE X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)

  				UNION ALL
 				SELECT	DISTINCT 'VISION' AS TEST_CATEGORY
						, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
				FROM dbo.VISION X
					INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
										AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
			) X ON X.WO_No = T.WO_No
				AND X.TEST_CATEGORY = T.TEST_CATEGORY
		WHERE X.WO_No IS NULL


UNION ALL
SELECT T.WO_No
		, T.TEST_CATEGORY
		, 'DataPack' AS Reason
FROM #TBL_WOs T
	LEFT OUTER JOIN dbo.BATCH B ON B.WO_No = T.WO_No
WHERE DATEADD(DAY, 7, T.Service_End_Date) <= @VAR_CurrentDate
	AND T.TEST_CATEGORY <> 'HEARING'
	AND B.Date_Received_DCP IS NULL

--SELECT * FROM #TBL_UploadsDataPack

SELECT DISTINCT T.*
		, STUFF((SELECT DISTINCT '|' + Reason
				FROM #TBL_UploadsDataPack 
				WHERE WO_No = T.WO_No
					AND TEST_CATEGORY = T.TEST_CATEGORY
				FOR XML PATH('')),1,1,'') AS Reason
		, (SELECT MAX(Lapse_Days) FROM #TBL_WOs) AS MAX_Lapse_Days
FROM #TBL_WOs T
	INNER JOIN #TBL_UploadsDataPack DP ON DP.WO_No = T.WO_No


*/

/*
DECLARE @VAR_CurrentDate	DATETIME
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @VAR_CurrentDate = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @PARM_START = DATEADD(MONTH, -6, @VAR_CurrentDate)
SET @PARM_STOP = DATEADD(DAY, -1, @VAR_CurrentDate)

DECLARE @PARM_OPS_EMAIL	VARCHAR(80)
DECLARE @PARM_ROM_EMAIL	VARCHAR(800)
SET	@PARM_OPS_EMAIL	= 'Merle.Gardner@examinetics.com;ryan.pattelli@examinetics.com;kyle.zimmerman@examinetics.com;brenda.dasilva@examinetics.com'
SET @PARM_ROM_EMAIL = 'Merle.Gardner@examinetics.com;ryan.pattelli@examinetics.com;kyle.zimmerman@examinetics.com;vince.vella@examinetics.com;brenda.dasilva@examinetics.com'


IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_WOs'))
DROP TABLE #TBL_WOs;

CREATE TABLE #TBL_WOs
(
	WO_No			VARCHAR(20)
	, TEST_CATEGORY	VARCHAR(40)
	, OHS_ID		VARCHAR(25)
	, OHS_NAME		VARCHAR(30)
	, CSC_EMail		VARCHAR(800)
	, EMail			VARCHAR(256)
)

INSERT INTO #TBL_WOs
	SELECT	WOH.No_			AS WO_No
			, WOL.TEST_CATEGORY
			, RSE.OHS_ID	AS OHS_ID
			, RSE.OHS_NAME	AS OHS_NAME
			, COALESCE(NULLIF(CSC.CSC_EMail, ''), @PARM_OPS_EMAIL) AS CSC_EMail
			, COALESCE(NULLIF(RSE.OHS_EMail, ''), @PARM_OPS_EMAIL) AS EMail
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
							AND T.dp_table IN ('HEARING', 'CVISIT', 'ILOX', 'SPIROMETRY', 'VISION', 'RESPFIT', 'BLOODRESULT', 'URINERESULT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
						WHERE W.[No_ Scheduled] > 0 
							AND W.[No_ Serviced] = 0 
							AND W.TYPE = 'TEST'
							AND T.dp_table IN ('HEARING', 'CVISIT', 'ILOX', 'SPIROMETRY', 'VISION', 'RESPFIT', 'BLOODRESULT', 'URINERESULT')
							AND T.test_no <> '2391'
				) A
			) WOL ON WOL.WO_No = WOH.No_

		INNER JOIN 
			(
				SELECT	DISTINCT R.[Work Order No_]	AS WO_No
						, R.No_						AS OHS_ID
						, E.[First Name] + ' ' + E.[Last Name]	AS OHS_NAME
						, E.[Company E-Mail]			AS OHS_EMail						
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R
					LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.no_ = R.No_
				WHERE R.TYPE = 1
					AND R.No_ <> ''
					AND R.PURPOSE = 'SHIFT'
			) RSE ON RSE.WO_No = WOH.No_

		LEFT OUTER JOIN
			(
				SELECT	U.[User ID] AS CSC_ID
						, COALESCE(E.[Company E-Mail], 'Randi.Shaw@examinetics.com')	AS CSC_EMail
						, E.[First Name] + ' ' + E.[Last Name] AS CSC_Name
				FROM EXM_NAVISION.[dbo].[Examinetics$User Setup] U
					LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.No_ = U.employee_no
				where u.role_primary = 'ACCT_ADMIN'
			) CSC ON CSC.CSC_ID = WOH.[Account Administrator]
	WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT',  'SSO', 'MMP', 'XRAY')

SELECT	DISTINCT T.OHS_ID
		, T.OHS_NAME
		, T.OHS_NAME + ' - Missing Data Upload As Of ' + CONVERT(VARCHAR(10), GETDATE(), 101) AS EMail_Subject
		, T.CSC_EMail + ';' + @PARM_ROM_EMAIL AS CSC_EMail
		, T.EMail
FROM #TBL_WOs T
	LEFT OUTER JOIN
		(
  			SELECT	DISTINCT 'BLOODSAMPLE' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.BLOODSAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
			UNION ALL
			SELECT	DISTINCT 'HEARING' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.HEARING X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
			UNION ALL
 			SELECT	DISTINCT 'RESPFIT' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.RESPFIT X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
 			UNION ALL
			SELECT	DISTINCT 'CVISIT' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.CVISIT X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
   			UNION ALL
			SELECT	DISTINCT 'ILOX' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.ILOX X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
 			UNION ALL
			SELECT	DISTINCT 'SPIROMETRY' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.SPIROMETRY X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
  			UNION ALL
 			SELECT	DISTINCT 'URINESAMPLE' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.URINESAMPLE X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
  			UNION ALL
 			SELECT	DISTINCT 'VISION' AS TEST_CATEGORY
					, COALESCE(B.WO_No, 'B' + X.BATCH_ID)	AS WO_No
			FROM dbo.VISION X
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_WOs)
		) X ON X.WO_No = T.WO_No
			AND X.TEST_CATEGORY = T.TEST_CATEGORY
	WHERE X.WO_No IS NULL
ORDER BY T.OHS_NAME
*/