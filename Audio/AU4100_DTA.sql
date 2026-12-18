USE [DataTransferAccumulator]

DECLARE @PARM_CLIENTID			VARCHAR(12)
DECLARE @PARM_FACILITYID		VARCHAR(8000)
DECLARE @PARM_EVENTID			VARCHAR(20)

SET @PARM_CLIENTID			= '102096'
--SET @PARM_FACILITYID		= '242437'
SET @PARM_EVENTID			= '645106'


SELECT DISTINCT M.ClientID	AS ORG2_ID
		, O2.ORG_NAME		AS ORG2_NAME
		, O9.ORG_ID			AS ORG9_ID
		, O9.ORG_NAME		AS ORG9_NAME
FROM dbo.Manifest M
	INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = M.ClientID
	INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.COMPANY = O2.ORG_ID
										AND O9.INACTIVE = 0
WHERE M.ClientID = @PARM_CLIENTID
--	AND O9.ORG_ID IN (@PARM_FACILITYID)
	AND M.WorkOrder = @PARM_EVENTID
ORDER BY O9.ORG_NAME

	--=============================================================================================
	-- Hearing Calibration
	--=============================================================================================
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_CALIBRATION'))
	DROP TABLE #TBL_CALIBRATION;

	CREATE TABLE #TBL_CALIBRATION
	(
		PayloadID			INT
		, ORG2_ID			VARCHAR(12)
		, ORG2_NAME			VARCHAR(50)
		, ORG9_ID			VARCHAR(12)
		, ORG9_NAME		VARCHAR(50)
		, WO_No				VARCHAR(20)
		, TechName			VARCHAR(100)
		, AudioMeterID		VARCHAR(255)
		, BioBettyID		VARCHAR(255)
		, BaseLineID		INT
		, Manufacturer		VARCHAR(100)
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
	SELECT	DISTINCT M.PayloadID
				, M.ClientID			AS ORG2_ID
				, O2.ORG_NAME			AS ORG2_NAME
				, WOH.[Customer No_]	AS ORG9_ID
				, WOH.[Customer Name]	AS ORG9_NAME
				, M.WorkOrder			AS WO_No
				, HC.TechnicianName		AS TechName
				, HC.AudioMeterID		AS AudioMeterID
				, HC.BioSimulatorID		AS BioBettyID
				, HC.BaselineMasterID			AS BaselineID
				, I.MAKE						AS Manufacturer
				, I.MODEL						AS ModelNo
				, I.SERIAL_NUMBER				AS SerialNo
				, 'Current Test'				AS CAL_TYPE
				, HC.CheckDateTime				AS TestDate
				, ME.MaintDate					AS CalibrationDate
				, 1								AS ROWNO
				, COALESCE(HC.CheckThresholdLeftEar500Hz, 0)	AS LEFT_500HZ
				, COALESCE(HC.CheckThresholdLeftEar1000Hz, 0)	AS LEFT_1KHZ	
				, COALESCE(HC.CheckThresholdLeftEar2000Hz, 0)	AS LEFT_2KHZ	
				, COALESCE(HC.CheckThresholdLeftEar3000Hz, 0)	AS LEFT_3KHZ	
				, COALESCE(HC.CheckThresholdLeftEar4000Hz, 0)	AS LEFT_4KHZ	
				, COALESCE(HC.CheckThresholdLeftEar6000Hz, 0)	AS LEFT_6KHZ	
				, COALESCE(HC.CheckThresholdLeftEar8000Hz, 0)	AS LEFT_8KHZ	
				, COALESCE(HC.CheckThresholdRightEar500Hz, 0)	AS RIGHT_500HZ	
				, COALESCE(HC.CheckThresholdRightEar1000Hz, 0)	AS RIGHT_1KHZ	
				, COALESCE(HC.CheckThresholdRightEar2000Hz, 0)	AS RIGHT_2KHZ	
				, COALESCE(HC.CheckThresholdRightEar3000Hz, 0)	AS RIGHT_3KHZ	
				, COALESCE(HC.CheckThresholdRightEar4000Hz, 0)	AS RIGHT_4KHZ	
				, COALESCE(HC.CheckThresholdRightEar6000Hz, 0)	AS RIGHT_6KHZ	
				, COALESCE(HC.CheckThresholdRightEar8000Hz, 0)	AS RIGHT_8KHZ	
				, COALESCE(HC.CheckThresholdLeftEar1000HzRetest, 0)	AS RIGHT_1KHZRT
		FROM dbo.Manifest M
			INNER JOIN dbo.AudiometerCalibrationValidation HC ON HC.PayloadID = M.PayloadID
			INNER JOIN DataPipe_PROD.dbo.EXM_INSTRUMENT I 
					INNER JOIN FECF_AssetTracking.dbo.MaintenanceEvent ME ON ME.EquipID = I.EQUIP_ID
									and ME.RepairType = 'Calibration'
									and ME.isLatest = 1
				ON I.EQUIP_ID = HC.AudioMeterID
			INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = M.ClientID
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = M.WorkOrder COLLATE Latin1_General_100_CI_AS
		WHERE M.ClientID = @PARM_CLIENTID
			AND M.WorkOrder = @PARM_EVENTID

	INSERT INTO #TBL_CALIBRATION
		SELECT	T.PayloadID
				, T.ORG2_ID
				, T.ORG2_NAME
				, T.ORG9_ID
				, T.ORG9_NAME
				, T.WO_No
				, T.TechName
				, T.AudioMeterID
				, T.BioBettyID
				, T.BaselineID
				, T.Manufacturer
				, T.ModelNo
				, T.SerialNo
				, 'Baseline Test' AS CAL_TYPE
				, T.TestDate
				, T.CalibrationDate
				, 2								AS ROWNO
				, COALESCE(FAB.LeftEar500Hz, 0)	AS LEFT_500HZ
				, COALESCE(FAB.LeftEar1000Hz, 0)	AS LEFT_1KHZ	
				, COALESCE(FAB.LeftEar2000Hz, 0)	AS LEFT_2KHZ	
				, COALESCE(FAB.LeftEar3000Hz, 0)	AS LEFT_3KHZ	
				, COALESCE(FAB.LeftEar4000Hz, 0)	AS LEFT_4KHZ	
				, COALESCE(FAB.LeftEar6000Hz, 0)	AS LEFT_6KHZ	
				, COALESCE(FAB.LeftEar8000Hz, 0)	AS LEFT_8KHZ	
				, COALESCE(FAB.RightEar500Hz, 0)	AS RIGHT_500HZ	
				, COALESCE(FAB.RightEar1000Hz, 0)	AS RIGHT_1KHZ	
				, COALESCE(FAB.RightEar2000Hz, 0)	AS RIGHT_2KHZ	
				, COALESCE(FAB.RightEar3000Hz, 0)	AS RIGHT_3KHZ	
				, COALESCE(FAB.RightEar4000Hz, 0)	AS RIGHT_4KHZ	
				, COALESCE(FAB.RightEar6000Hz, 0)	AS RIGHT_6KHZ	
				, COALESCE(FAB.RightEar8000Hz, 0)	AS RIGHT_8KHZ	
				, COALESCE(FAB.RightEar1000HzRetest, 0)	AS RIGHT_1KHZRT	
		FROM #TBL_CALIBRATION T
			INNER JOIN dbo.FieldAudiometerBaseline FAB ON FAB.PayloadID = t.PayloadID
													--AND HC.AudiometerInstrumentID = T.AudioMeterID
													--AND HC.BioSimulatorInstrumentID = T.BioBettyID
													--AND HC.ValidationDate = T.TestDate

	-- Difference between Baseline and Current Calibration
	INSERT INTO #TBL_CALIBRATION
		SELECT	DISTINCT A.PayloadID
				, A.ORG2_ID
				, A.ORG2_NAME
				, A.ORG9_ID
				, A.ORG9_NAME
				, A.WO_No			
				, A.TechName		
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

	SELECT	DISTINCT ORG2_ID			
			, ORG2_NAME			
			, ORG9_ID			
			, ORG9_NAME		
			, WO_No				
			, TechName			
			, AudioMeterID		
			, BioBettyID		
			, BaseLineID		
			, Manufacturer		
			, ModelNo			
			, SerialNo			
			, CAL_TYPE			
			, TestDate			
			, CalibrationDate	
			, ROWNO				
			, LEFT_500HZ		
			, LEFT_1KHZ			
			, LEFT_2KHZ			
			, LEFT_3KHZ			
			, LEFT_4KHZ			
			, LEFT_6KHZ			
			, LEFT_8KHZ			
			, RIGHT_500HZ		
			, RIGHT_1KHZ		
			, RIGHT_2KHZ		
			, RIGHT_3KHZ		
			, RIGHT_4KHZ		
			, RIGHT_6KHZ		
			, RIGHT_8KHZ		
			, RIGHT_1KHZRT		
	FROM #TBL_CALIBRATION
	ORDER BY Manufacturer
			, ModelNo
			, SerialNo
			, ROWNO

/*
--=============================================================================================
-- Hearing Booth Checks
--=============================================================================================
SELECT	DISTINCT H.ORG2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, H.ORG9_ID
		, O9.ORG_NAME AS ORG9_NAME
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
FROM dbo.HEARING H
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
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
*/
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
/*
		) HANC 
			--INNER JOIN
			--	(
			--		SELECT	WorkOrderNo AS WO_No
			--				, AudiometerInstrumentID
			--				, AmbientNoiseListeningInstrumentID
			--				, CONVERT(DATETIME, CONVERT(DATE, [CertificationDT])) AS DTE
			--				--, MAX(CONVERT(TIME, [CertificationDT], 118)) AS MAX_CertificationDT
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
			ON HANC.WO_No = B.WO_No
				AND CONVERT(DATETIME, CONVERT(DATE, [CertificationDT])) = H.TEST_DATE
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
	INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
	LEFT OUTER JOIN dbo.EXM_INSTRUMENT AUD ON AUD.INSTRUMENT_ID = HANC.AudiometerInstrumentID
	LEFT OUTER JOIN dbo.EXM_INSTRUMENT ASB ON ASB.INSTRUMENT_ID = HANC.AmbientNoiseListeningInstrumentID
WHERE H.ORG2_ID = @PARM_CLIENTID
	AND H.ORG9_ID IN (@PARM_FACILITYID)
	AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	AND HANC.[CertificationDT] IS NOT NULL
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