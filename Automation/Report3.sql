DECLARE @PARM_START	DATETIME
DECLARE @PARM_STOP	DATETIME

SET @PARM_START	= '12/1/2023'
SET @PARM_STOP	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	ORG2_ID					VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME				VARCHAR(50)
	, WO_Status				VARCHAR(20)
	, Service_Type			VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Service_Days			INT
	--, Tech_CT				INT
	, WO_No					VARCHAR(20)
	, WO_Test_Category		VARCHAR(25)
	, Table_Ref				VARCHAR(128)
	, CurrentBaseStateID	INT
	, CurrentOwnerID		INT
	, DisplayName			VARCHAR(250)
	, BaseStateName			VARCHAR(100)
	, State_Comparison_Weight INT
	, Aging					INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TESTS'))
DROP TABLE #TBL_TESTS;

CREATE TABLE #TBL_TESTS
(
	WO_No					VARCHAR(20)
	, HYDRA_Test_Category	VARCHAR(20)
	--, MIN_TEST_DATE			DATETIME
	--, MAX_TEST_DATE			DATETIME
	--, TEST_DAYS				INT
	, TEST_DATE				DATETIME
	, Date_Received_DCP		DATETIME
	, TEST_CT				INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ServiceDays'))
DROP TABLE #TBL_ServiceDays;

CREATE TABLE #TBL_ServiceDays
(
	WO_No				VARCHAR(20)
	, WO_Test_Category	VARCHAR(20)
	, Service_Date		DATETIME

)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_MissingTestDates'))
DROP TABLE #TBL_MissingTestDates;

CREATE TABLE #TBL_MissingTestDates
(
	WO_No			VARCHAR(20)
	, Test_Category	VARCHAR(20)
	, Service_Date	DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_RSE'))
DROP TABLE #TBL_RSE;

CREATE TABLE #TBL_RSE
(
	WO_No		VARCHAR(20)
	, ROM		VARCHAR(200)
	, Tech_Name	VARCHAR(200)
)


IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	ORG2_ID					VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME				VARCHAR(50)
	, WO_Status				VARCHAR(20)
	, Service_Type			VARCHAR(20)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	--, Service_Days			INT
	, ROM					VARCHAR(256)
	, Tech_Name				VARCHAR(256)
	, WO_No					VARCHAR(20)
	, WO_Test_Category		VARCHAR(256)
	, WO_Comments			VARCHAR(8000)
	, BaseStateName			VARCHAR(256)
	, State_Comparison_Weight	INT
	, ROW_No				INT
	, MissingTestDates		VARCHAR(256)
	, HYDRA_Test_Category	VARCHAR(256)
	--, HYDRA_Test_Days		INT
	--, HYDRA_MIN_Test_Date	DATETIME
	--, HYDRA_MAX_Test_Date	DATETIME
	, Date_Received_DCP		DATETIME
	, HYDRA_Tests			INT
	, HYDRA_Comments		VARCHAR(8000)
	, Aging					INT
)


INSERT INTO #TBL_TEMP
	SELECT	C.[Company No_]				AS ORG2_ID
			, C.[Company Name]			AS ORG2_NAME
			, WOH.[Customer No_]		AS ORG9_ID
			, WOH.[Customer Name]		AS ORG9_NAME
			, S.WO_Status				AS WO_Status
			, WOH.service_type			AS Service_Type
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Service_Days
			, WOH.No_					AS WO_No
			, WOL.TEST_CATEGORY			AS WO_Test_Category
			, HY.Table_Ref
			, HY.CurrentBaseStateID
			, HY.CurrentOwnerID
			, HY.DisplayName
			, HY.BaseStateName
			, HY.State_Comparison_Weight
			, DATEDIFF(DAY, S.Service_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1 AS Aging
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = WOH.[Customer No_]
													AND CUS.[Credit Limit (LCY)] = 0
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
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
						AND W.TYPE = 'PANEL'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT', 'VISION')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'TEST'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT', 'VISION')
				) A
			) WOL ON WOL.WO_No = WOH.No_
		LEFT OUTER JOIN
			(
				SELECT B.WO_No
						, E.Table_Ref
						, E.CurrentBaseStateID
						, E.CurrentOwnerID
						, U.DisplayName
						, BS.Name AS BaseStateName
						, BS.State_Comparison_Weight
				FROM DataPipe_PROD.dbo.BATCH B 
					INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E 
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts U ON U.ID = E.CurrentOwnerID
						ON E.Batch_ID = B.BATCH_ID
				WHERE E.Table_Ref NOT IN ('BATCH', 'QUESTIONNAIRE')
				GROUP BY B.WO_No
						, E.Table_Ref
						, E.CurrentBaseStateID
						, E.CurrentOwnerID
						, U.DisplayName
						, BS.Name
						, BS.State_Comparison_Weight
			) HY ON HY.WO_No = WOL.WO_No COLLATE Latin1_General_100_CI_AS
				AND HY.Table_Ref = WOL.TEST_CATEGORY COLLATE Latin1_General_100_CI_AS
	WHERE DATEADD(DAY, 2, WOH.[Service End Date]) BETWEEN @PARM_START AND  @PARM_STOP
	--WHERE DATEADD(DAY, 7, WOH.[Service End Date]) BETWEEN @PARM_START AND  @PARM_STOP
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED', 'CLOSED')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
		AND (HY.CurrentBaseStateID = 2 OR HY.CurrentOwnerID IN (18, 279) OR HY.WO_No IS NULL) -- Pending Initial Assignment (DCP) or DCPMgmtTeam or Post-Upload Issues or Missing Upload
		--and WOH.No_ = '658319'

	--SELECT * FROM #TBL_TEMP
