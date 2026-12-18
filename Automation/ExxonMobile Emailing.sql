--=========================================================================================================================================================================
-- Create email to send to Client that there is a file for them to retreive
--=========================================================================================================================================================================
DECLARE @Output_Name		VARCHAR(50)
DECLARE @ServerPath			VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @ServerPathFilename	VARCHAR(200)
DECLARE @FileExists			INT

SET @Output_Name = 'ExxonMobil_Audio_Test_Export'
SET @ServerPath = 'C:\CDF\OutGoing\ExxonMobil\Zipped\'
SET @Filename = 'ExxonMobil_Audio_' + CONVERT(VARCHAR(4), YEAR(GETDATE())) + RIGHT(REPLICATE('0', 1) + CONVERT(VARCHAR(2), MONTH(GETDATE())), 2) + RIGHT(REPLICATE('0', 1) + CONVERT(VARCHAR(2), DAY(GETDATE())), 2) + '.zip'
SET @ServerPathFilename = @ServerPath + @Filename

EXEC master.dbo.xp_fileexist @ServerPathFilename, @FileExists OUTPUT

IF	EXISTS (SELECT	* 
			FROM dbo.EXM_ClientEmail_DESTINATION
			WHERE Output_Server = @@SERVERNAME 
				AND Output_Name = @Output_Name 
				AND Output_Type = 'Email'
				AND GETDATE() BETWEEN Start_Date AND End_Date 
				AND Deleted = 0)
			AND @FileExists = 1
BEGIN
	DECLARE @ControlID			INT			; SET @ControlID = 21
	DECLARE @EmailSubject		VARCHAR(255)
	DECLARE @EmailTO			VARCHAR(500)
	DECLARE @EmailCC			VARCHAR(500)
	DECLARE @EmailBC			VARCHAR(500)
	DECLARE @EmailProfileName	VARCHAR(255)
	DECLARE @EmailFrom			VARCHAR(255)
	DECLARE @EmailImportance	VARCHAR(40)
	DECLARE @EmailSensitivity	VARCHAR(40)
	DECLARE @EmailBody			NVARCHAR(MAX)
	DECLARE @Path				VARCHAR(100)
	DECLARE @FileAttachments 	VARCHAR(MAX)

	SELECT	@EmailSubject		= EmailSubject
			--, @EmailTO = 'randy.frain@examinetics.com'
			, @EmailTO			= EmailTo
			, @EmailCC			= EmailCC
			, @EmailBC			= EmailBC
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

	SET @EmailBody = '<p style="font-family:arial,serif;font-size:14px;">Attached are the weekly AUDIO files in this email for Exxon Mobile from Examinetics'
	
	SET @Path = '\\mercator\CDF\OutGoing\ExxonMobil\Zipped\'

	SET @FileAttachments = @Path + @Filename

	EXEC msdb.dbo.sp_send_dbmail 
		@profile_name = @EmailProfileName 
		, @recipients =  @EmailTO
		, @copy_recipients = @EmailCC
		, @blind_copy_recipients = @EmailBC
		, @from_address = @EmailFrom 
		, @subject = @EmailSubject
		, @body = @EmailBody
		, @body_format = 'HTML' 
		, @file_attachments = @FileAttachments
		, @importance = @EmailImportance
		, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
END

