--===================================================================================================================
--  DECLARE and set variables for email parameters
--===================================================================================================================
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
		, @ReportCount		INT

SET @Output_Name = 'BNSF_SECOND_ID_Error'


SELECT @ReportCount = count(*) 
FROM dbo.PERSONNEL 
WHERE ORG2_ID = '102457' 
	AND (LEN(SECOND_ID) <> 7 OR SECOND_ID LIKE '%[a-z]%')


IF @ReportCount > 0 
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
		SELECT	@EmailSubject = EmailSubject
				--, @EmailTO = 'randy.frain@examinetics.com'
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
		N'<H1><u>SECOND_ID Error(s)</u></H1>' +
		N'<H4>The following records have a nonconforming SECOND_ID. </p>Please make appropriate corrections.</H4>' +
		N'<table border="1">' +
		N'<tr>'+
		N'<th>Employee_ID</th>' +
		N'<th>Last_Name	</th>' +
		N'<th>First_Name</th>' +
		N'<th style="width:200">Client</th>' +
		N'<th>Second_ID</th>'+
		N'<th>Error</th>' +
		N'</tr>' + 
		CAST(( 
				SELECT	'vertical-align:top' AS "@style",
						Employee_ID	AS "td"	,  '',   
						Last_Name	AS "td"	,  '', 
						First_Name	AS "td"	,  '', 
						Client		AS "td"	,  '', 
						Second_ID	AS "td"	,  '', 
						Error		AS "td"	,  ''  
					FROM 
					(
						SELECT P.EMPLOYEE_ID
								, COALESCE(P.LAST_NAME, '') AS Last_Name
								, COALESCE(P.FIRST_NAME, '') AS First_Name
								, COALESCE(CO.ORG_NAME, '') + ' (' + P.ORG2_ID + ') ' AS Client
								, COALESCE(P.SECOND_ID, '') AS Second_id
								, CASE WHEN LEN(P.SECOND_ID) <> 7 THEN 'Wrong Length ' ELSE '' END 
									+ COALESCE(', ' + CASE WHEN P.SECOND_ID LIKE '%[a-z]%' THEN 'Contains Non-Numeric' ELSE NULL END, '') AS 'ERROR'
						FROM dbo.PERSONNEL P
							JOIN dbo.EXM_ORGINFO CO ON CO.ORG_ID = P.ORG2_ID
						WHERE P.ORG2_ID = '102457' 
							AND (LEN(SECOND_ID) <> 7 OR SECOND_ID LIKE '%[a-z]%')
					) T1
					ORDER BY Client
							, Last_Name
							, First_Name					  
					FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX) ) 
			+ N'</table>'
			+ N'<H4>Count of Records: ' + CONVERT(VARCHAR(40), @ReportCount) + '<br>'
			+ N'<H4>' + @@SERVERNAME + ':' + db_name() + '</H4>'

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