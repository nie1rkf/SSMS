USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--=======================================================================================================================================================
-- Author:		Randy Frain
-- Create date: 12/18/2025
-- Description:	NEW Stored procedure to process Arcosa Demographic Feed
--=======================================================================================================================================================
/*
CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_165822]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;
*/
	DECLARE @PARM_LOGID	INT
	SET @PARM_LOGID	= (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_165822)

	-- =============================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= Bad or No Birthdate
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file
	-- 8		= Reject if LAST_NAME or FIRST_NAME is missing
	-- 16		= Duplicate SECOND_ID in Personnel table
	-- 32		= No ORG9_ID
	-- 64		= New Employee added to Personnel Table	
	-- 128		= Updated current employees
	-- 1024		= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================================================================

	DECLARE	@VAR_CurrentUser	VARCHAR(20)	-- MOD_USER_NAME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Default ORG1_ID
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID

	SET @VAR_CurrentUser = 'Arcosa_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '165822'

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
		ID						INT IDENTITY(1,1) NOT NULL
		, EMPLOYEE_ID			VARCHAR(25) NULL
		, MOD_USR_NAME			VARCHAR(20) NULL
		, MOD_DATE_TIME			DATETIME NULL
		, SECOND_ID				VARCHAR(25) NULL
		, LAST_NAME				VARCHAR(30) NULL
		, FIRST_NAME			VARCHAR(30) NULL
		, MIDDLE_NAME			VARCHAR(30) NULL
		, NICKNAME				VARCHAR(30) NULL
		, BIRTH_DATE			DATETIME DEFAULT CONVERT(DATETIME,'19700101',0)
		, GENDER				VARCHAR(6) NULL DEFAULT ('Male')
		, EMPLOYMENT_STATUS		VARCHAR(12) NULL
		, FIRST_START_DATE		DATETIME NULL
		, CURRENT_START_DATE	DATETIME NULL
		, SUPERVISOR_ID			VARCHAR(25) NULL
		, ESTAB_NUM				VARCHAR(1) NULL
		, EMPLOYEE_TYPE			VARCHAR(12) NULL
		, ORG1_ID				VARCHAR(12) NULL
		, ORG2_ID				VARCHAR(12) NULL
		, ORG9_ID				VARCHAR(12) NULL
	)

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, SECOND_ID				VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, MIDDLE_NAME			VARCHAR(30)
		, NICKNAME				VARCHAR(30)
		, ORG2_ID				VARCHAR(21)
		, ORG9_ID				VARCHAR(21)
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6)
		, EMPLOYMENT_STATUS		VARCHAR(12) NULL
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, SUPERVISOR_ID			VARCHAR(25)
		, ESTAB_NUM				VARCHAR(1)
		, EMPLOYEE_TYPE			VARCHAR(12)
		, CompSTR				VARCHAR(8000)
	)

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, SECOND_ID				VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, MIDDLE_NAME			VARCHAR(30)
		, NICKNAME				VARCHAR(30)
		, ORG2_ID				VARCHAR(21)
		, ORG9_ID				VARCHAR(21)
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6)
		, EMPLOYMENT_STATUS		VARCHAR(12) NULL
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, SUPERVISOR_ID			VARCHAR(25)
		, ESTAB_NUM				VARCHAR(1)
		, EMPLOYEE_TYPE			VARCHAR(12)
		, CompSTR				VARCHAR(8000)
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_FEED_DEPT_JOB'))
	DROP TABLE #TMP_FEED_DEPT_JOB;

	CREATE TABLE #TMP_FEED_DEPT_JOB
	(
		EMPLOYEE_ID		VARCHAR(25)
		, JOB			VARCHAR(50)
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

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_165822
	SET	SECOND_ID			= NULLIF(RIGHT(REPLICATE('0', 7) + SECOND_ID, 7), '')
		, LAST_NAME			= NULLIF(LAST_NAME,'')
		, FIRST_NAME		= NULLIF(FIRST_NAME,'')
		, MIDDLE_NAME		= NULLIF(MIDDLE_NAME,'')
		, NICKNAME			= NULLIF(NICKNAME,'')
		, FACILITY_CODE		= NULLIF(FACILITY_CODE,'')
		, FACILITY_NAME		= NULLIF(FACILITY_NAME,'')
		, BUSINESS_UNIT		= NULLIF(BUSINESS_UNIT,'')
		, BIRTH_DATE		= NULLIF(BIRTH_DATE,'')
		, GENDER			= NULLIF(GENDER,'')
		, CURRENT_START_DATE = NULLIF(CURRENT_START_DATE,'')	
		, SUPERVISOR_ID		= NULLIF(RIGHT(REPLICATE('0', 7) + SUPERVISOR_ID, 7), '')
		, JOB_CODE			= NULLIF(JOB_CODE,'')
		, JOB_DESCRIPTION	= NULLIF(JOB_DESCRIPTION,'')
	WHERE LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- 1	= Bad or No Birthdate
	Print 'Bad or No Birthdate ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_165822
	SET BIRTH_DATE = NULL
		, ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1
	WHERE LOG_ID = @PARM_LOGID
		AND YEAR(BIRTH_DATE) <= 1900

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	PRINT '2 =	Conflicting or BAD SecondID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_165822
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
	FROM dbo.EXM_EMPLOYEE_FEED_165822 F1
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_165822 F2 ON F2.SECOND_ID = F1.SECOND_ID 
												AND F2.ID > F1.id
	WHERE F1.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_165822
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	--===========================================================================================================================================
	-- 512 = Duplicate record based on the LAST_NAME, FIRST_NAME, BIRTH_DATE exists in the PERSONNEL table
	PRINT 'Duplicate record based on the LAST_NAME, FIRST_NAME, BIRTH_DATE exists in the PERSONNEL table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.Processedstatus, 0) + 512
	FROM dbo.EXM_EMPLOYEE_FEED_165822 T
		INNER JOIN
			(
				SELECT  ORG2_ID
						, LAST_NAME
						, FIRST_NAME
						, BIRTH_DATE
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = @VAR_ORG2_ID
				GROUP BY ORG2_ID
						, LAST_NAME
						, FIRST_NAME
						, BIRTH_DATE
				HAVING COUNT(*) > 1
			) X ON  X.ORG2_ID     = T.ORG2_ID
				AND X.LAST_NAME   = T.LAST_NAME
				AND X.FIRST_NAME  = T.FIRST_NAME
				AND X.BIRTH_DATE  = T.BIRTH_DATE
	WHERE T.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE
	--PRINT 'Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.MOD_DATE_TIME = GETDATE()
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.SECOND_ID = T.SECOND_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_165822 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(ProcessedStatus, 0) & 15 = 0 -- NOT 1, 2, 4, 8
		AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)

	--===================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_165822 T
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

	--===========================================================================================================================================
	-- Get ORG9_ID
	--===========================================================================================================================================
	PRINT 'Get ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	-- Get Duplicate Client Codes to be excluded in updating the ORG9_ID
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
				--AND Inactive = 0
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	--===========================================================================================================================================
	-- 1024 =	Duplicate Client Codes
	PRINT '1024 =	Duplicate Client Codes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	FROM dbo.EXM_EMPLOYEE_FEED_165822 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.FACILITY_CODE
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Pass #1 -- Match the ClientCodes
	PRINT 'Pass #1 -- Match the ClientCodes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_165822 T
		INNER JOIN #TBL_CC_Dups C1
			INNER JOIN
				(
					SELECT	ClientCode
					FROM #TBL_CC_Dups 
					GROUP BY ClientCode
					HAVING COUNT(*) = 1
				) CC ON CC.ClientCode = C1.ClientCode
			ON C1.ClientCode = T.FACILITY_CODE		
	WHERE T.LOG_ID = @PARM_LOGID
		AND NULLIF(T.ORG9_ID, '') IS NULL
		AND COALESCE(ProcessedStatus & 1024, 0) <> 1024

	--===========================================================================================================================================
	-- 32 =	No ORG9_ID
	PRINT '32 =	No ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_165822
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(ORG9_ID, '') IS NULL
		AND COALESCE(Processedstatus & 1024, 0) <> 1024
	--===========================================================================================================================================
	-- END Get ORG9_ID
	--===========================================================================================================================================
	--===========================================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	--===========================================================================================================================================
	PRINT 'Update EMPLOYEE_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = X.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_165822 T
		INNER JOIN dbo.PERSONNEL X ON X.SECOND_ID = T.SECOND_ID
								AND X.ORG2_ID = T.ORG2_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) & 31 = 0	--NOT 1, 2, 4, 8, 16

	--===========================================================================================================================================
	-- Update SUPERVISOR_ID from dbo.PERSONNEL
	--===========================================================================================================================================
	PRINT 'Update SUPERVISOR_ID from dbo.PERSONNEL: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.SUPERVISOR_XID = X.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_165822 T
		INNER JOIN dbo.PERSONNEL X ON X.SECOND_ID = T.SUPERVISOR_ID
								AND X.ORG2_ID = T.ORG2_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) & 31 = 0	--NOT 1, 2, 4, 8, 16

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	PRINT 'All new employees to dbo.PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS
			, FIRST_START_DATE, CURRENT_START_DATE, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser					AS MOD_USR_NAME
				, GETDATE()							AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')				AS SECOND_ID
				, NULLIF(LAST_NAME, '')				AS LAST_NAME
				, NULLIF(FIRST_NAME, '')			AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')			AS MIDDLE_NAME
				, NULLIF(NICKNAME, '')				AS NICKNAME
				, NULLIF(BIRTH_DATE, '')			AS BIRTH_DATE
				, COALESCE(GENDER, 'Male')			AS GENDER
				, 'Active'							AS EMPLOYMENT_STATUS
				, NULLIF(CURRENT_START_DATE, '')	AS FIRST_START_DATE
				, NULLIF(CURRENT_START_DATE, '')	AS CURRENT_START_DATE
				, NULLIF(SUPERVISOR_XID, '')		AS SUPERVISOR_ID
				, '9'								AS ESTAB_NUM
				, 'Employee'						AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID						AS ORG1_ID
				, ORG2_ID							AS ORG2_ID
				, ORG9_ID							AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_165822
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 31 = 0 -- Don't include error codes 1, 2, 4, 8, 16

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER
					, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, BIRTH_DATE, GENDER
					, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	--===========================================================================================================================================
	-- 64 = New Employee added to Personnel Table
	PRINT '64 = New Employee added to Personnel Table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_165822  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	PRINT 'Update demographic information for all employees in the Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, ORG2_ID, ORG9_ID, BIRTH_DATE, GENDER
									, EMPLOYMENT_STATUS, FIRST_START_DATE , CURRENT_START_DATE, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, SUPERVISOR_ID
				, ESTAB_NUM
				, EMPLOYEE_TYPE
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ESTAB_NUM))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYEE_TYPE))),'') AS CompSTR
		FROM
		(
			SELECT	T.EMPLOYEE_ID						AS EMPLOYEE_ID
					, NULLIF(T.SECOND_ID, '')			AS SECOND_ID
					, NULLIF(T.LAST_NAME, '')			AS LAST_NAME
					, NULLIF(T.FIRST_NAME, '')			AS FIRST_NAME
					, NULLIF(T.MIDDLE_NAME, '')			AS MIDDLE_NAME
					, NULLIF(T.NICKNAME, '')			AS NICKNAME
					, T.ORG2_ID							AS ORG2_ID
					, NULLIF(T.ORG9_ID,'')				AS ORG9_ID
					, NULLIF(T.BIRTH_DATE, '')			AS BIRTH_DATE
					, COALESCE(T.GENDER, 'Male')		AS GENDER
					, 'Active'							AS EMPLOYMENT_STATUS
					, NULLIF(T.CURRENT_START_DATE, '')	AS FIRST_START_DATE
					, NULLIF(T.CURRENT_START_DATE, '')	AS CURRENT_START_DATE
					, NULLIF(T.SUPERVISOR_XID, '')		AS SUPERVISOR_ID
					, '9'								AS ESTAB_NUM
					, 'Employee'						AS EMPLOYEE_TYPE
			FROM dbo.EXM_EMPLOYEE_FEED_165822 T
			WHERE T.LOG_ID = @PARM_LOGID		
				AND COALESCE(T.ProcessedStatus, 0) & 95 = 0  -- Do not include 1, 2, 4, 8, 16, 64
		) X

		--SELECT * FROM #TMP_UPDATE_PERSONNEL

	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME, ORG2_ID, ORG9_ID, BIRTH_DATE, GENDER
										, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE, SUPERVISOR_ID, ESTAB_NUM, EMPLOYEE_TYPE, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, SUPERVISOR_ID
				, ESTAB_NUM
				, EMPLOYEE_TYPE
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ESTAB_NUM))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYEE_TYPE))),'')	AS CompSTR
		FROM		
		(
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(NICKNAME,'')			AS NICKNAME
					, NULLIF(ORG2_ID,'')			AS ORG2_ID
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(GENDER,'')				AS GENDER
					, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
					, NULLIF(FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(CURRENT_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(SUPERVISOR_ID,'')		AS SUPERVISOR_ID
					, NULLIF(ESTAB_NUM,'')			AS ESTAB_NUM
					, NULLIF(EMPLOYEE_TYPE,'')		AS EMPLOYEE_TYPE
			FROM dbo.PERSONNEL P
			WHERE P.ORG2_ID = @VAR_ORG2_ID
		) X

		--SELECT * FROM #TMP_EXISTING_PERSONNEL

	BEGIN TRANSACTION 
		UPDATE P
		SET	P.MOD_USR_NAME			= @VAR_CurrentUser
			, P.MOD_DATE_TIME		= GETDATE()
			, P.LAST_NAME			= U.LAST_NAME
			, P.FIRST_NAME			= U.FIRST_NAME
			, P.MIDDLE_NAME			= U.MIDDLE_NAME
			, P.NICKNAME			= U.NICKNAME
			, P.ORG2_ID				= U.ORG2_ID
			, P.ORG9_ID				= CASE WHEN U.ORG9_ID IS NULL THEN P.ORG9_ID ELSE U.ORG9_ID END
			, P.BIRTH_DATE			= U.BIRTH_DATE
			, P.GENDER				= U.GENDER
			, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
			, P.FIRST_START_DATE	= U.FIRST_START_DATE
			, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
			, P.SUPERVISOR_ID		= U.SUPERVISOR_ID
			, P.ESTAB_NUM			= U.ESTAB_NUM
			, P.EMPLOYEE_TYPE		= U.EMPLOYEE_TYPE
		FROM dbo.PERSONNEL P
			INNER JOIN #TMP_UPDATE_PERSONNEL U
				INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					ON U.EMPLOYEE_ID = P.EMPLOYEE_ID
					AND  U.CompSTR <> E.CompSTR
	COMMIT
	--===========================================================================================================================================
	-- END Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================

	--=============================================================================================================
	-- 128 = Updated current employees
	PRINT '128 = Updated current employees: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F
	SET F.ProcessedStatus = COALESCE(F.ProcessedStatus, 0) + 128
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_165822 F
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = F.EMPLOYEE_ID
	WHERE LOG_ID = @PARM_LOGID

	--=============================================================================================================
	-- Update EMPLOYMENT_STATUS	= 'NLE' if they are not it the FEED table
	PRINT 'Update EMPLOYMENT_STATUS	= NLE if they are not it the FEED table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_165822 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	--===========================================================================================================================================
	-- 0 = Processed successfully
	PRINT '0 = Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_165822
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND ProcessedStatus IS NULL

	--=============================================================================================================
	--  Create #TMP_FEED_DEPT_JOB table
	PRINT 'Create #TMP_FEED_DEPT_JOB table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_FEED_DEPT_JOB (EMPLOYEE_ID, JOB)
		SELECT EMPLOYEE_ID, JOB_DESCRIPTION
		FROM EXM_EMPLOYEE_FEED_165822
		WHERE LOG_ID = @PARM_LOGID

	--SELECT * FROM #TMP_FEED_DEPT_JOB

	-- ============================================================================================================
	-- Start POSITION process
	-- ============================================================================================================
	DECLARE @VAR_Effective_Date	DATETIME
	SET @VAR_Effective_Date		= GETDATE()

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
	--PRINT 'Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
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
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new position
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
	--  DECLARE and set variables for email parameters
	--===========================================================================================================================================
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

		SET @Output_Name = 'Arcosa_Demographics'

		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_165822
							WHERE (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  512 = 512)
								AND LOG_ID = @PARM_LOGID)

		SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_165822 WHERE id = @PARM_LOGID)

		-- Find all errors with the exception of 32 (no ORG9_ID)
		IF @ReportCount > 0
			AND 
			EXISTS	(	SELECT	* 
						FROM dbo.EXM_QC_DESTINATION 
						WHERE Output_Server = @@SERVERNAME 
							AND Output_Name = @Output_Name 
							AND Output_Type = 'Email'
							AND GETDATE() BETWEEN Start_Date AND End_Date 
							AND Deleted = 0)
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
				N'<H1><u>Arcosa Demographic Update Errors</u></H1>'
				+ N'<H4>The following errors were observed by the Arcosa Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>EMPLOYEE_ID</th>'
				+ N'<th>SECOND_ID</th>'
				+ N'<th>ORG2_ID</th>'
				+ N'<th>ORG9_ID</th>'
				+ N'<th>ClientCode</th>'
				+ N'<th>LAST_NAME</th>'
				+ N'<th>FIRST_NAME</th>'
				+ N'<th>MIDDLE_NAME</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
								COALESCE(SECOND_ID, '')			AS "td"	, '',
								COALESCE(ORG2_ID, '')			AS "td"	, '',
								COALESCE(ORG9_ID, '')			AS "td"	, '',
								COALESCE(ClientCode, '')		AS "td"	, '',
								COALESCE(LAST_NAME, '')			AS "td"	, '',
								COALESCE(FIRST_NAME, '')		AS "td"	, '',
								COALESCE(MIDDLE_NAME, '')		AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	EMPLOYEE_ID
									, SECOND_ID
									, ORG2_ID
									, ORG9_ID
									, FACILITY_CODE AS ClientCode
									, LAST_NAME
									, FIRST_NAME
									, MIDDLE_NAME
									, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad or Conflicting SECOND_ID'				ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'					ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'				ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'	ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  512	 = 512	THEN 'Duplicate record in Personnel table'		ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_165822 T
							WHERE (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  512 = 512)
								AND LOG_ID = @PARM_LOGID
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

		-- Find error 32 (no ORG9_ID) or 1024 (Duplicate Client Codes, could not update the ORG9_ID)
		SET @ReportCount = (SELECT COUNT(DISTINCT FACILITY_CODE) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_165822
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus & 1056 <> 0)

		SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_165822 WHERE id = @PARM_LOGID)

		IF @ReportCount > 0
			AND 
			EXISTS	(	SELECT	* 
						FROM dbo.EXM_QC_DESTINATION 
						WHERE Output_Server = @@SERVERNAME 
							AND Output_Name = @Output_Name 
							AND Output_Type = 'Email'
							AND GETDATE() BETWEEN Start_Date AND End_Date 
							AND Deleted = 0)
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
				N'<H1><u>Arcosa Demographic Update Errors</u></H1>'
				+ N'<H4>The following Facility(s) are not in Navision from Arcosa Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>ClientCode</th>'
				+ N'<th>Location</th>'
				+ N'<th>Employee Ct</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(ClientCode, '')		AS "td"	, '',
								COALESCE(LOCATION, '')		AS "td"	, '',
								COALESCE(EMP_CT, '')			AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	FACILITY_CODE AS ClientCode
									, FACILITY_NAME AS LOCATION
									, COUNT(*) AS EMP_CT
									, CASE	WHEN ProcessedStatus &  32	 = 32	THEN 'No ORG9_ID' ELSE ' ' END 
									+ CASE	WHEN ProcessedStatus &  1024 = 1024	THEN 'Duplicate Client Codes, could not update the ORG9_ID'	ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_165822
							WHERE LOG_ID = @PARM_LOGID
								AND (ProcessedStatus &  32 = 32
									OR ProcessedStatus &  1024 = 1024)
							GROUP BY FACILITY_CODE
									, FACILITY_NAME
									, ProcessedStatus &  32
									, ProcessedStatus &  1024
						) T	
						ORDER BY LOCATION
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

--END
--GO