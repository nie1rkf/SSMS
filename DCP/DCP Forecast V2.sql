DECLARE @PARM_STOP_INTERNAL DATETIME
DECLARE @DATE_INTERVAL		INT
DECLARE @PAID_BREAK			DEC(10,2)
DECLARE @ADMIN_RECORD		DEC(10,2)
DECLARE @ADMIN_MMP_RECORD	DEC(10,2)
DECLARE @ADMIN_ADP_RECORD	DEC(10,2)
DECLARE @ADMIN_MMP_WO		DEC(10,2)
DECLARE @ADMIN_ADP_WO		DEC(10,2)
DECLARE @BATCH_MMP_PREP		DEC(10,2)
DECLARE @BATCH_ENTITY		DEC(10,2)
DECLARE @KEY_BLOOD			DEC(10,2)
DECLARE @IMPORT_BLOOD		DEC(10,2)
DECLARE @KEY_CVISIT 		DEC(10,2)
DECLARE @IMPORT_CVISIT		DEC(10,2)
DECLARE @KEY_ECG			DEC(10,2)
DECLARE @IMPORT_ECG			DEC(10,2)
DECLARE @KEY_AUDIO			DEC(10,2)
DECLARE @IMPORT_AUDIO		DEC(10,2)
DECLARE @KEY_ILOX			DEC(10,2)
DECLARE @IMPORT_ILOX		DEC(10,2)
DECLARE @KEY_QUEST			DEC(10,2)
DECLARE @IMPORT_QUEST		DEC(10,2)
DECLARE @KEY_RESPFIT		DEC(10,2)
DECLARE @IMPORT_RESPFIT		DEC(10,2)
DECLARE @KEY_SPIRO			DEC(10,2)
DECLARE @IMPORT_SPIRO		DEC(10,2)
DECLARE @KEY_URINE			DEC(10,2)
DECLARE @IMPORT_URINE		DEC(10,2)
DECLARE @KEY_XRAY			DEC(10,2)
DECLARE @IMPORT_XRAY		DEC(10,2)
DECLARE @KEY_VISION			DEC(10,2)
DECLARE @IMPORT_VISION		DEC(10,2)
DECLARE @RESPCLR			DEC(10,2)
DECLARE @KEY_QCS_CODES		DEC(10,2)
DECLARE @KEY_PANELS			DEC(10,2)

--  All times in Minutes
SET @PAID_BREAK			= 0.00	-- Time for 2 paid breaks for each employee
SET @ADMIN_RECORD		= 1.00	-- Set time to update personnel record for each KEYED BATCH -- 11/1/2013
SET @ADMIN_MMP_RECORD	= (@ADMIN_RECORD * 2.00) -- 2.00 per Participant
SET @ADMIN_ADP_RECORD	= (@ADMIN_RECORD * 1.00) -- 1.00 per Participant
SET @ADMIN_MMP_WO		= 80.00	-- Run Rules (5.00) + Generate Reports (15.00) + Mailing (60.00) per MMP WO
SET @ADMIN_ADP_WO		= 15.00	-- Run Rules (5.00) + Generate Reports (10.00) per Audio WO
SET @BATCH_MMP_PREP		= 0.50	-- Time to alphabetize and sort per Test Record - MMP Only - Excluding Questionnaires (7/8/2016 - Per S. Few, takes 1.875 mins (30 mins / 16 tests))
SET @BATCH_ENTITY		= 2.00	-- Time for each Entity in a Batch
SET @KEY_BLOOD			= 0.50 	-- Key Per Record
SET @IMPORT_BLOOD		= 5.00	-- Import Per Batch
SET @KEY_CVISIT			= 0.50	-- Key Per Record	(7/8/2016 - Per S. Few, takes 0.8125 mins (13 mins / 16 tests))
SET @IMPORT_CVISIT		= 5.00	-- Import
SET @KEY_ECG			= 0.50	-- Key Per Record
SET @IMPORT_ECG			= 5.00	-- Import
SET @KEY_AUDIO			= 0.50	-- Key Per Record
SET @IMPORT_AUDIO		= 7.00	-- Import Per Batch
SET @KEY_ILOX			= 0.50	-- Key Per Record
SET @IMPORT_ILOX		= 5.00	-- Import
SET @KEY_QUEST			= 1.00	-- Key Per Record
SET @IMPORT_QUEST		= 10.00	-- Import Per Batch (MMP Only)
SET @KEY_RESPFIT		= 0.50	-- Key Per Record	(7/8/2016 - Per S. Few, takes 1.625 mins (26 mins / 16 tests))
SET @IMPORT_RESPFIT		= 7.00	-- Import Per Batch
SET @KEY_SPIRO			= 0.67	-- Key Per Record
SET @IMPORT_SPIRO		= 5.00	-- Import
SET @KEY_URINE			= 0.75	-- Key Per Record
SET @IMPORT_URINE		= 5.00	-- Import
SET @KEY_XRAY			= 0.50	-- Key Per Record
SET @IMPORT_XRAY		= 5.00	-- Import
SET @KEY_VISION			= 1.00	-- Key Per Record
SET @IMPORT_VISION		= 7.00	-- Import
SET @RESPCLR			= 0.67	-- Per Record
SET @KEY_QCS_CODES		= 0.50	-- Per Record
SET @KEY_PANELS			= 0.50	-- Per Record

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EntityID		INT
	, Yr			INT
	, Period		INT
	, WeekOf		DATETIME
	, Prod_Days		INT
	, WO_No			VARCHAR(20)
	, Batch_ID		VARCHAR(20)
	, TEST_Category	VARCHAR(20)
	, SOURCE		VARCHAR(20)
	, Service_Type	VARCHAR(20)
	, PARTICIPATES	INT
	, TESTS			INT
	, DCP_TIME		DEC(10,2)
	, BaseStateID	INT
	, BaseStateName	VARCHAR(100)
	, BS_Yr			INT
	, BS_Period		INT
	, BS_WeekOf		DATETIME
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	Yr				INT			
	, Period		INT
	, WeekOf		DATETIME
	, WeekOf_CT		INT
	, Prod_Days		INT
	, Service_Type	VARCHAR(20)
	, BaseStateID	INT
	, BaseStateName	VARCHAR(100)
	, BS_Yr			INT
	, BS_Period		INT
	, BS_WeekOf		DATETIME
	, WO_CT			INT
	, TOTAL_HRS		DEC(10,2)
	--, STAFFING_NEEDS	DEC(10,1)
)

