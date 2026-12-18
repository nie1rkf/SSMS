DECLARE @PARM_START AS DATETIME
DECLARE @PARM_WE AS DATETIME

SET @PARM_START = CONVERT(VARCHAR(10), GETDATE(), 101)
SET @PARM_WE = DATEADD(D, (DATEPART(DW, @PARM_START) * -1) + 7, @PARM_START)

--======================================================================================================================
-- XM_Audio
--======================================================================================================================
DECLARE @TBL_NAVISION TABLE
(
	TY					VARCHAR(10)
	, Source_Type		VARCHAR(20)
	, WE				DATETIME
	, WO_No				VARCHAR(20)
	, CT_BATCH_ID		VARCHAR(20)
	, Tests_Expected	INT
	, Tests_Keyed		INT
	, Tests_Imported	INT
	, QC_Completed		INT
	, MAILED_Completed	INT
)

DECLARE @TBL_INITIAL TABLE
(
	 TY					VARCHAR(10)
	, Source_Type		VARCHAR(20)
	, WE				DATETIME
	, WO_No				VARCHAR(20)
	, CT_BATCH_ID		VARCHAR(20)
	, Tests_Expected	INT
	, Tests_Keyed		INT
	, Tests_Imported	INT
	, QC_Completed		INT
	, MAILED_Completed	INT
)

DECLARE @TBL_ADD_A_LINE TABLE
(
	Source_Type			VARCHAR(20)
	, WE				DATETIME	
	, CT_BATCH_ID		INT
	, Tests_Expected	INT
	, Tests_Keyed		INT
	, Tests_Imported	INT
	, QC_Completed		INT
	, MAILED_Completed	INT
)

INSERT INTO @TBL_NAVISION
	SELECT	 'Navision' AS TY
			, CASE WHEN Source_Type LIKE 'UPLOAD%' OR Source_Type IN ('HISTORICAL - KEYED', 'MANUAL') THEN 'CLIENT'
				ELSE Source_Type END AS Source_Type
			, DATEADD(D, (DATEPART(DW, xm_dpreceived_date) * -1) + 7, xm_dpreceived_date) AS WE
			, BH.workorder_no AS WO_No
			, BATCH_NO
			, xm_total_tests AS Tests_Expected
			, xm_keyed AS Tests_Keyed
			, 0 AS Tests_Imported
			, CASE WHEN xm_maildate IS NOT NULL THEN 1 ELSE 0 END AS QC_Completed
			, CASE WHEN xm_maildate IS NOT NULL THEN 1 ELSE 0 END AS MAILED_Completed
	FROM EXM_NAVISION.dbo.[Examinetics$batch_header] BH
	WHERE xm_dpreceived_date BETWEEN '12/30/2012' AND @PARM_WE
		AND xm_keyer NOT IN ('MWEBB')

--SELECT * from @TBL_NAVISION ORDER BY WO_No

INSERT INTO @TBL_INITIAL
	SELECT	'DataPipe' AS TY
			, B.Source_Type
			, DATEADD(D, (DATEPART(DW, Date_Received_DCP) * -1) + 7, Date_Received_DCP) AS WE
			, COALESCE(WO_No, 'B' + B.BATCH_ID) AS WO_No
			, BATCH_ID AS CT_BATCH_ID
			, COALESCE(Hearing_Tests_Expected, 0) AS Tests_Expected
			, COALESCE(Hearing_Tests_Keyed, 0) AS Tests_Keyed
			, COALESCE(Hearing_Tests_Imported, 0) AS Tests_Imported
			, CASE WHEN Hearing_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END AS QC_Completed
			, CASE WHEN COALESCE(Hearing_Date_Mailed, Hearing_Date_Reviewed) IS NOT NULL THEN 1 ELSE 0 END AS MAILED_Completed
	FROM dbo.BATCH B
	WHERE Date_Received_DCP BETWEEN '12/30/2012' AND @PARM_WE
		AND Hearing_Total_Participants > 0

--SELECT * FROM @TBL_INITIAL WHERE WE = '1/05/2013'

INSERT INTO @TBL_INITIAL
	SELECT	TY
			, Source_Type			
			, WE				
			, WO_No				
			, CT_BATCH_ID		
			, Tests_Expected	
			, Tests_Keyed		
			, Tests_Imported	
			, QC_Completed		
			, MAILED_Completed
	FROM @TBL_NAVISION
	WHERE WO_No NOT IN (SELECT WO_No FROM @TBL_INITIAL)
	
