USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_DemographicFeed_Upload_110865]    Script Date: 1/17/2024 10:50:26 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO






	--=======================================================================================================================================================
	-- Author:		Randy Frain
	-- Create date: 08/25/2022
	-- Description:	NEW Stored procedure to process OneOK Demographic Feed
	--=======================================================================================================================================================

--CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_110865]
--	@PARM_LOGID	INT

--AS
--BEGIN

	SET NOCOUNT ON;
	DECLARE @PARM_LOGID	INT
	SET @PARM_LOGID	= (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_110865)
	--select @PARM_LOGID

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID			VARCHAR(25)
		, SECOND_ID			VARCHAR(25)
		, LAST_NAME			VARCHAR(30)
		, FIRST_NAME		VARCHAR(30)
		, MIDDLE_NAME		VARCHAR(30)
		, NICKNAME			VARCHAR(30)
		, ORG9_ID			VARCHAR(12)
		, WORK_ADDRESS		VARCHAR(250)
		, WORK_PHONE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, SUPERVISOR_ID		VARCHAR(25)
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, FIRST_START_DATE	DATETIME
		, CURRENT_START_DATE DATETIME
		, LAST_WORKED_DATE	DATETIME
		, GENDER			VARCHAR(6)
		, RACE				VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, BIRTH_DATE		DATETIME
		, MARITAL_STATUS	VARCHAR(10)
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
		, MIDDLE_NAME		VARCHAR(30)
		, NICKNAME			VARCHAR(30)
		, ORG9_ID			VARCHAR(12)
		, WORK_ADDRESS		VARCHAR(250)
		, WORK_PHONE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, SUPERVISOR_ID		VARCHAR(25)
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, FIRST_START_DATE	DATETIME
		, CURRENT_START_DATE DATETIME
		, LAST_WORKED_DATE	DATETIME
		, GENDER			VARCHAR(6)
		, RACE				VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, BIRTH_DATE		DATETIME
		, MARITAL_STATUS	VARCHAR(10)
		, CompSTR			VARCHAR(8000)
	)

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
		, MIDDLE_NAME		VARCHAR(30)
		, NICKNAME			VARCHAR(30)
		, WORK_ADDRESS		VARCHAR(250)
		, WORK_PHONE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, SUPERVISOR_ID		VARCHAR(25)
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, FIRST_START_DATE	DATETIME
		, CURRENT_START_DATE DATETIME
		, LAST_WORKED_DATE	DATETIME
		, GENDER			VARCHAR(6)
		, RACE				VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, BIRTH_DATE		DATETIME
		, MARITAL_STATUS	VARCHAR(10)
		, ESTAB_NUM			CHAR(1)
		, EMPLOYEE_TYPE		VARCHAR(12)
		, ORG1_ID			VARCHAR(12)
		, ORG2_ID			VARCHAR(12)
		, ORG9_ID			VARCHAR(12)	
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
		, CRAFT			VARCHAR(50)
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

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_PERSJOB'))
	DROP TABLE #TMP_PERSJOB;

	CREATE TABLE #TMP_PERSJOB
	(
		EMPLOYEE_ID		VARCHAR(25)
		, JOB_ID		VARCHAR(12)
		, FROM_DATE		DATETIME
		, DESCRIPTION	VARCHAR(50)
	)
	-- =============================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file
	-- 8		= Reject if LAST_NAME or FIRST_NAME is missing
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table	
	-- 128		= Bad or No Birthdate
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================================================================

	DECLARE	@VAR_CurrentUser	VARCHAR(20)	-- MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1_ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID

	SET @VAR_CurrentUser = 'OneOK_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '110865'

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update TRIM and Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET	LAST_NAME				= NULLIF(LTRIM(RTRIM(UPPER(LAST_NAME))),'')
		, FIRST_NAME			= NULLIF(LTRIM(RTRIM(UPPER(FIRST_NAME))),'')
		, FIRST_NAME_COMMON		= NULLIF(LTRIM(RTRIM(UPPER(FIRST_NAME_COMMON))),'')
		, MIDDLE_NAME			= NULLIF(LTRIM(RTRIM(UPPER(MIDDLE_NAME))),'')
		, NICKNAME				= NULLIF(LTRIM(RTRIM(UPPER(NICKNAME))),'')
		, WORK_ADDRESS			= NULLIF(WORK_ADDRESS,'')
		, WORK_PHONE			= NULLIF(WORK_PHONE,'')
		, WORK_FAX				= NULLIF(WORK_FAX,'')
		, WORK_MOBILE			= NULLIF(WORK_MOBILE,'')
		, WORK_PAGER			= NULLIF(WORK_PAGER,'')
		, WORK_EMAIL			= NULLIF(WORK_EMAIL,'')
		, SUPERVISOR_ID			= NULLIF(SUPERVISOR_ID,'')
		, EMPLOYMENT_STATUS		= CASE WHEN EMPLOYMENT_STATUS <> 'Active' THEN 'NLE' ELSE EMPLOYMENT_STATUS END
		, SENIORITY_DATE		= NULLIF(SENIORITY_DATE, '1899-12-30')
		, LAST_WORKED_DATE		= NULLIF(LAST_WORKED_DATE, '1899-12-30')
		, [SHIFT]				= NULLIF([SHIFT],'')
		, RACE					= NULLIF(RACE,'')
		, HOME_ADDRESS			= NULLIF(HOME_ADDRESS,'')
		, HOME_CITY				= NULLIF(HOME_CITY,'')
		, HOME_STATE_PROV		= NULLIF(HOME_STATE_PROV,'')
		, HOME_ZIP_PC			= NULLIF(HOME_ZIP_PC,'')
		, HOME_COUNTRY			= NULLIF(HOME_COUNTRY,'')
		, SOCIAL_ID				= NULLIF(SOCIAL_ID,'')
		, EMERGENCY_CONTACT		= NULLIF(EMERGENCY_CONTACT,'')
		, HOME_PHONE			= NULLIF(HOME_PHONE,'')
		, HOME_MOBILE			= NULLIF(HOME_MOBILE,'')
		, HOME_EMAIL			= NULLIF(HOME_EMAIL,'')
		, DEPT_CODE				= NULLIF(DEPT_CODE,'')
		, DEPARTMENT			= NULLIF(LTRIM(RTRIM(UPPER(DEPARTMENT))),'')
		, BUSINESS_SEGMENT		= NULLIF(LTRIM(RTRIM(UPPER(BUSINESS_SEGMENT))),'')
		, JOB_CODE				= NULLIF(JOB_CODE,'')
		, JOB					= NULLIF(LTRIM(RTRIM(UPPER(JOB))),'')
		, MARITAL_STATUS		= COALESCE(NULLIF(MARITAL_STATUS,''), 'Yes')
		, RPP					= NULLIF(RPP,',')
		, WORK_CITY				= NULLIF(WORK_CITY,'')
		, WORK_STATE			= NULLIF(WORK_STATE,'')
		, WORK_ZIP				= NULLIF(WORK_ZIP,'')
		, SUPERVISOR_NAME		= NULLIF(SUPERVISOR_NAME,'')
		, SUPERVISOR_PHONE		= NULLIF(SUPERVISOR_PHONE,'')
		, SUPERVISOR_EMAIL		= NULLIF(SUPERVISOR_EMAIL,'')
		, PAYROLL_ORG			= NULLIF(PAYROLL_ORG,'')
	WHERE LOG_ID = @PARM_LOGID

	-- Update GENDER field
	Print 'Update GENDER field ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET GENDER = 'Male'
	WHERE GENDER NOT IN ('Male', 'Female')

	-- Update RACE
	Print 'Update RACE field ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET RACE = CASE RACE
				WHEN 'Two or More Races' THEN 'Other'
				WHEN 'Declined to Answer' THEN 'Other'
				WHEN 'Black or African American' THEN 'Black'
				WHEN 'American Indian or Alaska Native' THEN 'Indian'
				WHEN 'Native Hawaiian or Other Pacific Islander' THEN 'Hawaiian'
				ELSE COALESCE(NULLIF(RACE, ''), 'White') END
	WHERE LOG_ID = @PARM_LOGID

	-- Update WORK_PHONE
	Print 'Update WORK_PHONE field ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET WORK_PHONE = '(' + LEFT(WORK_PHONE, 3) + ') ' + SUBSTRING(WORK_PHONE, 4, 3) + '-' + RIGHT(WORK_PHONE, 4)
	WHERE LOG_ID = @PARM_LOGID
		AND WORK_PHONE IS NOT NULL
		AND LEN(WORK_PHONE) = 10

	-- Update HOME_PHONE
	Print 'Update HOME_PHONE field ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET HOME_PHONE = '(' + LEFT(HOME_PHONE, 3) + ') ' + SUBSTRING(HOME_PHONE, 4, 3) + '-' + RIGHT(HOME_PHONE, 4)
	WHERE LOG_ID = @PARM_LOGID
		AND HOME_PHONE IS NOT NULL
		AND LEN(HOME_PHONE) = 10

	-- Update SUPERVISOR_PHONE
	Print 'Update SUPERVISOR_PHONE field ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET SUPERVISOR_PHONE = '(' + LEFT(SUPERVISOR_PHONE, 3) + ') ' + SUBSTRING(SUPERVISOR_PHONE, 4, 3) + '-' + RIGHT(SUPERVISOR_PHONE, 4)
	WHERE LOG_ID = @PARM_LOGID
		AND SUPERVISOR_PHONE IS NOT NULL
		AND LEN(SUPERVISOR_PHONE) = 10

	-- 128	= Bad or No Birthdate
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET BIRTH_DATE = NULL
		, Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 128
	WHERE LOG_ID = @PARM_LOGID
		AND YEAR(CONVERT(DATE, BIRTH_DATE)) <= 1900

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT '2 =	Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(SECOND_ID, '') IS NULL

	--===================================================================================================================
	-- 4 = Duplicate record in file
	PRINT '4 = Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F1
	SET F1.Processed_Date = GETDATE()
		, F1.Processed_Status = COALESCE(F1.Processed_Status, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_110865 F1
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_110865 F2 ON F2.SECOND_ID = F1.SECOND_ID 
												AND F2.ID > F1.id
	WHERE F1.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET	Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 8
	WHERE LOG_ID = @PARM_LOGID
		AND Processed_Date IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	-- Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE
	PRINT 'Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.MOD_DATE_TIME = GETDATE()
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.SECOND_ID = T.SECOND_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_110865 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(Processed_Status, 0) & 142 = 0 -- NOT 2, 4, 8, 128
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)

	--===================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_110865 T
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
	-- Get ORG9_ID
	--=========================================================================================================================
	Print 'Match the ClientCodes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORG9_ID = C1.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110865 T
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_110865_WorkGroups C1 ON C1.BUSINESS_SEGMENT = T.BUSINESS_SEGMENT
														AND C1.FACILITY_CODE = T.FACILITY_CODE
	WHERE T.LOG_ID = @PARM_LOGID

	-- UPDATE ORG9_ID based on what is in the PERSONNEL table if ORG9_ID is NULL
	UPDATE T
	SET T.ORG9_ID = P.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110865 T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.ORG9_ID IS NULL

	-- 32 =	No ORG9_ID
	Print '32 =	No ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(ORG9_ID, '') IS NULL
	--==========================================================================================================================
	-- END Get ORG9_ID
	--==========================================================================================================================

	--==============================================================================================================================
	-- Get EMPLOYEE_ID
	--==============================================================================================================================
	PRINT 'Update EMPLOYEE_ID based on SECOND_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110865 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.Processed_Status, 0) & 158 = 0 -- 2, 4, 8, 16, 128

	--==============================================================================================================================
	-- END Get EMPLOYEE_ID
	--==============================================================================================================================

	--=======================================================================================================================================================
	-- Prepare to update Personnel records
	-- Create #TMP_UPDATE_PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Start Create #TMP_UPDATE_PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL			
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
				, ORG9_ID
				, WORK_ADDRESS + ' ' + WORK_CITY + ', ' + WORK_STATE + ' ' + WORK_ZIP AS WORK_ADDRESS
				, WORK_PHONE
				, WORK_EMAIL
				, SUPERVISOR_ID
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, FIRST_START_DATE AS CURRENT_START_DATE
				, LAST_WORKED_DATE 
				, GENDER
				, RACE
				, HOME_ZIP_PC
				, BIRTH_DATE
				, MARITAL_STATUS
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), FIRST_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), FIRST_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), LAST_WORKED_DATE, 101),'') + '~'
					+ COALESCE(LTRIM(RTRIM(GENDER)),'') + '~'
					+ COALESCE(LTRIM(RTRIM(RACE)),'') + '~'
					+ COALESCE(LTRIM(RTRIM(HOME_ZIP_PC)),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), BIRTH_DATE, 101),'') + '~'
					+ COALESCE(LTRIM(RTRIM(MARITAL_STATUS)),'')	AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_110865 
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(Processed_Status, 0) & 158 = 0 -- 2, 4, 8, 16, 128

	--SELECT * FROM #TMP_UPDATE_PERSONNEL WHERE BIRTH_DATE IS NULL

	--=======================================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Start Create #TMP_EXISTING_PERSONNEL ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL			
		SELECT	P.EMPLOYEE_ID
				, P.SECOND_ID
				, P.LAST_NAME
				, P.FIRST_NAME
				, P.MIDDLE_NAME
				, P.NICKNAME
				, P.ORG9_ID
				, P.WORK_ADDRESS
				, P.WORK_PHONE
				, P.WORK_EMAIL
				, P.SUPERVISOR_ID
				, P.EMPLOYMENT_STATUS
				, P.FIRST_START_DATE
				, P.FIRST_START_DATE AS CURRENT_START_DATE
				, P.LAST_WORKED_DATE 
				, P.GENDER
				, P.RACE
				, P.HOME_ZIP_PC
				, P.BIRTH_DATE
				, P.MARITAL_STATUS
				, COALESCE(P.EMPLOYEE_ID,'') + '~'
					+ COALESCE(P.SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.WORK_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.WORK_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.WORK_EMAIL))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.SUPERVISOR_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.FIRST_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.FIRST_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.LAST_WORKED_DATE, 101),'') + '~'
					+ COALESCE(LTRIM(RTRIM(P.GENDER)),'') + '~'
					+ COALESCE(LTRIM(RTRIM(P.RACE)),'') + '~'
					+ COALESCE(LTRIM(RTRIM(P.HOME_ZIP_PC)),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.BIRTH_DATE, 101),'') + '~'
					+ COALESCE(LTRIM(RTRIM(P.MARITAL_STATUS)),'') AS CompSTR
		FROM dbo.PERSONNEL P
			INNER JOIN dbo.EXM_EMPLOYEE_FEED_110865 T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
		WHERE P.ORG2_ID = @VAR_ORG2_ID

	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= U.SECOND_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.NICKNAME			= U.NICKNAME
		, P.ORG9_ID				= U.ORG9_ID
		, P.WORK_ADDRESS		= U.WORK_ADDRESS
		, P.WORK_PHONE			= U.WORK_PHONE
		, P.WORK_EMAIL			= U.WORK_EMAIL
		, P.SUPERVISOR_ID		= U.SUPERVISOR_ID
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.LAST_WORKED_DATE	= U.LAST_WORKED_DATE
		, P.GENDER				= U.GENDER
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.RACE				= U.RACE
		, P.HOME_ZIP_PC			= U.HOME_ZIP_PC
		, P.MARITAL_STATUS		= U.MARITAL_STATUS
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
	SET	T.Processed_Date = GETDATE()
		, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 1
	FROM dbo.EXM_EMPLOYEE_FEED_110865 T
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
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL
			, SUPERVISOR_ID, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE, GENDER, RACE, HOME_ZIP_PC, BIRTH_DATE
			, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, SECOND_ID			AS SECOND_ID
				, LAST_NAME			AS LAST_NAME			
				, FIRST_NAME		AS FIRST_NAME		
				, MIDDLE_NAME		AS MIDDLE_NAME		
				, NICKNAME			AS NICKNAME
				, WORK_ADDRESS + ' ' + WORK_CITY + ', ' + WORK_STATE + ' ' + WORK_ZIP AS WORK_ADDRESS
				, WORK_PHONE		AS WORK_PHONE
				, WORK_EMAIL		AS WORK_EMAIL
				, SUPERVISOR_ID		AS SUPERVISOR_ID
				, EMPLOYMENT_STATUS	AS EMPLOYMENT_STATUS	
				, FIRST_START_DATE	AS CURRENT_START_DATE
				, FIRST_START_DATE	AS FIRST_START_DATE	
				, LAST_WORKED_DATE	AS LAST_WORKED_DATE
				, GENDER			AS GENDER
				, RACE				AS RACE
				, HOME_ZIP_PC		AS HOME_ZIP_PC
				, BIRTH_DATE		AS BIRTH_DATE		
				, MARITAL_STATUS	AS MARITAL_STATUS
				, '9'				AS ESTAB_NUM
				, 'Employee'		AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID			AS ORG2_ID
				, ORG9_ID			AS ORG9_ID	
		FROM dbo.EXM_EMPLOYEE_FEED_110865
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processed_Status, 0) & 190 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 128
			AND EMPLOYMENT_STATUS = 'Active'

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

		INSERT INTO dbo.PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL, SUPERVISOR_ID
								, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE, GENDER, RACE, HOME_ZIP_PC, BIRTH_DATE, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE
								, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL, SUPERVISOR_ID
					, EMPLOYMENT_STATUS	, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE, GENDER, RACE, HOME_ZIP_PC, BIRTH_DATE, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE
					, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	
		-- 4 = New Employee added to Personnel Table
		PRINT 'Start 64 = New Employee added to Personnel Table ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE T
		SET T.Processed_Date = GETDATE()
			, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 64
			, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_110865  T
			INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
		WHERE LOG_ID = @PARM_LOGID 
			AND T.EMPLOYEE_ID IS NULL
	END

	--=======================================================================================================================================================
	-- END Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================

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
				, LEFT(DEPARTMENT, 50) AS DEPARTMENT
				, LEFT(JOB, 50) AS JOB
				, LEFT(BUSINESS_SEGMENT, 50) AS CRAFT
				--, LEFT(BUSINESS_SEGMENT, 50) AS DEPARTMENT
				--, LEFT(DEPARTMENT, 50) AS JOB
				--, LEFT(JOB, 50) AS CRAFT
		FROM dbo.EXM_EMPLOYEE_FEED_110865
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(Processed_Status & 62, 0) = 0 -- Don't include error codes 2, 4, 8, 16, 32
	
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

