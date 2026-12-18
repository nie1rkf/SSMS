USE [DataPipe_PROD]
GO

/*
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 01/31/2016
-- Description:	Stored procedure to process Spectra Energy Demographic file.
-- ======================================================================================================================
-- Author:		Randy Frain
-- Modification Date: 04/03/2016
-- Description:	Update the code for Department and Jobs to the current practice used in other demographic uploads
--				Previous code had caused an error during processing
-- ======================================================================================================================
-- Author:		Randy Frain
-- Modification Date: 9/21/2017
-- Description:	Update the code for Client Codes to check for duplicates in NAV
-- ======================================================================================================================
-- ======================================================================================================================
-- Author:		Randy Frain
-- Modification Date: 9/21/2017
-- Description:	Changed all reference of Spectra Energy to Enbridge
-- ======================================================================================================================
CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_104320]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;
*/
	declare @PARM_LOGID	INT
	set @PARM_LOGID	= 110

	-- =============================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Bad SECOND_ID
	-- 4		= Duplicate record in file
	-- 8		= No LAST_NAME or FIRST_NAME
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table
	-- 128		= Employee could not be matched - re-process
	-- 256		= Duplicate Client Codes (PA Numbers)
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(25)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(25)	-- Examinetics


	SET @VAR_CurrentUser	= 'Enbridge_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'		-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '104320'			-- Default ORG1_ID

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

	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] [varchar](25) NULL,
		[MOD_USR_NAME] [varchar](20) NULL,
		[MOD_DATE_TIME] [datetime] NULL,
		[SECOND_ID] [varchar](25) NULL,
		[LAST_NAME] [varchar](30) NULL,
		[FIRST_NAME] [varchar](30) NULL,
		[MIDDLE_NAME] [varchar](30) NULL,
		[ESTAB_NUM] [char](1) NULL,
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[FIRST_START_DATE] [datetime] NULL,
		[CURRENT_START_DATE] [datetime] NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
		[HOME_ADDRESS] [varchar](250) NULL,
		[HOME_CITY] [varchar](50) NULL,
		[HOME_STATE_PROV] [varchar](10) NULL,
		[HOME_ZIP_PC] [varchar](10) NULL,
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[HOME_EMAIL] [varchar](256) NULL,
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_ID] [varchar](12) NULL,
		[ORG9_ID] [varchar](12) NULL,
	)
	
	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25) 
		, LAST_NAME				VARCHAR(30) 
		, FIRST_NAME			VARCHAR(30) 
		, MIDDLE_NAME			VARCHAR(30) 
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6) 
		, ORG9_ID				VARCHAR(12) 
		, HOME_ADDRESS			VARCHAR(250) 
		, HOME_CITY				VARCHAR(50) 
		, HOME_STATE_PROV		VARCHAR(10) 
		, HOME_ZIP_PC			VARCHAR(20) 
		, HOME_EMAIL			VARCHAR(256) 
		, EMPLOYMENT_STATUS		VARCHAR(12) 
		, CURRENT_START_DATE	DATETIME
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
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6) 
		, ORG9_ID				VARCHAR(12) 
		, HOME_ADDRESS			VARCHAR(250) 
		, HOME_CITY				VARCHAR(50) 
		, HOME_STATE_PROV		VARCHAR(10) 
		, HOME_ZIP_PC			VARCHAR(20) 
		, HOME_EMAIL			VARCHAR(256) 
		, EMPLOYMENT_STATUS		VARCHAR(12) 
		, CURRENT_START_DATE	DATETIME
		, CompSTR				VARCHAR(8000) 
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
/*
	INSERT INTO #TMP_EMPLOYEES
		SELECT	EMPLOYEE_ID
				, SECOND_ID
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	--=============================================================================================================
	-- Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, JobTitle, WORK_EMAIL
	PRINT 'Trim all Fields: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104320
	SET SECOND_ID			= LTRIM(RTRIM(SECOND_ID))
		, LAST_NAME			= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME		= LTRIM(RTRIM(FIRST_NAME))
		, MIDDLE_NAME		= LTRIM(RTRIM(MIDDLE_NAME))
		, GENDER			= LTRIM(RTRIM(GENDER))
		, CLIENTCODE		= LTRIM(RTRIM(CLIENTCODE))
		, FACILITY_NAME		= LTRIM(RTRIM(FACILITY_NAME))
		, DEPARTMENT		= LTRIM(RTRIM(DEPARTMENT))
		, HOME_ADDRESS		= LTRIM(RTRIM(HOME_ADDRESS))
		, HOME_CITY			= LTRIM(RTRIM(HOME_CITY))
		, HOME_STATE_PROV	= LTRIM(RTRIM(HOME_STATE_PROV))
		, HOME_ZIP_PC		= LTRIM(RTRIM(HOME_ZIP_PC))
		, HOME_EMAIL		= LTRIM(RTRIM(HOME_EMAIL))
		, EMPLOYMENT_STATUS = CASE WHEN EMPLOYMENT_STATUS = 'Inactive' THEN 'NLE' ELSE EMPLOYMENT_STATUS END
		, JOBTITLE			= LTRIM(RTRIM(JOBTITLE))
	WHERE LOG_ID = @PARM_LOGID

	--=============================================================================================================
	-- Error Checking
	--=============================================================================================================
	-- 2 =	BAD SecondID
	PRINT '2 =	BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104320
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE NULLIF(REPLACE(SECOND_ID, 0, ''), '') IS NULL
		AND LOG_ID = @PARM_LOGID

	-- 4 = Duplicate record in file
	PRINT '4 = Start Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_104320 T
		INNER JOIN 	
			(
				SELECT	LOG_ID
						, SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_104320
				GROUP BY LOG_ID
						, SECOND_ID
				HAVING COUNT(SECOND_ID) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
				AND DUP.LOG_ID = T.LOG_ID
	WHERE T.LOG_ID = @PARM_LOGID

	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104320
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)
		AND LOG_ID = @PARM_LOGID

	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Start Duplicate SECOND_ID in PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_104320 T
		INNER JOIN
			(
				SELECT SECOND_ID
				FROM #TMP_EMPLOYEES
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) X ON X.SECOND_ID = T.SECOND_ID
	WHERE COALESCE(T.ProcessedStatus, 0) = 0
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Get ORG9_ID
	--===========================================================================================================================================
	-- Get Duplicate Client Codes to be excluded in updating the ORG9_ID
	PRINT 'Get Duplicate Client Codes to be excluded in updating the ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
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
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	-- 1024 = Duplicate Client Codes
	PRINT '1024 = Duplicate Client Codes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 256
	FROM dbo.EXM_EMPLOYEE_FEED_104320 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.ClientCode
	WHERE T.LOG_ID = @PARM_LOGID

	-- Get ORG9_ID
	PRINT 'Get ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_104320 T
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
		AND COALESCE(ProcessedStatus & 256, 0) <> 256

	-- 32 =	No ORG9_ID
	PRINT '32 =	No ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104320
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	FROM dbo.EXM_EMPLOYEE_FEED_104320
	WHERE ORG9_ID IS NULL
		AND LOG_ID = @PARM_LOGID
	--===========================================================================================================================================
	-- END Get ORG9_ID
	--===========================================================================================================================================

	--===========================================================================================================================================
	-- Update EMPLOYEE_ID based on the SECOND_ID
	PRINT 'Update EMPLOYEE_ID based on the ORG2_ID and SECOND_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = X.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_104320 T
			INNER JOIN #TMP_EMPLOYEES X ON X.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) &  2 <> 2
		AND COALESCE(T.ProcessedStatus, 0) &  16 <> 16
*/
/*
	--===========================================================================================================================================
	-- ADD NEW Employees
	--===========================================================================================================================================
	PRINT 'ADD NEW Employees: ' + CONVERT(VARCHAR(27), GETDATE())
	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] [varchar](25) NULL,
		[MOD_USR_NAME] [varchar](20) NULL,
		[MOD_DATE_TIME] [datetime] NULL,
		[SECOND_ID] [varchar](25) NULL,
		[LAST_NAME] [varchar](30) NULL,
		[FIRST_NAME] [varchar](30) NULL,
		[MIDDLE_NAME] [varchar](30) NULL,
		[ESTAB_NUM] [char](1) NULL,
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[FIRST_START_DATE] [datetime] NULL,
		[CURRENT_START_DATE] [datetime] NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
		[HOME_ADDRESS] [varchar](250) NULL,
		[HOME_CITY] [varchar](50) NULL,
		[HOME_STATE_PROV] [varchar](10) NULL,
		[HOME_ZIP_PC] [varchar](10) NULL,
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[HOME_EMAIL] [varchar](256) NULL,
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_ID] [varchar](12) NULL,
		[ORG9_ID] [varchar](12) NULL,
	)

	INSERT INTO #TMP_NEW_PERSONNEL(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
									, ESTAB_NUM, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
									, EMPLOYEE_TYPE, GENDER, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
									, BIRTH_DATE, HOME_EMAIL, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser		AS MOD_USR_NAME
				, GETDATE()				AS MOD_DATE_TIME
				, T.SECOND_ID			AS SECOND_ID
				, T.LAST_NAME			AS LAST_NAME
				, T.FIRST_NAME			AS FIRST_NAME
				, T.MIDDLE_NAME			AS MIDDLE_NAME
				, '9'					AS ESTAB_NUM
				, T.EMPLOYMENT_STATUS	AS EMPLOYMENT_STATUS
				, T.CURRENT_START_DATE	AS FIRST_START_DATE
				, T.CURRENT_START_DATE	AS CURRENT_START_DATE
				, 'Employee'			AS EMPLOYEE_TYPE
				, COALESCE(T.GENDER, 'Male')	AS GENDER
				, T.HOME_ADDRESS		AS HOME_ADDRESS
				, T.HOME_CITY			AS HOME_CITY
				, T.HOME_STATE_PROV		AS HOME_STATE_PROV
				, T.HOME_ZIP_PC			AS HOME_ZIP_PC
				, COALESCE(T.BIRTH_DATE, '1/1/1970') AS BIRTH_DATE
				, T.HOME_EMAIL			AS HOME_EMAIL
				, @VAR_ORG1_ID			AS ORG1_ID
				, T.ORG2_ID				AS ORG2_ID
				, T.ORG9_ID				AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_104320 T
		WHERE T.EMPLOYEE_ID IS NULL
			AND T.LOG_ID = @PARM_LOGID

	-- SELECT * FROM #TMP_NEW_PERSONNEL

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
					, ESTAB_NUM, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
					, EMPLOYEE_TYPE, GENDER, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
					, BIRTH_DATE, HOME_EMAIL, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
					, ESTAB_NUM, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
					, EMPLOYEE_TYPE, GENDER, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
					, BIRTH_DATE, HOME_EMAIL, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	-- 64 = New Employee added to Personnel Table
	PRINT '64 = New Employee added to Personnel Table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_104320  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE LOG_ID = @PARM_LOGID
	--===========================================================================================================================================
	-- END Adding NEW Employees
	--===========================================================================================================================================
*/

