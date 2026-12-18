IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
    DROP TABLE #TBL_FINAL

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
	, Service_Days			INT
	, Tech_CT				INT
	, WO_No					VARCHAR(20)
	, WO_Test_Category		VARCHAR(25)	
	, WO_Comments			VARCHAR(800)
	, BaseStateName			VARCHAR(100)
	, State_Comparison_Weight	INT
	, ROW_No				INT
	, HYDRA_Test_Category	VARCHAR(25)	
	, HYDRA_Test_Days		INT
	, HYDRA_MIN_Test_Date	DATETIME
	, HYDRA_MAX_Test_Date	DATETIME
	, Date_Received_DCP		DATETIME
	, EOJ					VARCHAR(10)
	, HYDRA_Tests			INT
	, HYDRA_Comments		VARCHAR(500)
	, Aging					INT
)
INSERT INTO #TBL_FINAL
	SELECT	C.[Company No_] AS ORG2_ID
			, C.[Company Name]		AS ORG2_NAME
			, WOH.[Customer No_]	AS ORG9_ID
			, WOH.[Customer Name]	AS ORG9_NAME
			, S.WO_Status						AS WO_Status
			, WOH.service_type					AS Service_Type
			, WOH.[Service Start Date]			AS Service_Start_Date
			, WOH.[Service End Date]			AS Service_End_Date
			, DATEDIFF(DAY, WOH.[Service Start Date], WOH.[Service End Date]) + 1 AS Service_Days
			, RSE.Tech_CT						AS Tech_CT
			, WOH.No_							AS WO_No
			, WOL.TEST_CATEGORY					AS WO_Test_Category
			, STUFF((	SELECT	DISTINCT '|' + Comment
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Comment] 
						WHERE [Document No_] = WOH.No_
							AND Code = 'DATA_PROCESSING'
						FOR XML PATH('')),1,1,'') AS WO_Comments
			, CASE	WHEN B.HYDRA_Test_Category IS NULL THEN 'Missing Upload'
					WHEN HY.CurrentOwnerID = 279 THEN DisplayName ELSE HY.BaseStateName END AS BaseStateName
			, CASE	WHEN B.HYDRA_Test_Category IS NULL THEN 10
					WHEN HY.CurrentOwnerID = 279 THEN 20 ELSE State_Comparison_Weight END AS State_Comparison_Weight
			, ROW_NUMBER() OVER (PARTITION BY WOH.No_ ORDER BY CASE	WHEN B.HYDRA_Test_Category IS NULL THEN 10
					WHEN HY.CurrentOwnerID = 279 THEN 20 ELSE State_Comparison_Weight END) AS ROW_No
			, B.HYDRA_Test_Category				AS HYDRA_Test_Category
			, B.TEST_DAYS						AS HYDRA_Test_Days
			, B.MIN_TEST_DATE					AS HYDRA_MIN_Test_Date
			, B.MAX_TEST_DATE					AS HYDRA_MAX_Test_Date
			, B.Date_Received_DCP				AS Date_Received_DCP
			, CASE WHEN HY.EOJ IS NOT NULL THEN 'EOJ' END AS EOJ
			, COALESCE(B.TEST_CT, 0)			AS HYDRA_Tests
			, HY.Hearing_Comments				AS HYDRA_Comments
			, DATEDIFF(DAY, S.Service_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) + 1 AS Aging
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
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
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_CATEGORY
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0
						AND W.TYPE = 'TEST'
						AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'RESPFIT')
				) A
			) WOL ON WOL.WO_No = WOH.No_
		INNER JOIN 
			(	
				SELECT	[Work Order No_]		AS WO_No
						, COUNT(DISTINCT No_)	AS Tech_CT
				FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry]
				WHERE Type = 1
					AND Purpose = 'SHIFT'
					AND No_ <> ''
				GROUP BY [Work Order No_]
			) RSE ON RSE.WO_No = WOL.WO_No
	
	LEFT OUTER JOIN
			(
				SELECT DISTINCT B.WO_No
						, E.Table_Ref
						, E.CurrentBaseStateID
						, E.CurrentOwnerID
						, U.DisplayName
						, BS.Name AS BaseStateName
						, BS.State_Comparison_Weight
						, EOJ.WO_No AS EOJ
						, STUFF((	SELECT	DISTINCT '|' + Hearing_Comments
									FROM BATCH 
									WHERE WO_No = B.WO_No
									FOR XML PATH('')),1,1,'') AS Hearing_Comments
				FROM DataPipe_PROD.dbo.BATCH B 
					INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E 
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
							INNER JOIN DataPipe_PROD.dbo.EXMFLW_UserAccounts U ON U.ID = E.CurrentOwnerID
						ON E.Batch_ID = B.BATCH_ID
					LEFT OUTER JOIN
						(
							SELECT	DISTINCT WO_No
							FROM dbo.BATCH B1
								INNER JOIN dbo.BATCHATTCH BA ON BA.BATCH_ID = B1.BATCH_ID
														AND CHARINDEX('EOJ', BA.FILE_SOURCE) > 0
						) EOJ ON EOJ.WO_No = B.WO_No
				WHERE E.Table_Ref NOT IN ('BATCH', 'QUESTIONNAIRE')
			) HY ON HY.WO_No = WOL.WO_No COLLATE Latin1_General_100_CI_AS
				AND HY.Table_Ref = WOL.TEST_CATEGORY COLLATE Latin1_General_100_CI_AS

		LEFT OUTER JOIN  -- See if tests are in DataPipe
			(
 				SELECT	B.WO_No			AS WO_No
						, 'CVISIT'		AS HYDRA_Test_Category
						, MIN(X.VISIT_DATE) AS MIN_TEST_DATE
						, MAX(X.VISIT_DATE) AS MAX_TEST_DATE
						, COUNT(DISTINCT X.VISIT_DATE)	AS TEST_DAYS
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(X.EMPLOYEE_ID) AS TEST_CT
				FROM DataPipe_PROD.dbo.CVISIT X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.VISIT_DATE BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				GROUP BY B.WO_No

				UNION ALL
 				SELECT	B.WO_No			AS WO_No
						, 'HEARING'		AS HYDRA_Test_Category
						, MIN(X.TEST_DATE) AS MIN_TEST_DATE
						, MAX(X.TEST_DATE) AS MAX_TEST_DATE
						, COUNT(DISTINCT X.TEST_DATE)	AS TEST_DAYS
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(X.EMPLOYEE_ID) AS TEST_CT
				FROM DataPipe_PROD.dbo.HEARING X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				GROUP BY B.WO_No

				UNION ALL
 				SELECT	B.WO_No			AS WO_No
						, 'RESPFIT'		AS HYDRA_Test_Category
						, MIN(X.START_DATE) AS MIN_TEST_DATE
						, MAX(X.START_DATE) AS MAX_TEST_DATE
						, COUNT(DISTINCT X.START_DATE)	AS TEST_DAYS
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(X.EMPLOYEE_ID) AS TEST_CT
				FROM DataPipe_PROD.dbo.RESPFIT X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.START_DATE BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				GROUP BY B.WO_No

				UNION ALL
 				SELECT	B.WO_No			AS WO_No
						, 'SPIROMETRY'	AS HYDRA_Test_Category
						, MIN(X.TEST_DATE) AS MIN_TEST_DATE
						, MAX(X.TEST_DATE) AS MAX_TEST_DATE
						, COUNT(DISTINCT X.TEST_DATE)	AS TEST_DAYS
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(X.EMPLOYEE_ID) AS TEST_CT
				FROM DataPipe_PROD.dbo.SPIROMETRY X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				GROUP BY B.WO_No
				
				UNION ALL
 				SELECT	B.WO_No			AS WO_No
						, 'VISION'	AS HYDRA_Test_Category
						, MIN(X.TEST_DATE) AS MIN_TEST_DATE
						, MAX(X.TEST_DATE) AS MAX_TEST_DATE
						, COUNT(DISTINCT X.TEST_DATE)	AS TEST_DAYS
						, MAX(B.Date_Received_DCP) AS Date_Received_DCP
						, COUNT(X.EMPLOYEE_ID) AS TEST_CT
				FROM DataPipe_PROD.dbo.VISION X
					INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
				WHERE X.TEST_DATE BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
				GROUP BY B.WO_No
			) B ON B.WO_No = HY.WO_No
				AND B.HYDRA_Test_Category = HY.Table_Ref
	WHERE DATEADD(DAY, 7, WOH.[Service End Date]) BETWEEN DATEADD(YEAR, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) AND  CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'VERBAL', 'REQUESTED', 'CLOSED')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT')
		AND (HY.CurrentBaseStateID = 2 OR HY.CurrentOwnerID = 279 OR HY.WO_No IS NULL) -- Pending Initial Assignment (DCP) or Post-Upload Issues or Missing Upload
		--AND WOH.No_ = '633258'


	--SELECT * FROM #TBL_FINAL