--=====================================================================
-- Create a temp table listing all the service days from the WO
--=====================================================================

;WITH CTE
AS
(
	SELECT	DISTINCT WO_No
			, WO_Test_Category
			, Service_Start_Date AS Service_Date
	FROM #TBL_TEMP

	UNION ALL
	SELECT	CTE.WO_No
			, CTE.WO_Test_Category
			, DATEADD(DAY, 1, CTE.Service_Date) AS Service_Date
	FROM CTE 
		INNER JOIN 
			(
				SELECT	WO_No
						, WO_Test_Category
						, Service_End_Date
				FROM #TBL_TEMP 
		) F ON F.WO_No = CTE.WO_No
			AND F.WO_Test_Category = CTE.WO_Test_Category
	WHERE DATEADD(DAY, 1, CTE.Service_Date) <= F.Service_End_Date
) 

INSERT INTO #TBL_ServiceDays
	SELECT DISTINCT WO_No
			, WO_Test_Category
			, Service_Date
	FROM CTE

	--SELECT * FROM #TBL_ServiceDays

--=====================================================================
-- See if tests are in DataPipe
--=====================================================================
INSERT INTO #TBL_TESTS
 	SELECT	B.WO_No			AS WO_No
			, 'CVISIT'		AS HYDRA_Test_Category
			, X.VISIT_DATE	AS TEST_DATE
			, B.Date_Received_DCP AS Date_Received_DCP
			, COUNT(X.EMPLOYEE_ID) AS TEST_CT
	FROM DataPipe_PROD.dbo.CVISIT X
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
	GROUP BY B.WO_No
			, X.VISIT_DATE
			, B.Date_Received_DCP

	UNION ALL
 	SELECT	B.WO_No			AS WO_No
			, 'HEARING'		AS HYDRA_Test_Category
			, X.TEST_DATE	AS TEST_DATE
			, B.Date_Received_DCP AS Date_Received_DCP
			, COUNT(X.EMPLOYEE_ID) AS TEST_CT
	FROM DataPipe_PROD.dbo.HEARING X
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
	GROUP BY B.WO_No
			, X.TEST_DATE
			, B.Date_Received_DCP

	UNION ALL
 	SELECT	B.WO_No			AS WO_No
			, 'RESPFIT'		AS HYDRA_Test_Category
			, X.START_DATE	AS TEST_DATE
			, B.Date_Received_DCP AS Date_Received_DCP
			, COUNT(X.EMPLOYEE_ID) AS TEST_CT
	FROM DataPipe_PROD.dbo.RESPFIT X
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
	GROUP BY B.WO_No
			, X.START_DATE
			, B.Date_Received_DCP

	UNION ALL
 	SELECT	B.WO_No			AS WO_No
			, 'SPIROMETRY'	AS HYDRA_Test_Category
			, X.TEST_DATE	AS TEST_DATE
			, B.Date_Received_DCP AS Date_Received_DCP
			, COUNT(X.EMPLOYEE_ID) AS TEST_CT
	FROM DataPipe_PROD.dbo.SPIROMETRY X
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
	GROUP BY B.WO_No
			, X.TEST_DATE
			, B.Date_Received_DCP
				
	UNION ALL
 	SELECT	B.WO_No			AS WO_No
			, 'VISION'	AS HYDRA_Test_Category
			, X.TEST_DATE	AS TEST_DATE
			, B.Date_Received_DCP AS Date_Received_DCP
			, COUNT(X.EMPLOYEE_ID) AS TEST_CT
	FROM DataPipe_PROD.dbo.VISION X
		INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
									AND B.WO_No IN (SELECT DISTINCT WO_No FROM #TBL_TEMP)
	GROUP BY B.WO_No
			, X.TEST_DATE
			, B.Date_Received_DCP

INSERT INTO #TBL_MissingTestDates
	SELECT	S.WO_No
			, S.WO_Test_Category AS Test_Category
			, S.Service_Date
	FROM #TBL_ServiceDays S
		LEFT OUTER JOIN #TBL_TESTS T ON T.WO_No = S.WO_No
							AND T.HYDRA_Test_Category = S.WO_Test_Category
							AND T.TEST_DATE = S.Service_Date
	WHERE T.WO_No IS NULL

--SELECT * FROM #TBL_ServiceDays
--SELECT * FROM #TBL_TESTS

--SELECT * FROM #TBL_MissingTestDates 

INSERT INTO #TBL_RSE			
	SELECT DISTINCT WO_No
			, STUFF((	SELECT	DISTINCT '|' + S.[First Name] + ' ' + S.[Last Name]
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Employee] E ON E.No_ = RSE.No_
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Employee] S ON S.No_ = E.[Supervisor ID]
						WHERE RSE.[Work Order No_] = T.WO_No COLLATE Latin1_General_100_CI_AS
							AND RSE.Type = 1
							AND RSE.Purpose = 'SHIFT'
							AND RSE.No_ <> ''
						FOR XML PATH('')),1,1,'') AS ROM
			, STUFF((	SELECT	DISTINCT '|' + Description
						FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] 
						WHERE [Work Order No_] = T.WO_No COLLATE Latin1_General_100_CI_AS
							AND Type = 1
							AND Purpose = 'SHIFT'
							AND No_ <> ''
						FOR XML PATH('')),1,1,'') AS Tech_Name
		FROM #TBL_TEMP T