--SELECT * FROM @TBL_INITIAL WHERE WE = '1/05/2013'

INSERT INTO @TBL_ADD_A_LINE
	SELECT	Source_Type
			, WE
			, COUNT(CT_BATCH_ID) AS CT_BATCH_ID
			, SUM(Tests_Expected) AS Tests_Expected
			, SUM(Tests_Keyed) AS Tests_Keyed
			, SUM(Tests_Imported) AS Tests_Imported
			, SUM(QC_Completed) AS QC_Completed
			, SUM(MAILED_Completed) AS MAILED_Completed
	FROM @TBL_INITIAL T
	GROUP BY Source_Type
			, WE

--SELECT * FROM @TBL_ADD_A_LINE WHERE WE = '1/05/2013'

SELECT	W.WE
		, UNIT.CT_BATCH_ID			AS 	UNIT_CT_BATCH_ID
		, UNIT.Tests_Expected		AS	UNIT_Tests_Expected	
		, UNIT.Tests_Keyed			AS	UNIT_Tests_Keyed		
		, UNIT.Tests_Imported		AS	UNIT_Tests_Imported	
		, UNIT.QC_Completed			AS	UNIT_QC_Completed		
		, UNIT.MAILED_Completed		AS	UNIT_MAILED_Completed

		, TRD.CT_BATCH_ID			AS 	TRD_CT_BATCH_ID
		, TRD.Tests_Expected		AS	TRD_Tests_Expected	
		, TRD.Tests_Keyed			AS	TRD_Tests_Keyed		
		, TRD.Tests_Imported		AS	TRD_Tests_Imported	
		, TRD.QC_Completed			AS	TRD_QC_Completed		
		, TRD.MAILED_Completed		AS	TRD_MAILED_Completed

		, CLIENT.CT_BATCH_ID		AS 	CLIENT_CT_BATCH_ID
		, CLIENT.Tests_Expected		AS	CLIENT_Tests_Expected	
		, CLIENT.Tests_Keyed		AS	CLIENT_Tests_Keyed		
		, CLIENT.Tests_Imported		AS	CLIENT_Tests_Imported	
		, CLIENT.QC_Completed		AS	CLIENT_QC_Completed		
		, CLIENT.MAILED_Completed	AS	CLIENT_MAILED_Completed

		, CLINIC.CT_BATCH_ID		AS 	CLINIC_CT_BATCH_ID
		, CLINIC.Tests_Expected		AS	CLINIC_Tests_Expected	
		, CLINIC.Tests_Keyed		AS	CLINIC_Tests_Keyed		
		, CLINIC.Tests_Imported		AS	CLINIC_Tests_Imported	
		, CLINIC.QC_Completed		AS	CLINIC_QC_Completed		
		, CLINIC.MAILED_Completed	AS	CLINIC_MAILED_Completed

		, COALESCE(UNIT.CT_BATCH_ID, 0)		+	COALESCE(TRD.CT_BATCH_ID, 0)		+	COALESCE(CLIENT.CT_BATCH_ID, 0)		+	COALESCE(CLINIC.CT_BATCH_ID, 0)			AS 	TOTAL_CT_BATCH_ID
		, COALESCE(UNIT.Tests_Expected, 0)	+	COALESCE(TRD.Tests_Expected, 0)		+	COALESCE(CLIENT.Tests_Expected, 0)	+	COALESCE(CLINIC.Tests_Expected, 0)		AS	TOTAL_Tests_Expected	
		, COALESCE(UNIT.Tests_Keyed, 0)		+	COALESCE(TRD.Tests_Keyed, 0)		+	COALESCE(CLIENT.Tests_Keyed, 0)		+	COALESCE(CLINIC.Tests_Keyed, 0)			AS	TOTAL_Tests_Keyed		
		, COALESCE(UNIT.Tests_Imported, 0)	+	COALESCE(TRD.Tests_Imported, 0)		+	COALESCE(CLIENT.Tests_Imported, 0)	+	COALESCE(CLINIC.Tests_Imported, 0)		AS	TOTAL_Tests_Imported	
		, COALESCE(UNIT.QC_Completed, 0)	+	COALESCE(TRD.QC_Completed, 0)		+	COALESCE(CLIENT.QC_Completed, 0)	+	COALESCE(CLINIC.QC_Completed, 0)		AS	TOTAL_QC_Completed		
		, COALESCE(UNIT.MAILED_Completed, 0)+	COALESCE(TRD.MAILED_Completed, 0)	+	COALESCE(CLIENT.MAILED_Completed, 0)+	COALESCE(CLINIC.MAILED_Completed, 0)	AS	TOTAL_MAILED_Completed

