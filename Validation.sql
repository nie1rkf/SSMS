SELECT X1.WorkOrder
		, X1.AudiometerID
		, X1.CheckDateTime
		, X1.NEXT_CheckDateTime
		, T.TestDateTime
		, CASE WHEN T.TestDateTime BETWEEN X1.CheckDateTime AND X1.NEXT_CheckDateTime THEN 1 ELSE 0 END AS Verified_Validation
FROM
(
	SELECT	M.WorkOrder
		, H.PayloadID
		, H.TestDateTime
		, HC.AudiometerID
		, HC.CheckDateTime
	FROM DataTransferAccumulator.dbo.Manifest M
		INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
							AND P.ProcessedName = 'HearingConservationCompleted'
							AND P.Status <> 'Duplicate'
		INNER JOIN DataTransferAccumulator.dbo.HearingTestResults H ON H.PayloadID = M.PayloadID
		INNER JOIN [DataTransferAccumulator].[dbo].[AudiometerCalibrationValidation] HC ON HC.PayloadID = M.PayloadID
	WHERE M.WorkOrder = '676720'
) T
	INNER JOIN
		(
			SELECT WorkOrder
					, AudiometerID
					, CheckDateTime
					, CASE WHEN NEXT_CheckDateTime IS NULL THEN DATEADD(HOUR, 12, CheckDateTime) ELSE NEXT_CheckDateTime END AS NEXT_CheckDateTime
			FROM 
			(
				SELECT	DISTINCT M.WorkOrder
						, HC.AudiometerID
						, HC.CheckDateTime
						, LEAD(CheckDateTime) OVER (PARTITION BY WorkOrder, AudiometerID ORDER BY CheckDateTime) AS NEXT_CheckDateTime
				FROM DataTransferAccumulator.dbo.Manifest M
					INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
										AND P.ProcessedName = 'HearingConservationCompleted'
										AND P.Status <> 'Duplicate'
					INNER JOIN [DataTransferAccumulator].[dbo].[AudiometerCalibrationValidation] HC ON HC.PayloadID = M.PayloadID
				WHERE M.WorkOrder = '676720'
			) X
			WHERE CheckDateTime <> NEXT_CheckDateTime OR NEXT_CheckDateTime IS NULL
		) X1 ON X1.WorkOrder = T.WorkOrder
			AND X1.AudiometerID = T.AudiometerID
			AND X1.CheckDateTime = T.CheckDateTime
ORDER BY T.AudiometerID, T.TestDateTime