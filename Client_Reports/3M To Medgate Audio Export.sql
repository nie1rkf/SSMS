select	 P.FIRST_NAME + ' ' + P.LAST_NAME as [3M Employee Name]
		, P.SECOND_ID				AS [Employee Number]
		, H.TEST_DATE				AS [Test Date]
		, H.TEST_TIME				AS [Test Time]
		, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS [Entry Date]
		, CASE WHEN EH.Left_10dB_Baseline = 'B' THEN -1 ELSE 0 END AS [Left Baseline]
		, I.MAKE_MODEL				AS [Audiometer Name]
		, I.SERIAL_NUMBER			AS [Audiometer Serial Number]
		, I.LAST_CALIBRATED_DATE	AS [AudiometerDate of Calibration]
		, 'VAN1'					AS [Examiner]
		, 'Harford'					AS [Health Center]
		, CASE	WHEN H.TEST_TYPE = 'B'
				THEN 'Baseline'
				ELSE EO.description END	AS [Test Type]
		, 0							AS [Booth]
		, H.LEFT_500HZ				AS [L500]
		, H.RIGHT_500HZ				AS [R500]
		, H.LEFT_1KHZ				AS [L1000]
		, H.RIGHT_1KHZ				AS [R1000]
		, H.LEFT_2KHZ				AS [L2000]
		, H.RIGHT_2KHZ				AS [R2000]
		, H.LEFT_3KHZ				AS [L3000]
		, H.RIGHT_3KHZ				AS [R3000]
		, H.LEFT_4KHZ				AS [L4000]
		, H.RIGHT_4KHZ				AS [R4000]
		, H.LEFT_6KHZ				AS [L6000]
		, H.RIGHT_6KHZ				AS [R6000]
		, H.LEFT_8KHZ				AS [L8000]
		, H.RIGHT_8KHZ				AS [R8000]
		, CASE WHEN H.LEFT_OSCOPE IS NULL THEN 0 ELSE -1 END AS [Otiscopic Exam Left]
		, CASE WHEN H.LEFT_OSCOPE IS NULL THEN 'NA' ELSE LO.description	END AS [Otoscopic Notes Left]
		, CASE WHEN H.RIGHT_OSCOPE IS NULL THEN 0 ELSE -1 END AS [Otiscopic Exam Right]
		, CASE WHEN H.RIGHT_OSCOPE IS NULL THEN 'NA' ELSE RO.description END AS [Otoscopic Notes Right]
		, CASE WHEN EH.Right_10dB_Baseline = 'B' THEN -1 ELSE 0 END AS [Right Baseline]
FROM dbo.HEARING H
	INNER JOIN dbo.EXM_Hearing EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
							AND EH.TEST_DATE = H.TEST_DATE
							AND EH.TEST_TIME = H.TEST_TIME
	INNER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = H.INSTRUMENT_ID
	INNER JOIN dbo.EXM_Options EO ON EO.option_type = 'HEARCON_TESTTYPE'
							AND EO.option_id = H.TEST_TYPE
	LEFT OUTER JOIN dbo.EXM_Options LO ON LO.option_type = 'OTOSCOPE_RESULT'
							AND LO.option_id = H.LEFT_OSCOPE
	LEFT OUTER JOIN dbo.EXM_Options RO ON RO.option_type = 'OTOSCOPE_RESULT'
							AND RO.option_id = H.RIGHT_OSCOPE
	INNER JOIN dbo.BATCH B on B.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.PERSONNEL P on P.EMPLOYEE_ID = H.EMPLOYEE_ID
WHERE B.WO_No in ('625082')
ORDER BY P.LAST_NAME, P.FIRST_NAME




