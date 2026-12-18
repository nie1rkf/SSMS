DECLARE @PARM_CLIENTID VARCHAR(12);
SET @PARM_CLIENTID = '112936';

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_1Source'))
DROP TABLE #TBL_1Source;

CREATE TABLE #TBL_1Source
(
	ORG2_ID		VARCHAR(12)
	, ORG2_NAME	VARCHAR(50)
	, ORG9_ID	VARCHAR(12) COLLATE Latin1_General_100_CI_AS
	, ORG9_NAME	VARCHAR(50)
	, ApptDate	DATETIME
	, Tests		VARCHAR(800)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_OnSite'))
DROP TABLE #TBL_OnSite;

CREATE TABLE #TBL_OnSite
(
	WO_No		VARCHAR(20)
	, ORG2_ID	VARCHAR(12)
	, ORG2_NAME	VARCHAR(50)
	, ORG9_ID	VARCHAR(12) COLLATE Latin1_General_100_CI_AS
	, ORG9_NAME	VARCHAR(50)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, WO_Status	VARCHAR(20)
	, Tests		VARCHAR(800)
)

DECLARE @1CompanyId INT;
SET @1CompanyId = (SELECT Id FROM [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.[dbo].[Customers] WHERE XM_ID = @PARM_CLIENTID);

;WITH src AS
(
    SELECT DISTINCT
          C.COMPANY			AS ORG2_ID
        , C.COMPANY_NAME    AS ORG2_NAME
        , C.ORG_ID			AS ORG9_ID
        , C.ORG_NAME		AS ORG9_NAME
        , CONVERT(DATETIME, CONVERT(DATE, appt.Date)) AS ApptDate
		, od.Sku
        , CASE WHEN od.Sku LIKE '%Audio%' THEN 'Audio' ELSE '' END
			+ CASE WHEN od.Sku = 'Chest X-Ray - 2 View (B Reading)' THEN 'ILOX' ELSE '' END
			+ CASE WHEN LEFT(od.Sku, 9) = 'Clearance' THEN 'Clear' ELSE '' END
			+ CASE WHEN od.Sku = 'EKG' THEN 'ECG' ELSE '' END
			+ CASE WHEN od.Sku = 'Physical - Environmental (Medical History w. Head to Toe Skin Exam)' THEN 'Vitals' ELSE '' END
			+ CASE WHEN od.Sku LIKE '%Pulmonary Function%' THEN 'PFT' ELSE '' END
			+ CASE WHEN od.Sku LIKE 'Respirator%' THEN 'Resp' ELSE '' END
			+ CASE WHEN od.Sku LIKE '%Urine%' THEN 'Urine' ELSE '' END
            + CASE WHEN od.Sku IN ('Venipuncture', 'Lead/ZPP') OR od.Sku like '%Blood%' THEN 'Blood' ELSE '' END
            + CASE WHEN od.Sku LIKE '%Vision%' THEN 'Vision' ELSE '' END
            + CASE WHEN od.Sku LIKE 'HIPAA%' THEN 'HIPAA' ELSE '' END
            + CASE WHEN od.Sku LIKE '%DOT%' AND od.Sku NOT LIKE '%Non-DOT%' THEN 'DOT' ELSE '' END AS Tests
    FROM dbo.EXM_ORGINFO C
		INNER JOIN dbo.PERSONNEL P ON P.ORG9_ID = C.ORG_ID
		INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.Employees e ON e.XM_ID = P.EMPLOYEE_ID
        INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.Appointments appt
            INNER JOIN [EXAM-PROD-SQL\BEAGLE].SourceLinkDb.dbo.OrderDetails od ON od.OrderId = appt.ContextId
                                                                              AND od.ComponentId NOT IN (72970)
            ON appt.AttendeeId = e.Id
    WHERE 1=1
		AND C.INACTIVE = 0
		--AND c.Id = @1CompanyId
		AND appt.Date >= GETDATE()
)

INSERT INTO #TBL_1Source
	SELECT  s.ORG2_ID
			, s.ORG2_NAME
			, s.ORG9_ID
			, s.ORG9_NAME
			, s.ApptDate
			, STUFF((SELECT '|' + s2.Tests
					FROM src s2
					WHERE s2.ORG2_ID = s.ORG2_ID
						AND s2.ORG9_ID = s.ORG9_ID
						AND s2.ApptDate = s.ApptDate 
						AND s2.Tests <> ''
					ORDER BY s2.Tests
					FOR XML PATH('')),1,1,'') AS Tests
	FROM src s
	WHERE s.Tests <> ''
	GROUP BY s.ORG2_ID
			, s.ORG2_NAME
			, s.ORG9_ID
			, s.ORG9_NAME
			, s.ApptDate;

--SELECT * 
--FROM #TBL_1Source

;WITH OnSite
AS
(
	SELECT	WOH.No_ AS WO_No
			, C.[Company No_]	AS ORG2_ID
			, C.[Company Name]	AS ORG2_NAME
			, WOH.[Customer No_] AS ORG9_ID
			, WOH.[Customer Name] AS ORG9_NAME
			, WOH.[Service Start Date] AS Service_Start_Date
			, WOH.[Service End Date] AS Service_End_Date
			, s.WO_Status
			, T1.Tests
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]	
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN
			(
				SELECT DISTINCT ORG9_ID
				FROM #TBL_1Source
			) O ON O.ORG9_ID = WOH.[Customer No_]
				-- Add Test Categories
		INNER JOIN
			(
				SELECT	DISTINCT WO_No
						, CASE Tests
							WHEN 'HEARING'		THEN 'Audio'
							WHEN 'BLOODRESULT'	THEN 'Blood' 
							WHEN 'CVISIT'		THEN 'Vital' 
							WHEN 'EXM_Clearance' THEN 'Clear' 
							WHEN 'ECG'			THEN 'ECG'
							WHEN 'SPIROMETRY'	THEN 'PFT' 
							WHEN 'RESPFIT'		THEN 'RespFit' 
							WHEN 'URINERESULT'	THEN 'Urine'
							WHEN 'VISION'		THEN 'Vision'
							ELSE Tests END AS Tests
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Tests
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.Type IN ('PANEL')
						AND T.dp_table NOT IN ('', 'QUESTIONNAIRE')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS Tests
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.Type IN ('TEST')
						AND T.dp_table NOT IN ('', 'QUESTIONNAIRE')
				) A
			) T1 ON T1.WO_No = WOH.No_
	WHERE WOH.[Service Start Date] >= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND WOH.service_type IN ('AUDIO', 'AUDIO NT', 'SSO', 'MMP', 'XRAY')
) 

