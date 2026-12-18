/*
--========================================================================================================================================================
-- Missing DataPacks
--========================================================================================================================================================
DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME

SET @PARM_START = (SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2019 AND CurrentBaseStateID NOT IN (33, 34, 63))
SET @PARM_STOP  = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

SELECT	DISTINCT WO.WO_No
		, WO.StateName
		, WO.Company_Name
		, WO.Customer_Name
		, CASE WHEN WO.Service_type = 'AUDIO' THEN 'Compliance' ELSE WO.Service_type END AS Service_Type
		, T.Missing_DataPack_Tests
		, WO.WO_Status
		, WO.Service_End_Date
		, CONVERT(VARCHAR(5), MONTH(S.Service_Start_Date)) + '/' + CONVERT(VARCHAR(5), DAY(S.Service_Start_Date)) + '-' + CONVERT(VARCHAR(5), MONTH(S.Service_End_Date)) + '/' + CONVERT(VARCHAR(5), DAY(S.Service_End_Date)) AS Service_Date
		, WO.CSC
		, WO.Unit
		, WO.Techs
		, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) > 200 THEN 1 ELSE 0 END AS Over200
		, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 101 AND 200 THEN 1 ELSE 0 END AS Between101_200
		, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 61 AND 100 THEN 1 ELSE 0 END AS Between61_100
		, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 31 AND 60 THEN 1 ELSE 0 END AS Between31_60
		, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 14 AND 30 THEN 1 ELSE 0 END AS Between14_30
		, NULLIF(WOH.received_date, '17530101')	AS NAV_Received_Date
FROM dbo.uf_EXM_DCP_WO_Analysis(@PARM_START, @PARM_STOP) WO
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WO.WO_No
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = S.WO_No
	INNER JOIN
		(
			SELECT	B1.WO_No
					, COUNT(B1.BATCH_ID) AS Batch_CT
					, COUNT(B1.Date_Received_DCP) AS Received_CT
					, STUFF((SELECT '|' 
								+ CASE WHEN E.Table_Ref = 'HEARING'			THEN 'Audio(' + CONVERT(VARCHAR(2), MONTH(E.CreatedDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(E.CreatedDateTime)) + ')'		ELSE '' END
								+ CASE WHEN E.Table_Ref = 'CVISIT'			THEN 'Vitals(' + CONVERT(VARCHAR(2), MONTH(E.CreatedDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(E.CreatedDateTime)) + ')'	ELSE '' END
								+ CASE WHEN E.Table_Ref = 'EXM_CLEARANCE'	THEN 'Clearance(' + CONVERT(VARCHAR(2), MONTH(E.CreatedDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(E.CreatedDateTime)) + ')'	ELSE '' END
								+ CASE WHEN E.Table_Ref = 'RESPFIT'			THEN 'RespFit(' + CONVERT(VARCHAR(2), MONTH(E.CreatedDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(E.CreatedDateTime)) + ')'	ELSE '' END
								+ CASE WHEN E.Table_Ref = 'SPIROMETRY'		THEN 'PFT(' + CONVERT(VARCHAR(2), MONTH(E.CreatedDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(E.CreatedDateTime)) + ')'		ELSE '' END
								+ CASE WHEN E.Table_Ref = 'VISION'			THEN 'Vision(' + CONVERT(VARCHAR(2), MONTH(E.CreatedDateTime)) + '/' + CONVERT(VARCHAR(2), DAY(E.CreatedDateTime)) + ')'	ELSE '' END
							FROM dbo.BATCH B
								INNER JOIN dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
													AND E.EntityTypeID NOT IN (1, 8)
							WHERE B.WO_No = B1.WO_No
								AND B.Date_Received_DCP IS NULL
							GROUP BY B.WO_No
									, E.Table_Ref
									, MONTH(E.CreatedDateTime)
									, DAY(E.CreatedDateTime)
							FOR XML PATH('')),1,1,'') AS Missing_DataPack_Tests
			FROM dbo.BATCH B1
				INNER JOIN dbo.EXMFLW_Entities E1 ON E1.Batch_ID = B1.BATCH_ID
									AND E1.EntityTypeID NOT IN (1, 8)
			GROUP BY B1.WO_No
		) T ON T.WO_No = WO.WO_No COLLATE Latin1_General_100_CI_AS
WHERE StateName = 'Missing DataPack from Field'
ORDER BY Service_End_Date
*/
--========================================================================================================================================================
-- Missing Uploads
--========================================================================================================================================================
DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME

SET @PARM_START = (SELECT CONVERT(DATETIME, CONVERT(DATE, MIN(CreatedDateTime))) AS MIN_CreatedDateTime FROM dbo.EXMFLW_Entities WHERE Year(CreatedDateTime) >= 2022 AND CurrentBaseStateID NOT IN (33, 34, 63))
SET @PARM_STOP  = DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))

