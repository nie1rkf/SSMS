DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_EVENTID		VARCHAR(20)

SET @PARM_CLIENTID		= '113020'
SET @PARM_CLIENTID		= '112984'
--SET @PARM_START		= '8/22/2024'
--SET @PARM_STOP		= '8/22/2024'
SET @PARM_EVENTID		= '707491' 
SET @PARM_EVENTID		= '710983' 
--select * from dbo.EXM_ORGINFO where ORG_ID = '102387'
--select * from dbo.BATCH where WO_No = '496542'
/*
	--=============================================================================================
	-- XM_ORG9_Grouping
	--=============================================================================================
	SELECT DISTINCT H.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, H.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
	FROM dbo.HEARING H
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
		INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
	WHERE H.ORG2_ID = @PARM_CLIENTID
		AND H.ORG9_ID IN (@PARM_FACILITYID)
		AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	ORDER BY O9.ORG_NAME
*/

	--=============================================================================================
	-- Hearing Calibration
	--=============================================================================================
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_CALIBRATION'))
	DROP TABLE #TBL_CALIBRATION;

	CREATE TABLE #TBL_CALIBRATION
	(
		ORG2_ID				VARCHAR(12)
		, ORG2_NAME			VARCHAR(50)
		, ORG9_ID			VARCHAR(12)
		, ORG9_NAME			VARCHAR(50)
		, WO_No				VARCHAR(20)
		, AudioMeterID		VARCHAR(255)
		, BioBettyID		VARCHAR(255)
		, BaseLineID		INT
		, Manufacturer		VARCHAR(50)
		, ModelNo			VARCHAR(50)
		, SerialNo			VARCHAR(50)
		, CAL_TYPE			VARCHAR(50)
		, TestDate			DATETIME
		, CalibrationDate	DATETIME
		, ROWNO				INT
		, LEFT_500HZ		INT
		, LEFT_1KHZ			INT
		, LEFT_2KHZ			INT
		, LEFT_3KHZ			INT
		, LEFT_4KHZ			INT
		, LEFT_6KHZ			INT
		, LEFT_8KHZ			INT
		, RIGHT_500HZ		INT
		, RIGHT_1KHZ		INT
		, RIGHT_2KHZ		INT
		, RIGHT_3KHZ		INT
		, RIGHT_4KHZ		INT
		, RIGHT_6KHZ		INT
		, RIGHT_8KHZ		INT
		, RIGHT_1KHZRT		INT
	)

	INSERT INTO #TBL_CALIBRATION
		SELECT	DISTINCT C.[Company No_]		AS ORG2_ID
				, C.[Company Name]				AS ORG2_NAME
				, WOH.[Customer No_]			AS ORG9_ID
				, WOH.[Customer Name]			AS ORG9_NAME
				, WOH.No_						AS WO_No
				, HC.AudiometerInstrumentID		AS AudioMeterID
				, HC.BioSimulatorInstrumentID	AS BioBettyID
				, HC.BaselineMasterID			AS BaselineID
				, AUD.MAKE						AS Manufacturer
				, AUD.MODEL						AS ModelNo
				, AUD.SERIAL_NUMBER				AS SerialNo
				, 'Current Test'				AS CAL_TYPE
				, HC.ValidationDate				AS TestDate
				, ME.CmpDate					AS CalibrationDate
				, 2								AS ROWNO
				, COALESCE(HC.Response_Left500Hz, 0)	AS LEFT_500HZ
				, COALESCE(HC.Response_Left1kHz, 0)		AS LEFT_1KHZ	
				, COALESCE(HC.Response_Left2kHz, 0)		AS LEFT_2KHZ	
				, COALESCE(HC.Response_Left3kHz, 0)		AS LEFT_3KHZ	
				, COALESCE(HC.Response_Left4kHz, 0)		AS LEFT_4KHZ	
				, COALESCE(HC.Response_Left6kHz, 0)		AS LEFT_6KHZ	
				, COALESCE(HC.Response_Left8kHz, 0)		AS LEFT_8KHZ	
				, COALESCE(HC.Response_Right500Hz, 0)	AS RIGHT_500HZ	
				, COALESCE(HC.Response_Right1kHz, 0)	AS RIGHT_1KHZ	
				, COALESCE(HC.Response_Right2kHz, 0)	AS RIGHT_2KHZ	
				, COALESCE(HC.Response_Right3kHz, 0)	AS RIGHT_3KHZ	
				, COALESCE(HC.Response_Right4kHz, 0)	AS RIGHT_4KHZ	
				, COALESCE(HC.Response_Right6kHz, 0)	AS RIGHT_6KHZ	
				, COALESCE(HC.Response_Right8kHz, 0)	AS RIGHT_8KHZ	
				, COALESCE(HC.Response_Right1kHzRT, 0)	AS RIGHT_1KHZRT
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
			LEFT OUTER JOIN dbo.EXM_AudiometerDailyValidation HC 
					INNER JOIN
						(
							SELECT	AudiometerInstrumentID	AS AudioMeterID
									, BioSimulatorInstrumentID	AS BioBettyID
									, CONVERT(DATETIME, CONVERT(DATE, ValidationDate))	AS DTE
									, MAX(ValidationDate)		AS MAX_TestDate
							FROM dbo.EXM_AudiometerDailyValidation
							GROUP BY AudiometerInstrumentID	
									, BioSimulatorInstrumentID
									, CONVERT(DATETIME, CONVERT(DATE, ValidationDate))
						) M ON M.AudioMeterID = HC.AudiometerInstrumentID
							AND M.BioBettyID = HC.BioSimulatorInstrumentID
							AND M.DTE = CONVERT(DATETIME, CONVERT(DATE, HC.ValidationDate))
							AND M.MAX_TestDate = HC.ValidationDate
					LEFT OUTER JOIN dbo.EXM_INSTRUMENT AUD ON AUD.INSTRUMENT_ID = HC.AudiometerInstrumentID
					INNER JOIN FECF_AssetTracking.dbo.MaintenanceEvent ME ON ME.EquipID = AUD.EQUIP_ID
																	AND ME.RepairType = 'Calibration'
																	AND ME.isLatest = 1
			ON HC.WorkOrderNo = WOH.No_ COLLATE Latin1_General_100_CI_AS
		WHERE C.[Company No_] = @PARM_CLIENTID
		--AND WOH.[Customer No_] IN (@PARM_FACILITYID)
		AND (CONVERT(DATETIME, CONVERT(DATE, HC.ValidationDate)) BETWEEN @PARM_START AND @PARM_STOP
			OR WOH.No_ = @PARM_EVENTID)

	--SELECT * FROM #TBL_CALIBRATION

	INSERT INTO #TBL_CALIBRATION
		SELECT	T.ORG2_ID
				, T.ORG2_NAME
				, T.ORG9_ID
				, T.ORG9_NAME
				, T.WO_No
				, T.AudioMeterID
				, T.BioBettyID
				, T.BaselineID
				, T.Manufacturer
				, T.ModelNo
				, T.SerialNo
				, 'Baseline Test' AS CAL_TYPE
				, T.TestDate
				, T.CalibrationDate
				, 1								AS ROWNO
				, COALESCE(HC.Baseline_Left500Hz, 0)	AS LEFT_500HZ
				, COALESCE(HC.Baseline_Left1kHz	, 0)	AS LEFT_1KHZ	
				, COALESCE(HC.Baseline_Left2kHz	, 0)	AS LEFT_2KHZ	
				, COALESCE(HC.Baseline_Left3kHz	, 0)	AS LEFT_3KHZ	
				, COALESCE(HC.Baseline_Left4kHz	, 0)	AS LEFT_4KHZ	
				, COALESCE(HC.Baseline_Left6kHz	, 0)	AS LEFT_6KHZ	
				, COALESCE(HC.Baseline_Left8kHz	, 0)	AS LEFT_8KHZ	
				, COALESCE(HC.Baseline_Right500Hz, 0)	AS RIGHT_500HZ	
				, COALESCE(HC.Baseline_Right1kHz, 0)	AS RIGHT_1KHZ	
				, COALESCE(HC.Baseline_Right2kHz, 0)	AS RIGHT_2KHZ	
				, COALESCE(HC.Baseline_Right3kHz, 0)	AS RIGHT_3KHZ	
				, COALESCE(HC.Baseline_Right4kHz, 0)	AS RIGHT_4KHZ	
				, COALESCE(HC.Baseline_Right6kHz, 0)	AS RIGHT_6KHZ	
				, COALESCE(HC.Baseline_Right8kHz, 0)	AS RIGHT_8KHZ	
				, COALESCE(HC.Baseline_Right1kHzRT, 0)	AS RIGHT_1KHZRT	
		FROM #TBL_CALIBRATION T
			INNER JOIN dbo.EXM_AudiometerDailyValidation HC on HC.WorkOrderNo = T.WO_No
													AND HC.AudiometerInstrumentID = T.AudioMeterID
													AND HC.BioSimulatorInstrumentID = T.BioBettyID
													AND HC.ValidationDate = T.TestDate

	-- Difference between Baseline and Current Calibration
	INSERT INTO #TBL_CALIBRATION
		SELECT	DISTINCT A.ORG2_ID
				, A.ORG2_NAME
				, A.ORG9_ID
				, A.ORG9_NAME
				, A.WO_No			
				, A.AudioMeterID
				, A.BioBettyID
				, A.BaseLineID
				, A.Manufacturer
				, A.ModelNo
				, A.SerialNo
				, 'Change'		AS CAL_TYPE		
				, A.TestDate	AS TestDate
				, A.CalibrationDate
				, 9				AS ROWNO
				, A.LEFT_500HZ - B.LEFT_500HZ	AS DIFF_LEFT_500HZ
				, A.LEFT_1KHZ - B.LEFT_1KHZ		AS DIFF_LEFT_1KHZ
				, A.LEFT_2KHZ - B.LEFT_2KHZ		AS DIFF_LEFT_2KHZ
				, A.LEFT_3KHZ - B.LEFT_3KHZ		AS DIFF_LEFT_3KHZ
				, A.LEFT_4KHZ - B.LEFT_4KHZ		AS DIFF_LEFT_4KHZ
				, A.LEFT_6KHZ - B.LEFT_6KHZ		AS DIFF_LEFT_6KHZ
				, A.LEFT_8KHZ - B.LEFT_8KHZ		AS DIFF_LEFT_8KHZ
				, A.RIGHT_500HZ - B.RIGHT_500HZ AS DIFF_RIGHT_500HZ
				, A.RIGHT_1KHZ - B.RIGHT_1KHZ	AS DIFF_RIGHT_1KHZ
				, A.RIGHT_2KHZ - B.RIGHT_2KHZ	AS DIFF_RIGHT_2KHZ
				, A.RIGHT_3KHZ - B.RIGHT_3KHZ	AS DIFF_RIGHT_3KHZ
				, A.RIGHT_4KHZ - B.RIGHT_4KHZ	AS DIFF_RIGHT_4KHZ
				, A.RIGHT_6KHZ - B.RIGHT_6KHZ	AS DIFF_RIGHT_6KHZ
				, A.RIGHT_8KHZ - B.RIGHT_8KHZ	AS DIFF_RIGHT_8KHZ
				, A.RIGHT_1KHZRT - B.RIGHT_1KHZRT AS DIFF_RIGHT_1KHZRT
		FROM #TBL_CALIBRATION A
			INNER JOIN #TBL_CALIBRATION B ON B.AudioMeterID = A.AudioMeterID
										AND B.BioBettyID = A.BioBettyID
										AND B.ROWNO = 1
		WHERE A.ROWNO = 2

	SELECT * FROM #TBL_CALIBRATION where AudioMeterID = '205558'