INSERT INTO #TBL_TEMP
	SELECT	E.ID AS EntityID
			, D.AccountingPeriodYear AS Yr
			, D.AccountingPeriodNumber AS Period
			, D.WeekOf
			, P.Prod_Days
			, COALESCE(B.WO_No, 'B' + E.Batch_ID) AS WO_No
			, E.Batch_ID
			, E.Table_Ref AS TEST_Category
			, T.SOURCE
			, WOH.service_type AS Service_Type
			, COALESCE(T.PARTICIPATES, 0) AS PARTICIPATES
			, COALESCE(T.TESTS, 0) AS TESTS
			, COALESCE(T.DCP_TIME, 0) AS DCP_TIME
			, BS.BaseStateID
			, BS.BaseStateName
			, D1.AccountingPeriodYear AS BS_Yr
			, D1.AccountingPeriodNumber AS BS_Period
			, D1.WeekOf	AS BS_WeekOf
	FROM dbo.EXMFLW_Entities E
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = CONVERT(DATETIME, CONVERT(DATE, E.CreatedDateTime))
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D1 ON D1.FullDate = CONVERT(DATETIME, CONVERT(DATE, E.CurrentFlowStateDateTime))
		INNER JOIN
			(
				SELECT	WeekOf
						, 5 - SUM(MIS_Reports.dbo.uf_NAV_DateHoliday(FullDate, 0)) AS Prod_Days
				FROM MIS_Reports.dbo.Tableau_DimDate
				GROUP BY WeekOf
			) P ON P.WeekOf = D.WeekOf
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.Batch_ID
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
																	AND WOH.service_type NOT IN ('PROSVCS')
		LEFT OUTER JOIN 
			(	
				SELECT	WO_No
						, BATCH_ID
						, CurrentBaseStateID AS BaseStateID
						, BaseStateName
				FROM
				(	
					SELECT DISTINCT B.WO_No
							, B.BATCH_ID
							, E.CurrentBaseStateID
							, BS.Name AS BaseStateName
							, ROW_NUMBER() OVER (PARTITION BY B.WO_No, B.BATCH_ID ORDER BY BS.State_Comparison_Weight) AS ROWNO
					FROM DataPipe_PROD.dbo.BATCH B
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_Entities E ON E.Batch_ID = B.BATCH_ID
																	AND E.Table_Ref = 'BATCH'
						INNER JOIN DataPipe_PROD.dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
				) X
				WHERE ROWNO = 1
			) BS ON BS.WO_No = B.WO_No
				AND BS.BATCH_ID = B.BATCH_ID

		LEFT OUTER JOIN
			(
				-- Blood
				SELECT	'BLOODSAMPLE' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.Blood_Sample_Tests_Keyed, 0) > 0 OR B.Blood_Sample_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Blood_Sample_Tests_Imported, 0) > 0 OR B.Blood_Sample_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Blood_Sample_Tests_Keyed, 0) > 0 OR B.Blood_Sample_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_BLOOD
								WHEN COALESCE(B.Blood_Sample_Tests_Imported, 0) > 0 OR B.Blood_Sample_Date_Imported IS NOT NULL THEN @IMPORT_BLOOD END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.BLOODSAMPLE
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.Blood_Sample_Tests_Keyed, 0) > 0 OR COALESCE(B.Blood_Sample_Tests_Imported, 0) > 0 OR COALESCE(B.Blood_Sample_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Clinic Visit
				UNION ALL
				SELECT	'CVISIT' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.Clinic_Visit_Tests_Keyed, 0) > 0 OR B.Clinic_Visit_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Clinic_Visit_Tests_Imported, 0) > 0 OR B.Clinic_Visit_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Clinic_Visit_Tests_Keyed, 0) > 0 OR B.Clinic_Visit_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_CVISIT
								WHEN COALESCE(B.Clinic_Visit_Tests_Imported, 0) > 0 OR B.Clinic_Visit_Date_Imported IS NOT NULL THEN @IMPORT_CVISIT END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.CVISIT
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.Clinic_Visit_Tests_Keyed, 0) > 0 OR COALESCE(B.Clinic_Visit_Tests_Imported, 0) > 0 OR COALESCE(B.Clinic_Visit_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- ECG
				UNION ALL
				SELECT	'ECG' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.ECG_Tests_Keyed, 0) > 0 OR B.ECG_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.ECG_Tests_Imported, 0) > 0 OR B.ECG_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.ECG_Tests_Keyed, 0) > 0 OR B.ECG_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_ECG
								WHEN COALESCE(B.ECG_Tests_Imported, 0) > 0 OR B.ECG_Date_Imported IS NOT NULL THEN @IMPORT_ECG END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.ECG
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.ECG_Tests_Keyed, 0) > 0 OR COALESCE(B.ECG_Tests_Imported, 0) > 0 OR COALESCE(B.ECG_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0
		
				-- Hearing
				UNION ALL
				SELECT	'HEARING' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.Hearing_Tests_Keyed, 0) > 0 OR B.Hearing_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Hearing_Tests_Imported, 0) > 0 OR B.Hearing_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Hearing_Tests_Keyed, 0) > 0 OR B.Hearing_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_AUDIO
								WHEN COALESCE(B.Hearing_Tests_Imported, 0) > 0 OR B.Hearing_Date_Imported IS NOT NULL THEN @IMPORT_AUDIO END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.HEARING
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.Hearing_Tests_Keyed, 0) > 0 OR COALESCE(B.Hearing_Tests_Imported, 0) > 0 OR COALESCE(B.Hearing_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- ILOX
				UNION ALL
				SELECT	'ILOX' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.ILOX_Tests_Keyed, 0) > 0 OR B.ILOX_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.ILOX_Tests_Imported, 0) > 0 OR B.ILOX_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.ILOX_Tests_Keyed, 0) > 0 OR B.ILOX_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_ILOX
								WHEN COALESCE(B.ILOX_Tests_Imported, 0) > 0 OR B.ILOX_Date_Imported IS NOT NULL THEN @IMPORT_ILOX END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.ILOX
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.ILOX_Tests_Keyed, 0) > 0 OR COALESCE(B.ILOX_Tests_Imported, 0) > 0 OR COALESCE(B.ILOX_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Questionnaire
				UNION ALL
				SELECT	'QUESTIONNAIRE' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.Questionnaire_Tests_Keyed, 0) > 0 OR B.Questionnaire_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Questionnaire_Tests_Imported, 0) > 0 OR B.Questionnaire_Date_Imported IS NOT NULL THEN 'I' 
								ELSE 'K' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, COALESCE(CASE WHEN COALESCE(B.Questionnaire_Tests_Keyed, 0) > 0 OR B.Questionnaire_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_QUEST
										WHEN COALESCE(B.Questionnaire_Tests_Imported, 0) > 0 OR B.Questionnaire_Date_Imported IS NOT NULL THEN 0 END, 0) AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.QUESTIONNAIRE
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.Questionnaire_Tests_Keyed, 0) > 0 OR COALESCE(B.Questionnaire_Tests_Imported, 0) > 0 OR COALESCE(B.Questionnaire_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- RespFit
				UNION ALL
				SELECT	'RESPFIT' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.RespFit_Tests_Keyed, 0) > 0 OR B.RespFit_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.RespFit_Tests_Imported, 0) > 0 OR B.RespFit_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.RespFit_Tests_Keyed, 0) > 0 OR B.RespFit_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_RESPFIT
								WHEN COALESCE(B.RespFit_Tests_Imported, 0) > 0 OR B.RespFit_Date_Imported IS NOT NULL THEN @IMPORT_RESPFIT END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.RESPFIT
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.RespFit_Tests_Keyed, 0) > 0 OR COALESCE(B.RespFit_Tests_Imported, 0) > 0 OR COALESCE(B.RespFit_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Spirometry
				UNION ALL
				SELECT	'SPIROMETRY' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.Spirometry_Tests_Keyed, 0) > 0 OR B.Spirometry_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Spirometry_Tests_Imported, 0) > 0 OR B.Spirometry_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Spirometry_Tests_Keyed, 0) > 0 OR B.Spirometry_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_SPIRO
								WHEN COALESCE(B.Spirometry_Tests_Imported, 0) > 0 OR B.Spirometry_Date_Imported IS NOT NULL THEN @IMPORT_SPIRO END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.SPIROMETRY
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.Spirometry_Tests_Keyed, 0) > 0 OR COALESCE(B.Spirometry_Tests_Imported, 0) > 0 OR COALESCE(B.Spirometry_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Urine Sample
				UNION ALL
				SELECT	'URINESAMPLE' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.Urine_Sample_Tests_Keyed, 0) > 0 OR B.Urine_Sample_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Urine_Sample_Tests_Imported, 0) > 0 OR B.Urine_Sample_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Urine_Sample_Tests_Keyed, 0) > 0 OR B.Urine_Sample_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_URINE
								WHEN COALESCE(B.Urine_Sample_Tests_Imported, 0) > 0 OR B.Urine_Sample_Date_Imported IS NOT NULL THEN @IMPORT_URINE END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.URINESAMPLE
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.Urine_Sample_Tests_Keyed, 0) > 0 OR COALESCE(B.Urine_Sample_Tests_Imported, 0) > 0 OR COALESCE(B.Urine_Sample_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Vision
				UNION ALL
				SELECT	'VISION' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR B.Vision_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Vision_Tests_Imported, 0) > 0 OR B.Vision_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR B.Vision_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_VISION
								WHEN COALESCE(B.Vision_Tests_Imported, 0) > 0 OR B.Vision_Date_Imported IS NOT NULL THEN @IMPORT_VISION END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.VISION
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR COALESCE(B.Vision_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- XRay
				UNION ALL
				SELECT	'XRAY' AS TEST_CATEGORY
						, CASE WHEN COALESCE(B.XRay_Tests_Keyed, 0) > 0 OR B.XRay_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.XRay_Tests_Imported, 0) > 0 OR B.XRay_Date_Imported IS NOT NULL THEN 'I' END AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.XRay_Tests_Keyed, 0) > 0 OR B.XRay_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_XRAY
								WHEN COALESCE(B.XRay_Tests_Imported, 0) > 0 OR B.XRay_Date_Imported IS NOT NULL THEN @IMPORT_XRAY END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.XRAY
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(B.XRay_Tests_Keyed, 0) > 0 OR COALESCE(B.XRay_Tests_Imported, 0) > 0 OR COALESCE(B.XRay_Tests_Expected, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0

				-- EXM_Clearance
				UNION ALL
				SELECT	'EXM_CLEARANCE' AS TEST_CATEGORY
						, 'I' AS SOURCE
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, COALESCE(X.TEST_CT, 0) * @RESPCLR AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.EXM_Clearance
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE COALESCE(Resp_Clearance_Tests_Expected, 0) + COALESCE(Resp_Clearance_Tests_Keyed, 0) + COALESCE(Resp_Clearance_Tests_Imported, 0)
						+ COALESCE(Other_Clearance_Tests_Expected, 0) + COALESCE(Other_Clearance_Tests_Keyed, 0) + COALESCE(Other_Clearance_Tests_Imported, 0) > 0
					AND COALESCE(X.TEST_CT, 0) > 0
			) T ON T.BATCH_ID = E.Batch_ID
				AND T.TEST_CATEGORY = E.Table_Ref
	WHERE E.EntityTypeID <> 1
		AND D.AccountingPeriodYear = 2020
		--AND D.AccountingPeriodNumber IN (7, 8, 9, 10)