INSERT INTO #TBL_FINAL
	SELECT	DISTINCT T.ORG2_ID
			, T.ORG2_NAME
			, T.ORG9_ID
			, T.ORG9_NAME
			, T.WO_Status
			, T.Service_Type
			, T.Service_Start_Date
			, T.Service_End_Date
			--, T.Service_Days
			, RSE.ROM		
			, RSE.Tech_Name
			, T.WO_No
			, T.WO_Test_Category
			, STUFF((	SELECT	DISTINCT '|' + Comment
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
						WHERE [Document No_] = T.WO_No COLLATE Latin1_General_100_CI_AS
							AND Code = 'DATA_PROCESSING'
						FOR XML PATH('')),1,1,'') AS WO_Comments

			, CASE	WHEN B.HYDRA_Test_Category IS NULL THEN 'Missing Upload'
					WHEN T.CurrentOwnerID = 279 THEN T.DisplayName ELSE T.BaseStateName END AS BaseStateName
			, CASE	WHEN B.HYDRA_Test_Category IS NULL THEN 10
					WHEN T.CurrentOwnerID = 279 THEN 20 ELSE T.State_Comparison_Weight END AS State_Comparison_Weight
			, ROW_NUMBER() OVER (PARTITION BY T.WO_No ORDER BY CASE	WHEN B.HYDRA_Test_Category IS NULL THEN 10
					WHEN T.CurrentOwnerID = 279 THEN 20 ELSE T.State_Comparison_Weight END, COALESCE(B.Date_Received_DCP, '19000101')) AS ROW_No
			, STUFF((	SELECT	DISTINCT ';' + CONVERT(VARCHAR(5), Service_Date, 101)
				FROM #TBL_MissingTestDates 
				WHERE WO_No = T.WO_No
					AND Test_Category = T.WO_Test_Category
				FOR XML PATH('')),1,1,'' ) AS MissingTestDates 

			, B.HYDRA_Test_Category				AS HYDRA_Test_Category
			--, B.TEST_DAYS						AS HYDRA_Test_Days
			--, B.MIN_TEST_DATE					AS HYDRA_MIN_Test_Date
			--, B.MAX_TEST_DATE					AS HYDRA_MAX_Test_Date
			, B.Date_Received_DCP				AS Date_Received_DCP
			, COALESCE(B.TEST_CT, 0)			AS HYDRA_Tests
			, STUFF((	SELECT	DISTINCT '|' + Hearing_Comments
						FROM BATCH 
						WHERE WO_No = T.WO_No
							AND Hearing_Comments IS NOT NULL
						FOR XML PATH('')),1,1,'') AS HYDRA_Comments
			, Aging
		FROM #TBL_TEMP T
			INNER JOIN #TBL_RSE RSE ON RSE.WO_No = T.WO_No
			LEFT OUTER JOIN
				(
					SELECT	WO_No
							, HYDRA_Test_Category
							, MIN(TEST_DATE) AS MIN_TEST_DATE
							, MAX(TEST_DATE) AS MAX_TEST_DATE
							, COUNT(DISTINCT TEST_DATE) AS TEST_DAYS
							, MAX(Date_Received_DCP) AS Date_Received_DCP
							, SUM(TEST_CT) AS TEST_CT
					FROM #TBL_TESTS
					GROUP BY WO_No
							, HYDRA_Test_Category
				) B ON B.WO_No = T.WO_No
					AND B.HYDRA_Test_Category = T.WO_Test_Category

	--SELECT * FROM #TBL_FINAL
	