FROM
(
	SELECT DISTINCT WE
	FROM @TBL_ADD_A_LINE
) W
	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = 'UNIT'
		) UNIT ON UNIT.WE = W.WE

	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = '3RD_PARTY'
		) TRD ON TRD.WE = W.WE

	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = 'CLIENT'
		) CLIENT ON CLIENT.WE = W.WE

	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = 'CLINIC'
		) CLINIC ON CLINIC.WE = W.WE

--======================================================================================================================
-- XM_MMP
--======================================================================================================================
DECLARE @TBL_MAILED TABLE 
(
	BATCH_ID	VARCHAR(20)
	, CT		INT
)

DECLARE @TBL_NAVISION TABLE
(
	TY					VARCHAR(10)
	, Source_Type		VARCHAR(20)
	, WE				DATETIME
	, WO_No				VARCHAR(20)
	, CT_BATCH_ID		VARCHAR(20)
	, Tests_Expected	INT
	, Tests_Keyed		INT
	, Tests_Imported	INT
	, QC_Needed			INT
	, QC_Completed		INT
	, MAILED_Completed	INT
)

DECLARE @TBL_INITIAL TABLE
(
	 TY					VARCHAR(10)
	, Source_Type		VARCHAR(20)
	, WE				DATETIME
	, WO_No				VARCHAR(20)
	, CT_BATCH_ID		VARCHAR(20)
	, Tests_Expected	INT
	, Tests_Keyed		INT
	, Tests_Imported	INT
	, QC_Needed			INT
	, QC_Completed		INT
	, MAILED_Completed	INT
)

DECLARE @TBL_ADD_A_LINE TABLE
(
	Source_Type			VARCHAR(20)
	, WE				DATETIME	
	, CT_BATCH_ID		INT
	, Tests_Expected	INT
	, Tests_Keyed		INT
	, Tests_Imported	INT
	, QC_Needed			INT
	, QC_Completed		INT
	, MAILED_Completed	INT
)

INSERT INTO @TBL_MAILED
 	SELECT BATCH_ID, COUNT(EMPLOYEE_ID) AS CT
	FROM
	(
		SELECT DISTINCT T.EMPLOYEE_ID, 'CVisit'	AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.CVISIT T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'CVisit'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'Blood'	AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.BLOODSAMPLE T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'BloodSample'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'Urine'	AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.URINESAMPLE T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'UrineSample'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'Spiro'	AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.SPIROMETRY T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'Spirometry'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'Vision'		AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.VISION T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'Vision'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'ECG'			AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.ECG T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'ECG'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'ILOX'			AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.ILOX T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'ILOX'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'XRay'			AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.XRAY T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'XRay'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'RespFit'		AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.RESPFIT T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'RespFit'

		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'RespiratorClearance'	AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.EXM_Clearance T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND QC.TABLE_REF = 'RespiratorClearance'
		UNION
		SELECT DISTINCT T.EMPLOYEE_ID, 'OtherClearance'	AS TABLE_REF, T.BATCH_ID, COALESCE(WO_No, 'B' + T.BATCH_ID) AS EVENT_ID, MAIL_DATE, START, STOP
		FROM dbo.EXM_Clearance T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = COALESCE(B.WO_No, 'B' + T.BATCH_ID)
													AND (QC.TABLE_REF NOT IN ('RespiratorClearance') AND QC.TABLE_REF LIKE '%Clearance')
	) T
WHERE START >= @PARM_START AND STOP <= @PARM_WE
	AND MAIL_DATE IS NOT NULL
GROUP BY BATCH_ID

--SELECT * FROM @TBL_MAILED WHERE BATCH_ID = '352386'

