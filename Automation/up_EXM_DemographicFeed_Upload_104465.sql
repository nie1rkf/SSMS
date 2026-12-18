USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

	--=======================================================================================================================================================
	-- Author:		Randy Frain
	-- Create date: 05/01/2024
	-- Description:	NEW Stored procedure to process Waynes Farm Demographic Feed
	--=======================================================================================================================================================

CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_104465]
	@PARM_LOGID	INT

AS
BEGIN

	SET NOCOUNT ON;
	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_104465)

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
		, WORK_FAX			VARCHAR(25)
		, WORK_MOBILE		VARCHAR(25)
		, WORK_PAGER		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, SUPERVISOR_ID		VARCHAR(25)
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, CURRENT_START_DATE DATETIME
		, FIRST_START_DATE	DATETIME
		, LAST_WORKED_DATE	DATETIME
		, SHIFT_ESTAB_NUM	VARCHAR(1)
		, SHIFT_ESTAB_ID	VARCHAR(12)
		, SHIFT_ID			VARCHAR(12)
		, GENDER			VARCHAR(6)
		, RACE				VARCHAR(10)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(20)
		, BIRTH_DATE		DATETIME
		, SOCIAL_ID			VARCHAR(25)
		, HOME_PHONE		VARCHAR(25)
		, HOME_MOBILE		VARCHAR(25)
		, HOME_EMAIL		VARCHAR(256)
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
		, WORK_FAX			VARCHAR(25)
		, WORK_MOBILE		VARCHAR(25)
		, WORK_PAGER		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, SUPERVISOR_ID		VARCHAR(25)
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, CURRENT_START_DATE DATETIME
		, FIRST_START_DATE	DATETIME
		, LAST_WORKED_DATE	DATETIME
		, SHIFT_ESTAB_NUM	VARCHAR(1)
		, SHIFT_ESTAB_ID	VARCHAR(12)
		, SHIFT_ID			VARCHAR(12)
		, GENDER			VARCHAR(6)
		, RACE				VARCHAR(10)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(20)
		, BIRTH_DATE		DATETIME
		, SOCIAL_ID			VARCHAR(25)
		, HOME_PHONE		VARCHAR(25)
		, HOME_MOBILE		VARCHAR(25)
		, HOME_EMAIL		VARCHAR(256)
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
		, WORK_FAX			VARCHAR(25)
		, WORK_MOBILE		VARCHAR(25)
		, WORK_PAGER		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, SUPERVISOR_ID		VARCHAR(25)
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, CURRENT_START_DATE DATETIME
		, FIRST_START_DATE	DATETIME
		, LAST_WORKED_DATE	DATETIME
		, SHIFT_ESTAB_NUM	VARCHAR(1)
		, SHIFT_ESTAB_ID	VARCHAR(12)
		, SHIFT_ID			VARCHAR(12)
		, GENDER			VARCHAR(6)
		, RACE				VARCHAR(10)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(20)
		, BIRTH_DATE		DATETIME
		, SOCIAL_ID			VARCHAR(25)
		, HOME_PHONE		VARCHAR(25)
		, HOME_MOBILE		VARCHAR(25)
		, HOME_EMAIL		VARCHAR(256)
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

	SET @VAR_CurrentUser = 'WayneFarms_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '104465'

	--SELECT * FROM dbo.EXM_EMPLOYEE_FEED_104465

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update TRIM and Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
	SET	SECOND_ID				= NULLIF(SECOND_ID,'')
		, LAST_NAME				= NULLIF(LTRIM(RTRIM(UPPER(LAST_NAME))),'')
		, FIRST_NAME			= NULLIF(LTRIM(RTRIM(UPPER(FIRST_NAME))),'')
		, MIDDLE_NAME			= NULLIF(LTRIM(RTRIM(UPPER(MIDDLE_NAME))),'')
		, NICKNAME				= NULLIF(LTRIM(RTRIM(UPPER(NICKNAME))),'')
		, FACILITY_CODE			= NULLIF(FACILITY_CODE,'')
		, FACILITY_NAME			= NULLIF(FACILITY_NAME,'')
		, WORK_ADDRESS			= NULLIF(WORK_ADDRESS,'')
		, WORK_PHONE			= NULLIF(WORK_PHONE,'')
		, WORK_FAX				= NULLIF(WORK_FAX,'')
		, WORK_MOBILE			= NULLIF(WORK_MOBILE,'')
		, WORK_PAGER			= NULLIF(WORK_PAGER,'')
		, WORK_EMAIL			= NULLIF(WORK_EMAIL,'')
		, SUPERVISOR_ID			= NULLIF(SUPERVISOR_ID,'')
		, EMPLOYMENT_STATUS		= NULLIF(EMPLOYMENT_STATUS,'')
		, SENIORITY_DATE		= NULLIF(SENIORITY_DATE, '1899-12-30')
		, FIRST_START_DATE		= NULLIF(FIRST_START_DATE, '1899-12-30')
		, LAST_WORKED_DATE		= NULLIF(LAST_WORKED_DATE, '1899-12-30')
		, [SHIFT]				= NULLIF([SHIFT],'')
		, GENDER				= NULLIF(GENDER,'')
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
		, JOB_CODE				= NULLIF(JOB_CODE,'')
		, JOB					= NULLIF(LTRIM(RTRIM(UPPER(JOB))),'')
	WHERE LOG_ID = @PARM_LOGID

	-- Update HOME_PHONE format
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
	SET HOME_PHONE = '(' + LEFT(HOME_PHONE, 3) + ') ' + SUBSTRING(HOME_PHONE, 4, 3) + '-' + RIGHT(HOME_PHONE, 4)
	WHERE LOG_ID = @PARM_LOGID
		AND HOME_PHONE IS NOT NULL

	-- 128	= Bad or No Birthdate
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
	SET BIRTH_DATE = NULL
		, ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
	WHERE LOG_ID = @PARM_LOGID
		AND (YEAR(CONVERT(DATE, BIRTH_DATE)) <= 1900 OR BIRTH_DATE IS NULL)

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT '2 =	Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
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
	FROM dbo.EXM_EMPLOYEE_FEED_104465 F1
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_104465 F2 ON F2.SECOND_ID = F1.SECOND_ID 
												AND F2.ID > F1.id
	WHERE F1.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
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
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_104465 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(ProcessedStatus, 0) & 142 = 0 -- NOT 2, 4, 8, 128
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)

	--===================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_104465 T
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
	Print 'Match the FACILITY_CODE ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
	SET ORG9_ID = FACILITY_CODE
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(FACILITY_CODE, '') IS NOT NULL 

	-- 32 =	No ORG9_ID
	Print '32 =	No ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 32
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
	FROM dbo.EXM_EMPLOYEE_FEED_104465 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) & 158 = 0 -- 2, 4, 8, 16, 128

	--==============================================================================================================================
	-- END Get EMPLOYEE_ID
	--==============================================================================================================================

	--==============================================================================================================================
	-- Create SUPERVISOR_XID from SUPERVISOR_ID
	--==============================================================================================================================
	UPDATE T1
	SET T1.SUPERVISOR_XID = T.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_104465 T
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_104465 T1 ON T1.SUPERVISOR_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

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
				, WORK_ADDRESS		
				, WORK_PHONE		
				, WORK_FAX			
				, WORK_MOBILE		
				, WORK_PAGER		
				, WORK_EMAIL		
				, SUPERVISOR_XID	AS SUPERVISOR_ID	
				, EMPLOYMENT_STATUS	
				, SENIORITY_DATE	AS CURRENT_START_DATE
				, SENIORITY_DATE	AS FIRST_START_DATE	
				, LAST_WORKED_DATE	
				, '2'		AS SHIFT_ESTAB_NUM
				, ORG2_ID	AS SHIFT_ESTAB_ID
				, [SHIFT]	AS SHIFT_ID	
				, GENDER			
				, RACE				
				, HOME_ADDRESS		
				, HOME_CITY			
				, HOME_STATE_PROV	
				, HOME_ZIP_PC		
				, HOME_COUNTRY
				, BIRTH_DATE
				, SOCIAL_ID			
				, HOME_PHONE		
				, HOME_MOBILE		
				, HOME_EMAIL		
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'			
					+ COALESCE(LAST_NAME,'') + '~'			
					+ COALESCE(FIRST_NAME,'') + '~'	
					+ COALESCE(MIDDLE_NAME,'') + '~'		
					+ COALESCE(NICKNAME,'') + '~'			
					+ COALESCE(ORG9_ID,'') + '~'		
					+ COALESCE(WORK_ADDRESS,'') + '~'		
					+ COALESCE(WORK_PHONE,'') + '~'		
					+ COALESCE(WORK_FAX,'') + '~'			
					+ COALESCE(WORK_MOBILE,'') + '~'		
					+ COALESCE(WORK_PAGER,'') + '~'		
					+ COALESCE(WORK_EMAIL,'') + '~'		
					+ COALESCE(SUPERVISOR_XID,'') + '~'		
					+ COALESCE(EMPLOYMENT_STATUS,'') + '~'	
					+ COALESCE(CONVERT(VARCHAR(10), SENIORITY_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), SENIORITY_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), LAST_WORKED_DATE, 101),'') + '~'	
					+ COALESCE('2','') + '~'		
					+ COALESCE(ORG2_ID,'') + '~'		
					+ COALESCE([SHIFT],'') + '~'		
					+ COALESCE(GENDER,'') + '~'			
					+ COALESCE(RACE,'') + '~'			
					+ COALESCE(HOME_ADDRESS,'') + '~'		
					+ COALESCE(HOME_CITY,'') + '~'			
					+ COALESCE(HOME_STATE_PROV,'') + '~'	
					+ COALESCE(HOME_ZIP_PC,'') + '~'		
					+ COALESCE(HOME_COUNTRY,'') + '~'		
					+ COALESCE(CONVERT(VARCHAR(10), BIRTH_DATE, 101),'') + '~'	
					+ COALESCE(SOCIAL_ID,'') + '~'			
					+ COALESCE(HOME_PHONE,'') + '~'		
					+ COALESCE(HOME_MOBILE,'') + '~'		
					+ COALESCE(HOME_EMAIL,'') AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_104465 
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus, 0) & 158 = 0 -- 2, 4, 8, 16, 128
			AND EMPLOYEE_ID IS NOT NULL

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
				, P.WORK_FAX			
				, P.WORK_MOBILE		
				, P.WORK_PAGER		
				, P.WORK_EMAIL		
				, P.SUPERVISOR_ID		
				, P.EMPLOYMENT_STATUS	
				, P.CURRENT_START_DATE
				, P.FIRST_START_DATE	
				, P.LAST_WORKED_DATE	
				, P.SHIFT_ESTAB_NUM
				, P.SHIFT_ESTAB_ID
				, P.SHIFT_ID	
				, P.GENDER			
				, P.RACE				
				, P.HOME_ADDRESS		
				, P.HOME_CITY			
				, P.HOME_STATE_PROV	
				, P.HOME_ZIP_PC		
				, P.HOME_COUNTRY
				, P.BIRTH_DATE
				, P.SOCIAL_ID			
				, P.HOME_PHONE		
				, P.HOME_MOBILE		
				, P.HOME_EMAIL		
				, COALESCE(P.EMPLOYEE_ID,'') + '~'
					+ COALESCE(P.SECOND_ID,'') + '~'			
					+ COALESCE(P.LAST_NAME,'') + '~'			
					+ COALESCE(P.FIRST_NAME,'') + '~'	
					+ COALESCE(P.MIDDLE_NAME,'') + '~'		
					+ COALESCE(P.NICKNAME,'') + '~'			
					+ COALESCE(P.ORG9_ID,'') + '~'		
					+ COALESCE(P.WORK_ADDRESS,'') + '~'		
					+ COALESCE(P.WORK_PHONE,'') + '~'		
					+ COALESCE(P.WORK_FAX,'') + '~'			
					+ COALESCE(P.WORK_MOBILE,'') + '~'		
					+ COALESCE(P.WORK_PAGER,'') + '~'		
					+ COALESCE(P.WORK_EMAIL,'') + '~'		
					+ COALESCE(P.SUPERVISOR_ID,'') + '~'		
					+ COALESCE(P.EMPLOYMENT_STATUS,'') + '~'	
					+ COALESCE(CONVERT(VARCHAR(10), P.CURRENT_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.FIRST_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.LAST_WORKED_DATE, 101),'') + '~'	
					+ COALESCE(P.SHIFT_ESTAB_NUM,'') + '~'		
					+ COALESCE(P.SHIFT_ESTAB_ID,'') + '~'		
					+ COALESCE(P.SHIFT_ID,'') + '~'		
					+ COALESCE(P.GENDER,'') + '~'			
					+ COALESCE(P.RACE,'') + '~'			
					+ COALESCE(P.HOME_ADDRESS,'') + '~'		
					+ COALESCE(P.HOME_CITY,'') + '~'			
					+ COALESCE(P.HOME_STATE_PROV,'') + '~'	
					+ COALESCE(P.HOME_ZIP_PC,'') + '~'		
					+ COALESCE(P.HOME_COUNTRY,'') + '~'		
					+ COALESCE(CONVERT(VARCHAR(10), P.BIRTH_DATE, 101),'') + '~'	
					+ COALESCE(P.SOCIAL_ID,'') + '~'			
					+ COALESCE(P.HOME_PHONE,'') + '~'		
					+ COALESCE(P.HOME_MOBILE,'') + '~'		
					+ COALESCE(P.HOME_EMAIL,'') AS CompSTR
		FROM dbo.PERSONNEL P
			INNER JOIN dbo.EXM_EMPLOYEE_FEED_104465 T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
		WHERE P.ORG2_ID = @VAR_ORG2_ID

	--	SELECT * FROM #TMP_EXISTING_PERSONNEL where employee_id = '14263596'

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
		, P.WORK_FAX			= U.WORK_FAX			
		, P.WORK_MOBILE			= U.WORK_MOBILE		
		, P.WORK_PAGER			= U.WORK_PAGER		
		, P.WORK_EMAIL			= U.WORK_EMAIL		
		, P.SUPERVISOR_ID		= U.SUPERVISOR_ID		
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.FIRST_START_DATE	= U.FIRST_START_DATE	
		, P.LAST_WORKED_DATE	= U.LAST_WORKED_DATE	
		, P.SHIFT_ESTAB_NUM		= U.SHIFT_ESTAB_NUM	
		, P.SHIFT_ESTAB_ID		= U.SHIFT_ESTAB_ID	
		, P.SHIFT_ID			= U.SHIFT_ID			
		, P.GENDER				= U.GENDER			
		, P.RACE				= U.RACE				
		, P.HOME_ADDRESS		= U.HOME_ADDRESS		
		, P.HOME_CITY			= U.HOME_CITY			
		, P.HOME_STATE_PROV		= U.HOME_STATE_PROV	
		, P.HOME_ZIP_PC			= U.HOME_ZIP_PC		
		, P.HOME_COUNTRY		= U.HOME_COUNTRY		
		, P.BIRTH_DATE			= U.BIRTH_DATE		
		, P.SOCIAL_ID			= U.SOCIAL_ID			
		, P.HOME_PHONE			= U.HOME_PHONE		
		, P.HOME_MOBILE			= U.HOME_MOBILE		
		, P.HOME_EMAIL			= U.HOME_EMAIL	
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
		, T.ProcessedStatus = 0 
	FROM dbo.EXM_EMPLOYEE_FEED_104465 T
		INNER JOIN #TMP_UPDATE_PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.ProcessedDate IS NULL
		AND T.ProcessedStatus IS NULL
	--=======================================================================================================================================================
	-- END Prepare to update Personnel records
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================
	-- Personnel Creation
	PRINT 'Start Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME			
									, WORK_ADDRESS, WORK_PHONE, WORK_FAX, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID
									, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE	
									, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, RACE
									, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY		
									, BIRTH_DATE, SOCIAL_ID, HOME_PHONE, HOME_MOBILE, HOME_EMAIL, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, SECOND_ID			
				, LAST_NAME			
				, FIRST_NAME		
				, MIDDLE_NAME		
				, NICKNAME			
				, WORK_ADDRESS		
				, WORK_PHONE		
				, WORK_FAX			
				, WORK_MOBILE		
				, WORK_PAGER		
				, WORK_EMAIL		
				, SUPERVISOR_XID AS SUPERVISOR_ID		
				, EMPLOYMENT_STATUS	
				, SENIORITY_DATE AS CURRENT_START_DATE
				, SENIORITY_DATE AS FIRST_START_DATE	
				, LAST_WORKED_DATE	
				, '2' AS SHIFT_ESTAB_NUM	
				, ORG2_ID AS SHIFT_ESTAB_ID	
				, [SHIFT] AS SHIFT_ID			
				, GENDER			
				, RACE				
				, HOME_ADDRESS		
				, HOME_CITY			
				, HOME_STATE_PROV	
				, HOME_ZIP_PC		
				, HOME_COUNTRY		
				, BIRTH_DATE		
				, SOCIAL_ID			
				, HOME_PHONE		
				, HOME_MOBILE		
				, HOME_EMAIL		
				, '9'			AS ESTAB_NUM
				, 'Employee'	AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID	AS ORG1_ID			
				, ORG2_ID			
				, ORG9_ID			
		FROM dbo.EXM_EMPLOYEE_FEED_104465
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(ProcessedStatus, 0) & 190 = 0 -- Don't include error codes 2, 4, 8, 16, 32, 128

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

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME			
									, WORK_ADDRESS, WORK_PHONE, WORK_FAX, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID
									, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE	
									, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, RACE
									, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY		
									, BIRTH_DATE, SOCIAL_ID, HOME_PHONE, HOME_MOBILE, HOME_EMAIL, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME			
					, WORK_ADDRESS, WORK_PHONE, WORK_FAX, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID
					, EMPLOYMENT_STATUS, CURRENT_START_DATE, FIRST_START_DATE, LAST_WORKED_DATE	
					, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, RACE
					, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY		
					, BIRTH_DATE, SOCIAL_ID, HOME_PHONE, HOME_MOBILE, HOME_EMAIL, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	
		-- 4 = New Employee added to Personnel Table
		PRINT 'Start 64 = New Employee added to Personnel Table ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE T
		SET T.ProcessedDate = GETDATE()
			, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
			, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_104465  T
			INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
		WHERE LOG_ID = @PARM_LOGID 
			AND T.EMPLOYEE_ID IS NULL
	END
	--=======================================================================================================================================================
	-- END Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================

	-- Update EMPLOYMENT_STATUS	= 'NLE' if they are not it the FEED table
	PRINT 'Update EMPLOYMENT_STATUS	= NLE if they are not it the FEED table: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_104465 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND COALESCE(T.ProcessedStatus, 0) & 64 <> 64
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
				, LEFT(DEPARTMENT, 50) AS DEPARTMENT
				, LEFT(JOB, 50) AS JOB
		FROM dbo.EXM_EMPLOYEE_FEED_104465
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus & 62, 0) = 0 -- Don't include error codes 2, 4, 8, 16, 32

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
				and p.EMPLOYEE_ID is null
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

	PRINT 'Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_104465
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = 0
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND ProcessedStatus IS NULL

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

	SET @Output_Name = 'WayneFarmsDemoErrors'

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
					FROM dbo.EXM_EMPLOYEE_FEED_104465
					WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 30 > 0)
	BEGIN
		SELECT	@EmailSubject		= EmailSubject
			--	, @EmailTO = 'randy.frain@examinetics.com'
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

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_LOG_104465 WHERE ID = @PARM_LOGID)

		SET @tableHTML =
			N'<H1>Wayne Farms Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by Wayne Farms demographic update.</H4>'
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
								, CASE WHEN ProcessedStatus & 2 = 2		THEN 'Conflicting or BAD SecondID.'		ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 4 = 4	THEN 'Duplicate record in file.'		ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 8 = 8	THEN 'Reject if LAST_NAME or FIRST_NAME is missing.' ELSE ' ' END
									+ CASE WHEN ProcessedStatus & 16 = 16	THEN 'Duplicate SECOND_ID in Personnel table.'		ELSE ' ' END AS ProcessedStatus
						FROM dbo.EXM_EMPLOYEE_FEED_104465
						WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 30 > 0
					) TY
						ORDER BY LAST_NAME
								, FIRST_NAME
								, SECOND_ID
								, EMPLOYEE_ID
						FOR XML PATH('tr'), TYPE ) AS NVARCHAR(MAX))
			+ N'</table>'
			+ N'<i>' + CONVERT(VARCHAR(128), 
							(	SELECT count(*) 
								FROM dbo.EXM_EMPLOYEE_FEED_104465
								WHERE LOG_ID = @PARM_LOGID
									AND ProcessedStatus & 30 > 0)) 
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
					FROM dbo.EXM_EMPLOYEE_FEED_104465
					WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus & 32 > 0)
	BEGIN
		PRINT 'Emailing Wayne Farms Missing Facilities ' + CONVERT(VARCHAR(27), GETDATE())
		DECLARE @ReportCount INT
		SET @ReportCount = (SELECT COUNT(DISTINCT FACILITY_CODE) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_104465
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus &  32 = 32)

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
			N'<H1><u>Wayne Farms Demographic Update Errors</u></H1>'
			+ N'<H4>The following Facility(s) are not in Navision from Wayne Farms Demographic update.<br>'
			+ N'<H4>File Name ' + @FileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th><b>Facility Code</b></th>'
			+ N'<th><b>Facility Name</b></th>'
			+ N'<th><b>Employee CT</b></th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'		AS "@style",
							COALESCE(FACILITY_CODE, '')	AS "td"	, '',
							COALESCE(FACILITY_NAME, '')	AS "td"	, '',
							COALESCE(EMP_CT, '')		AS "td"	, ''
					FROM 
					(
						SELECT	FACILITY_NAME
								, FACILITY_CODE
								, COUNT(*) AS EMP_CT
						FROM dbo.EXM_EMPLOYEE_FEED_104465
						WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus &  32 = 32
						GROUP BY FACILITY_NAME
								, FACILITY_CODE
								, WORK_ADDRESS
					) T	
					ORDER BY FACILITY_NAME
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
