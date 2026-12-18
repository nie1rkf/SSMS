USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--=======================================================================================================================================================
-- Author:		Randy Frain
-- Create date: 10/7/2026
-- Description:	NEW Stored procedure to process Reworld Demographic Feed
--=======================================================================================================================================================
CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_102113]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_102113)

	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		 ID					INT IDENTITY(1,1)
		, EMPLOYEE_ID		VARCHAR(25)
		, MOD_USR_NAME		VARCHAR(20)
		, MOD_DATE_TIME		DATETIME
		, SECOND_ID			VARCHAR(25)	
		, LAST_NAME			VARCHAR(30)
		, FIRST_NAME		VARCHAR(30)
		, BIRTH_DATE		DATETIME
		, GENDER			VARCHAR(50)
		, FIRST_START_DATE	DATETIME
		, CURRENT_START_DATE DATETIME
		, WORK_PHONE		VARCHAR(25)
		, MOBILE_PHONE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(50)
		, HOME_ZIP_PC		VARCHAR(10)
		, SUPERVISOR_ID		VARCHAR(25)
		, ESTAB_NUM			VARCHAR(1)
		, EMPLOYEE_TYPE		VARCHAR(12)
		, ORG1_ID			VARCHAR(12)
		, ORG2_ID			VARCHAR(12)
		, ORG9_ID			VARCHAR(12)
	)
	
	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID			VARCHAR(25)	
		, SECOND_ID			VARCHAR(25)	
		, LAST_NAME			VARCHAR(30)
		, FIRST_NAME		VARCHAR(30)
		, BIRTH_DATE		DATETIME
		, GENDER			VARCHAR(50)
		, FIRST_START_DATE	DATETIME
		, CURRENT_START_DATE DATETIME
		, WORK_PHONE		VARCHAR(25)
		, HOME_MOBILE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(50)
		, HOME_ZIP_PC		VARCHAR(10)
		, SUPERVISOR_ID		VARCHAR(25)
		, ORG9_ID			VARCHAR(12)
		, CompSTR			VARCHAR(8000)
	)
	
	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		EMPLOYEE_ID			VARCHAR(25)	
		, SECOND_ID			VARCHAR(25)	
		, LAST_NAME			VARCHAR(30)
		, FIRST_NAME		VARCHAR(30)
		, BIRTH_DATE		DATETIME
		, GENDER			VARCHAR(50)
		, FIRST_START_DATE	DATETIME
		, CURRENT_START_DATE DATETIME
		, WORK_PHONE		VARCHAR(25)
		, HOME_MOBILE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(50)
		, HOME_ZIP_PC		VARCHAR(10)
		, SUPERVISOR_ID		VARCHAR(25)
		, ORG9_ID			VARCHAR(12)
		, CompSTR			VARCHAR(8000)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_FEED_DEPT_JOB'))
	DROP TABLE #TMP_FEED_DEPT_JOB;

	CREATE TABLE #TMP_FEED_DEPT_JOB
	(
		EMPLOYEE_ID		VARCHAR(25)
		, DEPARTMENT	VARCHAR(50)
		, JOB			VARCHAR(50)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_DEPARTMENT'))
	DROP TABLE #TMP_DEPARTMENT;

	CREATE TABLE #TMP_DEPARTMENT
	(
		EMPLOYEE_ID		VARCHAR(25)
		, TASK_ID		VARCHAR(12)
		, FROM_DATE		DATETIME
		, DESCRIPTION	VARCHAR(50)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_PERSPOSITION'))
	DROP TABLE #TMP_PERSPOSITION;

	CREATE TABLE #TMP_PERSPOSITION
	(
		EMPLOYEE_ID		VARCHAR(25)
		, POSITION_ID	VARCHAR(12)
		, FROM_DATE		DATETIME
		, DESCRIPTION	VARCHAR(50)
	)

	-- =============================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= Bad or No Birthdate
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file
	-- 8		= Duplicate SECOND_ID in Personnel table
	-- 16		= Duplicate record based on the LAST_NAME, FIRST_NAME, BIRTH_DATE exists in the PERSONNEL table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table	
	-- 128		= Updated current employees
	-- 1024		= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================================================================

	DECLARE	@VAR_CurrentUser	VARCHAR(20)	-- MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1_ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID

	SET @VAR_CurrentUser = 'Reworld_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '102113'

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET	[SECOND_ID]				= NULLIF(LTRIM(RTRIM([SECOND_ID])), '')
		, [LAST_NAME]			= NULLIF(LTRIM(RTRIM([LAST_NAME])), '')
		, [FIRST_NAME]			= NULLIF(LTRIM(RTRIM([FIRST_NAME])), '')
		, [BIRTH_DATE]			= COALESCE(NULLIF([BIRTH_DATE], ''), '1/1/1970')
		, [GENDER]				= NULLIF(LTRIM(RTRIM([GENDER])), '')
		, [FIRST_START_DATE]	= NULLIF([FIRST_START_DATE], '')
		, [JOB_DESCRIPTION]		= NULLIF(LEFT(LTRIM(RTRIM([JOB_DESCRIPTION])), 50), '')
		, [WORK_PHONE]			= NULLIF(LTRIM(RTRIM([WORK_PHONE])), '')
		, [MOBILE_PHONE]		= NULLIF(LTRIM(RTRIM([MOBILE_PHONE])), '')
		, [WORK_EMAIL]			= NULLIF(LTRIM(RTRIM([WORK_EMAIL])), '')
		, [HOME_ADDRESS]		= NULLIF(LTRIM(RTRIM([HOME_ADDRESS])), '')
		, [HOME_ADDRESS2]		= NULLIF(LTRIM(RTRIM([HOME_ADDRESS2])), '')
		, [HOME_CITY]			= NULLIF(LTRIM(RTRIM([HOME_CITY])), '')
		, [HOME_STATE_PROV]		= NULLIF(LTRIM(RTRIM([HOME_STATE_PROV])), '')
		, [HOME_COUNTRY]		= NULLIF(LTRIM(RTRIM([HOME_COUNTRY])), '')
		, [HOME_ZIP_PC]			= NULLIF(LTRIM(RTRIM([HOME_ZIP_PC])), '')
		, [LINE_BUSINESS]		= NULLIF(LTRIM(RTRIM([LINE_BUSINESS])), '')
		, [REGION]				= NULLIF(LTRIM(RTRIM([REGION])), '')
		, [LOCATION_NAME]		= NULLIF(LTRIM(RTRIM([LOCATION_NAME])), '')
		, [LOCATION_ID]			= NULLIF(LTRIM(RTRIM([LOCATION_ID])), '')
		, [DEPARTMENT]			= NULLIF(LEFT(LTRIM(RTRIM([DEPARTMENT])), 50), '')
		, [SUPERVISOR_ID]		= NULLIF(LTRIM(RTRIM([SUPERVISOR_ID])), '')
		, [SUPERVISOR_EMAIL]	= NULLIF(LTRIM(RTRIM([SUPERVISOR_EMAIL])), '')
	WHERE [LOG_ID] = @PARM_LOGID
	
	--==============================================================================================================================
	-- Update GENDER
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET GENDER = CASE WHEN GENDER NOT IN ('Female', 'Male') THEN 'Male' ELSE GENDER END
	WHERE LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- Update WORK_PHONE
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET WORK_PHONE = REPLACE(WORK_PHONE, '+1 ', '')
	WHERE LOG_ID = @PARM_LOGID
	
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET WORK_PHONE = CASE WHEN CHARINDEX('x', WORK_PHONE) > 0 THEN LEFT(WORK_PHONE, CHARINDEX('x', WORK_PHONE) - 1) ELSE WORK_PHONE END
	WHERE LOG_ID = @PARM_LOGID

	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET WORK_PHONE = LEFT(WORK_PHONE, 9) + '-' + RIGHT(WORK_PHONE, 4)
	FROM dbo.EXM_EMPLOYEE_FEED_102113
	WHERE LOG_ID = @PARM_LOGID
		AND CHARINDEX('-', WORK_PHONE) = 0

	--==============================================================================================================================
	-- Update MOBILE_PHONE
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET MOBILE_PHONE = REPLACE(MOBILE_PHONE, '+1 ', '')
	WHERE LOG_ID = @PARM_LOGID
	
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET MOBILE_PHONE = CASE WHEN CHARINDEX('x', MOBILE_PHONE) > 0 THEN LEFT(MOBILE_PHONE, CHARINDEX('x', MOBILE_PHONE) - 1) ELSE MOBILE_PHONE END
	WHERE LOG_ID = @PARM_LOGID

	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET MOBILE_PHONE = LEFT(MOBILE_PHONE, 9) + '-' + RIGHT(MOBILE_PHONE, 4)
	FROM dbo.EXM_EMPLOYEE_FEED_102113
	WHERE LOG_ID = @PARM_LOGID
		AND CHARINDEX('-', MOBILE_PHONE) = 0

	--==============================================================================================================================
	-- Update HOME_ADDRESS to include HOME_ADDRESS2
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET HOME_ADDRESS = HOME_ADDRESS + ' ' + HOME_ADDRESS2
	WHERE LOG_ID = @PARM_LOGID
		AND HOME_ADDRESS2 IS NOT NULL
		AND CHARINDEX(HOME_ADDRESS2, HOME_ADDRESS) = 0

	--==============================================================================================================================
	-- Update HOME_ADDRESS to include [HOME_COUNTRY]
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET [HOME_COUNTRY] = CASE [HOME_COUNTRY]
							WHEN 'United States of America' THEN 'US'
							WHEN 'Canada' THEN 'CA'
							ELSE [HOME_COUNTRY] END
	WHERE LOG_ID = @PARM_LOGID
		AND [HOME_COUNTRY] IS NOT NULL

	--==============================================================================================================================
	-- 1	= Bad or No Birthdate
	Print '1 = Bad or No Birthdate ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1
	WHERE LOG_ID = @PARM_LOGID
		AND (YEAR(BIRTH_DATE) <= 1900
			OR BIRTH_DATE = '1/1/1970')
		AND COALESCE(ProcessedStatus, 0) & 1 <> 1

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT '2 =	Conflicting or BAD SecondID ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(SECOND_ID, '') IS NULL
		AND COALESCE(ProcessedStatus, 0) & 2 = 0

	--===================================================================================================================
	-- 4 = Duplicate record in file due
	PRINT '4 = Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F1
	SET F1.ProcessedDate = GETDATE()
		, F1.ProcessedStatus = COALESCE(F1.ProcessedStatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_102113 F1
		INNER JOIN 
			(
				SELECT	SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_102113
				WHERE LOG_ID = @PARM_LOGID
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) F2 ON F2.SECOND_ID = F1.SECOND_ID 
	WHERE F1.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 4 = 0

	--===================================================================================================================
	-- Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE
	PRINT 'Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.MOD_DATE_TIME = GETDATE()
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.SECOND_ID = T.SECOND_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102113 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = '102113'
		AND COALESCE(ProcessedStatus, 0) & 6 = 0 -- NOT 2, 4
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)

	--===================================================================================================================
	-- 8 = Duplicate SECOND_ID in Personnel table
	PRINT '8 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	FROM dbo.EXM_EMPLOYEE_FEED_102113 T
		INNER JOIN
			(
				SELECT SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = '102113'
					AND SECOND_ID IS NOT NULL
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 8 = 0

	--===================================================================================================================
	-- 16 = Duplicate record based on the LAST_NAME, FIRST_NAME, BIRTH_DATE exists in the PERSONNEL table
	PRINT 'Duplicate record based on the LAST_NAME, FIRST_NAME, BIRTH_DATE exists in the PERSONNEL table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_102113 T
		INNER JOIN
			(
				SELECT  ORG2_ID
						, LAST_NAME
						, FIRST_NAME
						, BIRTH_DATE
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = '102113'
				GROUP BY ORG2_ID
						, LAST_NAME
						, FIRST_NAME
						, BIRTH_DATE
				HAVING COUNT(*) > 1
			) X ON  X.ORG2_ID     = T.ORG2_ID
				AND X.LAST_NAME   = T.LAST_NAME
				AND X.FIRST_NAME  = T.FIRST_NAME
				AND X.BIRTH_DATE  = T.BIRTH_DATE
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 16 = 0

	--==============================================================================================================================
	-- Get EMPLOYEE_ID and NEW_SUPERVISOR_ID
	--==============================================================================================================================
	PRINT 'Update EMPLOYEE_ID based on SECOND_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102113 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) & 30 = 0 -- 2, 4, 8, 16

	UPDATE T
	SET T.NEW_SUPERVISOR_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102113 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SUPERVISOR_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) & 30 = 0 -- 2, 4, 8, 16
	--==============================================================================================================================
	-- END Get EMPLOYEE_ID
	--==============================================================================================================================

	--==============================================================================================================================
	-- Get ORG9_ID
	--=========================================================================================================================
	Print 'Match the ClientCodes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORG9_ID = W.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102113 T
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102113_WorkGroups W ON W.LOCATION_ID = T.LOCATION_ID
	WHERE T.LOG_ID = @PARM_LOGID

	-- UPDATE ORG9_ID based on what is in the PERSONNEL table if ORG9_ID is NULL
	UPDATE T
	SET T.ORG9_ID = P.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102113 T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.ORG9_ID IS NULL

	-- 32 =	No ORG9_ID
	Print '32 =	No ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102113
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(ORG9_ID, '') IS NULL
		AND COALESCE(ProcessedStatus, 0) & 32 = 0
	--==========================================================================================================================
	-- END Get ORG9_ID
	--==========================================================================================================================

	--=======================================================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================
	-- Personnel Creation
	PRINT 'Start Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME		
				, BIRTH_DATE, GENDER, FIRST_START_DATE, CURRENT_START_DATE
				, WORK_PHONE, MOBILE_PHONE, WORK_EMAIL, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_COUNTRY, HOME_ZIP_PC		
				, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, [SECOND_ID]		AS SECOND_ID			
				, [LAST_NAME]		AS LAST_NAME		
				, [FIRST_NAME]		AS FIRST_NAME		
				, [BIRTH_DATE]		AS BIRTH_DATE		
				, [GENDER]			AS GENDER			
				, [FIRST_START_DATE]AS FIRST_START_DATE
				, [FIRST_START_DATE]AS CURRENT_START_DATE
				, [WORK_PHONE]		AS WORK_PHONE		
				, [MOBILE_PHONE]	AS MOBILE_PHONE	
				, [WORK_EMAIL]		AS WORK_EMAIL		
				, [HOME_ADDRESS]	AS HOME_ADDRESS	
				, [HOME_CITY]		AS HOME_CITY		
				, [HOME_STATE_PROV]	AS HOME_STATE_PROV	
				, [HOME_COUNTRY]	AS HOME_COUNTRY	
				, [HOME_ZIP_PC]		AS HOME_ZIP_PC		
				, [NEW_SUPERVISOR_ID]	AS SUPERVISOR_ID	
				, '9'				AS ESTAB_NUM
				, 'Employee'		AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID			AS ORG2_ID
				, ORG9_ID			AS ORG9_ID	
		FROM dbo.EXM_EMPLOYEE_FEED_102113
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(ProcessedStatus, 0) & 62 = 0 -- Don't include error codes 2, 4, 8, 16, 32

		--SELECT * FROM #TMP_NEW_PERSONNEL

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_PERSONNEL)
	BEGIN
		BEGIN TRANSACTION 

		DECLARE @Count				INT
		DECLARE @CurrentNumberOUT	INT
		DECLARE @NewSerialNumberLow INT

		SET @Count = (SELECT COUNT(*) FROM #TMP_NEW_PERSONNEL)

		EXEC dbo.up_EXM_GetSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT output

		IF @CurrentNumberOUT <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

		SET @NewSerialNumberLow = @CurrentNumberOUT - (@Count - 1)

		UPDATE #TMP_NEW_PERSONNEL 
		SET EMPLOYEE_ID = @NewSerialNumberLow + (ID - 1)

		--=======================================================================================================================================================
		-- UPDATE NEW_SUPERVISOR_ID
		UPDATE T
		SET T.NEW_SUPERVISOR_ID = P.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_102113 T
			INNER JOIN #TMP_NEW_PERSONNEL P ON P.SECOND_ID = T.SUPERVISOR_ID
		WHERE LOG_ID = @PARM_LOGID
			AND T.NEW_SUPERVISOR_ID IS NULL

		UPDATE P
		SET P.SUPERVISOR_ID = T.NEW_SUPERVISOR_ID
		FROM dbo.EXM_EMPLOYEE_FEED_102113 T
			INNER JOIN #TMP_NEW_PERSONNEL P ON P.SECOND_ID = T.SECOND_ID
		WHERE LOG_ID = @PARM_LOGID
			AND P.SUPERVISOR_ID IS NULL
		--=======================================================================================================================================================

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME		
									, BIRTH_DATE, GENDER, FIRST_START_DATE, CURRENT_START_DATE
									, WORK_PHONE, HOME_MOBILE, WORK_EMAIL, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_COUNTRY, HOME_ZIP_PC		
									, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME		
					, BIRTH_DATE, GENDER, FIRST_START_DATE, CURRENT_START_DATE
					, WORK_PHONE, MOBILE_PHONE, WORK_EMAIL, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_COUNTRY, HOME_ZIP_PC		
					, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--ROLLBACK 
		COMMIT 
	
		-- 4 = New Employee added to Personnel Table
		PRINT 'Start 64 = New Employee added to Personnel Table ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE T
		SET T.ProcessedDate = GETDATE()
			, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
			, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_102113  T
			INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
		WHERE LOG_ID = @PARM_LOGID 
			AND T.EMPLOYEE_ID IS NULL

	END
	--=======================================================================================================================================================
	-- END Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Prepare to update Personnel records
	-- Create #TMP_UPDATE_PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Start Create #TMP_UPDATE_PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL			
		SELECT	[EMPLOYEE_ID]
				, [SECOND_ID]				
				, [LAST_NAME]			
				, [FIRST_NAME]			
				, [BIRTH_DATE]			
				, [GENDER]				
				, [FIRST_START_DATE]
				, [FIRST_START_DATE] AS [CURRENT_START_DATE]
				, [WORK_PHONE]			
				, [MOBILE_PHONE] AS [HOME_MOBILE]
				, [WORK_EMAIL]			
				, [HOME_ADDRESS]		
				, [HOME_CITY]			
				, [HOME_STATE_PROV]		
				, [HOME_COUNTRY]		
				, [HOME_ZIP_PC]			
				, [NEW_SUPERVISOR_ID] AS [SUPERVISOR_ID]
				, [ORG9_ID]
				, COALESCE([EMPLOYEE_ID],'') + '~'
					+ COALESCE([SECOND_ID],'') + '~'
					+ COALESCE([LAST_NAME],'') + '~'
					+ COALESCE([FIRST_NAME],'') + '~'		
					+ COALESCE(CONVERT(VARCHAR(10), [BIRTH_DATE], 101),'') + '~'		
					+ COALESCE([GENDER],'') + '~'				
					+ COALESCE(CONVERT(VARCHAR(10), [FIRST_START_DATE], 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), [FIRST_START_DATE], 101),'') + '~'
					+ COALESCE([WORK_PHONE],'') + '~'			
					+ COALESCE([MOBILE_PHONE],'') + '~'		
					+ COALESCE([WORK_EMAIL],'') + '~'			
					+ COALESCE([HOME_ADDRESS],'') + '~'		
					+ COALESCE([HOME_CITY],'') + '~'			
					+ COALESCE([HOME_STATE_PROV],'') + '~'		
					+ COALESCE([HOME_COUNTRY],'') + '~'		
					+ COALESCE([HOME_ZIP_PC],'') + '~'			
					+ COALESCE([NEW_SUPERVISOR_ID],'') + '~'	
					+ COALESCE([ORG9_ID],'') AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_102113
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus, 0) & 126 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64

		--select * from #TMP_UPDATE_PERSONNEL
	--=======================================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Start Create #TMP_EXISTING_PERSONNEL ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL			
		SELECT	P.[EMPLOYEE_ID]
				, P.[SECOND_ID]				
				, P.[LAST_NAME]			
				, P.[FIRST_NAME]			
				, P.[BIRTH_DATE]			
				, P.[GENDER]				
				, P.[FIRST_START_DATE]
				, P.[CURRENT_START_DATE]
				, P.[WORK_PHONE]			
				, P.[HOME_MOBILE]		
				, P.[WORK_EMAIL]			
				, P.[HOME_ADDRESS]		
				, P.[HOME_CITY]			
				, P.[HOME_STATE_PROV]		
				, P.[HOME_COUNTRY]		
				, P.[HOME_ZIP_PC]			
				, P.[SUPERVISOR_ID]
				, P.[ORG9_ID]
				, COALESCE(P.[EMPLOYEE_ID],'') + '~'
					+ COALESCE(P.[SECOND_ID],'') + '~'
					+ COALESCE(P.[LAST_NAME],'') + '~'
					+ COALESCE(P.[FIRST_NAME],'') + '~'		
					+ COALESCE(CONVERT(VARCHAR(10), P.[BIRTH_DATE], 101),'') + '~'		
					+ COALESCE(P.[GENDER],'') + '~'				
					+ COALESCE(CONVERT(VARCHAR(10), P.[FIRST_START_DATE], 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.[CURRENT_START_DATE], 101),'') + '~'
					+ COALESCE(P.[WORK_PHONE],'') + '~'			
					+ COALESCE(P.[HOME_MOBILE],'') + '~'		
					+ COALESCE(P.[WORK_EMAIL],'') + '~'			
					+ COALESCE(P.[HOME_ADDRESS],'') + '~'		
					+ COALESCE(P.[HOME_CITY],'') + '~'			
					+ COALESCE(P.[HOME_STATE_PROV],'') + '~'		
					+ COALESCE(P.[HOME_COUNTRY],'') + '~'		
					+ COALESCE(P.[HOME_ZIP_PC],'') + '~'			
					+ COALESCE(P.[SUPERVISOR_ID],'') + '~'	
					+ COALESCE([ORG9_ID],'') AS CompSTR
		FROM dbo.PERSONNEL P
		WHERE P.ORG2_ID = @VAR_ORG2_ID

		--SELECT * FROM #TMP_EXISTING_PERSONNEL

	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= U.SECOND_ID				
		, P.LAST_NAME			= U.LAST_NAME			
		, P.FIRST_NAME			= U.FIRST_NAME			
		, P.BIRTH_DATE			= U.BIRTH_DATE			
		, P.GENDER				= U.GENDER				
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.WORK_PHONE			= U.WORK_PHONE			
		, P.HOME_MOBILE			= U.HOME_MOBILE		
		, P.WORK_EMAIL			= U.WORK_EMAIL			
		, P.HOME_ADDRESS		= U.HOME_ADDRESS		
		, P.HOME_CITY			= U.HOME_CITY			
		, P.HOME_STATE_PROV		= U.HOME_STATE_PROV		
		, P.HOME_COUNTRY		= U.HOME_COUNTRY		
		, P.HOME_ZIP_PC			= U.HOME_ZIP_PC			
		, P.SUPERVISOR_ID		= U.SUPERVISOR_ID
		, P.ORG9_ID				= U.ORG9_ID
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID

	--==============================================================================================================================
	PRINT 'Update Processed Status for updated employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = 0 
	FROM dbo.EXM_EMPLOYEE_FEED_102113 T
		INNER JOIN #TMP_UPDATE_PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.ProcessedDate IS NULL
		AND T.ProcessedStatus IS NULL
	--=======================================================================================================================================================
	-- END Prepare to update Personnel records
	--=======================================================================================================================================================
	
	-- Update EMPLOYMENT_STATUS	= 'NLE' if they are not it the FEED table
	PRINT 'Update EMPLOYMENT_STATUS	= NLE if they are not it the FEED table: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_102113 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		--AND COALESCE(T.ProcessedStatus, 0) & 64 = 0
		AND T.EMPLOYEE_ID IS NULL

	--=============================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
	--=============================================================================================================
	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	DECLARE @VAR_Effective_Date	DATETIME
	SET @VAR_Effective_Date		= GETDATE()

	--=============================================================================================================
	--  Create #TMP_FEED_DEPT_JOB table
	PRINT 'Create #TMP_FEED_DEPT_JOB table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_FEED_DEPT_JOB (EMPLOYEE_ID, DEPARTMENT, JOB)
		SELECT	EMPLOYEE_ID
				, DEPARTMENT
				, JOB_DESCRIPTION
		FROM dbo.EXM_EMPLOYEE_FEED_102113
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus & 62, 0) = 0 -- Don't include error codes 2, 4, 8, 16, 32
	
	--SELECT * FROM #TMP_FEED_DEPT_JOB

	-- Add new Tasks to the dbo.TASKDEF table
	PRINT 'Add new Tasks to the dbo.TASKDEF table: ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @TASK_ID INT
	SET @TASK_ID = (SELECT TOP 1 CONVERT(INT, TASK_ID) FROM dbo.TASKDEF ORDER BY CONVERT(INT, TASK_ID) DESC)

	INSERT INTO dbo.TASKDEF (TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, T0)
		SELECT 	CONVERT(VARCHAR(12), @TASK_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS TASK_ID
				, VALID_START_DATE
				, MOD_USR_NAME
				, MOD_DATE_TIME
				, VALID_END_DATE
				, DESCRIPTION
				, T0
		FROM
		(
			SELECT	DISTINCT 
					 '1900-01-01 00:00:00.000'	AS VALID_START_DATE
					, @VAR_CurrentUser			AS MOD_USR_NAME
					, @VAR_Effective_Date		AS MOD_DATE_TIME
					, NULL						AS VALID_END_DATE
					, T.DEPARTMENT				AS DESCRIPTION
					, @VAR_ORG2_ID				AS T0
			FROM #TMP_FEED_DEPT_JOB T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = @VAR_ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
			WHERE TD.DESCRIPTION IS NULL
				AND T.DEPARTMENT IS NOT NULL
		) X

	--=============================================================================================================
	--  Create #TMP_DEPARTMENT table
	PRINT 'Create #TMP_DEPARTMENT table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_DEPARTMENT
		SELECT	PT.EMPLOYEE_ID
				, PT.TASK_ID
				, PT.FROM_DATE
				, LTRIM(RTRIM(PD.DESCRIPTION)) AS DESCRIPTION
		FROM dbo.PERSTASK PT
			INNER JOIN dbo.TASKDEF PD ON PD.TASK_ID = PT.TASK_ID
			INNER JOIN 
					(
						SELECT	A.EMPLOYEE_ID
								, MAX(A.FROM_DATE) AS FROM_DATE
						FROM dbo.PERSTASK A
							INNER JOIN #TMP_FEED_DEPT_JOB B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
						GROUP BY A.EMPLOYEE_ID
					) LD ON LD.EMPLOYEE_ID = PT.EMPLOYEE_ID
							AND LD.FROM_DATE = PT.FROM_DATE
		WHERE COALESCE(PT.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))

		--SELECT * FROM #TMP_DEPARTMENT WHERE EMPLOYEE_ID = '15609207'

	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
	--SELECT *
	FROM dbo.PERSTASK P
		INNER JOIN #TMP_FEED_DEPT_JOB F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN #TMP_DEPARTMENT T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND T.TASK_ID = P.TASK_ID
									AND T.FROM_DATE = P.FROM_DATE
	WHERE F.DEPARTMENT <> T.DESCRIPTION
		AND P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department
	PRINT 'Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.TASK_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM #TMP_FEED_DEPT_JOB T
			LEFT OUTER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN dbo.TASKDEF PD ON PD.T0 = @VAR_ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) =  T.DEPARTMENT
									AND PD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSTASK PP 
				INNER JOIN #TMP_DEPARTMENT T1 ON T1.EMPLOYEE_ID = PP.EMPLOYEE_ID
											AND T1.TASK_ID = PP.TASK_ID
											AND T1.FROM_DATE = PP.FROM_DATE
				ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.EMPLOYEE_ID IS NOT NULL
			AND (PD.TASK_ID <> PP.TASK_ID
				OR PP.TASK_ID IS NULL)
	-- ============================================================================================================
	-- Done with DEPARTMENT process
	-- ============================================================================================================

	-- ============================================================================================================
	-- Start POSITION process
	-- ============================================================================================================
	-- Check to see if the POSITIONS already exist in the POSITIONDEF table
	-- Need to look for JOB_ID first and if it does not exist, INSERT
	PRINT 'Start POSITION process: ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @JOB_ID					VARCHAR(12)
	DECLARE @JOB_Valid_Start_Date	DATETIME

	IF EXISTS (SELECT 1 FROM dbo.JOBDEF WHERE T0 = @VAR_ORG2_ID AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job')
	BEGIN
		 --Use Existing JOBDEF
		SELECT	@JOB_ID = JOB_ID
				, @JOB_Valid_Start_Date = VALID_START_DATE 
		FROM dbo.JOBDEF 
		WHERE T0 = @VAR_ORG2_ID
			AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job'
			AND VALID_START_DATE = (SELECT MAX(VALID_START_DATE) 
									FROM dbo.JOBDEF
									WHERE T0 = @VAR_ORG2_ID
										AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job')
	END 
	ELSE 
	BEGIN
		-- Insert new JOBDEF
		SET @JOB_ID = (SELECT MAX(CONVERT(INT, JOB_ID)) + 1 FROM dbo.JOBDEF)
		SET @JOB_Valid_Start_Date = '1900-01-01 00:00:00.000'

		INSERT INTO dbo.JOBDEF (JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, NOTE, T0)
			VALUES (@JOB_ID, @JOB_Valid_Start_Date, @VAR_CurrentUser, @VAR_Effective_Date, NULL, @VAR_ORG2_ID + '|CLIENT|jobdef', 'POSITIONDEF job', @VAR_ORG2_ID)
	END

	-- Check to see if the POSITIONS already exist in the POSITIONDEF table, if not INSERT
	PRINT 'Check to see if the POSITIONS already exist in the POSITIONDEF table, if not INSERT: ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @POSITION_ID INT
	SET @POSITION_ID = (SELECT TOP 1 CONVERT(INT, POSITION_ID) FROM dbo.POSITIONDEF ORDER BY CONVERT(INT, POSITION_ID) DESC)

	INSERT INTO dbo.POSITIONDEF (POSITION_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, JOB_ID, JOB_START_DATE, DESCRIPTION, ORG1_ID, ORG2_ID)
		SELECT 	CONVERT(VARCHAR(12), @POSITION_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS POSITION_ID
				, VALID_START_DATE
				, MOD_USR_NAME
				, MOD_DATE_TIME
				, VALID_END_DATE
				, JOB_ID
				, JOB_START_DATE
				, DESCRIPTION
				, ORG1_ID
				, ORG2_ID
		FROM
		(
			SELECT	DISTINCT 
					'1900-01-01 00:00:00.000'	AS VALID_START_DATE
					, @VAR_CurrentUser			AS MOD_USR_NAME
					, @VAR_Effective_Date		AS MOD_DATE_TIME
					, NULL						AS VALID_END_DATE
					, @JOB_ID					AS JOB_ID
					, @JOB_Valid_Start_Date		AS JOB_START_DATE
					, T.JOB						AS DESCRIPTION
					, @VAR_ORG1_ID				AS ORG1_ID
					, @VAR_ORG2_ID				AS ORG2_ID
			FROM #TMP_FEED_DEPT_JOB T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = @VAR_ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
			WHERE NULLIF(LTRIM(RTRIM(PD.DESCRIPTION)), '') IS NULL
				AND NULLIF(T.JOB, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Create #TMP_PERSPOSITION table
	PRINT 'Create #TMP_PERSPOSITION table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_PERSPOSITION
		SELECT	PP.EMPLOYEE_ID
				, PP.POSITION_ID
				, PP.FROM_DATE
				, LTRIM(RTRIM(PD.DESCRIPTION)) AS DESCRIPTION
		FROM dbo.PERSPOSITION PP
			INNER JOIN dbo.POSITIONDEF PD ON PD.POSITION_ID = PP.POSITION_ID
			INNER JOIN 
					(
						SELECT	A.EMPLOYEE_ID
								, MAX(A.FROM_DATE) AS FROM_DATE
						FROM dbo.PERSPOSITION A
							INNER JOIN #TMP_FEED_DEPT_JOB B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
						GROUP BY A.EMPLOYEE_ID
					) LD ON LD.EMPLOYEE_ID = PP.EMPLOYEE_ID
							AND LD.FROM_DATE = PP.FROM_DATE
		WHERE COALESCE(PP.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))

	--SELECT * FROM #TMP_PERSPOSITION

	--=============================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	--SELECT *
	FROM dbo.PERSPOSITION P
		INNER JOIN #TMP_FEED_DEPT_JOB F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN #TMP_PERSPOSITION T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND T.POSITION_ID = P.POSITION_ID
									AND T.FROM_DATE = P.FROM_DATE
	WHERE F.JOB <> T.DESCRIPTION
		AND P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job
	PRINT 'Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.POSITION_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM #TMP_FEED_DEPT_JOB T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = @VAR_ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
									AND PD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSPOSITION PP 
				INNER JOIN #TMP_PERSPOSITION T1 ON T1.EMPLOYEE_ID = PP.EMPLOYEE_ID
											AND T1.POSITION_ID = PP.POSITION_ID
											AND T1.FROM_DATE = PP.FROM_DATE
				ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.EMPLOYEE_ID IS NOT NULL
			AND (PD.POSITION_ID <> PP.POSITION_ID
				OR PP.POSITION_ID IS NULL)
	-- ============================================================================================================
	-- Done with POSITION process
	-- ============================================================================================================
	
	--===================================================================================================================
	--  DECLARE and set variables for email parameters
	--===================================================================================================================
	PRINT 'Emailing errors job ' + CONVERT(VARCHAR(27), GETDATE())

	DECLARE @Output_Name	VARCHAR(50)
	DECLARE @FileName		VARCHAR(128)
	DECLARE @EmailSubject		VARCHAR(255)
	DECLARE @EmailTO			VARCHAR(500)
	DECLARE @EmailCC			VARCHAR(500)
	DECLARE @EmailBC			VARCHAR(500)
	DECLARE @EmailProfileName	VARCHAR(255)
	DECLARE @EmailFrom			VARCHAR(255)
	DECLARE @EmailImportance	VARCHAR(40)
	DECLARE @EmailSensitivity	VARCHAR(40)
	DECLARE @tableHTML			NVARCHAR(MAX)

	SET @Output_Name = 'Reworld_Demographics'

	IF EXISTS (	SELECT 1
				FROM dbo.EXM_QC_DESTINATION 
				WHERE Output_Server = @@SERVERNAME 
					AND Output_Name = @Output_Name 
					AND Output_Type = 'Email'
					AND GETDATE() BETWEEN Start_Date and End_Date 
					AND Deleted = 0 
				)
		AND EXISTS (SELECT *
					FROM dbo.EXM_EMPLOYEE_FEED_102113
					WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 31 > 0)
	BEGIN
		SELECT	@EmailSubject		= EmailSubject
				--, @EmailTO = 'randy.frain@examinetics.com'
				, @EmailTO			= EmailTo
				, @EmailCC			= EmailCC
				, @EmailBC			= EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom		= NULLIF(EmailFrom , 'Default')
				, @EmailImportance	= EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM dbo.EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name 
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date and End_Date 
			AND Deleted = 0 

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_102113 WHERE ID = @PARM_LOGID)

		SET @tableHTML =
			N'<H1>Reworld Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by Reworld demographic update.</H4>'
			+ N'<H4>( FILE: ' + @FileName + ')</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>ID</th>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>SECOND_ID</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>BIRTH_DATE</th>'
			+ N'<th>Processed_Status</th>'
			+ N'</tr>'
			+ CAST((SELECT	'vertical-align:top'		AS "@style",
							COALESCE(ID	, '')			AS "td"	, '', 
							COALESCE(EMPLOYEE_ID, '')	AS "td"	, '', 
							COALESCE(SECOND_ID	, '')	AS "td"	, '', 
							COALESCE(LAST_NAME	, '')	AS "td"	, '', 
							COALESCE(FIRST_NAME, '')	AS "td"	, '', 
							COALESCE(BIRTH_DATE, '')	AS "td"	, '', 
							COALESCE(Processed_Status, '') AS "td"	, ''
					FROM
					(					
						SELECT ID
								, EMPLOYEE_ID
								, SECOND_ID	
								, LAST_NAME	
								, FIRST_NAME	
								, CONVERT(VARCHAR(15), BIRTH_DATE, 101) AS BIRTH_DATE
								, CASE WHEN ProcessedStatus & 1 = 1			THEN 'Bad or No Birthdate.'		ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 2 = 2		THEN 'Conflicting or BAD SecondID.'		ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 4 = 4		THEN 'Duplicate record in file.'		ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 8 = 8		THEN 'Duplicate SECOND_ID in Personnel table.' ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 16 = 16	THEN 'Duplicate record based on the LAST_NAME, FIRST_NAME, BIRTH_DATE exists in the PERSONNEL table.' ELSE ' ' END AS Processed_Status
						FROM dbo.EXM_EMPLOYEE_FEED_102113
						WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 31 > 0
				) TY
						ORDER BY LAST_NAME
								, FIRST_NAME
								, SECOND_ID
								, EMPLOYEE_ID
						FOR XML PATH('tr'), TYPE ) AS NVARCHAR(MAX))
			+ N'</table>'
			+ N'<i>' + CONVERT(VARCHAR(128), 
							(	SELECT count(*) 
								FROM dbo.EXM_EMPLOYEE_FEED_102113
								WHERE LOG_ID = @PARM_LOGID
									AND ProcessedStatus & 31 > 0)) 
			+ '</i></p>'
			+ N'<i>' + CONVERT(VARCHAR(128), serverproperty('servername')) + ':' + db_name() 
			+'</i>'

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name				= @EmailProfileName 
				, @recipients				= @EmailTO
				, @copy_recipients			= @EmailCC
				, @blind_copy_recipients	= @EmailBC
				, @from_address				= @EmailFrom 
				, @subject					= @EmailSubject
				, @body						= @tableHTML
				, @body_format				= 'HTML' 
				, @importance				= @EmailImportance
				, @sensitivity				= @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
	END

	IF EXISTS (	SELECT 1
				FROM dbo.EXM_QC_DESTINATION 
				WHERE Output_Server = @@SERVERNAME 
					AND Output_Name = @Output_Name 
					AND Output_Type = 'Email'
					AND GETDATE() BETWEEN Start_Date and End_Date 
					AND Deleted = 0 
				)
		AND EXISTS (SELECT *
					FROM dbo.EXM_EMPLOYEE_FEED_102113
					WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 32 = 32)
	BEGIN
		PRINT 'Emailing OneOK Missing Facilities ' + CONVERT(VARCHAR(27), GETDATE())
		DECLARE @ReportCount INT
		SET @ReportCount = (SELECT COUNT(DISTINCT LOCATION_ID) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_102113
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus &  32 = 32)

		SELECT	@EmailSubject		= EmailSubject
				, @EmailTO			= 'Jasinda.Coakley@examinetics.com'
				, @EmailCC			= 'Stephen.Gay@examinetics.com;Mike.Pelz@examinetics.com'
				, @EmailBC			='randy.frain@examinetics.com'
				--, @EmailTO		= EmailTO
				--, @EmailCC		= EmailCC
				--, @EmailBC		= EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom		= NULLIF(EmailFrom , 'Default')
				, @EmailImportance	= EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM dbo.EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name 
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date and End_Date 
			AND Deleted = 0 

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_102113 WHERE ID = @PARM_LOGID)

		SET @tableHTML =
			N'<H1><u>Reworld Demographic Update Errors</u></H1>'
			+ N'<H4>The following Facility(s) are not in Navision from Reworld Demographic update.<br>'
			+ N'<H4>File Name ' + @FileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th><b>Location ID</b></th>'
			+ N'<th><b>Location Name</b></th>'
			+ N'<th><b>Employee CT</b></th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'		AS "@style",
							COALESCE(LOCATION_ID, '')	AS "td"	, '',
							COALESCE(LOCATION_NAME, '')	AS "td"	, '',
							COALESCE(EMP_CT, '')		AS "td"	, ''
					FROM 
					(
						SELECT	LOCATION_ID
								, LOCATION_NAME
								, COUNT(*) AS EMP_CT
						FROM dbo.EXM_EMPLOYEE_FEED_102113
						WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus &  32 = 32
						GROUP BY LOCATION_ID
								, LOCATION_NAME
					) T	
					ORDER BY LOCATION_ID
					FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX))

			+ N'</table>'
			+ N'<H4>Count of Records: ' + CONVERT(VARCHAR(5), @ReportCount) + '<br>'
			+ N'<H4>' + @@SERVERNAME + '</H4>'
			;

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name				= @EmailProfileName 
				, @recipients				= @EmailTO
				, @copy_recipients			= @EmailCC
				, @blind_copy_recipients	= @EmailBC
				, @from_address				= @EmailFrom 
				, @subject					= @EmailSubject
				, @body						= @tableHTML
				, @body_format				= 'HTML' 
				, @importance				= @EmailImportance
				, @sensitivity				= @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
		END
END
GO