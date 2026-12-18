
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SOURCETYPE	VARCHAR(20)

SET @PARM_CLIENTID	= '112936'
--SET @PARM_CLIENTID	= '102457'
SET @PARM_START		= '1/1/2025'
SET @PARM_STOP		= '12/31/2025'

DECLARE @1CompanyId			INT
SET @1CompanyId = (SELECT Id FROM SourceLink.SourceLinkDb.[dbo].[Customers] WHERE XM_ID = @PARM_CLIENTID)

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
	, Audio			VARCHAR(5)
	, ILOX			VARCHAR(5)
	, CLR			VARCHAR(5)
	, Vitals		VARCHAR(5)
	, Spiro			VARCHAR(5)
	, Resp			VARCHAR(5)
	, Urine			VARCHAR(5)
	, Blood			VARCHAR(5)
	, Vision		VARCHAR(5)
	, EmployeeSummary VARCHAR(5)
	, EmployerSummary VARCHAR(5)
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
			, CASE WHEN od.Sku = 'Audiogram' THEN 'CS' ELSE '' END AS Audio
			, CASE WHEN od.Sku = 'Chest X-Ray - 2 View (B Reading)' THEN 'CS' ELSE '' END AS ILOX
			, CASE WHEN od.Sku = 'Clearance - Respirator Online Questionnaire' OR od.Sku = 'Clearance: Silica, Clinic' THEN 'CS' ELSE '' END AS CLR
			, CASE WHEN od.Sku = 'Physical - Environmental (Medical History w. Head to Toe Skin Exam)' THEN 'CS' ELSE '' END AS Vitals
			, CASE WHEN od.Sku = 'Pulmonary Function Test (Silica - NIOSH Certified Tech)' THEN 'CS' ELSE '' END AS Spiro
			, CASE WHEN od.Sku = 'Respirator Clearance' THEN 'CS' ELSE '' END AS Resp
			, CASE WHEN od.Sku = 'Urine Non-DOT 9 Panel Drug Screen (1Source Acct)' OR od.Sku = 'Urine Non-DOT Drug Screen (1Source Acct) - DOT Mirror (-THC) Panel'
				OR od.Sku = 'Urine Non-DOT Drug Screen (1Source Acct) - DOT Mirror Panel' THEN 'CS' ELSE '' END AS Urine
			, CASE WHEN od.Sku = 'Venipuncture' THEN 'CS' ELSE '' END AS Blood
			, CASE WHEN od.Sku = 'Vision Exam - Basic' THEN 'CS' ELSE '' END AS Vision
			, CASE WHEN n.subject IS NOT NULL THEN 'CS' ELSE '' END	AS EmployeeSummary
			, CASE WHEN dt.Name IS NOT NULL THEN 'CS' ELSE '' END	AS EmployerSummary
	FROM SourceLink.SourceLinkDb.dbo.Appointments appt
		INNER JOIN SourceLink.SourceLinkDb.dbo.OrderDetails od ON od.OrderId = appt.ContextId
		INNER JOIN
			(
				SELECT	c.XM_ID			AS ORG2_ID
						, cl.XM_ID		AS ORG9_ID
						, e.Id			AS EmployeeID
						, e.XM_ID		AS XID
				FROM SourceLink.SourceLinkDb.[dbo].[Customers] c
					INNER JOIN SourceLink.SourceLinkDb.dbo.CustomerLocations cl 
							INNER JOIN SourceLink.SourceLinkDb.dbo.Items i ON i.Id = cl.Id
						ON cl.CompanyId = c.Id

					INNER JOIN SourceLink.SourceLinkDb.dbo.Employees e
							INNER JOIN SourceLink.SourceLinkDb.dbo.Items ei ON ei.Id = e.Id
							INNER JOIN SourceLink.SourceLinkDb.dbo.People p ON p.Id = e.Id
						 ON e.PrimaryLocationId = cl.Id
				WHERE c.Id = @1CompanyId
					AND i.Active = 1
					AND ei.Active = 1
					AND cl.Alias <> 'CREATED IN ERROR (USE)'
			) cd ON cd.EmployeeID = appt.AttendeeId
		LEFT OUTER JOIN SourceLink.SourceLinkDb.dbo.Notes n ON n.ContextId = appt.ContextId
														AND n.Subject LIKE '%Order Complete%'
		LEFT OUTER JOIN SourceLink.SourceLinkDb.dbo.Documents d
				INNER JOIN SourceLink.SourceLinkDb.dbo.DocumentTypes dt ON dt.Id = d.TypeId
																and dt.Name = 'Procedure Summary CCF2000 (Client)'
			 ON d.ContextId = appt.ContextId
	WHERE appt.Date BETWEEN @PARM_START AND @PARM_STOP
		AND appt.Status = 5 -- Completed

