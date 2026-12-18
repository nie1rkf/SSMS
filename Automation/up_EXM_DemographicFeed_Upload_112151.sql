USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- =========================================================================================================
-- Author:		Randy Frain
-- Create date: 9/8/2017
-- Description:	Stored Procedure to process Google Demographics and Audio Test data
-- =========================================================================================================

ALTER PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_112151]
	@PARM_LOGID	INT
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE @Date_DefaultTime	DATETIME
	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Personnel's ORG2_ID
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @VAR_CurrentUser	= 'Google_Feed'				-- Default MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'				-- Default ORG1ID
	SET @VAR_ORG2_ID		= '112151'					-- Default ORG2_ID
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_ServiceType	= 'DATASVCS'

	--=======================================================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Any Date is that IS NULL
	-- 4		= Duplicate tests in the Feed Table with the same thresholds from the PREVIOUS LOG_ID
	-- 8		= Duplicate tests in the Feed Table with the same thresholds and LOG_ID
	-- 16		= Duplicate record in HEARING Table with the same thresholds, test times and test types
	-- 32		= Duplicate record in HEARING Table with different thresholds
	-- 64		= Duplicate record in HEARING Table with different Test Type
	-- 128		= Duplicate record in HEARING Table with different Test Time
	-- 256		= No ORG9_ID
	-- 512		= New Employee added to Personnel Table
	-- 1024		= Employee could not be matched - Re-process
	-- 2048		= Employee already processed.  Do not Re-process
	-- >= 16384	= Do not reuse - records manually set
	--=======================================================================================================================================================
	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= 36
	--select MAX(id) from dbo.EXMCDF_DataImportlog_Google where coalesce(RecordCount, 0) > 0
	
	IF OBJECT_ID('tempdb..#TMP_EMPLOYEES') IS NOT NULL
		DROP TABLE #TMP_EMPLOYEES

	CREATE TABLE #TMP_EMPLOYEES
	(
		EMPLOYEE_ID	VARCHAR(25)
		, SECOND_ID	VARCHAR(25)
	)

	IF OBJECT_ID('tempdb..#TBL_CC_Dups') IS NOT NULL
		DROP TABLE #TBL_CC_Dups

	CREATE TABLE #TBL_CC_Dups
	(
		ORG_ID			VARCHAR(12)
		, ClientCode	VARCHAR(30)
	)

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25) 
		, SECOND_ID				VARCHAR(25) 
		, LAST_NAME				VARCHAR(30) 
		, FIRST_NAME			VARCHAR(30) 
		, ORG9_ID				VARCHAR(12) 
		, BIRTH_DATE			DATETIME 
		, EMPLOYMENT_STATUS		VARCHAR(12) 
		, GENDER				VARCHAR(6) 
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
		, ORG9_ID				VARCHAR(12) 
		, BIRTH_DATE			DATETIME 
		, EMPLOYMENT_STATUS		VARCHAR(12) 
		, GENDER				VARCHAR(6) 
		, CompSTR				VARCHAR(8000)
	) 

	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] [VARCHAR](25) NULL,
		[MOD_USR_NAME] [VARCHAR](20) NULL,
		[MOD_DATE_TIME] [DATETIME] NULL,
		[SECOND_ID] [VARCHAR](25) NULL,
		[LAST_NAME] [VARCHAR](30) NULL,
		[FIRST_NAME] [VARCHAR](30) NULL,
		[EMPLOYMENT_STATUS] [VARCHAR](12) NULL,
		[GENDER] [VARCHAR](6) NULL,
		[MARITAL_STATUS] [VARCHAR](10) NULL,
		[BIRTH_DATE] [DATETIME] NULL,
		[ORG1_ID] [VARCHAR](12) NULL,
		[ORG2_ID] [VARCHAR](12) NULL,
		[ORG9_ID] [VARCHAR](12) NULL
	)

	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
	DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID								INT IDENTITY(1,1) NOT NULL
		, WO_No							VARCHAR(20) NOT NULL
		, FirstTestDate					DATETIME NULL
		, LastTestDate					DATETIME NULL
		, BATCH_ID						VARCHAR(20) NULL
		, Hearing_Total_Participants	INT NULL
		, Hearing_Tests_Expected		INT NULL
		, Hearing_Tests_Imported		INT NULL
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

	INSERT INTO #TMP_EMPLOYEES
		SELECT	EMPLOYEE_ID
				, SECOND_ID
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID
			AND SECOND_ID IS NOT NULL

	CREATE INDEX tmp_ix0 on #TMP_EMPLOYEES (EMPLOYEE_ID, SECOND_ID)

	--=======================================================================================================================================================
	-- Trim all fields
	PRINT 'Trim all fields - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Google
	SET	ORG9_NAME				= NULLIF(RTRIM(LTRIM(ORG9_NAME)),'')
		, LAST_NAME				= NULLIF(RTRIM(LTRIM(LAST_NAME)),'')
		, FIRST_NAME			= NULLIF(RTRIM(LTRIM(FIRST_NAME)),'')
		, EMPLOYMENT_STATUS		= NULLIF(RTRIM(LTRIM(EMPLOYMENT_STATUS)),'')
		, DEPARTMENT			= NULLIF(RTRIM(LTRIM(DEPARTMENT)),'')
		, POSITION				= NULLIF(RTRIM(LTRIM(POSITION)),'')
		, JOB					= NULLIF(RTRIM(LTRIM(JOB)),'')
		, TEST_TIME				= NULLIF(RTRIM(LTRIM(TEST_TIME)),'')
		, TEST_TYPE				= NULLIF(RTRIM(LTRIM(TEST_TYPE)),'')
		, PROTECTION_USED		= NULLIF(RTRIM(LTRIM(PROTECTION_USED)),'')
		, NOISE_EXPOSURE		= NULLIF(RTRIM(LTRIM(NOISE_EXPOSURE)),'')
		, AUDIOMETER			= NULLIF(RTRIM(LTRIM(AUDIOMETER)),'')
		, SECOND_ID				= NULLIF(RTRIM(LTRIM(SECOND_ID)),'')
	WHERE LOG_ID = @PARM_LOGID

	--=======================================================================================================================================================
	-- Update Genders
	PRINT 'Update Genders - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Google
	SET Gender = 'M'
	WHERE LOG_ID = @PARM_LOGID
		AND Gender NOT IN ('F','M') 

	--=======================================================================================================================================================
	-- Update EMPLOYEE_ID from SECOND_ID
	PRINT 'Update EMPLOYEE_ID from SECOND_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN #TMP_EMPLOYEES P ON P.SECOND_ID = T.SECOND_ID
	WHERE LOG_ID = @PARM_LOGID
	
	--=======================================================================================================================================================
	-- ORG9_ID
	--=======================================================================================================================================================
	INSERT INTO #TBL_CC_Dups
		SELECT	A.ORG_ID
				, Split.A.value('.', 'varchar(20)') AS ClientCode
		FROM
		(
			SELECT	ORG_ID	
					, ClientCode
					, CONVERT(XML, '<M>' + REPLACE(ClientCode, '|', '</M><M>') + '</M>') AS STRING
			FROM dbo.EXM_ORGINFO
			WHERE COMPANY = @VAR_ORG2_ID
				AND Inactive = 0
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	-- Update ORG9_ID
	PRINT 'Update ORG9_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_NAME = O.ORG_NAME
		, T.ORG9_ID = O.ORG_ID
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN #TBL_CC_Dups C 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = C.ORG_ID
		ON C.ClientCode = T.ClientCode
	WHERE T.LOG_ID = @PARM_LOGID

	-- 256 = No ORG9_ID
	PRINT '256 = No ORG9_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Google
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 256
	WHERE LOG_ID = @PARM_LOGID
		AND ORG9_ID IS NULL

	--=======================================================================================================================================================
	-- Convert TEST_TIME to TEST_TIME_DT
	PRINT 'Convert TEST_TIME to TEST_TIME_DT - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Google
	SET	TEST_TIME_DT = CONVERT(TIME, LEFT(RIGHT(REPLICATE('0', 3) + TEST_TIME, 4), 2) + ':' + RIGHT(RIGHT(REPLICATE('0', 3) + TEST_TIME, 4), 2), 108)
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(RTRIM(LTRIM(TEST_TIME)),'') IS NOT NULL

	-- Update Test time if NULL
	PRINT 'Update Test time if NULL - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Google
	SET	TEST_TIME_DT = @Date_DefaultTime
	WHERE LOG_ID = @PARM_LOGID
		AND (NULLIF(RTRIM(LTRIM(TEST_TIME)),'') IS NULL
			OR CONVERT(INT, TEST_TIME) = 0)

	-- Update Thresholds IS NULL to 92
	-- Depending data type of the first row of the file, if numeric, Thresholds of NT will appear as NULL
	-- IF first row of the file is VARCHAR, Thresholds of NT will appear as planned
	PRINT 'Update Thresholds IS NULL to 92 - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Google
	SET	LEFT_500HZ =  CASE WHEN LEFT_500HZ IS NULL THEN 92 ELSE LEFT_500HZ	END
		, LEFT_1KHZ = CASE WHEN LEFT_1KHZ IS NULL THEN 92 ELSE LEFT_1KHZ	END
		, LEFT_2KHZ = CASE WHEN LEFT_2KHZ IS NULL THEN 92 ELSE LEFT_2KHZ	END
		, LEFT_3KHZ = CASE WHEN LEFT_3KHZ IS NULL THEN 92 ELSE LEFT_3KHZ	END
		, LEFT_4KHZ = CASE WHEN LEFT_4KHZ IS NULL THEN 92 ELSE LEFT_4KHZ	END
		, LEFT_6KHZ = CASE WHEN LEFT_6KHZ IS NULL THEN 92 ELSE LEFT_6KHZ	END
		, LEFT_8KHZ = CASE WHEN LEFT_8KHZ IS NULL THEN 92 ELSE LEFT_8KHZ	END
		, RIGHT_500HZ = CASE WHEN RIGHT_500HZ IS NULL THEN 92 ELSE RIGHT_500HZ	END
		, RIGHT_1KHZ =	CASE WHEN RIGHT_1KHZ IS NULL THEN 92 ELSE RIGHT_1KHZ	END
		, RIGHT_2KHZ =	CASE WHEN RIGHT_2KHZ IS NULL THEN 92 ELSE RIGHT_2KHZ	END
		, RIGHT_3KHZ =	CASE WHEN RIGHT_3KHZ IS NULL THEN 92 ELSE RIGHT_3KHZ	END
		, RIGHT_4KHZ =	CASE WHEN RIGHT_4KHZ IS NULL THEN 92 ELSE RIGHT_4KHZ	END
		, RIGHT_6KHZ =	CASE WHEN RIGHT_6KHZ IS NULL THEN 92 ELSE RIGHT_6KHZ	END
		, RIGHT_8KHZ =	CASE WHEN RIGHT_8KHZ IS NULL THEN 92 ELSE RIGHT_8KHZ	END
	WHERE LOG_ID = @PARM_LOGID
		AND (LEFT_500HZ IS NULL
			OR	LEFT_1KHZ IS NULL
			OR	LEFT_2KHZ IS NULL
			OR	LEFT_3KHZ IS NULL
			OR	LEFT_4KHZ IS NULL
			OR	LEFT_6KHZ IS NULL
			OR	LEFT_8KHZ IS NULL
			OR	RIGHT_500HZ IS NULL
			OR	RIGHT_1KHZ IS NULL
			OR	RIGHT_2KHZ IS NULL
			OR	RIGHT_3KHZ IS NULL
			OR	RIGHT_4KHZ IS NULL
			OR	RIGHT_6KHZ IS NULL
			OR	RIGHT_8KHZ IS NULL)

	--=======================================================================================================================================================
	-- 2 = Error if dates are NULL
	PRINT '2 = Error if dates are NULL - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_Google
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND (BIRTH_DATE IS NULL	OR TEST_DATE IS NULL) 

	--=======================================================================================================================================================
	-- 4 = Duplicate tests in the Feed Table with the same thresholds from the PREVIOUS LOG_ID
	PRINT '4 = Duplicate tests in the Feed Table with the same thresholds from the PREVIOUS LOG_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 4
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN 	
			(
				SELECT	COALESCE(SECOND_ID,'') + '~'
							+ COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(25), TEST_TIME_DT, 120),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(TEST_TYPE))),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), LEFT_500HZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), LEFT_1KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), LEFT_2KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), LEFT_3KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), LEFT_4KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), LEFT_6KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), LEFT_8KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), RIGHT_500HZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), RIGHT_1KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), RIGHT_2KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), RIGHT_3KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), RIGHT_4KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), RIGHT_6KHZ),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(2), RIGHT_8KHZ),'') AS CompStr
					FROM dbo.EXMCDF_DataImport_Google
					WHERE LOG_ID = @PARM_LOGID - 1
			) X ON X.CompStr = COALESCE(T.SECOND_ID,'') + '~'
								+ COALESCE(CONVERT(VARCHAR(10), T.TEST_DATE, 101),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(25), T.TEST_TIME_DT, 120),'') + '~'
								+ COALESCE(UPPER(LTRIM(RTRIM(T.TEST_TYPE))),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.LEFT_500HZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.LEFT_1KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.LEFT_2KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.LEFT_3KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.LEFT_4KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.LEFT_6KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.LEFT_8KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.RIGHT_500HZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.RIGHT_1KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.RIGHT_2KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.RIGHT_3KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.RIGHT_4KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.RIGHT_6KHZ),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(2), T.RIGHT_8KHZ),'') 

	WHERE T.LOG_ID = @PARM_LOGID

	--=======================================================================================================================================================
	-- Prepare to update Personnel records
	-- Create #TMP_UPDATE_PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Start Create #TMP_UPDATE_PERSONNEL table - ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG9_ID, BIRTH_DATE, EMPLOYMENT_STATUS, GENDER, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG9_ID
				, BIRTH_DATE
				, EMPLOYMENT_STATUS
				, GENDER
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'')
					AS CompSTR
		FROM
		(
			SELECT	DISTINCT T.EMPLOYEE_ID
					, T.SECOND_ID
					, T.LAST_NAME
					, T.FIRST_NAME
					, COALESCE(T.ORG9_ID, P.ORG9_ID) AS ORG9_ID
					, T.BIRTH_DATE
					, CASE WHEN T.EMPLOYMENT_STATUS <> 'Active' THEN 'NLE' ELSE T.EMPLOYMENT_STATUS END AS EMPLOYMENT_STATUS
					, CASE T.GENDER WHEN 'F' THEN 'Female' ELSE 'Male' END AS GENDER
			FROM dbo.EXMCDF_DataImport_Google T
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) & 6 = 0 -- Don't include 2 & 4
				AND T.EMPLOYEE_ID IS NOT NULL
		) T

	--=======================================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Create #TMP_EXISTING_PERSONNEL table - ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG9_ID, BIRTH_DATE, EMPLOYMENT_STATUS, GENDER, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG9_ID
				, BIRTH_DATE
				, EMPLOYMENT_STATUS
				, GENDER
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'')
					AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= U.SECOND_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.ORG9_ID				= U.ORG9_ID
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.GENDER				= U.GENDER
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Add new employees to dbo.PERSONNEL table - ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME,
				BIRTH_DATE, EMPLOYMENT_STATUS, GENDER, 
				MARITAL_STATUS, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	DISTINCT @VAR_CurrentUser AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, SECOND_ID			AS SECOND_ID
				, LAST_NAME			AS LAST_NAME
				, FIRST_NAME		AS FIRST_NAME
				, BIRTH_DATE		AS BIRTH_DATE
				, CASE WHEN EMPLOYMENT_STATUS <> 'Active' THEN 'NLE' ELSE EMPLOYMENT_STATUS END AS EMPLOYMENT_STATUS
				, CASE GENDER WHEN 'F' THEN 'Female' ELSE 'Male' END AS GENDER
				, 'Yes'				AS MARITAL_STATUS
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID			AS ORG2_ID
				, ORG9_ID			AS ORG9_ID
		FROM dbo.EXMCDF_DataImport_Google
		WHERE LOG_ID =  @PARM_LOGID
			AND EMPLOYEE_ID IS NULL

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME,
					BIRTH_DATE, EMPLOYMENT_STATUS, GENDER, 
					MARITAL_STATUS, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME
					, SECOND_ID
					, LAST_NAME, FIRST_NAME,
					BIRTH_DATE, EMPLOYMENT_STATUS, GENDER, 
					MARITAL_STATUS, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	-- 512 = New Employee added to Personnel Table
	PRINT '512 = New Employee added to Personnel Table - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 512
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_Google  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.EMPLOYEE_ID IS NULL
	--=======================================================================================================================================================
	-- Done Personnel Records for the rest
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- 1024 = Employee could not be matched - Re-process
	PRINT '1024 = Employee could not be matched - Re-process - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_Google
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 512 <> 512
		AND EMPLOYEE_ID IS NULL	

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
	INSERT INTO #TMP_FEED_DEPT_JOB
		SELECT	EMPLOYEE_ID
				, DEPARTMENT AS DEPARTMENT
				, JOB AS JOB
		FROM dbo.EXMCDF_DataImport_Google
		WHERE LOG_ID = 36 --@PARM_LOGID
			AND (DEPARTMENT IS NOT NULL OR JOB IS NOT NULL)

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
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	FROM dbo.PERSTASK P
		INNER JOIN #TMP_FEED_DEPT_JOB F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN #TMP_DEPARTMENT T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND T.TASK_ID = P.TASK_ID
									AND T.FROM_DATE = P.FROM_DATE
	WHERE F.DEPARTMENT <> T.DESCRIPTION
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

	--=======================================================================================================================================================
	-- 8 = Duplicate tests in the Feed Table with the same thresholds and LOG_ID
	PRINT '8 = Duplicate tests in the Feed Table with the same thresholds and LOG_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_Google
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	FROM dbo.EXMCDF_DataImport_Google
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedDate, 0) = 0
		AND EMPLOYEE_ID IN (SELECT	EMPLOYEE_ID
							FROM dbo.EXMCDF_DataImport_Google
							WHERE LOG_ID = @PARM_LOGID
								AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024
							GROUP BY EMPLOYEE_ID, TEST_DATE,TEST_TIME_DT, LEFT_500HZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, RIGHT_500HZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ
							HAVING COUNT(EMPLOYEE_ID) > 1) 
		AND ID IN (SELECT MIN(ID)
						FROM dbo.EXMCDF_DataImport_Google
						WHERE COALESCE(ProcessedDate, 0) = 0
						GROUP BY EMPLOYEE_ID, TEST_DATE, TEST_TIME_DT, LEFT_500HZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, RIGHT_500HZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ
						HAVING COUNT(EMPLOYEE_ID) > 1)

	--=======================================================================================================================================================
	-- 16 = Check for Duplicate in Hearing table with the same thresholds, test time and test type
	PRINT '16 = Check for Duplicate in Hearing table with the same thresholds, test time and test type - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE
							AND	H.TEST_TIME = T.TEST_TIME_DT
							AND	H.TEST_TYPE = T.TEST_TYPE
							AND H.LEFT_500HZ = T.LEFT_500HZ
							AND H.LEFT_1KHZ = T.LEFT_1KHZ
							AND H.LEFT_2KHZ = T.LEFT_2KHZ
							AND H.LEFT_3KHZ = T.LEFT_3KHZ
							AND H.LEFT_4KHZ = T.LEFT_4KHZ
							AND H.LEFT_6KHZ = T.LEFT_6KHZ
							AND H.LEFT_8KHZ = T.LEFT_8KHZ
							AND H.RIGHT_500HZ = T.RIGHT_500HZ
							AND H.RIGHT_1KHZ = T.RIGHT_1KHZ
							AND H.RIGHT_2KHZ = T.RIGHT_2KHZ
							AND H.RIGHT_3KHZ = T.RIGHT_3KHZ
							AND H.RIGHT_4KHZ = T.RIGHT_4KHZ
							AND H.RIGHT_6KHZ = T.RIGHT_6KHZ
							AND H.RIGHT_8KHZ = T.RIGHT_8KHZ
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024

	--=======================================================================================================================================================
	-- 32 = Check for Duplicate in Hearing table with different thresholds
	PRINT '32 = Check for Duplicate in Hearing table with different thresholds - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 32
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE
							AND	H.TEST_TIME = T.TEST_TIME_DT
							AND	H.TEST_TYPE = T.TEST_TYPE
							AND (H.LEFT_500HZ <> T.LEFT_500HZ
							OR H.LEFT_1KHZ <> T.LEFT_1KHZ
							OR H.LEFT_2KHZ <> T.LEFT_2KHZ
							OR H.LEFT_3KHZ <> T.LEFT_3KHZ
							OR H.LEFT_4KHZ <> T.LEFT_4KHZ
							OR H.LEFT_6KHZ <> T.LEFT_6KHZ
							OR H.LEFT_8KHZ <> T.LEFT_8KHZ
							OR H.RIGHT_500HZ <> T.RIGHT_500HZ
							OR H.RIGHT_1KHZ <> T.RIGHT_1KHZ
							OR H.RIGHT_2KHZ <> T.RIGHT_2KHZ
							OR H.RIGHT_3KHZ <> T.RIGHT_3KHZ
							OR H.RIGHT_4KHZ <> T.RIGHT_4KHZ
							OR H.RIGHT_6KHZ <> T.RIGHT_6KHZ
							OR H.RIGHT_8KHZ <> T.RIGHT_8KHZ)
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024

	--=======================================================================================================================================================
	-- 64 = Check for Duplicate in Hearing table with different Test Type
	PRINT '64 = Check for Duplicate in Hearing table with different Test Type - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE
							AND	H.TEST_TYPE <> T.TEST_TYPE
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024

	--=======================================================================================================================================================
	-- 128 = Check for Duplicate in Hearing table with different Test Time
	PRINT '128 = Check for Duplicate in Hearing table with different Test Time - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 128
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE
							AND	H.TEST_TIME <> T.TEST_TIME_DT
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024

	--=======================================================================================================================================================
	-- Update Test Times if there are multiple tests for the same employee on the same date
	PRINT 'Update Test Times if there are multiple tests for the same employee on the same date - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.TEST_TIME_DT = B.TEST_TIME_DT
	FROM dbo.EXMCDF_DataImport_Google T
		INNER JOIN
			(
				SELECT	ID
						, DATEADD(MINUTE, ROW_NO, TEST_TIME_DT) AS TEST_TIME_DT
				FROM
				(
					SELECT	ID
							, EMPLOYEE_ID
							, TEST_DATE
							, TEST_TIME_DT
							, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, TEST_DATE, TEST_TIME_DT ORDER BY ID) - 1 AS ROW_NO
					FROM dbo.EXMCDF_DataImport_Google 
					WHERE LOG_ID = @PARM_LOGID
						AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
				) A 
				WHERE ROW_NO > 0
			) B ON B.ID = T.ID

	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	-- Get count to be used in the dbo.[Examinetics$Work Order Line] table
	DECLARE @VAR_CT AS INT
	SET @VAR_CT = (	SELECT COUNT(*) 
					FROM dbo.EXMCDF_DataImport_Google T 
					WHERE LOG_ID = @PARM_LOGID
						AND COALESCE(ProcessedStatus, 0) &  1278 = 0) -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
						
	IF @VAR_CT > 0
	BEGIN
		-- SET @VAR_ServiceStart and @VAR_ServiceEnd
		SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

		-- dbo.[Examinetics$Work Order Header]
		Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG2_ID, 'SVCDATAIMPORT', @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '', @WO_No = @VAR_WO_No OUTPUT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Customers]
		Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG2_ID 

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Line]
		Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG2_ID, 'TEST', '5036', @VAR_CT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No

		--=========================================================================================================
		-- END Create WO in Navision
		--=========================================================================================================

		--=======================================================================================================================================================
		-- Batch Creation for only the NEW test data that is received
		--=======================================================================================================================================================
		PRINT 'Batch Creation for only the NEW test data that is received - ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO #TMP_Batch_Creation (WO_No, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
			SELECT	@VAR_WO_No		AS WO_No
					, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS FirstTestDate
					, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported
			FROM dbo.EXMCDF_DataImport_Google
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
			HAVING COUNT(EMPLOYEE_ID) > 0

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_Batch_Creation)
		BEGIN
			BEGIN TRANSACTION
		
			DECLARE @BatchCount				INT 
			DECLARE @BatchCurrentNumberOUT	INT
			DECLARE @BatchNewSerialNumberLow INT
			SET @BatchCount = (SELECT COUNT(*) from #TMP_Batch_Creation)

			EXEC dbo.up_EXM_GetSerialNumber 'BATCH', @BatchCount, @BatchCurrentNumberOUT OUTPUT

			IF @BatchCurrentNumberOUT <= 0 
			BEGIN
				PRINT 'ERROR: Could not acquire new IDs for new batch.' 
				RETURN
			END

			SET @BatchNewSerialNumberLow = @BatchCurrentNumberOUT - (@BatchCount - 1)

			UPDATE #TMP_Batch_Creation
			SET BATCH_ID = @BatchNewSerialNumberLow + (ID-1)

			DECLARE @Filename VARCHAR(50)
			SET @Filename = (SELECT	LTRIM(RTRIM(REVERSE(SUBSTRING(REVERSE(SourceFileName), 6, CHARINDEX('\', REVERSE(SourceFileName)) - 6))))
							FROM dbo.EXMCDF_DataImportLog_Google
							WHERE id = @PARM_LOGID)

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical
									, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer)
				SELECT	BATCH_ID				AS BATCH_ID
						, @VAR_CurrentUser		AS MOD_USR_NAME
						, GETDATE()				AS MOD_DATE_TIME
						, CONVERT(VARCHAR(10), FirstTestDate, 101) + ' - ' 
							+ CONVERT(VARCHAR(10), LastTestDate, 101) AS DESCRIPTION
						, WO_No					AS WO_No
						,'3RD_PARTY'			AS Source_Type
						, 'Data Imported-File:' + @Filename	AS Source_Detail
						, @VAR_ORG2_ID			AS Company_No
						, FirstTestDate			AS Start
						, LastTestDate			AS Stop
						, 0						AS Historical
						, Hearing_Total_Participants	AS Hearing_Total_Participants
						, Hearing_Tests_Expected		AS Hearing_Tests_Expected	
						, Hearing_Tests_Imported		AS Hearing_Tests_Imported	
						, GETDATE()						AS Hearing_Date_Imported		
						, @VAR_CurrentUser				AS Hearing_Name_Importer		
				FROM #TMP_Batch_Creation
			COMMIT

			UPDATE dbo.EXMCDF_DataImport_Google
			SET	BATCH_ID = (SELECT BATCH_ID FROM #TMP_Batch_Creation)
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
		END
	END
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================


		--=======================================================================================================================================================
		-- Insert into Hearing table
		--=======================================================================================================================================================
		PRINT 'Insert into Hearing table - ' + CONVERT(VARCHAR(27), GETDATE())
		IF EXISTS (SELECT TOP 1 ID FROM dbo.EXMCDF_DataImport_Google WHERE ProcessedStatus IS NULL)
		BEGIN
			BEGIN TRANSACTION

			INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE, TEST_NOTES
										, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
										, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID)
				SELECT	EMPLOYEE_ID			AS EMPLOYEE_ID
						, TEST_DATE			AS TEST_DATE
						, TEST_TIME_DT		AS TEST_TIME
						, @VAR_CurrentUser	AS MOD_USR_NAME
						, GETDATE()			AS MOD_DATE_TIME
						, @VAR_ORG1_ID		AS ORG1_ID
						, ORG2_ID
						, ORG9_ID
						, 'A'				AS TEST_TYPE
						,'999'				AS NOISE_EXPOSURE
						,'Audiometer: ' + AUDIOMETER AS TEST_NOTES
						, LEFT_500HZ		AS LEFT_500HZ
						, LEFT_1KHZ			AS LEFT_1KHZ
						, LEFT_2KHZ			AS LEFT_2KHZ
						, LEFT_3KHZ			AS LEFT_3KHZ
						, LEFT_4KHZ			AS LEFT_4KHZ
						, LEFT_6KHZ			AS LEFT_6KHZ
						, LEFT_8KHZ			AS LEFT_8KHZ
						, RIGHT_500HZ		AS RIGHT_500HZ
						, RIGHT_1KHZ		AS RIGHT_1KHZ
						, RIGHT_2KHZ		AS RIGHT_2KHZ
						, RIGHT_3KHZ		AS RIGHT_3KHZ
						, RIGHT_4KHZ		AS RIGHT_4KHZ
						, RIGHT_6KHZ		AS RIGHT_6KHZ
						, RIGHT_8KHZ		AS RIGHT_8KHZ
						, RIGHT_1KHZ		AS RIGHT_1KHZRT
						, BATCH_ID			AS BATCH_ID
				FROM dbo.EXMCDF_DataImport_Google
				WHERE LOG_ID = @PARM_LOGID
					AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
			COMMIT
		END

	--=======================================================================================================================================================
	-- End inserting into Hearing table
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Processed records
	PRINT 'Processed records - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Google
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 0
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) = 0

	--=======================================================================================================================================================
	-- Send Emails
	--=======================================================================================================================================================
	-- Batch Creation Email
	PRINT 'Batch Creation Email - ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @Output_Name VARCHAR(50)
	SET @Output_Name = 'GoogleDataFeedBatchCreation'

	IF EXISTS (	SELECT 1 
				FROM #TMP_Batch_Creation CR
					LEFT OUTER JOIN 
						(
							SELECT	BATCH_ID
									, COUNT(*) AS TestCount 
							FROM dbo.EXMCDF_DataImport_Google
							WHERE LOG_ID = @PARM_LOGID
								AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
							GROUP BY BATCH_ID
						) CNT on CNT.BATCH_ID = CR.BATCH_ID
				WHERE CR.BATCH_ID IS NOT NULL)
		AND 
			EXISTS (SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0
					)
	BEGIN
		DECLARE @EmailSubject		VARCHAR(255)
		DECLARE @EmailTO			VARCHAR(500)
		DECLARE @EmailCC			VARCHAR(500)
		DECLARE @EmailBC			VARCHAR(500)
		DECLARE @EmailProfileName	VARCHAR(255)
		DECLARE @EmailFrom			VARCHAR(255)
		DECLARE @EmailImportance	VARCHAR(40)
		DECLARE @EmailSensitivity	VARCHAR(40)

		SELECT	@EmailSubject		= EmailSubject
				--, @EmailTO = 'randy.frain@examinetics.com'
				, @EmailTO			= EmailTo
				, @EmailCC			= EmailCC
				, @EmailBC			= EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom		= NULLIF(EmailFrom , 'Default')
				, @EmailImportance	= EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date AND End_Date 
			AND Deleted = 0  

		DECLARE @tableHTML  NVARCHAR(MAX) ;

		SET @tableHTML =
			N'<H1>Google Batch Creation</H1>'
			+ N'<H4>The following batch records have been created by the Google data feed.</H4>'
			+ N'<H4>File : ' + @Filename +'</H4>'
			+ N'<H4>' + CONVERT(VARCHAR(128), serverproperty('servername')) + ':' + db_name() +'</H4>' +
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>WO No</th>'
			+ N'<th>Batch ID</th>'
			+ N'<th>From</th>'
			+ N'<th>To</th>'
			+ N'<th>Tests Loaded</th>'
			+ N'</tr>' 
			+ N'<center>'
			+ CAST((SELECT	td = CR.WO_No, '',
							td = CR.BATCH_ID, '',
							td = CONVERT(CHAR(10), CR.FirstTestDate, 101), '',
							td = CONVERT(CHAR(10), CR.LastTestDate, 101), '',
							td = CONVERT(CHAR(10), CNT.TestCount), ''
					FROM #TMP_Batch_Creation CR
						LEFT OUTER JOIN
							(
								SELECT	BATCH_ID
										, COUNT(*) AS TestCount 
								FROM dbo.EXMCDF_DataImport_Google 
								WHERE LOG_ID = @PARM_LOGID
									AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
								GROUP BY BATCH_ID
							) CNT on CNT.BATCH_ID = CR.BATCH_ID
					WHERE CR.BATCH_ID IS NOT NULL
					ORDER BY CR.BATCH_ID
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX) ) 
				+ N'</table>' ;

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
				, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
	END 

	--=======================================================================================================================================================
	-- SEND ERRORS EMAIL
	PRINT 'SEND ERRORS EMAIL - ' + CONVERT(VARCHAR(27), GETDATE())
	SET @Output_Name = 'GoogleDataFeedErrors'

	IF EXISTS (	SELECT 1 
				FROM dbo.EXMCDF_DataImport_Google
				WHERE LOG_ID = @PARM_LOGID
					AND ProcessedStatus BETWEEN 1 AND 16383
					AND ProcessedStatus & 4 <> 4 
					AND ProcessedStatus & 8 <> 8
					AND ProcessedStatus & 16 <> 16
					AND ProcessedStatus & 64 <> 64
					AND ProcessedStatus & 128 <> 128
					AND ProcessedStatus & 512 <> 512 
				)   
		AND 
			EXISTS (SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0
					)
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
		FROM EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date AND End_Date 
			AND Deleted = 0  
			
		SET @tableHTML =
			+ N'<H1>Google Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by the Google demographic update.</H4>'
			+ N'<H4>File : ' + @Filename +'</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>ID</th>'
			+ N'<th>Employee ID</th>'
			+ N'<th>Second ID</th>'
			+ N'<th>Last Name</th>'
			+ N'<th>First Name</th>'
			+ N'<th>Test Date</th>'
			+ N'<th>Processed Status</th>'
			+ N'<th>Comment</th>'
			+ N'</tr>' 
			+ CAST ((SELECT td = COALESCE(			ID				, '')	, '',
							td = COALESCE(			EMPLOYEE_ID		, '')	, '',
							td = COALESCE(			SECOND_ID		, '')	, '',
							td = COALESCE(			LAST_NAME		, '')	, '',
							td = COALESCE(			FIRST_NAME		, '')	, '',
							td = CONVERT(CHAR(15),	TEST_DATE		, 101)	, '',	
							td = COALESCE(			ProcessedStatus, '')	, '',
							td = COALESCE(	CASE WHEN ProcessedStatus &  2	 = 2	THEN '[A date is NULL]' ELSE '' END +  
											CASE WHEN ProcessedStatus &  32	 = 32	THEN '[The test record in DataPipe Hearing table has different thresholds]' ELSE '' END +  
											--CASE WHEN ProcessedStatus &  64	 = 64	THEN '[The test record in DataPipe Hearing table has different Test Type]' ELSE '' END +  
											CASE WHEN ProcessedStatus &  256 = 256	THEN '[No ORG9_ID]' ELSE '' END +  
											CASE WHEN ProcessedStatus &  1024 = 1024 THEN '[Employee could not be matched - will be re-processed]' ELSE '' END, '') , ''
					FROM dbo.EXMCDF_DataImport_Google
					WHERE LOG_ID = @PARM_LOGID
						AND ProcessedStatus BETWEEN 1 AND 16383
						AND ProcessedStatus & 4 <> 4 
						AND ProcessedStatus & 8 <> 8
						AND ProcessedStatus & 16 <> 16
						AND ProcessedStatus & 64 <> 64
						AND ProcessedStatus & 128 <> 128
						AND ProcessedStatus & 512 <> 512
					ORDER BY LAST_NAME
							, FIRST_NAME
							, SECOND_ID
							, EMPLOYEE_ID 
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX) ) 
			+ N'</table>' 
			+ N'<i>' 
			+ CONVERT(VARCHAR(128), (SELECT COUNT(*) 
									FROM  EXMCDF_DataImport_Google
									WHERE LOG_ID = @PARM_LOGID
										AND ProcessedStatus BETWEEN 1 AND 16383
										AND ProcessedStatus & 4 <> 4 
										AND ProcessedStatus & 8 <> 8
										AND ProcessedStatus & 16 <> 16
										AND ProcessedStatus & 64 <> 64
										AND ProcessedStatus & 128 <> 128
										AND ProcessedStatus & 512 <> 512))
			+'</i></p>' 
			+ N'<i>' 
			+ CONVERT(VARCHAR(128), serverproperty('servername')) + ':' + db_name() 
			+'</i>';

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
			, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
	END 
END
GO


