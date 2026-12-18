/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	WORK_EMAIL			VARCHAR(50)
	, SUPERVISOR_EMAIL	VARCHAR(50)
)

INSERT INTO #TBL_TEMP
	SELECT --top 1
	 WORK_EMAIL, SUPERVISOR_EMAIL
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates
	WHERE PRGM_GROUP = 3
	
DECLARE @PGE_WORK_EMAIL	VARCHAR(50)
DECLARE @PGE_SUPERVISOR_EMAIL	VARCHAR(50)

DECLARE Cursor_ORG9 cursor FOR
	SELECT WORK_EMAIL, SUPERVISOR_EMAIL
	FROM #TBL_TEMP
 
	OPEN Cursor_ORG9
	FETCH NEXT
	FROM Cursor_ORG9
	INTO @PGE_WORK_EMAIL, @PGE_SUPERVISOR_EMAIL

	-- Loop until no more records fetched
	WHILE (@@FETCH_STATUS = 0)    -- GDG 20190613
	BEGIN
				--=========================================================================================================================================================================
				-- Create email to send to Client that there is a file for them to retreive
				--=========================================================================================================================================================================
					DECLARE @Output_Name VARCHAR(50)
					SET @Output_Name = 'PGE Wildfire_Smoke_Protection_Program'

					DECLARE @EmailSubject		VARCHAR(255)
					DECLARE @EmailTO			VARCHAR(500)
					DECLARE @EmailCC			VARCHAR(500)
					DECLARE @EmailBC			VARCHAR(500)
					DECLARE @EmailProfileName	VARCHAR(255)
					DECLARE @EmailFrom			VARCHAR(255)
					DECLARE @EmailImportance	VARCHAR(40)
					DECLARE @EmailSensitivity	VARCHAR(40)
					DECLARE @EmailBody			NVARCHAR(MAX)

					SELECT	
							@EmailSubject		= EmailSubject
							, @EmailTO		= @PGE_WORK_EMAIL
							, @EmailCC		= @PGE_SUPERVISOR_EMAIL
							--, @EmailBC		= EmailBC
							--, @EmailBC			= 'Jasinda.Coakley@examinetics.com' --;Chad.Palmer@examinetics.com;Mike.Sterrett@examinetics.com;Russ.Holley@examinetics.com;Troy.Grizzle@examinetics.com;Jason.Prichard@examinetics.com;Eric.Deyo@examinetics.com'
							, @EmailProfileName = EmailProfileName 
							, @EmailFrom		= NULLIF(EmailFrom , 'Default')
							, @EmailImportance	= EmailImportance 
							, @EmailSensitivity = EmailSensitivity 
					FROM dbo.EXM_ClientEmail_DESTINATION
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0  

					SET @EmailBody =
					N'<table style="width:50%">'
						+ N'<tr><th><H2 style="font-family:Arial;font-size:125%;text-align:center">Wildfire Smoke Exposure Program</H2></th></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><th><H2 style="font-family:Arial;font-size:100%;text-align:Left">You are receiving this questionnaire because you’ve been selected by your Management to participate in this program.  Therefore, please do not forward this email or link to the questionnaire to anyone else.</H2></th></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">PG&E Employee:</td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">You have been identified as a PG&E employee that may be asked to work in wildfire-impacted areas. The first step in the PG&E Wildfire Smoke Exposure Program is to ensure that you are medically cleared to use a respirator (N-95 or P-100 filtering face piece respirators and/or Powered Air-Purifying Respirator). To do that you’ll need to take a brief, privacy-protected medical clearance questionnaire.</td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">The questionnaire is confidential, and HIPAA protected. It is important that you complete it. If you don’t, you will not be permitted to perform work in locations where the AQI for Particulate Matter 2.5 is greater than 500 due to wildfire smoke. PG&E will not see or have access to this personal medical information.</td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">You will need your Employee ID/Personnel number to begin the questionnaire. Your ID number is available on PG&E’s network via <i>PG&E@Work For Me</i>.</td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left"><b>The link to the Questionnaire is listed below and will take approximately 15 minutes of your time. Please consider this matter urgent and complete and submit the questionnaire within 5 days of receipt.</b></td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left"><a href="https://q.xmnetwork.com/Access.aspx?ReturnUrl=%2f%3ftoken%3detpqtf4b&token=etpqtf4b">Click to complete the Questionnaire</a> </td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">If you have questions about or problems completing this questionnaire, please contact Examinetics at 913-748-2011 or email <a href="email:xm_help@examinetics.com ">xm_help@examinetics.com </a>.</td></tr>'
					+ N'</table>'

						EXEC msdb.dbo.sp_send_dbmail 
							@profile_name = @EmailProfileName 
							, @recipients =  @EmailTO
							, @copy_recipients = @EmailCC
							, @blind_copy_recipients = @EmailBC
							, @from_address = @EmailFrom 
							, @subject = @EmailSubject
							, @body = @EmailBody
							, @body_format = 'HTML' 
							, @importance = @EmailImportance
							, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
	-- fetch next record
	FETCH NEXT
	FROM Cursor_ORG9
	INTO @PGE_WORK_EMAIL, @PGE_SUPERVISOR_EMAIL
