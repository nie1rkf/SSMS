
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SOURCETYPE	VARCHAR(20)

SET @PARM_CLIENTID	= '110865'
SET @PARM_START		= '1/1/2026'
SET @PARM_STOP		= '12/31/2026'

DECLARE @1CompanyId			INT
SET @1CompanyId = (SELECT Id FROM [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.[dbo].[Customers] WHERE XM_ID = @PARM_CLIENTID)

IF OBJECT_ID('tempdb..#TBL_ORG9') IS NOT NULL
	DROP TABLE #TBL_ORG9

CREATE TABLE #TBL_ORG9
(
	ORGX_ID		VARCHAR(12)
	, ORGX_NAME	VARCHAR(50)
	, ORG9_ID	VARCHAR(12)
	, ORG9_NAME	VARCHAR(50)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_1Source'))
DROP TABLE #TMP_1Source;

CREATE TABLE #TMP_1Source
(
	 OrderId		INT
	, ApptDate		DATETIME
	, ORG2_ID		VARCHAR(12)
	, ORG9_ID		VARCHAR(12)
	, EmployeeID	VARCHAR(25)
	, XID			VARCHAR(25)
	, RespClr		VARCHAR(5)
	, Vitals		VARCHAR(5)
	, Audio			VARCHAR(5)
	, RespFit		VARCHAR(5)
	, Spiro			VARCHAR(5)
)

--  Get ORG9ID's based off the selection of Divisions and Facilities
INSERT INTO #TBL_ORG9
	SELECT	X.ORGX_ID
			, O.ORG_NAME AS ORGX_NAME
			, X.ORG9_ID
			, X.ORG9_NAME
	FROM dbo.EXM_ORGINFO O
		INNER JOIN
			(
				SELECT	NAVISION_PARENT_ORG_ID	AS ORGX_ID
						, ORG_ID AS ORG9_ID
						, ORG_NAME AS ORG9_NAME
				FROM dbo.EXM_ORGINFO
				--WHERE ORG_ID IN (@PARM_FACILITYID) 
				WHERE COMPANY = @PARM_CLIENTID
			) X ON X.ORGX_ID = O.ORG_ID

 --SELECT * FROM #TBL_ORG9 order by ORG9_ID
 
--============================================================================================================================================================
-- 1Source Data
--============================================================================================================================================================
INSERT INTO #TMP_1Source
	SELECT	DISTINCT appt.ContextId AS OrderId
			, appt.Date AS ApptDate
			, cd.ORG2_ID
			, cd.ORG9_ID
			, cd.EmployeeID
			, cd.XID
			, CASE WHEN od.Sku IN ('Clearance - Respirator Online Questionnaire', 'Respirator Clearance') THEN 'CS' ELSE '' END AS RespClr
			, CASE WHEN od.Sku = 'Physical - Environmental (Medical History w. Head to Toe Skin Exam)' THEN 'CS' ELSE '' END AS Vitals
			, CASE WHEN od.Sku = 'Audiogram' THEN 'CS' ELSE '' END AS Audio
			, CASE WHEN od.Sku IN ('Respirator Fit Test (Qualitative)', 'Respirator Fit Test (Quantitative)') THEN 'CS' ELSE '' END AS RespFit
			, CASE WHEN od.Sku = 'Pulmonary Function Test (Silica - NIOSH Certified Tech)' THEN 'CS' ELSE '' END AS Spiro
	FROM [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.Appointments appt
		INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.OrderDetails od ON od.OrderId = appt.ContextId
														AND od.Sku IN ('Clearance - Respirator Online Questionnaire', 'Respirator Clearance'		-- RespClr
																		, 'Physical - Environmental (Medical History w. Head to Toe Skin Exam)'		-- Vitals
																		, 'Audiogram'																-- Audio
																		, 'Respirator Fit Test (Qualitative)', 'Respirator Fit Test (Quantitative)' -- RespFit
																		, 'Pulmonary Function Test (Silica - NIOSH Certified Tech)')				-- Spiro
		INNER JOIN
			(
				SELECT	c.XM_ID			AS ORG2_ID
						, cl.XM_ID		AS ORG9_ID
						, e.Id			AS EmployeeID
						, e.XM_ID		AS XID
				FROM [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.[dbo].[Customers] c
					INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.CustomerLocations cl 
							INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.Items i ON i.Id = cl.Id
						ON cl.CompanyId = c.Id

					INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.Employees e
							INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.Items ei ON ei.Id = e.Id
							INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.People p ON p.Id = e.Id
						 ON e.PrimaryLocationId = cl.Id
				WHERE c.Id = @1CompanyId
					AND i.Active = 1
					AND ei.Active = 1
					AND cl.Alias <> 'CREATED IN ERROR (USE)'
			) cd ON cd.EmployeeID = appt.AttendeeId
	WHERE appt.Date BETWEEN @PARM_START AND @PARM_STOP
		AND appt.Status = 5 -- Completed

	-- select * from #TMP_1Source

--============================================================================================================================================================
SELECT	X.ORG2_ID
		, X.ORG2_NAME
		, X.BU_ID
		, X.BU_NAME
		, X.ORG9_ID
		, X.ORG9_NAME
		, X.EMPLOYEE_ID
		, X.EID
		, X.LNF_NAME
		, X.Source_Type
		, X.TEST_DATE
		, REPLACE(TD.DESCRIPTION, 'OPERATIONS - ', '') AS DEPT
		, MAX(RESPCLR)		AS RESPCLR
		, MAX(CVISIT)		AS CVISIT
		, MAX(HEARING)		AS HEARING
		, MAX(RESPFIT)		AS RESPFIT
		, MAX(SPIROMETRY)	AS SPIROMETRY
FROM
(
	SELECT	T.ORG2_ID		AS ORG2_ID
			, O2.ORG_NAME	AS ORG2_NAME
			, O.ORGX_ID		AS BU_ID
			, O.ORGX_NAME	AS BU_NAME
			, T.ORG9_ID		AS ORG9_ID
			, O9.ORG_NAME 	AS ORG9_NAME
			, T.EMPLOYEE_ID
			, P.SECOND_ID AS EID
			, P.LAST_NAME + ', ' + P.FIRST_NAME AS LNF_NAME
			, T.Source_Type
			, T.TEST_DATE
			, CASE WHEN T.TEST_CATEGORY = 'RESPCLR'		THEN 'X' ELSE NULL END AS RESPCLR
			, CASE WHEN T.TEST_CATEGORY = 'CVISIT'		THEN 'X' ELSE NULL END AS CVISIT
			, CASE WHEN T.TEST_CATEGORY = 'HEARING'		THEN 'X' ELSE NULL END AS HEARING
			, CASE WHEN T.TEST_CATEGORY = 'RESPFIT'		THEN 'X' ELSE NULL END AS RESPFIT
			, CASE WHEN T.TEST_CATEGORY = 'SPIROMETRY'	THEN 'X' ELSE NULL END AS SPIROMETRY
	FROM
	(
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'RESPCLR' AS TEST_CATEGORY, x.TEST_DATE, B.Source_Type
		FROM dbo.EXM_Clearance X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		WHERE Review_Category_ID = 2

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'CVISIT' AS TEST_CATEGORY, X.VISIT_DATE AS TEST_DATE, B.Source_Type
		FROM dbo.CVISIT X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'HEARING' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.HEARING X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'RESPFIT' AS TEST_CATEGORY, X.START_DATE AS TEST_DATE, B.Source_Type
		FROM dbo.RESPFIT X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'SPIROMETRY' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.SPIROMETRY X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	) T
		INNER JOIN #TBL_ORG9 O ON O.ORG9_ID = T.ORG9_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
	WHERE T.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9)
		AND T.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND (((T.Source_Type = 'UNIT' OR T.Source_Type = 'ONLINE') AND @PARM_SOURCETYPE = 'UNIT')
			OR ((T.Source_Type = 'CLIENT' OR T.Source_Type = 'CLINIC')  AND @PARM_SOURCETYPE = 'CLIENT')
			OR @PARM_SOURCETYPE IS NULL)

	UNION ALL
	SELECT	T.ORG2_ID		AS ORG2_ID
			, O2.ORG_NAME	AS ORG2_NAME
			, O.ORGX_ID		AS BU_ID
			, O.ORGX_NAME	AS BU_NAME
			, T.ORG9_ID		AS ORG9_ID
			, O9.ORG_NAME 	AS ORG9_NAME
			, T.XID			AS EMPLOYEE_ID
			, P.SECOND_ID	AS EID
			, P.LAST_NAME + ', ' + P.FIRST_NAME AS LNF_NAME
			, '1Source'		AS Source_Type
			, T.ApptDate	AS TEST_DATE
			, NULLIF(T.RespClr, '')	AS RESPCLR
			, NULLIF(T.Vitals, '')	AS CVISIT
			, NULLIF(T.Audio, '')	AS HEARING
			, NULLIF(T.RespFit, '')	AS RESPFIT
			, NULLIF(T.Spiro, '')	AS SPIROMETRY
	FROM #TMP_1Source T
		INNER JOIN #TBL_ORG9 O ON O.ORG9_ID = T.ORG9_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.XID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
	WHERE (@PARM_SOURCETYPE = '1SOURCE' OR @PARM_SOURCETYPE IS NULL)
) X
	LEFT JOIN dbo.PERSTASK PT ON PT.EMPLOYEE_ID = X.EMPLOYEE_ID
									AND (GETDATE() BETWEEN PT.FROM_DATE AND PT.TO_DATE
										OR GETDATE() >= PT.FROM_DATE AND PT.TO_DATE IS NULL)	
	LEFT JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
--WHERE REPLACE(TD.DESCRIPTION, 'OPERATIONS - ', '') IN (@PARM_BU)
GROUP BY X.ORG2_ID
		, X.ORG2_NAME
		, X.ORG9_ID
		, X.BU_ID
		, X.BU_NAME
		, X.ORG9_NAME
		, X.EMPLOYEE_ID
		, X.EID
		, X.LNF_NAME
		, X.Source_Type
		, X.TEST_DATE
		, TD.DESCRIPTION
ORDER BY ORG9_NAME
		, LNF_NAME