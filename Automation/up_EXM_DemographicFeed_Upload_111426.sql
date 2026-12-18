USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--=======================================================================================================================================================
-- Author:		Randy Frain
-- Create date: 02/05/2026
-- Description:	NEW Stored procedure to process Kinder Morgan Demographic Feed
--=======================================================================================================================================================

alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_111426]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_111426)

	-- =============================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= Bad or No Birthdate
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file
	-- 8		= Reject if LAST_NAME or FIRST_NAME is missing
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table	
	-- 128		= Updated current employees
	-- 1024		= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================================================================

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_UPDATE_PERSONNEL'))
	DROP TABLE #TMP_UPDATE_PERSONNEL;

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		[EMPLOYEE_ID]			VARCHAR(25)
		, [SECOND_ID]			VARCHAR(25)
		, [LAST_NAME]			VARCHAR(30)
		, [FIRST_NAME]			VARCHAR(30)
		, [MIDDLE_NAME]			VARCHAR(30)
		, [ORG9_ID]				VARCHAR(12)
		, [WORK_EMAIL]			VARCHAR(256)
		, [SUPERVISOR_ID]		VARCHAR(25)
		, [EMPLOYMENT_STATUS]	VARCHAR(12)
		, [CURRENT_START_DATE]	DATETIME
		, [FIRST_START_DATE]	DATETIME
		, [LAST_WORKED_DATE]	DATETIME
		, [GENDER]				VARCHAR(6)
		, [BIRTH_DATE]			DATETIME
		, CompSTR				VARCHAR(8000)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_EXISTING_PERSONNEL'))
	DROP TABLE #TMP_EXISTING_PERSONNEL;

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		[EMPLOYEE_ID]			VARCHAR(25)
		, [SECOND_ID]			VARCHAR(25)
		, [LAST_NAME]			VARCHAR(30)
		, [FIRST_NAME]			VARCHAR(30)
		, [MIDDLE_NAME]			VARCHAR(30)
		, [ORG9_ID]				VARCHAR(12)
		, [WORK_EMAIL]			VARCHAR(256)
		, [SUPERVISOR_ID]		VARCHAR(25)
		, [EMPLOYMENT_STATUS]	VARCHAR(12)
		, [CURRENT_START_DATE]	DATETIME
		, [FIRST_START_DATE]	DATETIME
		, [LAST_WORKED_DATE]	DATETIME
		, [GENDER]				VARCHAR(6)
		, [BIRTH_DATE]			DATETIME
		, CompSTR				VARCHAR(8000)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_NEW_PERSONNEL'))
	DROP TABLE #TMP_NEW_PERSONNEL;

	CREATE TABLE #TMP_NEW_PERSONNEL
	(
		 ID						INT IDENTITY(1,1)
		, EMPLOYEE_ID			VARCHAR(25)
		, MOD_USR_NAME			VARCHAR(20)
		, MOD_DATE_TIME			DATETIME
		, SECOND_ID				VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, MIDDLE_NAME			VARCHAR(30)
		, WORK_EMAIL			VARCHAR(256)
		, SUPERVISOR_ID			VARCHAR(25)
		, EMPLOYMENT_STATUS		VARCHAR(12)
		, CURRENT_START_DATE	DATETIME
		, FIRST_START_DATE		DATETIME
		, LAST_WORKED_DATE		DATETIME
		, GENDER				VARCHAR(6)
		, BIRTH_DATE			DATETIME
		, ESTAB_NUM				VARCHAR(1)
		, EMPLOYEE_TYPE			VARCHAR(12)
		, ORG1_ID				VARCHAR(12)
		, ORG2_ID				VARCHAR(12)
		, ORG9_ID				VARCHAR(12)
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
		, TASK_ID	VARCHAR(12)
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
	DECLARE	@VAR_CurrentUser	VARCHAR(20)	-- MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1_ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID

	SET @VAR_CurrentUser = 'KM_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '111426'

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_111426
	SET	[SECOND_ID]				= NULLIF([SECOND_ID], '')
		, [LAST_NAME]			= NULLIF([LAST_NAME],'')
		, [FIRST_NAME]			= NULLIF([FIRST_NAME],'')
		, [MIDDLE_NAME]			= NULLIF([MIDDLE_NAME],'')
		, [FACILITY_CODE]		= NULLIF([FACILITY_CODE],'')
		, [FACILITY_NAME]		= NULLIF([FACILITY_NAME],'')
		, [WORK_ADDRESS]		= NULLIF([WORK_ADDRESS],'')
		, [WORK_CITY]			= NULLIF([WORK_CITY],'')
		, [WORK_STATE]			= NULLIF([WORK_STATE],'')
		, [WORK_ZIP]			= NULLIF([WORK_ZIP],'')
		, [WORK_EMAIL]			= NULLIF([WORK_EMAIL],'')
		, [SUPERVISOR_ID]		= NULLIF([SUPERVISOR_ID],'')
		, [EMPLOYMENT_STATUS]	= NULLIF([EMPLOYMENT_STATUS],'')
		, [CURRENT_START_DATE]	= NULLIF([CURRENT_START_DATE],'')
		, [FIRST_START_DATE]	= NULLIF([FIRST_START_DATE],'')
		, [GENDER]				= NULLIF([GENDER],'')
		, [BIRTH_DATE]			= NULLIF([BIRTH_DATE],'')
		, [DEPT_CODE]			= NULLIF([DEPT_CODE],'')
		, [DEPARTMENT]			= NULLIF([DEPARTMENT],'')
		, [JOB]					= NULLIF([JOB],'')
	WHERE LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- Update EMPLOYMENT_STATUS and GENDER
	Print 'Update EMPLOYMENT_STATUS and GENDER ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_111426
	SET EMPLOYMENT_STATUS = CASE EMPLOYMENT_STATUS
								WHEN 'ACTIVE PART TIME'			THEN 'Active'
								WHEN 'ACTIVE FULL TIME'			THEN 'Active'
								WHEN 'TEMPORARY'				THEN 'Active' 
								WHEN 'LOA-UNPAID WITH BENEFITS' THEN 'NLE'
								WHEN 'LOA-PAID WITH BENEFITS'	THEN 'NLE' END
		, GENDER = CASE GENDER
						WHEN 'F' THEN 'Female'
						WHEN 'M' THEN 'Male' END
		, FIRST_START_DATE = CASE WHEN FIRST_START_DATE = '1899-12-30 00:00:00.000'		THEN NULL ELSE FIRST_START_DATE END
		, CURRENT_START_DATE = CASE WHEN CURRENT_START_DATE = '1899-12-30 00:00:00.000' THEN NULL ELSE CURRENT_START_DATE END
		, LAST_WORKED_DATE = CASE WHEN LAST_WORKED_DATE = '1899-12-30 00:00:00.000'		THEN NULL ELSE LAST_WORKED_DATE END
	WHERE LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- 1	= Bad or No Birthdate
	Print 'Bad or No Birthdate ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_111426
	SET BIRTH_DATE = NULL
		, ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1
	WHERE LOG_ID = @PARM_LOGID
		AND YEAR(BIRTH_DATE) <= 1900

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT '2 =	Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111426
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(SECOND_ID, '') IS NULL

	--===================================================================================================================
	-- 4 = Duplicate record in file
	PRINT '4 = Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F1
	SET F1.ProcessedDate = GETDATE()
		, F1.ProcessedStatus = COALESCE(F1.ProcessedStatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_111426 F1
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_111426 F2 ON F2.SECOND_ID = F1.SECOND_ID 
												AND F2.ID > F1.id
	WHERE F1.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111426
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	-- Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE
	PRINT 'Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.MOD_DATE_TIME = GETDATE()
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.SECOND_ID = T.SECOND_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_111426 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(ProcessedStatus, 0) & 15 = 0 -- NOT 1, 2, 4, 8
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)

	--===================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_111426 T
		INNER JOIN
			(
				SELECT SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = @VAR_ORG2_ID
					AND SECOND_ID IS NOT NULL
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- Get EMPLOYEE_ID
	--==============================================================================================================================
	PRINT 'Update EMPLOYEE_ID based on SECOND_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111426 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) & 31 = 0 -- 1, 2, 4, 8, 16
	--==============================================================================================================================
	-- END Get EMPLOYEE_ID
	--==============================================================================================================================

	--==============================================================================================================================
	-- UPDATED_FACILITY_CODE_INCLUDE_ROV_CREWS 
	--==============================================================================================================================
	UPDATE T
	SET T.UPDATED_FACILITY_CODE_INCLUDE_ROV_CREWS = CASE WHEN NULLIF(C1.FACILITY_CODE, '') IS NOT NULL THEN C1.FACILITY_CODE ELSE T.FACILITY_CODE END
	FROM dbo.EXM_EMPLOYEE_FEED_111426 T
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_111426_Rove_Crews C1 ON C1.DEPARTMENT = T.DEPARTMENT
	WHERE T.LOG_ID = @PARM_LOGID
	--==============================================================================================================================
	-- END UPDATED_FACILITY_CODE_INCLUDE_ROV_CREWS
	--==============================================================================================================================
	--==============================================================================================================================
	-- Get ORG9_ID
	--==============================================================================================================================
	Print 'Match the ClientCodes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORG9_ID = C1.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111426 T
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_111426_WorkGroup C1 ON C1.FACILITY_CODE = T.UPDATED_FACILITY_CODE_INCLUDE_ROV_CREWS
	WHERE T.LOG_ID = @PARM_LOGID

	-- UPDATE ORG9_ID based on what is in the PERSONNEL table if Feed ORG9_ID IS NULL
	UPDATE T
	SET T.ORG9_ID = P.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111426 T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.ORG9_ID IS NULL

	-- 32 =	No ORG9_ID
	Print '32 =	No ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_111426
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(ORG9_ID, '') IS NULL
	--==============================================================================================================================
	-- END Get ORG9_ID
	--==============================================================================================================================

	--=======================================================================================================================================================
	-- Prepare to update Personnel records
	-- Create #TMP_UPDATE_PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Start Create #TMP_UPDATE_PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL			
		SELECT	T.[EMPLOYEE_ID]
				, T.[SECOND_ID]
				, T.[LAST_NAME]
				, T.[FIRST_NAME]
				, T.[MIDDLE_NAME]
				, T.[ORG9_ID]
				, T.[WORK_EMAIL]
				, S.EMPLOYEE_ID AS [SUPERVISOR_ID]
				, T.[EMPLOYMENT_STATUS]
				, T.[CURRENT_START_DATE]
				, T.[FIRST_START_DATE]
				, T.[LAST_WORKED_DATE]
				, T.[GENDER]
				, T.[BIRTH_DATE]
				, COALESCE(T.EMPLOYEE_ID,'') + '~'
					+ COALESCE(T.[SECOND_ID],'') + '~'
					+ COALESCE(T.[LAST_NAME],'') + '~'
					+ COALESCE(T.[FIRST_NAME],'') + '~'
					+ COALESCE(T.[MIDDLE_NAME],'') + '~'
					+ COALESCE(T.[ORG9_ID],'') + '~'
					+ COALESCE(T.[WORK_EMAIL],'') + '~'
					+ COALESCE(S.EMPLOYEE_ID,'') + '~'
					+ COALESCE(T.[EMPLOYMENT_STATUS],'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), T.[CURRENT_START_DATE], 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), T.[FIRST_START_DATE], 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), T.[LAST_WORKED_DATE], 101),'') + '~'
					+ COALESCE(T.[GENDER],'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), T.[BIRTH_DATE], 101),'') AS CompSTR
			FROM dbo.EXM_EMPLOYEE_FEED_111426 T
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
				LEFT OUTER JOIN dbo.PERSONNEL S ON S.SECOND_ID = T.SUPERVISOR_ID
											AND S.ORG2_ID = T.ORG2_ID
			WHERE T.LOG_ID = @PARM_LOGID
				AND COALESCE(T.ProcessedStatus, 0) & 31 = 0 -- 1, 2, 4, 8, 16

		--SELECT * FROM #TMP_UPDATE_PERSONNEL

	--=======================================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Start Create #TMP_EXISTING_PERSONNEL ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL			
		SELECT	P.[EMPLOYEE_ID]
				, P.[SECOND_ID]
				, P.[LAST_NAME]
				, P.[FIRST_NAME]
				, P.[MIDDLE_NAME]
				, P.[ORG9_ID]
				, P.[WORK_EMAIL]
				, P.[SUPERVISOR_ID]
				, P.[EMPLOYMENT_STATUS]
				, P.[CURRENT_START_DATE]
				, P.[FIRST_START_DATE]
				, P.[LAST_WORKED_DATE]
				, P.[GENDER]
				, P.[BIRTH_DATE]
				, COALESCE(P.EMPLOYEE_ID,'') + '~'
					+ COALESCE(P.[SECOND_ID],'') + '~'
					+ COALESCE(P.[LAST_NAME],'') + '~'
					+ COALESCE(P.[FIRST_NAME],'') + '~'
					+ COALESCE(P.[MIDDLE_NAME],'') + '~'
					+ COALESCE(P.[ORG9_ID],'') + '~'
					+ COALESCE(P.[WORK_EMAIL],'') + '~'
					+ COALESCE(P.[SUPERVISOR_ID],'') + '~'
					+ COALESCE(P.[EMPLOYMENT_STATUS],'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.[CURRENT_START_DATE], 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.[FIRST_START_DATE], 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.[LAST_WORKED_DATE], 101),'') + '~'
					+ COALESCE(P.[GENDER],'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.[BIRTH_DATE], 101),'') AS CompSTR
		FROM dbo.PERSONNEL P
			INNER JOIN dbo.EXM_EMPLOYEE_FEED_111426 T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
		WHERE P.ORG2_ID = @VAR_ORG2_ID
		
		--SELECT * FROM #TMP_EXISTING_PERSONNEL

	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME				= @VAR_CurrentUser
		, P.MOD_DATE_TIME			= GETDATE()
		, P.[SECOND_ID]				= U.[SECOND_ID]
		, P.[LAST_NAME]				= U.[LAST_NAME]
		, P.[FIRST_NAME]			= U.[FIRST_NAME]
		, P.[MIDDLE_NAME]			= U.[MIDDLE_NAME]
		, P.[ORG9_ID]				= U.[ORG9_ID]
		, P.[WORK_EMAIL]			= U.[WORK_EMAIL]
		, P.[SUPERVISOR_ID]			= U.[SUPERVISOR_ID]
		, P.[EMPLOYMENT_STATUS]		= U.[EMPLOYMENT_STATUS]
		, P.[CURRENT_START_DATE]	= U.[CURRENT_START_DATE]
		, P.[FIRST_START_DATE]		= U.[FIRST_START_DATE]
		, P.[LAST_WORKED_DATE]		= U.[LAST_WORKED_DATE]
		, P.[GENDER]				= U.[GENDER]
		, P.[BIRTH_DATE]			= U.[BIRTH_DATE]
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
	--==============================================================================================================================

	--==============================================================================================================================
	PRINT 'Update Processed Status for updated employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 128 
	FROM dbo.EXM_EMPLOYEE_FEED_111426 T
		INNER JOIN #TMP_UPDATE_PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
	--=======================================================================================================================================================
	-- END Prepare to update Personnel records
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================
	-- Personnel Creation
	PRINT 'Start Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, WORK_EMAIL
									, SUPERVISOR_ID, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE
									, GENDER, BIRTH_DATE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser		AS MOD_USR_NAME
				, GETDATE()				AS MOD_DATE_TIME
				, SECOND_ID				AS SECOND_ID
				, LAST_NAME				AS LAST_NAME
				, FIRST_NAME			AS FIRST_NAME
				, MIDDLE_NAME			AS MIDDLE_NAME
				, WORK_EMAIL			AS WORK_EMAIL
				, SUPERVISOR_ID			AS SUPERVISOR_ID
				, EMPLOYMENT_STATUS		AS EMPLOYMENT_STATUS
				, CURRENT_START_DATE	AS CURRENT_START_DATE
				, FIRST_START_DATE		AS FIRST_START_DATE
				, LAST_WORKED_DATE		AS LAST_WORKED_DATE
				, GENDER				AS GENDER
				, BIRTH_DATE			AS BIRTH_DATE
				, '9'					AS ESTAB_NUM
				, 'Employee'			AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID			AS ORG1_ID
				, ORG2_ID				AS ORG2_ID
				, ORG9_ID				AS ORG9_ID	
		FROM dbo.EXM_EMPLOYEE_FEED_111426
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(ProcessedStatus, 0) & 31 = 0 -- Don't include error codes 1, 2, 4, 8, 16
			AND EMPLOYMENT_STATUS = 'Active'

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

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, WORK_EMAIL
									, SUPERVISOR_ID, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE
									, GENDER, BIRTH_DATE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, WORK_EMAIL
					, SUPERVISOR_ID, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE
					, GENDER, BIRTH_DATE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	
		-- 4 = New Employee added to Personnel Table
		PRINT 'Start 64 = New Employee added to Personnel Table ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE T
		SET T.ProcessedDate = GETDATE()
			, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
			, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_111426  T
			INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
		WHERE LOG_ID = @PARM_LOGID 
			AND T.EMPLOYEE_ID IS NULL
	END
	--=======================================================================================================================================================
	-- END Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Update EMPLOYMENT_STATUS	= 'NLE' if they are not it the FEED table
	PRINT 'Update EMPLOYMENT_STATUS	= NLE if they are not it the FEED table: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN EXM_EMPLOYEE_FEED_111426 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	--=============================================================================================================
	--	Start DEPARTMENT process
	--=============================================================================================================
	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	DECLARE @VAR_Effective_Date	DATETIME
	SET @VAR_Effective_Date		= GETDATE()

	--=============================================================================================================
	--  Create #TMP_FEED_DEPT_JOB table
	PRINT 'Create #TMP_FEED_DEPT_JOB table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_FEED_DEPT_JOB (EMPLOYEE_ID, DEPARTMENT, JOB)
		SELECT EMPLOYEE_ID, DEPARTMENT, JOB
		FROM EXM_EMPLOYEE_FEED_111426
		WHERE LOG_ID = @PARM_LOGID 

	--SELECT * FROM #TMP_FEED_DEPT_JOB
	--=============================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
	--=============================================================================================================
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

		--SELECT * FROM #TMP_DEPARTMENT WHERE EMPLOYEE_ID = '16880235'
	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	--SELECT *
	FROM dbo.PERSTASK P
		INNER JOIN #TMP_FEED_DEPT_JOB F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN #TMP_DEPARTMENT T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND T.TASK_ID = P.TASK_ID
									AND T.FROM_DATE = P.FROM_DATE
	WHERE F.DEPARTMENT <> T.DESCRIPTION
		--AND F.DEPT_FIRST_START_DATE > T.FROM_DATE
		AND P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new job
	PRINT 'Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new job: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.TASK_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM #TMP_FEED_DEPT_JOB T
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
			--AND T.DEPT_FIRST_START_DATE > T1.FROM_DATE
			AND T.EMPLOYEE_ID IN (SELECT EMPLOYEE_ID FROM DBO.PERSONNEL WHERE EMPLOYEE_ID IN (SELECT EMPLOYEE_ID FROM #TMP_FEED_DEPT_JOB ) )
		ORDER BY T.EMPLOYEE_ID 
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
	--PRINT 'Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	-- select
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
			--AND T.DEPT_FIRST_START_DATE > T1.FROM_DATE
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

	SET @Output_Name = 'KM_Demographics'

	PRINT 'Emailing Kinder Morgan Demographic Errors ' + CONVERT(VARCHAR(27), GETDATE())
	-- SEND BATCH EMAIL
	IF EXISTS (	SELECT 1
				FROM dbo.EXM_QC_DESTINATION 
				WHERE Output_Server = @@SERVERNAME 
					AND Output_Name = @Output_Name 
					AND Output_Type = 'Email'
					AND GETDATE() BETWEEN Start_Date and End_Date 
					AND Deleted = 0 
				)
		AND EXISTS (SELECT *
					FROM dbo.EXM_EMPLOYEE_FEED_111426
					WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 31 > 0) -- 1, 2, 4, 8, 16
	BEGIN
		SELECT	@EmailSubject		= EmailSubject
				, @EmailTO = 'randy.frain@examinetics.com'
				--, @EmailTO			= EmailTo
				--, @EmailCC			= EmailCC
				--, @EmailBC			= EmailBC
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

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_LOG_111426 WHERE ID = @PARM_LOGID)

		SET @tableHTML =
			N'<H1>Kinder Morgan Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by Kinder Morgan Demographic Update.</H4>'
			+ N'<H4>( FILE: ' + @FileName + ')</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>ID</th>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>SECOND_ID</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>MIDDLE_NAME</th>'
			+ N'<th>BIRTH_DATE</th>'
			+ N'<th>ProcessedStatus</th>'
			+ N'</tr>'
			+ CAST((SELECT	'vertical-align:top'		AS "@style",
							COALESCE(ID	, '')			AS "td"	, '', 
							COALESCE(EMPLOYEE_ID, '')	AS "td"	, '', 
							COALESCE(SECOND_ID	, '')	AS "td"	, '', 
							COALESCE(LAST_NAME	, '')	AS "td"	, '', 
							COALESCE(FIRST_NAME, '')	AS "td"	, '', 
							COALESCE(MIDDLE_NAME, '')	AS "td"	, '', 
							COALESCE(BIRTH_DATE, '')	AS "td"	, '', 
							COALESCE(ProcessedStatus, '') AS "td"	, ''
					FROM
					(					
						SELECT ID
								, EMPLOYEE_ID
								, SECOND_ID	
								, LAST_NAME	
								, FIRST_NAME	
								, MIDDLE_NAME
								, CONVERT(VARCHAR(15), BIRTH_DATE, 101) AS BIRTH_DATE
								, CASE WHEN ProcessedStatus & 1 = 1			THEN 'Bad Birth Date.'									ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 2 = 2		THEN 'Conflicting or BAD SecondID.'						ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 4 = 4		THEN 'Duplicate record in file.'						ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 8 = 8		THEN 'Reject if LAST_NAME or FIRST_NAME is missing.'	ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 16 = 16	THEN 'Duplicate SECOND_ID in Personnel table.'			ELSE ' ' END AS ProcessedStatus
						FROM dbo.EXM_EMPLOYEE_FEED_111426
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
								FROM dbo.EXM_EMPLOYEE_FEED_111426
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
					FROM dbo.EXM_EMPLOYEE_FEED_111426
					WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 32 > 0)
	BEGIN
		PRINT 'Emailing Kinder Morgan Missing Facilities ' + CONVERT(VARCHAR(27), GETDATE())
		DECLARE @ReportCount INT
		SET @ReportCount = (SELECT COUNT(DISTINCT FACILITY_CODE) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_111426
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus &  32 = 32)

		SELECT	@EmailSubject		= EmailSubject
				, @EmailTO = 'randy.frain@examinetics.com'
				--, @EmailTO			= 'kim.chick@examinetics.com'
				--, @EmailCC			= EmailCC
				--, @EmailBC			= EmailBC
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

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_LOG_111426 WHERE ID = @PARM_LOGID)

		SET @tableHTML =
			N'<H1><u>Kinder Morgan Demographic Update Errors</u></H1>'
			+ N'<H4>The following Facility(s) are not in Navision from Kinder Morgan Demographic update.<br>'
			+ N'<H4>File Name ' + @FileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th><b>Facility Code</b></th>'
			+ N'<th><b>Facility Name</b></th>'
			+ N'<th><b>Address</b></th>'
			+ N'<th><b>City</b></th>'
			+ N'<th><b>State</b></th>'
			+ N'<th><b>Zip Code</b></th>'
			+ N'<th><b>Employee CT</b></th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'		AS "@style",
							COALESCE(FACILITY_CODE, '')	AS "td"	, '',
							COALESCE(FACILITY_NAME, '')	AS "td"	, '',
							COALESCE(WORK_ADDRESS, '')	AS "td"	, '',
							COALESCE(WORK_CITY, '')		AS "td"	, '',
							COALESCE(WORK_STATE, '')	AS "td"	, '',
							COALESCE(WORK_ZIP, '')		AS "td"	, '',
							COALESCE(EMP_CT, '')		AS "td"	, ''
					FROM 
					(
						SELECT	FACILITY_CODE
								, FACILITY_NAME
								, WORK_ADDRESS
								, WORK_CITY
								, WORK_STATE
								, WORK_ZIP
								, COUNT(*) AS EMP_CT
						FROM dbo.EXM_EMPLOYEE_FEED_111426
						WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus &  32 = 32
						GROUP BY FACILITY_CODE
								, FACILITY_NAME
								, WORK_ADDRESS
								, WORK_CITY
								, WORK_STATE
								, WORK_ZIP
					) T	
					ORDER BY FACILITY_CODE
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
	