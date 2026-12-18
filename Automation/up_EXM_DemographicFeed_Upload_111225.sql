USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_DemographicFeed_Upload_111225]    Script Date: 9/28/2016 2:49:03 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 1/29/2016
-- Description:	Stored procedure to process SWA Demographic file.
-- ======================================================================================================================
-- Modifications:	RKF - 8/31/2016 - Modified some code, correcting mistakes
--									- Implemented a best practice on update only employee information that is needed
--									- and added a new 1	= Updated Employee Record status code
-- ======================================================================================================================

CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_111225]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;

	-- =============================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= Updated Employee Record
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file
	-- 8		= No LAST_NAME or FIRST_NAME
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table
	-- 128		= Employee could not be matched - re-process
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================
	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 111225

	SET @VAR_CurrentUser	= 'SWA_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '111225'		-- Default ORG2_ID

	--===========================================================================================================================================
	-- Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION
	PRINT 'Start Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111225
	SET	SECOND_ID			= REPLACE(LTRIM(REPLACE(LTRIM(RTRIM(SECOND_ID)), 0, ' ')), ' ', 0)
		, LAST_NAME			= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME		= LTRIM(RTRIM(FIRST_NAME))
		, DEPARTMENT		= LTRIM(RTRIM(DEPARTMENT))
		, POSITION			= LTRIM(RTRIM(POSITION))
		, WORK_EMAIL		= LTRIM(RTRIM(WORK_EMAIL))
		, JOB_DESCRIPTION	= LTRIM(RTRIM(JOB_DESCRIPTION))

	--===========================================================================================================================================
	-- Update ORG9_ID for employees with ORG9_ID = 225042 (Location DMX-SWA MAINTENANCE) to ORG9_ID = 223936 and LOCATION to DAL-DALLAS LOVE FIELD
	-- Need to do this so the next step will pick up the correct DAL-DALLAS LOVE FIELD MX facility
	PRINT 'Start Fix DAL ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111225
	SET ORG9_ID = '223936'
		, LOCATION = 'DAL'
	WHERE ORG9_ID = '225042'

	-- Update ORG9_ID for employees that have NO ORG9_ID to the Airport's ORG9_ID (non-MX)
	UPDATE T
	SET T.ORG9_ID = X.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111225 T
		LEFT OUTER JOIN
			(
				SELECT	LEFT(ORG_NAME, 3) AS LOC
						, ORG_ID
				FROM dbo.EXM_ORGINFO
				WHERE COMPANY = '111225'
					AND ORG_ID <> '111225'
					AND RIGHT(ORG_NAME, 2) <> 'MX'
					AND CHARINDEX('GSE', ORG_NAME) = 0
					AND LEFT(ORG_NAME, 3) <> 'DAL'
			
				UNION ALL
				SELECT 'DAL' AS LOC, '223936' AS ORG_ID
			) X ON X.LOC = T.LOCATION
	WHERE NULLIF(T.ORG9_ID, '') IS NULL

	--===========================================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT 'Start 2 = Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111225
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	from dbo.EXM_EMPLOYEE_FEED_111225
	WHERE NULLIF(SECOND_ID, '') IS NULL

	-- 4 = Duplicate record in file
	PRINT 'Start 4 = Duplicate record in file:' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_111225 T
		INNER JOIN 	
			(
				SELECT	SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_111225
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID

	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_111225
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT 'Start 16 = Duplicate SECOND_ID in Personnel table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_111225 T
		INNER JOIN
			(
				SELECT	SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = @VAR_ORG2_ID
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) P ON P.SECOND_ID = T.SECOND_ID

	--===========================================================================================================================================
	-- Update SECOND_ID in the Personnel table if the SECOND_ID IS NULL but exists in the demographic file
	-- Update if there is only one result returned for each ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER
	PRINT 'Start Update SECOND_ID in the Personnel table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P1
	SET P1.SECOND_ID = T1.SECOND_ID
		, P1.MOD_USR_NAME = @VAR_CurrentUser
		, P1.MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSONNEL P1
		INNER JOIN
			(
				SELECT  P.ORG2_ID
						, P.LAST_NAME
						, P.FIRST_NAME
						, P.BIRTH_DATE
						, P.GENDER
				FROM dbo.PERSONNEL P
				WHERE P.ORG2_ID = '111225' --@VAR_ORG2_ID
				GROUP BY P.ORG2_ID
						, P.LAST_NAME
						, P.FIRST_NAME
						, P.BIRTH_DATE
						, P.GENDER
				HAVING COUNT(*) = 1
			) X ON  X.ORG2_ID     = P1.ORG2_ID
				AND X.LAST_NAME   = P1.LAST_NAME
				AND X.FIRST_NAME  = P1.FIRST_NAME
				AND X.BIRTH_DATE  = P1.BIRTH_DATE
				AND X.GENDER      = P1.GENDER
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_111225 T1 ON  T1.ORG2_ID     = P1.ORG2_ID
													AND T1.LAST_NAME   = P1.LAST_NAME
													AND T1.FIRST_NAME  = P1.FIRST_NAME
													AND T1.BIRTH_DATE  = P1.BIRTH_DATE
													AND T1.GENDER      = LEFT(P1.GENDER, 1)
													AND COALESCE(T1.Processedstatus, 0) = 0
	WHERE P1.ORG2_ID = '111225' --@VAR_ORG2_ID
		AND (P1.SECOND_ID IS NULL OR P1.SECOND_ID <> T1.SECOND_ID)
		AND T1.SECOND_ID NOT IN (SELECT SECOND_ID FROM dbo.PERSONNEL WHERE ORG2_ID = '111225') -- @VAR_ORG2_ID)

	-- 32 =	No ORG9_ID
	PRINT 'Start 32 =	No ORG9_ID' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111225
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	FROM dbo.EXM_EMPLOYEE_FEED_111225
	WHERE NULLIF(ORG9_ID, '') IS NULL

	--===========================================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	PRINT 'Start Update EMPLOYEE_ID from dbo.PERSONNEL' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111225 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE COALESCE(T.ProcessedStatus, 0) &  30 = 0 -- Don't include error codes 2, 4, 8 and 16 

	--===================================================================================================================
	-- Create a table for the MX ORG9_ID's to be used later in creating and updating employees
	PRINT 'Start Create a table for the MX ORG9_ID' + CONVERT(VARCHAR(27), GETDATE())
	IF OBJECT_ID('tempdb..#TMP_MX_ORG9_ID') IS NOT NULL
		DROP TABLE #TMP_MX_ORG9_ID

	CREATE TABLE #TMP_MX_ORG9_ID 
	(
		EMPLOYEE_ID		VARCHAR(25)
		, SECOND_ID		VARCHAR(25)
		, ORG9_ID		VARCHAR(12)
		, ORG_NAME		VARCHAR(50)
		, MX_ORG9_ID	VARCHAR(12)
		, MX_ORG_NAME	VARCHAR(50)
	)
	
	INSERT INTO #TMP_MX_ORG9_ID
		SELECT	T1.EMPLOYEE_ID
				, T1.SECOND_ID
				, T1.ORG9_ID
				, MX.ORG_NAME
				, MX.MX_ORG9_ID
				, MX.MX_ORG_NAME
		FROM dbo.EXM_EMPLOYEE_FEED_111225 T1
			INNER JOIN			
				(
					SELECT	A.LOC
							, A.ORG9_ID
							, A.ORG_NAME
							, B.MX_ORG9_ID
							, B.MX_ORG_NAME
					FROM
					(
						SELECT	LEFT(ORG_NAME, 3) AS LOC
								, ORG_NAME
								, ORG_ID	AS ORG9_ID
						FROM dbo.EXM_ORGINFO
						WHERE COMPANY = '111225' --@VAR_ORG2_ID
							AND ORG_ID <> '111225' --@VAR_ORG2_ID
							AND INACTIVE = 0
							AND RIGHT(ORG_NAME, 2) <> 'MX'
					) A
						INNER JOIN
							(
								SELECT	LEFT(ORG_NAME, 3) AS LOC
										, ORG_NAME AS MX_ORG_NAME
										, ORG_ID AS MX_ORG9_ID
								FROM dbo.EXM_ORGINFO
								WHERE COMPANY = '111225' --@VAR_ORG2_ID
									AND INACTIVE = 0
									AND RIGHT(ORG_NAME, 2) = 'MX'
									AND CHARINDEX('GSE', ORG_NAME) = 0
						) B ON B.LOC = A.LOC
			) MX ON MX.ORG9_ID = T1.ORG9_ID
		WHERE T1.DEPARTMENT = 'TECHNICAL OPERATIONS'

	--SELECT * FROM #TMP_MX_ORG9_ID

	--===================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	PRINT 'Start Add new employees to dbo.PERSONNEL table' + CONVERT(VARCHAR(27), GETDATE())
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

	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
				, BIRTH_DATE, GENDER, WORK_EMAIL, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser							AS MOD_USR_NAME
				, GETDATE()									AS MOD_DATE_TIME
				, NULLIF(T.SECOND_ID, '')					AS SECOND_ID
				, NULLIF(T.LAST_NAME, '')					AS LAST_NAME
				, NULLIF(T.FIRST_NAME, '')					AS FIRST_NAME
				, CASE WHEN T.EMPLOYMENT_STATUS = 'A' 
						THEN 'Active'
						ELSE 'NLE' END						AS EMPLOYMENT_STATUS
				, NULLIF(T.FIRST_START_DATE, '')			AS FIRST_START_DATE
				, NULLIF(T.FIRST_START_DATE, '')			AS CURRENT_START_DATE
				, NULLIF(T.BIRTH_DATE, '')					AS BIRTH_DATE
				, CASE WHEN T.GENDER = 'F' 
						THEN 'Female'
						ELSE 'Male' END						AS GENDER
				, NULLIF(T.WORK_EMAIL, '')					AS WORK_EMAIL
				, '9'										AS ESTAB_NUM
				, 'Employee'								AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID								AS ORG1_ID
				, T.ORG2_ID									AS ORG2_ID
				, COALESCE(MX.MX_ORG9_ID, T.ORG9_ID)		AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_111225 T
			LEFT OUTER JOIN #TMP_MX_ORG9_ID MX ON MX.SECOND_ID = T.SECOND_ID
												AND MX.ORG9_ID = T.ORG9_ID
		WHERE T.EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16 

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
	PRINT 'Start 64 = New Employee added to Personnel Table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111225  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL

	-- 128 = Employee could not be matched - re-process
	PRINT 'Start 128 = Employee could not be matched - re-process' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111225
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
		, ProcessedDate = GETDATE()
	WHERE EMPLOYEE_ID IS NULL

	-- ============================================================================================================
		-- Prepare to update Personnel records
		-- Create #TMP_UPDATE_PERSONNEL table
	-- ============================================================================================================
	PRINT 'Start Create #TMP_UPDATE_PERSONNEL table' + CONVERT(VARCHAR(27), GETDATE())
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_UPDATE_PERSONNEL'))
	DROP TABLE #TMP_UPDATE_PERSONNEL;

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [LAST_NAME] [varchar](30) 
		, [FIRST_NAME] [varchar](30) 
		, [ORG9_ID] [varchar](12) 
		, [EMPLOYMENT_STATUS] [varchar](12) 
		, [FIRST_START_DATE] [datetime] 
		, [CURRENT_START_DATE] [datetime] NULL
		, [BIRTH_DATE] [datetime] 
		, [GENDER] [varchar](6) 
		, [WORK_EMAIL] [varchar](256) 
		, CompSTR [varchar](8000)
	) 

	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG9_ID
									, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE, BIRTH_DATE, GENDER, WORK_EMAIL, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG9_ID
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, BIRTH_DATE
				, GENDER
				, WORK_EMAIL
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ CONVERT(VARCHAR(12), EMPLOYMENT_STATUS) + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'')
					AS CompSTR
		FROM
		(
			SELECT	T.EMPLOYEE_ID
					, T.SECOND_ID
					, T.LAST_NAME
					, T.FIRST_NAME
					, COALESCE(MX.MX_ORG9_ID, T.ORG9_ID) AS ORG9_ID
					, T.DEPARTMENT
					, CASE WHEN T.EMPLOYMENT_STATUS = 'A' THEN 'Active' ELSE 'NLE' END AS EMPLOYMENT_STATUS
					, T.FIRST_START_DATE
					, T.FIRST_START_DATE AS CURRENT_START_DATE
					, T.BIRTH_DATE
					, CASE WHEN T.GENDER = 'F' THEN 'Female' ELSE 'Male' END AS GENDER
					, T.WORK_EMAIL
			FROM dbo.EXM_EMPLOYEE_FEED_111225 T
				LEFT OUTER JOIN #TMP_MX_ORG9_ID MX ON MX.EMPLOYEE_ID = T.EMPLOYEE_ID
												AND MX.ORG9_ID = T.ORG9_ID
			WHERE T.EMPLOYEE_ID IS NOT NULL
				AND COALESCE(T.ProcessedStatus, 0) & 64 <> 64
		) T

	CREATE INDEX tmp_ix1 ON #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--select * from #TMP_UPDATE_PERSONNEL

	-- ============================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Start Create #TMP_EXISTING_PERSONNEL table' + CONVERT(VARCHAR(27), GETDATE())
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_EXISTING_PERSONNEL'))
		DROP TABLE #TMP_EXISTING_PERSONNEL;

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [LAST_NAME] [varchar](30) 
		, [FIRST_NAME] [varchar](30) 
		, [ORG9_ID] [varchar](12) 
		, [EMPLOYMENT_STATUS] [varchar](12) 
		, [FIRST_START_DATE] [datetime] 
		, [CURRENT_START_DATE] [datetime] NULL
		, [BIRTH_DATE] [datetime] 
		, [GENDER] [varchar](6) 
		, [WORK_EMAIL] [varchar](256) 
		, CompSTR [varchar](8000)
	) 

	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG9_ID
										, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE, BIRTH_DATE, GENDER, WORK_EMAIL, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG9_ID
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, BIRTH_DATE
				, GENDER
				, WORK_EMAIL
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ CONVERT(VARCHAR(12), EMPLOYMENT_STATUS) + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'')
					AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	CREATE INDEX tmp_ix1 on #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, CompSTR)

	 select * from #TMP_EXISTING_PERSONNEL