--SELECT * FROM #TBL_TEMP

	SELECT	D.AccountingPeriodYear AS Yr
			, D.AccountingPeriodNumber AS Period
			, D.WeekOf
			, P.Prod_Days
			, WOH.No_ AS WO_No
			, WOL.TEST_Category
			, 'I' AS SOURCE
			, WOH.service_type AS Service_Type
			, COALESCE(WOL.PARTICIPATES, 0) AS PARTICIPATES
			, COALESCE(WOL.PARTICIPATES, 0) AS TESTS
			--, COALESCE(T.DCP_TIME, 0) AS DCP_TIME
			, COALESCE(CASE WOL.TEST_Category
				WHEN 'BLOODRESULT'		THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_BLOOD
				WHEN 'CVISIT'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_CVISIT
				WHEN 'ECG'				THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_ECG
				WHEN 'HEARING'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_AUDIO
				WHEN 'ILOX'				THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_ILOX
				WHEN 'QUESTIONNAIRE'	THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_QUEST
				WHEN 'RESPFIT'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_RESPFIT
				WHEN 'SPIROMETRY'		THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_SPIRO
				WHEN 'URINERESULT'		THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_URINE
				WHEN 'VISION'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_VISION
				WHEN 'XRAY'				THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_XRAY
				END, 0) AS DCP_TIME
	--SELECT DISTINCT WOL.TEST_Category
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		INNER JOIN MIS_Reports.dbo.Tableau_DimDate D ON D.FullDate = S.Service_Date
		INNER JOIN
			(
				SELECT	WeekOf
						, 5 - SUM(MIS_Reports.dbo.uf_NAV_DateHoliday(FullDate, 0)) AS Prod_Days
				FROM MIS_Reports.dbo.Tableau_DimDate
				GROUP BY WeekOf
			) P ON P.WeekOf = D.WeekOf
		INNER JOIN
			(
				SELECT	WO_No
						, TEST_Category
						, SUM(PARTICIPATES) AS PARTICIPATES
				FROM
				(
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_Category
							, W.[No_ Scheduled] AS PARTICIPATES
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_
						INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no
					WHERE W.[No_ Scheduled] > 0 
						AND W.TYPE = 'PANEL'
						AND T.dp_table NOT IN ('')

					UNION ALL
					SELECT	W.[Work Order No_] AS WO_No
							, T.dp_table AS TEST_Category
							, W.[No_ Scheduled] AS PARTICIPATES
					FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W
						INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_
					WHERE W.[No_ Scheduled] > 0 
						AND W.TYPE = 'TEST'
						AND T.dp_table NOT IN ('')
				) A
				GROUP BY WO_No
						, TEST_CATEGORY
			) WOL ON WOL.WO_No = WOH.No_
	WHERE D.AccountingPeriodYear = 2020
		AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'OPEN', 'REQUESTED', 'VERBAL', 'CLOSED')
		AND WOH.service_type NOT IN ('PROSVCS')
		AND WOH.No_ NOT IN (SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)
		--and COALESCE(CASE WOL.TEST_Category
		--		WHEN 'BLOODRESULT'		THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_BLOOD
		--		WHEN 'CVISIT'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_CVISIT
		--		WHEN 'ECG'				THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_ECG
		--		WHEN 'HEARING'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_AUDIO
		--		WHEN 'ILOX'				THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_ILOX
		--		WHEN 'QUESTIONNAIRE'	THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_QUEST
		--		WHEN 'RESPFIT'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_RESPFIT
		--		WHEN 'SPIROMETRY'		THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_SPIRO
		--		WHEN 'URINERESULT'		THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_URINE
		--		WHEN 'VISION'			THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_VISION
		--		WHEN 'XRAY'				THEN COALESCE(WOL.PARTICIPATES, 0) * @IMPORT_XRAY
		--		END, 0) = 0

