USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Randy Frain
-- Create date: 7/18/2017
-- Description:	Stored procedure to process ASI Feed
-- =============================================

ALTER PROCEDURE [dbo].[up_EXM_BNSF_New_Hire_Clearance_Upload_V2]
	@PARM_LOGID	INT
AS
BEGIN
	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID = 1
	-- ======================================================================================================================
	-- Status Codes
	-- 0		= 
	-- 1		= Reject if SECOND_ID is missing
	-- 2		= Reject if SECOND_ID is non-numeric
	-- 4		= Reject if LAST_NAME or FORST_NAME is missing
	-- 8		= Reject if POS_DATE is missing
	-- 16		= Reject if POS_DATE is invalid
	-- 32		= Reject if possible dups exist
	-- 64		= New Employee added to Personnel Table
	-- 128		= Employees that could not be matched
	-- 256		= Match existing file to new file, duplicate employee record between differnce file feeds
	-- 512		= 
	-- 1024		= 
	-- 2048		= Clearance test has already been inserted
	-- 4096		= Employee Not imported
	-- >= 16384	= Do not reuse - records manually set
	-- ======================================================================================================================

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1_ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(25)	-- Personnel's Org2Id (Company No.)

	SET @VAR_CurrentUser	= 'BSNF_New_Hire_Import'	-- For Mod_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'				-- Examinetics
	SET @VAR_ORG2_ID		= '102457'					-- BNSF

	IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
		DROP TABLE #TBL_TEMP

	CREATE TABLE #TBL_TEMP
	(
		EMPLOYEE_ID			VARCHAR(25)
		, LAST_NAME			VARCHAR(30)
		, FIRST_NAME		VARCHAR(30)
		, SECOND_ID			VARCHAR(25)
		, SOCIAL_ID			VARCHAR(25)
		, RSID				VARCHAR(25)
		, ORG2_ID			VARCHAR(12)
		, BIRTH_DATE		DATETIME
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, HB				VARBINARY(100)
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

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, SECOND_ID				VARCHAR(25)
		, FIRST_NAME			VARCHAR(30)
		, MIDDLE_NAME			VARCHAR(30)
		, LAST_NAME				VARCHAR(30)
		, EMPLOYMENT_STATUS		VARCHAR(12)
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, GENDER				VARCHAR(6)
		, RACE					VARCHAR(10)
		, BIRTH_DATE			DATETIME
		, HOME_ADDRESS			VARCHAR(250)
		, HOME_CITY				VARCHAR(50)
		, HOME_STATE_PROV		VARCHAR(10)
		, HOME_ZIP_PC			VARCHAR(10)
		, HOME_PHONE			VARCHAR(25)
		, WORK_PHONE			VARCHAR(25)
		, WORK_EMAIL			VARCHAR(256)
		, CompSTR				VARCHAR(8000)
	)

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, SECOND_ID				VARCHAR(25)
		, FIRST_NAME			VARCHAR(30)
		, MIDDLE_NAME			VARCHAR(30)
		, LAST_NAME				VARCHAR(30)
		, EMPLOYMENT_STATUS		VARCHAR(12)
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, GENDER				VARCHAR(6)
		, RACE					VARCHAR(10)
		, BIRTH_DATE			DATETIME
		, HOME_ADDRESS			VARCHAR(250)
		, HOME_CITY				VARCHAR(50)
		, HOME_STATE_PROV		VARCHAR(10)
		, HOME_ZIP_PC			VARCHAR(10)
		, HOME_PHONE			VARCHAR(25)
		, WORK_PHONE			VARCHAR(25)
		, WORK_EMAIL			VARCHAR(256)
		, CompSTR				VARCHAR(8000)
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_CLEARANCES') IS NOT NULL
		DROP TABLE #TMP_NEW_CLEARANCES

	CREATE TABLE #TMP_NEW_CLEARANCES
	(
		[ID]						INT IDENTITY(1,1) NOT NULL
		, [Employee_ID]				VARCHAR(25) NULL
		, [Test_Date]				DATETIME NULL
		, [Test_Time]				DATETIME NULL
		, [Review_Category_ID]		INT NULL
		, [Mod_Usr_Name]			VARCHAR(20) NULL
		, [Mod_Date_Time]			DATETIME NULL
		, [Org1_ID]					VARCHAR(12) NULL
		, [Org2_ID]					VARCHAR(12) NULL
		, [Batch_ID]				VARCHAR(20) NULL
		, [Protocol_ID]				INT NULL
		, [Target_Minimum_Level_ID] INT NULL
		, [Level_ID]				INT NULL
		, [Status]					VARCHAR(20) NULL
		, [Regulatory_Agency_ID]	VARCHAR(20) NULL
		, [Date_Initialized]		DATETIME NULL
		, [Date_Completed]			DATETIME NULL
		, [Office_Use_Comments]		VARCHAR(500) NULL
		, [Export_Flag]				BIT
	)

	--================================================================================================================================
	-- Formatting fields
	--================================================================================================================================
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET SECOND_ID				= LTRIM(RTRIM(SECOND_ID))
		, POS_DATE				= LTRIM(RTRIM(POS_DATE))
		, FIRST_START_DATE		= LTRIM(RTRIM(FIRST_START_DATE))
		, CURRENT_START_DATE	= LTRIM(RTRIM(CURRENT_START_DATE))
	WHERE LOG_ID = @PARM_LOGID 

	-- If SECOND_ID is greater than 7, use the RIGHT 7
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET SECOND_ID = RIGHT(SECOND_ID, 7)
	WHERE ProcessedStatus IS NULL
		AND LEN(SECOND_ID) > 7 
		AND LOG_ID = @PARM_LOGID 

	-- Update POS_DATE to valid format
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET POS_DATE_DT = CONVERT(DATETIME, POS_DATE)
	WHERE LEN(POS_DATE) = 8 
		AND ProcessedStatus IS NULL
		AND LOG_ID = @PARM_LOGID 

	-- Update FIRST_START_DATE_DT to valid format
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET FIRST_START_DATE_DT =  CONVERT(DATETIME, FIRST_START_DATE)
	WHERE LEN(FIRST_START_DATE) = 8 
		AND ProcessedStatus IS NULL
		AND LOG_ID = @PARM_LOGID 

	-- Update CURRENT_START_DATE_DT to valid format
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET CURRENT_START_DATE_DT =  CONVERT(DATETIME, CURRENT_START_DATE)
	WHERE LEN(CURRENT_START_DATE) = 8 
		AND ProcessedStatus IS NULL
		AND LOG_ID = @PARM_LOGID 

	-- Update RACE to valid format
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET RACE_CONVERTED = CASE RACE 
							WHEN 'Asian (Not Hispanic or Latino)' THEN 'Asian'
							WHEN 'Black or African American (Not Hispanic or Latino)' THEN 'Black'
							WHEN 'Hispanic or Latino' THEN 'Hispanic'
							WHEN 'Two or More Races (Not Hispanic or Latino)' THEN 'White'
							WHEN 'White (Not Hispanic or Latino)' THEN 'White' END
	WHERE LOG_ID = @PARM_LOGID

	--================================================================================================================================
	-- Match existing file to new file, duplicate employee record between differnce file feeds
	--================================================================================================================================
	UPDATE A
	SET A.ProcessedDate = B.ProcessedDate
		, A.ProcessedStatus = 256
	FROM dbo.EXM_BNSF_New_Hire_Import_V2 A
		INNER JOIN dbo.EXM_BNSF_New_Hire_Import_V2 B ON B.POS_DATE_DT = A.POS_DATE_DT
													AND B.SECOND_ID = A.SECOND_ID
													AND B.CHG_IND = A.CHG_IND
													AND B.LOG_ID <> @PARM_LOGID
	WHERE A.LOG_ID = @PARM_LOGID 

	--================================================================================================================================
	-- Error Checking
	--================================================================================================================================
	-- 1 = Reject if employee id is missing
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET	ProcessedDate = GETDATE()	
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1
	WHERE ProcessedStatus IS NULL
		AND NULLIF(SECOND_ID, ' ') IS NULL 
		AND LOG_ID = @PARM_LOGID 

	-- 2 = Reject if employee id is non-numeric
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET ProcessedDate = GETDATE()	
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
	WHERE ProcessedStatus IS NULL
		AND SECOND_ID LIKE '%[^0-9]%' 
		AND LOG_ID = @PARM_LOGID 

	-- PAD Employee ID with leading zeros
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET SECOND_ID = RIGHT(REPLICATE(0, 7) + SECOND_ID, 7) 
	WHERE ProcessedStatus IS NULL
		AND LEN(SECOND_ID) < 7 
		AND LOG_ID = @PARM_LOGID 

	-- 4 = Reject if last name or first name is missing
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET ProcessedDate = GETDATE()	
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 4
	WHERE ProcessedStatus IS NULL
		AND (NULLIF(LAST_NAME, ' ') IS NULL OR NULLIF(first_name, ' ') IS NULL)
		AND LOG_ID = @PARM_LOGID 

	-- 8 = Reject if posdate is missing
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET ProcessedDate = GETDATE()	
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	WHERE ProcessedStatus IS NULL
		AND POS_DATE IS NULL 
		AND LOG_ID = @PARM_LOGID 

	-- 16 = Reject if date is invalid
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET ProcessedDate = GETDATE()	
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	WHERE ProcessedStatus IS NULL
		AND (POS_DATE > GETDATE() or POS_DATE < '19000101')
		AND LOG_ID = @PARM_LOGID 

	--================================================================================================================================
	-- Update EMPLOYEE_ID for employees in the feed file that match dbo.PERSONNEL
	--================================================================================================================================
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
		INNER JOIN dbo.PERSONNEL P ON P.SECOND_ID = T.SECOND_ID
								AND P.ORG2_ID = @VAR_ORG2_ID
	WHERE T.ProcessedStatus IS NULL 
		AND T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
			, GENDER, RACE, BIRTH_DATE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, WORK_PHONE, WORK_EMAIL
			, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID)
		SELECT	@VAR_CurrentUser					AS MOD_USR_NAME
				, GETDATE()							AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')				AS SECOND_ID			
				, NULLIF(LAST_NAME, '')				AS LAST_NAME
				, NULLIF(FIRST_NAME, '')			AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')			AS MIDDLE_NAME
				, CASE EMPLOYMENT_STATUS
						WHEN 'A' THEN 'Active'
						ELSE 'NLE' END				AS EMPLOYMENT_STATUS
				, NULLIF(FIRST_START_DATE_DT, '')	AS FIRST_START_DATE
				, NULLIF(CURRENT_START_DATE_DT, '')	AS CURRENT_START_DATE
				, CASE GENDER
					WHEN 'FEMALE' THEN 'Female'
					ELSE 'Male' END					AS GENDER
				, NULLIF(RACE_CONVERTED, '')		AS RACE
				, NULLIF(BIRTH_DATE, '')			AS BIRTH_DATE
				, NULLIF(HOME_ADDRESS, '')			AS HOME_ADDRESS
				, NULLIF(HOME_CITY, '')				AS HOME_CITY
				, NULLIF(HOME_STATE_PROV, '')		AS HOME_STATE_PROV
				, NULLIF(HOME_ZIP_PC, '')			AS HOME_ZIP_PC
				, NULLIF(HOME_PHONE, '')			AS HOME_PHONE
				, NULLIF(WORK_PHONE, '')			AS WORK_PHONE
				, NULLIF(WORK_EMAIL, '')			AS WORK_EMAIL
				, 'HCP'								AS MARITAL_STATUS
				, '9'								AS ESTAB_NUM
				, 'Employee'						AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID						AS ORG1_ID
				, @VAR_ORG2_ID						AS ORG2_ID
		FROM dbo.EXM_BNSF_New_Hire_Import_V2
		WHERE EMPLOYEE_ID IS NULL
			AND Processedstatus IS NULL
			AND CHG_IND = 'A'
			AND LOG_ID = @PARM_LOGID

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
				, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
				, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
				, SENIORITY_DATE, GRADE,TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
				, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
				, SHIFT_ESTAB_ID, SHIFT_ID, RACE, HOME_ADDRESS, HOME_CITY
				, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP
				, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
				, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID ,ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
				, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ORG_DATE)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
					, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
					, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
					, SENIORITY_DATE, GRADE, TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
					, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID, SHIFT_ID, RACE, HOME_ADDRESS, HOME_CITY
					, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP
					, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
					, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
					, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID
					, ORG9_NUM, ORG9_ID, ORG_DATE
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	-- 64 = New Employee added to Personnel Table
	UPDATE T
	SET T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_BNSF_New_Hire_Import_V2  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 128 = Employees that could not be matched
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
	WHERE ProcessedStatus IS NULL
		AND EMPLOYEE_ID IS NULL 
		AND LOG_ID = @PARM_LOGID

	--================================================================================================================================
	-- Update employees in the feed file to the dbo.PERSONNEL table
	--================================================================================================================================
	INSERT INTO #TMP_EXISTING_PERSONNEL 
			(EMPLOYEE_ID, SECOND_ID, FIRST_NAME, MIDDLE_NAME, LAST_NAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
				, GENDER, RACE, BIRTH_DATE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, WORK_PHONE, WORK_EMAIL, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, FIRST_NAME
				, MIDDLE_NAME
				, LAST_NAME
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, GENDER
				, RACE
				, BIRTH_DATE
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, WORK_PHONE
				, WORK_EMAIL
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(RACE))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'')
					AS CompSTR
		FROM
		(
			SELECT	P.EMPLOYEE_ID						AS EMPLOYEE_ID
					, NULLIF(P.SECOND_ID,'')			AS SECOND_ID
					, NULLIF(P.FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(P.MIDDLE_NAME,'')			AS MIDDLE_NAME
					, NULLIF(P.LAST_NAME,'')			AS LAST_NAME
					, NULLIF(P.EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
					, NULLIF(P.FIRST_START_DATE,'')		AS FIRST_START_DATE
					, NULLIF(P.CURRENT_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(P.GENDER,'')				AS GENDER
					, NULLIF(P.RACE,'')					AS RACE
					, NULLIF(P.BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(P.HOME_ADDRESS,'')			AS HOME_ADDRESS
					, NULLIF(P.HOME_CITY,'')			AS HOME_CITY
					, NULLIF(P.HOME_STATE_PROV,'')		AS HOME_STATE_PROV
					, NULLIF(P.HOME_ZIP_PC,'')			AS HOME_ZIP_PC
					, NULLIF(P.HOME_PHONE,'')			AS HOME_PHONE
					, NULLIF(P.WORK_PHONE,'')			AS WORK_PHONE
					, NULLIF(P.WORK_EMAIL,'')			AS WORK_EMAIL
			FROM dbo.PERSONNEL P
				INNER JOIN EXM_BNSF_New_Hire_Import_V2 T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
														AND T.LOG_ID = @PARM_LOGID
														AND T.CHG_IND = 'C'
			WHERE ORG2_ID = @VAR_ORG2_ID
		) X

	--===========================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_UPDATE_PERSONNEL 
			(EMPLOYEE_ID, SECOND_ID, FIRST_NAME, MIDDLE_NAME, LAST_NAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
				, GENDER, RACE, BIRTH_DATE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, WORK_PHONE, WORK_EMAIL, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, FIRST_NAME
				, MIDDLE_NAME
				, LAST_NAME
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, GENDER
				, RACE
				, BIRTH_DATE
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, WORK_PHONE
				, WORK_EMAIL
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(RACE))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'')
					AS CompSTR
		FROM
		(
			SELECT	EMPLOYEE_ID						AS EMPLOYEE_ID
					, NULLIF(SECOND_ID,'')			AS SECOND_ID
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(CASE WHEN EMPLOYMENT_STATUS = 'A'
								THEN 'Active'
								ELSE 'NLE' END,'')	AS EMPLOYMENT_STATUS
					, NULLIF(FIRST_START_DATE_DT,'')	AS FIRST_START_DATE
					, NULLIF(CURRENT_START_DATE_DT,'')	AS CURRENT_START_DATE
					, NULLIF(CASE GENDER
								WHEN 'FEMALE' THEN 'Female'
								ELSE 'Male' END, '')	AS GENDER
					, NULLIF(RACE_CONVERTED,'')		AS RACE
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(HOME_ADDRESS,'')		AS HOME_ADDRESS
					, NULLIF(HOME_CITY,'')			AS HOME_CITY
					, NULLIF(HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(HOME_ZIP_PC,'')		AS HOME_ZIP_PC
					, NULLIF(HOME_PHONE,'')			AS HOME_PHONE
					, NULLIF(WORK_PHONE,'')			AS WORK_PHONE
					, NULLIF(WORK_EMAIL,'')			AS WORK_EMAIL
			FROM dbo.EXM_BNSF_New_Hire_Import_V2
			WHERE LOG_ID = @PARM_LOGID
				AND CHG_IND = 'C'
		) X

	--	SELECT * FROM #TMP_UPDATE_PERSONNEL

	--===========================================================================================================================================
	-- Compare the ##TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	--===========================================================================================================================================
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.FIRST_NAME			= F.FIRST_NAME			
		, P.MIDDLE_NAME			= F.MIDDLE_NAME			
		, P.LAST_NAME			= F.LAST_NAME			
		, P.EMPLOYMENT_STATUS	= F.EMPLOYMENT_STATUS	
		, P.FIRST_START_DATE	= F.FIRST_START_DATE	
		, P.CURRENT_START_DATE	= F.CURRENT_START_DATE	
		, P.GENDER				= F.GENDER				
		, P.RACE				= F.RACE				
		, P.BIRTH_DATE			= F.BIRTH_DATE			
		, P.HOME_ADDRESS		= F.HOME_ADDRESS		
		, P.HOME_CITY			= F.HOME_CITY			
		, P.HOME_STATE_PROV		= F.HOME_STATE_PROV		
		, P.HOME_ZIP_PC			= F.HOME_ZIP_PC			
		, P.HOME_PHONE			= F.HOME_PHONE			
		, P.WORK_PHONE			= F.WORK_PHONE			
		, P.WORK_EMAIL			= F.WORK_EMAIL
	FROM dbo.PERSONNEL P
		INNER JOIN
			(
				SELECT	U.EMPLOYEE_ID
						, U.FIRST_NAME			
						, U.MIDDLE_NAME			
						, U.LAST_NAME			
						, U.EMPLOYMENT_STATUS	
						, U.FIRST_START_DATE	
						, U.CURRENT_START_DATE	
						, U.GENDER				
						, U.RACE				
						, U.BIRTH_DATE			
						, U.HOME_ADDRESS		
						, U.HOME_CITY			
						, U.HOME_STATE_PROV		
						, U.HOME_ZIP_PC			
						, U.HOME_PHONE			
						, U.WORK_PHONE			
						, U.WORK_EMAIL			
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID

	--===========================================================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
	--===========================================================================================================================================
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
					, T.DEPT_DESCRIPTION		AS DESCRIPTION
					, NULL						AS NOTE
					, @VAR_ORG2_ID				AS T0
			FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = @VAR_ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPT_DESCRIPTION
			WHERE T.LOG_ID = @PARM_LOGID
				AND TD.VALID_START_DATE IS NULL
				AND NULLIF(T.DEPT_DESCRIPTION, '') IS NOT NULL
		) X

	--===========================================================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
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
				FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
					INNER JOIN
							(
								SELECT MAX(TASK_ID) AS TASK_ID
										, DESCRIPTION
										, T0 
								FROM dbo.TASKDEF 
								WHERE COALESCE(VALID_END_DATE, '99991231') > @VAR_Effective_Date
								GROUP BY DESCRIPTION
										, T0
						) TD ON TD.T0 = @VAR_ORG2_ID
							AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPT_DESCRIPTION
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
					AND NULLIF(T.DEPT_DESCRIPTION, '') IS NOT NULL
					AND TD.DESCRIPTION <> TD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_TASK_ID = P.TASK_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--===========================================================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, TD.TASK_ID
				, TD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
			INNER JOIN dbo.TASKDEF TD ON TD.T0 = @VAR_ORG2_ID
									AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPT_DESCRIPTION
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
	--===========================================================================================================================================
	-- Done with DEPARTMENT process
	--===========================================================================================================================================

	--===========================================================================================================================================
	-- Start POSITION process
	--===========================================================================================================================================
	-- Check to see if the POSITIONS already exist in the POSITIONDEF table
	-- Need to look for JOB_ID first and if it does not exist, INSERT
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
					, T.JOB_DESCRIPTION			AS DESCRIPTION
					, @VAR_ORG1_ID				AS ORG1_ID
					, @VAR_ORG2_ID				AS ORG2_ID
			FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = @VAR_ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_DESCRIPTION
			WHERE T.LOG_ID = @PARM_LOGID
				AND NULLIF(PD.DESCRIPTION, '') IS NULL
				AND NULLIF(T.JOB_DESCRIPTION, '') IS NOT NULL
		) X

	--===========================================================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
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
				FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
					INNER JOIN
							(
							SELECT MAX(POSITION_ID) AS TASK_ID
									, DESCRIPTION
									, ORG2_ID 
							FROM dbo.POSITIONDEF 
							WHERE COALESCE(VALID_END_DATE, '99991231') > @VAR_Effective_Date
							GROUP BY DESCRIPTION
									, ORG2_ID
						) PD ON PD.ORG2_ID = @VAR_ORG2_ID
							AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_DESCRIPTION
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
					AND NULLIF(T.JOB_DESCRIPTION, '') IS NOT NULL
					AND PD.DESCRIPTION <> PD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_POSITION_ID = P.POSITION_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--===========================================================================================================================================
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job
	INSERT INTO dbo.PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.POSITION_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = @VAR_ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_DESCRIPTION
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
	--===========================================================================================================================================
	-- Done with POSITION process
	--===========================================================================================================================================

	--===========================================================================================================================================
	-- CLEARANCES
	--===========================================================================================================================================
	-- See if test has already been inserted
	UPDATE	T
	SET T.ProcessedDate = GETDATE()	
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 2048
	FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = T.EMPLOYEE_ID
									AND T.POS_DATE = C.Test_Date
									AND C.Review_Category_ID = 2
	WHERE T.ProcessedStatus IS NULL 
		AND T.LOG_ID = @PARM_LOGID

	-- Start process to insert new Clearance records
	INSERT INTO #TMP_NEW_CLEARANCES
			([Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Mod_Usr_Name], [Mod_Date_Time]
			, [Org1_ID], [Org2_ID], [Protocol_ID], [Target_Minimum_Level_ID], [Level_ID]				
			, [Status], [Date_Initialized], [Date_Completed], [Office_Use_Comments], [Export_Flag])
		SELECT	X.EMPLOYEE_ID		AS EMPLOYEE_ID
				, POS_DATE_DT	AS Test_Date
				, '1900-01-01 00:00:00.000' AS Test_Time
				, 2				AS Review_Category_ID
				, @VAR_CurrentUser AS Mod_Usr_Name
				, GETDATE()		AS Mod_Date_Time
				, @VAR_ORG1_ID	AS Org1_ID
				, @VAR_ORG2_ID	AS Org2_ID
				, 21			AS Protocol_ID
				, 5				AS Target_Minimum_Level_ID
				, 5				AS Level_ID
				, 'COMPL'		AS Statu
				, X.POS_DATE_DT	AS Date_Initialized
				, X.POS_DATE_DT	AS Date_Completed
				, ''			AS Office_Use_Comments
				, 1				AS Export_Flag
		FROM dbo.EXM_BNSF_New_Hire_Import_V2 X
			LEFT OUTER JOIN dbo.EXM_Clearance C ON  C.Employee_ID = X.EMPLOYEE_ID 
											AND C.Test_Date = X.POS_DATE_DT 
											AND C.Test_Time = '1900-01-01 00:00:00.000'
											AND C.Review_Category_ID = 2
				
		WHERE C.Employee_ID IS NULL
			AND (COALESCE(X.ProcessedStatus, 0) = 0
				OR COALESCE(X.ProcessedStatus, 0) & 64 = 64)
			AND LOG_ID = @PARM_LOGID

	--SELECT * FROM #TMP_NEW_CLEARANCES

	--=======================================================================================================================================================
	-- Batch Creation AND Insert Clearance tests into EXM_Clearance and EXM_MedicalReviewFindings
	--=======================================================================================================================================================
	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_CLEARANCES)
	BEGIN
		BEGIN TRANSACTION
		
		DECLARE @VAR_BatchID VARCHAR(20)

		Exec dbo.up_EXM_GetSerialNumber 'BATCH', 1, @VAR_BatchID output

		IF @VAR_BatchID <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new batch.' 
			RETURN
		END
		ELSE
		BEGIN
			UPDATE #TMP_NEW_CLEARANCES
			SET Batch_ID = @VAR_BatchID
		END

		INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop
								, MMP_Total_Participants, Resp_Clearance_Tests_Expected, Resp_Clearance_Tests_Imported, Resp_Clearance_Date_Imported, Resp_Clearance_Name_Importer)
			SELECT	Batch_ID						AS BATCH_ID
					, @VAR_CurrentUser				AS MOD_USR_NAME
					, GETDATE()						AS MOD_DATE_TIME
					, @VAR_CurrentUser				AS DESCRIPTION
					, NULL							AS WO_No
					,'3RD_PARTY'					AS Source_Type
					, @VAR_CurrentUser				AS Source_Detail
					, @VAR_ORG2_ID					AS Company_No
					, MIN(Test_Date)				AS Start
					, MAX(Test_Date)				AS Stop
					, COUNT(DISTINCT EMPLOYEE_ID)	AS MMP_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Resp_Clearance_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Resp_Clearance_Tests_Imported	
					, GETDATE()						AS Resp_Clearance_Date_Imported		
					, @VAR_CurrentUser				AS Resp_Clearance_Name_Importer		
			FROM #TMP_NEW_CLEARANCES
			GROUP BY Batch_ID
		COMMIT

	-- End Batch Creation
	--=======================================================================================================================================================
	-- Insert Clearance tests into EXM_Clearance and EXM_MedicalReviewFindings
		BEGIN TRANSACTION

		INSERT INTO dbo.EXM_Clearance
				(Employee_ID, Test_Date, Test_Time, Review_Category_ID, Mod_Usr_Name, Mod_Date_Time
					,Org2_ID, Org9_id, Batch_ID, Protocol_ID, Target_Minimum_Level_ID, Level_ID
					, Status, Date_Initialized, Date_Completed, Export_Flag)
			SELECT	Employee_id				AS Employee_ID
					, Test_Date				AS Test_Date
					, Test_Time				AS Test_Time
					, Review_Category_Id	AS Review_Category_ID
					, @VAR_CurrentUser		AS Mod_Usr_Name
					, GETDATE()				AS Mod_Date_Time
					, @VAR_ORG2_ID			AS Org2_ID
					, NULL					AS Org9_id
					, Batch_ID				AS Batch_ID
					, 21					AS Protocol_ID
					, 5						AS Target_Minimum_Level_ID
					, 5						AS Level_ID
					, 'COMPL'				AS Status
					, Test_Date				AS Date_Initialized
					, Test_Date				AS Date_Completed
					, 1						AS Export_Flag
			FROM #TMP_NEW_CLEARANCES

		--ROLLBACK		
		COMMIT

		BEGIN TRANSACTION 
		INSERT INTO dbo.EXM_MedicalReviewFindings
				(Employee_ID, Test_Date, Test_Time, Review_Category_ID, Reviewer_Name, Review_Date
					, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag
					, Clearance_Not_Reached, Date_Created, Name_Creator)
			SELECT	Employee_Id							AS Employee_ID
					, Test_Date							AS Test_Date
					, Test_Time							AS Test_Time
					, 2									AS Review_Category_ID
					, 'CLIENT\3RD PARTY'				AS Reviewer_Name
					, Test_Date							AS Review_Date
					, 0									AS Reviewer_Role
					, 5									AS Review_Action
					, NULL								AS Review_Status
					, 'Determination made by Client'	AS ReviewComments
					, 1									AS Clearance_Effective_Level_Flag
					, 0									AS Clearance_Not_Reached
					, GETDATE()							AS Date_Created
					, @VAR_CurrentUser					AS Name_Creator
			FROM #TMP_NEW_CLEARANCES

			--ROLLBACK
			COMMIT 
	END
	--=======================================================================================================================================================
	-- End of BATCH creation and Insert Clearance tests into EXM_Clearance and EXM_MedicalReviewFindings
	--=======================================================================================================================================================

	-- Imported Successfully
	UPDATE T
	SET T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = 0
	FROM dbo.EXM_BNSF_New_Hire_Import_V2 T
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = T.EMPLOYEE_ID
									AND C.Test_Date = T.POS_DATE_DT
									AND C.Review_Category_ID = 2
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedStatus IS NULL 

	-- Not imported
	UPDATE dbo.EXM_BNSF_New_Hire_Import_V2 
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = 4096
	WHERE LOG_ID = @PARM_LOGID 
		AND ProcessedStatus IS NULL 

END


GO

