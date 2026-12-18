DECLARE @PARM_START	 DATETIME
DECLARE @PARM_STOP	 DATETIME

SET @PARM_START	= '1/1/2025'
SET @PARM_STOP	= '12/31/2025'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_NAVWOs'))
DROP TABLE #TBL_NAVWOs;

CREATE TABLE #TBL_NAVWOs
(
	WO_No					VARCHAR(20)
	, Customer_No			VARCHAR(30)
	, Customer_Name			VARCHAR(50)
	, Yr					INT
	, Month_No				INT
	, Month_Name			VARCHAR(30)
	, Service_Start_Date	DATETIME
	, Service_End_Date		DATETIME
	, Service_Type			VARCHAR(20)
	, OHS_Days				DEC(10,2)
)

IF OBJECT_ID('tempdb..#TBL_TESTS') IS NOT NULL
   DROP TABLE #TBL_TESTS

CREATE TABLE #TBL_TESTS
(
	TEST_TYPE		VARCHAR(25)
	, EMPLOYEE_ID	VARCHAR(25)
	, EVENT_ID		VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, TEST_DATE		DATETIME
	, TEST_TIME		DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_DOT'))
DROP TABLE #TBL_DOT;

CREATE TABLE #TBL_DOT
(
	ORG2_ID				VARCHAR(12)
	, ORG2_NAME			VARCHAR(50)
	, ORG9_ID			VARCHAR(12)
	, ORG9_NAME			VARCHAR(50)
	, RPT_CATEGORY_SORT	INT
	, RPT_CATEGORY		VARCHAR(20)
	, CATEGORY			VARCHAR(20)
	, WO_No				VARCHAR(20)
	, CT				INT
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID			VARCHAR(25)
	, RPT_CATEGORY_SORT	INT
	, RPT_CATEGORY		VARCHAR(25)
	, CATEGORY			VARCHAR(25)
	, EVENT_ID			VARCHAR(20)
)

INSERT INTO #TBL_NAVWOs
	SELECT	WOH.No_						AS WO_No
			, WOH.[Customer No_]		AS Customer_No
			, WOH.[Customer Name]		AS Customer_Name
			, D.CalendarYear			AS Yr
			, D.MonthNumberOfYear		AS Month_No
			, D.EnglishMonthName		AS Month_Name
			, WOH.[Service Start Date]	AS Service_Start_Date
			, WOH.[Service End Date]	AS Service_End_Date
			, WOH.service_type			AS Service_Type
			, OHS.WOL_OHS_Days			AS OHS_Days
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = WOH.[Service Start Date]
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
		INNER JOIN EXM_NAVISION.dbo.uv_WOL_OHS_Unit_Days OHS ON OHS.WO_No = WOH.No_
	WHERE C.[Company No_] = '100692'
		AND WOH.[Service Start Date] BETWEEN @PARM_START AND @PARM_STOP
		AND S.WO_Status NOT IN ('CANCELLED', 'LOST')
		AND WOH.service_type IN ('MMP', 'XRAY')

	--SELECT * FROM #TBL_NAVWOs

INSERT INTO #TBL_TESTS
	SELECT 	T.TEST_TYPE, T.EMPLOYEE_ID, T.EVENT_ID, T.BATCH_ID, T.TEST_DATE, T.TEST_TIME
	FROM
	(
		SELECT	'BLOODSAMPLE' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.BLOODSAMPLE X 
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	'CLEARANCE' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.EXM_Clearance X
			INNER JOIN dbo.BATCH B  ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'CVISIT' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.VISIT_DATE AS TEST_DATE, X.VISIT_TIME AS TEST_TIME
		FROM dbo.CVISIT X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'ECG' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.ECG X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'HEARING' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.HEARING X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'ILOX' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.ILOX X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'IMMUNIZATION' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.IMMUNIZATION_DATE AS TEST_DATE, CONVERT(TIME, X.IMMUNIZATION_DATE) AS TEST_TIME
		FROM dbo.IMMUNIZATION X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	'QUESTIONNAIRE' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.APPLY_DATE AS TEST_DATE, X.APPLY_TIME AS TEST_TIME
		FROM dbo.QUESTIONNAIRE X
			INNER JOIN dbo.BATCH B  ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	'RESPFIT' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.START_DATE AS TEST_DATE, X.START_TIME AS TEST_TIME
		FROM dbo.RESPFIT X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'SPIROMETRY' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.SPIROMETRY X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'URINESAMPLE' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.URINESAMPLE X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'VISION' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.VISION X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
					
		UNION ALL
		SELECT	'XRAY' AS TEST_TYPE, X.EMPLOYEE_ID, COALESCE(WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, X.BATCH_ID, X.TEST_DATE, X.TEST_TIME
		FROM dbo.XRAY X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	) T
		INNER JOIN #TBL_NAVWOs WO ON WO.WO_No = T.EVENT_ID

--SELECT * FROM #TBL_TESTS

INSERT INTO #TBL_FINAL
	SELECT	EMPLOYEE_ID			
			, RPT_CATEGORY_SORT	
			, RPT_CATEGORY		
			, CATEGORY			
			, EVENT_ID
	FROM
	(
		--=============================================================================================================================
		-- BLOODSAMPLE
		--=============================================================================================================================
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 3 AS RPT_CATEGORY_SORT
				, 'Blood' AS RPT_CATEGORY
				, CASE WHEN BT.TEST_ID IN (1560, 6056) THEN 'Lead' ELSE COALESCE(LT.Text2, BT.TEST_NAME, 'Chemistry') END AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T 
			INNER JOIN dbo.BLOODSAMPLE BS 
				INNER JOIN dbo.BLOODRESULT BR
					INNER JOIN dbo.BLOODTEST BT 
						INNER JOIN dbo.EXM_LanguageTranslations LT ON LT.Table_Name = 'BLOODTEST_CATEGORY'
																AND LT.Key1 = BT.TEST_ID
						ON BT.TEST_ID = BR.TEST_ID
					ON BR.EMPLOYEE_ID = BS.EMPLOYEE_ID
					AND BR.TEST_DATE = BS.TEST_DATE
				ON BS.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND BS.TEST_DATE = T.TEST_DATE
				AND BS.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'BLOODSAMPLE'
			AND LT.Text2 IN ('Chemistry', 'Hemaglobin A1C', 'Lead', 'Zinc Protoporphyrin')
				-- Hemoglobin A1C 2198, 6076
				-- Total Lipids 2162
				-- Differential control 1604
				-- Blood Lead 1550, 3010, 6030
				-- Zinc Protoporphyrin 1560, 6056					

		--=============================================================================================================================
		-- CLEARANCE
		--=============================================================================================================================
		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID
				, 7 AS RPT_CATEGORY_SORT
				, 'Clearance' AS RPT_CATEGORY
				, CASE WHEN B.DESCRIPTION = 'PRE-CLEARANCE' THEN 'Pre-Clearance' 
					WHEN EO1.use_owner = 0 THEN 'Resp-Paper'
					WHEN EO1.use_owner = 1 THEN 'Resp-Online' 
					WHEN EO.DESCRIPTION = 'Hexavalent Chromium' THEN 'Hex'
					WHEN EO.DESCRIPTION = 'Emergency Response' THEN 'ERT'
					ELSE CONVERT(VARCHAR(25), EO.DESCRIPTION) END AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.EXM_CLEARANCE C
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID 
				INNER JOIN dbo.EXM_Options EO ON EO.option_id = CONVERT(VARCHAR(20), C.Review_Category_ID)
											AND EO.option_type = 'MED_RVW_CATEGORIES'
				LEFT OUTER JOIN dbo.EXM_Options EO1 ON EO1.option_id = CONVERT(VARCHAR(20), c.Questionnaire_ID)
												AND EO1.option_type = 'CLEAR_QUESTIONNAIRE'
					ON C.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND C.TEST_DATE = T.TEST_DATE
					AND C.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'CLEARANCE'

		--=============================================================================================================================
		-- CVISIT
		--=============================================================================================================================
		-- Anthropometry
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, 'Anthropometry' AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN  dbo.CVISIT CV ON CV.EMPLOYEE_ID = T.EMPLOYEE_ID
									AND CV.VISIT_DATE = T.TEST_DATE
									AND CV.VISIT_TIME = T.TEST_TIME
		WHERE TEST_TYPE = 'CVISIT'
			AND (CV.HEIGHT IS NOT NULL OR CV.WEIGHT IS NOT NULL)

		-- Blood Pressure
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, 'Blood Pressure' AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.EXM_CVisit CV ON CV.EMPLOYEE_ID = T.EMPLOYEE_ID
										AND CV.VISIT_DATE = T.TEST_DATE
										AND CV.VISIT_TIME = T.TEST_TIME
		WHERE TEST_TYPE = 'CVISIT'
			AND CV.Systolic_Calculated IS NOT NULL

		-- CVitals
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, 'Vitals' AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.EXM_CVisit CV ON CV.EMPLOYEE_ID = T.EMPLOYEE_ID
										AND CV.VISIT_DATE = T.TEST_DATE
										AND CV.VISIT_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'CVISIT'
			AND CV.Pulse_Calculated IS NOT NULL

		--=============================================================================================================================
		-- Immunizations Administered
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, REPLACE(EO.description, ' Administered', '') AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.CVisit CV 
				INNER JOIN dbo.EXM_OptionsXref EX ON EX.EMPLOYEE_ID = CV.EMPLOYEE_ID
					INNER JOIN dbo.EXM_Options EO ON EO.option_type = EX.option_type
												AND EO.option_id = EX.option_id
												AND EO.option_type IN ('QCS')
									AND EX.TEST_DATE = CV.VISIT_DATE
									AND EX.TEST_TIME = CV.VISIT_TIME
									AND EX.option_type = 'QCS'
									AND EX.option_id IN ('1300', '1301', '1302', '1303', '1304')

					ON CV.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND CV.VISIT_DATE = T.TEST_DATE
					AND CV.VISIT_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'CVISIT'

		--=============================================================================================================================
		-- ECG
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, 'ECG' AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.ECG X 
				LEFT OUTER JOIN dbo.EXM_OptionsXref EX ON EX.EMPLOYEE_ID = X.EMPLOYEE_ID
												AND EX.TEST_DATE = X.TEST_DATE
												AND EX.TEST_TIME = X.TEST_TIME
												AND EX.table_ref = 'ECG'
												AND EX.option_type = 'QCS'
						ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
						AND X.TEST_DATE = T.TEST_DATE
						AND X.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'ECG'
			AND (EX.option_id NOT IN ('1107', '1254', '1150') OR EX.EMPLOYEE_ID IS NULL)
			-- 1107 = Test not performed; 1254 = Test declined by participant; 1150 = Equipment Malfunction; No reportable results

		--=============================================================================================================================
		-- ILOX
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, 'ILO X-Ray' + CASE WHEN EX.EMPLOYEE_ID IS NOT NULL THEN ' (TNP)' ELSE '' END CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.ILOX X
				LEFT OUTER JOIN dbo.EXM_OptionsXref EX ON EX.EMPLOYEE_ID = X.EMPLOYEE_ID
								AND EX.TEST_DATE = X.TEST_DATE
								AND EX.TEST_TIME = X.TEST_TIME
								AND EX.table_ref = 'ILOX'
								AND ((EX.option_type IN ('ILO_FIND') AND EX.option_id IN ('993', '995'))
									OR (EX.option_type IN ('QCS') AND EX.option_id IN ('1107', '1182', '1202', '1248', '1254')))
				ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND X.TEST_DATE = T.TEST_DATE
				AND X.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'ILOX'
			AND EX.EMPLOYEE_ID IS NULL

		--=============================================================================================================================
		-- IMMUNIZATION
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, EX.DESCRIPTION AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.IMMUNIZATION X
				LEFT OUTER JOIN dbo.EXM_IMMUNIZATIONLOT EX ON EX.IMMUNIZATION_ID = X.IMMUNIZATION_ID
				ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND X.IMMUNIZATION_DATE = T.TEST_DATE
		WHERE T.TEST_TYPE = 'IMMUNIZATION'

		--=============================================================================================================================
		-- HEARING
		--=============================================================================================================================
		UNION ALL
		SELECT	EMPLOYEE_ID
			, 1 AS RPT_CATEGORY_SORT
			, 'General' AS RPT_CATEGORY
			, 'Audio' AS CATEGORY
			, EVENT_ID
		FROM #TBL_TESTS 
		WHERE TEST_TYPE = 'HEARING'

		--=============================================================================================================================
		-- QUESTIONNAIRE
		--=============================================================================================================================
		UNION ALL
		SELECT	T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, CASE	WHEN CHARINDEX('AUDIO', Q.QUESTIONNAIRE_ID) > 0 THEN 'Quest (Audio)'
						WHEN CHARINDEX('RESPCLR', Q.QUESTIONNAIRE_ID) > 0 THEN
							CASE WHEN EO.use_owner = 0 THEN 'Quest (RCLR Paper)'
								 WHEN EO.use_owner = 1 THEN 'Quest (RCLR On-line)' END
						ELSE 'Questionnaire' END AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN  dbo.QUESTIONNAIRE Q ON Q.EMPLOYEE_ID = T.EMPLOYEE_ID
									AND Q.APPLY_DATE = T.TEST_DATE
									AND Q.APPLY_TIME = T.TEST_TIME
				LEFT OUTER JOIN dbo.EXM_Options EO ON EO.option_id = CONVERT(VARCHAR(20), Q.Questionnaire_ID)
												AND EO.option_type = 'CLEAR_QUESTIONNAIRE'
		WHERE TEST_TYPE = 'QUESTIONNAIRE'

		--=============================================================================================================================
		-- RESPFIT
		--=============================================================================================================================
		UNION ALL
		SELECT	T.EMPLOYEE_ID
			, 8 AS RPT_CATEGORY_SORT
			, 'RespFit' AS RPT_CATEGORY
			, CASE	 WHEN CHARINDEX('QNFT', X.TEST_TYPE) > 0 THEN 'Quantitative'
				WHEN CHARINDEX('QLFT', X.TEST_TYPE) > 0 THEN 'Qualitative' END AS CATEGORY
			, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.RESPFIT X
				LEFT OUTER JOIN dbo.EXM_OptionsXref EX 
					INNER JOIN dbo.EXM_Options EO ON EO.option_type = EX.option_type
												AND EO.option_id = EX.option_id
												AND EO.option_type IN ('QCS', 'QCS_FIT')
										ON EX.EMPLOYEE_ID = X.EMPLOYEE_ID
											AND EX.TEST_DATE = X.START_DATE
											AND EX.TEST_TIME = X.START_TIME
											AND EX.table_ref = 'RESPFIT'
							ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
								AND X.START_DATE = T.TEST_DATE
								AND X.START_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'RESPFIT'
			AND (CHARINDEX('QNFT', X.TEST_TYPE) > 0 OR CHARINDEX('QLFT', X.TEST_TYPE) > 0)
			AND (EO.use_owner = 1 -- Field used to determine which QCS codes to print for RESPFIT
				OR EX.EMPLOYEE_ID IS NULL)

		--=============================================================================================================================
		-- SPIROMETRY
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, 'Spirometry' AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.SPIROMETRY X
				LEFT OUTER JOIN dbo.EXM_OptionsXref EX 
					INNER JOIN dbo.EXM_Options EO ON EO.option_type = EX.option_type
												AND EO.option_id = EX.option_id
												AND EO.option_type IN ('QCS', 'QCS_PFT')
								ON EX.EMPLOYEE_ID = X.EMPLOYEE_ID
								AND EX.TEST_DATE = X.TEST_DATE
								AND EX.TEST_TIME = X.TEST_TIME
								AND EX.table_ref = 'SPIROMETRY'
					ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
						AND X.TEST_DATE = T.TEST_DATE
						AND X.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'SPIROMETRY'
			AND (EO.use_owner = 1 -- Field used to determine which QCS codes to print for RESPFIT
				OR EX.EMPLOYEE_ID IS NULL) 

		--=============================================================================================================================
		-- URINESAMPLE
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, COALESCE(CONVERT(INT, LEFT(LT.Text1, 1)), 3) AS RPT_CATEGORY_SORT
				, COALESCE(RIGHT(LT.Text1, LEN(LT.Text1) - 2), 'Urinalysis') AS RPT_CATEGORY
				, COALESCE(LT.Text2, UT.TEST_NAME) AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.URINESAMPLE US
				INNER JOIN dbo.URINERESULT UR 
					INNER JOIN dbo.URINETEST UT 
						INNER JOIN dbo.EXM_LanguageTranslations LT ON LT.Table_Name = 'URINETEST_CATEGORY'				
																AND LT.Key1 = UT.TEST_ID
							ON UT.TEST_ID = UR.TEST_ID
						ON UR.EMPLOYEE_ID = US.EMPLOYEE_ID
						AND UR.TEST_DATE = US.TEST_DATE
						AND UR.TEST_TIME = US.TEST_TIME
				ON US.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND US.TEST_DATE = T.TEST_DATE
				AND US.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'URINESAMPLE'

		--=============================================================================================================================
		-- VISION
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 2 AS RPT_CATEGORY_SORT
				, 'Vision' AS RPT_CATEGORY
				, 'Vision' AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.VISION X
				LEFT OUTER JOIN dbo.EXM_OptionsXref EX 
					INNER JOIN dbo.EXM_Options EO ON EO.option_type = EX.option_type
												AND EO.option_id = EX.option_id
												AND EO.option_type IN ('QCS', 'QCS_VISION')
							ON EX.EMPLOYEE_ID = X.EMPLOYEE_ID
							AND EX.TEST_DATE = X.TEST_DATE
							AND EX.TEST_TIME = X.TEST_TIME
							AND EX.table_ref = 'VISION'
					ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND X.TEST_DATE = T.TEST_DATE
					AND X.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'VISION'
			AND ((EO.use_owner = 1 OR (EO.use_owner = 0 AND EX.other_key2 IS NOT NULL)) -- Field used to determine which QCS codes to print for RESPFIT
				OR EX.EMPLOYEE_ID IS NULL)
		--=============================================================================================================================
		-- XRAY
		--=============================================================================================================================
		UNION ALL
		SELECT	DISTINCT T.EMPLOYEE_ID
				, 1 AS RPT_CATEGORY_SORT
				, 'General' AS RPT_CATEGORY
				, 'Chest X-Ray' AS CATEGORY
				, T.EVENT_ID
		FROM #TBL_TESTS T
			INNER JOIN dbo.XRAY X
				LEFT OUTER JOIN dbo.EXM_OptionsXref EX ON EX.EMPLOYEE_ID = X.EMPLOYEE_ID
												AND EX.TEST_DATE = X.TEST_DATE
												AND EX.TEST_TIME = X.TEST_TIME
												AND EX.table_ref = 'XRAY'
												AND EX.option_type = 'QCS'
					ON X.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND X.TEST_DATE = T.TEST_DATE
					AND X.TEST_TIME = T.TEST_TIME
		WHERE T.TEST_TYPE = 'XRAY'
			AND (EX.option_id NOT IN ('1107', '1254') OR EX.EMPLOYEE_ID IS NULL)
			-- 1107 = Test not performed; 1254 = Test declined by participant
	) X

			SELECT	WO.Month_No
					, WO.Month_Name
					, WO.WO_No
					, T.RPT_CATEGORY_SORT
					, T.RPT_CATEGORY
					, T.CATEGORY
					, T.EMPLOYEE_ID
					, NULL AS DOT
			FROM #TBL_FINAL T
				INNER JOIN #TBL_NAVWOs WO ON WO.WO_No = T.EVENT_ID

			UNION ALL
			SELECT	WO.Month_No
					, WO.Month_Name
					, WO.WO_No
					, 7 AS RPT_CATEGORY_SORT
					, 'Clearance' AS RPT_CATEGORY
					, 'DOT' AS CATEGORY
					, NULL AS EMPLOYEE_ID
					, SUM(COALESCE(B.DOT_Clearances_Performed, 0)) AS DOT
			FROM dbo.BATCH B
				INNER JOIN #TBL_NAVWOs WO ON WO.WO_No = B.WO_No
			GROUP BY WO.Month_No
					, WO.Month_Name
					, WO.WO_No

/*
DECLARE @cols NVARCHAR(MAX);
DECLARE @sql  NVARCHAR(MAX);

-- Build column list
SELECT @cols = STUFF((
    SELECT
           ',' + QUOTENAME(
                CONVERT(VARCHAR(5), RPT_CATEGORY_SORT)
                + RPT_CATEGORY
                + CHAR(10)
                + CATEGORY
           )
    FROM
	(
        SELECT DISTINCT
               RPT_CATEGORY_SORT
               , RPT_CATEGORY
               , CATEGORY
        FROM #TBL_FINAL
    ) d
    ORDER BY RPT_CATEGORY_SORT, RPT_CATEGORY, CATEGORY
    FOR XML PATH(''), TYPE
).value('.', 'NVARCHAR(MAX)'), 1, 1, '');

-- Build pivot query
SET @sql = '
SELECT Month_No, Month_Name, ' + @cols + '
INTO ##PivotResults
FROM
(
    SELECT	WO.Month_No
			, WO.Month_Name
			, CONVERT(VARCHAR(5), T.RPT_CATEGORY_SORT) + T.RPT_CATEGORY + CHAR(10) + T.CATEGORY AS ColName
			, COUNT(EMPLOYEE_ID) AS Val
    FROM #TBL_FINAL T
		INNER JOIN #TBL_NAVWOs WO ON WO.WO_No = T.EVENT_ID
	GROUP BY WO.Month_No
			, WO.Month_Name
			, CONVERT(VARCHAR(5), T.RPT_CATEGORY_SORT) + T.RPT_CATEGORY + CHAR(10) + T.CATEGORY
) src
PIVOT
(
    SUM(Val) FOR ColName IN (' + @cols + ')
) p
ORDER BY Month_No'

EXEC sys.sp_executesql @sql


--SELECT * FROM ##PivotResults;

SELECT	X.Month_No
		, X.Month_Name
		, X.Location_CT
		, X.Employee_CT
		, P.*
		, DOT.CT AS '7Clearance DOT'
		--, P.[1General Anthropometry]
		--, P.[1General Audio]
		--, P.[1General Blood Pressure]
		--, P.[1General ECG]
		--, P.[1General ILO X-Ray (TNP)]
		--, P.[1General ILO X-Ray]
		--, P.[1General Quest (Audio)]
		--, P.[1General Quest (RCLR Paper)]
		--, P.[1General Spirometry]
		--, P.[1General Vitals]
		--, P.[2Vision Vision]
		--, P.[3Blood Chemistry]
		--, P.[3Blood Differentials]
		--, P.[3Blood Hemaglobin A1C]
		--, P.[3Blood Hematology]
		--, P.[4Blood Metals Lead]
		--, P.[4Blood Metals Zinc Protoporphyrin]
		--, P.[5Urinalysis Dip]
		--, P.[5Urinalysis Laboratory Testing]
		--, P.[7Clearance Asbestos]
		--, P.[7Clearance ERT]
		--, P.[7Clearance Hex]
		--, P.[7Clearance Resp-Online]
		--, P.[7Clearance Resp-Other]
		--, P.[7Clearance Resp-Paper]
		--, P.[7Clearance Silica]
		--, P.[8RespFit Quantitative]
FROM 
(
	SELECT	WO.Month_No
			, WO.Month_Name
			, COUNT(DISTINCT WO.Customer_No) AS Location_CT
			, COUNT(DISTINCT T.EMPLOYEE_ID) AS Employee_CT
	FROM #TBL_FINAL T
		INNER JOIN #TBL_NAVWOs WO ON WO.WO_No = T.EVENT_ID
	GROUP BY WO.Month_No
			, WO.Month_Name
) X
	INNER JOIN ##PivotResults P ON P.Month_No = X.Month_No
	LEFT OUTER JOIN
		(
			SELECT	WO.Month_No
					, SUM(B.DOT_Clearances_Performed) AS CT
			FROM dbo.BATCH B
				INNER JOIN #TBL_NAVWOs WO ON WO.WO_No = B.WO_No
			GROUP BY WO.Month_No
		) DOT ON DOT.Month_No = X.Month_No

ORDER BY X.Month_No

SELECT DISTINCT '[' + CONVERT(VARCHAR(5), T.RPT_CATEGORY_SORT) + T.RPT_CATEGORY + CHAR(10) + T.CATEGORY + ']' AS ColName
    FROM #TBL_FINAL T
ORDER BY '[' + CONVERT(VARCHAR(5), T.RPT_CATEGORY_SORT) + T.RPT_CATEGORY + CHAR(10) + T.CATEGORY + ']'
--DROP TABLE ##PivotResults;
*/