INSERT INTO #TBL_FINAL
	SELECT	Yr			
			, Period		
			, WeekOf
			, WeekOf_CT
			, Prod_Days
			, Service_Type
			, BaseStateID
			, BaseStateName
			, BS_Yr			
			, BS_Period		
			, BS_WeekOf			
			, COUNT(DISTINCT WO_No) AS WO_CT
			, CONVERT(DEC(10,2), ROUND(SUM(ADP_ADMIN_WO + ADP_ADMIN_RECORD + MMP_ADMIN_BATCH + MMP_ADMIN_RECORD + TOTAL_ENTRY_TIME + BATCH_MMP_PREP + @BATCH_ENTITY) / 60, 2)) AS TOTAL_HRS
	  --, CONVERT(DEC(10,1), ROUND(ROUND(SUM(ADP_ADMIN_WO + ADP_ADMIN_RECORD + MMP_ADMIN_BATCH + MMP_ADMIN_RECORD + TOTAL_ENTRY_TIME + BATCH_MMP_PREP + @BATCH_ENTITY) / 60, 2) / (Prod_Days * 8.0), 1)) AS STAFFING_NEEDS
	FROM
	(
		SELECT	T.EntityID		
				, T.Yr			
				, T.Period		
				, T.WeekOf
				, P1.WeekOf_CT
				, T.Prod_Days
				, T.WO_No			
				, T.Batch_ID		
				, T.TEST_Category	
				, T.SOURCE		
				, T.Service_Type
				, T.BaseStateID
				, T.BaseStateName
				, T.BS_Yr			
				, T.BS_Period		
				, T.BS_WeekOf			
				, T.PARTICIPATES	
				, T.TESTS			
				, T.DCP_TIME AS TOTAL_ENTRY_TIME
				, @BATCH_ENTITY AS BATCH_ENTITY
				, CASE WHEN T.Service_Type IN ('AUDIO', 'COTTON DUST', 'DATASVCS') THEN CONVERT(DEC(10,2), @ADMIN_ADP_WO / B.BATCH_CT) ELSE 0 END AS ADP_ADMIN_WO
				, CASE WHEN T.Service_Type IN ('AUDIO', 'COTTON DUST', 'DATASVCS') AND T.TEST_Category = 'HEARING' AND T.SOURCE = 'K' AND T.TESTS > 0 THEN CONVERT(DEC(10,2), @ADMIN_ADP_RECORD * T.PARTICIPATES) ELSE 0 END AS ADP_ADMIN_RECORD
				, CASE WHEN T.Service_Type IN ('MMP', 'XRAY') THEN CONVERT(DEC(10,2), @ADMIN_MMP_WO / B.BATCH_CT) ELSE 0 END AS MMP_ADMIN_BATCH
				, CONVERT(DEC(10,2), ROUND((CASE WHEN T.Service_Type = 'MMP' THEN CONVERT(DEC(10,2), (@ADMIN_MMP_RECORD + @KEY_QCS_CODES + @KEY_PANELS) * T.PARTICIPATES) ELSE 0 END / T1.TEST_CATEGORY_CT), 2)) AS MMP_ADMIN_RECORD
				, CASE WHEN T.Service_Type IN ('MMP', 'XRAY') AND T.SOURCE = 'K' THEN T.TESTS * @BATCH_MMP_PREP ELSE 0 END AS BATCH_MMP_PREP
				, B.BATCH_CT
		FROM #TBL_TEMP T
		INNER JOIN
			(
				SELECT	Period
						, COUNT(DISTINCT WeekOf) AS WeekOf_CT
				FROM #TBL_TEMP
				GROUP BY Period
			) P1 ON P1.Period = T.Period
			
			INNER JOIN
				(
					SELECT	WO_No
							, COUNT(BATCH_ID) AS BATCH_CT
					FROM #TBL_TEMP
					GROUP BY WO_No
				) B ON B.WO_No = T.WO_No
			INNER JOIN
				(
					SELECT	WO_No, BATCH_ID, SOURCE
							, COUNT(BATCH_ID) AS TEST_CATEGORY_CT
					FROM #TBL_TEMP
					GROUP BY WO_No, BATCH_ID, SOURCE
				) T1 ON T1.WO_No = T.WO_No
					AND T1.Batch_ID = T.Batch_ID
					AND T1.SOURCE = T.SOURCE
		WHERE T.SOURCE IS NOT NULL
	) X
	GROUP BY Yr			
			, Period		
			, WeekOf
			, WeekOf_CT
			, Prod_Days
			, Service_Type
			, BaseStateID
			, BaseStateName
			, BS_Yr			
			, BS_Period		
			, BS_WeekOf			

SELECT * FROM #TBL_FINAL where BS_Period = 12 --and Service_Type = 'cotton dust'