--SELECT * FROM OnSite

INSERT INTO #TBL_OnSite
	SELECT	 WO_No
			, ORG2_ID
			, ORG2_NAME
			, ORG9_ID
			, ORG9_NAME
			, Service_Start_Date
			, Service_End_Date
			, WO_Status
			, STUFF((SELECT DISTINCT '|' + s2.Tests
					FROM OnSite s2
					WHERE s2.ORG2_ID = s.ORG2_ID
						AND s2.ORG9_ID = s.ORG9_ID
						AND s2.WO_No = s.WO_No 
					--ORDER BY s2.Tests
					FOR XML PATH('')),1,1,'') AS Tests
	FROM OnSite S

SELECT	DISTINCT T.ORG2_ID		AS Company_No
		, T.ORG2_NAME	AS Company_Name
		, T.ORG9_ID		AS Customer_No
		, T.ORG9_NAME	AS Customer_Name
		, T.ApptDate	AS CS_ApptDate
		, T.Tests		AS CS_Tests		
		, S.WO_No		AS NAV_WO
		, S.Service_Start_Date	AS NAV_Date
		, S.WO_Status	AS NAV_Status
		, S.Tests		AS NAV_Tests
FROM #TBL_1Source T
	LEFT OUTER JOIN #TBL_OnSite S ON S.ORG9_ID = T.ORG9_ID