/*
--=============================================================================================
-- Hearing Booth Checks
--=============================================================================================
SELECT	DISTINCT C.[Company No_] AS ORG2_ID
		, O2.ORG_NAME			AS ORG2_NAME
		, WOH.[Cust No]			AS ORG9_ID
		, O9.ORG_NAME			AS ORG9_NAME
		, FORMAT(HANC.[CertificationDT], 'M/dd/yyyy HH:mm') AS [CertificationDT]
		, HANC.[AudiometerInstrumentID]
		, AUD.MODEL + ' ' + AUD.SERIAL_NUMBER AS Audiometer
		, HANC.[AmbientNoiseListeningInstrumentID]
		, ASB.MODEL + ' ' + ASB.SERIAL_NUMBER AS AmbientCalibration
		, HANC.Category
		, HANC.ROWNO
		, HANC.Level500Hz
		, HANC.Level1Khz	
		, HANC.Level2Khz	
		, HANC.Level4Khz	
		, HANC.Level8Khz	
FROM EXM_NAVISION.dbo.uv_WO_Header WOH
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Cust No]
	LEFT OUTER JOIN 
		(
			SELECT	WorkOrderNo AS WO_No
					, CertificationDT
					, 'Allowed Level' AS Category
					, 1 AS ROWNO
					, AudiometerInstrumentID
					, AmbientNoiseListeningInstrumentID
					, NoiseMonitorCalibratorInstrumentID
					, AllowedLevel500Hz	AS Level500Hz
					, AllowedLevel1Khz	AS Level1Khz	
					, AllowedLevel2Khz	AS Level2Khz	
					, AllowedLevel4Khz	AS Level4Khz	
					, AllowedLevel8Khz	AS Level8Khz	
			FROM dbo.EXM_HEARING_AMBIENT_NOISE_CERTIFICATION
			WHERE IsPass = 1

			UNION ALL
			SELECT	WorkOrderNo AS WO_No
					, CertificationDT
					, 'Measured Level' AS Category
					, 2 AS ROWNO
					, AudiometerInstrumentID
					, AmbientNoiseListeningInstrumentID
					, NoiseMonitorCalibratorInstrumentID
					, MeasuredLevel500Hz	AS Level500Hz
					, MeasuredLevel1Khz		AS Level1Khz	
					, MeasuredLevel2Khz		AS Level2Khz	
					, MeasuredLevel4Khz		AS Level4Khz	
					, MeasuredLevel8Khz		AS Level8Khz	
			FROM dbo.EXM_HEARING_AMBIENT_NOISE_CERTIFICATION
			WHERE IsPass = 1
			
/*
			UNION ALL
			SELECT	WorkOrderNo AS WO_No
					, CertificationDT
					, 'Meter Floor' AS Category
					, AudiometerInstrumentID
					, AmbientNoiseListeningInstrumentID
					, NoiseMonitorCalibratorInstrumentID
					, MeterFloor500Hz AS Level500Hz
					, MeterFloor1Khz  AS Level1Khz	
					, MeterFloor2Khz  AS Level2Khz	
					, MeterFloor4Khz  AS Level4Khz	
					, MeterFloor8Khz  AS Level8Khz	
			FROM dbo.EXM_HEARING_AMBIENT_NOISE_CERTIFICATION
			WHERE IsPass = 1
*/
		) HANC 
			--INNER JOIN
			--	(
			--		SELECT	WorkOrderNo AS WO_No
			--				, AudiometerInstrumentID
			--				, AmbientNoiseListeningInstrumentID
			--				, CONVERT(DATETIME, CONVERT(DATE, [CertificationDT])) AS DTE
			--				, MAX([CertificationDT]) AS MAX_CertificationDT
			--		FROM dbo.EXM_HEARING_AMBIENT_NOISE_CERTIFICATION
			--		GROUP BY WorkOrderNo
			--				, AudiometerInstrumentID
			--				, AmbientNoiseListeningInstrumentID
			--				, CONVERT(DATETIME, CONVERT(DATE, [CertificationDT]))
			--	) M ON M.WO_No = HANC.WO_No
			--		 AND M.AudiometerInstrumentID = HANC.AudiometerInstrumentID
			--		 AND M.AmbientNoiseListeningInstrumentID = HANC.AmbientNoiseListeningInstrumentID
			--		 AND M.DTE = CONVERT(DATETIME, CONVERT(DATE, HANC.[CertificationDT]))
			--		 AND M.MAX_CertificationDT = HANC.CertificationDT
			ON HANC.WO_No = WOH.WO_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = C.[Company No_] COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = WOH.[Cust No] COLLATE Latin1_General_100_CI_AS
	LEFT OUTER JOIN dbo.EXM_INSTRUMENT AUD ON AUD.INSTRUMENT_ID = HANC.AudiometerInstrumentID
	LEFT OUTER JOIN dbo.EXM_INSTRUMENT ASB ON ASB.INSTRUMENT_ID = HANC.AmbientNoiseListeningInstrumentID
