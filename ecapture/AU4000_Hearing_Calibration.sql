DECLARE @PARM_EVENTID	VARCHAR(20)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_EVENTID = '603069'
SET @PARM_START	= '2022-02-15'	
SET @PARM_STOP	= '2022-02-18'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_CALIBRATION'))
DROP TABLE #TBL_CALIBRATION;

CREATE TABLE #TBL_CALIBRATION
(
	WO_No				VARCHAR(20)
	, TechName			VARCHAR(100)
	, SeatNumber		INT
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
	SELECT	WO.WorkOrderNo AS WO_No
			, HC.TechName
			, HC.SeatNumber
			, HC.AudioMeterID
			, HC.BioBettyID
			, COALESCE(HC.BaselineID, HBF.ID) AS BaselineID
			, E.Manufacturer
			, E.ModelNo
			, E.SerialNo
			, 'Current Test' AS CAL_TYPE
			, HC.CalibrationDate AS TestDate
			, E.CalibrationDate
			, 2					AS ROWNO
			, COALESCE(HC.Left500Hz	, 0)	AS LEFT_500HZ
			, COALESCE(HC.Left1kHz	, 0)	AS LEFT_1KHZ	
			, COALESCE(HC.Left2kHz	, 0)	AS LEFT_2KHZ	
			, COALESCE(HC.Left3kHz	, 0)	AS LEFT_3KHZ	
			, COALESCE(HC.Left4kHz	, 0)	AS LEFT_4KHZ	
			, COALESCE(HC.Left6kHz	, 0)	AS LEFT_6KHZ	
			, COALESCE(HC.Left8kHz	, 0)	AS LEFT_8KHZ	
			, COALESCE(HC.Right500Hz, 0)	AS RIGHT_500HZ	
			, COALESCE(HC.Right1kHz	, 0)	AS RIGHT_1KHZ	
			, COALESCE(HC.Right2kHz	, 0)	AS RIGHT_2KHZ	
			, COALESCE(HC.Right3kHz	, 0)	AS RIGHT_3KHZ	
			, COALESCE(HC.Right4kHz	, 0)	AS RIGHT_4KHZ	
			, COALESCE(HC.Right6kHz	, 0)	AS RIGHT_6KHZ	
			, COALESCE(HC.Right8kHz	, 0)	AS RIGHT_8KHZ	
			, COALESCE(HC.Right1kHzRT, 0)	AS RIGHT_1KHZRT
	FROM dbo.WORKORDER WO
		INNER JOIN dbo.HEARING_CALIBRATION HC 
				LEFT OUTER JOIN dbo.HEARING_BASELINE_FIELD HBF ON HBF.ID = HC.BaselineDefaultID
			ON HC.WorkOrderID = WO.ID
		INNER JOIN dbo.EQUIPMENT_DATA E ON E.EquipID = HC.AudioMeterID
									AND E.Inactive = 0
	WHERE WO.WorkOrderNo = @PARM_EVENTID
		AND CONVERT(DATETIME, CONVERT(DATE, HC.CalibrationDate)) BETWEEN @PARM_START AND @PARM_STOP

--select * from #TBL_CALIBRATION order by TestDate, SeatNumber

INSERT INTO #TBL_CALIBRATION
	SELECT	T.WO_No
			, T.TechName
			, T.SeatNumber
			, T.AudioMeterID
			, T.BioBettyID
			, X.BaseLineID
			, E.Manufacturer
			, E.ModelNo
			, E.SerialNo
			, 'Baseline Test' AS CAL_TYPE
			, T.TestDate	AS TestDate
			, T.CalibrationDate
			, 1		AS ROWNO
			, X.LEFT_500HZ
			, X.LEFT_1KHZ	
			, X.LEFT_2KHZ	
			, X.LEFT_3KHZ	
			, X.LEFT_4KHZ	
			, X.LEFT_6KHZ	
			, X.LEFT_8KHZ	
			, X.RIGHT_500HZ	
			, X.RIGHT_1KHZ	
			, X.RIGHT_2KHZ	
			, X.RIGHT_3KHZ	
			, X.RIGHT_4KHZ	
			, X.RIGHT_6KHZ	
			, X.RIGHT_8KHZ	
			, X.RIGHT_1KHZRT
	FROM #TBL_CALIBRATION T
		INNER JOIN
			(
				SELECT	HB.ID AS BaseLineID
						, CONVERT(DATETIME, HB.CalibrationDate) AS Test_Date
						, COALESCE(HB.Left500Hz, 0)		AS LEFT_500HZ
						, COALESCE(HB.Left1kHz, 0)		AS LEFT_1KHZ	
						, COALESCE(HB.Left2kHz, 0)		AS LEFT_2KHZ	
						, COALESCE(HB.Left3kHz, 0)		AS LEFT_3KHZ	
						, COALESCE(HB.Left4kHz, 0)		AS LEFT_4KHZ	
						, COALESCE(HB.Left6kHz, 0)		AS LEFT_6KHZ	
						, COALESCE(HB.Left8kHz, 0)		AS LEFT_8KHZ	
						, COALESCE(HB.Right500Hz, 0)	AS RIGHT_500HZ	
						, COALESCE(HB.Right1kHz, 0)		AS RIGHT_1KHZ	
						, COALESCE(HB.Right2kHz, 0)		AS RIGHT_2KHZ	
						, COALESCE(HB.Right3kHz, 0)		AS RIGHT_3KHZ	
						, COALESCE(HB.Right4kHz, 0)		AS RIGHT_4KHZ	
						, COALESCE(HB.Right6kHz, 0)		AS RIGHT_6KHZ	
						, COALESCE(HB.Right8kHz, 0)		AS RIGHT_8KHZ	
						, COALESCE(HB.Right1kHzRT, 0)	AS RIGHT_1KHZRT
				FROM dbo.HEARING_BASELINE HB
					INNER JOIN
						(
							SELECT	AudioMeterID
									, BioBettyID
									, MAX(CalibrationDate) AS MAX_BaselineDate
							FROM dbo.HEARING_BASELINE
							GROUP BY AudioMeterID
									, BioBettyID
						) M ON M.AudioMeterID = HB.AudioMeterID
							AND M.BioBettyID = HB.BioBettyID
							AND M.MAX_BaselineDate = HB.CalibrationDate
		
				UNION ALL
				SELECT	HBF.ID AS BaseLineID
						, CONVERT(DATETIME, HBF.CalibrationDate) AS Test_Date
						, COALESCE(HBF.Left500Hz, 0)	AS LEFT_500HZ
						, COALESCE(HBF.Left1kHz, 0)		AS LEFT_1KHZ	
						, COALESCE(HBF.Left2kHz, 0)		AS LEFT_2KHZ	
						, COALESCE(HBF.Left3kHz, 0)		AS LEFT_3KHZ	
						, COALESCE(HBF.Left4kHz, 0)		AS LEFT_4KHZ	
						, COALESCE(HBF.Left6kHz, 0)		AS LEFT_6KHZ	
						, COALESCE(HBF.Left8kHz, 0)		AS LEFT_8KHZ	
						, COALESCE(HBF.Right500Hz, 0)	AS RIGHT_500HZ	
						, COALESCE(HBF.Right1kHz, 0)	AS RIGHT_1KHZ	
						, COALESCE(HBF.Right2kHz, 0)	AS RIGHT_2KHZ	
						, COALESCE(HBF.Right3kHz, 0)	AS RIGHT_3KHZ	
						, COALESCE(HBF.Right4kHz, 0)	AS RIGHT_4KHZ	
						, COALESCE(HBF.Right6kHz, 0)	AS RIGHT_6KHZ	
						, COALESCE(HBF.Right8kHz, 0)	AS RIGHT_8KHZ	
						, COALESCE(HBF.Right1kHzRT, 0)	AS RIGHT_1KHZRT
				FROM dbo.HEARING_BASELINE_FIELD HBF
					INNER JOIN
						(
							SELECT	AudioMeterID
									, BioBettyID
									, MAX(CalibrationDate) AS MAX_BaselineDate
							FROM dbo.HEARING_BASELINE_FIELD
							GROUP BY AudioMeterID
									, BioBettyID
						) M ON M.AudioMeterID = HBF.AudioMeterID
							AND M.BioBettyID = HBF.BioBettyID
							AND M.MAX_BaselineDate = HBF.CalibrationDate
			) X ON X.BaseLineID = T.BaseLineID
		INNER JOIN dbo.EQUIPMENT_DATA E ON E.EquipID = T.AudioMeterID
									AND E.Inactive = 0

		
-- Difference between Baseline and Current Calibration
INSERT INTO #TBL_CALIBRATION
	SELECT	DISTINCT A.WO_No			
			, A.TechName		
			, A.SeatNumber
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

--SELECT * FROM #TBL_CALIBRATION ORDER BY AudioMeterID, TestDate, ROWNO



SELECT DISTINCT CONVERT(DATETIME, CONVERT(DATE, HANC.ModifiedDT)) AS TestDate
		, HANC.BioSimulatorId
		, HANC.AmbientNoiseMonitorId
		, HANC.NoiseMonitorCalibratorId
		, HANC.MeasuredLevel500Hz
		, HANC.MeasuredLevel1Khz
		, HANC.MeasuredLevel2Khz
		, HANC.MeasuredLevel4Khz
		, HANC.MeasuredLevel8Khz
FROM dbo.EXAM_HEARING H
	INNER JOIN dbo.PATIENT_WORKORDER PWO
			INNER JOIN dbo.WORKORDER WO ON WO.ID = PWO.WorkOrderID
			INNER JOIN dbo.PATIENT_WORKORDER_STATUS PWS ON PWS.PatientWorkOrderId = PWO.ID
							AND PWS.StatusCode <> 'Error Delete'
		ON PWO.ID = H.PatientWorkOrderID
	INNER JOIN dbo.HEARING_AMBIENT_NOISE_CERTIFICATION HANC ON CONVERT(DATETIME, CONVERT(DATE, HANC.ModifiedDT)) = CONVERT(DATETIME, CONVERT(DATE, H.TestDT))
WHERE WO.WorkOrderNo = @PARM_EVENTID
	AND CONVERT(DATETIME, CONVERT(DATE, HANC.ModifiedDT)) BETWEEN @PARM_START AND @PARM_STOP
