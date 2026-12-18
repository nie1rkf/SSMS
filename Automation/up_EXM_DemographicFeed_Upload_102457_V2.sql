USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================================================================
-- Author:	Randy Frain
-- Create date: 10/8/2021
-- Description:	Create a new version of stored procedure to process BNSF Demographic Feed
-- =============================================================================================

create PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_102457_V2]
	@LOG_ID	INT
AS

BEGIN


	SET NOCOUNT ON;

	--DECLARE @LOG_ID	INT
	--SET @LOG_ID = 426

	-- =============================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Duplicates in the file
	-- 4		= Duplicate in Database
	-- 8		= SECOND_ID was not provided
	-- 16		= Wrong LEN SECOND_ID
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table	
	-- 128		= See if a Clearance test has already been inserted
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================================================================

	DECLARE	@VAR_CurrentUser	VARCHAR(20)	-- MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1_ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID

	SET @VAR_CurrentUser = 'BNSF_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '102457'

	IF OBJECT_ID('tempdb..#TMP_EMPLOYEES') IS NOT NULL
		DROP TABLE #TMP_EMPLOYEES

	CREATE TABLE #TMP_EMPLOYEES
	(
		EMPLOYEE_ID	VARCHAR(25)
		, SECOND_ID	VARCHAR(25)
	)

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
		, BIRTH_DATE		DATETIME
		, GENDER			VARCHAR(6)
		, CURRENT_START_DATE DATETIME
		, FIRST_START_DATE	DATETIME
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(10)
		, HOME_PHONE		VARCHAR(25)
		, HOME_MOBILE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, WORK_PHONE		VARCHAR(25)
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
		, BIRTH_DATE		DATETIME
		, GENDER			VARCHAR(6)
		, CURRENT_START_DATE DATETIME
		, FIRST_START_DATE	DATETIME
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(10)
		, HOME_MOBILE		VARCHAR(25)
		, HOME_PHONE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, WORK_PHONE		VARCHAR(25)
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
		, BIRTH_DATE		DATETIME
		, GENDER			VARCHAR(6)
		, CURRENT_START_DATE DATETIME
		, FIRST_START_DATE	DATETIME
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(10)
		, HOME_PHONE		VARCHAR(25)
		, HOME_MOBILE		VARCHAR(25)
		, WORK_EMAIL		VARCHAR(256)
		, WORK_PHONE		VARCHAR(25)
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

	--==============================================================================================================================
	-- Create temp table with current employees
	--==============================================================================================================================
	INSERT INTO #TMP_EMPLOYEES
		SELECT	EMPLOYEE_ID
				, RIGHT(REPLICATE('0', 7) + COALESCE(SECOND_ID, ''), 7) AS SECOND_ID
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	CREATE INDEX tmp_ix0 on #TMP_EMPLOYEES (EMPLOYEE_ID, SECOND_ID)

	--SELECT * FROM #TMP_EMPLOYEES

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update TRIM and Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	SECOND_ID				= NULLIF(LTRIM(RTRIM(RIGHT(REPLICATE('0', 7) + SECOND_ID, 7))),'')
		, LAST_NAME				= NULLIF(LTRIM(RTRIM(UPPER(LAST_NAME))),'')
		, FIRST_NAME			= NULLIF(LTRIM(RTRIM(UPPER(FIRST_NAME))),'')
		, MIDDLE_NAME			= NULLIF(LTRIM(RTRIM(UPPER(MIDDLE_NAME))),'')
		, NICKNAME				= NULLIF(LTRIM(RTRIM(UPPER(NICKNAME))),'')
		, GENDER				= CASE WHEN GENDER = 'F' THEN 'Female' ELSE 'Male' END
		, EMPLOYMENT_STATUS		= CASE WHEN EMPLOYMENT_STATUS = 'A' THEN 'Active' ELSE 'NLE' END
		, LAST_WORK_DATE		= CASE WHEN LAST_WORK_DATE IN ('1899-12-30', '1900-01-01') THEN NULL ELSE LAST_WORK_DATE END
		, HOME_ADDRESS			= NULLIF(LTRIM(RTRIM(UPPER(HOME_ADDRESS))),'')
		, HOME_ADDRESS2			= NULLIF(LTRIM(RTRIM(UPPER(HOME_ADDRESS2))),'')
		, HOME_CITY				= NULLIF(LTRIM(RTRIM(UPPER(HOME_CITY))),'')
		, HOME_STATE_PROV		= NULLIF(LTRIM(RTRIM(UPPER(HOME_STATE_PROV))),'')
		, HOME_ZIP_PC			= CASE WHEN LEN(HOME_ZIP_PC) = 9 THEN SUBSTRING(HOME_ZIP_PC, 1, 5) + '-' + SUBSTRING(HOME_ZIP_PC, 6, 4) ELSE NULLIF(LTRIM(RTRIM(HOME_ZIP_PC)),'') END
		, HOME_COUNTRY			= CASE HOME_COUNTRY
									WHEN 'CAN' THEN 'CA'
									WHEN 'MEX' THEN 'MX'
									WHEN 'USA' THEN 'US'
									ELSE HOME_COUNTRY END
		, HOME_PHONE			= NULLIF(LTRIM(RTRIM(HOME_PHONE)),'')
		, HOME_MOBILE			= NULLIF(LTRIM(RTRIM(HOME_MOBILE)),'')
		, WORK_EMAIL			= NULLIF(LTRIM(RTRIM(UPPER(WORK_EMAIL))),'')
		, WORK_PHONE			= NULLIF(LTRIM(RTRIM(WORK_PHONE)),'')
		, DEPARTMENT			= NULLIF(LTRIM(RTRIM(UPPER(DEPARTMENT))),'')
		, DEPARTMENT_CODE		= NULLIF(LTRIM(RTRIM(DEPARTMENT_CODE)),'')
		, JOB					= NULLIF(LTRIM(RTRIM(UPPER(JOB))),'')
		, JOB_CODE				= NULLIF(LTRIM(RTRIM(JOB_CODE)),'')
		, Qual1					= CASE WHEN NULLIF(Qual1, '')	IS NULL THEN NULL ELSE Qual1 END 		
		, Qual2					= CASE WHEN NULLIF(Qual2, '')	IS NULL THEN NULL ELSE Qual2 END
		, Qual3					= CASE WHEN NULLIF(Qual3, '')	IS NULL THEN NULL ELSE Qual3 END
		, Qual4					= CASE WHEN NULLIF(Qual4, '')	IS NULL THEN NULL ELSE Qual4 END
		, Qual5					= CASE WHEN NULLIF(Qual5, '')	IS NULL THEN NULL ELSE Qual5 END
		, Qual6					= CASE WHEN NULLIF(Qual6, '')	IS NULL THEN NULL ELSE Qual6 END
		, Qual7					= CASE WHEN NULLIF(Qual7, '')	IS NULL THEN NULL ELSE Qual7 END
		, Qual8					= CASE WHEN NULLIF(Qual8, '')	IS NULL THEN NULL ELSE Qual8 END
		, Qual9					= CASE WHEN NULLIF(Qual9, '')	IS NULL THEN NULL ELSE Qual9 END
		, Qual10				= CASE WHEN NULLIF(Qual10, '')	IS NULL THEN NULL ELSE Qual10 END
		, Qual11				= CASE WHEN NULLIF(Qual11, '')	IS NULL THEN NULL ELSE Qual11 END
		, Qual12				= CASE WHEN NULLIF(Qual12, '')	IS NULL THEN NULL ELSE Qual12 END
		, Qual13				= CASE WHEN NULLIF(Qual13, '')	IS NULL THEN NULL ELSE Qual13 END
		, Qual14				= CASE WHEN NULLIF(Qual14, '')	IS NULL THEN NULL ELSE Qual14 END
		, Qual15				= CASE WHEN NULLIF(Qual15, '')	IS NULL THEN NULL ELSE Qual15 END
		, Qual16				= CASE WHEN NULLIF(Qual16, '')	IS NULL THEN NULL ELSE Qual16 END
		, Qual17				= CASE WHEN NULLIF(Qual17, '')	IS NULL THEN NULL ELSE Qual17 END
		, Qual18				= CASE WHEN NULLIF(Qual18, '')	IS NULL THEN NULL ELSE Qual18 END
		, Qual19				= CASE WHEN NULLIF(Qual19, '')	IS NULL THEN NULL ELSE Qual19 END
		, Qual20				= CASE WHEN NULLIF(Qual20, '')	IS NULL THEN NULL ELSE Qual20 END
		, Qual1StartDate		= CASE WHEN Qual1StartDate	= '1899-12-30'	THEN NULL ELSE Qual1StartDate	END
		, Qual1EndDate			= CASE WHEN Qual1EndDate	= '1899-12-30'	THEN NULL ELSE Qual1EndDate		END
		, Qual2StartDate		= CASE WHEN Qual2StartDate	= '1899-12-30'	THEN NULL ELSE Qual2StartDate	END
		, Qual2EndDate			= CASE WHEN Qual2EndDate	= '1899-12-30'	THEN NULL ELSE Qual2EndDate		END
		, Qual3StartDate		= CASE WHEN Qual3StartDate	= '1899-12-30'	THEN NULL ELSE Qual3StartDate	END
		, Qual3EndDate			= CASE WHEN Qual3EndDate	= '1899-12-30'	THEN NULL ELSE Qual3EndDate		END
		, Qual4StartDate		= CASE WHEN Qual4StartDate	= '1899-12-30'	THEN NULL ELSE Qual4StartDate	END
		, Qual4EndDate			= CASE WHEN Qual4EndDate	= '1899-12-30'	THEN NULL ELSE Qual4EndDate		END
		, Qual5StartDate		= CASE WHEN Qual5StartDate	= '1899-12-30'	THEN NULL ELSE Qual5StartDate	END
		, Qual5EndDate			= CASE WHEN Qual5EndDate	= '1899-12-30'	THEN NULL ELSE Qual5EndDate		END
		, Qual6StartDate		= CASE WHEN Qual6StartDate	= '1899-12-30'	THEN NULL ELSE Qual6StartDate	END
		, Qual6EndDate			= CASE WHEN Qual6EndDate	= '1899-12-30'	THEN NULL ELSE Qual6EndDate		END
		, Qual7StartDate		= CASE WHEN Qual7StartDate	= '1899-12-30'	THEN NULL ELSE Qual7StartDate	END
		, Qual7EndDate			= CASE WHEN Qual7EndDate	= '1899-12-30'	THEN NULL ELSE Qual7EndDate		END
		, Qual8StartDate		= CASE WHEN Qual8StartDate	= '1899-12-30'	THEN NULL ELSE Qual8StartDate	END
		, Qual8EndDate			= CASE WHEN Qual8EndDate	= '1899-12-30'	THEN NULL ELSE Qual8EndDate		END
		, Qual9StartDate		= CASE WHEN Qual9StartDate	= '1899-12-30'	THEN NULL ELSE Qual9StartDate	END
		, Qual9EndDate			= CASE WHEN Qual9EndDate	= '1899-12-30'	THEN NULL ELSE Qual9EndDate		END
		, Qual10StartDate		= CASE WHEN Qual10StartDate	= '1899-12-30'	THEN NULL ELSE Qual10StartDate	END
		, Qual10EndDate			= CASE WHEN Qual10EndDate	= '1899-12-30'	THEN NULL ELSE Qual10EndDate	END
		, Qual11StartDate		= CASE WHEN Qual11StartDate	= '1899-12-30'	THEN NULL ELSE Qual11StartDate	END
		, Qual11EndDate			= CASE WHEN Qual11EndDate	= '1899-12-30'	THEN NULL ELSE Qual11EndDate	END
		, Qual12StartDate		= CASE WHEN Qual12StartDate	= '1899-12-30'	THEN NULL ELSE Qual12StartDate	END
		, Qual12EndDate			= CASE WHEN Qual12EndDate	= '1899-12-30'	THEN NULL ELSE Qual12EndDate	END
		, Qual13StartDate		= CASE WHEN Qual13StartDate	= '1899-12-30'	THEN NULL ELSE Qual13StartDate	END
		, Qual13EndDate			= CASE WHEN Qual13EndDate	= '1899-12-30'	THEN NULL ELSE Qual13EndDate	END
		, Qual14StartDate		= CASE WHEN Qual14StartDate	= '1899-12-30'	THEN NULL ELSE Qual14StartDate	END
		, Qual14EndDate			= CASE WHEN Qual14EndDate	= '1899-12-30'	THEN NULL ELSE Qual14EndDate	END
		, Qual15StartDate		= CASE WHEN Qual15StartDate	= '1899-12-30'	THEN NULL ELSE Qual15StartDate	END
		, Qual15EndDate			= CASE WHEN Qual15EndDate	= '1899-12-30'	THEN NULL ELSE Qual15EndDate	END
		, Qual16StartDate		= CASE WHEN Qual16StartDate	= '1899-12-30'	THEN NULL ELSE Qual16StartDate	END
		, Qual16EndDate			= CASE WHEN Qual16EndDate	= '1899-12-30'	THEN NULL ELSE Qual16EndDate	END
		, Qual17StartDate		= CASE WHEN Qual17StartDate	= '1899-12-30'	THEN NULL ELSE Qual17StartDate	END
		, Qual17EndDate			= CASE WHEN Qual17EndDate	= '1899-12-30'	THEN NULL ELSE Qual17EndDate	END
		, Qual18StartDate		= CASE WHEN Qual18StartDate	= '1899-12-30'	THEN NULL ELSE Qual18StartDate	END
		, Qual18EndDate			= CASE WHEN Qual18EndDate	= '1899-12-30'	THEN NULL ELSE Qual18EndDate	END
		, Qual19StartDate		= CASE WHEN Qual19StartDate	= '1899-12-30'	THEN NULL ELSE Qual19StartDate	END
		, Qual19EndDate			= CASE WHEN Qual19EndDate	= '1899-12-30'	THEN NULL ELSE Qual19EndDate	END
		, Qual20StartDate		= CASE WHEN Qual20StartDate	= '1899-12-30'	THEN NULL ELSE Qual20StartDate	END
		, Qual20EndDate			= CASE WHEN Qual20EndDate	= '1899-12-30'	THEN NULL ELSE Qual20EndDate	END
	WHERE LOG_ID = @LOG_ID

	--==============================================================================================================================
	-- END Fix any formatting issues
	--==============================================================================================================================

	--===========================================================================================================================================
	-- Update PERSONNEL SECOND_ID to what came in the feed based on the criteria set below
	--===========================================================================================================================================
	Print 'Update PERSONNEL SECOND_ID to what came in the feed based on the criteria set below ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE P
	SET P.SECOND_ID = T.SECOND_ID
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102457 T ON P.ORG2_ID = T.ORG2_ID
												AND P.LAST_NAME = T.LAST_NAME
												AND P.FIRST_NAME = T.FIRST_NAME
												AND P.BIRTH_DATE = T.BIRTH_DATE
												AND P.GENDER = T.GENDER
												AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
	WHERE T.LOG_ID = @LOG_ID
		AND P.ORG2_ID = @VAR_ORG2_ID
	--==============================================================================================================================
	-- Check for errors
	--==============================================================================================================================
	-- 2 = Duplicate in File
	PRINT 'Duplicates in the file '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.Processed_Date = GETDATE()
		, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 2
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN
			(
				SELECT	SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_102457
				WHERE LOG_ID = @LOG_ID
				GROUP BY SECOND_ID
				HAVING COUNT(SECOND_ID) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @LOG_ID
		AND T.Processed_Date IS NULL 
		AND T.Processed_Status IS NULL

	-- 4 = Duplicate in Database
	PRINT 'Duplicates in our Database '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.Processed_Date = GETDATE()
		, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN
			(
				SELECT	F.SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_102457 F
					INNER JOIN #TMP_EMPLOYEES P ON P.SECOND_ID = F.SECOND_ID
				WHERE LOG_ID = @LOG_ID
				GROUP BY F.SECOND_ID
				HAVING COUNT(F.SECOND_ID) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @LOG_ID
		AND T.Processed_Date IS NULL 
		AND T.Processed_Status IS NULL

	-- 8 = SECOND_ID was not provided
	PRINT 'BAD SECOND_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE	dbo.EXM_EMPLOYEE_FEED_102457
	SET	Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 8
	FROM dbo.EXM_EMPLOYEE_FEED_102457
	WHERE LOG_ID = @LOG_ID
		AND NULLIF(REPLACE(SECOND_ID, 0, ''), '') IS NULL 
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL

	--	16 = Wrong LEN SECOND_ID
	PRINT 'Wrong LEN on Second_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	Processed_Date = GETDATE()
		, Processed_status = COALESCE(Processed_Status, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_102457
	WHERE LOG_ID = @LOG_ID
		AND LEN(SECOND_ID) <> 7 
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL
	--==============================================================================================================================
	-- END Check for errors
	--==============================================================================================================================
	--==============================================================================================================================
	-- Get ORG9_ID
	--==========================================================================================================================
	Print 'Match the ClientCodes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORG9_ID = C1.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102457_WorkGroups C1 ON C1.CLIENT_CODE = T.CLIENT_CODE
	WHERE T.LOG_ID = @LOG_ID

	-- 32 =	No ORG9_ID
	Print '32 =	No ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 32
	WHERE LOG_ID = @LOG_ID
		AND NULLIF(ORG9_ID, '') IS NULL
	--==========================================================================================================================
	-- END Get ORG9_ID
	--==========================================================================================================================

	--==============================================================================================================================
	-- Get EMPLOYEE_ID
	--==============================================================================================================================
	PRINT 'Find EMPLOYEE_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN #TMP_EMPLOYEES P ON P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @LOG_ID
		AND (COALESCE(T.Processed_Status, 0) = 0
			OR COALESCE(T.Processed_Status, 0) & 32 = 32)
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
				, BIRTH_DATE
				, GENDER
				, CURRENT_START_DATE
				, FIRST_START_DATE
				, EMPLOYMENT_STATUS
				, COALESCE(HOME_ADDRESS, '') + COALESCE(' ' + HOME_ADDRESS2, '') AS HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_COUNTRY
				, HOME_PHONE
				, HOME_MOBILE
				, WORK_EMAIL
				, WORK_PHONE
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), BIRTH_DATE, 101),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), CURRENT_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), FIRST_START_DATE, 101),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + COALESCE(UPPER(LTRIM(RTRIM(' ' + HOME_ADDRESS2))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_COUNTRY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_MOBILE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_PHONE))),'')
					AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_102457 
		WHERE LOG_ID = @LOG_ID
			AND COALESCE(Processed_Status & 30, 0) = 0

	--SELECT * FROM #TMP_UPDATE_PERSONNEL order by HOME_ZIP_PC where employee_id = '14263596'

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
				, P.BIRTH_DATE
				, P.GENDER
				, P.CURRENT_START_DATE
				, P.FIRST_START_DATE
				, P.EMPLOYMENT_STATUS
				, P.HOME_ADDRESS
				, P.HOME_CITY
				, P.HOME_STATE_PROV
				, P.HOME_ZIP_PC
				, P.HOME_COUNTRY
				, P.HOME_PHONE
				, P.HOME_MOBILE
				, P.WORK_EMAIL
				, P.WORK_PHONE
				, COALESCE(P.EMPLOYEE_ID,'') + '~'
					+ COALESCE(P.SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.BIRTH_DATE, 101),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.CURRENT_START_DATE, 101),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(10), P.FIRST_START_DATE, 101),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_COUNTRY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_MOBILE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.WORK_EMAIL))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.WORK_PHONE))),'')
					AS CompSTR
		FROM dbo.PERSONNEL P
			INNER JOIN #TMP_EMPLOYEES E ON E.EMPLOYEE_ID = P.EMPLOYEE_ID
			INNER JOIN dbo.EXM_EMPLOYEE_FEED_102457 T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @LOG_ID

	--	SELECT * FROM #TMP_EXISTING_PERSONNEL where employee_id = '14263596'

	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.NICKNAME			= U.NICKNAME
		, P.ORG9_ID				= U.ORG9_ID
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.GENDER				= U.GENDER
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.HOME_ADDRESS		= U.HOME_ADDRESS
		, P.HOME_CITY			= U.HOME_CITY
		, P.HOME_STATE_PROV		= U.HOME_STATE_PROV
		, P.HOME_ZIP_PC			= U.HOME_ZIP_PC
		, P.HOME_COUNTRY		= U.HOME_COUNTRY
		, P.HOME_PHONE			= U.HOME_PHONE
		, P.HOME_MOBILE			= U.HOME_MOBILE
		, P.WORK_EMAIL			= U.WORK_EMAIL
		, P.WORK_PHONE			= U.WORK_PHONE
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID
	--==============================================================================================================================

	--==============================================================================================================================
	PRINT 'Update Processed Status for updated employees' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.Processed_Date = GETDATE()
		, T.Processed_Status = 0 
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN #TMP_UPDATE_PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @LOG_ID
		AND T.Processed_Date IS NULL
		AND T.Processed_Status IS NULL
	--=======================================================================================================================================================
	-- END Prepare to update Personnel records
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================
	-- Personnel Creation
	PRINT 'Start Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER, CURRENT_START_DATE, FIRST_START_DATE, EMPLOYMENT_STATUS	
			, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, HOME_MOBILE, WORK_EMAIL, WORK_PHONE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser		AS MOD_USR_NAME
				, GETDATE()				AS MOD_DATE_TIME
				, SECOND_ID				AS SECOND_ID
				, LAST_NAME				AS LAST_NAME			
				, FIRST_NAME			AS FIRST_NAME		
				, MIDDLE_NAME			AS MIDDLE_NAME		
				, NICKNAME				AS NICKNAME			
				, BIRTH_DATE			AS BIRTH_DATE		
				, GENDER				AS GENDER			
				, CURRENT_START_DATE	AS CURRENT_START_DATE
				, FIRST_START_DATE		AS FIRST_START_DATE	
				, EMPLOYMENT_STATUS		AS EMPLOYMENT_STATUS	
				, COALESCE(HOME_ADDRESS, '') + COALESCE(' ' + HOME_ADDRESS2, '') AS HOME_ADDRESS		
				, HOME_CITY				AS HOME_CITY			
				, HOME_STATE_PROV		AS HOME_STATE_PROV	
				, HOME_ZIP_PC			AS HOME_ZIP_PC		
				, HOME_COUNTRY			AS HOME_COUNTRY		
				, HOME_MOBILE			AS HOME_MOBILE		
				, HOME_PHONE			AS HOME_PHONE		
				, WORK_EMAIL			AS WORK_EMAIL		
				, WORK_PHONE			AS WORK_PHONE		
				, '9'					AS ESTAB_NUM
				, 'Employee'			AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID			AS ORG1_ID
				, ORG2_ID				AS ORG2_ID
				, ORG9_ID				AS ORG9_ID	
		FROM dbo.EXM_EMPLOYEE_FEED_102457
		WHERE LOG_ID = @LOG_ID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processed_Status, 0) & 30 = 0 -- Don't include error codes 2, 4, 8, 16
			AND EMPLOYMENT_STATUS = 'Active'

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
			(MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER, CURRENT_START_DATE, FIRST_START_DATE, EMPLOYMENT_STATUS	
			, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, HOME_MOBILE, WORK_EMAIL, WORK_PHONE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER, CURRENT_START_DATE, FIRST_START_DATE, EMPLOYMENT_STATUS	
					, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, HOME_MOBILE, WORK_EMAIL, WORK_PHONE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	
		-- 4 = New Employee added to Personnel Table
		PRINT 'Start 64 = New Employee added to Personnel Table ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE T
		SET T.Processed_Date = GETDATE()
			, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 64
			, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_102457  T
			INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
		WHERE LOG_ID = @LOG_ID 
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
				, DEPARTMENT AS DEPARTMENT
				, JOB		AS JOB
		FROM dbo.EXM_EMPLOYEE_FEED_102457
		WHERE LOG_ID = @LOG_ID
			AND COALESCE(Processed_Status & 30, 0) = 0
			AND EMPLOYMENT_STATUS = 'Active'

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
							INNER JOIN #TMP_FEED_DEPT_JOB B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
						GROUP BY A.EMPLOYEE_ID
					) LD ON LD.EMPLOYEE_ID = PT.EMPLOYEE_ID
							AND LD.FROM_DATE = PT.FROM_DATE
		WHERE COALESCE(PT.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))

		--SELECT * FROM #TMP_DEPARTMENT WHERE EMPLOYEE_ID = '17547671'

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
	--PRINT 'Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new job: ' + CONVERT(VARCHAR(27), GETDATE())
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
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = '102457'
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
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET Processed_Date = GETDATE()
		, Processed_Status = 0
	WHERE LOG_ID = @LOG_ID
		AND Processed_Date IS NULL
		AND Processed_Status IS NULL

	--===========================================================================================================================================
	-- CLEARANCES
	--===========================================================================================================================================
	-- See if test has already been inserted
	UPDATE	T
	SET T.Processed_Date = GETDATE()	
		, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 128
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = T.EMPLOYEE_ID
									AND C.Test_Date = T.FIRST_START_DATE
									AND C.Test_Time = '1900-01-01 00:00:00.000'
									AND C.Review_Category_ID = 2
	WHERE COALESCE(T.Processed_Status, 0) & 64 = 64
		AND T.LOG_ID = @LOG_ID

	-- Start process to insert new Clearance records
	INSERT INTO #TMP_NEW_CLEARANCES
			([Employee_ID], [Test_Date], [Test_Time], [Review_Category_ID], [Mod_Usr_Name], [Mod_Date_Time]
			, [Org1_ID], [Org2_ID], [Protocol_ID], [Target_Minimum_Level_ID], [Level_ID]				
			, [Status], [Date_Initialized], [Date_Completed], [Office_Use_Comments], [Export_Flag])
		SELECT	X.EMPLOYEE_ID		AS EMPLOYEE_ID
				, X.FIRST_START_DATE	AS Test_Date
				, '1900-01-01 00:00:00.000' AS Test_Time
				, 2				AS Review_Category_ID
				, @VAR_CurrentUser AS Mod_Usr_Name
				, GETDATE()		AS Mod_Date_Time
				, @VAR_ORG1_ID	AS Org1_ID
				, @VAR_ORG2_ID	AS Org2_ID
				, 21			AS Protocol_ID
				, 5				AS Target_Minimum_Level_ID
				, 5				AS Level_ID
				, 'COMPL'		AS [Status]
				, X.FIRST_START_DATE	AS Date_Initialized
				, X.FIRST_START_DATE	AS Date_Completed
				, ''			AS Office_Use_Comments
				, 1				AS Export_Flag
		FROM dbo.EXM_EMPLOYEE_FEED_102457 X
		WHERE X.LOG_ID = @LOG_ID
			AND COALESCE(X.Processed_Status, 0) & 64 = 64
			AND COALESCE(X.Processed_Status, 0) & 128 <> 128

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

	-- End Batch Creation
	--=======================================================================================================================================================
	-- Insert Clearance tests into EXM_Clearance and EXM_MedicalReviewFindings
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

		--=======================================================================================================================================================
		-- Update necessary WORKFLOW tables to completed the entity
		--=======================================================================================================================================================
		UPDATE Q
		SET Q.AssignmentApproved = 'Yes'
			, Q.OwnerUserAccountID = (SELECT ID FROM dbo.EXMFLW_UserAccounts WHERE SAMAccountName = 'DCPMgmtTeam')
		FROM dbo.EXMFLW_Entities E 
			INNER JOIN dbo.EXMFLW_EntityQueues Q ON Q.EntityID = E.ID
		WHERE E.Batch_ID = @VAR_BatchID

		INSERT INTO EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, CreatedDateTime, CreatedName, Notes_Comments ) 
			SELECT	DISTINCT E.ID				AS EntityID
					, NEW.FSID					AS CurrentFlowStateID
					, ESH.CurrentFlowStateID	AS PreviousFlowStateID
					, GETDATE()					AS CreatedDateTime
					, 'BSNF_New_Hire_Import'	AS CreatedName
					, 'Closed as DCP does not process: COMPLETED'  AS Comment
			FROM dbo.EXMFLW_Entities E 
				INNER JOIN 
					(
						SELECT	EntityID
								, MAX(ID) LAID 
						FROM dbo.EXMFLW_EntityStateHistory
						WHERE Deleted = 0
						GROUP BY EntityID
					) LA ON LA.EntityID = E.ID
				INNER JOIN dbo.EXMFLW_EntityStateHistory ESH ON ESH.ID = LA.LAID
				INNER JOIN
					(
						SELECT	BF.ID AS BFID
								, FS.ID AS FSID
								, BF.Name AS BFName
								, BS.ID AS BSID
								, BS.Name BSName
						FROM dbo.EXMFLW_BaseFlows BF
							INNER JOIN dbo.EXMFLW_FlowStates FS ON fs.BaseWorkflowID = BF.ID
							INNER JOIN  dbo.EXMFLW_BaseStates BS ON BS.ID = FS.BaseStateID 
						WHERE BS.ID IN (33)
					) NEW ON NEW.BFID = E.BaseWorkflowID 
			WHERE E.Batch_ID = @VAR_BatchID

		COMMIT
	END
	--=======================================================================================================================================================
	-- End of BATCH creation and Insert Clearance tests into EXM_Clearance and EXM_MedicalReviewFindings
	--=======================================================================================================================================================

	--===================================================================================================================
	--  DECLARE and set variables for email parameters
	--===================================================================================================================
	PRINT 'Emailing errors job ' + CONVERT(VARCHAR(27), GETDATE())

	DECLARE @Output_Name	VARCHAR(50)
	DECLARE @FileName		VARCHAR(128)

	SET @Output_Name = 'BNSFDemoErrors'

	-- SEND BATCH EMAIL
	IF EXISTS (	SELECT 1
				FROM dbo.EXM_QC_DESTINATION 
				WHERE Output_Server = @@SERVERNAME 
					AND Output_Name = @Output_Name 
					AND Output_Type = 'Email'
					AND GETDATE() BETWEEN Start_Date and End_Date 
					AND Deleted = 0 
				)
		AND EXISTS (SELECT 1
					FROM dbo.EXM_EMPLOYEE_FEED_102457
					WHERE LOG_ID = @LOG_ID
							AND Processed_Status & 30 > 0)
	BEGIN
		DECLARE @EmailSubject		VARCHAR(255)
		DECLARE @EmailTO			VARCHAR(500)
		DECLARE @EmailCC			VARCHAR(500)
		DECLARE @EmailBC			VARCHAR(500)
		DECLARE @EmailProfileName	VARCHAR(255)
		DECLARE @EmailFrom			VARCHAR(255)
		DECLARE @EmailImportance	VARCHAR(40)
		DECLARE @EmailSensitivity	VARCHAR(40)
		DECLARE @tableHTML			NVARCHAR(MAX)
		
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

		SET @FileName = (SELECT REVERSE(LEFT(REVERSE(SourceFileName), CHARINDEX('\', REVERSE(SourceFileName)) - 1)) FROM dbo.EXM_EMPLOYEE_FEED_LOG_102457 WHERE ID = @LOG_ID)

		SET @tableHTML =
			N'<H1>BNSF Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by the BNSF demographic update.</H4>'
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
								, CASE WHEN Processed_Status & 2 = 2	THEN 'Duplicates in the file.'		ELSE ' ' END
									+ CASE WHEN Processed_Status & 4 = 4 THEN 'Duplicate in Database.'		ELSE ' ' END
									+ CASE WHEN Processed_Status & 8 = 8 THEN 'SECOND_ID was not provided.' ELSE ' ' END
									+ CASE WHEN Processed_Status & 16 = 16 THEN 'Wrong LEN SECOND_ID.'		ELSE ' ' END AS Processed_Status
						FROM dbo.EXM_EMPLOYEE_FEED_102457
						WHERE LOG_ID = @LOG_ID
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
								FROM dbo.EXM_EMPLOYEE_FEED_102457
								WHERE LOG_ID = @LOG_ID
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
	
END


GO