INSERT INTO @TBL_NAVISION
	SELECT	 'Navision' AS TY
			, CASE WHEN Source_Type LIKE 'UPLOAD%' OR Source_Type LIKE 'HISTORICAL%' OR Source_Type IN ('MANUAL', 'NUT') THEN 'CLIENT'
				WHEN Source_Type = '' THEN 'UNIT'
				ELSE Source_Type END AS Source_Type
			, DATEADD(D, (DATEPART(DW, BH.Last_Test_Date) * -1) + 7, BH.Last_Test_Date) AS WE
			, BH.workorder_no AS WO_No
			, BH.BATCH_NO
			, BH.mmp_total_participants AS Tests_Expected
			, BH.mmp_total_participants AS Tests_Keyed
			, 0 AS Tests_Imported
			, CASE WHEN BH.mmp_total_participants > 0 THEN 1 ELSE 0 END AS QC_Needed
			, CASE WHEN BL.mdp_maileddate <> '1/1/1753' THEN 1 ELSE 0 END AS QC_Completed
			, CASE WHEN BL.mdp_maileddate <> '1/1/1753' THEN BH.mmp_total_participants ELSE 0 END AS MAILED_Completed
	FROM EXM_NAVISION.dbo.[Examinetics$batch_header] BH
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$batch_lines] BL ON BL.batch_no = BH.batch_no
	WHERE BH.Last_Test_Date BETWEEN '12/30/2012' AND @PARM_WE
		AND mmp_total_participants > 0
		AND xm_keyer NOT IN ('MWEBB')

--SELECT * from @TBL_NAVISION --WHERE WO_No = '284491'

INSERT INTO @TBL_INITIAL
	SELECT	'DataPipe' AS TY
			, B.Source_Type
			, DATEADD(D, (DATEPART(DW, Date_Received_DCP) * -1) + 7, Date_Received_DCP) AS WE
			, COALESCE(WO_No, 'B' + B.BATCH_ID) AS WO_No
			, B.BATCH_ID
			, COALESCE(Blood_Sample_Tests_Expected, 0) + COALESCE(Clinic_Visit_Tests_Expected, 0) + COALESCE(ECG_Tests_Expected, 0) +
				COALESCE(ILOX_Tests_Expected, 0) + COALESCE(Questionnaire_Tests_Expected, 0) + COALESCE(RespFit_Tests_Expected, 0) +
				COALESCE(Spirometry_Tests_Expected, 0) + COALESCE(Urine_Sample_Tests_Expected, 0) + COALESCE(Vision_Tests_Expected, 0) +
				COALESCE(XRay_Tests_Expected, 0) + COALESCE(Resp_Clearance_Tests_Expected, 0) + COALESCE(Other_Clearance_Tests_Expected, 0) AS Tests_Expected

			, COALESCE(Blood_Sample_Tests_Keyed, 0) + COALESCE(Clinic_Visit_Tests_Keyed, 0) + COALESCE(ECG_Tests_Keyed, 0) + 
				COALESCE(ILOX_Tests_Keyed, 0) + COALESCE(Questionnaire_Tests_Keyed, 0) + COALESCE(RespFit_Tests_Keyed, 0) + 
				COALESCE(Spirometry_Tests_Keyed, 0) + COALESCE(Urine_Sample_Tests_Keyed, 0) + COALESCE(Vision_Tests_Keyed, 0) + 
				COALESCE(XRay_Tests_Keyed, 0) + COALESCE(Resp_Clearance_Tests_Keyed, 0) + COALESCE(Other_Clearance_Tests_Keyed, 0) AS Tests_Keyed

			, COALESCE(Blood_Sample_Tests_Imported, 0) + COALESCE(Clinic_Visit_Tests_Imported, 0) + COALESCE(ECG_Tests_Imported, 0) +
				COALESCE(ILOX_Tests_Imported, 0) + COALESCE(Questionnaire_Tests_Imported, 0) + COALESCE(RespFit_Tests_Imported, 0) +
				COALESCE(Spirometry_Tests_Imported, 0) + COALESCE(Urine_Sample_Tests_Imported, 0) + COALESCE(Vision_Tests_Imported, 0) +
				COALESCE(XRay_Tests_Imported, 0) + COALESCE(Resp_Clearance_Tests_Imported, 0) + COALESCE(Other_Clearance_Tests_Imported, 0) AS Tests_Imported

			, CASE WHEN COALESCE(Blood_Sample_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Clinic_Visit_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(ECG_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(ILOX_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Questionnaire_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(RespFit_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Spirometry_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Urine_Sample_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Vision_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(XRay_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Resp_Clearance_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Other_Clearance_Tests_Expected, 0) > 0 THEN 1 ELSE 0 END AS QC_Needed

			, CASE WHEN COALESCE(Blood_Sample_Tests_Expected, 0) > 0 AND Blood_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Clinic_Visit_Tests_Expected, 0) > 0 AND Clinic_Visit_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(ECG_Tests_Expected, 0) > 0 AND ECG_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(ILOX_Tests_Expected, 0) > 0 AND ILOX_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Questionnaire_Tests_Expected, 0) > 0 AND Questionnaire_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(RespFit_Tests_Expected, 0) > 0 AND RespFit_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Spirometry_Tests_Expected, 0) > 0 AND Spirometry_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Urine_Sample_Tests_Expected, 0) > 0 AND Urine_Sample_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Vision_Tests_Expected, 0) > 0 AND Vision_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(XRay_Tests_Expected, 0) > 0 AND XRay_Date_QC_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Resp_Clearance_Tests_Expected, 0) > 0 AND Resp_Clearance_Date_Review_Completed IS NOT NULL THEN 1 ELSE 0 END 
				+ CASE WHEN COALESCE(Other_Clearance_Tests_Expected, 0) > 0 AND Other_Clearance_Date_Review_Completed IS NOT NULL THEN 1 ELSE 0 END AS QC_Completed

			, COALESCE(CT, 0) + COALESCE(Questionnaire_Tests_Expected, 0) AS MAILED_Completed
	FROM dbo.BATCH B
		LEFT OUTER JOIN @TBL_MAILED M ON M.BATCH_ID = B.BATCH_ID

	WHERE Date_Received_DCP BETWEEN '12/30/2012' AND @PARM_WE
		AND (MMP_Total_Participants > 0
			OR (COALESCE(MMP_Total_Participants, 0) = 0 AND COALESCE(Hearing_Total_Participants, 0) = 0))

