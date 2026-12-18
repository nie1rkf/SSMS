DECLARE @VAR_TESTS TABLE
(
	BATCH_ID			VARCHAR(20)
	, WO_No				VARCHAR(20)
	, START				DATETIME
	, STOP				DATETIME
	, CATEGORY			VARCHAR(50)
	, DCP_DATE			DATETIME
	, EXPECTED			INT
	, KEYED_TOTAL		INT
	, KEYED_DATE		DATETIME
	, KEYED_USE_NAME	VARCHAR(20)
	, IMPORT_TOTAL		INT
	, IMPORT_DATE		DATETIME
	, IMPORT_USE_NAME	VARCHAR(20)
	, QC_DATE			DATETIME
)


INSERT INTO @VAR_TESTS
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, CATEGORY
			, DCP_DATE
			, EXPECTED
			, KEYED_TOTAL
			, KEYED_DATE
			, KEYED_USE_NAME
			, IMPORT_TOTAL
			, IMPORT_DATE
			, IMPORT_USE_NAME
			, QC_DATE
FROM 
(
	-- Blood Samples
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Blood Sample' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Blood_Sample_Tests_Expected AS EXPECTED
			, Blood_Sample_Tests_Keyed AS KEYED_TOTAL
			, Blood_Sample_Date_Keyed AS KEYED_DATE
			, Blood_Sample_Name_Keyer AS KEYED_USE_NAME
			, Blood_Sample_Tests_Imported AS IMPORT_TOTAL
			, Blood_Sample_Date_Imported AS IMPORT_DATE
			, Blood_Sample_Name_Importer AS IMPORT_USE_NAME
			, Blood_Sample_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Clinic Visits
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Blood Sample' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Clinic_Visit_Tests_Expected AS EXPECTED
			, Clinic_Visit_Tests_Keyed AS KEYED_TOTAL
			, Clinic_Visit_Date_Keyed AS KEYED_DATE
			, Clinic_Visit_Name_Keyer AS KEYED_USE_NAME
			, Clinic_Visit_Tests_Imported AS IMPORT_TOTAL
			, Clinic_Visit_Date_Imported AS IMPORT_DATE
			, Clinic_Visit_Name_Importer AS IMPORT_USE_NAME
			, Clinic_Visit_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- ECG
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'ECG' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, ECG_Tests_Expected AS EXPECTED
			, ECG_Tests_Keyed AS KEYED_TOTAL
			, ECG_Date_Keyed AS KEYED_DATE
			, ECG_Name_Keyer AS KEYED_USE_NAME
			, ECG_Tests_Imported AS IMPORT_TOTAL
			, ECG_Date_Imported AS IMPORT_DATE
			, ECG_Name_Importer AS IMPORT_USE_NAME
			, ECG_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- ILOX
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'ILOX' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, ILOX_Tests_Expected AS EXPECTED
			, ILOX_Tests_Keyed AS KEYED_TOTAL
			, ILOX_Date_Keyed AS KEYED_DATE
			, ILOX_Name_Keyer AS KEYED_USE_NAME
			, ILOX_Tests_Imported AS IMPORT_TOTAL
			, ILOX_Date_Imported AS IMPORT_DATE
			, ILOX_Name_Importer AS IMPORT_USE_NAME
			, ILOX_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Immunization
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Immunization' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Immunization_Tests_Expected AS EXPECTED
			, Immunization_Tests_Keyed AS TOT_KEYED
			, Immunization_Date_Keyed AS KEYED_TOTAL
			, Immunization_Name_Keyer AS KEYED_USE_NAME
			, Immunization_Tests_Imported AS IMPORT_TOTAL
			, Immunization_Date_Imported AS IMPORT_DATE
			, Immunization_Name_Importer AS IMPORT_USE_NAME
			, Immunization_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Questionnaire
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Questionnaire' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Questionnaire_Tests_Expected AS EXPECTED
			, Questionnaire_Tests_Keyed AS KEYED_TOTAL
			, Questionnaire_Date_Keyed AS KEYED_DATE
			, Questionnaire_Name_Keyer AS KEYED_USE_NAME
			, Questionnaire_Tests_Imported AS IMPORT_TOTAL
			, Questionnaire_Date_Imported AS IMPORT_DATE
			, Questionnaire_Name_Importer AS IMPORT_USE_NAME
			, Questionnaire_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- RespFit
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'RespFit' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, RespFit_Tests_Expected AS EXPECTED
			, RespFit_Tests_Keyed AS KEYED_TOTAL
			, RespFit_Date_Keyed AS KEYED_DATE
			, RespFit_Name_Keyer AS KEYED_USE_NAME
			, RespFit_Tests_Imported AS IMPORT_TOTAL
			, RespFit_Date_Imported AS IMPORT_DATE
			, RespFit_Name_Importer AS IMPORT_USE_NAME
			, RespFit_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Spirometry
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Spirometry' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Spirometry_Tests_Expected AS EXPECTED
			, Spirometry_Tests_Keyed AS TOT_KEYED
			, Spirometry_Date_Keyed AS KEYED_TOTAL
			, Spirometry_Name_Keyer AS KEYED_USE_NAME
			, Spirometry_Tests_Imported AS IMPORT_TOTAL
			, Spirometry_Date_Imported AS IMPORT_DATE
			, Spirometry_Name_Importer AS IMPORT_USE_NAME
			, Spirometry_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH


	UNION
	-- Sputum Sample
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Sputum Sample' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Sputum_Sample_Tests_Expected AS EXPECTED
			, Sputum_Sample_Tests_Keyed AS KEYED_TOTAL
			, Sputum_Sample_Date_Keyed AS KEYED_DATE
			, Sputum_Sample_Name_Keyer AS KEYED_USE_NAME
			, Sputum_Sample_Tests_Imported AS IMPORT_TOTAL
			, Sputum_Sample_Date_Imported AS IMPORT_DATE
			, Sputum_Sample_Name_Importer AS IMPORT_USE_NAME
			, Sputum_Sample_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Urine Sample
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Urine Sample' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Urine_Sample_Tests_Expected AS EXPECTED
			, Urine_Sample_Tests_Keyed AS KEYED_TOTAL
			, Urine_Sample_Date_Keyed AS KEYED_DATE
			, Urine_Sample_Name_Keyer AS KEYED_USE_NAME
			, Urine_Sample_Tests_Imported AS IMPORT_TOTAL
			, Urine_Sample_Date_Imported AS IMPORT_DATE
			, Urine_Sample_Name_Importer AS IMPORT_USE_NAME
			, Urine_Sample_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Vision
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Vision' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Vision_Tests_Expected AS EXPECTED
			, Vision_Tests_Keyed AS KEYED_TOTAL
			, Vision_Date_Keyed AS KEYED_DATE
			, Vision_Name_Keyer AS KEYED_USE_NAME
			, Vision_Tests_Imported AS IMPORT_TOTAL
			, Vision_Date_Imported AS IMPORT_DATE
			, Vision_Name_Importer AS IMPORT_USE_NAME
			, Vision_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- XRay
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'XRay' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, XRay_Tests_Expected AS EXPECTED
			, XRay_Tests_Keyed AS KEYED_TOTAL
			, XRay_Date_Keyed AS KEYED_DATE
			, XRay_Name_Keyer AS KEYED_USE_NAME
			, XRay_Tests_Imported AS IMPORT_TOTAL
			, XRay_Date_Imported AS IMPORT_DATE
			, XRay_Name_Importer AS IMPORT_USE_NAME
			, XRay_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Respirator Clearance
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Respirator Clearance' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Resp_Clearance_Tests_Expected AS EXPECTED
			, Resp_Clearance_Tests_Keyed AS KEYED_TOTAL
			, Resp_Clearance_Date_Keyed AS KEYED_DATE
			, Resp_Clearance_Name_Keyer AS KEYED_USE_NAME
			, Resp_Clearance_Tests_Imported AS IMPORT_TOTAL
			, Resp_Clearance_Date_Imported AS IMPORT_DATE
			, Resp_Clearance_Name_Importer AS IMPORT_USE_NAME
			, NULL AS QC_DATE
	FROM dbo.BATCH


	UNION
	-- Other Clearance
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Other Clearance' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Other_Clearance_Tests_Expected AS EXPECTED
			, Other_Clearance_Tests_Keyed AS KEYED_TOTAL
			, Other_Clearance_Date_Keyed AS KEYED_DATE
			, Other_Clearance_Name_Keyer AS KEYED_USE_NAME
			, Other_Clearance_Tests_Imported AS IMPORT_TOTAL
			, Other_Clearance_Date_Imported AS IMPORT_DATE
			, Other_Clearance_Name_Importer AS IMPORT_USE_NAME
			, NULL AS QC_DATE
	FROM dbo.BATCH

	UNION
	-- Hearing
	SELECT	BATCH_ID
			, WO_No
			, START
			, STOP
			, 'Hearing' AS CATEGORY
			, Date_Received_DCP AS DCP_DATE
			, Hearing_Tests_Expected AS EXPECTED
			, Hearing_Tests_Keyed AS KEYED_TOTAL
			, Hearing_Date_Keyed AS KEYED_DATE
			, Hearing_Name_Keyer AS KEYED_USE_NAME
			, Hearing_Tests_Imported AS IMPORT_TOTAL
			, Hearing_Date_Imported AS IMPORT_DATE
			, Hearing_Name_Importer AS IMPORT_USE_NAME
			, Hearing_Date_QC_Completed AS QC_DATE
	FROM dbo.BATCH
) T

WHERE START >= '2/1/2013' AND STOP <= '3/1/2013'
	AND WO_NO IS NOT NULL
--WHERE TOTAL_PARTS > 0
----	AND START >= '2/1/2013' AND STOP <= '3/1/2013'
--	AND BATCH_ID = '379005'

SELECT * FROM @VAR_TESTS
WHERE EXPECTED <> COALESCE(KEYED_TOTAL, 0) + COALESCE(IMPORT_TOTAL, 0)
 order by batch_id


--SELECT * FROM BATCH WHERE BATCH_ID = '396095'