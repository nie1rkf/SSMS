USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =========================================================================================================
-- Author:		Randy Frain
-- Create date: 9/8/2017
-- Description:	Stored Procedure to process Tesla Demographics and Audio Test data
-- =========================================================================================================

ALTER PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_111875]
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

	SET @VAR_CurrentUser	= 'Tesla_Feed'				-- Default MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'				-- Default ORG1ID
	SET @VAR_ORG2_ID		= '111875'					-- Default ORG2_ID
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
	--SET @PARM_LOGID	= 1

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
		, LAST_NAME				VARCHAR(30) 
		, FIRST_NAME			VARCHAR(30) 
		, MIDDLE_NAME			VARCHAR(30) 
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
		, LAST_NAME				VARCHAR(30) 
		, FIRST_NAME			VARCHAR(30) 
		, MIDDLE_NAME			VARCHAR(30) 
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
		[MIDDLE_NAME] [VARCHAR](30) NULL,
		[EMPLOYMENT_STATUS] [VARCHAR](12) NULL,
		[GENDER] [VARCHAR](6) NULL DEFAULT ('Male'),
		[BIRTH_DATE] [DATETIME] NULL,
		[ESTAB_NUM] [varchar](1) NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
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

	--=======================================================================================================================================================
	-- Trim all fields
	PRINT 'Trim all fields - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET	SECOND_ID		= NULLIF(RTRIM(LTRIM(REPLACE(SECOND_ID, '-', ''))),'')
		, LAST_NAME		= NULLIF(RTRIM(LTRIM(LAST_NAME)),'')
		, FIRST_NAME	= NULLIF(RTRIM(LTRIM(FIRST_NAME)),'')
		, MIDDLE_NAME	= NULLIF(RTRIM(LTRIM(MIDDLE_NAME)),'')
		, BIRTH_DATE	= NULLIF(RTRIM(LTRIM(BIRTH_DATE)),'')
		, TEST_DATE		= NULLIF(RTRIM(LTRIM(TEST_DATE)),'')
		, TEST_TIME		= NULLIF(RTRIM(LTRIM(TEST_TIME)),'')
		, TEST_TYPE_XM	= 'A'
		, RIGHT_1KHZRT	= RIGHT_1KHZ
		, AUDIOMETER	= NULLIF(RTRIM(LTRIM(AUDIOMETER)),'')
		, AUDCALDATE	= NULLIF(RTRIM(LTRIM(AUDCALDATE)),'')
		, COMMENTS		= NULLIF(RTRIM(LTRIM(COMMENTS)),'')
	WHERE LOG_ID = @PARM_LOGID

	--=======================================================================================================================================================
	-- Update Genders
	PRINT 'Update Genders - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET GENDER = 'M'
	WHERE LOG_ID = @PARM_LOGID
		AND GENDER NOT IN ('F','M') 

	--=======================================================================================================================================================
	-- Update EMPLOYEE_ID from SECOND_ID
	PRINT 'Update EMPLOYEE_ID from SECOND_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN dbo.Personnel P ON P.ORG2_ID = T.ORG2_ID 
								AND P.SECOND_ID = T.SECOND_ID
	WHERE LOG_ID = @PARM_LOGID

