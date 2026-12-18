USE [DataPipe_PROD]

GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:	Randy Frain
-- Create date: 9/29/2017
-- Description:	Stored procedure to process BNSF Demographic Feed
-- =============================================

CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_102457]
	@LOG_ID	INT
AS

BEGIN

	SET NOCOUNT ON;

	--DECLARE @LOG_ID	INT
	--SET @LOG_ID = 189

	-- =============================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Error if action code is not C, N, or D
	-- 4		= New Employee added to Personnel Table	
	-- 8		= Duplicate in Database
	-- 16		= SECOND_ID was not provided
	-- 32		= Wrong LEN SECOND_ID
	-- 64		= If employee could not be found and action code is C or D; Will as as New Employee
	-- 128		= If employee already exists and action code is new, warning and update
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================================================================

	DECLARE	@VAR_CurrentUser	VARCHAR(20)	-- MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1_ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID

	SET @VAR_CurrentUser = 'BNSF_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '102457'

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID			VARCHAR(25)
		, SECOND_ID			VARCHAR(25)
		, SOCIAL_ID			VARCHAR(25)
		, LAST_NAME			VARCHAR(30)
		, FIRST_NAME		VARCHAR(30)
		, MIDDLE_NAME		VARCHAR(30)
		, GENDER			VARCHAR(6)
		, BIRTH_DATE_DT		DATETIME
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_PHONE		VARCHAR(25)
		, WORK_PHONE		VARCHAR(25)
		, SUPERVISOR_ID		VARCHAR(25)
		, CompSTR			VARCHAR(8000)
	)

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		EMPLOYEE_ID			VARCHAR(25)
		, SECOND_ID			VARCHAR(25)
		, SOCIAL_ID			VARCHAR(25)
		, LAST_NAME			VARCHAR(30)
		, FIRST_NAME		VARCHAR(30)
		, MIDDLE_NAME		VARCHAR(30)
		, GENDER			VARCHAR(6)
		, BIRTH_DATE_DT		DATETIME
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(50)
		, HOME_STATE_PROV	VARCHAR(10)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_PHONE		VARCHAR(25)
		, WORK_PHONE		VARCHAR(25)
		, SUPERVISOR_ID		VARCHAR(25)
		, CompSTR			VARCHAR(8000)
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
		[SOCIAL_ID] [VARCHAR](25) NULL,
		[LAST_NAME] [VARCHAR](30) NULL,
		[FIRST_NAME] [VARCHAR](30) NULL,
		[MIDDLE_NAME] [VARCHAR](30) NULL,
		[GENDER] [VARCHAR](6) NULL,
		[BIRTH_DATE] [DATETIME] NULL,
		[HOME_ADDRESS] [VARCHAR](250) NULL,
		[HOME_CITY] [VARCHAR](50) NULL,
		[HOME_STATE_PROV] [VARCHAR](10) NULL,
		[HOME_ZIP_PC] [VARCHAR](10) NULL,
		[HOME_PHONE] [VARCHAR](25) NULL,
		[WORK_PHONE] [VARCHAR](25) NULL,
		[SUPERVISOR_ID] [VARCHAR](25) NULL,
		[EMPLOYMENT_STATUS] [VARCHAR](12) NULL,
		[ESTAB_NUM] [CHAR](1) NULL,
		[EMPLOYEE_TYPE] [VARCHAR](12) NULL,
		[ORG1_ID] [VARCHAR](12) NULL,
		[ORG2_ID] [VARCHAR](12) NULL,
	)

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update TRIM and Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE	dbo.EXM_EMPLOYEE_FEED_102457
	SET	SECOND_ID				= NULLIF(LTRIM(RTRIM(SECOND_ID)),'')
		, SOCIAL_ID				= NULLIF(LTRIM(RTRIM(SOCIAL_ID)),'')
		, LAST_NAME				= NULLIF(LTRIM(RTRIM(LAST_NAME)),'')
		, FIRST_NAME			= NULLIF(LTRIM(RTRIM(FIRST_NAME)),'')
		, MIDDLE_NAME			= NULLIF(LTRIM(RTRIM(MIDDLE_NAME)),'')
		, GENDER				= NULLIF(LTRIM(RTRIM(GENDER)),'')
		, RACE					= NULLIF(LTRIM(RTRIM(RACE)),'')
		, BIRTH_DATE			= NULLIF(LTRIM(RTRIM(BIRTH_DATE)),'')
		, ORG_UNIT1				= NULLIF(LTRIM(RTRIM(ORG_UNIT1)),'')
		, ORG_UNIT2				= NULLIF(LTRIM(RTRIM(ORG_UNIT2)),'')
		, ORG_UNIT3				= NULLIF(LTRIM(RTRIM(ORG_UNIT3)),'')
		, ORG_UNIT4				= NULLIF(LTRIM(RTRIM(ORG_UNIT4)),'')
		, DEPARTMENT			= NULLIF(LTRIM(RTRIM(DEPARTMENT)),'')
		, JOB_TITLE				= NULLIF(LTRIM(RTRIM(JOB_TITLE)),'')
		, HOME_ADDRESS			= NULLIF(LTRIM(RTRIM(HOME_ADDRESS)),'')
		, HOME_ADDRESS2			= NULLIF(LTRIM(RTRIM(HOME_ADDRESS2)),'')
		, HOME_CITY				= NULLIF(LTRIM(RTRIM(HOME_CITY)),'')
		, HOME_STATE_PROV		= NULLIF(LTRIM(RTRIM(HOME_STATE_PROV)),'')
		, HOME_ZIP_PC			= NULLIF(LTRIM(RTRIM(HOME_ZIP_PC)),'')
		, HOME_PHONE			= NULLIF(LTRIM(RTRIM(HOME_PHONE)),'')
		, WORK_PHONE			= NULLIF(LTRIM(RTRIM(WORK_PHONE)),'')
		, SUPERVISOR_SECOND_ID	= NULLIF(LTRIM(RTRIM(SUPERVISOR_SECOND_ID)),'')
		, SUPERVISOR_NAME		= NULLIF(LTRIM(RTRIM(SUPERVISOR_NAME)),'')
		, SUPERVISOR_JOB_TITLE	= NULLIF(LTRIM(RTRIM(SUPERVISOR_JOB_TITLE)),'')
		, SUPERVISOR_WORK_PHONE	= NULLIF(LTRIM(RTRIM(SUPERVISOR_WORK_PHONE)),'')
		, Action_Code			= NULLIF(LTRIM(RTRIM(Action_Code)), '')
	WHERE LOG_ID = @LOG_ID

	-- Update Gender
	PRINT 'Update GENDER '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET GENDER = CASE WHEN UPPER(LEFT(GENDER, 1))= 'F' THEN 'Female' ELSE 'Male' END
	WHERE LOG_ID = @LOG_ID

	-- Update BIRTH_DATE to BIRTH_DATE_DT
	PRINT 'Update BIRTH_DATE to BIRTH_DATE_DT '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	BIRTH_DATE_DT = CONVERT(DATETIME, BIRTH_DATE)
	WHERE LOG_ID = @LOG_ID
		AND COALESCE(NULLIF(BIRTH_DATE, ''), NULL) IS NOT NULL 

	-- Update NULL BIRTH_DATE_DT to default
	PRINT 'SET NULL DOBs to Default '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	BIRTH_DATE_DT = '1/1/1970'
		, Comment = ISNULL(Comment + ' ', '') + 'Warning: No date of birth was provided.'
	WHERE LOG_ID = @LOG_ID
		AND COALESCE(NULLIF(BIRTH_DATE, ''), NULL) IS NULL 
		AND Action_Code = 'N' 

	-- Format HOME_PHONE
	PRINT 'FORMAT HOME_PHONE '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	HOME_PHONE = '(' + SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(HOME_PHONE,
							'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 1, 3) + ') '
						+ SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(HOME_PHONE,
							'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 4, 3) 
						+ '-' 
						+ SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(HOME_PHONE,
							'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 7, 4)          
						FROM dbo.EXM_EMPLOYEE_FEED_102457
						WHERE LOG_ID = @LOG_ID
							AND LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(HOME_PHONE,
								'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(','')) > 9 
							AND HOME_PHONE IS NOT NULL
							AND NOT HOME_PHONE LIKE '([0-9][0-9][0-9]) [0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'

	-- Format WORK_PHONE
	PRINT 'FORMAT WORK_PHONE '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	WORK_PHONE = '(' + SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(WORK_PHONE,
								'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 1, 3) + ') '
							+ SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(WORK_PHONE,
								'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 4, 3) 
							+ '-' 
							+ SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(WORK_PHONE,
								'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 7, 4)          
							FROM dbo.EXM_EMPLOYEE_FEED_102457
							WHERE LOG_ID = @LOG_ID
								AND LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(WORK_PHONE,
									'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(','')) > 9 
								AND WORK_PHONE IS NOT NULL
								AND NOT WORK_PHONE LIKE '([0-9][0-9][0-9]) [0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'

	-- Format SUPERVISOR_WORK_PHONE
	PRINT 'SUPERVISOR_WORK_PHONE '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	SUPERVISOR_WORK_PHONE = '(' + SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(SUPERVISOR_WORK_PHONE,
								'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 1, 3) + ') '
								+ SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(SUPERVISOR_WORK_PHONE,
									'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 4, 3) 
								+ '-' 
								+ SUBSTRING(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(SUPERVISOR_WORK_PHONE,
									'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(',''), 7, 4)          
								FROM dbo.EXM_EMPLOYEE_FEED_102457
								WHERE LOG_ID = @LOG_ID
									AND LEN(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(SUPERVISOR_WORK_PHONE,
										'!',''),'@',''),'#',''),'$',''),'%',''),'^',''),'&',''),'*',''),' ',''),')',''),'-',''),'(','')) > 9 
									AND SUPERVISOR_WORK_PHONE IS NOT NULL
									AND NOT SUPERVISOR_WORK_PHONE LIKE '([0-9][0-9][0-9]) [0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'

	-- Format ZipCode
	PRINT 'HOME_ZIP_PC '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	HOME_ZIP_PC =  SUBSTRING(HOME_ZIP_PC, 1, 5) + '-' + SUBSTRING(HOME_ZIP_PC, 6, 4)
	FROM dbo.EXM_EMPLOYEE_FEED_102457
	WHERE LOG_ID = @LOG_ID
		AND HOME_ZIP_PC IS NOT NULL
		AND LEN(HOME_ZIP_PC) = 9
	--==============================================================================================================================
	-- END Fix any formatting issues
	--==============================================================================================================================

	--==============================================================================================================================
	-- Check for errors
	--==============================================================================================================================
	-- 2 = Error if action code is not C, N, or D
	PRINT 'Bad Action_Code '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 2
		, Comment = ISNULL(Comment + ' ', '') +'Error:  Action_Code is not C, N, or D'
	WHERE LOG_ID = @LOG_ID
		AND COALESCE(Action_Code, '') NOT IN ('C','N','D')
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL

	-- 8 = Duplicate in Database
	PRINT 'Duplicates in our Database '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.Processed_Date = GETDATE()
		, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 8
		, T.Comment = ISNULL(T.Comment + ' ', '') +'Error:  More than 1 employee exists in our database with given ID'
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN
			(
				SELECT	F.SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_102457 F
					INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
											AND RIGHT(REPLICATE('0', 7) + P.SECOND_ID, 7) = RIGHT(REPLICATE('0', 7) + F.SECOND_ID, 7)
											AND LEN(REPLACE(LTRIM(REPLACE(P.SECOND_ID, '0', '')), '', '0')) <= 7
				WHERE LOG_ID = @LOG_ID
				GROUP BY F.SECOND_ID
				HAVING COUNT(F.SECOND_ID) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @LOG_ID
		AND T.Processed_Date IS NULL 
		AND T.Processed_Status IS NULL

	-- 16 = SECOND_ID was not provided
	PRINT 'BAD SECOND_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE	dbo.EXM_EMPLOYEE_FEED_102457
	SET	Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 16
		, comment = ISNULL(Comment + ' ', '') +'Error:  SECOND_ID was not provided'
	FROM dbo.EXM_EMPLOYEE_FEED_102457
	WHERE LOG_ID = @LOG_ID
		AND NULLIF(REPLACE(SECOND_ID, 0, ''), '') IS NULL 
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL

	--	32 = Wrong LEN SECOND_ID
	PRINT 'Wrong LEN on Second_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	Processed_Date = GETDATE()
		, Processed_status = COALESCE(Processed_Status, 0) + 32
		, Comment = ISNULL(Comment + ' ', '') +'Error:  SECOND_ID is not 7 characters.'
	FROM dbo.EXM_EMPLOYEE_FEED_102457
	WHERE LOG_ID = @LOG_ID
		AND LEN(SECOND_ID) <> 7 
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL

	--	Wrong Supervisor id 
	PRINT 'Wrong LEN on SUPERVISOR_SECOND_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE	dbo.EXM_EMPLOYEE_FEED_102457
	SET	Comment = ISNULL(Comment + ' ', '') + 'Warning:  Supervisor Employee id is not 7 characters.'
	WHERE LOG_ID = @LOG_ID
		AND LEN(SUPERVISOR_SECOND_ID) <> 7 
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL
	--==============================================================================================================================
	-- END Check for errors
	--==============================================================================================================================

	--==============================================================================================================================
	-- Get EMPLOYEE_ID and more error checking
	--==============================================================================================================================
	-- Get EMPLOYEE_ID
	PRINT 'Find EMPLOYEE_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.EMPLOYEE_ID = DUP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN 	
			(
				SELECT	RIGHT(REPLICATE('0', 7) + F.SECOND_ID, 7) AS SECOND_ID
						, MAX(P.EMPLOYEE_ID) AS EMPLOYEE_ID
				FROM dbo.EXM_EMPLOYEE_FEED_102457 F
					INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
											AND RIGHT(REPLICATE('0', 7) + P.SECOND_ID, 7) = RIGHT(REPLICATE('0', 7) + F.SECOND_ID, 7) 
				WHERE LOG_ID = @LOG_ID
				GROUP BY F.SECOND_ID
				HAVING COUNT(F.SECOND_ID) = 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @LOG_ID
		AND T.Processed_Date IS NULL 
		AND T.Processed_Status IS NULL

	-- Get Supervisor by SECOND_ID
	PRINT 'Find Supervisor by SECOND_ID '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET	SUPERVISOR_EMPLOYEE_ID = DUP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN 	
			(
				SELECT	DISTINCT RIGHT(REPLICATE('0', 7) + F.SUPERVISOR_SECOND_ID, 7) AS SECOND_ID
						, MAX(P.EMPLOYEE_ID) AS EMPLOYEE_ID
				FROM dbo.EXM_EMPLOYEE_FEED_102457 F
					INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @VAR_ORG2_ID
											AND RIGHT(REPLICATE('0', 7) + P.SECOND_ID, 7) = RIGHT(REPLICATE('0', 7) + F.SUPERVISOR_SECOND_ID, 7) 
				WHERE LOG_ID = @LOG_ID
				GROUP BY F.SUPERVISOR_SECOND_ID
				HAVING COUNT(F.SUPERVISOR_SECOND_ID) = 1
			) DUP ON DUP.SECOND_ID = T.SUPERVISOR_SECOND_ID
	WHERE T.LOG_ID = @LOG_ID
		AND LEN(T.SUPERVISOR_SECOND_ID) = 7 
		AND T.Processed_Date IS NULL 
		AND T.Processed_Status IS NULL

	--==============================================================================================================================
	-- 64 = If employee could not be found and action code is C or D; Will as as New Employee
	PRINT 'C,D Employee Not Found '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET	Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 64
		, Comment = 'Error:  Employee could not be matched; Will as as New Employee'
	WHERE LOG_ID = @LOG_ID
		AND (Action_Code = 'C' OR Action_Code = 'D') 
		AND EMPLOYEE_ID IS NULL
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL

	-- 128 = If employee already exists and action code is new, warning and update
	PRINT 'Warning for Action_Code = N, employee already in Database '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_102457
	SET Processed_Date = GETDATE()
		, Processed_Status = COALESCE(Processed_Status, 0) + 128
		, Comment = ISNULL(Comment + ' ', '') + 'Warning:  Employee is already in our database and will be updated instead of created.'
	WHERE LOG_ID = @LOG_ID
		AND Action_Code = 'N' 
		AND EMPLOYEE_ID IS NOT NULL
		AND Processed_Date IS NULL 
		AND Processed_Status IS NULL
	--==============================================================================================================================
	-- END Get EMPLOYEE_ID and more error checking
	--==============================================================================================================================

	--==============================================================================================================================
	-- Employees to terminate
	PRINT 'Employees to Terminate '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE P
	SET	EMPLOYMENT_STATUS = 'NLE'
		, MOD_USR_NAME = @VAR_CurrentUser
		, MOD_DATE_TIME = GETDATE()
	FROM dbo.Personnel P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102457 T ON T.LOG_ID = @LOG_ID
												AND T.EMPLOYEE_ID = P.EMPLOYEE_ID	
												AND T.Action_Code = 'D' 
												AND T.EMPLOYEE_ID IS NOT NULL
												AND T.Processed_Date IS NULL 
												AND T.Processed_Status IS NULL

	PRINT 'Set Status to ZERO with Action_Code = D '  + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE	T
	SET T.Processed_Date = GETDATE()
		, T.Processed_Status = 0
	FROM dbo.EXM_EMPLOYEE_FEED_102457 T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID		
	WHERE T.LOG_ID = @LOG_ID
		AND T.Action_Code = 'D' 
		AND T.EMPLOYEE_ID IS NOT NULL
		AND T.Processed_Date IS NULL 
		AND T.Processed_Status IS NULL

	--=======================================================================================================================================================
	-- Prepare to update Personnel records
	-- Create #TMP_UPDATE_PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Start Create #TMP_UPDATE_PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL			
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, GENDER
				, BIRTH_DATE_DT
				, COALESCE(HOME_ADDRESS, '') + COALESCE(' ' + HOME_ADDRESS2, '') AS HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, WORK_PHONE
				, SUPERVISOR_EMPLOYEE_ID AS SUPERVISOR_ID
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(SOCIAL_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE_DT),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + COALESCE(UPPER(LTRIM(RTRIM(' ' + HOME_ADDRESS2))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_PHONE))),'') + '~'
					+ COALESCE(SUPERVISOR_EMPLOYEE_ID,'')
					AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_102457 
		WHERE LOG_ID = @LOG_ID
			AND ((Processed_Status IS NULL and Action_Code = 'C') -- Change with no errors
			OR (Processed_Status = 128 and Action_Code = 'N'))	-- Shown as new employee but are in database

	--SELECT * FROM #TMP_UPDATE_PERSONNEL

	--=======================================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Start Create #TMP_EXISTING_PERSONNEL ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL			
		SELECT	DISTINCT P.EMPLOYEE_ID
				, P.SECOND_ID
				, P.SOCIAL_ID
				, P.LAST_NAME
				, P.FIRST_NAME
				, P.MIDDLE_NAME
				, P.GENDER
				, P.BIRTH_DATE
				, P.HOME_ADDRESS
				, P.HOME_CITY
				, P.HOME_STATE_PROV
				, P.HOME_ZIP_PC
				, P.HOME_PHONE
				, P.WORK_PHONE
				, P.SUPERVISOR_ID
				, COALESCE(P.EMPLOYEE_ID,'') + '~'
					+ COALESCE(P.SECOND_ID,'') + '~'
					+ COALESCE(P.SOCIAL_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), P.BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(P.WORK_PHONE))),'') + '~'
					+ COALESCE(P.SUPERVISOR_ID,'')
					AS CompSTR
		FROM dbo.PERSONNEL P
			INNER JOIN dbo.EXM_EMPLOYEE_FEED_102457 T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @LOG_ID
		WHERE P.ORG2_ID = @VAR_ORG2_ID

	--SELECT * FROM #TMP_EXISTING_PERSONNEL

	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SOCIAL_ID			= U.SOCIAL_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.BIRTH_DATE			= U.BIRTH_DATE_DT
		, P.GENDER				= U.GENDER
		, P.EMPLOYMENT_STATUS	= 'Active'
		, P.HOME_ADDRESS		= U.HOME_ADDRESS	
		, P.HOME_CITY			= U.HOME_CITY		
		, P.HOME_STATE_PROV		= U.HOME_STATE_PROV	
		, P.HOME_ZIP_PC			= U.HOME_ZIP_PC		
		, P.HOME_PHONE			= U.HOME_PHONE		
		, P.WORK_PHONE			= U.WORK_PHONE		
		, P.SUPERVISOR_ID		= U.SUPERVISOR_ID
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID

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
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE, HOME_ADDRESS, HOME_CITY
			, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, WORK_PHONE, SUPERVISOR_ID, EMPLOYMENT_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID)
		SELECT	@VAR_CurrentUser							AS MOD_USR_NAME
				, GETDATE()									AS MOD_DATE_TIME
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, GENDER
				, BIRTH_DATE_DT AS BIRTH_DATE
				, COALESCE(HOME_ADDRESS, '') + COALESCE(' ' + HOME_ADDRESS2, '') AS HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, WORK_PHONE
				, SUPERVISOR_EMPLOYEE_ID AS SUPERVISOR_ID
				, 'Active' AS EMPLOYMENT_STATUS
				, '9'										AS ESTAB_NUM
				, 'Employee'								AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID								AS ORG1_ID
				, ORG2_ID									AS ORG2_ID
		FROM dbo.EXM_EMPLOYEE_FEED_102457
		WHERE LOG_ID = @LOG_ID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processed_Status, 0) & 58 = 0 -- Don't include error codes 2, 8, 16, 32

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE, HOME_ADDRESS, HOME_CITY
					, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, WORK_PHONE, SUPERVISOR_ID, EMPLOYMENT_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE, HOME_ADDRESS, HOME_CITY
					, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, WORK_PHONE, SUPERVISOR_ID, EMPLOYMENT_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	
		-- 4 = New Employee added to Personnel Table
		PRINT 'Start 4 = New Employee added to Personnel Table ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE T
		SET T.Processed_Date = GETDATE()
			, T.Processed_Status = COALESCE(T.Processed_Status, 0) + 4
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
	
	DECLARE @TASK_ID INT
	SET @TASK_ID = (SELECT TOP 1 CONVERT(INT, TASK_ID) FROM dbo.TASKDEF ORDER BY CONVERT(INT, TASK_ID) DESC)

	PRINT 'Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist ' + CONVERT(VARCHAR(27), GETDATE())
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
			FROM dbo.EXM_EMPLOYEE_FEED_102457 T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
			WHERE T.LOG_ID = @LOG_ID
				AND TD.VALID_START_DATE IS NULL
				AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department ' + CONVERT(VARCHAR(27), GETDATE())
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
				FROM dbo.EXM_EMPLOYEE_FEED_102457 T
					INNER JOIN
							(
								SELECT MAX(TASK_ID) AS TASK_ID
										, DESCRIPTION
										, T0 
								FROM dbo.TASKDEF 
								WHERE COALESCE(VALID_END_DATE, '99991231') > CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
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
				WHERE T.LOG_ID = @LOG_ID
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
	PRINT 'Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, TD.TASK_ID
				, TD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_102457 T
			INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
									AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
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
		WHERE T.LOG_ID = @LOG_ID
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

	PRINT 'Check to see if the POSITIONS already exist in the POSITIONDEF table, if not INSERT ' + CONVERT(VARCHAR(27), GETDATE())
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
					, T.JOB_TITLE				AS DESCRIPTION
					, @VAR_ORG1_ID				AS ORG1_ID
					, T.ORG2_ID					AS ORG2_ID
			FROM dbo.EXM_EMPLOYEE_FEED_102457 T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_TITLE
			WHERE T.LOG_ID = @LOG_ID
				AND NULLIF(PD.DESCRIPTION, '') IS NULL
				AND NULLIF(T.JOB_TITLE, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department ' + CONVERT(VARCHAR(27), GETDATE())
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
				FROM dbo.EXM_EMPLOYEE_FEED_102457 T
					INNER JOIN
							(
							SELECT MAX(POSITION_ID) AS TASK_ID
									, DESCRIPTION
									, ORG2_ID 
							FROM dbo.POSITIONDEF 
							WHERE COALESCE(VALID_END_DATE, '99991231') > CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
							GROUP BY DESCRIPTION
									, ORG2_ID
						) PD ON PD.ORG2_ID = T.ORG2_ID
							AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_TITLE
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
				WHERE T.LOG_ID = @LOG_ID
					AND PP.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PP.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.JOB_TITLE, '') IS NOT NULL
					AND PD.DESCRIPTION <> PD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_POSITION_ID = P.POSITION_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job
	PRINT 'Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.POSITION_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_102457 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_TITLE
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
		WHERE T.LOG_ID = @LOG_ID
			AND T.EMPLOYEE_ID IS NOT NULL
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
						AND Processed_Status & 0 <> 0 
						AND Processed_Status & 128 <> 128 
						AND NOT (Processed_Status & 64 = 64 AND Action_Code = 'D')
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
			+ N'<th>SECOND_ID</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>MIDDLE_NAME</th>'
			+ N'<th>BIRTH_DATE</th>'
			+ N'<th>Action_Code</th>'
			+ N'<th>Processed_Status</th>'
			+ N'<th>Comment</th>'
			+ N'</tr>'
			+ CAST((SELECT	td = COALESCE(			ID				, '')	, '',
							td = COALESCE(			SECOND_ID		, '')	, '',
							td = COALESCE(			LAST_NAME		, '')	, '',
							td = COALESCE(			FIRST_NAME		, '')	, '',
							td = COALESCE(			MIDDLE_NAME		, '')	, '',
							td = CONVERT(VARCHAR(15), BIRTH_DATE_DT, 101)	, '',	
							td = COALESCE(			Action_Code 	, '')	, '',
							td = COALESCE(			Processed_Status, '')	, '',
							td = COALESCE(CASE WHEN Processed_Status = 128 THEN 'Record marked as NEW yet employee was found in database.  Processed as UPDATE.' ELSE Comment END, ''), ''
					FROM dbo.EXM_EMPLOYEE_FEED_102457
					WHERE LOG_ID = @LOG_ID
						AND Processed_Status & 0 <> 0 
						and Processed_Status & 128 <> 128 
						AND (Processed_Status & 64 = 64 AND Action_Code = 'D')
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
									AND Processed_Status & 0 <> 0 
									and Processed_Status & 128 <> 128 
									AND (Processed_Status & 64 = 64 AND Action_Code = 'D'))) 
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