--SELECT @PARM_START, @PARM_STOP

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WO_No				VARCHAR(20)
	, StateName			VARCHAR(250)
	, Company_Name		VARCHAR(50)
	, Customer_Name		VARCHAR(50)
	, Service_Type		VARCHAR(20)
	, Test_Category		VARCHAR(200)
	, WO_Status			VARCHAR(20)
	, Service_End_Date	DATETIME
	, Service_Date		VARCHAR(20)
	, CSC				VARCHAR(65)
	, Unit				VARCHAR(200)
	, Techs				NVARCHAR(800)
	, Tech_Email		NVARCHAR(800)
	, Over200			INT
	, Between101_200	INT
	, Between61_100		INT
	, Between31_60		INT
	, Between14_30		INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_PARTIAL'))
DROP TABLE #TBL_PARTIAL;

CREATE TABLE #TBL_PARTIAL
(
	WO_No				VARCHAR(20)
	, Company_Name		VARCHAR(50)
	, Customer_Name		VARCHAR(50)
	, Service_Type		VARCHAR(20)
	, Test_Category		VARCHAR(20)
	, WO_Status			VARCHAR(20)
	, Service_End_Date	DATETIME
	, DTE				DATETIME
	, Service_Date		VARCHAR(20)
	, CSC				VARCHAR(65)
	, Unit				VARCHAR(200)
	, Techs				NVARCHAR(800)
	, Tech_Email		NVARCHAR(800)
	, Over200			INT
	, Between101_200	INT
	, Between61_100		INT
	, Between31_60		INT
	, Between14_30		INT
)

INSERT INTO #TBL_TEMP
	SELECT	DISTINCT WO.WO_No
			, WO.StateName
			, WO.Company_Name
			, WO.Customer_Name
			, CASE WHEN WO.Service_type = 'AUDIO' THEN 'Compliance' ELSE WO.Service_type END AS Service_Type
			, WOL.Test_Category
			, WO.WO_Status
			, WO.Service_End_Date
			, CONVERT(VARCHAR(5), MONTH(S.Service_Start_Date)) + '/' + CONVERT(VARCHAR(5), DAY(S.Service_Start_Date)) + '-' + CONVERT(VARCHAR(5), MONTH(S.Service_End_Date)) + '/' + CONVERT(VARCHAR(5), DAY(S.Service_End_Date)) AS Service_Date
			, WO.CSC
			, WO.Unit
			, WO.Techs
			, E.[Company E-Mail] AS Tech_Email
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) > 200 THEN 1 ELSE 0 END AS Over200
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 101 AND 200 THEN 1 ELSE 0 END AS Between101_200
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 61 AND 100 THEN 1 ELSE 0 END AS Between61_100
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 31 AND 60 THEN 1 ELSE 0 END AS Between31_60
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 14 AND 30 THEN 1 ELSE 0 END AS Between14_30
	FROM dbo.uf_EXM_DCP_WO_Analysis(@PARM_START, @PARM_STOP) WO
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WO.WO_No
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = WO.Tech_No
		LEFT OUTER JOIN
			(
				SELECT	DISTINCT WO_No
						, CASE Test_Category
							WHEN 'HEARING'		 THEN 'Audio'	
							WHEN 'CVISIT'		 THEN 'Vitals'	
							WHEN 'EXM_CLEARANCE' THEN 'Clearance'	
							WHEN 'ILOX'			 THEN 'ILOX'
							WHEN 'RESPFIT'		 THEN 'RespFit'	
							WHEN 'SPIROMETRY'	 THEN 'PFT'	
							WHEN 'VISION'		 THEN 'Vision'
							ELSE Test_Category END AS Test_Category
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.[No_ Scheduled] > 0 
						--AND W.[No_ Serviced] = 0 
						AND W.TYPE = 'PANEL'
						AND T.dp_table NOT IN ('', 'QUESTIONNAIRE')
						--AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Test_Category
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0 
						--AND W.[No_ Serviced] = 0
						AND W.TYPE = 'TEST'
						AND T.dp_table NOT IN ('', 'QUESTIONNAIRE')
						--AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')
				) A
			) WOL ON WOL.WO_No = WO.WO_No
	WHERE WO.StateName = 'No UPLOAD from Field'
		AND WO.Service_type NOT IN ('DATASVCS', 'PROSVCS', 'SAFETY')
		AND WOL.Test_Category IS NOT NULL

