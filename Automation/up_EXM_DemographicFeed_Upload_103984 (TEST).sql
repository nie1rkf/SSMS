USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 3/25/2016
-- Description:	Stored procedure to process Tyson Demographic file.
-- ======================================================================================================================
-- Modification - RKF - 20161101 ~Line 265 change code to allow multiple ClientCodes to be recognized when updating ORG9_ID

-- ======================================================================================================================
alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_103984]

AS
BEGIN
	SET NOCOUNT ON;

	-- =============================================
	-- Status Codes
	-- 0	= Processed successfully
	-- 1	= UPDATED Record
	-- 2	= Bad SECOND_ID
	-- 4	= Duplicate record in file
	-- 8	= No LAST_NAME or FIRST_NAME
	-- 16	= Duplicate SECOND_ID in Personnel table
	-- 32	= No ORG9_ID
	-- 64	= SECOND_ID does not match based on given criteria.  Need to research and merge.
	-- 128	= Employee IS NULL, ORG9_ID IS NOT NULL
	-- 256	= Employee currently not in Personnel table.  Do Not Add.
	-- 1024	= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 111225

	SET @VAR_CurrentUser	= 'Tyson_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '103984'		-- Default ORG2_ID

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
			[EMPLOYEE_ID] [varchar](25) NOT NULL 
			, [SECOND_ID] [varchar](25) NULL
			, [SOCIAL_ID] [varchar](25) NULL
			, [LAST_NAME] [varchar](30) NULL
			, [FIRST_NAME] [varchar](30) NULL
			, [MIDDLE_NAME] [varchar](30) NULL
			, [NICKNAME] [varchar](30) NULL
			, [ORG9_ID] [varchar](12) NULL
			, [BIRTH_DATE] [datetime] NULL
			, [GENDER] [varchar](50) NULL
			, [SHIFT_ESTAB_NUM][varchar](1) NULL
			, [SHIFT_ESTAB_ID][varchar](12) NULL
			, [SHIFT_ID] [varchar](50) NULL
			, [RACE] [varchar](50) NULL
			, [HOME_ADDRESS] [varchar](250) NULL
			, [HOME_CITY] [varchar](150) NULL
			, [HOME_STATE_PROV] [varchar](50) NULL
			, [HOME_ZIP_PC] [varchar](50) NULL
			, [HOME_PHONE] [varchar](25) NULL
			, [HOME_COUNTRY] [varchar](20) NULL
			, [WORK_EMAIL] [varchar](256) NULL
			, [FIRST_START_DATE] [datetime] NULL
			, [CURRENT_START_DATE] [datetime] NULL
			, [EMPLOYMENT_STATUS] [varchar](50) NULL
			, [SUPERVISOR_ID] [varchar](25) NULL
			, CompSTR [varchar](8000)
			, CONSTRAINT UPDATE_PK PRIMARY KEY CLUSTERED ([EMPLOYEE_ID])
		) 

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

		CREATE TABLE #TMP_EXISTING_PERSONNEL
		(
			[EMPLOYEE_ID] [varchar](25) NOT NULL
			, [SECOND_ID] [varchar](25) NULL
			, [SOCIAL_ID] [varchar](25) NULL
			, [LAST_NAME] [varchar](30) NULL
			, [FIRST_NAME] [varchar](30) NULL
			, [MIDDLE_NAME] [varchar](30) NULL
			, [NICKNAME] [varchar](30) NULL
			, [ORG9_ID] [varchar](12) NULL
			, [BIRTH_DATE] [datetime] NULL
			, [GENDER] [varchar](50) NULL
			, [SHIFT_ESTAB_NUM][varchar](1) NULL
			, [SHIFT_ESTAB_ID][varchar](12) NULL
			, [SHIFT_ID] [varchar](50) NULL
			, [RACE] [varchar](50) NULL
			, [HOME_ADDRESS] [varchar](250) NULL
			, [HOME_CITY] [varchar](150) NULL
			, [HOME_STATE_PROV] [varchar](50) NULL
			, [HOME_ZIP_PC] [varchar](50) NULL
			, [HOME_PHONE] [varchar](25) NULL
			, [HOME_COUNTRY] [varchar](20) NULL
			, [WORK_EMAIL] [varchar](256) NULL
			, [FIRST_START_DATE] [datetime] NULL
			, [CURRENT_START_DATE] [datetime] NULL
			, [EMPLOYMENT_STATUS] [varchar](50) NULL
			, [SUPERVISOR_ID] [varchar](25) NULL
			, CompSTR [varchar](8000)
			, CONSTRAINT EXISTING_PK PRIMARY KEY CLUSTERED ([EMPLOYEE_ID])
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
		[FORMER_NAME] [varchar](30) NULL,
		[NICKNAME] [varchar](30) NULL,
		[WORK_ADDRESS] [varchar](250) NULL,
		[WORK_PHONE] [varchar](25) NULL,
		[WORK_FAX] [varchar](25) NULL,
		[WORK_MOBILE] [varchar](25) NULL,
		[WORK_PAGER] [varchar](25) NULL,
		[WORK_EMAIL] [varchar](256) NULL,
		[SUPERVISOR_ID] [varchar](25) NULL,
		[ESTAB_NUM] [char](1) NULL,
		[ESTAB_ID] [varchar](12) NULL,
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[SENIORITY_DATE] [datetime] NULL,
		[GRADE] [varchar](12) NULL,
		[TITLE] [varchar](30) NULL,
		[WORK_FREQUENCY] [varchar](6) NULL,
		[FIRST_START_DATE] [datetime] NULL,
		[CURRENT_START_DATE] [datetime] NULL,
		[LAST_WORKED_DATE] [datetime] NULL,
		[CONTRACTOR_ID] [varchar](12) NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[PAY_BASIS] [varchar](10) NULL,
		[SHIFT_ESTAB_NUM] [char](1) NULL,
		[SHIFT_ESTAB_ID] [varchar](12) NULL,
		[SHIFT_ID] [varchar](12) NULL,
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
		[MARITAL_STATUS] [varchar](10) NULL DEFAULT ('Yes'),
		[RACE] [varchar](10) NULL,
		[HOME_ADDRESS] [varchar](250) NULL,
		[HOME_CITY] [varchar](50) NULL,
		[HOME_COUNTY_PARISH] [varchar](20) NULL,
		[HOME_STATE_PROV] [varchar](10) NULL,
		[HOME_ZIP_PC] [varchar](10) NULL,
		[HOME_COUNTRY] [varchar](20) NULL,
		[CITIZENSHIP] [varchar](20) NULL,
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[SOCIAL_ID] [varchar](25) NULL,
		[DEPENDENTS_NUMBER] [smallint] NULL,
		[EMERGENCY_CONTACT] [text] NULL,
		[HOME_PHONE] [varchar](25) NULL,
		[HOME_MOBILE] [varchar](25) NULL,
		[HOME_EMAIL] [varchar](256) NULL,
		[PERSONAL_NOTES] [text] NULL,
		[ORG0_NUM] [char](1) NULL DEFAULT ('0'),
		[ORG0_ID] [varchar](12) NULL,
		[ORG1_NUM] [char](1) NULL DEFAULT ('1'),
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_NUM] [char](1) NULL DEFAULT ('2'),
		[ORG2_ID] [varchar](12) NULL,
		[ORG3_NUM] [char](1) NULL DEFAULT ('3'),
		[ORG3_ID] [varchar](12) NULL,
		[ORG4_NUM] [char](1) NULL DEFAULT ('4'),
		[ORG4_ID] [varchar](12) NULL,
		[ORG5_NUM] [char](1) NULL DEFAULT ('5'),
		[ORG5_ID] [varchar](12) NULL,
		[ORG6_NUM] [char](1) NULL DEFAULT ('6'),
		[ORG6_ID] [varchar](12) NULL,
		[ORG7_NUM] [char](1) NULL DEFAULT ('7'),
		[ORG7_ID] [varchar](12) NULL,
		[ORG8_NUM] [char](1) NULL DEFAULT ('8'),
		[ORG8_ID] [varchar](12) NULL,
		[ORG9_NUM] [char](1) NULL DEFAULT ('9'),
		[ORG9_ID] [varchar](12) NULL,
		[ORG_DATE] [datetime] NULL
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

	--===================================================================================================================
	-- Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION
	PRINT 'Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET	SECOND_ID = RIGHT('00000000' + SECOND_ID, 8)
	WHERE SECOND_ID IS NOT NULL
		AND LEN(LTRIM(RTRIM([SECOND_ID]))) < 8

	--===================================================================================================================
	-- Fix Departments to NULL where DEPARTMENT = '00000000 -'
	PRINT 'Fix Departments to NULL where DEPARTMENT = 00000000 -: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET DEPARTMENT = NULL
		, DEPT_CODE = NULL
	WHERE DEPARTMENT = '00000000 -'

	--===================================================================================================================
	-- Fix Jobs to NULL where JOB = '99999999 -'
	PRINT 'Fix Jobs to NULL where JOB = 99999999 -' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET JOB = NULL
		, JOB_CODE = NULL
	WHERE JOB = '99999999 -'

	--===================================================================================================================
	PRINT 'UPDATE  UPPER LTRIM RTRIM all fields in dbo.EXM_EMPLOYEE_FEED_103984: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET	LAST_NAME			= UPPER(LTRIM(RTRIM(LAST_NAME)))
		, FIRST_NAME		= UPPER(LTRIM(RTRIM(FIRST_NAME)))
		, MIDDLE_NAME		= UPPER(LTRIM(RTRIM(MIDDLE_NAME)))
		, NICKNAME			= UPPER(LTRIM(RTRIM(NICKNAME)))
		, DEPARTMENT		= UPPER(LTRIM(RTRIM(DEPARTMENT)))
		, JOB				= UPPER(LTRIM(RTRIM(JOB)))
		, HOME_ADDRESS		= UPPER(LTRIM(RTRIM(HOME_ADDRESS)))
		, HOME_CITY			= UPPER(LTRIM(RTRIM(HOME_CITY)))
		, HOME_STATE_PROV	= UPPER(LTRIM(RTRIM(HOME_STATE_PROV)))
		, HOME_COUNTRY		= UPPER(LTRIM(RTRIM(HOME_COUNTRY)))
		, HOME_EMAIL		= UPPER(LTRIM(RTRIM(HOME_EMAIL)))
		, SHIFT_ID			= LEFT(SHIFT_ID, 1)
		--, SHIFT_ID			= CASE WHEN LEFT(SECOND_ID, 2) = 'HB' THEN RIGHT(SHIFT_ID, 1) ELSE LEFT(SHIFT_ID, 1) END
		, GENDER			= CASE WHEN GENDER = 'F' THEN 'Female' ELSE 'Male' END
		, EMPLOYMENT_STATUS	= CASE WHEN EMPLOYMENT_STATUS = 'Active' THEN 'Active' ELSE 'NLE' END 

	--===================================================================================================================
	-- Extract NICKNAME from LAST_NAME if available
	PRINT 'Extract NICKNAME from LAST_NAME if available: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET LAST_NAME = LEFT(LAST_NAME, LEN(LAST_NAME) - 3)
		, NICKNAME = RIGHT(LAST_NAME, 2)
	WHERE (CHARINDEX(' ', REVERSE(LAST_NAME), 0) = 3 AND RIGHT(LAST_NAME, 3) IN (' JR', ' SR', ' II', ' IV'))

	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET LAST_NAME = LEFT(LAST_NAME, LEN(LAST_NAME) - 4)
		, NICKNAME = RIGHT(LAST_NAME, 3)
	WHERE (CHARINDEX(' ', REVERSE(LAST_NAME), 0) = 4 AND RIGHT(LAST_NAME, 4) IN (' JR.', ' III'))

	--===================================================================================================================
	PRINT 'Extract NICKNAME from LAST_NAME if available: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET RACE_UPDATED = CASE	WHEN RACE = 'American Indian or Alaska Native' OR RACE = 'Native American/Alaskan (NHL)' THEN 'Amrind'
							WHEN CHARINDEX('Asian', RACE) > 0 THEN 'Asian'
							WHEN CHARINDEX('Black or African American', RACE) > 0 THEN 'Black'
							WHEN RACE = 'Hispanic or Latino' THEN 'Hispanic'
							WHEN CHARINDEX('Native Hawaiian', RACE) > 0 THEN 'Hawaiian'
							WHEN CHARINDEX('White', RACE) > 0 THEN 'White'
							ELSE NULL END
	WHERE RACE IS NOT NULL

	--===================================================================================================================
	-- Format HOME_PHONE and SUPERVISOR_PHONE to include () in area code
	PRINT 'Format HOME_PHONE and SUPERVISOR_PHONE to include () in area code: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET HOME_PHONE = NULL
	WHERE HOME_PHONE = '9999999999'

	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET HOME_PHONE = '(' + LEFT(HOME_PHONE, 3) + ') ' + SUBSTRING(HOME_PHONE, 4, 3) + '-' + SUBSTRING(HOME_PHONE, 7, 4)
	WHERE HOME_PHONE IS NOT NULL 
		AND LEFT(HOME_PHONE, 1) <> '('

	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET SUPERVISOR_PHONE = NULL
	WHERE SUPERVISOR_PHONE = '9999999999'

	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET SUPERVISOR_PHONE = '(' + LEFT(SUPERVISOR_PHONE, 3) + ') ' + SUBSTRING(SUPERVISOR_PHONE, 4, 3) + '-' + SUBSTRING(SUPERVISOR_PHONE, 7, 4)
	WHERE LEFT(SUPERVISOR_PHONE, 1) <> '('

	--===================================================================================================================
	-- Update the Supervisor field is the Second_ID of the person that's the supervisor
	-- Need to translate that into XID and enter that XID into the SUPERVISOR_ID field in the Personnel table
	PRINT 'Update the Supervisor field is the Second_ID of the person thats the supervisor: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.SUPERVISOR_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.SECOND_ID = T.SUPERVISOR_ID
									AND P.ORG2_ID = T.ORG2_ID

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT '2 =	Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE NULLIF(SECOND_ID, '') IS NULL

	UPDATE T
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.LAST_NAME = T.LAST_NAME
								AND P.FIRST_NAME = T.FIRST_NAME
								AND P.BIRTH_DATE = T.BIRTH_DATE
								AND P.SOCIAL_ID = T.SOCIAL_ID
								AND P.SECOND_ID <> T.SECOND_ID
	WHERE T.SOCIAL_ID IS NULL
		AND COALESCE(Processedstatus, 0) & 2 = 0

	--===================================================================================================================
	-- 4 = Duplicate record in file
	PRINT '4 = Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		INNER JOIN 	
			(
				SELECT	SECOND_ID
						, LOG_ID
				FROM dbo.EXM_EMPLOYEE_FEED_103984
				GROUP BY SECOND_ID
						, LOG_ID
				HAVING COUNT(SECOND_ID) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
				AND DUP.LOG_ID = T.LOG_ID

	--===================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	--===================================================================================================================
	-- Update SECOND_ID in dbo.PERSONNEL if SOCIAL_ID match and EMPLOYMENT_STATUS is 'Active'
	PRINT 'Update SECOND_ID in dbo.PERSONNEL if SOCIAL_ID match and EMPLOYMENT_STATUS is Active: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
		, P.SECOND_ID = T.SECOND_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_103984 T ON T.ORG2_ID = P.ORG2_ID
												AND T.SOCIAL_ID = P.SOCIAL_ID
												AND COALESCE(Processedstatus, 0) = 0
	WHERE (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
		AND P.EMPLOYMENT_STATUS = 'Active'

	-- Update SECOND_ID in dbo.PERSONNEL if RIGHT(EXM_EMPLOYEE_FEED_103984.SECOND_ID, 6) = PERSONNEL.SECOND_ID match
	PRINT 'Update SECOND_ID in dbo.PERSONNEL if RIGHT(EXM_EMPLOYEE_FEED_103984.SECOND_ID, 6) = PERSONNEL.SECOND_ID match: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
		, P.SECOND_ID = T.SECOND_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_103984 T ON T.ORG2_ID = P.ORG2_ID
												AND RIGHT(T.SECOND_ID, 6) = P.SECOND_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID

	-- Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, SOCIAL_ID
	PRINT 'Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, SOCIAL_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.SECOND_ID = T.SECOND_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_103984 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND (T.SOCIAL_ID = P.SOCIAL_ID OR P.SOCIAL_ID IS NULL)
	WHERE P.ORG2_ID = '103984'
		AND COALESCE(Processedstatus, 0) = 0
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
	--	AND P.EMPLOYEE_ID NOT IN ('15701328')	-- RKF - 7/6/2016 - PURIFOY, LACRESHA matches above criteria but shouldn't be updated based on research

	--===================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		INNER JOIN
			(
				SELECT SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = @VAR_ORG2_ID
					AND SECOND_ID IS NOT NULL
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID

	--===================================================================================================================
	-- Update EMPLOYEE_ID based on SECOND_ID from dbo.PERSONNEL
	PRINT 'Update EMPLOYEE_ID based on SECOND_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE COALESCE(ProcessedStatus & 30, 0) = 0 -- 2, 4, 8, 16

	--===================================================================================================================
	-- 64 = SECOND_ID does not match based on given criteria.  Need to research and merge.
	PRINT '64 = SECOND_ID does not match based on given criteria.  Need to research and merge.: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 64
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_103984 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.EMPLOYEE_ID IS NULL
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(Processedstatus, 0) = 0
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
		AND P.SOCIAL_ID IS NULL
	--	AND P.EMPLOYEE_ID NOT IN ('15701328')	-- RKF - 7/6/2016 - PURIFOY, LACRESHA matches above criteria but shouldn't be updated based on research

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
			WHERE COMPANY = '103984' --@VAR_ORG2_ID
				AND Inactive = 0
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	--===========================================================================================================================================
	-- 1024 =	Duplicate Client Codes
	PRINT '1024 = Duplicate Client Codes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.ClientCode

	--===========================================================================================================================================
	-- Pass #1 -- Match the ClientCodes
	PRINT 'Pass #1 -- Match the ClientCodes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		INNER JOIN #TBL_CC_Dups C1
			INNER JOIN
				(
					SELECT	ClientCode
					FROM #TBL_CC_Dups 
					GROUP BY ClientCode
					HAVING COUNT(*) = 1
				) CC ON CC.ClientCode = C1.ClientCode
			ON C1.ClientCode = T.ClientCode		
	WHERE COALESCE(ProcessedStatus & 1024, 0) <> 1024

	--===========================================================================================================================================
	-- Pass #2 -- Match the ORG9_ID with what is in the employee's demographics
	PRINT 'Pass #2 -- Match the ORG9_ID with what is in the employee demographics: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = P.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_103984 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.ORG9_ID IS NULL

	--===========================================================================================================================================
	-- 32 =	No ORG9_ID and assign employees to Tyson-Historical Data-Term where their ORG9_ID IS NULL
	PRINT '32 =	No ORG9_ID and assign employees to Tyson-Historical Data-Term where their ORG9_ID IS NULL: ' + CONVERT(VARCHAR(27), GETDATE())
	-- 32 =	No ORG9_ID
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
		, ORG9_ID = '249142'
	WHERE ORG9_ID IS NULL
		AND EMPLOYEE_ID IS NOT NULL

	--===================================================================================================================
	-- Insert into the dbo.SHIFT table any shifts from the demographic feed that does not exits in the dbo.SHIFT table
	PRINT 'Insert into the dbo.SHIFT table any shifts from the demographic feed that does not exits in the dbo.SHIFT table: ' + CONVERT(VARCHAR(27), GETDATE())
	IF EXISTS
		(
			SELECT	1
			FROM dbo.EXM_EMPLOYEE_FEED_103984 P
				LEFT JOIN dbo.SHIFT S ON S.SHIFT_ID = P.SHIFT_ID
									AND S.ESTAB_ID = P.ORG2_ID
									AND S.ESTAB_NUM = '2'
			WHERE P.SHIFT_ID IS NOT NULL 
				AND S.SHIFT_ID IS NULL
			)
	BEGIN
		INSERT INTO dbo.SHIFT
			(ESTAB_NUM, ESTAB_ID, SHIFT_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, ORG_DATE)
			SELECT	DISTINCT '2' ESTAB_NUM
					, ORG2_ID AS ESTAB_ID
					, P.SHIFT_ID
					, @VAR_CurrentUser AS MOD_USR_NAME
					, GETDATE() AS MOD_DATE_TIME
					, P.SHIFT_ID AS DESCRIPTION
					, GETDATE() AS ORG_DATE
			FROM dbo.EXM_EMPLOYEE_FEED_103984 P
				LEFT JOIN dbo.SHIFT S ON S.SHIFT_ID = P.SHIFT_ID 
									AND S.ESTAB_ID = P.ORG2_ID
									AND S.ESTAB_NUM = 2
			WHERE P.SHIFT_ID IS NOT NULL 
				AND S.SHIFT_ID IS NULL
	END

	-- ============================================================================================================
		-- Prepare to update Personnel records
		-- Create #TMP_UPDATE_PERSONNEL table
	-- ============================================================================================================
	PRINT 'Create #TMP_UPDATE_PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME
										, ORG9_ID, BIRTH_DATE, GENDER, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, RACE
										, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, HOME_COUNTRY
										, WORK_EMAIL, FIRST_START_DATE, CURRENT_START_DATE, EMPLOYMENT_STATUS, SUPERVISOR_ID, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
				, ORG9_ID
				, BIRTH_DATE
				, GENDER
				, CASE WHEN SHIFT_ID IS NOT NULL THEN '2'		END AS SHIFT_ESTAB_NUM
				, CASE WHEN SHIFT_ID IS NOT NULL THEN ORG2_ID	END AS SHIFT_ESTAB_ID
				, SHIFT_ID
				, RACE_UPDATED AS RACE
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, HOME_COUNTRY
				, HOME_EMAIL AS WORK_EMAIL
				, FIRST_START_DATE
				, FIRST_START_DATE AS CURRENT_START_DATE
				, EMPLOYMENT_STATUS
				, SUPERVISOR_ID
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(SOCIAL_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE), '') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ CASE WHEN SHIFT_ID IS NOT NULL THEN '2' END + '~'
					+ CASE WHEN SHIFT_ID IS NOT NULL THEN ORG2_ID END + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(RACE_UPDATED))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(HOME_PHONE,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_COUNTRY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_EMAIL))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ CONVERT(VARCHAR(12), EMPLOYMENT_STATUS) + '~'
					+ COALESCE(SUPERVISOR_ID,'')
					AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_103984
		WHERE EMPLOYEE_ID IS NOT NULL

	--SELECT * FROM #TMP_UPDATE_PERSONNEL

	-- ============================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Create #TMP_EXISTING_PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, ORG9_ID, BIRTH_DATE, GENDER, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, RACE
										, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, HOME_COUNTRY, WORK_EMAIL, FIRST_START_DATE, CURRENT_START_DATE, EMPLOYMENT_STATUS, SUPERVISOR_ID, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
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
				, HOME_PHONE
				, HOME_COUNTRY
				, WORK_EMAIL
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, EMPLOYMENT_STATUS
				, SUPERVISOR_ID
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(LTRIM(RTRIM(SECOND_ID)),'') + '~'
					+ COALESCE(LTRIM(RTRIM(SOCIAL_ID)),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE), '') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(SHIFT_ESTAB_NUM,'') + '~'
					+ COALESCE(SHIFT_ESTAB_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SHIFT_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(RACE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(HOME_PHONE,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_COUNTRY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE), '') + '~'
					+ CONVERT(VARCHAR(12), EMPLOYMENT_STATUS) + '~'
					+ COALESCE(SUPERVISOR_ID,'')
					AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

--	select * from #TMP_EXISTING_PERSONNEL

	-- ============================================================================================================
	-- Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	-- ============================================================================================================
	PRINT 'Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= U.SECOND_ID
		, P.SOCIAL_ID			= U.SOCIAL_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.NICKNAME			= U.NICKNAME
		, P.ORG9_ID				= U.ORG9_ID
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
		, P.HOME_PHONE			= U.HOME_PHONE
		, P.HOME_COUNTRY		= U.HOME_COUNTRY
		, P.WORK_EMAIL			= U.WORK_EMAIL
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.SUPERVISOR_ID		= U.SUPERVISOR_ID
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID

	--===================================================================================================================
	-- 1 = UPDATED Record
	PRINT '1 = UPDATED Record: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F
	SET F.ProcessedStatus = 1
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_103984 F
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = F.EMPLOYEE_ID
	WHERE COALESCE(F.ProcessedStatus, 0) = 0

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	PRINT 'INSERT new employees to dbo.PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
				, BIRTH_DATE, GENDER, RACE, SHIFT_ESTAB_NUM,SHIFT_ESTAB_ID, SHIFT_ID, SUPERVISOR_ID, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE
				, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(E.SECOND_ID, '')		AS SECOND_ID
				, NULLIF(E.SOCIAL_ID, '')		AS SOCIAL_ID
				, NULLIF(E.LAST_NAME, '')		AS LAST_NAME
				, NULLIF(E.FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF(E.MIDDLE_NAME, '')		AS MIDDLE_NAME
				, NULLIF(E.NICKNAME, '')		AS NICKNAME
				, NULLIF(E.EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
				, NULLIF(E.FIRST_START_DATE, '')	AS FIRST_START_DATE
				, NULLIF(E.FIRST_START_DATE, '')	AS CURRENT_START_DATE
				, NULLIF(E.BIRTH_DATE, '')		AS BIRTH_DATE
				, NULLIF(E.GENDER,'')			AS GENDER
				, NULLIF(E.RACE_UPDATED, '')	AS RACE
				, CASE WHEN SHIFT_ID IS NOT NULL THEN '2'		END AS SHIFT_ESTAB_NUM
				, CASE WHEN SHIFT_ID IS NOT NULL THEN ORG2_ID	END AS SHIFT_ESTAB_ID
				, SHIFT_ID
				, NULLIF(T.SUPERVISOR_ID, '')	AS SUPERVISOR_ID
				, NULLIF(E.HOME_ADDRESS, '')	AS HOME_ADDRESS
				, NULLIF(E.HOME_CITY, '')		AS HOME_CITY
				, NULLIF(E.HOME_STATE_PROV, '')	AS HOME_STATE_PROV
				, NULLIF(E.HOME_ZIP_PC, '')		AS HOME_ZIP_PC
				, NULLIF(E.HOME_COUNTRY, '')	AS HOME_COUNTRY
				, NULLIF(E.HOME_PHONE, '')		AS HOME_PHONE
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID					AS ORG1_ID
				, E.ORG2_ID						AS ORG2_ID
				, E.ORG9_ID						AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_103984 E
			LEFT OUTER JOIN -- Get the SUPERVISOR_ID only if there are no duplicate SECOND_ID
				(
					SELECT	T1.EMPLOYEE_ID AS SUPERVISOR_ID
							, T1.SECOND_ID
					FROM dbo.PERSONNEL T1
						INNER JOIN
							(
								SELECT	SECOND_ID
										, COUNT(*) AS CT
								FROM dbo.PERSONNEL
								WHERE ORG2_ID = '103984'
								GROUP BY SECOND_ID
								HAVING COUNT(*) = 1
							) T2 ON T2.SECOND_ID = T1.SECOND_ID
					WHERE ORG2_ID = '103984'
				) T ON T.SECOND_ID = E.SECOND_ID
		WHERE EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16

	--	SELECT * FROM #TMP_NEW_PERSONNEL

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
				, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
				, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
				, SENIORITY_DATE, GRADE, TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
				, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
				, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY
				, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE
				, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
				, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID ,ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
				, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ORG_DATE)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
					, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
					, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
					, SENIORITY_DATE, GRADE, TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
					, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY
					, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE
					, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
					, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
					, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ORG_DATE
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END
	--select * from #TMP_NEW_PERSONNEL

	--===========================================================================================================================================
	-- 256 = Added new Employees into Personnel table.
	PRINT '256 = Added new Employees into Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 256
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_103984  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL

	--===========================================================================================================================================
	-- END All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	-- Update EMPLOYMENT_STATUS	= 'NLE' if they are not it the FEED table
	PRINT 'Update EMPLOYMENT_STATUS	= NLE if they are not it the FEED table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_103984 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND COALESCE(T.ProcessedStatus, 0) & 64 <> 64
		AND T.EMPLOYEE_ID IS NULL

	-- 128 = Employee IS NULL, ORG9_ID IS NOT NULL
	PRINT '128 = Employee IS NULL, ORG9_ID IS NOT NULL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
		, ProcessedDate = GETDATE()
	WHERE EMPLOYEE_ID IS NULL
		AND ORG9_ID IS NOT NULL
		AND COALESCE(ProcessedStatus, 0) = 0

	-- 0 = Processed successfully
	PRINT '0 = Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_103984
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE ProcessedDate IS NULL
		AND ProcessedStatus IS NULL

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
				, CASE WHEN LEN(DEPARTMENT) - (LEN(DEPT_CODE) + 3) <= 0 THEN NULL
						ELSE LTRIM(RTRIM(RIGHT(DEPARTMENT, LEN(DEPARTMENT) - (LEN(DEPT_CODE) + 3)))) END AS DEPARTMENT
				, CASE WHEN LEN(JOB) - (LEN(JOB_CODE) + 3) > 0 THEN LTRIM(RTRIM(RIGHT(JOB, LEN(JOB) - (LEN(JOB_CODE) + 3)))) END AS JOB
		FROM dbo.EXM_EMPLOYEE_FEED_103984
		WHERE COALESCE(ProcessedStatus & 478, 0) = 0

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
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.DESCRIPTION = T.DEPARTMENT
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
							INNER JOIN dbo.EXM_EMPLOYEE_FEED_103984 B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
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
			INNER JOIN dbo.TASKDEF PD ON PD.T0 = '103984'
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
	-- Done with POSITION process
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
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = '103984'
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
							INNER JOIN dbo.EXM_EMPLOYEE_FEED_103984 B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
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
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = '103984'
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
		DECLARE @Output_Name			VARCHAR(50)
				, @EmailSubject			VARCHAR(255)
				, @EmailTO				VARCHAR(500)
				, @EmailCC				VARCHAR(500)
				, @EmailBC				VARCHAR(500)
				, @EmailProfileName		VARCHAR(255)
				, @EmailFrom			VARCHAR(255)
				, @EmailImportance		VARCHAR(40)
				, @EmailSensitivity		VARCHAR(40)
				, @tableHTML			NVARCHAR(MAX)
				, @ReportCount			VARCHAR(40)
				, @128Count			VARCHAR(40)
				, @256Count			VARCHAR(40)
				, @SourceFileName		VARCHAR(128)

		SET @Output_Name = 'Tyson_Demographics'

		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_103984
							WHERE ProcessedStatus NOT IN (0, 1)
								AND ProcessedStatus &  128 <> 128
								AND  ProcessedStatus &  256 <> 256)
	
		SET @128Count = (	SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_103984
							WHERE ProcessedStatus &  128 = 128)

		SET @256Count = (	SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_103984
							WHERE ProcessedStatus &  256 = 256)

		SET @SourceFileName = '\\mercator\CDF\Incoming\Tyson\DEMOGRAPHICS\'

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
				N'<H1><u>Tyson Demographic Update Errors</u></H1>'
				+ N'<H4>The following errors were observed by the Tyson Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>EMPLOYEE_ID</th>'
				+ N'<th>SECOND_ID</th>'
				+ N'<th>ORG9_ID</th>'
				+ N'<th>LAST_NAME</th>'
				+ N'<th>FIRST_NAME</th>'
				+ N'<th>BIRTH_DATE</th>'
				+ N'<th>FIRST_START_DATE</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(EMPLOYEE_ID, '')		AS "td"	, '', 
								COALESCE(SECOND_ID, '')			AS "td"	, '',
								COALESCE(ORG9_ID, '')			AS "td"	, '',
								COALESCE(LAST_NAME, '')			AS "td"	, '',
								COALESCE(FIRST_NAME, '')		AS "td"	, '',
								COALESCE(BIRTH_DATE, '')		AS "td"	, '',
								COALESCE(FIRST_START_DATE, '')	AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	EMPLOYEE_ID
									, SECOND_ID
									, ORG9_ID
									, LAST_NAME
									, FIRST_NAME
									, BIRTH_DATE
									, FIRST_START_DATE
									, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad or Conflicting SECOND_ID'														ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'															ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'														ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'											ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'No ORG9_ID'																		ELSE ' ' END 
									+ CASE	WHEN PROCESSEDSTATUS &  64	 = 64	THEN 'SECOND_ID does not match based on given criteria.  Need to research and merge'	ELSE ' ' END 
									AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_103984
							WHERE ProcessedStatus NOT IN (0, 1)
								AND ProcessedStatus &  128 <> 128
								AND  ProcessedStatus &  256 <> 256
						) T	
						ORDER BY EMPLOYEE_ID
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

				+ N'</table>'
				+ N'<H4>Count of Records: ' + @ReportCount + '<br>'
				+ N'<H4>Count of Records where Employee IS NULL, ORG9_ID IS NOT NULL: ' + @128Count + '<br>'
				+ N'<H4>Count of Records of new Employee(s) added to the Personnel table.  Do Not Add: ' + @256Count + '<br>'
				+ N'<H4>' + @@SERVERNAME + '</H4>';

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


