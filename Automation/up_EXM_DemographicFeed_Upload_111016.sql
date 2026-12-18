USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 7/1/2019
-- Description:	Stored procedure to process Duke Energy Demographic file.
-- ======================================================================================================================

CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_111016]
	@PARM_LOGID	INT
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
	-- 128	= Updated ORG9_ID based on current ORG9_ID in the dbo.PERSONNEL table
	-- 256	= Added new Employees into Personnel table.
	-- 1024	= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID = (SELECT MAX(id) FROM dbo.EXM_EMPLOYEE_FEED_LOG_111016)

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 111225

	SET @VAR_CurrentUser	= 'DukeEnergy_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'		-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '111016'			-- Default ORG2_ID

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
			, [LAST_NAME] [varchar](30) NULL
			, [FIRST_NAME] [varchar](30) NULL
			, [MIDDLE_NAME] [varchar](30) NULL
			, [ORG2_ID] [varchar](12) NULL
			, [ORG9_ID] [varchar](12) NULL
			, [GENDER] [varchar](6) NULL
			, [BIRTH_DATE] [datetime] NULL
			, [FIRST_START_DATE] [datetime] NULL
			, [CURRENT_START_DATE] [datetime] NULL
			, [EMPLOYMENT_STATUS] [varchar](50) NULL
			, [HOME_ADDRESS] [varchar](250) NULL
			, [HOME_CITY] [varchar](150) NULL
			, [HOME_STATE_PROV] [varchar](50) NULL
			, [HOME_ZIP_PC] [varchar](50) NULL
			, [WORK_EMAIL] [varchar](256) NULL
			, CompSTR [varchar](8000)
			, CONSTRAINT UPDATE_PK PRIMARY KEY CLUSTERED ([EMPLOYEE_ID])
		) 

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

		CREATE TABLE #TMP_EXISTING_PERSONNEL
		(
			[EMPLOYEE_ID] [varchar](25) NOT NULL 
			, [SECOND_ID] [varchar](25) NULL
			, [LAST_NAME] [varchar](30) NULL
			, [FIRST_NAME] [varchar](30) NULL
			, [MIDDLE_NAME] [varchar](30) NULL
			, [ORG2_ID] [varchar](12) NULL
			, [ORG9_ID] [varchar](12) NULL
			, [GENDER] [varchar](6) NULL
			, [BIRTH_DATE] [datetime] NULL
			, [FIRST_START_DATE] [datetime] NULL
			, [CURRENT_START_DATE] [datetime] NULL
			, [EMPLOYMENT_STATUS] [varchar](50) NULL
			, [HOME_ADDRESS] [varchar](250) NULL
			, [HOME_CITY] [varchar](150) NULL
			, [HOME_STATE_PROV] [varchar](50) NULL
			, [HOME_ZIP_PC] [varchar](50) NULL
			, [WORK_EMAIL] [varchar](256) NULL
			, CompSTR [varchar](8000)
			, CONSTRAINT EXIST_PK PRIMARY KEY CLUSTERED ([EMPLOYEE_ID])
		)

	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		[ID] [int] IDENTITY(1,1) NOT NULL
		, [EMPLOYEE_ID] [varchar](25) NULL 
		, [MOD_USR_NAME] [varchar](20) NULL
		, [MOD_DATE_TIME] [datetime] NULL
		, [SECOND_ID] [varchar](25) NULL
		, [LAST_NAME] [varchar](30) NULL
		, [FIRST_NAME] [varchar](30) NULL
		, [MIDDLE_NAME] [varchar](30) NULL
		, [GENDER] [varchar](6) NULL
		, [MARITAL_STATUS] [varchar](10) NULL DEFAULT ('Yes')
		, [BIRTH_DATE] [datetime] NULL
		, [FIRST_START_DATE] [datetime] NULL
		, [CURRENT_START_DATE] [datetime] NULL
		, [EMPLOYMENT_STATUS] [varchar](50) NULL
		, [HOME_ADDRESS] [varchar](250) NULL
		, [HOME_CITY] [varchar](150) NULL
		, [HOME_STATE_PROV] [varchar](50) NULL
		, [HOME_ZIP_PC] [varchar](50) NULL
		, [WORK_EMAIL] [varchar](256) NULL
		, [ESTAB_NUM] [varchar](1) NULL
		, [EMPLOYEE_TYPE] [varchar](12) NULL
		, [ORG1_ID] [varchar](12) NULL
		, [ORG2_ID] [varchar](12) NULL
		, [ORG9_ID] [varchar](12) NULL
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
	-- Fix SECOND_ID
	PRINT 'Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111016
	SET	SECOND_ID = RIGHT('00000000' + SECOND_ID, 6)
	WHERE LOG_ID = @PARM_LOGID
		AND SECOND_ID IS NOT NULL
		AND LEN(LTRIM(RTRIM([SECOND_ID]))) < 6

	--===================================================================================================================
	-- Update HOME_STATE_PROV from the EXM_NAVISION.dbo.EXM_ZipCode table
	PRINT 'Update HOME_STATE_PROV from the EXM_NAVISION.dbo.EXM_ZipCode table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.HOME_STATE_PROV = Z.[STATE]
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
		INNER JOIN EXM_NAVISION.dbo.EXM_ZipCode Z ON Z.ZIP_CODE = T.HOME_ZIP_PC COLLATE Latin1_General_100_CI_AS
	WHERE T.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	PRINT 'UPDATE  UPPER LTRIM RTRIM all fields in dbo.EXM_EMPLOYEE_FEED_111016: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111016
	SET	LAST_NAME			= UPPER(LTRIM(RTRIM(LAST_NAME)))
		, FIRST_NAME		= UPPER(LTRIM(RTRIM(FIRST_NAME)))
		, MIDDLE_NAME		= UPPER(LTRIM(RTRIM(MIDDLE_NAME)))
		, GENDER			= UPPER(LTRIM(RTRIM(GENDER)))
		, BIRTH_DATE		= COALESCE(BIRTH_DATE, '1/1/1970')
		, EMPLOYMENT_STATUS	= CASE WHEN EMPLOYMENT_STATUS IS NULL THEN 'Active' ELSE EMPLOYMENT_STATUS END
		, HOME_ADDRESS		= UPPER(LTRIM(RTRIM(HOME_ADDRESS)))
		, HOME_ADDRESS_2	= UPPER(LTRIM(RTRIM(HOME_ADDRESS_2)))
		, HOME_CITY			= UPPER(LTRIM(RTRIM(HOME_CITY)))
		, HOME_STATE_PROV	= UPPER(LTRIM(RTRIM(HOME_STATE_PROV)))
		, WORK_EMAIL		= UPPER(LTRIM(RTRIM(WORK_EMAIL)))
		, DEPT_DESCRIPTION	= UPPER(LTRIM(RTRIM(DEPT_DESCRIPTION)))
		, JOB_DESCRIPTION	= UPPER(LTRIM(RTRIM(JOB_DESCRIPTION)))
	WHERE LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT '2 =	Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111016
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(SECOND_ID, '') IS NULL

	UPDATE T
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.LAST_NAME = T.LAST_NAME
								AND P.FIRST_NAME = T.FIRST_NAME
								AND P.BIRTH_DATE = T.BIRTH_DATE
								AND P.WORK_EMAIL = T.WORK_EMAIL
								AND P.SECOND_ID <> T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(Processedstatus, 0) & 2 = 0

	--===================================================================================================================
	-- 4 = Duplicate record in file
	PRINT '4 = Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F1
	SET F1.ProcessedDate = GETDATE()
		, F1.ProcessedStatus = COALESCE(F1.Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_111016 F1
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_111016 F2 ON F2.SECOND_ID = F1.SECOND_ID 
												AND F2.ID > F1.id
												AND F2.LOG_ID = @PARM_LOGID
	WHERE F1.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111016
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE LOG_ID = @PARM_LOGID 
		AND ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	--===================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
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



	--===================================================================================================================
	-- Update EMPLOYEE_ID based on SECOND_ID from dbo.PERSONNEL
	PRINT 'Update EMPLOYEE_ID based on SECOND_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
									AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus & 30, 0) = 0 -- 2, 4, 8, 16

	--===================================================================================================================
	-- 64 = SECOND_ID does not match based on given criteria.  Need to research and merge.
	PRINT '64 = SECOND_ID does not match based on given criteria.  Need to research and merge.: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 64
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_111016 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.EMPLOYEE_ID IS NULL
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(Processedstatus, 0) = 0
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)

	--===========================================================================================================================================
	-- Get ORG9_ID
	--===========================================================================================================================================
	-- Get Duplicate Client Codes to be excluded in updating the ORG9_ID
	PRINT 'Get Duplicate Client Codes to be excluded in updating the ORG9_ID: ' +CONVERT(VARCHAR(27), GETDATE())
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

	-- SELECT * FROM #TBL_CC_Dups

	--===========================================================================================================================================
	-- 1024 =	Duplicate Client Codes
	PRINT '1024 = Duplicate Client Codes: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.ClientCode
	WHERE T.LOG_ID = @PARM_LOGID


	--===========================================================================================================================================
	-- Pass #1 -- Match the ClientCodes
	--PRINT 'Pass #1 -- Match the ClientCodes: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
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

	--===========================================================================================================================================
	-- Pass #2 -- Match the ORG9_ID with what is in the employee's demographics
	-- PRINT 'Pass #2 -- Match the ORG9_ID with what is in the employee demographics
	-- 128	= Updated ORG9_ID based on current ORG9_ID in the dbo.PERSONNEL table
	UPDATE T
	SET T.ORG9_ID = P.ORG9_ID
		, T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = T.ProcessedStatus + 128
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.ORG9_ID IS NULL

	--===========================================================================================================================================
	-- 32 =	No ORG9_ID 
	PRINT '32 =	No ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111016
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND ORG9_ID IS NULL
		AND EMPLOYEE_ID IS NOT NULL

	-- ============================================================================================================
		-- Prepare to update Personnel records
		-- Create #TMP_UPDATE_PERSONNEL table
	-- ============================================================================================================
	PRINT 'Create #TMP_UPDATE_PERSONNEL table: ' +CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID, GENDER
										, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE, EMPLOYMENT_STATUS, HOME_ADDRESS
										, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, WORK_EMAIL, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, ORG9_ID
				, GENDER
				, BIRTH_DATE
				, FIRST_START_DATE
				, FIRST_START_DATE AS CURRENT_START_DATE
				, EMPLOYMENT_STATUS
				, HOME_ADDRESS + COALESCE(' ' + HOME_ADDRESS_2, '') AS HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, WORK_EMAIL
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					--+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(ORG2_ID,'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(EMPLOYMENT_STATUS,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS + COALESCE(' ' + HOME_ADDRESS_2, '')))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_111016
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NOT NULL

	--SELECT * FROM #TMP_UPDATE_PERSONNEL

	-- ============================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Create #TMP_EXISTING_PERSONNEL table: ' +CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID, GENDER
										, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE, EMPLOYMENT_STATUS, HOME_ADDRESS
										, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, WORK_EMAIL, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, ORG9_ID
				, GENDER
				, BIRTH_DATE
				, FIRST_START_DATE
				, FIRST_START_DATE AS CURRENT_START_DATE
				, EMPLOYMENT_STATUS
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, WORK_EMAIL
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(SECOND_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					--+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(ORG2_ID,'') + '~'
					+ COALESCE(ORG9_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE), '') + '~'
					+ COALESCE(EMPLOYMENT_STATUS,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	--	select * from #TMP_EXISTING_PERSONNEL

	-- ============================================================================================================
	-- Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	-- ============================================================================================================
	PRINT 'Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table:' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= U.SECOND_ID
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		--, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.ORG2_ID				= U.ORG2_ID
		, P.ORG9_ID				= U.ORG9_ID
		, P.GENDER				= U.GENDER
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.HOME_ADDRESS		= U.HOME_ADDRESS
		, P.HOME_CITY			= U.HOME_CITY
		, P.HOME_STATE_PROV		= U.HOME_STATE_PROV
		, P.HOME_ZIP_PC			= U.HOME_ZIP_PC
		, P.WORK_EMAIL			= U.WORK_EMAIL
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID

	--===================================================================================================================
	-- 1 = UPDATED Record
	PRINT '1 = UPDATED Record: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 1
		, T.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_111016 T
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	PRINT 'INSERT new employees to dbo.PERSONNEL table: ' +CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, MARITAL_STATUS, BIRTH_DATE, FIRST_START_DATE
									, CURRENT_START_DATE, EMPLOYMENT_STATUS, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, WORK_EMAIL
									, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')			AS SECOND_ID
				, NULLIF(LAST_NAME, '')			AS LAST_NAME
				, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')		AS MIDDLE_NAME
				, NULLIF(GENDER,'')				AS GENDER
				, 'Yes'							AS MARITAL_STATUS
				, NULLIF(BIRTH_DATE, '')		AS BIRTH_DATE
				, NULLIF(FIRST_START_DATE, '')	AS FIRST_START_DATE
				, NULLIF(FIRST_START_DATE, '')	AS CURRENT_START_DATE
				, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
				, NULLIF(HOME_ADDRESS + COALESCE(' ' + HOME_ADDRESS_2, ''), '')		AS HOME_ADDRESS
				, NULLIF(HOME_CITY, '')			AS HOME_CITY
				, NULLIF(HOME_STATE_PROV, '')	AS HOME_STATE_PROV
				, NULLIF(HOME_ZIP_PC, '')		AS HOME_ZIP_PC
				, NULLIF(WORK_EMAIL, '')		AS WORK_EMAIL
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID					AS ORG1_ID
				, ORG2_ID						AS ORG2_ID
				, ORG9_ID						AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_111016
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 94 = 0 -- Don't include error codes 2,4,8,16 & 64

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

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, MARITAL_STATUS, BIRTH_DATE, FIRST_START_DATE
									, CURRENT_START_DATE, EMPLOYMENT_STATUS, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, WORK_EMAIL, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID
					, MOD_USR_NAME
					, MOD_DATE_TIME
					, SECOND_ID
					, LAST_NAME
					, FIRST_NAME
					, MIDDLE_NAME
					, GENDER
					, MARITAL_STATUS
					, BIRTH_DATE
					, FIRST_START_DATE
					, CURRENT_START_DATE
					, EMPLOYMENT_STATUS
					, HOME_ADDRESS
					, HOME_CITY
					, HOME_STATE_PROV
					, HOME_ZIP_PC
					, WORK_EMAIL
					, ORG1_ID
					, ORG2_ID
					, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END
	--select * from #TMP_NEW_PERSONNEL

	--===========================================================================================================================================
	-- 256 = Added new Employees into Personnel table.
	PRINT '256 = Added new Employees into Personnel table: ' +CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 256
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_111016  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.EMPLOYEE_ID IS NULL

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
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_111016 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND COALESCE(T.ProcessedStatus, 0) & 64 <> 64
		AND T.EMPLOYEE_ID IS NULL

	-- 0 = Processed successfully
	PRINT '0 = Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_111016
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND ProcessedStatus IS NULL

	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	DECLARE @VAR_Effective_Date	DATETIME
	SET @VAR_Effective_Date		= GETDATE()

	--=============================================================================================================
	--	Start DEPARTMENT and POSITION process
	--  Create #TMP_FEED_DEPT_JOB table
	--=============================================================================================================
	PRINT 'Create #TMP_FEED_DEPT_JOB table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_FEED_DEPT_JOB
		SELECT	EMPLOYEE_ID
				, DEPT_DESCRIPTION AS DEPARTMENT
				, JOB_DESCRIPTION AS JOB
		FROM dbo.EXM_EMPLOYEE_FEED_111016
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus & 94, 0) = 0 -- 2, 4, 8, 16, 64

		--SELECT * FROM #TMP_FEED_DEPT_JOB

	--=============================================================================================================
	--	Start DEPARTMENT process
	--  Insert into dbo.TASKDEF new DEPARTMENTs if they do not currently exist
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
				LEFT OUTER JOIN dbo.TASKDEF TD ON LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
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
			INNER JOIN dbo.TASKDEF PD ON PD.T0 = '111016'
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
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = '111016'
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
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = '111016'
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
		DECLARE @Output_Name		VARCHAR(50)
				, @EmailSubject		VARCHAR(255)
				, @EmailTO			VARCHAR(500)
				, @EmailCC			VARCHAR(500)
				, @EmailBC			VARCHAR(500)
				, @EmailProfileName	VARCHAR(255)
				, @EmailFrom		VARCHAR(255)
				, @EmailImportance	VARCHAR(40)
				, @EmailSensitivity	VARCHAR(40)
				, @tableHTML		NVARCHAR(MAX)
				, @ReportCount		VARCHAR(40)
				, @256Count			VARCHAR(40)
				, @SourceFileName	VARCHAR(128)

		SET @SourceFileName = '\\mercator\CDF\Incoming\DukeEnergy\Demographics'

	--===================================================================================================================
		SET @Output_Name = 'Duke_Energy_Demographics'

		-- 2	= Bad SECOND_ID
		-- 4	= Duplicate record in file
		-- 8	= No LAST_NAME or FIRST_NAME
		-- 16	= Duplicate SECOND_ID in Personnel table
		-- 64	= SECOND_ID does not match based on given criteria.  Need to research and merge.
		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_111016
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus & 94 <> 0)

		-- 256 = Added new Employees into Personnel table.
		SET @256Count = (	SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_111016
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus &  256 = 256)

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
				N'<H1><u>Duke Energy Demographic Update Errors</u></H1>'
				+ N'<H4>The following errors were observed by the Duke Energy Demographic update.<br>'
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
									+ CASE	WHEN PROCESSEDSTATUS &  64	 = 64	THEN 'SECOND_ID does not match based on given criteria.  Need to research and merge'	ELSE ' ' END 
									AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_111016
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus & 94 <> 0
						) T	
						ORDER BY EMPLOYEE_ID
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

				+ N'</table>'
				+ N'<H4>Count of Records: ' + @ReportCount + '<br>'
				+ N'<H4>Count of Records of new Employee(s) added to the Personnel table: ' + @256Count + '<br>'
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
/*
	--===================================================================================================================
		SET @Output_Name = 'DukeEnergy_Missing_Facilities'

		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_111016
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus & 1056 <> 0)
							--	Since this is a daily SP, only send out on Mondays
								--AND DATEPART(WEEKDAY, GETDATE()) = 2)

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
				N'<H1><u>Duke Energy Demographic No Facility Errors</u></H1>'
				+ N'<H4>The following Facility(s) are not in Navision from Duke Energy Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>ClientCode</th>'
				+ N'<th>Location</th>'
				+ N'<th>Employee CT</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'		AS "@style",
								COALESCE(ClientCode, '')	AS "td"	, '',
								COALESCE(ORG9_NAME, '')		AS "td"	, '',
								COALESCE(EMP_CT, '')		AS "td"	, '',
								COALESCE(ProcessStatus, '')	AS "td"	, ''
						FROM 
						(
							SELECT	ClientCode
									, ORG9_NAME
									, COUNT(*) AS EMP_CT
									, CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'No ORG9_ID' ELSE ' ' END 
									+ CASE	WHEN PROCESSEDSTATUS &  1024 = 1024	THEN 'Duplicate Client Codes, could not update the ORG9_ID'	ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_111016
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus & 1056 <> 0
							GROUP BY ClientCode
									, ORG9_NAME
									, PROCESSEDSTATUS &  32
									, PROCESSEDSTATUS &  1024
						) T	
						ORDER BY ORG9_NAME
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

				+ N'</table>'
				+ N'<H4>Count of Records: ' + @ReportCount + '<br>'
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
*/
END




GO


