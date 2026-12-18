
DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
SET @VAR_CurrentUser	= 'MM_Demo'		-- For MOD_USER_NAME

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_ORG9_CLEANUP'))
DROP TABLE #TBL_ORG9_CLEANUP;

CREATE TABLE #TBL_ORG9_CLEANUP
(
	EMPLOYEE_ID	VARCHAR(25)
	, ORG9_ID	VARCHAR(12)
	, STARTDATE	DATETIME
	, ENDDATE	DATETIME
)

INSERT INTO #TBL_ORG9_CLEANUP
	SELECT	EMPLOYEE_ID
			, ORG9_ID
			, STARTDATE
			, COALESCE(LEAD(DATEADD(DAY, -1, STARTDATE)) OVER (PARTITION BY EMPLOYEE_ID ORDER BY STARTDATE), CONVERT(DATETIME, CONVERT(DATE, DATEADD(WEEK, -1, DATEADD(DAY, 7 - (DATEPART(WEEKDAY, GETDATE())), GETDATE()))))) AS ENDDATE
	FROM
	(
		SELECT	EMPLOYEE_ID
				, ORG9_ID
				, CONVERT(DATETIME, CONVERT(DATE, MIN(ProcessedDate))) AS STARTDATE
		FROM dbo.EXM_EMPLOYEE_FEED_100813
		WHERE YEAR(ProcessedDate) >= 2019
			AND EMPLOYEE_ID IS NOT NULL
			AND ORG9_ID IS NOT NULL
		GROUP BY EMPLOYEE_ID
				, ORG9_ID
	) T
	ORDER BY EMPLOYEE_ID, STARTDATE
	
--SELECT * FROM #TBL_TEMP

--===========================================================================================================
-- Insert employees into EXMDTK_BusinessRuleBatchLog table when Reg Agency don't match so rules can be re-ran
INSERT INTO dbo.EXMDTK_BusinessRuleBatchLog (Employee_ID, Table_Ref, User_ID)
	SELECT T.EMPLOYEE_ID, 'HEARING' AS Table_Ref, 'Robert.Osborn' AS User_ID
	FROM #TBL_ORG9_CLEANUP T
		INNER JOIN dbo.EXM_ORGINFO OT ON OT.ORG_ID = T.ORG9_ID
		INNER JOIN dbo.HEARING H 
				INNER JOIN dbo.EXM_ORGINFO OH ON OH.ORG_ID = H.ORG9_ID
			ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND H.TEST_DATE BETWEEN T.STARTDATE AND T.ENDDATE
	WHERE T.ORG9_ID <> H.ORG9_ID
	AND OT.REGULATORY_AGENCY <> OH.REGULATORY_AGENCY

