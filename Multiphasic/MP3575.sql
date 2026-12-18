
DECLARE @PARM_CLIENTID		VARCHAR(10)
DECLARE @PARM_FACILITYID	VARCHAR(10)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_GROUP			VARCHAR(12)
DECLARE @PARM_DEFFERALS		VARCHAR(5)

SET @PARM_CLIENTID = '111016'
SET @PARM_CLIENTID = '100983'
SET @PARM_START = '1/1/2026'
SET @PARM_STOP = '12/31/2026'
--SET @PARM_GROUP = 'Facility'
SET @PARM_DEFFERALS = 'No'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_Clearances'))
DROP TABLE #TBL_Clearances;

CREATE TABLE #TBL_Clearances
(
	Review_Category_ID	INT
	, Clearance_Type	VARCHAR(50)
	, Clearance_Abbr	VARCHAR(20)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID				VARCHAR(25)
	, LNF_NAME				VARCHAR(250)
	, USE_ID				VARCHAR(25)
	, USE_ID_VALUE			VARCHAR(25)
	, ORG2_ID				VARCHAR(12)
	, ORG2_NAME				VARCHAR(50)
	, PARENT_ORG_ID			VARCHAR(12)
	, PARENT_ORG_NAME		VARCHAR(50)
	, ORG9_ID				VARCHAR(12)
	, ORG9_NAME			VARCHAR(50)
	, ClientCode			VARCHAR(30)
	, PANELID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_DATETIME			DATETIME
	, Review_Category_ID	INT
	, Clearance_Type		VARCHAR(20)
	, Clearance_Level		VARCHAR(100)
	, COMMENTS				VARCHAR(500)
)

INSERT INTO #TBL_Clearances
VALUES
 (20	, 'Acrylonitrile', 'Acrylon')
, (5	, 'Arsenic', 'Arsenic')
, (1	, 'Asbestos', 'Asbestos')
, (12	, 'Benzene', 'Benzene')
, (NULL	, 'Beryllium', 'Beryllium')
, (NULL	, 'Butadiene', 'Butadiene')
, (4	, 'Cadmium', 'Cadmium')
, (9	, 'Crane Operations', 'Crane')
, (22	, 'Diisocynates', 'DII')
, (6	, 'Emergency Response', 'ERT')
, (23	, 'Ethylene Oxide', 'C2H4O')
, (11	, 'Fire Brigade', 'Fire Br')
, (10	, 'Fire Guide', 'Fire G')
, (7	, 'Forklift Operations', 'Forklift')
, (19	, 'Formaldehyde', 'CH2O')
, (8	, 'Hazardous Material', 'HazMat')
, (18	, 'Heavy Equipment Operator', 'Heavy Equip')
, (13	, 'Hexavalent Chromium', 'Hex')
, (26	, 'Isocyanates', 'Isocy')
, (14	, 'Material Handler', 'Material')
, (17	, 'Methylene Chloride', 'CH2CL2')
, (16	, 'Methylenedianiline', 'MDA')
, (25	, 'Mobile Equipment Operator', 'Mobile')
, (3	, 'Lead', 'Lead')
, (2	, 'Respirator', 'Resp')
, (24	, 'Silica', 'Silica')
, (21	, 'Vinyl Chloride', 'Vinyl')

