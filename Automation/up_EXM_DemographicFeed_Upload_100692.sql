USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 3/25/2016
-- Description:	Stored procedure to process Ameren Demographic file
-- ======================================================================================================================
-- ======================================================================================================================
-- Modified:	Randy Frain
-- Date:		12/26/2017
-- Description:	Ameren added additional fields to the demographic file
--				Added and update the stored procedure to handle the additional information
-- ======================================================================================================================
alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_100692]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;

	--==========================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Bad SECOND_ID
	-- 4		= Duplicate record in file
	-- 8		= No LAST_NAME or FIRST_NAME
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table
	-- 128		= Employee could not be matched - re-process
	-- 1024		=	Duplicate Client Codes
	-- >= 16384	= Do not reuse - records manually set
	--==========================================================================================================================

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= 19

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 111225

	SET @VAR_CurrentUser	= 'Ameren_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '100692'		-- Default ORG2_ID

	--==========================================================================================================================
	-- Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION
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
		[SOCIAL_ID] [varchar](25) NULL,
		[LAST_NAME] [varchar](30) NULL,
		[FIRST_NAME] [varchar](30) NULL,
		[MIDDLE_NAME] [varchar](30) NULL,
		[NICKNAME] [varchar](30) NULL,
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
		[SHIFT_ID] [varchar](12) NULL,
		[RACE] [varchar](10) NULL,
		[HOME_ADDRESS] [varchar](250) NULL,
		[HOME_CITY] [varchar](50) NULL,
		[HOME_STATE_PROV] [varchar](10) NULL,
		[HOME_ZIP_PC] [varchar](10) NULL,
		[HOME_COUNTRY] [varchar](20) NULL,
		[HOME_PHONE] [varchar](25) NULL,
		[WORK_EMAIL] [varchar](256) NULL,
		[FIRST_START_DATE] [datetime] NULL,
		[CURRENT_START_DATE] [datetime] NULL,
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[SUPERVISOR_ID] [varchar](25) NULL,
		[MARITAL_STATUS] [varchar](10) NULL DEFAULT ('Yes'),
		[ESTAB_NUM] [char](1) NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_ID] [varchar](12) NULL,
		[ORG9_ID] [varchar](12) NULL,
	)
	
	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [SOCIAL_ID] [varchar](25) NULL
		, [LAST_NAME] [varchar](30) NULL
		, [FIRST_NAME] [varchar](30) NULL
		, [MIDDLE_NAME] [varchar](30) NULL
		, [NICKNAME] [varchar](30) NULL
		, [ORG2_ID] [varchar](12) 
		, [ORG9_ID] [varchar](12) NULL
		, [BIRTH_DATE] [datetime] NULL
		, [GENDER] [varchar](6) NULL
		, [SHIFT_ESTAB_NUM] [char](1) NULL
		, [SHIFT_ESTAB_ID] [varchar](12) NULL
		, [SHIFT_ID] [varchar](12) NULL
		, [RACE] [varchar](10) NULL
		, [HOME_ADDRESS] [varchar](250) NULL
		, [HOME_CITY] [varchar](50) NULL
		, [HOME_STATE_PROV] [varchar](10) NULL
		, [HOME_ZIP_PC] [varchar](10) NULL
		, [HOME_COUNTRY] [varchar](20) NULL
		, [HOME_PHONE] [varchar](25) NULL
		, [WORK_EMAIL] [varchar](256) NULL
		, [FIRST_START_DATE] [datetime] NULL
		, [CURRENT_START_DATE] [datetime] NULL
		, [EMPLOYMENT_STATUS] [varchar](12) NULL
		, [SUPERVISOR_ID] [varchar](25) NULL
		, [MARITAL_STATUS] [varchar](10)NULL
		, CompSTR [varchar](8000)
	)

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [SOCIAL_ID] [varchar](25) NULL
		, [LAST_NAME] [varchar](30) NULL
		, [FIRST_NAME] [varchar](30) NULL
		, [MIDDLE_NAME] [varchar](30) NULL
		, [NICKNAME] [varchar](30) NULL
		, [ORG2_ID] [varchar](12) 
		, [ORG9_ID] [varchar](12) NULL
		, [BIRTH_DATE] [datetime] NULL
		, [GENDER] [varchar](6) NULL
		, [SHIFT_ESTAB_NUM] [char](1) NULL
		, [SHIFT_ESTAB_ID] [varchar](12) NULL
		, [SHIFT_ID] [varchar](12) NULL
		, [RACE] [varchar](10) NULL
		, [HOME_ADDRESS] [varchar](250) NULL
		, [HOME_CITY] [varchar](50) NULL
		, [HOME_STATE_PROV] [varchar](10) NULL
		, [HOME_ZIP_PC] [varchar](10) NULL
		, [HOME_COUNTRY] [varchar](20) NULL
		, [HOME_PHONE] [varchar](25) NULL
		, [WORK_EMAIL] [varchar](256) NULL
		, [FIRST_START_DATE] [datetime] NULL
		, [CURRENT_START_DATE] [datetime] NULL
		, [EMPLOYMENT_STATUS] [varchar](12) NULL
		, [SUPERVISOR_ID] [varchar](25) NULL
		, [MARITAL_STATUS] [varchar](10)NULL
		, CompSTR [varchar](8000)
	)

	Print 'UPDATE dbo.EXM_EMPLOYEE_FEED_100692 fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET SOCIAL_ID			= RIGHT(REPLICATE('0', 10) + LTRIM(RTRIM(SOCIAL_ID)), 9)
		, LAST_NAME			= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME		= LTRIM(RTRIM(FIRST_NAME))
		, MIDDLE_NAME		= LTRIM(RTRIM(MIDDLE_NAME))
		, NICKNAME			= LTRIM(RTRIM(NICKNAME))
		, DEPARTMENT		= LTRIM(RTRIM(DEPARTMENT))
		, JOB				= LTRIM(RTRIM(JOB))
		, HOME_ADDRESS		= LTRIM(RTRIM(HOME_ADDRESS))
		, HOME_CITY			= LTRIM(RTRIM(HOME_CITY))
		, HOME_STATE_PROV	= LTRIM(RTRIM(HOME_STATE_PROV))
		, HOME_COUNTRY		= LTRIM(RTRIM(HOME_COUNTRY))
		, HOME_EMAIL		= LTRIM(RTRIM(HOME_EMAIL))
		, HCP				= CASE WHEN HCP = '' THEN 'Yes' ELSE 'No' END
	WHERE LOG_ID = @PARM_LOGID

	-- Format HOME_PHONE and SUPERVISOR_PHONE to include () in area code
	Print 'Format HOME_PHONE to include () in area code ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET HOME_PHONE = NULL
	WHERE LOG_ID = @PARM_LOGID
		AND HOME_PHONE = '000-000-0000'

	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET HOME_PHONE = '(' + LEFT(HOME_PHONE, 3) + ') ' + SUBSTRING(HOME_PHONE, 5, 8)
	WHERE LOG_ID = @PARM_LOGID
		AND HOME_PHONE IS NOT NULL AND LEFT(HOME_PHONE, 1) <> '('

	Print 'Format SUPERVISOR_PHONE to include () in area code ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET SUPERVISOR_PHONE = '(' + LEFT(SUPERVISOR_PHONE, 3) + ') ' + SUBSTRING(SUPERVISOR_PHONE, 5, 8)
	WHERE LOG_ID = @PARM_LOGID
		AND LEFT(SUPERVISOR_PHONE, 1) <> '('

	-- Update the Supervisor field is the Second_ID of the person that's the supervisor
	-- Need to translate that into XID and enter that XID into the SUPERVISOR_ID field in the Personnel table
	Print 'Get SUPERVISOR_XID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.SUPERVISOR_XID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_100692 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.SECOND_ID = T.SUPERVISOR
	WHERE T.LOG_ID = @PARM_LOGID

	--==========================================================================================================================
	-- START Error checking
	--==========================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	Print '2 =	Conflicting or BAD SecondID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(SECOND_ID, '') IS NULL

	UPDATE T
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	FROM dbo.EXM_EMPLOYEE_FEED_100692 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.ORG9_ID = T.ORG9_ID
								AND P.LAST_NAME = T.LAST_NAME
								AND P.FIRST_NAME = T.FIRST_NAME
								AND P.BIRTH_DATE = T.BIRTH_DATE
								AND P.GENDER = T.GENDER
								AND P.SECOND_ID <> T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	-- 4 = Duplicate record in file
	Print '4 = Duplicate record in file ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_100692 T
		INNER JOIN 	
			(
				SELECT	SECOND_ID
						, LOG_ID
				FROM dbo.EXM_EMPLOYEE_FEED_100692
				GROUP BY SECOND_ID
						, LOG_ID
				HAVING COUNT(SECOND_ID) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
				AND DUP.LOG_ID = T.LOG_ID
	WHERE T.LOG_ID = @PARM_LOGID

	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	Print '8 = Reject if LAST_NAME or FIRST_NAME is missing ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE LOG_ID = @PARM_LOGID
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)
		AND ProcessedDate IS NULL

	-- 16 = Duplicate SECOND_ID in Personnel table
	Print '16 = Duplicate SECOND_ID in Personnel table ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_100692 T
		LEFT OUTER JOIN 	
			(
				SELECT	ORG2_ID
						, EMPLOYEE_ID
						, LAST_NAME
						, FIRST_NAME					
				FROM dbo.PERSONNEL
			) DUP ON DUP.ORG2_ID = T.ORG2_ID
				AND DUP.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND (DUP.LAST_NAME <> T.LAST_NAME
					OR DUP.FIRST_NAME <> T.FIRST_NAME)
	WHERE LOG_ID = @PARM_LOGID
		AND DUP.EMPLOYEE_ID IS NOT NULL
	--==========================================================================================================================
	-- END Error checking
	--==========================================================================================================================
	--==========================================================================================================================
	-- Get ORG9_ID
	--==========================================================================================================================
	-- Get Duplicate Client Codes to be excluded in updating the ORG9_ID
	Print 'Get Duplicate Client Codes to be excluded in updating the ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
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
				AND Inactive = 0
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	-- 1024 =	Duplicate Client Codes
	Print '1024 =	Duplicate Client Codes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	FROM dbo.EXM_EMPLOYEE_FEED_100692 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.ClientCode
	WHERE T.LOG_ID = @PARM_LOGID

	-- Match the ClientCodes
	Print 'Match the ClientCodes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_100692 T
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

	-- 32 =	No ORG9_ID
	Print '32 =	No ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(ORG9_ID, '') IS NULL
		AND COALESCE(Processedstatus & 1024, 0) <> 1024
	--==========================================================================================================================
	-- END Get ORG9_ID
	--==========================================================================================================================

	--==========================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	Print 'Update EMPLOYEE_ID from dbo.PERSONNEL ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_100692 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16

	-- Insert into the dbo.SHIFT table any shifts from the demographic feed that does not exits in the dbo.SHIFT table
	Print 'Insert into the dbo.SHIFT table any shifts ' + CONVERT(VARCHAR(27), GETDATE()) 
	IF EXISTS
		(
			SELECT	1
			FROM dbo.EXM_EMPLOYEE_FEED_100692 T
				LEFT JOIN dbo.SHIFT S ON S.SHIFT_ID = T.SHIFT_ID 
									AND S.ESTAB_ID = T.ORG2_ID
									AND S.ESTAB_NUM = 2
			WHERE T.LOG_ID = @PARM_LOGID
				AND T.SHIFT_ID IS NOT NULL
				AND S.SHIFT_ID IS NULL

			)
	BEGIN
		INSERT INTO dbo.SHIFT
			(ESTAB_NUM, ESTAB_ID, SHIFT_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, ORG_DATE)
			SELECT	DISTINCT 2 AS ESTAB_NUM
					, @VAR_ORG2_ID AS ESTAB_ID
					, T.SHIFT_ID
					, @VAR_CurrentUser AS MOD_USR_NAME
					, GETDATE() AS MOD_DATE_TIME
					, T.SHIFT_ID AS DESCRIPTION
					, GETDATE() AS ORG_DATE
			FROM dbo.EXM_EMPLOYEE_FEED_100692 T
				LEFT JOIN dbo.SHIFT S ON S.SHIFT_ID = T.SHIFT_ID 
									AND S.ESTAB_ID = T.ORG2_ID
									AND S.ESTAB_NUM = 2
			WHERE T.LOG_ID = @PARM_LOGID
				AND T.SHIFT_ID IS NOT NULL 
				AND S.SHIFT_ID IS NULL
	END

	--===================================================================================================================
	-- ADD new employees to dbo.PERSONNEL table
	--===================================================================================================================
	Print 'ADD new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER, SHIFT_ID, RACE
				, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, WORK_EMAIL, FIRST_START_DATE, CURRENT_START_DATE
				, EMPLOYMENT_STATUS, SUPERVISOR_ID, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser					AS MOD_USR_NAME
				, GETDATE()							AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')				AS SECOND_ID			
				, NULLIF(SOCIAL_ID, '')				AS SOCIAL_ID
				, NULLIF(LAST_NAME, '')				AS LAST_NAME
				, NULLIF(FIRST_NAME, '')			AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')			AS MIDDLE_NAME
				, NULLIF(NICKNAME, '')				AS NICKNAME
				, NULLIF(BIRTH_DATE, '')			AS BIRTH_DATE
				, NULLIF(CASE WHEN GENDER = 'F' 
							THEN 'Female' 
							ELSE 'Male' END, '')	AS GENDER
				, NULLIF(SHIFT_ID, '')				AS SHIFT_ID
				, NULLIF(CASE RACE
							WHEN 'ASIAN' THEN 'Asian'
							WHEN 'BLACK' THEN 'Black'
							WHEN 'HISPA' THEN 'Hispanic'
							WHEN 'AMIND' THEN 'Indian'
							WHEN 'WHITE' THEN 'White' 
							ELSE RACE END,'')	AS RACE
				, NULLIF(HOME_ADDRESS, '')			AS HOME_ADDRESS
				, NULLIF(HOME_CITY, '')				AS HOME_CITY
				, NULLIF(HOME_STATE_PROV, '')		AS HOME_STATE_PROV
				, NULLIF(HOME_ZIP_PC, '')			AS HOME_ZIP_PC
				, NULLIF(HOME_PHONE, '')			AS HOME_PHONE
				, NULLIF(HOME_COUNTRY, '')			AS HOME_COUNTRY
				, NULLIF(HOME_EMAIL, '')			AS WORK_EMAIL
				, NULLIF(FIRST_START_DATE, '')		AS FIRST_START_DATE
				, NULLIF(FIRST_START_DATE, '')		AS CURRENT_START_DATE
				, NULLIF(CASE EMPLOYMENT_STATUS
							WHEN 'ACTIVE' THEN 'Active'
							WHEN 'INACTIVE' THEN 'NLE' 
							ELSE EMPLOYMENT_STATUS END, '')	AS EMPLOYMENT_STATUS
				, SUPERVISOR_XID					AS SUPERVISOR_ID
				, HCP								AS MARITAL_STATUS
				, '9'								AS ESTAB_NUM
				, 'Employee'						AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID						AS ORG1_ID
				, ORG2_ID							AS ORG2_ID
				, ORG9_ID							AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_100692
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16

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

		INSERT INTO dbo.PERSONNEL
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER, SHIFT_ID, RACE
				, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, WORK_EMAIL, FIRST_START_DATE, CURRENT_START_DATE
				, EMPLOYMENT_STATUS, SUPERVISOR_ID, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER, SHIFT_ID, RACE
				, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, WORK_EMAIL, FIRST_START_DATE, CURRENT_START_DATE
				, EMPLOYMENT_STATUS, SUPERVISOR_ID, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

	--	ROLLBACK 
		COMMIT 
	END

	-- 64 = New Employee added to Personnel Table
	Print '64 = New Employee added to Personnel Table ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_100692  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
	--===================================================================================================================
	-- END ADD new employees to dbo.PERSONNEL table
	--===================================================================================================================

	-- 128 = Employee could not be matched - re-process
	Print '128 = Employee could not be matched - re-process ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND EMPLOYEE_ID IS NULL

	--=============================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--=============================================================================================================
	Print 'Create #TMP_UPDATE_PERSONNEL ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_UPDATE_PERSONNEL
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, SOCIAL_ID
					, LAST_NAME
					, FIRST_NAME
					, MIDDLE_NAME
					, NICKNAME
					, ORG2_ID
					, ORG9_ID
					, BIRTH_DATE
					, GENDER
					, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID
					, SHIFT_ID
					, RACE
					, HOME_ADDRESS
					, HOME_CITY
					, HOME_STATE_PROV
					, HOME_ZIP_PC
					, HOME_COUNTRY
					, HOME_PHONE
					, WORK_EMAIL
					, FIRST_START_DATE
					, CURRENT_START_DATE
					, EMPLOYMENT_STATUS
					, SUPERVISOR_ID
					, MARITAL_STATUS
					, COALESCE(UPPER(LTRIM(RTRIM(SOCIAL_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
						+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ESTAB_NUM))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ESTAB_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(RACE))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_COUNTRY))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~'
						+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
						+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(MARITAL_STATUS))),'')
						AS CompSTR
		FROM
		(
			SELECT	T.EMPLOYEE_ID
					, T.SECOND_ID
					, NULLIF(T.SOCIAL_ID,'')		AS SOCIAL_ID
					, NULLIF(T.LAST_NAME,'')		AS LAST_NAME
					, NULLIF(T.FIRST_NAME,'')		AS FIRST_NAME
					, NULLIF(T.MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(T.NICKNAME,'')			AS NICKNAME
					, NULLIF(T.ORG2_ID,'')			AS ORG2_ID
					, CASE WHEN NULLIF(T.ORG9_ID,'') IS NULL THEN P.ORG9_ID ELSE NULLIF(T.ORG9_ID,'') END AS ORG9_ID
					, NULLIF(T.BIRTH_DATE,'')		AS BIRTH_DATE
					, NULLIF(CASE WHEN T.GENDER = 'F' THEN 'Female' ELSE 'Male' END,'') AS GENDER
					, '2'							AS SHIFT_ESTAB_NUM
					, NULLIF(T.ORG2_ID,'')			AS SHIFT_ESTAB_ID
					, NULLIF(T.SHIFT_ID,'')			AS SHIFT_ID
					, NULLIF(CASE T.RACE
								WHEN 'ASIAN' THEN 'Asian'
								WHEN 'BLACK' THEN 'Black'
								WHEN 'HISPA' THEN 'Hispanic'
								WHEN 'AMIND' THEN 'Indian'
								WHEN 'WHITE' THEN 'White' 
								ELSE T.RACE END,'')	AS RACE
					, NULLIF(T.HOME_ADDRESS,'')		AS HOME_ADDRESS
					, NULLIF(T.HOME_CITY,'')		AS HOME_CITY
					, NULLIF(T.HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(T.HOME_ZIP_PC,'')		AS HOME_ZIP_PC
					, NULLIF(T.HOME_COUNTRY,'')		AS HOME_COUNTRY
					, NULLIF(T.HOME_PHONE,'')		AS HOME_PHONE
					, NULLIF(T.HOME_EMAIL,'')		AS WORK_EMAIL
					, NULLIF(T.FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(T.FIRST_START_DATE,'')	AS CURRENT_START_DATE
					, CASE T.EMPLOYMENT_STATUS
						WHEN 'ACTIVE' THEN 'Active'
						WHEN 'INACTIVE' THEN 'NLE' ELSE T.EMPLOYMENT_STATUS END AS EMPLOYMENT_STATUS
					, NULLIF(T.SUPERVISOR_XID,'')	AS SUPERVISOR_ID
					, T.HCP							AS MARITAL_STATUS
			FROM dbo.EXM_EMPLOYEE_FEED_100692 T
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			WHERE T.LOG_ID = @PARM_LOGID
				AND COALESCE(T.ProcessedStatus, 0) & 64 <> 64
		) X

		--	SELECT * FROM #TMP_UPDATE_PERSONNEL
	--===========================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	--===========================================================================================================================================
	Print 'Create #TMP_EXISTING_PERSONNEL ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_EXISTING_PERSONNEL
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, SOCIAL_ID
					, LAST_NAME
					, FIRST_NAME
					, MIDDLE_NAME
					, NICKNAME
					, ORG2_ID
					, ORG9_ID
					, BIRTH_DATE
					, GENDER
					, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID
					, SHIFT_ID
					, RACE
					, HOME_ADDRESS
					, HOME_CITY
					, HOME_STATE_PROV
					, HOME_ZIP_PC
					, HOME_COUNTRY
					, HOME_PHONE
					, WORK_EMAIL
					, FIRST_START_DATE
					, CURRENT_START_DATE
					, EMPLOYMENT_STATUS
					, SUPERVISOR_ID
					, MARITAL_STATUS
					, COALESCE(UPPER(LTRIM(RTRIM(SOCIAL_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
						+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ESTAB_NUM))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ESTAB_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(RACE))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(HOME_COUNTRY))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~'
						+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
						+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'') + '~'
						+ COALESCE(UPPER(LTRIM(RTRIM(MARITAL_STATUS))),'')
						AS CompSTR
		FROM
		(
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, NULLIF(SOCIAL_ID,'')			AS SOCIAL_ID
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(NICKNAME,'')			AS NICKNAME
					, NULLIF(ORG2_ID,'')			AS ORG2_ID
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(GENDER,'')				AS GENDER
					, NULLIF(SHIFT_ESTAB_NUM,'')	AS SHIFT_ESTAB_NUM
					, NULLIF(SHIFT_ESTAB_ID,'')		AS SHIFT_ESTAB_ID
					, NULLIF(SHIFT_ID,'')			AS SHIFT_ID
					, NULLIF(RACE,'')				AS RACE
					, NULLIF(HOME_ADDRESS,'')		AS HOME_ADDRESS
					, NULLIF(HOME_CITY,'')			AS HOME_CITY
					, NULLIF(HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(HOME_ZIP_PC,'')		AS HOME_ZIP_PC
					, NULLIF(HOME_COUNTRY,'')		AS HOME_COUNTRY
					, NULLIF(HOME_PHONE,'')			AS HOME_PHONE
					, NULLIF(WORK_EMAIL,'')			AS WORK_EMAIL
					, NULLIF(FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(FIRST_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
					, NULLIF(SUPERVISOR_ID,'')		AS SUPERVISOR_ID
					, NULLIF(MARITAL_STATUS,'')		AS MARITAL_STATUS
			FROM dbo.PERSONNEL
			WHERE ORG2_ID = @VAR_ORG2_ID
		) X

		--SELECT * FROM #TMP_EXISTING_PERSONNEL

	Print 'Update PERSONNEL Table ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE P
	SET P.MOD_USR_NAME			= 'Ameren_Demo' --@VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SOCIAL_ID			= U.SOCIAL_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.NICKNAME			= U.NICKNAME
		, P.ORG2_ID				= U.ORG2_ID
		, P.ORG9_ID				= CASE WHEN U.ORG9_ID IS NULL THEN P.ORG9_ID ELSE U.ORG9_ID END
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.GENDER				= U.GENDER
		, P.SHIFT_ESTAB_NUM		= U.SHIFT_ESTAB_NUM
		, P.SHIFT_ESTAB_ID		= U.SHIFT_ESTAB_ID
		, P.SHIFT_ID			= U.SHIFT_ID
		, P.RACE				= U.RACE
		, P.HOME_ADDRESS		= U.HOME_ADDRESS
		, P.HOME_CITY			= U.HOME_CITY
		, P.HOME_STATE_PROV		= U.HOME_STATE_PROV
		, P.HOME_ZIP_PC			= U.HOME_ZIP_PC
		, P.HOME_COUNTRY		= U.HOME_COUNTRY
		, P.HOME_PHONE			= U.HOME_PHONE
		, P.WORK_EMAIL			= U.WORK_EMAIL
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.SUPERVISOR_ID		= U.SUPERVISOR_ID
		, P.MARITAL_STATUS		= U.MARITAL_STATUS
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
				INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
													AND U.CompSTR <> E.CompSTR
			 ON U.EMPLOYEE_ID = P.EMPLOYEE_ID

	--==========================================================================================================================
	-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL
	-- Set any Ameren employees not in the file to NLE, unless they were added since we received the previous file
	Print 'Set any Ameren employees not in the file to NLE ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE P
	SET EMPLOYMENT_STATUS = 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_100692 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
	WHERE P.EMPLOYMENT_STATUS <> 'NLE'
		AND P.ORG2_ID = @VAR_ORG2_ID
		AND T.EMPLOYEE_ID IS NULL
		AND P.EMPLOYEE_ID NOT IN ( -- List from Leonard
									'1000566'
									, '1000616'
									, '1000766'
									, '1001166'
									, '1001198'
									, '1001264'
									, '1001352'
									, '1002165'
									, '1002180'
									, '1003259'
									, '14330515'
									, '15819286'
									, '15819288')

	--=============================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
	--=============================================================================================================
	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	Print 'Start DEPARTMENT process ' + CONVERT(VARCHAR(27), GETDATE()) 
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
					, T.DEPARTMENT				AS DESCRIPTION
					, NULL						AS NOTE
					, T.ORG2_ID					AS T0
			FROM dbo.EXM_EMPLOYEE_FEED_100692 T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
			WHERE T.LOG_ID = @PARM_LOGID
				AND TD.VALID_START_DATE IS NULL
				AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	Print 'Update dbo.PERSTASK (DEPARTMENT) TO_DATE ' + CONVERT(VARCHAR(27), GETDATE()) 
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
				FROM dbo.EXM_EMPLOYEE_FEED_100692 T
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
							AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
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
					AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
					AND TD.DESCRIPTION <> TD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_TASK_ID = P.TASK_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department
	Print 'Insert into dbo.PERSTASK (DEPARTMENT) employees ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, TD.TASK_ID
				, TD.VALID_START_DATE
				, CASE WHEN PT.TASK_ID IS NULL THEN T.FIRST_START_DATE ELSE CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) END AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_100692 T
			INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
									AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
									AND TD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSTASK PT
				INNER JOIN 
					(
						SELECT	A.EMPLOYEE_ID
								, MAX(A.FROM_DATE) AS MAX_FROM_DATE
						FROM dbo.PERSTASK A
							INNER JOIN dbo.EXM_EMPLOYEE_FEED_100692 B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
																	AND B.LOG_ID = @PARM_LOGID
						GROUP BY A.EMPLOYEE_ID
					) M ON M.EMPLOYEE_ID = PT.EMPLOYEE_ID
						AND M.MAX_FROM_DATE = PT.FROM_DATE
				ON PT.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.EMPLOYEE_ID IS NOT NULL
			AND (TD.TASK_ID <> PT.TASK_ID
				OR PT.TASK_ID IS NULL)
	-- ============================================================================================================
	-- Done with DEPARTMENT process
	-- ============================================================================================================

	-- ============================================================================================================
	-- Start POSITION process
	-- ============================================================================================================
	-- Check to see if the POSITIONS already exist in the POSITIONDEF table
	-- Need to look for JOB_ID first and if it does not exist, INSERT
	Print 'Start POSITION process ' + CONVERT(VARCHAR(27), GETDATE()) 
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
					, T.ORG2_ID					AS ORG2_ID
			FROM dbo.EXM_EMPLOYEE_FEED_100692 T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
			WHERE T.LOG_ID = @PARM_LOGID
				AND NULLIF(PD.DESCRIPTION, '') IS NULL
				AND NULLIF(T.JOB, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
	Print 'Update dbo.PERSPOSITION (POSITION) TO_DATE ' + CONVERT(VARCHAR(27), GETDATE()) 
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
				FROM dbo.EXM_EMPLOYEE_FEED_100692 T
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
							AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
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
					AND NULLIF(T.JOB, '') IS NOT NULL
					AND PD.DESCRIPTION <> PD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_POSITION_ID = P.POSITION_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job
	Print 'Insert into dbo.PERSPOSITION (POSITION) employees ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO dbo.PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.POSITION_ID
				, PD.VALID_START_DATE
				, CASE WHEN PP.POSITION_ID IS NULL THEN T.FIRST_START_DATE ELSE CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) END AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_100692 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
									AND PD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSPOSITION PP 
				INNER JOIN 
					(
						SELECT	A.EMPLOYEE_ID
								, MAX(A.FROM_DATE) AS MAX_FROM_DATE
						FROM dbo.PERSPOSITION A
							INNER JOIN dbo.EXM_EMPLOYEE_FEED_100692 B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
																	AND B.LOG_ID = @PARM_LOGID
						GROUP BY A.EMPLOYEE_ID
					) M ON M.EMPLOYEE_ID = PP.EMPLOYEE_ID
						AND M.MAX_FROM_DATE = PP.FROM_DATE
				ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.EMPLOYEE_ID IS NOT NULL
			AND (PD.POSITION_ID <> PP.POSITION_ID
				OR PP.POSITION_ID IS NULL)
	-- ============================================================================================================
	-- Done with POSITION process
	-- ============================================================================================================

	-- 0 = Processed successfully
	Print '0 = Processed successfully ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_100692
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE ProcessedDate IS NULL
		AND ProcessedStatus IS NULL
		AND LOG_ID = @PARM_LOGID

	--===================================================================================================================
	--  DECLARE and set variables for email parameters
	--===================================================================================================================
	Print 'Email Errors ' + CONVERT(VARCHAR(27), GETDATE()) 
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

	SET @Output_Name = 'Ameren_Demographics'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_100692
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								--OR ProcessedStatus &  32 = 32
								OR ProcessedStatus &  128 = 128)
							AND LOG_ID = @PARM_LOGID)

	SET @SourceFileName = (SELECT SourceFileName
							FROM dbo.EXM_EMPLOYEE_FEED_LOG_100692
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
			N'<H1><u>Ameren Demographic Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the Ameren Demographic update.<br>'
			+ N'<H4>File Name ' + @SourceFileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>SECOND_ID</th>'
			+ N'<th>ORG9_ID</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>ProcessStatus</th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'		AS "@style",
							COALESCE(EMPLOYEE_ID, '')	AS "td"	, '', 
							COALESCE(SECOND_ID, '')		AS "td"	, '',
							COALESCE(ORG9_ID, '')		AS "td"	, '',
							COALESCE(LAST_NAME, '')		AS "td"	, '',
							COALESCE(FIRST_NAME, '')	AS "td"	, '',
							COALESCE(ProcessStatus, '')	AS "td"	, ''
					FROM 
					(
						SELECT	EMPLOYEE_ID
								, SECOND_ID
								, ORG9_ID
								, LAST_NAME
								, FIRST_NAME
								, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad or Conflicting SECOND_ID'					ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'						ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'					ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'		ELSE ' ' END
								--+ CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'No ORG9_ID'									ELSE ' ' END 
								+ CASE	WHEN PROCESSEDSTATUS &  128	 = 128	THEN 'Employee could not be matched - re-process'	ELSE ' ' END AS ProcessStatus
						FROM dbo.EXM_EMPLOYEE_FEED_100692 T
						WHERE LOG_ID = @PARM_LOGID 
							AND ProcessedStatus <> 0
							AND (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								--OR ProcessedStatus &  32 = 32
								OR ProcessedStatus &  128 = 128)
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

END
GO


