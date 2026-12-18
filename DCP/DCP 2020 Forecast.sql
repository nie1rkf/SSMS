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

SELECT	TEST_CATEGORY
		, SOURCE
		, COUNT(DISTINCT WO_No) AS WO_CT
		, COUNT(BATCH_ID) AS BATCH_CT
		, CONVERT(DEC(10,1), ROUND((COUNT(BATCH_ID) * 1.0) / COUNT(DISTINCT WO_No), 1)) AS BatchesPerWO
		, SUM(COALESCE(PARTICIPATES, 0)) AS PARTICIPATES_CT
		, SUM(COALESCE(TESTS, 0)) AS TESTS_CT
		, SUM(DCP_TIME) AS DCP_TIME

FROM
(
			-- Blood
				SELECT	'BLOODSAMPLE' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.Blood_Sample_Tests_Keyed, 0) > 0 OR B.Blood_Sample_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Blood_Sample_Tests_Imported, 0) > 0 OR B.Blood_Sample_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Blood_Sample_Tests_Keyed, 0) > 0 OR B.Blood_Sample_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_BLOOD
								WHEN COALESCE(B.Blood_Sample_Tests_Imported, 0) > 0 OR B.Blood_Sample_Date_Imported IS NOT NULL THEN @IMPORT_BLOOD ELSE @IMPORT_BLOOD END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.BLOODSAMPLE
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.Blood_Sample_Tests_Keyed, 0) > 0 OR COALESCE(B.Blood_Sample_Tests_Imported, 0) > 0 OR COALESCE(B.Blood_Sample_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Clinic Visit
				UNION ALL
				SELECT	'CVISIT' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.Clinic_Visit_Tests_Keyed, 0) > 0 OR B.Clinic_Visit_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Clinic_Visit_Tests_Imported, 0) > 0 OR B.Clinic_Visit_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Clinic_Visit_Tests_Keyed, 0) > 0 OR B.Clinic_Visit_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_CVISIT
								WHEN COALESCE(B.Clinic_Visit_Tests_Imported, 0) > 0 OR B.Clinic_Visit_Date_Imported IS NOT NULL THEN @IMPORT_CVISIT ELSE @IMPORT_CVISIT END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.CVISIT
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.Clinic_Visit_Tests_Keyed, 0) > 0 OR COALESCE(B.Clinic_Visit_Tests_Imported, 0) > 0 OR COALESCE(B.Clinic_Visit_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- ECG
				UNION ALL
				SELECT	'ECG' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.ECG_Tests_Keyed, 0) > 0 OR B.ECG_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.ECG_Tests_Imported, 0) > 0 OR B.ECG_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.ECG_Tests_Keyed, 0) > 0 OR B.ECG_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_ECG
								WHEN COALESCE(B.ECG_Tests_Imported, 0) > 0 OR B.ECG_Date_Imported IS NOT NULL THEN @IMPORT_ECG ELSE @IMPORT_ECG END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.ECG
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.ECG_Tests_Keyed, 0) > 0 OR COALESCE(B.ECG_Tests_Imported, 0) > 0 OR COALESCE(B.ECG_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0
		
				-- Hearing
				UNION ALL
				SELECT	'HEARING' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.Hearing_Tests_Keyed, 0) > 0 OR B.Hearing_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Hearing_Tests_Imported, 0) > 0 OR B.Hearing_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Hearing_Tests_Keyed, 0) > 0 OR B.Hearing_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_AUDIO
								WHEN COALESCE(B.Hearing_Tests_Imported, 0) > 0 OR B.Hearing_Date_Imported IS NOT NULL THEN @IMPORT_AUDIO ELSE @IMPORT_AUDIO END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.HEARING
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.Hearing_Tests_Keyed, 0) > 0 OR COALESCE(B.Hearing_Tests_Imported, 0) > 0 OR COALESCE(B.Hearing_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- ILOX
				UNION ALL
				SELECT	'ILOX' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.ILOX_Tests_Keyed, 0) > 0 OR B.ILOX_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.ILOX_Tests_Imported, 0) > 0 OR B.ILOX_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.ILOX_Tests_Keyed, 0) > 0 OR B.ILOX_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_ILOX
								WHEN COALESCE(B.ILOX_Tests_Imported, 0) > 0 OR B.ILOX_Date_Imported IS NOT NULL THEN @IMPORT_ILOX ELSE @IMPORT_ILOX END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.ILOX
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.ILOX_Tests_Keyed, 0) > 0 OR COALESCE(B.ILOX_Tests_Imported, 0) > 0 OR COALESCE(B.ILOX_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Questionnaire
				UNION ALL
				SELECT	'QUESTIONNAIRE' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.Questionnaire_Tests_Keyed, 0) > 0 OR B.Questionnaire_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Questionnaire_Tests_Imported, 0) > 0 OR B.Questionnaire_Date_Imported IS NOT NULL THEN 'I' 
								ELSE 'K' END AS SOURCE
						, B.WO_No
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
				WHERE (COALESCE(B.Questionnaire_Tests_Keyed, 0) > 0 OR COALESCE(B.Questionnaire_Tests_Imported, 0) > 0 OR COALESCE(B.Questionnaire_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- RespFit
				UNION ALL
				SELECT	'RESPFIT' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.RespFit_Tests_Keyed, 0) > 0 OR B.RespFit_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.RespFit_Tests_Imported, 0) > 0 OR B.RespFit_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.RespFit_Tests_Keyed, 0) > 0 OR B.RespFit_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_RESPFIT
								WHEN COALESCE(B.RespFit_Tests_Imported, 0) > 0 OR B.RespFit_Date_Imported IS NOT NULL THEN @IMPORT_RESPFIT ELSE @IMPORT_RESPFIT END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.RESPFIT
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.RespFit_Tests_Keyed, 0) > 0 OR COALESCE(B.RespFit_Tests_Imported, 0) > 0 OR COALESCE(B.RespFit_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Spirometry
				UNION ALL
				SELECT	'SPIROMETRY' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.Spirometry_Tests_Keyed, 0) > 0 OR B.Spirometry_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Spirometry_Tests_Imported, 0) > 0 OR B.Spirometry_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Spirometry_Tests_Keyed, 0) > 0 OR B.Spirometry_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_SPIRO
								WHEN COALESCE(B.Spirometry_Tests_Imported, 0) > 0 OR B.Spirometry_Date_Imported IS NOT NULL THEN @IMPORT_SPIRO ELSE @IMPORT_SPIRO END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.SPIROMETRY
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.Spirometry_Tests_Keyed, 0) > 0 OR COALESCE(B.Spirometry_Tests_Imported, 0) > 0 OR COALESCE(B.Spirometry_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Urine Sample
				UNION ALL
				SELECT	'URINESAMPLE' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.Urine_Sample_Tests_Keyed, 0) > 0 OR B.Urine_Sample_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Urine_Sample_Tests_Imported, 0) > 0 OR B.Urine_Sample_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Urine_Sample_Tests_Keyed, 0) > 0 OR B.Urine_Sample_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_URINE
								WHEN COALESCE(B.Urine_Sample_Tests_Imported, 0) > 0 OR B.Urine_Sample_Date_Imported IS NOT NULL THEN @IMPORT_URINE ELSE @IMPORT_URINE END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.URINESAMPLE
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.Urine_Sample_Tests_Keyed, 0) > 0 OR COALESCE(B.Urine_Sample_Tests_Imported, 0) > 0 OR COALESCE(B.Urine_Sample_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- Vision
				UNION ALL
				SELECT	'VISION' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR B.Vision_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.Vision_Tests_Imported, 0) > 0 OR B.Vision_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR B.Vision_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_VISION
								WHEN COALESCE(B.Vision_Tests_Imported, 0) > 0 OR B.Vision_Date_Imported IS NOT NULL THEN @IMPORT_VISION ELSE @IMPORT_VISION END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.VISION
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR COALESCE(B.Vision_Tests_Keyed, 0) > 0 OR COALESCE(B.Vision_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- XRay
				UNION ALL
				SELECT	'XRAY' AS TEST_CATEGORY
						, B.Date_Created
						, CASE WHEN COALESCE(B.XRay_Tests_Keyed, 0) > 0 OR B.XRay_Date_Keyed IS NOT NULL THEN 'K'
								WHEN COALESCE(B.XRay_Tests_Imported, 0) > 0 OR B.XRay_Date_Imported IS NOT NULL THEN 'I' ELSE 'I' END AS SOURCE
						, B.WO_No
						, B.BATCH_ID
						, COALESCE(X.PARTICIPATES, 0) AS PARTICIPATES
						, COALESCE(X.TEST_CT, 0) AS TESTS
						, CASE WHEN COALESCE(B.XRay_Tests_Keyed, 0) > 0 OR B.XRay_Date_Keyed IS NOT NULL THEN X.TEST_CT * @KEY_XRAY
								WHEN COALESCE(B.XRay_Tests_Imported, 0) > 0 OR B.XRay_Date_Imported IS NOT NULL THEN @IMPORT_XRAY ELSE @IMPORT_XRAY END AS DCP_TIME
				FROM dbo.BATCH B
					LEFT OUTER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(DISTINCT EMPLOYEE_ID) AS PARTICIPATES
									, COUNT(EMPLOYEE_ID) AS TEST_CT
							FROM dbo.XRAY
							GROUP BY BATCH_ID
						) X ON X.BATCH_ID = B.BATCH_ID
				WHERE (COALESCE(B.XRay_Tests_Keyed, 0) > 0 OR COALESCE(B.XRay_Tests_Imported, 0) > 0 OR COALESCE(B.XRay_Tests_Expected, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0

				-- EXM_Clearance
				UNION ALL
				SELECT	'EXM_CLEARANCE' AS TEST_CATEGORY
						, B.Date_Created
						, 'I' AS SOURCE
						, B.WO_No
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
				WHERE (COALESCE(Resp_Clearance_Tests_Expected, 0) + COALESCE(Resp_Clearance_Tests_Keyed, 0) + COALESCE(Resp_Clearance_Tests_Imported, 0)
						+ COALESCE(Other_Clearance_Tests_Expected, 0) + COALESCE(Other_Clearance_Tests_Keyed, 0) + COALESCE(Other_Clearance_Tests_Imported, 0) > 0)
					AND COALESCE(X.TEST_CT, 0) > 0
) T
WHERE YEAR(Date_Created) = 2020
	AND SOURCE = 'I'
GROUP BY TEST_CATEGORY
		, SOURCE