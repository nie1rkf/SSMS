USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 10/2/2023
-- Description:	Stored procedure to process Palm Beach County file.
-- ======================================================================================================================
CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_203159]
	@PARM_LOGID	INT
AS
BEGIN
	SET NOCOUNT ON;
	-- ======================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= UPDATED Record
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file
	-- 8		= No LAST_NAME or FIRST_NAME
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table
	-- 128		= No ClientCode so updated ORG9_ID with current demographic ORG9_ID
	-- 256		= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- 512		= Employee could not be matched - re-process
	-- 1024		= 
	-- >= 16384	= Do not reuse - records manually set
	-- ======================================================================================================================

	--DECLARE @PARM_LOGID INT
	--SET @PARM_LOGID = 4

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 203159
	DECLARE	@VAR_ORG9_ID		VARCHAR(12)	-- 236856
	DECLARE @VAR_ORG9_NAME		VARCHAR(50) -- 'PALM BEACH COUNTY'

	SET @VAR_CurrentUser	= 'PBC_Demo'			-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'			-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '203159'				-- Default ORG2_ID
	SET @VAR_ORG9_ID		= '236856'				-- Default ORG9_ID
	SET @VAR_ORG9_NAME		= 'PALM BEACH COUNTY'	-- Default ORG9_NAME
	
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
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
		[MARITAL_STATUS] [varchar](10) NULL DEFAULT ('Yes'),
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[ORG1_NUM] [char](1) NULL DEFAULT ('1'),
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_NUM] [char](1) NULL DEFAULT ('2'),
		[ORG2_ID] [varchar](12) NULL,
		[ORG9_NUM] [char](1) NULL DEFAULT ('9'),
		[ORG9_ID] [varchar](12) NULL,
	)
	
	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [LAST_NAME] [varchar](30) 
		, [FIRST_NAME] [varchar](30) 
		, [MIDDLE_NAME] [varchar](30) 
		, [ORG2_ID] [varchar](12) 
		, [ORG9_ID] [varchar](12) 
		, [GENDER] [varchar](6) 
		, [BIRTH_DATE] [datetime] 
		, [EMPLOYMENT_STATUS] [varchar](12) 
		, CompSTR [varchar](8000)
	) 
	
	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [LAST_NAME] [varchar](30) 
		, [FIRST_NAME] [varchar](30) 
		, [MIDDLE_NAME] [varchar](30) 
		, [ORG2_ID] [varchar](12) 
		, [ORG9_ID] [varchar](12) 
		, [GENDER] [varchar](6) 
		, [BIRTH_DATE] [datetime] 
		, [EMPLOYMENT_STATUS] [varchar](12) 
		, CompSTR [varchar](8000)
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
	
	UPDATE dbo.EXM_EMPLOYEE_FEED_203159
	SET LAST_NAME			= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME		= LTRIM(RTRIM(FIRST_NAME))
		, MIDDLE_NAME		= LTRIM(RTRIM(MIDDLE_NAME))
		, FACILITY_CODE		= @VAR_ORG9_ID
		, FACILITY_NAME		= @VAR_ORG9_NAME
		, SENIORITY_DATE	= CASE WHEN SENIORITY_DATE = '1899-12-30 00:00:00.000'		THEN NULL ELSE SENIORITY_DATE END
		, FIRST_START_DATE	= CASE WHEN FIRST_START_DATE = '1899-12-30 00:00:00.000'	THEN NULL ELSE FIRST_START_DATE END
		, LAST_WORKED_DATE	= CASE WHEN LAST_WORKED_DATE = '1899-12-30 00:00:00.000'	THEN NULL ELSE LAST_WORKED_DATE END
		, GENDER			= CASE WHEN GENDER IN ('F', 'Female') THEN 'Female' ELSE 'Male' END
		, EMPLOYMENT_STATUS	= 'Active'
		, DEPARTMENT		= LEFT(REPLACE(DEPARTMENT, '''', ''), 50)
		, JOB				= LEFT(REPLACE(JOB, '''', ''), 50)
	WHERE LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	UPDATE dbo.EXM_EMPLOYEE_FEED_203159
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 2
	WHERE NULLIF(REPLACE(SECOND_ID, 0, ''), '') IS NULL
		AND LOG_ID = @PARM_LOGID

	-- Update PERSONNEL SECOND_ID to what came in the feed based on the criteria set below
	--===========================================================================================================================================
	UPDATE P
	SET P.SECOND_ID = T.SECOND_ID
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_203159 T ON P.ORG2_ID = T.ORG2_ID
												AND P.LAST_NAME = T.LAST_NAME
												AND P.FIRST_NAME = T.FIRST_NAME
												AND P.BIRTH_DATE = T.BIRTH_DATE
												AND P.GENDER = T.GENDER
												AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(Processedstatus, 0) & 2 <> 2
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 4 = Duplicate record in file
	UPDATE T
	SET T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_203159 T
			INNER JOIN 	
				(
					SELECT	LOG_ID
							, SECOND_ID
					FROM dbo.EXM_EMPLOYEE_FEED_203159
					GROUP BY LOG_ID
							, SECOND_ID
					HAVING COUNT(SECOND_ID) > 1
				) DUP ON DUP.LOG_ID = T.LOG_ID
					AND DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_203159
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_203159 T
		INNER JOIN
			(
				SELECT	ORG2_ID
						, SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = @VAR_ORG2_ID
					AND SECOND_ID IS NOT NULL
				GROUP BY ORG2_ID
						, SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.ORG2_ID = T.ORG2_ID
				AND DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	--===========================================================================================================================================
	UPDATE T
	SET T.EMPLOYEE_ID = X.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_203159 T
		INNER JOIN dbo.PERSONNEL X ON T.SECOND_ID = X.SECOND_ID
								AND X.ORG2_ID = @VAR_ORG2_ID
	WHERE COALESCE(T.ProcessedStatus, 0) = 0
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_NEW_PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ESTAB_NUM
									, EMPLOYMENT_STATUS, EMPLOYEE_TYPE, GENDER, BIRTH_DATE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser			AS MOD_USR_NAME
				, GETDATE()					AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')		AS SECOND_ID
				, NULLIF(LAST_NAME, '')		AS LAST_NAME
				, NULLIF(FIRST_NAME, '')	AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')	AS MIDDLE_NAME
				, '9'						AS ESTAB_NUM
				, 'Active'					AS EMPLOYMENT_STATUS
				,'Employee'					AS EMPLOYEE_TYPE
				, NULLIF(GENDER, '')		AS GENDER
				, NULLIF(BIRTH_DATE, '')	AS BIRTH_DATE
				, @VAR_ORG1_ID				AS ORG1_ID
				, ORG2_ID					AS ORG2_ID
				, FACILITY_CODE				AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_203159
		WHERE EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16
			AND LOG_ID = @PARM_LOGID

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

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ESTAB_NUM
									, EMPLOYMENT_STATUS, EMPLOYEE_TYPE, GENDER, BIRTH_DATE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ESTAB_NUM
					, EMPLOYMENT_STATUS, EMPLOYEE_TYPE, GENDER, BIRTH_DATE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END
	--===========================================================================================================================================
	-- 64 = New Employee added to Personnel Table
	--===========================================================================================================================================
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_203159  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	INSERT INTO #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID, GENDER, BIRTH_DATE, EMPLOYMENT_STATUS, CompSTR) 
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, FACILITY_CODE
				, GENDER
				, BIRTH_DATE
				, EMPLOYMENT_STATUS
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FACILITY_CODE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(BIRTH_DATE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') AS CompSTR
		FROM dbo.EXM_EMPLOYEE_FEED_203159
		WHERE COALESCE(ProcessedStatus, 0) & 94 = 0  -- Do not include 2, 4, 8, 16, 64
			AND LOG_ID = @PARM_LOGID		

	--===========================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID, GENDER, BIRTH_DATE, EMPLOYMENT_STATUS, CompSTR) 
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, ORG9_ID
				, GENDER
				, BIRTH_DATE
				, EMPLOYMENT_STATUS
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(BIRTH_DATE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') AS CompSTR
		FROM dbo.PERSONNEL P
		WHERE P.ORG2_ID = @VAR_ORG2_ID

	--===========================================================================================================================================
	-- Compare the ##TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	--===========================================================================================================================================
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SECOND_ID			= F.SECOND_ID		
		, P.LAST_NAME			= F.LAST_NAME		
		, P.FIRST_NAME			= F.FIRST_NAME		
		, P.MIDDLE_NAME			= F.MIDDLE_NAME		
		, P.ORG2_ID				= F.ORG2_ID			
		, P.ORG9_ID				= F.ORG9_ID			
		, P.GENDER				= F.GENDER			
		, P.BIRTH_DATE			= F.BIRTH_DATE		
		, P.EMPLOYMENT_STATUS	= F.EMPLOYMENT_STATUS
	FROM dbo.PERSONNEL P
		INNER JOIN
			(
					SELECT	U.EMPLOYEE_ID
							, U.SECOND_ID
							, U.LAST_NAME
							, U.FIRST_NAME
							, U.MIDDLE_NAME
							, U.ORG2_ID
							, U.ORG9_ID
							, U.GENDER
							, U.BIRTH_DATE
							, U.EMPLOYMENT_STATUS
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
	
	--=============================================================================================================
	-- 1 = UPDATED Record
	UPDATE F
	SET F.ProcessedStatus = 1
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_203159 F
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = F.EMPLOYEE_ID
	WHERE COALESCE(F.ProcessedStatus, 0) = 0
		AND LOG_ID = @PARM_LOGID
	
	--=============================================================================================================
	-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL where the employee does not exist in the staging table
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_203159 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16 
		AND COALESCE(P.EMPLOYMENT_STATUS, '') <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	-- 512 = Employee could not be matched - re-process
	UPDATE dbo.EXM_EMPLOYEE_FEED_203159
	SET ProcessedStatus = 512
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND EMPLOYEE_ID IS NULL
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
				, DEPARTMENT
				, JOB
		FROM dbo.EXM_EMPLOYEE_FEED_203159
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus & 30, 0) = 0 -- Don't include error codes 2, 4, 8, 16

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
		, P.MOD_DATE_TIME = @VAR_Effective_Date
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
	--===========================================================================================================================================
	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_203159
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND ProcessedStatus IS NULL

	--===========================================================================================================
	-- Send email to create ticket to DMS
	--===========================================================================================================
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
			, @SourceFileName	VARCHAR(255)
	--===========================================================================================================================================
	--  DECLARE and set variables for email parameters
	--===========================================================================================================================================
	SET @Output_Name = 'PBC_Demographics'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_203159
						WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus <> 0
							AND (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  512 = 512))

	SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_203159 WHERE id = @PARM_LOGID)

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
			N'<H1><u>Palm Beach County Demographic Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the Palm Beach County Demographic update.<br>'
			+ N'<H4>File Name ' + @SourceFileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th><b>EMPLOYEE_ID</b></th>'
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
								, FACILITY_CODE AS ORG9_ID
								, LAST_NAME
								, FIRST_NAME
								, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad or Conflicting SECOND_ID'					ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'						ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'					ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'		ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  512	 = 512	THEN 'Employee could not be matched - re-process'	ELSE ' ' END AS ProcessStatus
						FROM dbo.EXM_EMPLOYEE_FEED_203159 T
						WHERE LOG_ID = @PARM_LOGID
							AND ProcessedStatus <> 0
							AND (ProcessedStatus &  2 = 2
								OR ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  512 = 512)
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