/*
	--=============================================================================================================
	--	Start CRAFT process
	--  Insert into dbo.JOBDEF new CRAFTS if they do not currently exist
	--=============================================================================================================
	-- Add new Crafts to the dbo.JOBDEF table
	PRINT 'Add new CRAFT to the dbo.JOBDEF table: ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @CRAFT_ID INT
	SET @CRAFT_ID = (SELECT TOP 1 CONVERT(INT, JOB_ID) FROM dbo.JOBDEF ORDER BY CONVERT(INT, JOB_ID) DESC)

	INSERT INTO dbo.JOBDEF (JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, T0)
		SELECT 	CONVERT(VARCHAR(12), @CRAFT_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS JOB_ID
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
					, T.CRAFT					AS DESCRIPTION
					, @VAR_ORG2_ID				AS T0
			FROM #TMP_FEED_DEPT_JOB T
				LEFT OUTER JOIN dbo.JOBDEF TD ON TD.T0 = @VAR_ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.CRAFT
			WHERE TD.DESCRIPTION IS NULL
				AND T.CRAFT IS NOT NULL
		) X

	--=============================================================================================================
	--  Create #TMP_PERSJOB table
	PRINT 'Create #TMP_PERSJOB table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_PERSJOB
		SELECT	JT.EMPLOYEE_ID
				, JT.JOB_ID
				, JT.FROM_DATE
				, LTRIM(RTRIM(JD.DESCRIPTION)) AS DESCRIPTION
		FROM dbo.PERSJOB JT
			INNER JOIN dbo.JOBDEF JD ON JD.JOB_ID = JT.JOB_ID
			INNER JOIN 
				(
					SELECT	A.EMPLOYEE_ID
							, MAX(A.FROM_DATE) AS FROM_DATE
					FROM dbo.PERSJOB A
						INNER JOIN #TMP_FEED_DEPT_JOB B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
					GROUP BY A.EMPLOYEE_ID
				) LD ON LD.EMPLOYEE_ID = JT.EMPLOYEE_ID
						AND LD.FROM_DATE = JT.FROM_DATE
		WHERE COALESCE(JT.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))

		--SELECT * FROM #TMP_PERSJOB WHERE EMPLOYEE_ID = '15609207'

	--=============================================================================================================
	--  Update dbo.PERSJOB (CRAFT) TO_DATE for employees that are no longer in their current Craft
	PRINT 'Update dbo.PERSJOB (CRAFT) TO_DATE for employees that are no longer in their current Craft: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
	FROM dbo.PERSJOB P
		INNER JOIN #TMP_FEED_DEPT_JOB F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN #TMP_PERSJOB T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND T.JOB_ID = P.JOB_ID
									AND T.FROM_DATE = P.FROM_DATE
	WHERE F.CRAFT <> T.DESCRIPTION
		AND P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSJOB (CRAFT) employees that have started into a new Craft
	PRINT 'Insert into dbo.PERSJOB (CRAFT) employees that have started into a new Craft: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSJOB (EMPLOYEE_ID, JOB_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.JOB_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM #TMP_FEED_DEPT_JOB T
			LEFT OUTER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN dbo.JOBDEF PD ON PD.T0 = @VAR_ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.CRAFT
									AND PD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSJOB PP 
				INNER JOIN #TMP_PERSJOB T1 ON T1.EMPLOYEE_ID = PP.EMPLOYEE_ID
										AND T1.JOB_ID = PP.JOB_ID
										AND T1.FROM_DATE = PP.FROM_DATE
				ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.EMPLOYEE_ID IS NOT NULL
			AND (PD.JOB_ID <> PP.JOB_ID
				OR PP.JOB_ID IS NULL)
	-- ============================================================================================================
	-- Done with CRAFT process
	-- ============================================================================================================
*/

	PRINT 'Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_110865
	SET Processed_Date = GETDATE()
		, Processed_Status = 0
	WHERE LOG_ID = @PARM_LOGID
		AND Processed_Date IS NULL
		AND Processed_Status IS NULL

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

	SET @Output_Name = 'OneOKDemoErrors'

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
					FROM dbo.EXM_EMPLOYEE_FEED_110865
					WHERE LOG_ID = @PARM_LOGID
							AND Processed_Status & 30 > 0)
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

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_LOG_110865 WHERE ID = @PARM_LOGID)

		SET @tableHTML =
			N'<H1>OneOK Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by OneOK demographic update.</H4>'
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
			+ N'<th>Processed_Status</th>'
			+ N'</tr>'
			+ CAST((SELECT	'vertical-align:top'		AS "@style",
							COALESCE(ID	, '')			AS "td"	, '', 
							COALESCE(EMPLOYEE_ID, '')	AS "td"	, '', 
							COALESCE(SECOND_ID	, '')	AS "td"	, '', 
							COALESCE(LAST_NAME	, '')	AS "td"	, '', 
							COALESCE(FIRST_NAME, '')	AS "td"	, '', 
							COALESCE(MIDDLE_NAME, '')	AS "td"	, '', 
							COALESCE(BIRTH_DATE, '')	AS "td"	, '', 
							COALESCE(Processed_Status, '') AS "td"	, ''
					FROM
					(					
						SELECT ID
								, EMPLOYEE_ID
								, SECOND_ID	
								, LAST_NAME	
								, FIRST_NAME	
								, MIDDLE_NAME
								, CONVERT(VARCHAR(15), BIRTH_DATE, 101) AS BIRTH_DATE
								, CASE WHEN Processed_Status & 2 = 2		THEN 'Conflicting or BAD SecondID.'		ELSE ' ' END
									+ CASE WHEN Processed_Status & 4 = 4	THEN 'Duplicate record in file.'		ELSE ' ' END
									+ CASE WHEN Processed_Status & 8 = 8	THEN 'Reject if LAST_NAME or FIRST_NAME is missing.' ELSE ' ' END
									+ CASE WHEN Processed_Status & 16 = 16	THEN 'Duplicate SECOND_ID in Personnel table.'		ELSE ' ' END AS Processed_Status
						FROM dbo.EXM_EMPLOYEE_FEED_110865
						WHERE LOG_ID = @PARM_LOGID
							AND Processed_Status & 30 > 0
					) TY
						ORDER BY LAST_NAME
								, FIRST_NAME
								, SECOND_ID
								, EMPLOYEE_ID
						FOR XML PATH('tr'), TYPE ) AS NVARCHAR(MAX))
			+ N'</table>'
			+ N'<i>' + CONVERT(VARCHAR(128), 
							(	SELECT count(*) 
								FROM dbo.EXM_EMPLOYEE_FEED_110865
								WHERE LOG_ID = @PARM_LOGID
									AND Processed_Status & 30 > 0)) 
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
					FROM dbo.EXM_EMPLOYEE_FEED_110865
					WHERE LOG_ID = @PARM_LOGID
							AND Processed_Status & 32 > 0)
	BEGIN
		PRINT 'Emailing OneOK Missing Facilities ' + CONVERT(VARCHAR(27), GETDATE())
		DECLARE @ReportCount INT
		SET @ReportCount = (SELECT COUNT(DISTINCT FACILITY_CODE) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_110865
							WHERE LOG_ID = @PARM_LOGID
								AND Processed_Status &  32 = 32)

		SELECT	@EmailSubject		= EmailSubject
				--, @EmailTO = 'randy.frain@examinetics.com'
				, @EmailTO			= 'kim.chick@examinetics.com'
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

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_LOG_110865 WHERE ID = @PARM_LOGID)

		SET @tableHTML =
			N'<H1><u>OneOK Demographic Update Errors</u></H1>'
			+ N'<H4>The following Facility(s) are not in Navision from OneOK Demographic update.<br>'
			+ N'<H4>File Name ' + @FileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th><b>Business Segment</b></th>'
			+ N'<th><b>Facility Name</b></th>'
			+ N'<th>Employee CT</th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'			AS "@style",
							COALESCE(BUSINESS_SEGMENT, '')	AS "td"	, '',
							COALESCE(FACILITY_CODE, '')		AS "td"	, '',
							COALESCE(EMP_CT, '')			AS "td"	, ''
					FROM 
					(
						SELECT	BUSINESS_SEGMENT
								, FACILITY_CODE
								, COUNT(*) AS EMP_CT
						FROM dbo.EXM_EMPLOYEE_FEED_110865
						WHERE LOG_ID = @PARM_LOGID
							AND Processed_Status &  32 = 32
						GROUP BY BUSINESS_SEGMENT
								, FACILITY_CODE
								, Processed_Status &  32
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

--END
GO