--SELECT * FROM @TBL_INITIAL

INSERT INTO @TBL_INITIAL
	SELECT	TY
			, Source_Type			
			, WE				
			, WO_No				
			, CT_BATCH_ID		
			, Tests_Expected	
			, Tests_Keyed		
			, Tests_Imported
			, QC_Needed
			, QC_Completed		
			, MAILED_Completed
	FROM @TBL_NAVISION
	WHERE WO_No NOT IN (SELECT WO_No FROM @TBL_INITIAL)

-- SELECT * FROM @TBL_INITIAL WHERE WE = '1/12/2013'

INSERT INTO @TBL_ADD_A_LINE
	SELECT 	Source_Type
			, WE
			, COUNT(CT_BATCH_ID) AS CT_BATCH_ID
			, SUM(Tests_Expected) AS Tests_Expected
			, SUM(Tests_Keyed) AS Tests_Keyed
			, SUM(Tests_Imported) AS Tests_Imported
			, SUM(QC_Needed) AS QC_Needed
			, SUM(QC_Completed) AS QC_Completed
			, SUM(MAILED_Completed) AS MAILED_Completed
	FROM @TBL_INITIAL
	GROUP BY Source_Type
			, WE

--SELECT * FROM @TBL_ADD_A_LINE

SELECT	W.WE
		, UNIT.CT_BATCH_ID			AS 	UNIT_CT_BATCH_ID
		, UNIT.Tests_Expected		AS	UNIT_Tests_Expected	
		, UNIT.Tests_Keyed			AS	UNIT_Tests_Keyed		
		, UNIT.Tests_Imported		AS	UNIT_Tests_Imported	
		, UNIT.QC_Needed			AS	UNIT_QC_Needed
		, UNIT.QC_Completed			AS	UNIT_QC_Completed		
		, UNIT.MAILED_Completed		AS	UNIT_MAILED_Completed

		, TRD.CT_BATCH_ID			AS 	TRD_CT_BATCH_ID
		, TRD.Tests_Expected		AS	TRD_Tests_Expected	
		, TRD.Tests_Keyed			AS	TRD_Tests_Keyed		
		, TRD.Tests_Imported		AS	TRD_Tests_Imported	
		, TRD.QC_Needed				AS	TRD_QC_Needed
		, TRD.QC_Completed			AS	TRD_QC_Completed		
		, TRD.MAILED_Completed		AS	TRD_MAILED_Completed

		, CLIENT.CT_BATCH_ID		AS 	CLIENT_CT_BATCH_ID
		, CLIENT.Tests_Expected		AS	CLIENT_Tests_Expected	
		, CLIENT.Tests_Keyed		AS	CLIENT_Tests_Keyed		
		, CLIENT.Tests_Imported		AS	CLIENT_Tests_Imported	
		, CLIENT.QC_Needed			AS	CLIENT_QC_Needed
		, CLIENT.QC_Completed		AS	CLIENT_QC_Completed		
		, CLIENT.MAILED_Completed	AS	CLIENT_MAILED_Completed

		, CLINIC.CT_BATCH_ID		AS 	CLINIC_CT_BATCH_ID
		, CLINIC.Tests_Expected		AS	CLINIC_Tests_Expected	
		, CLINIC.Tests_Keyed		AS	CLINIC_Tests_Keyed		
		, CLINIC.Tests_Imported		AS	CLINIC_Tests_Imported	
		, CLINIC.QC_Needed			AS	CLINIC_QC_Needed
		, CLINIC.QC_Completed		AS	CLINIC_QC_Completed		
		, CLINIC.MAILED_Completed	AS	CLINIC_MAILED_Completed

		, COALESCE(UNIT.CT_BATCH_ID, 0)		+	COALESCE(TRD.CT_BATCH_ID, 0)		+	COALESCE(CLIENT.CT_BATCH_ID, 0)		+	COALESCE(CLINIC.CT_BATCH_ID, 0)			AS 	TOTAL_CT_BATCH_ID
		, COALESCE(UNIT.Tests_Expected, 0)	+	COALESCE(TRD.Tests_Expected, 0)		+	COALESCE(CLIENT.Tests_Expected, 0)	+	COALESCE(CLINIC.Tests_Expected, 0)		AS	TOTAL_Tests_Expected	
		, COALESCE(UNIT.Tests_Keyed, 0)		+	COALESCE(TRD.Tests_Keyed, 0)		+	COALESCE(CLIENT.Tests_Keyed, 0)		+	COALESCE(CLINIC.Tests_Keyed, 0)			AS	TOTAL_Tests_Keyed		
		, COALESCE(UNIT.Tests_Imported, 0)	+	COALESCE(TRD.Tests_Imported, 0)		+	COALESCE(CLIENT.Tests_Imported, 0)	+	COALESCE(CLINIC.Tests_Imported, 0)		AS	TOTAL_Tests_Imported	
		, COALESCE(UNIT.QC_Needed, 0)		+	COALESCE(TRD.QC_Needed, 0)			+	COALESCE(CLIENT.QC_Needed, 0)		+	COALESCE(CLINIC.QC_Needed, 0)			AS	TOTAL_QC_Needed
		, COALESCE(UNIT.QC_Completed, 0)	+	COALESCE(TRD.QC_Completed, 0)		+	COALESCE(CLIENT.QC_Completed, 0)	+	COALESCE(CLINIC.QC_Completed, 0)		AS	TOTAL_QC_Completed		
		, COALESCE(UNIT.MAILED_Completed, 0)+	COALESCE(TRD.MAILED_Completed, 0)	+	COALESCE(CLIENT.MAILED_Completed, 0)+	COALESCE(CLINIC.MAILED_Completed, 0)	AS	TOTAL_MAILED_Completed
FROM
(
	SELECT DISTINCT WE
	FROM @TBL_ADD_A_LINE
) W
	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported
					, QC_Needed	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = 'UNIT'
		) UNIT ON UNIT.WE = W.WE

	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported	
					, QC_Needed	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = '3RD_PARTY'
		) TRD ON TRD.WE = W.WE

	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported	
					, QC_Needed	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = 'CLIENT'
		) CLIENT ON CLIENT.WE = W.WE

	LEFT JOIN
		(
			SELECT	WE
					, CT_BATCH_ID		
					, Tests_Expected	
					, Tests_Keyed		
					, Tests_Imported	
					, QC_Needed	
					, QC_Completed		
					, MAILED_Completed
			FROM @TBL_ADD_A_LINE
			WHERE Source_Type = 'CLINIC'
		) CLINIC ON CLINIC.WE = W.WE