-- Send email to create ticket to DMS
	DECLARE @Output_Name		VARCHAR(50)
			, @EmailSubject		VARCHAR(255)
			, @EmailTO			VARCHAR(500)
			, @EmailCC			VARCHAR(500)
			, @EmailBC			VARCHAR(500)
			, @EmailProfileName	VARCHAR(255)
			, @EmailFrom		VARCHAR(255)
			, @EmailImportance	VARCHAR(40)
			, @EmailSensitivity VARCHAR(40)
			, @tableHTML		NVARCHAR(MAX)
			, @ReportCount		VARCHAR(40)

	SET @Output_Name = 'DMSCleanup'

	--===================================================================================================================

	IF EXISTS (	SELECT 1
				FROM #TBL_ORG9_CLEANUP T
					INNER JOIN dbo.EXM_ORGINFO OT ON OT.ORG_ID = T.ORG9_ID
					INNER JOIN dbo.HEARING H 
							INNER JOIN dbo.EXM_ORGINFO OH ON OH.ORG_ID = H.ORG9_ID
						ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
							AND H.TEST_DATE BETWEEN T.STARTDATE AND T.ENDDATE
				WHERE T.ORG9_ID <> H.ORG9_ID
				AND OT.REGULATORY_AGENCY <> OH.REGULATORY_AGENCY)
	BEGIN

		SELECT	@EmailSubject = EmailSubject + ' (Martin Marietta Re-run Rules caused by change of ORG9 and Reg Agency)'
				, @EmailTO = EmailTo
				, @EmailCC = EmailCC
				, @EmailBC = EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom = NULLIF(EmailFrom , 'Default')
				, @EmailImportance = EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM dbo.EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date AND End_Date 
			AND Deleted = 0  

		SET @tableHTML =
			N'<H1><u>Martin Marietta change of ORG9 and Reg Agency</u></H1>'
			+ N'<H4>The following records had a change of ORG9 and Reg Agency. 
				<br>Records have been added to the EXMDTK_BusinessRuleBatchLog table under Robert.Osborne.
				<br>Please re-run rules on these employees.</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>TEST_DATE</th>'
			+ N'<th>TEST_TIME</th>'
			+ N'<th>DEMO_ORG9</th>'
			+ N'<th>DEMO_REG_AGENCY</th>'
			+ N'<th>HEARING_ORG9</th>'
			+ N'<th>HEARING_REG_AGENCY</th>'
			+ N'</tr>'

			+ CAST (( 
					SELECT	'vertical-align:top'				AS "@style",
								COALESCE(EMPLOYEE_ID, '')		AS "td"	, '', 
								COALESCE(TEST_DATE, '')			AS "td"	, '',
								COALESCE(TEST_TIME, '')			AS "td"	, '',
								COALESCE(DEMO_ORG9, '')			AS "td"	, '',
								COALESCE(DEMO_REG_AGENCY, '')	AS "td"	, '',
								COALESCE(HEARING_ORG9, '')		AS "td"	, '',
								COALESCE(HEARING_REG_AGENCY,'')	AS "td"	, ''
					FROM 
					(
						SELECT	T.EMPLOYEE_ID
								, H.TEST_DATE
								, H.TEST_TIME
								, T.ORG9_ID		AS DEMO_ORG9
								, OT.REGULATORY_AGENCY AS DEMO_REG_AGENCY
								, H.ORG9_ID		AS HEARING_ORG9
								, OH.REGULATORY_AGENCY AS HEARING_REG_AGENCY
						FROM #TBL_ORG9_CLEANUP T
							INNER JOIN dbo.EXM_ORGINFO OT ON OT.ORG_ID = T.ORG9_ID
							INNER JOIN dbo.HEARING H 
									INNER JOIN dbo.EXM_ORGINFO OH ON OH.ORG_ID = H.ORG9_ID
								ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
									AND H.TEST_DATE BETWEEN T.STARTDATE AND T.ENDDATE
						WHERE T.ORG9_ID <> H.ORG9_ID
							AND OT.REGULATORY_AGENCY <> OH.REGULATORY_AGENCY		
					)T	
					ORDER BY EMPLOYEE_ID
					FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX))

			+ N'</table>'
			+ N'<H4>' + @@SERVERNAME + '</H4>'
			;
		
			SET @tableHTML = REPLACE(@tableHTML, '<td>', '<td align=center>')

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = @EmailSubject
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END 

-- Update employees Hearing test ORG9_ID to match the demographics ORG9_ID
UPDATE H
SET H.MOD_DATE_TIME = GETDATE()
	, H.MOD_USR_NAME = @VAR_CurrentUser
	, H.ORG9_ID = T.ORG9_ID
FROM #TBL_ORG9_CLEANUP T
	INNER JOIN dbo.EXM_ORGINFO OT ON OT.ORG_ID = T.ORG9_ID
	INNER JOIN dbo.HEARING H 
			INNER JOIN dbo.EXM_ORGINFO OH ON OH.ORG_ID = H.ORG9_ID
		ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
			AND H.TEST_DATE BETWEEN T.STARTDATE AND T.ENDDATE
WHERE T.ORG9_ID <> H.ORG9_ID



--===========================================================================================================