WHERE C.[Company No_] = @PARM_CLIENTID
	AND WOH.[Cust No] IN (@PARM_FACILITYID)
	AND CONVERT(DATETIME, CONVERT(DATE, HANC.[CertificationDT])) BETWEEN @PARM_START AND @PARM_STOP
	AND HANC.Category IS NOT NULL
*/
/*
--=============================================================================================
-- Equipment Identification
--=============================================================================================

SELECT DISTINCT H.ORG2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, H.ORG9_ID
		, O9.ORG_NAME AS ORG9_NAME
		, COALESCE(EI.MODEL, I.MAKE_MODEL) AS MAKE_MODEL
		, COALESCE(EI.SERIAL_NUMBER, I.SERIAL_NUMBER) AS SERIAL_NUMBER
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
	LEFT OUTER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = H.INSTRUMENT_ID
	LEFT OUTER JOIN dbo.EXM_INSTRUMENT EI ON EI.INSTRUMENT_ID = H.EXM_Instrument_ID
WHERE H.ORG2_ID = @PARM_CLIENTID
	--AND H.ORG9_ID IN (@PARM_FACILITYID)
	AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	AND COALESCE(EI.MODEL, I.MAKE_MODEL) IS NOT NULL
ORDER BY O9.ORG_NAME
		, COALESCE(EI.MODEL, I.MAKE_MODEL)
		,  COALESCE(EI.SERIAL_NUMBER, I.SERIAL_NUMBER)

*/