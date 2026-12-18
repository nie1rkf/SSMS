-- SQL Job - UPDATE Matt_KickingTheCanDownTheRoad

CREATE proc [dbo].[EXM_Matt_KickingTheCanDownTheRoad]
AS
BEGIN 
	UPDATE V
	SET V.[Baseline_Left500Hz]		= X.[Baseline_Left500Hz]
		, V.[Baseline_Left1kHz]		= X.[Baseline_Left1kHz]
		, V.[Baseline_Left2kHz]		= X.[Baseline_Left2kHz]
		, V.[Baseline_Left3kHz]		= X.[Baseline_Left3kHz]
		, V.[Baseline_Left4kHz]		= X.[Baseline_Left4kHz]
		, V.[Baseline_Left6kHz]		= X.[Baseline_Left6kHz]
		, V.[Baseline_Left8kHz]		= X.[Baseline_Left8kHz]
		, V.[Baseline_Left1kHzRT]	= X.[Baseline_Left1kHzRT]
		, V.[Baseline_Right500Hz]	= X.[Baseline_Right500Hz]
		, V.[Baseline_Right1kHz]	= X.[Baseline_Right1kHz]
		, V.[Baseline_Right2kHz]	= X.[Baseline_Right2kHz]
		, V.[Baseline_Right3kHz]	= X.[Baseline_Right3kHz]
		, V.[Baseline_Right4kHz]	= X.[Baseline_Right4kHz]
		, V.[Baseline_Right6kHz]	= X.[Baseline_Right6kHz]
		, V.[Baseline_Right8kHz]	= X.[Baseline_Right8kHz]
		, V.[Baseline_Right1kHzRT]	= X.[Baseline_Right1kHzRT]
	--select *
	FROM dbo.EXM_AudiometerDailyValidation V
		INNER JOIN
			(
				SELECT DISTINCT	M.WorkOrder
						, A.[AudiometerID]
						, AUD.INSTRUMENT_ID AS AudiometerInstrumentID
						, A.[BiosimulatorID]
						, AB.INSTRUMENT_ID	AS BioSimulatorInstrumentID
						, CONVERT(DATETIME, CONVERT(DATE, A.[CheckDateTime])) AS ValidationDate
						, A.[CalibrationValidated]
						, A.[TechnicianName]
						, A.[BaselineMasterID]
						, A.[BaselineThresholdLeftEar500Hz]			AS [Baseline_Left500Hz]
						, A.[BaselineThresholdLeftEar1000Hz]		AS [Baseline_Left1kHz]
						, A.[BaselineThresholdLeftEar2000Hz]		AS [Baseline_Left2kHz]
						, A.[BaselineThresholdLeftEar3000Hz]		AS [Baseline_Left3kHz]
						, A.[BaselineThresholdLeftEar4000Hz]		AS [Baseline_Left4kHz]
						, A.[BaselineThresholdLeftEar6000Hz]		AS [Baseline_Left6kHz]
						, A.[BaselineThresholdLeftEar8000Hz]		AS [Baseline_Left8kHz]
						, A.[BaselineThresholdLeftEar1000HzRetest]	AS [Baseline_Left1kHzRT]
						, A.[BaselineThresholdRightEar500Hz]		AS [Baseline_Right500Hz]
						, A.[BaselineThresholdRightEar1000Hz]		AS [Baseline_Right1kHz]
						, A.[BaselineThresholdRightEar2000Hz]		AS [Baseline_Right2kHz]
						, A.[BaselineThresholdRightEar3000Hz]		AS [Baseline_Right3kHz]
						, A.[BaselineThresholdRightEar4000Hz]		AS [Baseline_Right4kHz]
						, A.[BaselineThresholdRightEar6000Hz]		AS [Baseline_Right6kHz]
						, A.[BaselineThresholdRightEar8000Hz]		AS [Baseline_Right8kHz]
						, A.[BaselineThresholdRightEar1000HzRetest]	AS [Baseline_Right1kHzRT]
				FROM [DataTransferAccumulator].[dbo].[AudiometerCalibrationValidation] A
					INNER JOIN DataTransferAccumulator.dbo.Manifest M ON M.PayloadID = A.PayloadID
					INNER JOIN dbo.EXM_INSTRUMENT AUD ON AUD.EQUIP_ID = A.AudiometerID
					INNER JOIN dbo.EXM_INSTRUMENT AB ON AB.EQUIP_ID = A.[BiosimulatorID]
			) X ON X.AudiometerInstrumentID = V.AudiometerInstrumentID
				AND X.BioSimulatorInstrumentID = V.BioSimulatorInstrumentID
				AND X.ValidationDate = V.ValidationDate
	WHERE V.Baseline_Left500Hz IS NULL
END
GO