--============================================================================================================================================================
SELECT	ORG2_ID
		, ORG2_NAME
		, BU_ID
		, BU_NAME
		, ORG9_ID
		, ORG9_NAME
		, EMPLOYEE_ID
		, EID
		, LNF_NAME
		, Source_Type
		, TEST_DATE
		, MAX(BLOODSAMPLE)	AS BLOODSAMPLE
		, MAX(RESPCLR)		AS RESPCLR
		, MAX(SILICA)		AS SILICA
		, MAX(CVISIT)		AS CVISIT
		, MAX(ECG)			AS ECG
		, MAX(HEARING)		AS HEARING
		, MAX(ILOX)			AS ILOX
		, MAX(RESPFIT)		AS RESPFIT
		, MAX(SPIROMETRY)	AS SPIROMETRY
		, MAX(URINESAMPLE)	AS URINESAMPLE
		, MAX(VISION)		AS VISION
		, MAX(XRAY)			AS XRAY
		, MAX(VMC_2363)		AS VMC_2363
		, MAX(VMC_1957)		AS VMC_1957
		, MAX(EmployeeSummary) AS EmployeeSummary
		, MAX(EmployerSummary) AS EmployerSummary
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
			, CASE WHEN T.TEST_CATEGORY = 'BLOODSAMPLE'	THEN 'X' ELSE NULL END AS BLOODSAMPLE
			, CASE WHEN T.TEST_CATEGORY = 'RESPCLR'		THEN 'X' ELSE NULL END AS RESPCLR
			, CASE WHEN T.TEST_CATEGORY = 'SILICA'		THEN 'X' ELSE NULL END AS SILICA
			, CASE WHEN T.TEST_CATEGORY = 'CVISIT'		THEN 'X' ELSE NULL END AS CVISIT
			, CASE WHEN T.TEST_CATEGORY = 'ECG'			THEN 'X' ELSE NULL END AS ECG
			, CASE WHEN T.TEST_CATEGORY = 'HEARING'		THEN 'X' ELSE NULL END AS HEARING
			, CASE WHEN T.TEST_CATEGORY = 'ILOX'		THEN 'X' ELSE NULL END AS ILOX
			, CASE WHEN T.TEST_CATEGORY = 'RESPFIT'		THEN 'X' ELSE NULL END AS RESPFIT
			, CASE WHEN T.TEST_CATEGORY = 'SPIROMETRY'	THEN 'X' ELSE NULL END AS SPIROMETRY
			, CASE WHEN T.TEST_CATEGORY = 'URINESAMPLE'	THEN 'X' ELSE NULL END AS URINESAMPLE
			, CASE WHEN T.TEST_CATEGORY = 'VISION'		THEN 'X' ELSE NULL END AS VISION
			, CASE WHEN T.TEST_CATEGORY = 'XRAY'		THEN 'X' ELSE NULL END AS XRAY
			, CASE WHEN T.TEST_CATEGORY = 'VMC_2363'	THEN 'X' ELSE NULL END AS VMC_2363
			, CASE WHEN T.TEST_CATEGORY = 'VMC_1957'	THEN 'X' ELSE NULL END AS VMC_1957
			, NULL AS EmployeeSummary
			, NULL AS EmployerSummary
	FROM
	(
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'BLOODSAMPLE' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.BLOODSAMPLE X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'RESPCLR' AS TEST_CATEGORY, x.TEST_DATE, B.Source_Type
		FROM dbo.EXM_Clearance X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		WHERE Review_Category_ID = 2

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'SILICA' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type, Q.*
		FROM dbo.EXM_Clearance X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun Q ON Q.Event_ID = B.WO_No
												AND Q.Employee_ID = X.Employee_ID
												AND Q.Table_Ref = 'SilicaClearance'
		WHERE Review_Category_ID = 24
		AND X.ORG2_ID = '112936'
		AND X.TEST_DATE >= '1/1/2025'

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'CLEARANCE' AS TEST_CATEGORY, x.TEST_DATE, B.Source_Type
		FROM dbo.EXM_Clearance X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'CVISIT' AS TEST_CATEGORY, X.VISIT_DATE AS TEST_DATE, B.Source_Type
		FROM dbo.CVISIT X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'ECG' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.ECG X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'HEARING' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.HEARING X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'ILOX' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.ILOX X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'RESPFIT' AS TEST_CATEGORY, X.START_DATE AS TEST_DATE, B.Source_Type
		FROM dbo.RESPFIT X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'SPIROMETRY' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.SPIROMETRY X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'URINESAMPLE' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.URINESAMPLE X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'VISION' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.VISION X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID, 'XRAY' AS TEST_CATEGORY, X.TEST_DATE, B.Source_Type
		FROM dbo.XRAY X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	X.ORG2_ID, X.ORG9_ID, X.EMPLOYEE_ID
				, CASE	EO.option_id
						WHEN '1200' THEN 'VMC_2363'
						WHEN '1201' THEN 'VMC_1957' END AS TEST_CATEGORY
				, X.VISIT_DATE AS TEST_DATE, B.Source_Type
		FROM dbo.CVISIT X 
			INNER JOIN EXM_OptionsXref EO ON EO.EMPLOYEE_ID = X.EMPLOYEE_ID
										AND EO.TEST_DATE = X.VISIT_DATE
										AND EO.TEST_TIME = X.VISIT_TIME
										AND EO.option_type = 'QCS_CVISIT'
										AND EO.option_id IN ('1200', '1201')
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	) T
		INNER JOIN #TBL_ORG9 O ON O.ORG9_ID = T.ORG9_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
	WHERE T.ORG2_ID = @PARM_CLIENTID
		AND T.ORG9_ID IN (SELECT ORG9_ID FROM #TBL_ORG9)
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
			, NULLIF(T.Blood, '')	AS BLOODSAMPLE
			, NULLIF(T.CLR, '')		AS RESPCLR
			, NULL					AS SILICA
			, NULLIF(T.Vitals, '')	AS CVISIT
			, NULL					AS ECG
			, NULLIF(T.Audio, '')	AS HEARING
			, NULLIF(T.ILOX, '')	AS ILOX
			, NULLIF(T.Resp, '')	AS RESPFIT
			, NULLIF(T.Spiro, '')	AS SPIROMETRY
			, NULLIF(T.Urine, '')	AS URINESAMPLE
			, NULLIF(T.Vision, '')	AS VISION
			, NULL					AS XRAY
			, NULL					AS VMC_2363
			, NULL					AS VMC_1957
			, NULLIF(T.EmployeeSummary, '') AS EmployeeSummary
			, NULLIF(T.EmployerSummary, '') AS EmployerSummary
	FROM #TMP_1Source T
		INNER JOIN #TBL_ORG9 O ON O.ORG9_ID = T.ORG9_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.XID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
	WHERE (@PARM_SOURCETYPE = '1SOURCE' OR @PARM_SOURCETYPE IS NULL)
) X
--where HEARING = '1s'
GROUP BY ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, BU_ID
		, BU_NAME
		, ORG9_NAME
		, EMPLOYEE_ID
		, EID
		, LNF_NAME
		, Source_Type
		, TEST_DATE
ORDER BY ORG9_NAME
		, LNF_NAME
