USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ============================================================================================================
-- Author:		Randy Frain
-- Create date: 07/09/2018
-- Description:	Stored procedure to process ADM Demographic file.
-- ============================================================================================================
ALTER PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_110544]
		@PARM_LOGID	INT
AS
BEGIN
	SET NOCOUNT ON;
--DECLARE @PARM_LOGID	INT
--SET @PARM_LOGID = 1
	-- =============================================
	-- Status Codes
	-- 0	= Processed successfully
	-- 1	= Updated Employee Record
	-- 2	= Conflicting or BAD SecondID
	-- 4	= Duplicate record in file
	-- 8	= No LAST_NAME or FIRST_NAME
	-- 16	= Duplicate SECOND_ID in Personnel table
	-- 32	= No ORG9_ID
	-- 64	= New Employee added to Personnel Table
	-- 128	= Employee could not be matched - re-process
	-- 256	= Employees not add to DataPipe
	-- 512	= 
	-- 1024 =	Duplicate Client Codes
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================
	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 110544

	SET @VAR_CurrentUser	= 'KCSR_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '110544'		-- Default ORG2_ID

	IF OBJECT_ID('tempdb..#TBL_CC_Dups') IS NOT NULL
		DROP TABLE #TBL_CC_Dups

	CREATE TABLE #TBL_CC_Dups
	(
		ORG_ID			VARCHAR(12)
		, ClientCode	VARCHAR(30)
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		ID						INT IDENTITY(1,1) NOT NULL
		, EMPLOYEE_ID			VARCHAR(25) NULL
		, MOD_USR_NAME			VARCHAR(20) NULL
		, MOD_DATE_TIME			DATETIME NULL
		, SECOND_ID				VARCHAR(25) NULL
		, LAST_NAME				VARCHAR(30) NULL
		, FIRST_NAME			VARCHAR(30) NULL
		, BIRTH_DATE			DATETIME DEFAULT CONVERT(DATETIME,'19700101',0)
		, GENDER				VARCHAR(6) NULL DEFAULT ('Male')
		, EMPLOYMENT_STATUS		VARCHAR(12) NULL
		, FIRST_START_DATE		DATETIME NULL
		, CURRENT_START_DATE	DATETIME NULL
		, ESTAB_NUM				VARCHAR(1) NULL
		, EMPLOYEE_TYPE			VARCHAR(12) NULL
		, WORK_EMAIL			VARCHAR(256) NULL
		, SUPERVISOR_ID			VARCHAR(25)
		, ORG1_ID				VARCHAR(12) NULL
		, ORG2_ID				VARCHAR(12) NULL
		, ORG9_ID				VARCHAR(12) NULL
	)

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, SECOND_ID				VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, ORG2_ID				VARCHAR(21)
		, ORG9_ID				VARCHAR(21)
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6)
		, EMPLOYMENT_STATUS		VARCHAR(12)
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, ESTAB_NUM				VARCHAR(1)
		, EMPLOYEE_TYPE			VARCHAR(12)
		, WORK_EMAIL			VARCHAR(256)
		, SUPERVISOR_ID			VARCHAR(25)
		, CompSTR				VARCHAR(8000)
	)

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, SECOND_ID				VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, ORG2_ID				VARCHAR(21)
		, ORG9_ID				VARCHAR(21)
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6)
		, EMPLOYMENT_STATUS		VARCHAR(12)
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, ESTAB_NUM				VARCHAR(1)
		, EMPLOYEE_TYPE			VARCHAR(12)
		, WORK_EMAIL			VARCHAR(256)
		, SUPERVISOR_ID			VARCHAR(25)
		, CompSTR				VARCHAR(8000)
	)

	--===========================================================================================================================================
	-- UPDATE the employees from Mexico (CONVERT(INT, SECOND_ID) >= 90000000) ProcessStatue to 256 to they will not be added into DataPipe
	PRINT 'UPDATE the employees from Mexico (CONVERT(INT, SECOND_ID) >= 90000000) ProcessStatue to 256 to they will not be added into DataPipe: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 256
	WHERE CONVERT(INT, SECOND_ID) >= 90000000 

	--===========================================================================================================================================
	-- Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION
	PRINT 'Start Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET	SECOND_ID			= REPLACE(LTRIM(REPLACE(LTRIM(RTRIM(SECOND_ID)), 0, ' ')), ' ', 0)
		, LAST_NAME_KCSR	= LTRIM(RTRIM(LAST_NAME_KCSR))
		, FIRST_NAME_KCSR	= LTRIM(RTRIM(FIRST_NAME_KCSR))
		, LOCATION			= LTRIM(RTRIM(LOCATION))
		, GENDER			= CASE WHEN GENDER = 'F' THEN 'Female' ELSE 'Male' END
		, EMPLOYMENT_STATUS	= CASE WHEN CHARINDEX('Active', EMPLOYMENT_STATUS) > 0 THEN 'Active' ELSE 'NLE' END
		, WORK_EMAIL		= LTRIM(RTRIM(WORK_EMAIL))
		, TASK_DESCRIPTION	= LTRIM(RTRIM(TASK_DESCRIPTION))
		, TASK_DESCRIPTION1	= LTRIM(RTRIM(TASK_DESCRIPTION1))
		, TASK_DESCRIPTION2	= LTRIM(RTRIM(TASK_DESCRIPTION2))
		, POS_DESCRIPTION	= LTRIM(RTRIM(POS_DESCRIPTION))
		, POS_DESCRIPTION1	= LTRIM(RTRIM(POS_DESCRIPTION1))
		, SUPERVISOR_ID		= REPLACE(LTRIM(REPLACE(LTRIM(RTRIM(SUPERVISOR_ID)), 0, ' ')), ' ', 0)
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- Update ClientCode, TASK_ID and POS_ID
	PRINT 'Update ClientCode: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET	ClientCode = REVERSE(SUBSTRING(REVERSE(LOCATION), 2, CHARINDEX('(', REVERSE(LOCATION)) - 2))
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- Update TASK_ID and POS_ID
	PRINT 'Update TASK_ID and POS_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET	TASK_ID = REVERSE(SUBSTRING(REVERSE(TASK_DESCRIPTION), 2, CHARINDEX('(', REVERSE(TASK_DESCRIPTION)) - 2))
		, POS_ID = REVERSE(SUBSTRING(REVERSE(POS_DESCRIPTION1), 2, CHARINDEX('(', REVERSE(POS_DESCRIPTION1)) - 2))
	WHERE LOG_ID = @PARM_LOGID
		AND TASK_DESCRIPTION <> 'N/A'
		AND POS_DESCRIPTION1 <> '0'
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- Update LAST_NAME and FIRST_NAME from UTF8 TO NVARCHAR on the Hispanic LAST_NAME, FIRST_NAME, Locations, Postion and Job titles
	PRINT 'Update LAST_NAME and FIRST_NAME from UTF8 TO NVARCHAR on the Hispanic LAST_NAME, FIRST_NAME, Locations, Postion and Job titles: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET LAST_NAME			= dbo.uf_EXM_UTF8_TO_NVARCHAR(LAST_NAME_KCSR)
		, FIRST_NAME		= dbo.uf_EXM_UTF8_TO_NVARCHAR(FIRST_NAME_KCSR)
		, LOCATION			= dbo.uf_EXM_UTF8_TO_NVARCHAR(LOCATION)
		, TASK_DESCRIPTION	= dbo.uf_EXM_UTF8_TO_NVARCHAR(TASK_DESCRIPTION)
		, POS_DESCRIPTION	= dbo.uf_EXM_UTF8_TO_NVARCHAR(POS_DESCRIPTION)
		, POS_DESCRIPTION1	= dbo.uf_EXM_UTF8_TO_NVARCHAR(POS_DESCRIPTION1)
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET LAST_NAME			= REPLACE(LAST_NAME			, 'í', 'i')
		, FIRST_NAME		= REPLACE(FIRST_NAME		, 'í', 'i')
		, LOCATION			= REPLACE(LOCATION			, 'í', 'i')
		, TASK_DESCRIPTION	= REPLACE(TASK_DESCRIPTION	, 'í', 'i')
		, POS_DESCRIPTION	= REPLACE(POS_DESCRIPTION	, 'í', 'i')
		, POS_DESCRIPTION1	= REPLACE(POS_DESCRIPTION1	, 'í', 'i')
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- Update TASK_DESCRIPTION_UPDATED
	PRINT 'Update TASK_DESCRIPTION_UPDATED: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET TASK_DESCRIPTION_UPDATED = LEFT(TASK_DESCRIPTION, CHARINDEX('(', TASK_DESCRIPTION) - 2)
	WHERE LOG_ID = @PARM_LOGID
		AND TASK_DESCRIPTION <> 'N/A'
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT 'Start 2 = Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	FROM dbo.EXM_EMPLOYEE_FEED_110544
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(SECOND_ID, '') IS NULL
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	-- 4 = Duplicate record in file
	PRINT 'Start 4 = Duplicate record in file:' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_110544 T
		INNER JOIN 	
			(
				SELECT	LOG_ID
						, SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_110544
				WHERE LOG_ID = @PARM_LOGID
				GROUP BY LOG_ID
						, SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.LOG_ID = T.LOG_ID
				AND DUP.SECOND_ID = T.SECOND_ID
	WHERE COALESCE(Processedstatus, 0) & 256 <> 256

	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT 'Start 16 = Duplicate SECOND_ID in Personnel table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_110544 T
		INNER JOIN
			(
				SELECT	SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = @VAR_ORG2_ID
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) P ON P.SECOND_ID = T.SECOND_ID
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- Update SECOND_ID in the Personnel table if the SECOND_ID IS NULL but exists in the demographic file
	-- Update if there is only one result returned for each ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER
	PRINT 'Start Update SECOND_ID in the Personnel table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P1
	SET P1.SECOND_ID = T1.SECOND_ID
		, P1.MOD_USR_NAME = @VAR_CurrentUser
		, P1.MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSONNEL P1
		INNER JOIN
			(
				SELECT  P.ORG2_ID
						, P.LAST_NAME
						, P.FIRST_NAME
						, P.BIRTH_DATE
				FROM dbo.PERSONNEL P
				WHERE P.ORG2_ID = '110544' --@VAR_ORG2_ID
				GROUP BY P.ORG2_ID
						, P.LAST_NAME
						, P.FIRST_NAME
						, P.BIRTH_DATE
				HAVING COUNT(*) = 1
			) X ON  X.ORG2_ID     = P1.ORG2_ID
				AND X.LAST_NAME   = P1.LAST_NAME
				AND X.FIRST_NAME  = P1.FIRST_NAME
				AND X.BIRTH_DATE  = P1.BIRTH_DATE
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_110544 T1 ON  T1.ORG2_ID     = P1.ORG2_ID
													AND T1.LAST_NAME   = P1.LAST_NAME
													AND T1.FIRST_NAME  = P1.FIRST_NAME
													AND T1.BIRTH_DATE  = P1.BIRTH_DATE
													AND COALESCE(T1.Processedstatus, 0) = 0
	WHERE LOG_ID = @PARM_LOGID
		AND P1.ORG2_ID = '110544' --@VAR_ORG2_ID
		AND (P1.SECOND_ID IS NULL OR P1.SECOND_ID <> T1.SECOND_ID)
		AND T1.SECOND_ID NOT IN (SELECT SECOND_ID FROM dbo.PERSONNEL WHERE ORG2_ID = '110544') --@VAR_ORG2_ID)
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	--===========================================================================================================================================
	PRINT 'Update EMPLOYEE_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = X.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110544 T
		INNER JOIN dbo.PERSONNEL X ON T.SECOND_ID = X.SECOND_ID
								AND T.ORG2_ID = X.ORG2_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) = 0
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- Get ORG9_ID
	--===========================================================================================================================================
	PRINT 'Get ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	-- Get Duplicate Client Codes to be excluded in updating the ORG9_ID
	INSERT INTO #TBL_CC_Dups
		SELECT	A.ORG_ID
				, Split.A.value('.', 'varchar(10)') AS ClientCode
		FROM
		(
			SELECT	ORG_ID	
					, ClientCode
					, CONVERT(XML, '<M>' + REPLACE(ClientCode, '|', '</M><M>') + '</M>') AS STRING
			FROM dbo.EXM_ORGINFO
			WHERE COMPANY = @VAR_ORG2_ID
				--AND Inactive = 0
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	--===========================================================================================================================================
	-- 1024 =	Duplicate Client Codes
	PRINT '1024 =	Duplicate Client Codes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	FROM dbo.EXM_EMPLOYEE_FEED_110544 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.ClientCode
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Pass #1 -- Match the ClientCodes
	PRINT 'Pass #1 -- Match the ClientCodes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110544 T
		INNER JOIN #TBL_CC_Dups C1
			INNER JOIN
				(
					SELECT	ClientCode
					FROM #TBL_CC_Dups 
					GROUP BY ClientCode
					HAVING COUNT(*) = 1
				) CC ON CC.ClientCode = C1.ClientCode
			ON C1.ClientCode = T.ClientCode		
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus & 1024, 0) <> 1024
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	-- 32 =	No ORG9_ID
	PRINT '32 =	No ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(ORG9_ID, '') IS NULL
		AND COALESCE(Processedstatus & 1024, 0) <> 1024
		AND COALESCE(Processedstatus, 0) & 256 <> 256
	--===========================================================================================================================================
	-- END Get ORG9_ID
	--===========================================================================================================================================

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	PRINT 'All new employees to dbo.PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS
			, FIRST_START_DATE, CURRENT_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, WORK_EMAIL, SUPERVISOR_ID, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')			AS SECOND_ID
				, NULLIF(LAST_NAME, '')			AS LAST_NAME
				, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF(BIRTH_DATE, '')		AS BIRTH_DATE
				, COALESCE(GENDER, 'Male')		AS GENDER
				, 'Active'						AS EMPLOYMENT_STATUS
				, NULLIF(FIRST_START_DATE, '')	AS FIRST_START_DATE
				, NULLIF(FIRST_START_DATE, '')	AS CURRENT_START_DATE
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, NULLIF(WORK_EMAIL, '')		AS WORK_EMAIL
				, SUPERVISOR_ID					AS SUPERVISOR_ID
				, @VAR_ORG1_ID					AS ORG1_ID
				, ORG2_ID						AS ORG2_ID
				, ORG9_ID						AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_110544
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 286 = 0 -- Don't include error codes 2, 4, 8, 16, 256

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

		INSERT INTO dbo.PERSONNEL
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS
					, FIRST_START_DATE, CURRENT_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, WORK_EMAIL, SUPERVISOR_ID, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS
					, FIRST_START_DATE, CURRENT_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, WORK_EMAIL, SUPERVISOR_ID, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	--===========================================================================================================================================
	-- 64 = New Employee added to Personnel Table
	PRINT '64 = New Employee added to Personnel Table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110544  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	PRINT 'Update demographic information for all employees in the Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS
									, FIRST_START_DATE , CURRENT_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, WORK_EMAIL, SUPERVISOR_ID, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, ESTAB_NUM
				, EMPLOYEE_TYPE
				, WORK_EMAIL
				, SUPERVISOR_ID	
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ESTAB_NUM))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYEE_TYPE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'')
					AS CompSTR
		FROM
		(
			SELECT	EMPLOYEE_ID						AS EMPLOYEE_ID
					, NULLIF(SECOND_ID, '')			AS SECOND_ID
					, NULLIF(LAST_NAME, '')			AS LAST_NAME
					, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
					, ORG2_ID						AS ORG2_ID
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, NULLIF(BIRTH_DATE, '')		AS BIRTH_DATE
					, COALESCE(GENDER, 'Male')		AS GENDER
					, 'Active'						AS EMPLOYMENT_STATUS
					, NULLIF(FIRST_START_DATE, '')	AS FIRST_START_DATE
					, NULLIF(FIRST_START_DATE, '')	AS CURRENT_START_DATE
					, '9'							AS ESTAB_NUM
					, 'Employee'					AS EMPLOYEE_TYPE
					, NULLIF(WORK_EMAIL, '')		AS WORK_EMAIL
					, NULLIF(SUPERVISOR_ID, '')		AS SUPERVISOR_ID
			FROM dbo.EXM_EMPLOYEE_FEED_110544
			WHERE COALESCE(ProcessedStatus, 0) & 350 = 0  -- Do not include 2, 4, 8, 16, 64, 256
				AND LOG_ID = @PARM_LOGID		
		) X

	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS
									, FIRST_START_DATE , CURRENT_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, WORK_EMAIL, SUPERVISOR_ID, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, ESTAB_NUM
				, EMPLOYEE_TYPE
				, WORK_EMAIL
				, SUPERVISOR_ID	
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ESTAB_NUM))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYEE_TYPE))),'')
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'')
					AS CompSTR
		FROM		
		(
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(ORG2_ID,'')			AS ORG2_ID
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(GENDER,'')				AS GENDER
					, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
					, NULLIF(FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(CURRENT_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(ESTAB_NUM,'')			AS ESTAB_NUM
					, NULLIF(EMPLOYEE_TYPE,'')		AS EMPLOYEE_TYPE
					, NULLIF(WORK_EMAIL,'')			AS WORK_EMAIL
					, NULLIF(SUPERVISOR_ID,'')		AS SUPERVISOR_ID
			FROM dbo.PERSONNEL P
			WHERE P.ORG2_ID = @VAR_ORG2_ID
		) X

	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.ORG2_ID				= U.ORG2_ID
		, P.ORG9_ID				= U.ORG9_ID
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.GENDER				= U.GENDER
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.ESTAB_NUM			= U.ESTAB_NUM
		, P.EMPLOYEE_TYPE		= U.EMPLOYEE_TYPE
		, P.WORK_EMAIL			= U.WORK_EMAIL
		, P.SUPERVISOR_ID		= U.SUPERVISOR_ID
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
				ON U.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND  U.CompSTR <> E.CompSTR
	--===========================================================================================================================================
	-- END Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================

	--=============================================================================================================
	-- 1 = UPDATED Record
	PRINT '1 = UPDATED Record: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F
	SET F.ProcessedStatus = 1
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_110544 F
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = F.EMPLOYEE_ID
	WHERE LOG_ID = @PARM_LOGID

	--=============================================================================================================
	-- Update EMPLOYMENT_STATUS	= 'NLE' if they are not it the FEED table
	PRINT 'Update EMPLOYMENT_STATUS	= NLE if they are not it the FEED table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_110544 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	--=============================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
	--=============================================================================================================
	PRINT 'Start DEPARTMENT process: ' + CONVERT(VARCHAR(27), GETDATE())
	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	DECLARE @VAR_Effective_Date	DATETIME
	SET @VAR_Effective_Date		= GETDATE()
		
	DECLARE @TASK_ID INT
	SET @TASK_ID = (SELECT TOP 1 CONVERT(INT, TASK_ID) FROM dbo.TASKDEF ORDER BY CONVERT(INT, TASK_ID) DESC)

	INSERT INTO dbo.TASKDEF (TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, NOTE, T0)
		SELECT 	CONVERT(VARCHAR(12), @TASK_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS TASK_ID
				, VALID_START_DATE
				, MOD_USR_NAME
				, MOD_DATE_TIME
				, VALID_END_DATE
				, DESCRIPTION
				, NOTE
				, T0
		FROM
		(
			SELECT	DISTINCT 
					 '1900-01-01 00:00:00.000'	AS VALID_START_DATE
					, @VAR_CurrentUser			AS MOD_USR_NAME
					, @VAR_Effective_Date		AS MOD_DATE_TIME
					, NULL						AS VALID_END_DATE
					, T.TASK_DESCRIPTION_UPDATED AS DESCRIPTION
					, NULL						AS NOTE
					, T.ORG2_ID					AS T0
			FROM dbo.EXM_EMPLOYEE_FEED_110544 T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.TASK_DESCRIPTION_UPDATED
			WHERE T.LOG_ID = @PARM_LOGID
				AND TD.VALID_START_DATE IS NULL
				AND NULLIF(T.TASK_DESCRIPTION_UPDATED, '') IS NOT NULL
				AND COALESCE(T.Processedstatus, 0) & 256 <> 256
		) X

	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	FROM dbo.PERSTASK P
		INNER JOIN
			(
				SELECT	T.EMPLOYEE_ID
						, M.MAX_TASK_ID
						, M.MAX_FROM_DATE
				FROM dbo.EXM_EMPLOYEE_FEED_110544 T
					INNER JOIN
							(
								SELECT MAX(TASK_ID) AS TASK_ID
										, DESCRIPTION
										, T0 
								FROM dbo.TASKDEF 
								WHERE COALESCE(VALID_END_DATE, '99991231') > @VAR_Effective_Date
								GROUP BY DESCRIPTION
										, T0
						) TD ON TD.T0 = T.ORG2_ID
							AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.TASK_DESCRIPTION_UPDATED
					LEFT OUTER JOIN dbo.PERSTASK PT
						INNER JOIN dbo.TASKDEF TD_DP ON TD_DP.TASK_ID = PT.TASK_ID
						INNER JOIN 
							(
								SELECT	PT1.EMPLOYEE_ID
										, MAX(PT1.TASK_ID)	AS MAX_TASK_ID
										, PT1.FROM_DATE		AS MAX_FROM_DATE
								FROM dbo.PERSTASK PT1
									INNER JOIN 
											(
												SELECT	EMPLOYEE_ID
														, MAX(FROM_DATE) AS FROM_DATE
												FROM dbo.PERSTASK
												GROUP BY EMPLOYEE_ID
											) LD ON LD.EMPLOYEE_ID = PT1.EMPLOYEE_ID
													AND LD.FROM_DATE = PT1.FROM_DATE
								WHERE COALESCE(TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
									AND PT1.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
								GROUP BY PT1.EMPLOYEE_ID
										, PT1.FROM_DATE
							) M ON M.EMPLOYEE_ID = PT.EMPLOYEE_ID
								AND M.MAX_TASK_ID = PT.TASK_ID
								AND M.MAX_FROM_DATE = PT.FROM_DATE
						ON PT.EMPLOYEE_ID = T.EMPLOYEE_ID
				WHERE T.LOG_ID = @PARM_LOGID
					AND PT.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PT.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.TASK_DESCRIPTION_UPDATED, '') IS NOT NULL
					AND TD.DESCRIPTION <> TD_DP.DESCRIPTION
					AND COALESCE(T.Processedstatus, 0) & 256 <> 256
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_TASK_ID = P.TASK_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department
	PRINT 'Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, TD.TASK_ID
				, TD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_110544 T
			INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
									AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.TASK_DESCRIPTION_UPDATED
									AND TD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSTASK PT
				INNER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, MAX(FROM_DATE) AS MAX_FROM_DATE
						FROM dbo.PERSTASK
						GROUP BY EMPLOYEE_ID
					) M ON M.EMPLOYEE_ID = PT.EMPLOYEE_ID
						AND M.MAX_FROM_DATE = PT.FROM_DATE
				ON PT.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.EMPLOYEE_ID IS NOT NULL
			AND (TD.TASK_ID <> PT.TASK_ID
				OR PT.TASK_ID IS NULL)
			AND COALESCE(T.Processedstatus, 0) & 256 <> 256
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
		-- Use Existing JOBDEF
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
					, T.POS_DESCRIPTION			AS DESCRIPTION
					, @VAR_ORG1_ID				AS ORG1_ID
					, T.ORG2_ID					AS ORG2_ID
			FROM dbo.EXM_EMPLOYEE_FEED_110544 T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.POS_DESCRIPTION
			WHERE T.LOG_ID = @PARM_LOGID
				AND NULLIF(PD.DESCRIPTION, '') IS NULL
				AND NULLIF(T.POS_DESCRIPTION, '') IS NOT NULL
				AND COALESCE(T.Processedstatus, 0) & 256 <> 256
		) X

	--=============================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	FROM dbo.PERSPOSITION P
		INNER JOIN
			(
				SELECT	T.EMPLOYEE_ID
						, M.MAX_POSITION_ID
						, M.MAX_FROM_DATE
				FROM dbo.EXM_EMPLOYEE_FEED_110544 T
					INNER JOIN
							(
							SELECT MAX(POSITION_ID) AS TASK_ID
									, DESCRIPTION
									, ORG2_ID 
							FROM dbo.POSITIONDEF 
							WHERE COALESCE(VALID_END_DATE, '99991231') > @VAR_Effective_Date
							GROUP BY DESCRIPTION
									, ORG2_ID
						) PD ON PD.ORG2_ID = T.ORG2_ID
							AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.POS_DESCRIPTION
					LEFT OUTER JOIN dbo.PERSPOSITION PP
						INNER JOIN dbo.POSITIONDEF PD_DP ON PD_DP.POSITION_ID = PP.POSITION_ID
						INNER JOIN 
							(
								SELECT	PP1.EMPLOYEE_ID
										, MAX(PP1.POSITION_ID)	AS MAX_POSITION_ID
										, PP1.FROM_DATE		AS MAX_FROM_DATE
								FROM dbo.PERSPOSITION PP1
									INNER JOIN 
											(
												SELECT	EMPLOYEE_ID
														, MAX(FROM_DATE) AS FROM_DATE
												FROM dbo.PERSPOSITION
												GROUP BY EMPLOYEE_ID
											) LD ON LD.EMPLOYEE_ID = PP1.EMPLOYEE_ID
													AND LD.FROM_DATE = PP1.FROM_DATE
								WHERE COALESCE(PP1.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
									AND PP1.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
								GROUP BY PP1.EMPLOYEE_ID
										, PP1.FROM_DATE
							) M ON M.EMPLOYEE_ID = PP.EMPLOYEE_ID
								AND M.MAX_POSITION_ID = PP.POSITION_ID
								AND M.MAX_FROM_DATE = PP.FROM_DATE
						ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
				WHERE T.LOG_ID = @PARM_LOGID
					AND PP.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PP.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.POS_DESCRIPTION, '') IS NOT NULL
					AND PD.DESCRIPTION <> PD_DP.DESCRIPTION
					AND COALESCE(T.Processedstatus, 0) & 256 <> 256
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_POSITION_ID = P.POSITION_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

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
		FROM dbo.EXM_EMPLOYEE_FEED_110544 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.POS_DESCRIPTION
									AND PD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSPOSITION PP 
				INNER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, MAX(FROM_DATE) AS MAX_FROM_DATE
						FROM dbo.PERSPOSITION
						GROUP BY EMPLOYEE_ID
					) M ON M.EMPLOYEE_ID = PP.EMPLOYEE_ID
						AND M.MAX_FROM_DATE = PP.FROM_DATE
				ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.EMPLOYEE_ID IS NOT NULL
			AND (PD.POSITION_ID <> PP.POSITION_ID
				OR PP.POSITION_ID IS NULL)
			AND COALESCE(T.Processedstatus, 0) & 256 <> 256
	--===========================================================================================================================================
	-- Done with POSITION process
	--===========================================================================================================================================

	--===========================================================================================================================================
	-- 0 = Processed successfully
	PRINT '0 = Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110544
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND ProcessedStatus IS NULL
		AND COALESCE(Processedstatus, 0) & 256 <> 256

	--===========================================================================================================================================
	--  DECLARE and set variables for email parameters
	--===========================================================================================================================================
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
				, @SourceFileName	VARCHAR(128)

		SET @Output_Name = 'KCSR_Demographics'

		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_110544
							WHERE ProcessedStatus <> 0
								AND ProcessedStatus & 256 <> 256
								AND (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  1024 = 1024)
								AND LOG_ID = @PARM_LOGID)

		SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_110544 WHERE id = @PARM_LOGID)

		-- Find all errors with the exception of 32 (no ORG9_ID)
		IF @ReportCount > 0
			AND 
			EXISTS	(	SELECT	* 
						FROM dbo.EXM_QC_DESTINATION 
						WHERE Output_Server = @@SERVERNAME 
							AND Output_Name = @Output_Name 
							AND Output_Type = 'Email'
							AND GETDATE() BETWEEN Start_Date AND End_Date 
							AND Deleted = 0)
		BEGIN

			SELECT	@EmailSubject = EmailSubject
					, @EmailTO = 'randy.frain@examinetics.com'
					--, @EmailTO = EmailTo
					--, @EmailCC = EmailCC
					--, @EmailBC = EmailBC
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
				N'<H1><u>KCSR Demographic Update Errors</u></H1>'
				+ N'<H4>The following errors were observed by the KCSR Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>EMPLOYEE_ID</th>'
				+ N'<th>SECOND_ID</th>'
				+ N'<th>ORG9_ID</th>'
				+ N'<th>ClientCode</th>'
				+ N'<th>LAST_NAME</th>'
				+ N'<th>FIRST_NAME</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
								COALESCE(SECOND_ID, '')			AS "td"	, '',
								COALESCE(ORG9_ID, '')			AS "td"	, '',
								COALESCE(ClientCode, '')		AS "td"	, '',
								COALESCE(LAST_NAME, '')			AS "td"	, '',
								COALESCE(FIRST_NAME, '')		AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	EMPLOYEE_ID
									, SECOND_ID
									, ORG9_ID
									, ClientCode
									, LAST_NAME
									, FIRST_NAME
									, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad or Conflicting SECOND_ID'					ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'						ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'					ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'		ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_110544 T
							WHERE ProcessedStatus <> 0
								AND ProcessedStatus & 256 <> 256
								AND (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16)
								AND LOG_ID = @PARM_LOGID
						) T	
						ORDER BY EMPLOYEE_ID
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

				+ N'</table>'
				+ N'<H4>Count of Records: ' + @ReportCount + '<br>'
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
		
		-- Find error 32 (no ORG9_ID) or 1024 (Duplicate Client Codes, could not update the ORG9_ID)
		SET @ReportCount = (SELECT COUNT(DISTINCT ClientCode) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_110544
							WHERE LOG_ID = @PARM_LOGID
								AND (ProcessedStatus &  32 = 32
									OR ProcessedStatus &  1024 = 1024))
		IF @ReportCount > 0
			AND 
			EXISTS	(	SELECT	* 
						FROM dbo.EXM_QC_DESTINATION 
						WHERE Output_Server = @@SERVERNAME 
							AND Output_Name = @Output_Name 
							AND Output_Type = 'Email'
							AND GETDATE() BETWEEN Start_Date AND End_Date 
							AND Deleted = 0)
		BEGIN
			SELECT	@EmailSubject = EmailSubject
					, @EmailTO = 'randy.frain@examinetics.com'
					--, @EmailTO = EmailTo
					--, @EmailCC = EmailCC
					--, @EmailBC = EmailBC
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
				N'<H1><u>KCSR Demographic Update Errors</u></H1>'
				+ N'<H4>The following Facility(s) are not in Navision from KCSR Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>ClientCode</th>'
				+ N'<th>Location</th>'
				+ N'<th>Employee Ct</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(ClientCode, '')		AS "td"	, '',
								COALESCE(LOCATION, '')		AS "td"	, '',
								COALESCE(EMP_CT, '')			AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	ClientCode
									, LOCATION
									, COUNT(*) AS EMP_CT
									, CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'No ORG9_ID' ELSE ' ' END 
									+ CASE	WHEN PROCESSEDSTATUS &  1024 = 1024	THEN 'Duplicate Client Codes, could not update the ORG9_ID'	ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_110544
							WHERE LOG_ID = @PARM_LOGID
								AND (ProcessedStatus &  32 = 32
									OR ProcessedStatus &  1024 = 1024)
							GROUP BY ClientCode
									, LOCATION
									, PROCESSEDSTATUS &  32
									, PROCESSEDSTATUS &  1024
						) T	
						ORDER BY LOCATION
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

				+ N'</table>'
				+ N'<H4>Count of Records: ' + @ReportCount + '<br>'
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

END
GO