/*
	-- 128 = Employee could not be matched - re-process
	PRINT '128 = Employee could not be matched - re-process: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104320
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
		, ProcessedDate = GETDATE()
	WHERE EMPLOYEE_ID IS NULL
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Create #TMP_UPDATE_PERSONNEL table
	--===========================================================================================================================================
	PRINT 'Create #TMP_UPDATE_PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL
		SELECT	EMPLOYEE_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, COALESCE(BIRTH_DATE, '1/1/1970') AS BIRTH_DATE
				, COALESCE(GENDER, 'Male') AS GENDER
				, ORG9_ID
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_EMAIL
				, EMPLOYMENT_STATUS
				, CURRENT_START_DATE
				, COALESCE(UPPER(LTRIM(RTRIM(NULLIF(LAST_NAME, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(FIRST_NAME, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(MIDDLE_NAME, '')))),'') + '~'
				+ COALESCE(CONVERT(VARCHAR(27), COALESCE(BIRTH_DATE, '1/1/1970')),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(COALESCE(GENDER, 'Male')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(ORG9_ID, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_ADDRESS, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_CITY, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_STATE_PROV, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_ZIP_PC, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_EMAIL, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(EMPLOYMENT_STATUS, '')))),'') + '~'
				+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_104320
		WHERE LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	--===========================================================================================================================================
	PRINT 'Create #TMP_EXISTING_PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL
		SELECT	EMPLOYEE_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, COALESCE(BIRTH_DATE, '1/1/1970') AS BIRTH_DATE
				, COALESCE(GENDER, 'Male') AS GENDER
				, ORG9_ID
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_EMAIL
				, EMPLOYMENT_STATUS
				, CURRENT_START_DATE
				, COALESCE(UPPER(LTRIM(RTRIM(NULLIF(LAST_NAME, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(FIRST_NAME, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(MIDDLE_NAME, '')))),'') + '~'
				+ COALESCE(CONVERT(VARCHAR(27), COALESCE(BIRTH_DATE, '1/1/1970')),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(COALESCE(GENDER, 'Male')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(ORG9_ID, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_ADDRESS, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_CITY, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_STATE_PROV, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_ZIP_PC, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(HOME_EMAIL, '')))),'') + '~'
				+ COALESCE(UPPER(LTRIM(RTRIM(NULLIF(EMPLOYMENT_STATUS, '')))),'') + '~'
				+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	--===========================================================================================================================================
	-- Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	--===========================================================================================================================================
	PRINT 'Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.LAST_NAME			= F.LAST_NAME			
		, P.FIRST_NAME			= F.FIRST_NAME			
		, P.MIDDLE_NAME			= F.MIDDLE_NAME			
		--, P.BIRTH_DATE			= F.BIRTH_DATE			
		--, P.GENDER				= F.GENDER				
		, P.ORG9_ID				= F.ORG9_ID				
		, P.HOME_ADDRESS		= F.HOME_ADDRESS		
		, P.HOME_CITY			= F.HOME_CITY			
		, P.HOME_STATE_PROV		= F.HOME_STATE_PROV		
		, P.HOME_ZIP_PC			= F.HOME_ZIP_PC			
		, P.HOME_EMAIL			= F.HOME_EMAIL			
		, P.EMPLOYMENT_STATUS	= F.EMPLOYMENT_STATUS
		, P.CURRENT_START_DATE	= F.CURRENT_START_DATE
	FROM dbo.PERSONNEL P
		INNER JOIN
			(
				SELECT	U.EMPLOYEE_ID
						, U.LAST_NAME
						, U.FIRST_NAME
						, U.MIDDLE_NAME
						, U.BIRTH_DATE
						, U.GENDER
						, U.ORG9_ID
						, U.HOME_ADDRESS
						, U.HOME_CITY
						, U.HOME_STATE_PROV
						, U.HOME_ZIP_PC
						, U.HOME_EMAIL
						, U.EMPLOYMENT_STATUS
						, U.CURRENT_START_DATE
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID

	--=============================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
	--=============================================================================================================
	PRINT 'Start DEPARTMENT process: ' + CONVERT(VARCHAR(27), GETDATE())
	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	DECLARE @VAR_Effective_Date	DATETIME
	SET @VAR_Effective_Date		= GETDATE()
	
	--  Create #TMP_FEED_DEPT_JOB table
	PRINT 'Create #TMP_FEED_DEPT_JOB table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_FEED_DEPT_JOB
		SELECT	EMPLOYEE_ID
				, DEPARTMENT
				, JobTitle
		FROM dbo.EXM_EMPLOYEE_FEED_104320
		WHERE LOG_ID = @PARM_LOGID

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
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = '104302'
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
							INNER JOIN dbo.EXM_EMPLOYEE_FEED_104320 B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
																AND B.LOG_ID = @PARM_LOGID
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
			INNER JOIN dbo.TASKDEF PD ON PD.T0 = '104320'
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
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = '104320'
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
							INNER JOIN dbo.EXM_EMPLOYEE_FEED_104320 B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
																	AND B.LOG_ID = @PARM_LOGID
						GROUP BY A.EMPLOYEE_ID
					) LD ON LD.EMPLOYEE_ID = PP.EMPLOYEE_ID
							AND LD.FROM_DATE = PP.FROM_DATE
		WHERE COALESCE(PP.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))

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
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = '104320'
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

	-- 0 = Processed successfully
	PRINT '0 = Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104320
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE ProcessedDate IS NULL
		AND ProcessedStatus IS NULL
		AND LOG_ID = @PARM_LOGID
*/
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
			, @ReportCount		VARCHAR(40)
			, @SourceFileName	VARCHAR(128)

	SET @Output_Name = 'Enbridge_Demographics'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_104320
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  32 = 32
								OR ProcessedStatus &  128 = 128)
							AND LOG_ID = @PARM_LOGID)
	
	SET @SourceFileName = (SELECT SourceFileName
							FROM dbo.EXM_EMPLOYEE_FEED_LOG_104320
							WHERE ID = @PARM_LOGID)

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
			N'<H1><u>Enbridge Demographic Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the Enbridge demographic update.<br>'
			+ N'<H4>File Name ' + @SourceFileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>SECOND_ID</th>'
			+ N'<th>ORG2_ID</th>'
			+ N'<th>ORG9_ID</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>MIDDLE_NAME</th>'
			+ N'<th>ProcessStatus</th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'		AS "@style",
							COALESCE(EMPLOYEE_ID, '')	AS "td"	, '', 
							COALESCE(SECOND_ID, '')		AS "td"	, '',
							COALESCE(ORG2_ID, '')		AS "td"	, '',
							COALESCE(ORG9_ID, '')		AS "td"	, '',
							COALESCE(LAST_NAME, '')		AS "td"	, '',
							COALESCE(FIRST_NAME, '')	AS "td"	, '',
							COALESCE(MIDDLE_NAME, '')	AS "td"	, '',
							COALESCE(ProcessStatus, '')	AS "td"	, ''
					FROM 
					(
						SELECT	EMPLOYEE_ID
								, SECOND_ID
								, ORG2_ID
								, ORG9_ID
								, LAST_NAME
								, FIRST_NAME
								, MIDDLE_NAME
								, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad SECOND_ID'								ELSE '' END
								+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'						ELSE '' END
								+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'					ELSE '' END
								+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'		ELSE '' END
								+ CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'No ORG9_ID - PA_Number ' + ClientCode + ' invalid'	ELSE '' END 
								+ CASE	WHEN PROCESSEDSTATUS &  128	 = 128	THEN 'Employee could not be matched - re-process'	ELSE '' END AS ProcessStatus
						FROM dbo.EXM_EMPLOYEE_FEED_104320 T
						WHERE LOG_ID = @PARM_LOGID 
							AND ProcessedStatus <> 0
							AND (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  32 = 32
								OR ProcessedStatus &  128 = 128)
					)T	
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
END
*/



GO


