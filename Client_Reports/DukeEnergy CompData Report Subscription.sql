	DECLARE @PARM_EVENTID	VARCHAR(20)
	SET @PARM_EVENTID = '511519'

	DECLARE @PARM_COMMENTS VARCHAR(800)
	SET @PARM_COMMENTS = '<p style="font-family:arial,serif;font-size:14px;">'
						+ 'To Employee:<br><br>'
						+ 'Attached is a summary report of your most recent on-site Examinetics medical screening.  '
						+ 'This will replace the hard copy information that you have received in the past.  '
						+ 'Please share this information with your physician if you desire. If you have any questions pertaining to this information please send an email to '
						+ 'DukeEnergyMedicalServices@duke-energy.com.<br><br>'
						+ 'Thank you.'


	SELECT DISTINCT T.EMPLOYEE_ID
		, P.SECOND_ID
		, P.LAST_NAME
		, P.FIRST_NAME
		, P.WORK_EMAIL AS EMAIL_TO
		, 'DukeEnergyMedicalServices@duke-energy.com' AS CC_DUKE_EMAIL
		, T.EVENT_ID
		--,'<p style="font-family:arial,serif;font-size:14px;">'
		--				+ 'To:  ' + P.FIRST_NAME + ' ' + P.LAST_NAME + '<br><br>'
		--				+ 'Attached is a summary report of your most recent on-site Examinetics medical screening.  '
		--				+ 'This will replace the hard copy information that you have received in the past.  '
		--				+ 'Please share this information with your physician if you desire. If you have any questions pertaining to this information please send an email to '
		--				+ 'DukeEnergyMedicalServices@duke-energy.com.<br><br>'
		--				+ 'Thank you.' as COMMENTS
		, @PARM_COMMENTS AS COMMENTS
	FROM
	(
		SELECT	DISTINCT EMPLOYEE_ID, 'BLOODSAMPLE' AS TEST_CATEGORY	, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.BLOODSAMPLE X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'CVISIT' AS TEST_CATEGORY			, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, VISIT_DATE AS TEST_DATE
		FROM dbo.CVISIT X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'ECG' AS TEST_CATEGORY			, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.ECG X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'HEARING' AS TEST_CATEGORY		, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.HEARING X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID

		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'ILOX' AS TEST_CATEGORY			, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.ILOX X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'RESPFIT' AS TEST_CATEGORY		, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, START_DATE AS TEST_DATE
		FROM dbo.RESPFIT X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'SPIROMETRY' AS TEST_CATEGORY		, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.SPIROMETRY X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'URINESAMPLE' AS TEST_CATEGORY	, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.URINESAMPLE X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'VISION' AS TEST_CATEGORY			, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.VISION X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
		
		UNION ALL
		SELECT	DISTINCT EMPLOYEE_ID, 'XRAY' AS TEST_CATEGORY			, X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE
		FROM dbo.XRAY X
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID
	) T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.ORG2_ID = '111016'
		AND T.EVENT_ID = @PARM_EVENTID
		AND CHARINDEX('@DUKE-ENERGY.COM', P.WORK_EMAIL) > 0