INSERT INTO #TBL_PARTIAL
	SELECT	DISTINCT WO.WO_No
			, WO.Company_Name
			, WO.Customer_Name
			, CASE WHEN WO.Service_type = 'AUDIO' THEN 'Compliance' ELSE WO.Service_type END AS Service_Type
			, 'Audio' AS Test_Category
			, WO.WO_Status
			, WO.Service_End_Date
			, RSE.Date AS DTE
			, CONVERT(VARCHAR(2), MONTH(S.Service_Start_Date)) + '/' + CONVERT(VARCHAR(2), DAY(S.Service_Start_Date)) + '-' + CONVERT(VARCHAR(2), MONTH(S.Service_End_Date)) + '/' + CONVERT(VARCHAR(2), DAY(S.Service_End_Date)) AS Service_Date
			, WO.CSC
			, WO.Unit
			, WO.Techs
			, E.[Company E-Mail] AS Tech_Email
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) > 200 THEN 1 ELSE 0 END AS Over200
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 101 AND 200 THEN 1 ELSE 0 END AS Between101_200
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 61 AND 100 THEN 1 ELSE 0 END AS Between61_100
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 31 AND 60 THEN 1 ELSE 0 END AS Between31_60
			, CASE WHEN DATEDIFF(DAY, WO.Service_End_Date, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) BETWEEN 14 AND 30 THEN 1 ELSE 0 END AS Between14_30
	FROM dbo.uf_EXM_DCP_WO_Analysis(@PARM_START, @PARM_STOP) WO
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WO.WO_No
		INNER JOIN EXM_NAVISION.dbo.Examinetics$Employee E ON E.No_ = WO.Tech_No
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] RSE ON RSE.[Work Order No_] = WO.WO_No
																		AND RSE.Type = 1
																		AND RSE.Purpose = 'SHIFT'
	WHERE Service_type = 'AUDIO'
		AND WO.Panels = 'Audio'
		AND WO.BaseStateID NOT IN (81)
		AND WO.WO_Status <> 'CLOSED'

INSERT INTO #TBL_TEMP
	SELECT	T1.WO_No
			, 'No UPLOAD from Field' AS StateName
			, T1.Company_Name		
			, T1.Customer_Name		
			, T1.Service_Type		
			, T1.Test_Category + '-Missing ' 
				+ CASE	WHEN T1.MIN_DTE = T1.MAX_DTE
						THEN CONVERT(VARCHAR(2), MONTH(T1.MIN_DTE)) + '/' + CONVERT(VARCHAR(2), DAY(T1.MIN_DTE))
						ELSE CONVERT(VARCHAR(2), MONTH(T1.MIN_DTE)) + '/' + CONVERT(VARCHAR(2), DAY(T1.MIN_DTE)) + '-' + CONVERT(VARCHAR(2), MONTH(T1.MAX_DTE)) + '/' + CONVERT(VARCHAR(2), DAY(T1.MAX_DTE)) END AS Test_Category
			, T1.WO_Status			
			, T1.Service_End_Date	
			, T1.Service_Date		
			, T1.CSC				
			, T1.Unit				
			, T1.Techs
			, T1.Tech_Email
			, T1.Over200			
			, T1.Between101_200	
			, T1.Between61_100		
			, T1.Between31_60		
			, T1.Between14_30
	FROM
	(
		SELECT	T.WO_No				
				, T.Company_Name		
				, T.Customer_Name		
				, T.Service_Type		
				, T.Test_Category		
				, T.WO_Status			
				, T.Service_End_Date	
				, T.Service_Date		
				, T.CSC				
				, T.Unit				
				, T.Techs
				, T.Tech_Email
				, T.Over200			
				, T.Between101_200	
				, T.Between61_100		
				, T.Between31_60		
				, T.Between14_30
				, MIN(T.DTE) AS MIN_DTE
				, MAX(T.DTE) AS MAX_DTE
		FROM #TBL_PARTIAL T
			LEFT OUTER JOIN
				(
 					SELECT	B.WO_No
							, H.TEST_DATE
					FROM dbo.HEARING H
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				) H1 ON H1.WO_No = T.WO_No
					AND H1.TEST_DATE = T.DTE
		WHERE H1.WO_No IS NULL
			AND T.WO_No NOT IN (SELECT [Work Order No_] COLLATE Latin1_General_100_CI_AS FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE No_ IN ('NOTE', 'DISCOUNT') AND CHARINDEX('day', Description) > 0)
		GROUP BY T.WO_No				
				, T.Company_Name		
				, T.Customer_Name		
				, T.Service_Type		
				, T.Test_Category		
				, T.WO_Status			
				, T.Service_End_Date	
				, T.Service_Date		
				, T.CSC				
				, T.Unit				
				, T.Techs				
				, T.Tech_Email
				, T.Over200			
				, T.Between101_200	
				, T.Between61_100		
				, T.Between31_60		
				, T.Between14_30
	) T1

SELECT	DISTINCT WO_No				
		, StateName			
		, Company_Name		
		, Customer_Name		
		, Service_Type		
		, STUFF((SELECT DISTINCT '|' + Test_Category
				FROM #TBL_TEMP 
				WHERE WO_No = T.WO_No 
				FOR XML PATH('')),1,1,'') AS Test_Category
		, WO_Status			
		, Service_End_Date	
		, Service_Date		
		, CSC				
		, Unit				
		, Techs	
		, Tech_Email
		, Over200			
		, Between101_200	
		, Between61_100		
		, Between31_60		
		, Between14_30		
FROM #TBL_TEMP T
ORDER BY Service_End_Date
