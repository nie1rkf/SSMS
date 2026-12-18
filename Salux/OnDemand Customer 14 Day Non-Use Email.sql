DECLARE @EmailSubject		VARCHAR(255)
DECLARE @EmailTO			VARCHAR(500)
DECLARE @EmailCC			VARCHAR(500)
DECLARE @EmailBC			VARCHAR(500)
DECLARE @EmailProfileName	VARCHAR(255)
DECLARE @EmailFrom			VARCHAR(255)
DECLARE @EmailImportance	VARCHAR(40)
DECLARE @EmailSensitivity	VARCHAR(40)
DECLARE @EmailBodyFormat	VARCHAR(40)
DECLARE @tableHTML			NVARCHAR(MAX)

SET @EmailProfileName	= 'DBMail'
SET @EmailImportance	= 'High'
SET @EmailSensitivity	= 'Confidential'  -- 'Normal|Personal|Private|Confidential'
SET @EmailCC			= 'clientengagement@examinetics.com'
SET @EmailFrom			= NULL
SET @EmailBodyFormat	= 'HTML' 


SELECT	@EmailSubject		= Customer_Name + ' (' + Customer_No + ') OnDemand 14 Day Non-Use WO ' + WO_No
		, @EmailTO			= 'randy.frain@examinetics.com'
		--, @EmailTO			= ShipToContactEmail
		, @tableHTML		=	N'<!DOCTYPE html><html><head><style>p {font-family:Calibri,serif;font-size:16px;}</style></head>'
							+ '<body>'
							+ '<p>Dear ' + Ship_To_ContactName + ',<br><br>'
							+ 'Thank you for subscribing to Salux™. You have started an exciting journey in the next evolution of hearing testing.<br><br>'
							+ 'Recently, we shipped your kit in the mail and sent you via email your log-in information. It looks like you haven’t gotten set up yet.<br><br>'
							+ 'We are here to support you. Please reach out to our team if you need any help getting your account set up or starting your hearing testing.<br><br>'
							+ 'Sincerely,</p>'
							+ '<span style="font-family:Calibri,serif;font-size:18px;color:#222c7d";><b>Examinetics Client Engagement Department</b></span><br>'
							+ '<span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="mailto:clientengagement@examinetics.com">Examinetics Client Engagement</a></b></span>'
							+ '</span><br><span style="font-family:Calibri,serif;font-size:16px;color:#222c7d;"><b><a href="http://www.examinetics.com">www.examinetics.com</a></b></span>'
							+ '</body></html>'

  FROM [VESCONTE\TANGO].[EXM_NAVISION].[dbo].[uv_OnDemand_SCP_Header]
  WHERE WO_No = '594146'

--SELECT @EmailProfileName AS EmailProfileName
--	   , @EmailTO			AS EmailTO
--	   , @EmailCC			AS EmailCC
--	   , @EmailBC			AS EmailBC
--	   , @EmailFrom			AS EmailFrom
--	   , @EmailSubject		AS EmailSubject
--	   , @tableHTML			AS tableHTML
--	   , @EmailBodyFormat	AS EmailBodyFormat
--	   , @EmailImportance	AS EmailImportance
--	   , @EmailSensitivity	AS EmailSensitivity

EXEC msdb.dbo.sp_send_dbmail 
	@profile_name				= @EmailProfileName
	, @recipients				= @EmailTO
--	--, @copy_recipients			= @EmailCC
--	--, @blind_copy_recipients	= @EmailBC
	, @from_address				= @EmailFrom
	, @subject					= @EmailSubject
	, @body						= @tableHTML
	, @body_format				= @EmailBodyFormat
	, @importance				= @EmailImportance
	, @sensitivity				= @EmailSensitivity
