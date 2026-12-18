INSERT INTO dbo.EXM_AudiometerDailyValidation ([Mod_Date_Time], [Mod_Usr_Name], [ValidationDate], [AudiometerInstrumentID], [BioSimulatorInstrumentID], [ClientID], [TechName], [WorkOrderNo], [MobileUnit]
											, [Response_Left500Hz], [Response_Left1kHz], [Response_Left2kHz], [Response_Left3kHz], [Response_Left4kHz], [Response_Left6kHz], [Response_Left8kHz], [Response_Left1kHzRT]
											, [Response_Right500Hz], [Response_Right1kHz], [Response_Right2kHz], [Response_Right3kHz], [Response_Right4kHz], [Response_Right6kHz], [Response_Right8kHz], [Response_Right1kHzRT]
											, [Baseline_Left500Hz], [Baseline_Left1kHz], [Baseline_Left2kHz], [Baseline_Left3kHz], [Baseline_Left4kHz], [Baseline_Left6kHz], [Baseline_Left8kHz], [Baseline_Left1kHzRT]
											, [Baseline_Right500Hz], [Baseline_Right1kHz], [Baseline_Right2kHz], [Baseline_Right3kHz], [Baseline_Right4kHz], [Baseline_Right6kHz], [Baseline_Right8kHz], [Baseline_Right1kHzRT]
											, [IsPass], [BaselineMasterID])
	SELECT	DISTINCT GETDATE()						AS Mod_Date_Time
			, SYSTEM_USER							AS Mod_Usr_Name
			, A.CheckDateTime						AS ValidationDate
			, AUD.INSTRUMENT_ID						AS AudiometerID
			, AB.INSTRUMENT_ID						AS BiosimulatorID
			, M.ClientID							AS ClientID
			, A.TechnicianName						AS TechName
			, M.WorkOrder							AS WorkOrderNo
			, NULL									AS MobileUnit
			, CheckThresholdLeftEar500Hz			AS Response_Left500Hz
			, CheckThresholdLeftEar1000Hz			AS Response_Left1kHz
			, CheckThresholdLeftEar2000Hz			AS Response_Left2kHz
			, CheckThresholdLeftEar3000Hz			AS Response_Left3kHz
			, CheckThresholdLeftEar4000Hz			AS Response_Left4kHz
			, CheckThresholdLeftEar6000Hz			AS Response_Left6kHz
			, CheckThresholdLeftEar8000Hz			AS Response_Left8kHz
			, CheckThresholdLeftEar1000Hz			AS Response_Left1kHzRT
			, CheckThresholdRightEar500Hz			AS Response_Right500Hz
			, CheckThresholdRightEar1000Hz			AS Response_Right1kHz
			, CheckThresholdRightEar2000Hz			AS Response_Right2kHz
			, CheckThresholdRightEar3000Hz			AS Response_Right3kHz
			, CheckThresholdRightEar4000Hz			AS Response_Right4kHz
			, CheckThresholdRightEar6000Hz			AS Response_Right6kHz
			, CheckThresholdRightEar8000Hz			AS Response_Right8kHz
			, CheckThresholdRightEar1000HzRetest	AS Response_Right1kHzRT
			, BaselineThresholdLeftEar500Hz			AS Baseline_Left500Hz
			, BaselineThresholdLeftEar1000Hz		AS Baseline_Left1kHz
			, BaselineThresholdLeftEar2000Hz		AS Baseline_Left2kHz
			, BaselineThresholdLeftEar3000Hz		AS Baseline_Left3kHz
			, BaselineThresholdLeftEar4000Hz		AS Baseline_Left4kHz
			, BaselineThresholdLeftEar6000Hz		AS Baseline_Left6kHz
			, BaselineThresholdLeftEar8000Hz		AS Baseline_Left8kHz
			, BaselineThresholdLeftEar1000Hz		AS Baseline_Left1kHzRT
			, BaselineThresholdRightEar500Hz		AS Baseline_Right500Hz
			, BaselineThresholdRightEar1000Hz		AS Baseline_Right1kHz
			, BaselineThresholdRightEar2000Hz		AS Baseline_Right2kHz
			, BaselineThresholdRightEar3000Hz		AS Baseline_Right3kHz
			, BaselineThresholdRightEar4000Hz		AS Baseline_Right4kHz
			, BaselineThresholdRightEar6000Hz		AS Baseline_Right6kHz
			, BaselineThresholdRightEar8000Hz		AS Baseline_Right8kHz
			, BaselineThresholdRightEar1000Hz		AS Baseline_Right1kHzRT
			, NULL									AS IsPass
			, BaselineMasterID						AS BaselineMasterID
	FROM DataTransferAccumulator.dbo.AudiometerCalibrationValidation A
		INNER JOIN DataTransferAccumulator.dbo.Manifest M 
				INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
													AND P.Status = 'Moved/Loaded'
													AND P.ProcessedName = 'HearingConservationCompleted'
			ON M.PayloadID = A.PayloadID
		-- AudiometerID
		INNER JOIN dbo.EXM_INSTRUMENT AUD ON AUD.EQUIP_ID = A.AudiometerID
									AND AUD.INSTRUMENT_TYPE = 'AUD'
		-- BiosimulatorID
		INNER JOIN dbo.EXM_INSTRUMENT AB ON AB.EQUIP_ID = A.BiosimulatorID
									AND AB.INSTRUMENT_TYPE = 'ABS'
