DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_START = '2/1/2013'
SET @PARM_STOP = '3/1/2013'

-- *****************************************************************************************************************
-- XM_DataPipe Dataset
-- *****************************************************************************************************************
/*
--  Batches With NO Wo's
DECLARE @VAR_NO_WOno AS TABLE 
(
	BATCH_ID	VARCHAR(20)
)
INSERT INTO @VAR_NO_WOno
	SELECT	BATCH_ID
	FROM dbo.BATCH
	WHERE Company_No NOT IN ('100001', '102457', '110802')
		AND STOP IS NOT NULL
		AND WO_No Is Null
		AND MOD_USR_NAME NOT IN ('SQL_Importer')
		AND START >= @PARM_START AND STOP <= @PARM_STOP

-- Add BNSF entries
	UNION ALL
	SELECT	BATCH_ID
	FROM dbo.BATCH
	WHERE Company_No = '102457'
		AND STOP IS NOT NULL
		AND WO_No Is Null
		AND MOD_USR_NAME NOT IN ('SQL_Importer')
		AND (SOURCE_DETAIL NOT LIKE 'XMPORTAL%' AND SOURCE_DETAIL NOT LIKE 'BSNF%')
		AND START >= @PARM_START AND STOP <= @PARM_STOP

-- Batches With No DCP Date
DECLARE @VAR_NO_DCP_DATE AS TABLE 
(
	BATCH_ID		VARCHAR(20)
)
INSERT INTO @VAR_NO_DCP_DATE
	SELECT BATCH_ID
	FROM dbo.BATCH 
	WHERE WO_No IS NOT NULL
		AND Date_Received_DCP IS NULL
		AND (START >= @PARM_START AND STOP <= @PARM_STOP)

-- Batches With DCP Date And No MMP/Hearing Participants
DECLARE @VAR_NO_PARTICIPANTS AS TABLE 
(
	BATCH_ID		VARCHAR(20)
)
INSERT INTO @VAR_NO_PARTICIPANTS
	SELECT BATCH_ID 
	FROM dbo.BATCH 
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
		AND WO_No IS NOT NULL
		AND Date_Received_DCP IS NOT NULL
		AND (MMP_Total_Participants IS NULL AND Hearing_Total_Participants IS NULL)

SELECT
(SELECT COUNT(BATCH_ID)FROM @VAR_NO_WOno) AS BATCH_NO_WOno
, (SELECT COUNT(BATCH_ID) FROM @VAR_NO_DCP_DATE) AS BATCH_NO_DCP_DATE
, (SELECT COUNT(BATCH_ID) FROM @VAR_NO_PARTICIPANTS) AS BATCH_NO_PARTICIPANTS 

-- *****************************************************************************************************************
-- XM_Expected Dataset
-- *****************************************************************************************************************
-- Expected Tests Not Matching Keyed/Imported
DECLARE @VAR_EXPECTED_VS_KEYED_IMPORTED TABLE
(
	BATCH_ID				VARCHAR(20)
	, WO_No					VARCHAR(20)
	, EXPECT_TESTS			INT
	, KEY_TESTS				INT
	, IMPORTED_TESTS		INT
	, KEYER_IMPORTER_NAME	VARCHAR(MAX)
)

INSERT INTO @VAR_EXPECTED_VS_KEYED_IMPORTED
	SELECT	BATCH_ID
			, WO_No
			, EXPECT_TESTS
			, KEY_TESTS
			, IMPORTED_TESTS
			, COALESCE(KEYER_IMPORTER_NAME1, 0) +  COALESCE(KEYER_IMPORTER_NAME2, 0) AS KEYER_IMPORTER_NAME
	FROM
	(
		SELECT	BATCH_ID
				, WO_No
				, COALESCE(Blood_Sample_Tests_Expected, 0) + COALESCE(Clinic_Visit_Tests_Expected, 0)
					+ COALESCE(ECG_Tests_Expected, 0) + COALESCE(Hearing_Tests_Expected, 0) + COALESCE(ILOX_Tests_Expected, 0) 
					+ COALESCE(Immunization_Tests_Expected, 0) + COALESCE(Questionnaire_Tests_Expected, 0) + COALESCE(RespFit_Tests_Expected, 0) 
					+ COALESCE(Spirometry_Tests_Expected, 0) + COALESCE(Sputum_Sample_Tests_Expected, 0) + COALESCE(Urine_Sample_Tests_Expected, 0) 
					+ COALESCE(Vision_Tests_Expected, 0) + COALESCE(XRay_Tests_Expected, 0) + COALESCE(Other_Clearance_Tests_Expected, 0) 
					+ COALESCE(Other_Clearance_Tests_Expected, 0) AS EXPECT_TESTS
				, COALESCE(Blood_Sample_Tests_Keyed, 0) + COALESCE(Clinic_Visit_Tests_Keyed, 0)
					+ COALESCE(ECG_Tests_Keyed, 0) + COALESCE(Hearing_Tests_Keyed, 0) + + COALESCE(ILOX_Tests_Keyed, 0) 
					+ COALESCE(Immunization_Tests_Keyed, 0) + COALESCE(Questionnaire_Tests_Keyed, 0) + COALESCE(RespFit_Tests_Keyed, 0) 
					+ COALESCE(Spirometry_Tests_Keyed, 0) + COALESCE(Sputum_Sample_Tests_Keyed, 0) + COALESCE(Urine_Sample_Tests_Keyed, 0) 
					+ COALESCE(Vision_Tests_Keyed, 0) + COALESCE(XRay_Tests_Keyed, 0) + COALESCE(Other_Clearance_Tests_Keyed, 0) 
					+ COALESCE(Other_Clearance_Tests_Keyed, 0) AS KEY_TESTS
				, COALESCE(Blood_Sample_Tests_Imported, 0) + COALESCE(Clinic_Visit_Tests_Imported, 0)
					+ COALESCE(ECG_Tests_Imported, 0) + COALESCE(Hearing_Tests_Imported, 0) + COALESCE(ILOX_Tests_Imported, 0) 
					+ COALESCE(Immunization_Tests_Imported, 0) + COALESCE(Questionnaire_Tests_Imported, 0) + COALESCE(RespFit_Tests_Imported, 0) 
					+ COALESCE(Spirometry_Tests_Imported, 0) + COALESCE(Sputum_Sample_Tests_Imported, 0) + COALESCE(Urine_Sample_Tests_Imported, 0) 
					+ COALESCE(Vision_Tests_Imported, 0) + COALESCE(XRay_Tests_Imported, 0) + COALESCE(Other_Clearance_Tests_Imported, 0) 
					+ COALESCE(Other_Clearance_Tests_Imported, 0) AS IMPORTED_TESTS
				 , CASE WHEN COALESCE(Blood_Sample_Name_Keyer, Blood_Sample_Name_Importer) IS NOT NULL THEN 'Blood Sample (' + COALESCE(Blood_Sample_Name_Keyer + ')', Blood_Sample_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Clinic_Visit_Name_Keyer, Clinic_Visit_Name_Importer) IS NOT NULL THEN 'Clinic Visits (' + COALESCE(Clinic_Visit_Name_Keyer + ')', Clinic_Visit_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(ECG_Name_Keyer, ECG_Name_Importer) IS NOT NULL THEN 'ECG (' + COALESCE(ECG_Name_Keyer + ')', ECG_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Hearing_Name_Keyer, Hearing_Name_Importer) IS NOT NULL THEN 'Hearing (' +  COALESCE(Hearing_Name_Keyer + ')', Hearing_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(ILOX_Name_Keyer, ILOX_Name_Importer) IS NOT NULL THEN 'ILOX (' + COALESCE(ILOX_Name_Keyer + ')', ILOX_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Immunization_Name_Keyer, Immunization_Name_Importer) IS NOT NULL THEN 'Immunization (' + COALESCE(Immunization_Name_Keyer, Immunization_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Questionnaire_Name_Keyer, Questionnaire_Name_Importer) IS NOT NULL THEN 'Questionnaire (' + COALESCE(Questionnaire_Name_Keyer + ')', Questionnaire_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(RespFit_Name_Keyer, RespFit_Name_Importer) IS NOT NULL THEN 'Respitory Fit (' + COALESCE(RespFit_Name_Keyer + ')', RespFit_Name_Importer + ') ') 
						END END END END END END END END AS KEYER_Importer_NAME1
				, CASE WHEN COALESCE(Spirometry_Name_Keyer, Spirometry_Name_Importer) IS NOT NULL THEN 'Spirometry (' + COALESCE(Spirometry_Name_Keyer + ')', Spirometry_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Sputum_Sample_Name_Keyer, Sputum_Sample_Name_Importer) IS NOT NULL THEN 'Sputum Sample (' + COALESCE(Sputum_Sample_Name_Keyer + ')', Sputum_Sample_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Urine_Sample_Name_Keyer, Urine_Sample_Name_Importer) IS NOT NULL THEN 'Urine Sample (' + COALESCE(Urine_Sample_Name_Keyer + ')', Urine_Sample_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Vision_Name_Keyer, Vision_Name_Importer) IS NOT NULL THEN 'Vision (' + COALESCE(Vision_Name_Keyer + ')', Vision_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(XRay_Name_Keyer, XRay_Name_Importer) IS NOT NULL THEN 'XRay (' + COALESCE(XRay_Name_Keyer + ')', XRay_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Other_Clearance_Name_Keyer, Other_Clearance_Name_Importer) IS NOT NULL THEN 'Respitory Clearance (' +  COALESCE(Other_Clearance_Name_Keyer + ')', Other_Clearance_Name_Importer + ') ') ELSE
					+ CASE WHEN COALESCE(Other_Clearance_Name_Keyer, Other_Clearance_Name_Importer) IS NOT NULL THEN 'Other Clearancee (' + COALESCE(Other_Clearance_Name_Keyer + ')', Other_Clearance_Name_Importer + ')') 
						END END END END END END END AS KEYER_Importer_NAME2
		FROM dbo.BATCH
		WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
			AND (BATCH_ID NOT IN (SELECT BATCH_ID FROM @VAR_NO_WOno)
			AND BATCH_ID NOT IN (SELECT BATCH_ID FROM @VAR_NO_DCP_DATE))
	) T
	WHERE EXPECT_TESTS <> KEY_TESTS + IMPORTED_TESTS
		AND KEY_TESTS + IMPORTED_TESTS > 0

select * from @VAR_EXPECTED_VS_KEYED_IMPORTED

-- *****************************************************************************************************************
-- XM_No_QC Dataset
-- *****************************************************************************************************************
SELECT	BATCH_ID
		, WO_No
		, EXPECT_TESTS
		, KEY_TESTS + IMPORTED_TESTS AS KEYED_IMPORTED_TESTS
		, COALESCE(KEYER_Importer_NAME1, 0) + COALESCE(KEYER_Importer_NAME2, 0) AS KEYER_Importer_NAME
FROM
(
	SELECT	BATCH_ID
			, WO_No
			, COALESCE(Blood_Sample_Tests_Expected, 0) + COALESCE(Clinic_Visit_Tests_Expected, 0)
				+ COALESCE(ECG_Tests_Expected, 0) + COALESCE(Hearing_Tests_Expected, 0) + COALESCE(ILOX_Tests_Expected, 0) 
				+ COALESCE(Immunization_Tests_Expected, 0) + COALESCE(Questionnaire_Tests_Expected, 0) + COALESCE(RespFit_Tests_Expected, 0) 
				+ COALESCE(Spirometry_Tests_Expected, 0) + COALESCE(Sputum_Sample_Tests_Expected, 0) + COALESCE(Urine_Sample_Tests_Expected, 0) 
				+ COALESCE(Vision_Tests_Expected, 0) + COALESCE(XRay_Tests_Expected, 0) + COALESCE(Other_Clearance_Tests_Expected, 0) 
				+ COALESCE(Other_Clearance_Tests_Expected, 0) AS EXPECT_TESTS
			, COALESCE(Blood_Sample_Tests_Keyed, 0) + COALESCE(Clinic_Visit_Tests_Keyed, 0)
				+ COALESCE(ECG_Tests_Keyed, 0) + COALESCE(Hearing_Tests_Keyed, 0) + COALESCE(ILOX_Tests_Keyed, 0) 
				+ COALESCE(Immunization_Tests_Keyed, 0) + COALESCE(Questionnaire_Tests_Keyed, 0) + COALESCE(RespFit_Tests_Keyed, 0) 
				+ COALESCE(Spirometry_Tests_Keyed, 0) + COALESCE(Sputum_Sample_Tests_Keyed, 0) + COALESCE(Urine_Sample_Tests_Keyed, 0) 
				+ COALESCE(Vision_Tests_Keyed, 0) + COALESCE(XRay_Tests_Keyed, 0) + COALESCE(Other_Clearance_Tests_Keyed, 0) 
				+ COALESCE(Other_Clearance_Tests_Keyed, 0) AS KEY_TESTS
			, COALESCE(Blood_Sample_Tests_Imported, 0) + COALESCE(Clinic_Visit_Tests_Imported, 0)
				+ COALESCE(ECG_Tests_Imported, 0) + COALESCE(Hearing_Tests_Imported, 0) + COALESCE(ILOX_Tests_Imported, 0) 
				+ COALESCE(Immunization_Tests_Imported, 0) + COALESCE(Questionnaire_Tests_Imported, 0) + COALESCE(RespFit_Tests_Imported, 0) 
				+ COALESCE(Spirometry_Tests_Imported, 0) + COALESCE(Sputum_Sample_Tests_Imported, 0) + COALESCE(Urine_Sample_Tests_Imported, 0) 
				+ COALESCE(Vision_Tests_Imported, 0) + COALESCE(XRay_Tests_Imported, 0) + COALESCE(Other_Clearance_Tests_Imported, 0) 
				+ COALESCE(Other_Clearance_Tests_Imported, 0) AS IMPORTED_TESTS
			, CASE WHEN Blood_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Blood_Sample_Date_QC_Completed
			, CASE WHEN Clinic_Visit_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Clinic_Visit_Date_QC_Completed
			, CASE WHEN ECG_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS ECG_Date_QC_Completed
			, CASE WHEN Hearing_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Hearing_Date_QC_Completed
			, CASE WHEN ILOX_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS ILOX_Date_QC_Completed
			, CASE WHEN Immunization_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Immunization_Date_QC_Completed
			, CASE WHEN Questionnaire_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Questionnaire_Date_QC_Completed
			, CASE WHEN RespFit_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS RespFit_Date_QC_Completed
			, CASE WHEN Spirometry_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Spirometry_Date_QC_Completed
			, CASE WHEN Sputum_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Sputum_Sample_Date_QC_Completed
			, CASE WHEN Urine_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Urine_Sample_Date_QC_Completed
			, CASE WHEN XRay_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS XRay_Date_QC_Completed
			, CASE WHEN Vision_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS Vision_Date_QC_Completed

			, CASE WHEN COALESCE(Blood_Sample_Name_Keyer, Blood_Sample_Name_Importer) IS NOT NULL THEN 'Blood Sample (' + COALESCE(Blood_Sample_Name_Keyer + ')', Blood_Sample_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Clinic_Visit_Name_Keyer, Clinic_Visit_Name_Importer) IS NOT NULL THEN 'Clinic Visits (' + COALESCE(Clinic_Visit_Name_Keyer + ')', Clinic_Visit_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(ECG_Name_Keyer, ECG_Name_Importer) IS NOT NULL THEN 'ECG (' + COALESCE(ECG_Name_Keyer + ')', ECG_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Hearing_Name_Keyer, Hearing_Name_Importer) IS NOT NULL THEN 'Hearing (' +  COALESCE(Hearing_Name_Keyer + ')', Hearing_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(ILOX_Name_Keyer, ILOX_Name_Importer) IS NOT NULL THEN 'ILOX (' + COALESCE(ILOX_Name_Keyer + ')', ILOX_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Immunization_Name_Keyer, Immunization_Name_Importer) IS NOT NULL THEN 'Immunization (' + COALESCE(Immunization_Name_Keyer, Immunization_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Questionnaire_Name_Keyer, Questionnaire_Name_Importer) IS NOT NULL THEN 'Questionnaire (' + COALESCE(Questionnaire_Name_Keyer + ')', Questionnaire_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(RespFit_Name_Keyer, RespFit_Name_Importer) IS NOT NULL THEN 'Respitory Fit (' + COALESCE(RespFit_Name_Keyer + ')', RespFit_Name_Importer + ') ') 
					END END END END END END END END AS KEYER_Importer_NAME1
			, CASE WHEN COALESCE(Spirometry_Name_Keyer, Spirometry_Name_Importer) IS NOT NULL THEN 'Spirometry (' + COALESCE(Spirometry_Name_Keyer + ')', Spirometry_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Sputum_Sample_Name_Keyer, Sputum_Sample_Name_Importer) IS NOT NULL THEN 'Sputum Sample (' + COALESCE(Sputum_Sample_Name_Keyer + ')', Sputum_Sample_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Urine_Sample_Name_Keyer, Urine_Sample_Name_Importer) IS NOT NULL THEN 'Urine Sample (' + COALESCE(Urine_Sample_Name_Keyer + ')', Urine_Sample_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Vision_Name_Keyer, Vision_Name_Importer) IS NOT NULL THEN 'Vision (' + COALESCE(Vision_Name_Keyer + ')', Vision_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(XRay_Name_Keyer, XRay_Name_Importer) IS NOT NULL THEN 'XRay (' + COALESCE(XRay_Name_Keyer + ')', XRay_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Other_Clearance_Name_Keyer, Other_Clearance_Name_Importer) IS NOT NULL THEN 'Respitory Clearance (' +  COALESCE(Other_Clearance_Name_Keyer + ')', Other_Clearance_Name_Importer + ') ') ELSE
				+ CASE WHEN COALESCE(Other_Clearance_Name_Keyer, Other_Clearance_Name_Importer) IS NOT NULL THEN 'Other Clearancee (' + COALESCE(Other_Clearance_Name_Keyer + ')', Other_Clearance_Name_Importer + ')') 
					END END END END END END END AS KEYER_Importer_NAME2
	FROM dbo.BATCH
	WHERE START >= @PARM_START AND STOP <= @PARM_STOP
) T
WHERE KEY_TESTS + IMPORTED_TESTS > 0
	AND Blood_Sample_Date_QC_Completed
		+ Clinic_Visit_Date_QC_Completed
		+ ECG_Date_QC_Completed
		+ Hearing_Date_QC_Completed
		+ ILOX_Date_QC_Completed
		+ Immunization_Date_QC_Completed
		+ Questionnaire_Date_QC_Completed
		+ RespFit_Date_QC_Completed
		+ Spirometry_Date_QC_Completed
		+ Sputum_Sample_Date_QC_Completed
		+ Urine_Sample_Date_QC_Completed
		+ XRay_Date_QC_Completed
		+ Vision_Date_QC_Completed = 0
*/
--select * from dbo.BATCH where batch_id = '396097'