SELECT ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, WO_Status
		, Service_Start_Date
		, Service_End_Date
		, Service_Days
		, Tech_CT
		, WO_No
		, WO_Test_Category
		, BaseStateName
		, HYDRA_Test_Category
		, HYDRA_Test_Days	
		, HYDRA_MIN_Test_Date	
		, HYDRA_MAX_Test_Date
		, Date_Received_DCP	
		, EOJ
		, HYDRA_Tests			
		, HYDRA_Comments
		, WO_Comments
		, Aging
		, Service_Type
		, Data_Each_Day
		, CASE WHEN (((Service_Type IN ('AUDIO', 'AUDIO NT') AND Aging = 8) OR (Service_Type = 'OHS' AND Aging = 11))
					AND Data_Each_Day = 'No' AND WO_Comments IS NOT NULL)
					OR BaseStateName LIKE 'Post%' 
					THEN 'X' END AS DCP_FollowUpList
		, CASE WHEN BaseStateName = 'Pending Initial Assignment (DCP)' AND Data_Each_Day = 'Yes' THEN 'X' END AS ReadyToProcess
		, CASE WHEN (((Service_Type IN ('AUDIO', 'AUDIO NT') AND Aging >= 8) OR (Service_Type = 'OHS' AND Aging >= 11)) AND Data_Each_Day = 'No' AND WO_Comments IS NULL)
					OR (CHARINDEX('HEARING', WO_Test_Category) > 0 AND EOJ IS NULL)
					OR BaseStateName LIKE 'Missing%' THEN 'X' END AS ROM_Followup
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
			, Service_Days
			, Tech_CT
			, WO_No
			, WO_Test_Category
			, CASE	WHEN BaseStateName = 'Missing Upload' THEN 'Missing Upload (' + 
						CASE WHEN LEFT(REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), ''), 1) = '|' 
							THEN SUBSTRING(REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), ''), 2, LEN(REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), '')))
							ELSE REPLACE(WO_Test_Category, COALESCE(HYDRA_Test_Category, ''), '') END + ')' 
					WHEN Service_Days > COALESCE(HYDRA_Test_Days, 0) THEN 'Missing Testing Day(s)'
					WHEN Date_Received_DCP IS NULL AND CASE WHEN LEN(REPLACE(WO_Test_Category, 'HEARING', '')) > 0 THEN 'OHS' ELSE Service_Type END = 'OHS' THEN 'Missing Special Services DataPack'
					WHEN CHARINDEX('HEARING', WO_Test_Category) > 0 AND EOJ IS NULL THEN 'Missing EOJ'
					WHEN BaseStateName = 'Post-Upload Issues' THEN 'Post-Upload Issues' + COALESCE('(' + HYDRA_Test_Category + ')', '') ELSE BaseStateName END AS BaseStateName
			, HYDRA_Test_Category
			, HYDRA_Test_Days	
			, HYDRA_MIN_Test_Date	
			, HYDRA_MAX_Test_Date
			, Date_Received_DCP
			, EOJ
			, HYDRA_Tests			
			, HYDRA_Comments
			, WO_Comments
			, Aging
			, CASE WHEN Service_Days <= COALESCE(HYDRA_Test_Days, 0) THEN 'Yes' ELSE 'No' END AS Data_Each_Day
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
			   , Service_Days			
			   , Tech_CT				
			   , WO_No					
			   , STUFF((	SELECT	DISTINCT '|' + WO_Test_Category
							FROM #TBL_FINAL 
							WHERE WO_No = T.WO_No
							FOR XML PATH('')),1,1,''
						) AS WO_Test_Category
				, BaseStateName
 				, STUFF((	SELECT	DISTINCT '|' + HYDRA_Test_Category
							FROM #TBL_FINAL 
							WHERE WO_No = T.WO_No
							FOR XML PATH('')),1,1,''
						) AS HYDRA_Test_Category
			   , HYDRA_Test_Days	
			   , HYDRA_MIN_Test_Date	
			   , HYDRA_MAX_Test_Date
			   , Date_Received_DCP	
			   , EOJ
			   , HYDRA_Tests			
			   , HYDRA_Comments
			   , WO_Comments
			   , Aging
		FROM #TBL_FINAL T
		WHERE ROW_No = 1
	) X
) X1
ORDER BY Aging DESC