END

-- Release cursor
CLOSE Cursor_ORG9
DEALLOCATE Cursor_ORG9
*/


IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	SECOND_ID			VARCHAR(25)
	, LAST_NAME			VARCHAR(30)
	, FIRST_NAME		VARCHAR(30)
	, WORK_EMAIL		VARCHAR(50)
	, SUPERVISOR_EMAIL	VARCHAR(50)
	, TOKEN				VARCHAR(50)
)

-- Insert employees that have not completed the questionnaire
INSERT INTO #TBL_TEMP
	SELECT PGE.SECOND_ID, PGE.LAST_NAME, PGE.FIRST_NAME, PGE.WORK_EMAIL, PGE.SUPERVISOR_EMAIL, QPAR.Token AS TOKEN
 	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		INNER JOIN OnClear_Prod.dbo.PERSONNEL_clone P ON P.HOME_EMAIL = PGE.WORK_EMAIL
													AND P.QOrderID = '8970'
		INNER JOIN OnClear_Prod.dbo.QOrderParticipants QPAR 
				INNER JOIN OnClear_Prod.dbo.ParticipantQues PQ ON PQ.QOrderID = QPAR.QOrderID
									AND PQ.ParticipantID = QPAR.ParticipantID
									AND PQ.Status <> 'Submitted'
			ON QPAR.QOrderID = P.QOrderID
				AND QPAR.ParticipantID = P.SECOND_ID
--where QPAR.Token = '5ty8ki0b'