SELECT ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, WO_Status
		, Service_Start_Date
		, Service_End_Date
		, ROM
		, Tech_Name
		, WO_No
		, WO_Test_Category
		, BaseStateName
		, MissingTestDates
		, HYDRA_Test_Category
		, Date_Received_DCP	
		, HYDRA_Comments
		, WO_Comments
		, Aging
		, Service_Type
		, Data_Each_Day
		, CASE WHEN (((Service_Type IN ('AUDIO', 'AUDIO NT') AND Aging = 8) OR (Service_Type = 'OHS' AND Aging = 11))
					AND Data_Each_Day = 'No' AND WO_Comments IS NOT NULL) THEN 'X' END AS DCP_FollowUpList

		, CASE WHEN BaseStateName = 'Pending Initial Assignment (DCP)' AND Data_Each_Day = 'Yes' THEN 'X' END AS ReadyToProcess
		, CASE WHEN (((Service_Type IN ('AUDIO', 'AUDIO NT') AND Aging >= 8) OR (Service_Type = 'OHS' AND Aging >= 11)) AND Data_Each_Day = 'No' AND WO_Comments IS NULL)
					OR BaseStateName LIKE 'Missing%' 
					OR BaseStateName LIKE 'Post%' THEN 'X' END AS ROM_Followup
FROM
(
	SELECT DISTINCT ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, WO_Status
			, CASE WHEN LEN(REPLACE(WO_Test_Category, 'HEARING', '')) > 0 THEN 'OHS' ELSE Service_Type END AS Service_Type
			, Service_Start_Date
			, Service_End_Date
			, ROM
			, Tech_Name
			, WO_No
			, WO_Test_Category
			, CASE	WHEN MissingTestDates IS NOT NULL THEN 'Missing Testing Day (' + MissingTestDates + ')'
					WHEN BaseStateName = 'Missing Upload' THEN 'Missing Upload (' + 
						CASE WHEN LEFT(REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), ''), 1) = '|' 
							THEN SUBSTRING(REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), ''), 2, LEN(REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), '')))
							ELSE REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), '') END + ')' 
					WHEN Date_Received_DCP IS NULL AND CASE WHEN LEN(REPLACE(WO_Test_Category, 'HEARING', '')) > 0 THEN 'OHS' ELSE Service_Type END = 'OHS' THEN 'Missing Special Services DataPack'
					WHEN BaseStateName = 'Post-Upload Issues' THEN 'Post-Upload Issues' + COALESCE('(' + HYDRA_Test_Category + ')', '') ELSE BaseStateName END AS BaseStateName
			, MissingTestDates
			, HYDRA_Test_Category
			, Date_Received_DCP
			, HYDRA_Comments
			, WO_Comments
			, Aging
			, CASE WHEN MissingTestDates IS NULL THEN 'Yes' ELSE 'No' END AS Data_Each_Day
	FROM
	(
		SELECT DISTINCT ORG2_ID					
			   , ORG2_NAME				
			   , ORG9_ID				
			   , ORG9_NAME				
			   , WO_Status				
			   , Service_Type			
			   , Service_Start_Date	
			   , Service_End_Date		
			   , ROM
			   , Tech_Name
			   , WO_No
			   , STUFF((SELECT	DISTINCT '|' + WO_Test_Category
						FROM #TBL_FINAL 
						WHERE WO_No = T.WO_No
						FOR XML PATH('')),1,1,'') AS WO_Test_Category

 				, STUFF((	SELECT	DISTINCT ';' + Test_Category + '-' + MissingTestDates
							FROM #TBL_MissingTestDates 
							WHERE WO_No = T.WO_No
								AND Test_Category = T.WO_Test_Category
							FOR XML PATH('')),1,1,'') AS MissingTestDates

 				, STUFF((	SELECT	DISTINCT ';' + HYDRA_Test_Category
							FROM #TBL_FINAL 
							WHERE WO_No = T.WO_No
							FOR XML PATH('')),1,1,'') AS HYDRA_Test_Category

				, Date_Received_DCP	
				, BaseStateName
				, State_Comparison_Weight
				, ROW_No
				, HYDRA_Comments
				, WO_Comments
				, Aging
			FROM #TBL_FINAL T
			WHERE ROW_No = 1
	) X
) X1
ORDER BY Aging DESC