--=============================================================================================================
-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= U.SECOND_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.ORG9_ID				= U.ORG9_ID
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.GENDER				= U.GENDER
		, P.WORK_EMAIL			= U.WORK_EMAIL
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID

	--=============================================================================================================
	-- 1 = UPDATED Record
	PRINT 'Start 1 = UPDATED Record' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F
	SET F.ProcessedStatus = 1
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_111225 F
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = F.EMPLOYEE_ID
	WHERE COALESCE(F.ProcessedStatus, 0) = 0

--=============================================================================================================

	-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL where the employee does not exist in the staging table
	PRINT 'Start Update EMPLOYMENT_STATUS in dbo.PERSONNEL where the employee does not exist in the staging table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_111225 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16 
		AND COALESCE(P.EMPLOYMENT_STATUS, '') <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK new DEPARTMENTs if they do not currently exist
	--=============================================================================================================
	PRINT 'Start DEPARTMENTs' + CONVERT(VARCHAR(27), GETDATE())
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
					 '1900-01-01 00:00:00.000' AS VALID_START_DATE
					, SUSER_NAME()	AS MOD_USR_NAME
					, GETDATE()		AS MOD_DATE_TIME
					, NULL			AS VALID_END_DATE
					, T.DEPARTMENT	AS DESCRIPTION
					, NULL			AS NOTE
					, T.ORG2_ID		AS T0
			FROM dbo.EXM_EMPLOYEE_FEED_111225 T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
											AND TD.DESCRIPTION = T.DEPARTMENT
			WHERE TD.VALID_START_DATE IS NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	--=============================================================================================================
	UPDATE dbo.PERSTASK
	SET TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		, MOD_USR_NAME = SUSER_NAME()
		, MOD_DATE_TIME = GETDATE()
	WHERE EMPLOYEE_ID IN 
	(
		SELECT	T.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_111225 T
			INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
									AND TD.DESCRIPTION = T.DEPARTMENT
									AND TD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSTASK PT
				INNER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, TASK_ID
						FROM dbo.PERSTASK
						WHERE TO_DATE IS NULL
					) M ON M.EMPLOYEE_ID = PT.EMPLOYEE_ID
						AND M.TASK_ID = PT.TASK_ID
				ON PT.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE TD.TASK_ID <> PT.TASK_ID
	)
		AND TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department
	--=============================================================================================================
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, TD.TASK_ID
				, TD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS FROM_DATE
				, SUSER_NAME()	AS MOD_USR_NAME
				, GETDATE()		AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_111225 T
			INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
									AND TD.DESCRIPTION = T.DEPARTMENT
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
		WHERE T.EMPLOYEE_ID IS NOT NULL
			AND (TD.TASK_ID <> PT.TASK_ID
				OR PT.TASK_ID IS NULL)

	--=============================================================================================================
	--  Insert new Jobs (POSITION) if they do not currently exist
	--=============================================================================================================
	PRINT 'Start Jobs' + CONVERT(VARCHAR(27), GETDATE())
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
					'1900-01-01 00:00:00.000' AS VALID_START_DATE
					, SUSER_NAME()	AS MOD_USR_NAME
					, GETDATE()		AS MOD_DATE_TIME
					, NULL			AS VALID_END_DATE
					, '1349'		AS JOB_ID
					, '1900-01-01 00:00:00.000' AS JOB_START_DATE
					, T.JOB_DESCRIPTION	AS DESCRIPTION
					, 'EXAMINETICS'	AS ORG1_ID
					, T.ORG2_ID	AS ORG2_ID
			FROM dbo.EXM_EMPLOYEE_FEED_111225 T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
												AND PD.DESCRIPTION = T.JOB_DESCRIPTION
			WHERE PD.DESCRIPTION IS NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
	--=============================================================================================================
	UPDATE dbo.PERSPOSITION
	SET TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		, MOD_USR_NAME = SUSER_NAME()
		, MOD_DATE_TIME = GETDATE()
	WHERE EMPLOYEE_ID IN 
	(
		SELECT	T.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_111225 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
										AND PD.DESCRIPTION = T.JOB_DESCRIPTION
										AND PD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSPOSITION PP
				INNER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, POSITION_ID
						FROM dbo.PERSPOSITION
						WHERE TO_DATE IS NULL
					) M ON M.EMPLOYEE_ID = PP.EMPLOYEE_ID
						AND M.POSITION_ID = PP.POSITION_ID
				ON PP.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE PD.POSITION_ID <> PP.POSITION_ID
	)
		AND TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job
	--=============================================================================================================
	INSERT INTO dbo.PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.POSITION_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS FROM_DATE
				, SUSER_NAME()	AS MOD_USR_NAME
				, GETDATE()		AS MOD_DATE_TIME	
		FROM dbo.EXM_EMPLOYEE_FEED_111225 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
									AND PD.DESCRIPTION = T.JOB_DESCRIPTION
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
		WHERE T.EMPLOYEE_ID IS NOT NULL
			AND (PD.POSITION_ID <> PP.POSITION_ID
				OR PP.POSITION_ID IS NULL)

	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_111225
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE ProcessedDate IS NULL
		AND ProcessedStatus IS NULL
		AND EMPLOYEE_ID IS NOT NULL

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

	SET @Output_Name = 'SWA_Demographics'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_111225
						WHERE (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  32 = 32
								OR ProcessedStatus &  128 = 128))

	SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_111225 WHERE id = @PARM_LOGID)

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
			N'<H1><u>SWA Demographic Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the SWA Demographic update.<br>'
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
					SELECT	'vertical-align:top'			AS "@style",
							COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
							COALESCE(SECOND_ID, '')			AS "td"	, '',
							COALESCE(ORG9_ID, '')			AS "td"	, '',
							COALESCE(LAST_NAME, '')			AS "td"	, '',
							COALESCE(FIRST_NAME, '')		AS "td"	, '',
							COALESCE(ProcessStatus, '')		AS "td"	, ''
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
								+ CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'No ORG9_ID'									ELSE ' ' END 
								+ CASE	WHEN PROCESSEDSTATUS &  128	 = 128	THEN 'Employee could not be matched - re-process'	ELSE ' ' END AS ProcessStatus
						FROM dbo.EXM_EMPLOYEE_FEED_111225 T
						WHERE (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  32 = 32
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