-- Insert employees that have not started the questionnaire
INSERT INTO #TBL_TEMP
	SELECT PGE.SECOND_ID, PGE.LAST_NAME, PGE.FIRST_NAME, PGE.WORK_EMAIL, PGE.SUPERVISOR_EMAIL, NULL AS TOKEN
	FROM dbo.EXMADHOC_PGEFire_EMailCandidates PGE
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = PGE.EMPLOYEE_ID
										AND P.ORG2_ID = '163397'
	WHERE PGE.INACTIVE <> 1
		AND P.EMPLOYEE_ID IS NULL
		AND PGE.SECOND_ID NOT IN (SELECT SECOND_ID FROM #TBL_TEMP) -- Do not include employees that have not completed the questionnaire

--select * FROM dbo.EXMADHOC_PGEFire_EMailCandidates where SECOND_ID = '00071984'
select * from #TBL_TEMP order by LAST_NAME, FIRST_NAME

--update dbo.EXMADHOC_PGEFire_EMailCandidates
--set INACTIVE = 1
--where SECOND_ID = '00062114'

--select * from OnClear_Prod.dbo.ParticipantQues where QOrderID = '8970' and SubmitSignature like '%boone%'
--select * from OnClear_Prod.dbo.QOrderParticipants where Token = '6ur8qkw4'

--select * from dbo.PERSONNEL where ORG2_ID = '163397' order by LAST_NAME, FIRST_NAME
--update dbo.PERSONNEL
--set MOD_DATE_TIME = GETDATE()
--	, MOD_USR_NAME = SYSTEM_USER
--	, LAST_NAME = 'MILSAP'
--	, NICKNAME = 'JR'
--where EMPLOYEE_ID = '18464342'

/*
DECLARE @PGE_SECOND_ID	VARCHAR(25)
DECLARE @PGE_LAST_NAME	VARCHAR(30)
DECLARE @PGE_FIRST_NAME	VARCHAR(30)
DECLARE @PGE_WORK_EMAIL	VARCHAR(50)
DECLARE @PGE_SUPERVISOR_EMAIL	VARCHAR(50)
DECLARE @PGE_TOKEN		VARCHAR(50)

DECLARE Cursor_ORG9 cursor FOR
	SELECT SECOND_ID, LAST_NAME, FIRST_NAME, WORK_EMAIL, SUPERVISOR_EMAIL, TOKEN
	FROM #TBL_TEMP
	ORDER BY LAST_NAME, FIRST_NAME

	OPEN Cursor_ORG9
	FETCH NEXT
	FROM Cursor_ORG9
	INTO @PGE_SECOND_ID, @PGE_LAST_NAME, @PGE_FIRST_NAME, @PGE_WORK_EMAIL, @PGE_SUPERVISOR_EMAIL, @PGE_TOKEN

	-- Loop until no more records fetched
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
				--=========================================================================================================================================================================
				-- Create email to send to Client that there is a file for them to retreive
				--=========================================================================================================================================================================
					DECLARE @Output_Name VARCHAR(50)
					SET @Output_Name = 'PGE Wildfire_Smoke_Protection_Program'

					DECLARE @EmailSubject		VARCHAR(255)
					DECLARE @EmailTO			VARCHAR(500)
					DECLARE @EmailCC			VARCHAR(500)
					DECLARE @EmailBC			VARCHAR(500)
					DECLARE @EmailProfileName	VARCHAR(255)
					DECLARE @EmailFrom			VARCHAR(255)
					DECLARE @EmailImportance	VARCHAR(40)
					DECLARE @EmailSensitivity	VARCHAR(40)
					DECLARE @EmailBody			NVARCHAR(MAX)

					SELECT	@EmailSubject		= EmailSubject
							, @EmailTO		= @PGE_WORK_EMAIL
							, @EmailCC		= @PGE_SUPERVISOR_EMAIL
							--, @EmailBC		= EmailBC
							--, @EmailBC			= 'randy.frain@examinetics.com'
							, @EmailProfileName = EmailProfileName 
							, @EmailFrom		= NULLIF(EmailFrom , 'Default')
							, @EmailImportance	= EmailImportance 
							, @EmailSensitivity = EmailSensitivity 
					FROM dbo.EXM_ClientEmail_DESTINATION
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0  

					SET @EmailBody =
					N'<table style="width:50%">'
						+ N'<tr><th><H2 style="font-family:Arial;font-size:125%;text-align:center">Wildfire Smoke Exposure Program</H2></th></tr>'
						+ N'<tr><th><H2 style="font-family:Arial;font-size:125%;text-align:center">Examinetics</H2></th></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left"><b>Reminder:  Please complete the respirator medical clearance questionnaire for PG&E employees.</td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><th><H2 style="font-family:Arial;font-size:100%;text-align:Left">You are receiving this questionnaire because you’ve been selected by your Management to participate in this program.  Therefore, please do not forward this email or link to the questionnaire to anyone else.</H2></th></tr>'
						+ N'<tr><td><br></td></tr>'
						
						+ CASE	WHEN @PGE_TOKEN IS NOT NULL 
								THEN N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">The questionnaire takes approximately 10-15 minutes to complete and is secure, private and HIPAA protected.</td></tr>'
									+ N'<tr><td><br></td></tr>'
									+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">If you have not submitted your questionnaire or have only partially completed it, you can return to your questionnaire by clicking <a href="https://q.xmnetwork.com/Access.aspx?token=' + @PGE_TOKEN + '">here</a>. '
									+ N'Note that you will need to provide your personal information (address, phone numbers, employee ID, etc.) each time you return.  '
									+ N'You may also return to the online portal via the questionnaire link above to print your test results.</td></tr>'
								ELSE + N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">The questionnaire is confidential, and HIPAA protected. It is important that you complete it. If you don’t, you will not be permitted to perform work in locations where the AQI for Particulate Matter 2.5 is greater than 500 due to wildfire smoke. PG&E will not see or have access to this personal medical information.</td></tr>'
									+ N'<tr><td><br></td></tr>'
									+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">You will need your Employee ID/Personnel number to begin the questionnaire. Your ID number is available on PG&E’s network via <i>PG&E@Work For Me</i>.</td></tr>'
									+ N'<tr><td><br></td></tr>'
									+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left"><b>The link to the Questionnaire is listed below and will take approximately 15 minutes of your time. Please consider this matter urgent and complete and submit the questionnaire within 5 days of receipt.</b></td></tr>'
									+ N'<tr><td><br></td></tr>'
									+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left"><a href="https://q.xmnetwork.com/Access.aspx?ReturnUrl=%2f%3ftoken%3detpqtf4b&token=etpqtf4b">Click to complete the Questionnaire</a> </td></tr>'
								END 
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">If you have questions about or problems completing this questionnaire, please contact Examinetics at 913-748-2011 or email <a href="email:xm_help@examinetics.com">xm_help@examinetics.com </a>.</td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">Thank you for your prompt completion of the questionnaire.</td></tr>'
						+ N'<tr><td><br></td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">Online Questionnaire Service</td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">Examinetics</td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">10561 Barkley PL, Suite 400</td></tr>'
						+ N'<tr><td style="font-family:Arial;font-size:100%;text-align:Left">Overland Park, KS 66212</td></tr>'
					+ N'</table>'

						EXEC msdb.dbo.sp_send_dbmail 
							@profile_name = @EmailProfileName 
							, @recipients =  @EmailTO
							, @copy_recipients = @EmailCC
							, @blind_copy_recipients = @EmailBC
							, @from_address = @EmailFrom 
							, @subject = @EmailSubject
							, @body = @EmailBody
							, @body_format = 'HTML' 
							, @importance = @EmailImportance
							, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
	-- fetch next record
	FETCH NEXT
	FROM Cursor_ORG9
	INTO @PGE_SECOND_ID, @PGE_LAST_NAME, @PGE_FIRST_NAME, @PGE_WORK_EMAIL, @PGE_SUPERVISOR_EMAIL, @PGE_TOKEN
END

-- Release cursor
CLOSE Cursor_ORG9
DEALLOCATE Cursor_ORG9
*/