INSERT INTO #TBL_TEMP
	SELECT	C.EMPLOYEE_ID AS EMPLOYEE_ID
			, CASE	WHEN SUBSTRING(P.LAST_NAME,1,2) = 'MC'
					THEN UPPER(SUBSTRING(P.LAST_NAME,1,1)) + LOWER(SUBSTRING(P.LAST_NAME,2,1)) + UPPER(SUBSTRING(P.LAST_NAME,3,1)) + LOWER(SUBSTRING(P.LAST_NAME,4,27))
					ELSE UPPER(SUBSTRING(P.LAST_NAME,1,1)) + LOWER(SUBSTRING(P.LAST_NAME,2,29)) END
					+ ', ' + UPPER(SUBSTRING(P.FIRST_NAME,1,1)) + LOWER(SUBSTRING(P.FIRST_NAME,2,29)) + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, O2.USE_ID
			, CASE	WHEN O2.USE_ID = 'EID' THEN SECOND_ID
					WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID
					WHEN O2.USE_ID = 'NONE' THEN ''
					ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, O9.NAVISION_PARENT_ORG_ID AS PARENT_ORG_ID
			, D9.ORG_NAME				AS PARENT_ORG_NAME
			, P.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, O9.ClientCode
			, CASE WHEN B.Source_Type = 'ONLINE' THEN 'V8' ELSE COALESCE(PL.External_Panel_Code, '') END AS PANELID
			, C.TEST_DATE
			, C.TEST_DATE + C.Test_Time AS TEST_DATETIME
			, C.Review_Category_ID
			, CASE WHEN T.Review_Category_ID IS NULL THEN CP.Description ELSE T.Clearance_Abbr END AS Clearance_Type
			, CASE WHEN CL.Title = 'Administratively Deferred' THEN 'Admin Def' ELSE CL.Title END AS Clearance_Level
			, C.Client_Oriented_Comments AS COMMENTS
	FROM dbo.EXM_Clearance C
		INNER JOIN
			(
				SELECT	Employee_ID
						, Review_Category_ID
						, MAX(Test_Date + Test_Time) AS MAX_TEST_DATETIME
				FROM dbo.EXM_Clearance
				WHERE Review_Category_ID = 2
				GROUP BY Employee_ID
						, Review_Category_ID
			) M ON M.Employee_ID = C.Employee_ID
				AND M.Review_Category_ID = C.Review_Category_ID
				AND M.MAX_TEST_DATETIME = C.Test_Date + C.Test_Time
		INNER JOIN dbo.EXM_ClearanceProtocols CP ON CP.Review_Category_ID = C.Review_Category_ID
										AND CP.Protocol_ID = C.Protocol_ID
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
		LEFT OUTER JOIN #TBL_Clearances T ON T.Review_Category_ID = C.Review_Category_ID
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 
						INNER JOIN dbo.EXM_ORGINFO D9 ON D9.ORG_ID = O9.PARENT_ORG_ID
					ON O9.ORG_ID = P.ORG9_ID
			ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
		LEFT OUTER JOIN dbo.EXM_EmployeeEvents EE ON EE.Employee_ID = C.Employee_ID
											AND EE.Event_ID = COALESCE(B.WO_No, 'B' +  C.BATCH_ID)
		LEFT OUTER JOIN dbo.EXM_PanelIDs PL ON PL.Org2_ID = C.Org2_ID
											AND EE.Panel_ID = PL.Nav_Panel_No
	WHERE P.ORG2_ID = @PARM_CLIENTID
		AND (P.ORG9_ID IN (@PARM_FACILITYID) OR @PARM_FACILITYID IS NULL)
		AND C.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND ((C.Level_ID IN (7, 8, 102) AND @PARM_DEFFERALS = 'Yes') OR @PARM_DEFFERALS = 'No')

	UNION ALL
	SELECT	C.EMPLOYEE_ID AS EMPLOYEE_ID
			, CASE	WHEN SUBSTRING(P.LAST_NAME,1,2) = 'MC'
					THEN UPPER(SUBSTRING(P.LAST_NAME,1,1)) + LOWER(SUBSTRING(P.LAST_NAME,2,1)) + UPPER(SUBSTRING(P.LAST_NAME,3,1)) + LOWER(SUBSTRING(P.LAST_NAME,4,27))
					ELSE UPPER(SUBSTRING(P.LAST_NAME,1,1)) + LOWER(SUBSTRING(P.LAST_NAME,2,29)) END
					+ ', ' + UPPER(SUBSTRING(P.FIRST_NAME,1,1)) + LOWER(SUBSTRING(P.FIRST_NAME,2,29)) + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
			, O2.USE_ID
			, CASE	WHEN O2.USE_ID = 'EID' THEN SECOND_ID
					WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID
					WHEN O2.USE_ID = 'NONE' THEN ''
					ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, O9.NAVISION_PARENT_ORG_ID AS PARENT_ORG_ID
			, D9.ORG_NAME				AS PARENT_ORG_NAME
			, P.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, O9.ClientCode
			, CASE WHEN B.Source_Type = 'ONLINE' THEN 'V8' ELSE COALESCE(PL.External_Panel_Code, '') END AS PANELID
			, C.TEST_DATE
			, C.TEST_DATE + C.Test_Time AS TEST_DATETIME
			, C.Review_Category_ID
			, CASE WHEN T.Review_Category_ID IS NULL THEN CP.Description ELSE T.Clearance_Abbr END AS Clearance_Type
			, CASE WHEN CL.Title = 'Administratively Deferred' THEN 'Admin Def' ELSE CL.Title END AS Clearance_Level
			, C.Client_Oriented_Comments AS COMMENTS
	FROM dbo.EXM_Clearance C
		INNER JOIN dbo.EXM_ClearanceProtocols CP ON CP.Review_Category_ID = C.Review_Category_ID
										AND CP.Protocol_ID = C.Protocol_ID
		INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
											AND CL.Level_ID = C.Level_ID
		LEFT OUTER JOIN #TBL_Clearances T ON T.Review_Category_ID = C.Review_Category_ID
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
		INNER JOIN dbo.PERSONNEL P 
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 
						INNER JOIN dbo.EXM_ORGINFO D9 ON D9.ORG_ID = O9.PARENT_ORG_ID
					ON O9.ORG_ID = P.ORG9_ID
			ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
		LEFT OUTER JOIN dbo.EXM_EmployeeEvents EE ON EE.Employee_ID = C.Employee_ID
											AND EE.Event_ID = COALESCE(B.WO_No, 'B' +  C.BATCH_ID)
		LEFT OUTER JOIN dbo.EXM_PanelIDs PL ON PL.Org2_ID = C.Org2_ID
											AND EE.Panel_ID = PL.Nav_Panel_No
	WHERE P.ORG2_ID = @PARM_CLIENTID
		AND (P.ORG9_ID IN (@PARM_FACILITYID) OR @PARM_FACILITYID IS NULL)
		AND C.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND C.Review_Category_ID <> 2
		AND ((CL.Title LIKE '%Deferred%' AND @PARM_DEFFERALS = 'Yes') OR @PARM_DEFFERALS = 'No')

	SELECT X.EMPLOYEE_ID			
		   , X.LNF_NAME			
		   , X.USE_ID			
		   , X.USE_ID_VALUE		
		   , X.ORG2_ID			
		   , X.ORG2_NAME			
		   , CASE WHEN @PARM_GROUP = 'Facility' THEN X.PARENT_ORG_ID ELSE X.ORG2_ID END AS  PARENT_ORG_ID
		   , CASE WHEN @PARM_GROUP = 'Facility' THEN X.PARENT_ORG_NAME ELSE X.ORG2_NAME END AS  PARENT_ORG_NAME
		   , CASE WHEN @PARM_GROUP = 'Facility' THEN X.ORG9_ID ELSE X.ORG2_ID END AS  ORG9_ID
		   , CASE WHEN @PARM_GROUP = 'Facility' THEN X.ORG9_NAME ELSE X.ORG2_NAME END AS  ORG9_NAME
		   , X.ClientCode		
		   , X.PANELID			
		   , T.TEST_DATE			
		   , X.Review_Category_ID
		   , X.Clearance_Type	
		   , T.Clearance_Level	
		   , REPLACE(REPLACE(STUFF((SELECT ', ' + COMMENTS
							FROM #TBL_TEMP 
							WHERE EMPLOYEE_ID = X.EMPLOYEE_ID 
								AND TEST_DATETIME = X.TEST_DATETIME
								AND PANELID = X.PANELID
								AND COMMENTS IS NOT NULL
							FOR XML PATH('')),1,1,''), '&lt;', '<'), '&gt;', '>') AS COMMENTS

	FROM
	(
		SELECT DISTINCT T1.EMPLOYEE_ID
				, T1.LNF_NAME
				, T1.USE_ID			
				, T1.USE_ID_VALUE		
				, T1.ORG2_ID			
				, T1.ORG2_NAME			
				, T1.PARENT_ORG_ID		
				, T1.PARENT_ORG_NAME	
				, T1.ORG9_ID			
				, T1.ORG9_NAME			
				, T1.ClientCode	
				, T1.PANELID
				, T1.TEST_DATETIME
				, C.Review_Category_ID
				, C.Clearance_Type
		FROM #TBL_TEMP T1
			CROSS JOIN
				(
					SELECT DISTINCT Review_Category_ID
							, Clearance_Type
					FROM #TBL_TEMP
				) C
	) X
		LEFT OUTER JOIN #TBL_TEMP T ON T.EMPLOYEE_ID = X.EMPLOYEE_ID
							AND T.TEST_DATETIME = X.TEST_DATETIME
							AND T.PANELID = X.PANELID
							AND T.Review_Category_ID = X.Review_Category_ID
ORDER BY X.PARENT_ORG_NAME
	, X.ORG9_NAME
	, X.LNF_NAME
