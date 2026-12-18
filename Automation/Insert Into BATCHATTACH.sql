DECLARE @VAR_Batch		VARCHAR(20)
DECLARE @VAR_PageNo		INT
DECLARE @VAR_FilePath	VARCHAR(256)
DECLARE @VAR_FileName	VARCHAR(256)
DECLARE @VAR_Description VARCHAR(256)

SET @VAR_Batch			= '1234567'
SET @VAR_PageNo			= 1		-- Increase if you have more than one file
SET @VAR_FilePath		= '\\zebi\clients\164174_AVITA_HEALTH_SYSTEM\Internal\'
SET @VAR_FileName		= 'The name of the file'
SET @VAR_Description	= 'The description of the file'

INSERT INTO dbo.BATCHATTCH (BATCH_ID, PAGE_ID, AttachmentType, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION)
VALUES (@VAR_Batch, @VAR_PageNo, 3, SYSTEM_USER, GETDATE(), @VAR_FilePath + @VAR_Batch + '\' + @VAR_FileName + '.pdf', @VAR_Description)
