USE DataPipe_PROD
GO
	DECLARE @Output_Name		VARCHAR(50)
			, @EmailSubject		VARCHAR(255)
			, @EmailTO			VARCHAR(500)
			, @EmailCC			VARCHAR(500)
			, @EmailBC			VARCHAR(500)
			, @EmailProfileName	VARCHAR(255)
			, @EmailFROM		VARCHAR(255)
			, @EmailImportance	VARCHAR(40)
			, @EmailSensitivity VARCHAR(40)
			, @tableHTML		NVARCHAR(MAX)

	SET @Output_Name = 'DMSCleanup'

	IF EXISTS (	SELECT	* 
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')  
					AND o.id = object_id(N'tempdb..#TMP_PP_WE'))
	DROP TABLE #TMP_PP_WE

	;WITH CTE 
	AS
	(
		SELECT *
				, CONVERT(DATE, FROM_DATE) AS FROM_DATE_Date
				, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, CONVERT(DATE, FROM_DATE) ORDER BY EMPLOYEE_ID, FROM_DATE, TO_DATE, MOD_DATE_TIME, CONVERT(INT, POSITION_ID) desc) AS DateRank
				, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID ORDER BY EMPLOYEE_ID, FROM_DATE, TO_DATE, MOD_DATE_TIME, CONVERT(INT, POSITION_ID) desc) AS PosRank
		FROM dbo.PERSPOSITION WITH (NOLOCK)
	)

	----------------------------------------------------------------------------------
	SELECT	CASE WHEN PP.DateRank > 1 THEN 1 ELSE 0 END
				+ CASE WHEN PP.POSITION_ID = PP0.POSITION_ID  THEN 2 ELSE 0 END
				+ CASE WHEN PP.FROM_DATE NOT BETWEEN '19000101' AND DATEADD(year, 1, GETDATE()) 
						OR PP.TO_DATE NOT BETWEEN '19000101' AND DATEADD(year, 1, GETDATE())
					THEN 4 ELSE 0 END	-- INVALID DATE RANGE
				+ CASE WHEN PP2.POSITION_ID IS NOT NULL AND (COALESCE(PP.TO_DATE, '99991231') > DATEADD(minute, -1, PP2.FROM_DATE) AND PP.TO_DATE <> PP2.FROM_DATE) 
					THEN 8 ELSE 0 END	-- OVERLAP
				+ CASE WHEN PP2.POSITION_ID IS NULL AND PP.TO_DATE IS NOT NULL THEN 16 ELSE 0 END
				+ CASE WHEN PP2.POSITION_ID IS NOT NULL AND PP.TO_DATE IS NULL THEN 32 ELSE 0 END
				+ CASE WHEN PP2.POSITION_ID IS NOT NULL AND (COALESCE(PP.TO_DATE, '99991231') <> DATEADD(MINUTE, -1, PP2.FROM_DATE))
					THEN 64 ELSE 0 END -- GAP
					AS ERROR
			, PP.PosRank
			, PP.DateRank
			, PP.EMPLOYEE_ID
			, PP.POSITION_ID
			, PP.VALID_START_DATE
			, PP.FROM_DATE
			, PP.TO_DATE
			, PP.MOD_USR_NAME
			, PP.MOD_DATE_TIME
			, PP2.EMPLOYEE_ID		'pp2_EMPLOYEE_ID'
			, PP2.POSITION_ID		'pp2_POSITION_ID'
			, PP2.VALID_START_DATE	'pp2_VALID_START_DATE'
			, PP2.FROM_DATE			'pp2_FROM_DATE'
			, PP2.TO_DATE			'pp2_TO_DATE'
			, PP2.MOD_USR_NAME		'pp2_MOD_USR_NAME'
			, PP2.MOD_DATE_TIME		'pp2_MOD_DATE_TIME'
			, PP0.EMPLOYEE_ID		'PP0_EMPLOYEE_ID'
			, PP0.POSITION_ID		'PP0_POSITION_ID'
			, PP0.VALID_START_DATE	'PP0_VALID_START_DATE'
			, PP0.FROM_DATE			'PP0_FROM_DATE'
			, PP0.TO_DATE			'PP0_TO_DATE'
			, PP0.MOD_USR_NAME		'PP0_MOD_USR_NAME'
			, PP0.MOD_DATE_TIME		'PP0_MOD_DATE_TIME'
			, PP.FROM_DATE_Date		'FROM_DATE_Date'
	INTO #TMP_PP_WE			
	FROM CTE PP 
		LEFT OUTER JOIN CTE PP2 WITH (NOLOCK) ON PP.EMPLOYEE_ID = PP2.EMPLOYEE_ID
											AND PP.PosRank = PP2.PosRank-1
		LEFT OUTER JOIN CTE PP0 WITH (NOLOCK) ON PP.EMPLOYEE_ID = PP0.EMPLOYEE_ID
											AND PP.PosRank = PP0.PosRank+1
	ORDER BY PP.EMPLOYEE_ID
			, PP.PosRank
	----------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- VIEW records WITH ERRORs 
		SELECT *
		FROM #TMP_PP_WE 
		WHERE EMPLOYEE_ID IN (SELECT DISTINCT EMPLOYEE_ID FROM #TMP_PP_WE WHERE ERROR <> 0)
		ORDER BY EMPLOYEE_ID
				, PosRank
 		*/
	---------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- Multiple on same day
		SELECT	PD.description
				, p.* 
		FROM #TMP_PP_WE P
			JOIN POSITIONDEF PD on PD.POSITION_ID = P.POSITION_ID 
		WHERE EMPLOYEE_ID IN (	SELECT EMPLOYEE_ID 
								FROM #TMP_PP_WE D 
								WHERE (ERROR & 1 = 1 AND ERROR & 2 = 0 )
							 )
			AND EMPLOYEE_ID NOT IN (SELECT EMPLOYEE_ID 
									FROM personnel 
									WHERE org2_id in ('100000','100001')
									)
		ORDER BY EMPLOYEE_ID
				, FROM_DATE
				, POSITION_ID 
		*/

	print 'REPORTING SAME DAY ASSIGNMENTS'


	IF EXISTS (	SELECT 1 
				FROM #TMP_PP_WE
				WHERE ERROR & 1 = 1 
					AND ERROR & 2 = 0
				)
		AND 
		EXISTS	(
					SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0 
				)
	BEGIN
		SELECT	@EmailSubject = EmailSubject + 'PERSPOSITION (Multiple Postions On Same Day)'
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
			N'<H1><u>PERSPOSITION - Multiple Postions On Same Day</u></H1>'
			+ N'<H4>The following records have multiple postions on same day.</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>FROM_DATE</th>'
			+ N'<th>AssignmentCount</th>'
			+ N'</tr>'

			+ CAST (( 
					SELECT	'vertical-align:top'	AS "@style",
							EMPLOYEE_ID				AS "td"	, '', 
							FROM_DATE				AS "td"	, '',
							AssignmentCount			AS "td"	, ''
					FROM 
					(
						SELECT	P.EMPLOYEE_ID
								, CONVERT(DATE, P.FROM_DATE) AS FROM_DATE 
								, COUNT(*) AS AssignmentCount 
						FROM dbo.PERSPOSITION P
						WHERE EXISTS (	SELECT 1 
										FROM #TMP_PP_WE D 
										WHERE (ERROR & 1 = 1 AND ERROR & 2 = 0)
											AND D.EMPLOYEE_ID = P.EMPLOYEE_ID
											AND D.FROM_DATE_date = CONVERT(DATE, P.FROM_DATE))
						GROUP BY P.EMPLOYEE_ID
								, CONVERT(DATE, P.FROM_DATE)
					)T	
					ORDER BY EMPLOYEE_ID
							, FROM_DATE
					FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX))

			+ N'</table>'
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
	---------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- Same as previous assignment
		SELECT * 
		FROM #TMP_PP_WE
		WHERE ERROR & 2 = 2
		ORDER BY EMPLOYEE_ID
				, FROM_DATE
				, POSITION_ID
		*/

	DELETE 
	FROM dbo.PERSPOSITION 
	WHERE EXISTS (	SELECT 1 
					FROM #TMP_PP_WE D 
					WHERE ERROR & 2 = 2 
						AND D.EMPLOYEE_ID = PERSPOSITION.EMPLOYEE_ID
						AND D.POSITION_ID = PERSPOSITION.POSITION_ID
						AND D.FROM_DATE = PERSPOSITION.FROM_DATE)
	----------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- 4  Invalid FROM or to date
		SELECT * 
		FROM #TMP_PP_WE
		WHERE ERROR & 4 = 4
		ORDER BY EMPLOYEE_ID
				, FROM_DATE
				, POSITION_ID
		*/
		
	IF EXISTS (	SELECT 1 
				FROM #TMP_PP_WE
				WHERE ERROR & 4 = 4 
				)
		AND 
		EXISTS	(
					SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0 
				)
	BEGIN
		SELECT	@EmailSubject = EmailSubject + 'PERSPOSITION (Invalid FROM_DATE Or TO_DATE)'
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
			N'<H1><u>PERSPOSITION - Invalid FROM_DATE Or TO_DATE</u></H1>'
			+ N'<H4>The following records have invalid FROM_DATE or TO_DATE.</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>FROM_DATE_FERR</th>'
			+ N'<th>FROM_DATE</th>'
			+ N'<th>TO_DATE_ERR</th>'
			+ N'<th>TO_DATE</th>'
			+ N'</tr>'

			+ CAST (( 
					SELECT	'vertical-align:top'	AS "@style",
							EMPLOYEE_ID				AS "td"	, '', 
							FROM_DATE_FERR			AS "td"	, '',
							FROM_DATE				AS "td"	, '',
							TO_DATE_ERR				AS "td"	, '',
							TO_DATE					AS "td"	, ''
					FROM 
					(
						SELECT	EMPLOYEE_ID
								, CASE WHEN FROM_DATE NOT BETWEEN '19010101' AND DATEADD(year, 1, GETDATE()) THEN '*' ELSE '' END as FROM_DATE_FERR
								, FROM_DATE
								, CASE WHEN TO_DATE NOT BETWEEN '19010101' AND DATEADD(year, 1, GETDATE()) THEN '*' ELSE '' END as TO_DATE_ERR
								, TO_DATE 
						FROM #TMP_PP_WE 
						WHERE ERROR & 4 = 4 
					)T	
					ORDER BY EMPLOYEE_ID
							, FROM_DATE
							, TO_DATE
					FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX))

			+ N'</table>'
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
	----------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- 8  Overlap not caused by NULL TO_DATE 
		SELECT	*
		FROM #TMP_PP_WE
		WHERE ERROR & 8 = 8 
			AND TO_DATE IS NOT NULL
		ORDER BY EMPLOYEE_ID
				, FROM_DATE
				, POSITION_ID
		*/

	IF EXISTS (	SELECT 1 
				FROM #TMP_PP_WE
				WHERE ERROR & 8 = 8
					AND TO_DATE IS NOT NULL
				)
		AND 
		EXISTS	(
					SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0 
				)
	BEGIN
		SELECT	@EmailSubject = EmailSubject + 'PERSPOSITION (Overlap Not Caused By NULL TO_DATE)'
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
			N'<H1><u>PERSPOSITION - Overlap Not Caused By NULL TO_DATE</u></H1>'
			+ N'<H4>The following records have overlap not caused by NULL TO_DATE.</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>POSITION_ID</th>'
			+ N'<th>FROM_DATE</th>'
			+ N'<th>TO_DATE</th>'
			+ N'</tr>'

			+ CAST (( 
					SELECT	'vertical-align:top'	AS "@style",
							EMPLOYEE_ID				AS "td"	, '', 
							POSITION_ID				AS "td"	, '',
							FROM_DATE				AS "td"	, '',
							TO_DATE					AS "td"	, ''
					FROM 
					(
						SELECT	EMPLOYEE_ID
								, POSITION_ID
								, FROM_DATE
								, TO_DATE 
						FROM #TMP_PP_WE
						WHERE ERROR & 8 = 8
							AND TO_DATE IS NOT NULL 
					)T	
					ORDER BY EMPLOYEE_ID
							, FROM_DATE
							, POSITION_ID
					FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX))

			+ N'</table>'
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
	----------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- 16 Last entry has TO_DATE (but should not?)
		SELECT * 
		FROM #TMP_PP_WE
		WHERE ERROR & 16 = 16
		ORDER BY EMPLOYEE_ID
				, FROM_DATE
				, POSITION_ID
		*/

	UPDATE PP
	SET TO_DATE = NULL
		, MOD_USR_NAME = 'TO_DATE_Fix'
		, MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSPOSITION PP
		JOIN #TMP_PP_WE PPWE ON PPWE.EMPLOYEE_ID = PP.EMPLOYEE_ID
							AND PPWE.POSITION_ID = PP.POSITION_ID
							AND PPWE.VALID_START_DATE = PP.VALID_START_DATE
							AND PPWE.FROM_DATE = PP.FROM_DATE
	WHERE PPWE.ERROR & 16 = 16
	----------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- 32 Null TO_DATE
		SELECT * 
				,DATEADD(day, -1, pp2_FROM_DATE)
		FROM #TMP_PP_WE
		WHERE ERROR & 32 = 32
		ORDER BY EMPLOYEE_ID
				, FROM_DATE
				, POSITION_ID
		*/
		-- MINUTE BEFORE
		UPDATE PP
		SET TO_DATE = DATEADD(minute, -1, pp2_FROM_DATE)
			, MOD_USR_NAME = 'TO_DATE_Fix'
			, MOD_DATE_TIME = GETDATE()
		FROM dbo.PERSPOSITION PP
			JOIN #TMP_PP_WE PPWE ON PPWE.EMPLOYEE_ID = PP.EMPLOYEE_ID
								AND PPWE.POSITION_ID = PP.POSITION_ID
								AND PPWE.VALID_START_DATE = PP.VALID_START_DATE
								AND PPWE.FROM_DATE = PP.FROM_DATE
		WHERE PPWE.ERROR & 32 = 32
	----------------------------------------------------------------------------------
	----------------------------------------------------------------------------------
		/*
		-- 64 GAP 
		SELECT * 
		FROM #TMP_PP_WE
		WHERE ERROR & 64 = 64
		ORDER BY EMPLOYEE_ID
				, FROM_DATE
				, POSITION_ID
		*/
		-- MINUTE BEFORE
		UPDATE PP
		SET TO_DATE = DATEADD(minute, -1, pp2_FROM_DATE)
			, MOD_USR_NAME = 'TO_DATE_Fix'
			, MOD_DATE_TIME = GETDATE()
		FROM dbo.PERSPOSITION PP
			JOIN #TMP_PP_WE PPWE ON PPWE.EMPLOYEE_ID = PP.EMPLOYEE_ID
								AND PPWE.POSITION_ID = PP.POSITION_ID
								AND PPWE.VALID_START_DATE = PP.VALID_START_DATE
								AND PPWE.FROM_DATE = PP.FROM_DATE
		WHERE PPWE.ERROR & 64 = 64