-- *****************************************************************************************************************
-- XM_Multiple_Keyers Dataset
-- *****************************************************************************************************************
DECLARE @VAR_OWNERS TABLE
(
	TEST			VARCHAR(50)
	, WO_No			VARCHAR(20)
	, BATCH_ID		VARCHAR(20)
	, Name_Keyer	VARCHAR(20)
	, Name_Importer	VARCHAR(20)
	, Name_Owner	VARCHAR(20)
)

INSERT INTO @VAR_OWNERS
	SELECT	'Blood Sample' AS TEST
			, WO_No
			, BATCH_ID
			, Blood_Sample_Name_Keyer
			, Blood_Sample_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Clinic Visit' AS TEST
			, WO_No
			, BATCH_ID
			, Clinic_Visit_Name_Keyer
			, Clinic_Visit_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'ECG' AS TEST
			, WO_No
			, BATCH_ID
			, ECG_Name_Keyer
			, ECG_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Hearing' AS TEST
			, WO_No
			, BATCH_ID
			, Hearing_Name_Keyer
			, Hearing_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'ILOX' AS TEST
			, WO_No
			, BATCH_ID
			, ILOX_Name_Keyer
			, ILOX_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Immunization' AS TEST
			, WO_No
			, BATCH_ID
			, Immunization_Name_Keyer
			, Immunization_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Questionnaire' AS TEST
			, WO_No
			, BATCH_ID
			, Questionnaire_Name_Keyer
			, Questionnaire_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'RespFit' AS TEST
			, WO_No
			, BATCH_ID
			, RespFit_Name_Keyer
			, RespFit_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Spirometry' AS TEST
			, WO_No
			, BATCH_ID
			, Spirometry_Name_Keyer
			, Spirometry_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Sputum Sample' AS TEST
			, WO_No
			, BATCH_ID
			, Sputum_Sample_Name_Keyer
			, Sputum_Sample_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Urine Sample' AS TEST
			, WO_No
			, BATCH_ID
			, Urine_Sample_Name_Keyer
			, Urine_Sample_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Vision' AS TEST
			, WO_No
			, BATCH_ID
			, Vision_Name_Keyer
			, Vision_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'XRay' AS TEST
			, WO_No
			, BATCH_ID
			, XRay_Name_Keyer
			, XRay_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Resp Clearance' AS TEST
			, WO_No
			, BATCH_ID
			, Resp_Clearance_Name_Keyer
			, Resp_Clearance_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)
	UNION ALL
	SELECT	'Other Clearance' AS TEST
			, WO_No
			, BATCH_ID
			, Other_Clearance_Name_Keyer
			, Other_Clearance_Name_Importer
			, Name_Owner
	FROM dbo.BATCH
	WHERE (START >= @PARM_START AND STOP <= @PARM_STOP)

SELECT * FROM @VAR_OWNERS
 WHERE (Name_Keyer IS NOT NULL OR Name_Importer IS NOT NULL)
	AND ((Name_Keyer <> Name_Owner OR Name_Importer <> Name_Owner) OR Name_Owner IS NULL)

