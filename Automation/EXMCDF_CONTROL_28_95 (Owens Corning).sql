SELECT	P.SECOND_ID			AS [chart_id]
		, 'part:MR'			AS [chart_id_type]
		, CASE WHEN (COALESCE(R.QNFT_NORM_BREATHING1, 0) 
						+ COALESCE(R.QNFT_DEEP_BREATHING, 0) 
						+ COALESCE(R.QNFT_TURN_HEAD, 0) 
						+ COALESCE(R.QNFT_NOD_HEAD, 0)
						+ COALESCE(R.QNFT_READING, 0) 
						+ COALESCE( R.QNFT_BENDING, 0) 
						+ COALESCE(R.QNFT_NORM_BREATHING2, 0))/7 = R.QNFT_OVERALL 
				THEN 'REDON' 
				ELSE 'PORTACOUNT' END AS [patient_respiratordetails_interface]
		, R.EMPLOYEE_ID		AS [patient_respiratordetails_ext_id]
		, PPE.DESCRIPTION	AS [patient_respiratordetails_MaskType]
		, CASE PPE.L0
			WHEN 'S' THEN 'Small'
			WHEN 'M' THEN 'Medium'
			WHEN 'L' THEN 'Large' 
			WHEN '1' THEN 'One Size' END AS [patient_respiratordetails_Size]
		, R.START_DATE		AS [patient_respiratordetails_LastFitTestDate]
		, ''				AS [patient_respiratordetails_LastFitExpires]
		, CASE	WHEN R.OVERALL_EVALUATION = 'T' 
				THEN 'Pass' 
				ELSE 'Fail' END AS [patient_respiratordetails_LastFitPassFail]
		, COALESCE(CONVERT(VARCHAR(10), R.QNFT_OVERALL), '')	AS [patient_respiratordetails_LastFitFinalFitFactor]
		, R.TEST_TYPE		AS [patient_respiratordetails_LastFitTestType]
		, ''				AS [patient_respiratordetails_RespComments]
		, ''				AS [encounter_orders_order_id]
		, ''				AS [encounter_orders_interface]
		, B.WO_NO			AS [encounter_orders_ext_id]
FROM dbo.RESPFIT R
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = R.EMPLOYEE_ID
	INNER JOIN dbo.PPE PPE ON PPE.PPE_ID = R.PPE_ID
WHERE R.ORG2_ID = '100313'
	AND NULLIF(P.SECOND_ID, '') IS NOT NULL
	AND START_DATE >= '1/1/2026'