/*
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
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN #TBL_CC_Dups C 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = C.ORG_ID
		ON C.ClientCode = T.ClientCode
	WHERE T.LOG_ID = @PARM_LOGID

	-- 256 = No ORG9_ID
	PRINT '256 = No ORG9_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 256
	WHERE LOG_ID = @PARM_LOGID
		AND ORG9_ID IS NULL
*/
	--=======================================================================================================================================================
	-- Convert BIRTH_DATE to BIRTH_DATE_DT
	PRINT 'Convert BIRTH_DATE to BIRTH_DATE_DT - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET	BIRTH_DATE_DT = CONVERT(DATETIME, LEFT(RIGHT(REPLICATE('0', 2) + BIRTH_DATE, 8), 2) + '/' + SUBSTRING(RIGHT(REPLICATE('0', 2) + BIRTH_DATE, 8), 3, 2) + '/' + RIGHT(BIRTH_DATE, 4))
	WHERE LOG_ID = @PARM_LOGID

	-- Convert AUDCALDATE to AUDCALDATE_DT
	PRINT 'Convert AUDCALDATE to AUDCALDATE_DT - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET	AUDCALDATE_DT =  CONVERT(DATETIME, SUBSTRING(AUDCALDATE, 5, 2) + '/' + RIGHT(AUDCALDATE, 2) + '/' + LEFT(AUDCALDATE, 4))
	WHERE LOG_ID = @PARM_LOGID
		AND AUDCALDATE IS NOT NULL

	-- Convert TEST_DATE to TEST_DATE_DT
	PRINT 'Convert TEST_DATE to TEST_DATE_DT - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET	TEST_DATE_DT = CONVERT(DATETIME, LEFT(RIGHT(REPLICATE('0', 2) + TEST_DATE, 8), 2) + '/' + SUBSTRING(RIGHT(REPLICATE('0', 2) + TEST_DATE, 8), 3, 2) + '/' + RIGHT(TEST_DATE, 4))
	WHERE LOG_ID = @PARM_LOGID

	-- Convert TEST_TIME to TEST_TIME_DT
	PRINT 'Convert TEST_TIME to TEST_TIME_DT - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET	TEST_TIME_DT = CONVERT(TIME, LEFT(RIGHT(REPLICATE('0', 3) + TEST_TIME, 4), 2) + ':' + RIGHT(RIGHT(REPLICATE('0', 3) + TEST_TIME, 4), 2), 108)
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(RTRIM(LTRIM(TEST_TIME)),'') IS NOT NULL

	-- Update Test time if NULL
	PRINT 'Update Test time if NULL - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET	TEST_TIME_DT = @Date_DefaultTime
	WHERE LOG_ID = @PARM_LOGID
		AND (NULLIF(RTRIM(LTRIM(TEST_TIME)),'') IS NULL
			OR CONVERT(INT, TEST_TIME) = 0)

	-- UPDATE thresholds if NULL from importing from SSIS
	PRINT 'UPDATE thresholds if NULL from importing from SSIS: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
	SET   LEFT_500HZ	= CASE WHEN LEFT_500HZ	IS NULL THEN 99 ELSE LEFT_500HZ	END 
		, LEFT_1KHZ		= CASE WHEN LEFT_1KHZ	IS NULL THEN 99 ELSE LEFT_1KHZ	END 
		, LEFT_2KHZ		= CASE WHEN LEFT_2KHZ	IS NULL THEN 99 ELSE LEFT_2KHZ	END 
		, LEFT_3KHZ		= CASE WHEN LEFT_3KHZ	IS NULL THEN 99 ELSE LEFT_3KHZ	END 
		, LEFT_4KHZ		= CASE WHEN LEFT_4KHZ	IS NULL THEN 99 ELSE LEFT_4KHZ	END 
		, LEFT_6KHZ		= CASE WHEN LEFT_6KHZ	IS NULL THEN 99 ELSE LEFT_6KHZ	END 
		, LEFT_8KHZ		= CASE WHEN LEFT_8KHZ	IS NULL THEN 99 ELSE LEFT_8KHZ	END 
		, RIGHT_500HZ	= CASE WHEN RIGHT_500HZ	IS NULL THEN 99 ELSE RIGHT_500HZ END
		, RIGHT_1KHZ	= CASE WHEN RIGHT_1KHZ	IS NULL THEN 99 ELSE RIGHT_1KHZ	END 
		, RIGHT_2KHZ	= CASE WHEN RIGHT_2KHZ	IS NULL THEN 99 ELSE RIGHT_2KHZ	END 
		, RIGHT_3KHZ	= CASE WHEN RIGHT_3KHZ	IS NULL THEN 99 ELSE RIGHT_3KHZ	END 
		, RIGHT_4KHZ	= CASE WHEN RIGHT_4KHZ	IS NULL THEN 99 ELSE RIGHT_4KHZ	END 
		, RIGHT_6KHZ	= CASE WHEN RIGHT_6KHZ	IS NULL THEN 99 ELSE RIGHT_6KHZ	END 
		, RIGHT_8KHZ	= CASE WHEN RIGHT_8KHZ	IS NULL THEN 99 ELSE RIGHT_8KHZ	END 
	WHERE LOG_ID = @PARM_LOGID
		AND (LEFT_500HZ		IS NULL
			OR LEFT_1KHZ	IS NULL
			OR LEFT_2KHZ	IS NULL
			OR LEFT_3KHZ	IS NULL
			OR LEFT_4KHZ	IS NULL
			OR LEFT_6KHZ	IS NULL
			OR LEFT_8KHZ	IS NULL
			OR RIGHT_500HZ	IS NULL
			OR RIGHT_1KHZ	IS NULL
			OR RIGHT_2KHZ	IS NULL
			OR RIGHT_3KHZ	IS NULL
			OR RIGHT_4KHZ	IS NULL
			OR RIGHT_6KHZ	IS NULL
			OR RIGHT_8KHZ	IS NULL)

	--=======================================================================================================================================================
	-- 2 = Error if dates are NULL
	PRINT '2 = Error if dates are NULL - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_Tesla
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND (BIRTH_DATE_DT IS NULL	OR TEST_DATE_DT IS NULL) 

	--=======================================================================================================================================================
	-- 4 = Duplicate tests in the Feed Table with the same thresholds from the PREVIOUS LOG_ID
	PRINT '4 = Duplicate tests in the Feed Table with the same thresholds from the PREVIOUS LOG_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 4
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN 	
			(
				SELECT	COALESCE(SECOND_ID,'') + '~'
							+ COALESCE(CONVERT(VARCHAR(10), TEST_DATE_DT, 101),'') + '~'
							+ COALESCE(CONVERT(VARCHAR(25), TEST_TIME_DT, 120),'') + '~'
							+ COALESCE(UPPER(LTRIM(RTRIM(TEST_TYPE_XM))),'') + '~'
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
					FROM dbo.EXMCDF_DataImport_Tesla
					WHERE LOG_ID = @PARM_LOGID - 1
			) X ON X.CompStr = COALESCE(T.SECOND_ID,'') + '~'
								+ COALESCE(CONVERT(VARCHAR(10), T.TEST_DATE_DT, 101),'') + '~'
								+ COALESCE(CONVERT(VARCHAR(25), T.TEST_TIME_DT, 120),'') + '~'
								+ COALESCE(UPPER(LTRIM(RTRIM(T.TEST_TYPE_XM))),'') + '~'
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
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG9_ID, BIRTH_DATE, EMPLOYMENT_STATUS, GENDER, CompSTR)
		SELECT	EMPLOYEE_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG9_ID
				, BIRTH_DATE_DT
				, EMPLOYMENT_STATUS
				, GENDER
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(UPPER(LAST_NAME),'') + '~'
					+ COALESCE(UPPER(FIRST_NAME),'') + '~'
					+ COALESCE(UPPER(MIDDLE_NAME),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE_DT),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'')
					AS CompSTR
		FROM
		(
			SELECT	DISTINCT T.EMPLOYEE_ID
					, T.SECOND_ID
					, T.LAST_NAME
					, T.FIRST_NAME
					, T.MIDDLE_NAME
					, COALESCE(T.ORG9_ID, P.ORG9_ID) AS ORG9_ID
					, T.BIRTH_DATE_DT
					, 'Active' AS EMPLOYMENT_STATUS
					, CASE T.GENDER WHEN 'F' THEN 'Female' ELSE 'Male' END AS GENDER
			FROM dbo.EXMCDF_DataImport_Tesla T
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) & 6 = 0 -- Don't include 2 & 4
				AND T.EMPLOYEE_ID IS NOT NULL
		) T
		
		-- SELECT * FROM #TMP_UPDATE_PERSONNEL
	--=======================================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Create #TMP_EXISTING_PERSONNEL table - ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG9_ID, BIRTH_DATE, EMPLOYMENT_STATUS, GENDER, CompSTR)
		SELECT	EMPLOYEE_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG9_ID
				, BIRTH_DATE
				, EMPLOYMENT_STATUS
				, GENDER
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'')
					AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID
		
	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.ORG9_ID				= COALESCE(U.ORG9_ID, P.ORG9_ID)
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
	INSERT INTO #TMP_NEW_PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
				, BIRTH_DATE, EMPLOYMENT_STATUS, GENDER
				, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	DISTINCT @VAR_CurrentUser AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, SECOND_ID			AS SECOND_ID
				, LAST_NAME			AS LAST_NAME
				, FIRST_NAME		AS FIRST_NAME
				, MIDDLE_NAME		AS MIDDLE_NAME
				, COALESCE(BIRTH_DATE_DT, '19700101') AS BIRTH_DATE
				, 'Active'AS EMPLOYMENT_STATUS
				, CASE GENDER WHEN 'F' THEN 'Female' ELSE 'Male' END AS GENDER
				, '9'				AS ESTAB_NUM
				, 'Employee'		AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID			AS ORG2_ID
				, ORG9_ID			AS ORG9_ID
		FROM dbo.EXMCDF_DataImport_Tesla
		WHERE LOG_ID =  @PARM_LOGID
			AND EMPLOYEE_ID IS NULL

		-- select * from #TMP_NEW_PERSONNEL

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
					, BIRTH_DATE, EMPLOYMENT_STATUS, GENDER
					, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
					, BIRTH_DATE, EMPLOYMENT_STATUS, GENDER
					, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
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
	FROM dbo.EXMCDF_DataImport_Tesla  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.EMPLOYEE_ID IS NULL
	--=======================================================================================================================================================
	-- Done Personnel Records for the rest
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- 1024 = Employee could not be matched - Re-process
	PRINT '1024 = Employee could not be matched - Re-process - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_Tesla
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 512 <> 512
		AND EMPLOYEE_ID IS NULL	

	--=======================================================================================================================================================
	-- 8 = Duplicate tests in the Feed Table with the same thresholds and LOG_ID
	PRINT '8 = Duplicate tests in the Feed Table with the same thresholds and LOG_ID - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_Tesla
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	FROM dbo.EXMCDF_DataImport_Tesla
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedDate, 0) = 0
		AND EMPLOYEE_ID IN (SELECT	EMPLOYEE_ID
							FROM dbo.EXMCDF_DataImport_Tesla
							WHERE LOG_ID = @PARM_LOGID
								AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024
							GROUP BY EMPLOYEE_ID, TEST_DATE_DT,TEST_TIME_DT, LEFT_500HZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, RIGHT_500HZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ
							HAVING COUNT(EMPLOYEE_ID) > 1) 
		AND ID IN (SELECT MIN(ID)
						FROM dbo.EXMCDF_DataImport_Tesla
						WHERE COALESCE(ProcessedDate, 0) = 0
						GROUP BY EMPLOYEE_ID, TEST_DATE_DT, TEST_TIME_DT, LEFT_500HZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, RIGHT_500HZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ
						HAVING COUNT(EMPLOYEE_ID) > 1)

	--=======================================================================================================================================================
	-- 16 = Check for Duplicate in Hearing table with the same thresholds, test time and test type
	PRINT '16 = Check for Duplicate in Hearing table with the same thresholds, test time and test type - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE_DT
							AND	H.TEST_TIME = T.TEST_TIME_DT
							AND	H.TEST_TYPE = T.TEST_TYPE_XM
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
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE_DT
							AND	H.TEST_TIME = T.TEST_TIME_DT
							AND	H.TEST_TYPE = T.TEST_TYPE_XM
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
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE_DT
							AND	H.TEST_TYPE <> T.TEST_TYPE_XM
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024

	--=======================================================================================================================================================
	-- 128 = Check for Duplicate in Hearing table with different Test Time
	PRINT '128 = Check for Duplicate in Hearing table with different Test Time - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 128
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE_DT
							AND	H.TEST_TIME <> T.TEST_TIME_DT
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 1030 = 0 -- Don't include 2, 4 and 1024

	--=======================================================================================================================================================
	-- Update Test Times if there are multiple tests for the same employee on the same date
	PRINT 'Update Test Times if there are multiple tests for the same employee on the same date - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.TEST_TIME_DT = B.TEST_TIME_DT
	FROM dbo.EXMCDF_DataImport_Tesla T
		INNER JOIN
			(
				SELECT	ID
						, DATEADD(MINUTE, ROW_NO, TEST_TIME_DT) AS TEST_TIME_DT
				FROM
				(
					SELECT	ID
							, EMPLOYEE_ID
							, TEST_DATE_DT
							, TEST_TIME_DT
							, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, TEST_DATE_DT, TEST_TIME_DT ORDER BY ID) - 1 AS ROW_NO
					FROM dbo.EXMCDF_DataImport_Tesla 
					WHERE LOG_ID = @PARM_LOGID
						AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
				) A 
				WHERE ROW_NO > 0
			) B ON B.ID = T.ID

	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	DECLARE @Filename VARCHAR(50)
	SET @Filename = (SELECT	LTRIM(RTRIM(REVERSE(SUBSTRING(REVERSE(SourceFileName), 5, CHARINDEX('\', REVERSE(SourceFileName)) - 6))))
					FROM dbo.EXMCDF_DataImportLog_Tesla
					WHERE id = @PARM_LOGID)

	-- Get count to be used in the dbo.[Examinetics$Work Order Line] table
	DECLARE @VAR_CT AS INT
	SET @VAR_CT = (	SELECT COUNT(*) 
					FROM dbo.EXMCDF_DataImport_Tesla T 
					WHERE LOG_ID = @PARM_LOGID
						AND COALESCE(ProcessedStatus, 0) &  1278 = 0) -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
						
	IF @VAR_CT > 0
	BEGIN
		-- SET @VAR_ServiceStart and @VAR_ServiceEnd
		SET @VAR_ServiceStart = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

		SET @VAR_ServiceEnd = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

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
					, @VAR_ServiceStart AS FirstTestDate
					, @VAR_ServiceEnd	AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported
			FROM dbo.EXMCDF_DataImport_Tesla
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

			UPDATE dbo.EXMCDF_DataImport_Tesla
			SET	BATCH_ID = (SELECT BATCH_ID FROM #TMP_Batch_Creation)
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
		END
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================

		--=======================================================================================================================================================
		-- Insert into Hearing table
		--=======================================================================================================================================================
		PRINT 'Insert into Hearing table - ' + CONVERT(VARCHAR(27), GETDATE())
		IF EXISTS (SELECT TOP 1 ID FROM dbo.EXMCDF_DataImport_Tesla WHERE ProcessedStatus IS NULL)
		BEGIN
			BEGIN TRANSACTION

			INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
										, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
										, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID, T0, D1)
				SELECT	EMPLOYEE_ID			AS EMPLOYEE_ID
						, TEST_DATE_DT		AS TEST_DATE
						, TEST_TIME_DT		AS TEST_TIME
						, @VAR_CurrentUser	AS MOD_USR_NAME
						, GETDATE()			AS MOD_DATE_TIME
						, @VAR_ORG1_ID		AS ORG1_ID
						, ORG2_ID
						, ORG9_ID
						, TEST_TYPE_XM		AS TEST_TYPE
						,'999'				AS NOISE_EXPOSURE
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
						, AUDIOMETER		AS T0
						, AUDCALDATE_DT		AS D1
				FROM dbo.EXMCDF_DataImport_Tesla
				WHERE LOG_ID = @PARM_LOGID
					AND COALESCE(ProcessedStatus, 0) &  1278 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 64, 128 and 1024
			COMMIT
		END
	END
	--=======================================================================================================================================================
	-- End inserting into Hearing table
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Processed records
	PRINT 'Processed records - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXMCDF_DataImport_Tesla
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
	SET @Output_Name = 'TeslaDataFeedBatchCreation'

	IF EXISTS (	SELECT 1 
				FROM #TMP_Batch_Creation CR
					LEFT OUTER JOIN 
						(
							SELECT	BATCH_ID
									, COUNT(*) AS TestCount 
							FROM dbo.EXMCDF_DataImport_Tesla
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
				, @EmailTO = 'randy.frain@examinetics.com'
				--, @EmailTO			= EmailTo
				--, @EmailCC			= EmailCC
				--, @EmailBC			= EmailBC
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
			N'<H1>Tesla Batch Creation</H1>'
			+ N'<H4>The following batch records have been created by the Tesla data feed.</H4>'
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
								FROM dbo.EXMCDF_DataImport_Tesla 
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
	SET @Output_Name = 'TeslaDataFeedErrors'

	IF EXISTS (	SELECT 1 
				FROM dbo.EXMCDF_DataImport_Tesla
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
				, @EmailTO = 'randy.frain@examinetics.com'
				--, @EmailTO			= EmailTo
				--, @EmailCC			= EmailCC
				--, @EmailBC			= EmailBC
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
			N'<H1>Tesla Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by the Tesla Demographic update.</H4>'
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
					FROM dbo.EXMCDF_DataImport_Tesla
					WHERE LOG_ID = 1 --@PARM_LOGID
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
									FROM  EXMCDF_DataImport_Tesla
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


