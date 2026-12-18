USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_DemographicFeed_Upload_113020]    Script Date: 12/17/2026 7:55:44 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




--=======================================================================================================================================================
-- Author:		Randy Frain
-- Create date: 1/5/2026
-- Description:	NEW Stored procedure to process Amazon Demographic Feed
--=======================================================================================================================================================

CREATE PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_113020]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= (SELECT MAX(ID) FROM dbo.EXM_EMPLOYEE_FEED_LOG_113020)
	-- =============================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= Bad or No Birthdate
	-- 2		= Conflicting or BAD SecondID
	-- 4		= Duplicate record in file due to multiple facilities assigned to them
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

	SET @VAR_CurrentUser = 'Amazon_Demo_Feed'
	SET @VAR_ORG1_ID	= 'EXAMINETICS'
	SET @VAR_ORG2_ID	= '113020'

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
		, EMPLOYEE_ID			VARCHAR(25) 
		, MOD_USR_NAME			VARCHAR(20) 
		, MOD_DATE_TIME			DATETIME 
		, SECOND_ID				VARCHAR(25) 
		, LAST_NAME				VARCHAR(30) 
		, FIRST_NAME			VARCHAR(30) 
		, BIRTH_DATE			DATETIME DEFAULT CONVERT(DATETIME,'19700101',0)
		, GENDER				VARCHAR(6)  DEFAULT ('Male')
		, EMPLOYMENT_STATUS		VARCHAR(12) 
		, ESTAB_NUM				VARCHAR(1) 
		, EMPLOYEE_TYPE			VARCHAR(12) 
		, SOCIAL_ID				VARCHAR(25) 
		, ORG1_ID				VARCHAR(12) 
		, ORG2_ID				VARCHAR(12) 
		, ORG9_ID				VARCHAR(12) 
	)

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, SECOND_ID				VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, ORG2_ID				VARCHAR(21)
		, ORG9_ID				VARCHAR(21)
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6)
		, EMPLOYMENT_STATUS		VARCHAR(12) NULL
		, SOCIAL_ID				VARCHAR(25) 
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
		, ORG2_ID				VARCHAR(21)
		, ORG9_ID				VARCHAR(21)
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6)
		, EMPLOYMENT_STATUS		VARCHAR(12) NULL
		, SOCIAL_ID				VARCHAR(25) 
		, ESTAB_NUM				VARCHAR(1)
		, EMPLOYEE_TYPE			VARCHAR(12)
		, CompSTR				VARCHAR(8000)
	)

	--==============================================================================================================================
	-- Fix any formatting issues
	--==============================================================================================================================
	-- Update Blanks to Nulls
	Print 'Update Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
	SET	SECOND_ID			= NULLIF(SECOND_ID, '')
		, EMPLOYEE_ALIAS	= NULLIF(EMPLOYEE_ALIAS,'')
		, LAST_NAME			= NULLIF(LAST_NAME,'')
		, FIRST_NAME		= NULLIF(FIRST_NAME,'')
		, SITE_CODE			= NULLIF(SITE_CODE,'')
		, BIRTH_DATE		= NULLIF(BIRTH_DATE,'')
		, GENDER			= NULLIF(GENDER,'')
	WHERE LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- Update Special Characters
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
	SET LAST_NAME = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(LAST_NAME, CHAR(97) + CHAR(179), 'o'), CHAR(195) + CHAR(177), 'n'), CHAR(195) + CHAR(169), 'e'), CHAR(161), ''), CHAR(195) + CHAR(173), 'i'), CHAR(195) + CHAR(175), 'i'), CHAR(97) + CHAR(177), 'n'), CHAR(45), ' '), CHAR(195), 'a'), CHAR(97) + CHAR(179) , 'o'), CHAR(97) + CHAR(168), 'e'), CHAR(97) + CHAR(186), 'u'), CHAR(97) + CHAR(137), 'E'), CHAR(97) + CHAR(167), 'c'), CHAR(197) + CHAR(132), 'n'), CHAR(226) + CHAR(128) + CHAR(153), ''''), CHAR(193), 'A')
		, FIRST_NAME = REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(FIRST_NAME, CHAR(97) + CHAR(179), 'o'), CHAR(195) + CHAR(177), 'n'), CHAR(195) + CHAR(169), 'e'), CHAR(161), ''), CHAR(195) + CHAR(173), 'i'), CHAR(195) + CHAR(175), 'i'), CHAR(97) + CHAR(177), 'n'), CHAR(45), ' '), CHAR(195), 'a'), CHAR(97) + CHAR(179) , 'o'), CHAR(97) + CHAR(168), 'e'), CHAR(97) + CHAR(186), 'u'), CHAR(97) + CHAR(137), 'E'), CHAR(97) + CHAR(167), 'c'), CHAR(197) + CHAR(132), 'n'), CHAR(226) + CHAR(128) + CHAR(153), ''''), CHAR(193), 'A')
	WHERE LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- Update GENDER
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
	SET GENDER = CASE GENDER 
					WHEN 'F' THEN 'Female'
					WHEN 'M' THEN 'Male' END
	WHERE LOG_ID = @PARM_LOGID

	--==============================================================================================================================
	-- 1	= Bad or No Birthdate
	Print '1 = Bad or No Birthdate ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
	SET BIRTH_DATE = NULL
		, ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1
	WHERE LOG_ID = @PARM_LOGID
		AND YEAR(BIRTH_DATE) <= 1900

	--===================================================================================================================
	-- 2 =	Conflicting or BAD SecondID or EMPLOYEE_ALIAS
	PRINT '2 =	Conflicting or BAD SecondID or EMPLOYEE_ALIAS: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
	WHERE LOG_ID = @PARM_LOGID
		AND (NULLIF(SECOND_ID, '') IS NULL
			OR NULLIF(EMPLOYEE_ALIAS, '') IS NULL)

	--===================================================================================================================
	-- 4 = Duplicate record in file due to multiple facilities assigned to them
	PRINT '4 = Duplicate record in file due to multiple facilities assigned to them: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE F1
	SET F1.ProcessedDate = GETDATE()
		, F1.ProcessedStatus = COALESCE(F1.ProcessedStatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_113020 F1
		INNER JOIN 
			(
				SELECT	EMPLOYEE_ALIAS
				FROM dbo.EXM_EMPLOYEE_FEED_113020
				WHERE LOG_ID = @PARM_LOGID
				GROUP BY EMPLOYEE_ALIAS
				HAVING COUNT(*) > 1
			) F2 ON F2.EMPLOYEE_ALIAS = F1.EMPLOYEE_ALIAS 
	WHERE F1.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	PRINT '8 = Reject if LAST_NAME or FIRST_NAME is missing: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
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
	FROM dbo.EXM_EMPLOYEE_FEED_113020 T
		INNER JOIN
			(
				SELECT  ORG2_ID
						, LAST_NAME
						, FIRST_NAME
						, BIRTH_DATE
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = '113020'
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
	PRINT 'Update SECOND_ID based on ORG2_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.MOD_DATE_TIME = GETDATE()
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.SECOND_ID = T.EMPLOYEE_ALIAS
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_113020 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = '113020'
		AND COALESCE(ProcessedStatus, 0) & 11 = 0 -- NOT 1, 2, 8
		AND (P.SECOND_ID <> T.EMPLOYEE_ALIAS OR P.SECOND_ID IS NULL)

	--===================================================================================================================
	-- 16 = Duplicate SECOND_ID in Personnel table
	PRINT '16 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_113020 T
		INNER JOIN
			(
				SELECT SECOND_ID
				FROM dbo.PERSONNEL
				WHERE ORG2_ID = '113020'
					AND SECOND_ID IS NOT NULL
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.SECOND_ID = T.EMPLOYEE_ALIAS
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
			WHERE COMPANY = '113020'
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
	FROM dbo.EXM_EMPLOYEE_FEED_113020 T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = T.SITE_CODE
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Pass #1 -- Match the ClientCodes
	PRINT 'Pass #1 -- Match the ClientCodes: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_113020 T
		INNER JOIN #TBL_CC_Dups C1
			INNER JOIN
				(
					SELECT	ClientCode
					FROM #TBL_CC_Dups 
					GROUP BY ClientCode
					HAVING COUNT(*) = 1
				) CC ON CC.ClientCode = C1.ClientCode
			ON C1.ClientCode = T.SITE_CODE		
	WHERE T.LOG_ID = @PARM_LOGID
		AND NULLIF(T.ORG9_ID, '') IS NULL
		AND COALESCE(ProcessedStatus & 1024, 0) <> 1024

	--===========================================================================================================================================
	-- 32 =	No ORG9_ID
	PRINT '32 =	No ORG9_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	from dbo.EXM_EMPLOYEE_FEED_113020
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
	FROM dbo.EXM_EMPLOYEE_FEED_113020 T
		INNER JOIN dbo.PERSONNEL X ON X.SECOND_ID = T.EMPLOYEE_ALIAS
								AND X.ORG2_ID = T.ORG2_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) & 27 = 0	--NOT 1, 2, 8, 16

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	PRINT 'All new employees to dbo.PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER, EMPLOYMENT_STATUS
			, SOCIAL_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(EMPLOYEE_ALIAS, '')	AS SECOND_ID
				, NULLIF(LAST_NAME, '')			AS LAST_NAME
				, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF(BIRTH_DATE, '')		AS BIRTH_DATE
				, COALESCE(GENDER, 'Male')		AS GENDER
				, 'Active'						AS EMPLOYMENT_STATUS
				, NULLIF(SECOND_ID, '')			AS SOCIAL_ID
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID					AS ORG1_ID
				, ORG2_ID						AS ORG2_ID
				, ORG9_ID						AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_113020
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(Processedstatus, 0) & 59 = 0	--NOT 1, 2, 8, 16, 32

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER
					, EMPLOYMENT_STATUS, SOCIAL_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, BIRTH_DATE, GENDER
					, EMPLOYMENT_STATUS, SOCIAL_ID, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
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
	FROM dbo.EXM_EMPLOYEE_FEED_113020  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.EMPLOYEE_ALIAS
	WHERE T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	PRINT 'Update demographic information for all employees in the Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE, GENDER
									, EMPLOYMENT_STATUS, SOCIAL_ID, ESTAB_NUM, EMPLOYEE_TYPE, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, SOCIAL_ID
				, ESTAB_NUM
				, EMPLOYEE_TYPE
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SOCIAL_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ESTAB_NUM))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYEE_TYPE))),'') AS CompSTR
		FROM
		(
			SELECT	T.EMPLOYEE_ID						AS EMPLOYEE_ID
					, NULLIF(T.EMPLOYEE_ALIAS, '')		AS SECOND_ID
					, NULLIF(T.LAST_NAME, '')			AS LAST_NAME
					, NULLIF(T.FIRST_NAME, '')			AS FIRST_NAME
					, T.ORG2_ID							AS ORG2_ID
					, NULLIF(T.ORG9_ID,'')				AS ORG9_ID
					, NULLIF(T.BIRTH_DATE, '')			AS BIRTH_DATE
					, COALESCE(T.GENDER, 'Male')		AS GENDER
					, 'Active'							AS EMPLOYMENT_STATUS
					, NULLIF(T.SECOND_ID, '')			AS SOCIAL_ID
					, '9'								AS ESTAB_NUM
					, 'Employee'						AS EMPLOYEE_TYPE
			FROM dbo.EXM_EMPLOYEE_FEED_113020 T
			WHERE T.LOG_ID = @PARM_LOGID		
				AND COALESCE(T.ProcessedStatus, 0) & 95 = 0  -- Do not include 1, 2, 4, 8, 16, 64
		) X

		--SELECT * FROM #TMP_UPDATE_PERSONNEL

	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE, GENDER
										, EMPLOYMENT_STATUS, SOCIAL_ID, ESTAB_NUM, EMPLOYEE_TYPE, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, SOCIAL_ID
				, ESTAB_NUM
				, EMPLOYEE_TYPE
				, COALESCE(UPPER(LTRIM(RTRIM(SECOND_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SOCIAL_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ESTAB_NUM))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYEE_TYPE))),'')	AS CompSTR
		FROM		
		(
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(ORG2_ID,'')			AS ORG2_ID
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(GENDER,'')				AS GENDER
					, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
					, NULLIF(SOCIAL_ID,'')			AS SOCIAL_ID
					, NULLIF(ESTAB_NUM,'')			AS ESTAB_NUM
					, NULLIF(EMPLOYEE_TYPE,'')		AS EMPLOYEE_TYPE
			FROM dbo.PERSONNEL P
			WHERE P.ORG2_ID = '113020'
		) X

		--SELECT * FROM #TMP_EXISTING_PERSONNEL

	BEGIN TRANSACTION 
		UPDATE P
		SET	P.MOD_USR_NAME			= @VAR_CurrentUser
			, P.MOD_DATE_TIME		= GETDATE()
			, P.LAST_NAME			= U.LAST_NAME
			, P.FIRST_NAME			= U.FIRST_NAME
			, P.ORG2_ID				= U.ORG2_ID
			, P.ORG9_ID				= CASE WHEN U.ORG9_ID IS NULL THEN P.ORG9_ID ELSE U.ORG9_ID END
			, P.BIRTH_DATE			= U.BIRTH_DATE
			, P.GENDER				= U.GENDER
			, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
			, P.SOCIAL_ID			= U.SOCIAL_ID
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
	FROM dbo.EXM_EMPLOYEE_FEED_113020 F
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
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_113020 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = '113020'
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND P.ORG9_ID IN (SELECT DISTINCT ORG9_ID FROM dbo.EXM_EMPLOYEE_FEED_113020 WHERE LOG_ID = @PARM_LOGID)
		AND T.EMPLOYEE_ID IS NULL

	--===========================================================================================================================================
	-- 0 = Processed successfully
	PRINT '0 = Processed successfully: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE dbo.EXM_EMPLOYEE_FEED_113020
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND ProcessedStatus IS NULL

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

		SET @Output_Name = 'Amazon_Demographics'

		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_113020
							WHERE (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  512 = 512)
								AND LOG_ID = @PARM_LOGID)

		SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_113020 WHERE id = @PARM_LOGID)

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
				N'<H1><u>Amazon Demographic Update Errors</u></H1>'
				+ N'<H4>The following errors were observed by the Amazon Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>EMPLOYEE_ID</th>'
				+ N'<th>SECOND_ID</th>'
				+ N'<th>EMPLOYEE_ALIAS</th>'
				+ N'<th>ORG2_ID</th>'
				+ N'<th>ORG9_ID</th>'
				+ N'<th>ClientCode</th>'
				+ N'<th>LAST_NAME</th>'
				+ N'<th>FIRST_NAME</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
								COALESCE(SECOND_ID, '')			AS "td"	, '',
								COALESCE(EMPLOYEE_ALIAS, '')	AS "td"	, '',
								COALESCE(ORG2_ID, '')			AS "td"	, '',
								COALESCE(ORG9_ID, '')			AS "td"	, '',
								COALESCE(ClientCode, '')		AS "td"	, '',
								COALESCE(LAST_NAME, '')			AS "td"	, '',
								COALESCE(FIRST_NAME, '')		AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	EMPLOYEE_ID
									, SECOND_ID
									, EMPLOYEE_ALIAS
									, ORG2_ID
									, ORG9_ID
									, SITE_CODE AS ClientCode
									, LAST_NAME
									, FIRST_NAME
									, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad or Conflicting SECOND_ID'				ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file due to multiple facilities assigned to them'	ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'				ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'	ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  512	 = 512	THEN 'Duplicate record in Personnel table'		ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_113020 T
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
		SET @ReportCount = (SELECT COUNT(DISTINCT SITE_CODE) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_113020
							WHERE LOG_ID = @PARM_LOGID
								AND ProcessedStatus & 1056 <> 0)

		SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_113020 WHERE id = @PARM_LOGID)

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
				N'<H1><u>Amazon Demographic Update Errors</u></H1>'
				+ N'<H4>The following Facility(s) are not in Navision from Amazon Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>ClientCode</th>'
				+ N'<th>Employee Ct</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'			AS "@style",
								COALESCE(ClientCode, '')		AS "td"	, '',
								COALESCE(EMP_CT, '')			AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	SITE_CODE AS ClientCode
									, COUNT(*) AS EMP_CT
									, CASE	WHEN ProcessedStatus &  32	 = 32	THEN 'No ORG9_ID' ELSE ' ' END 
									+ CASE	WHEN ProcessedStatus &  1024 = 1024	THEN 'Duplicate Client Codes, could not update the ORG9_ID'	ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_113020
							WHERE LOG_ID = @PARM_LOGID
								AND (ProcessedStatus &  32 = 32
									OR ProcessedStatus &  1024 = 1024)
							GROUP BY SITE_CODE
									, ProcessedStatus &  32
									, ProcessedStatus &  1024
						) T	
						ORDER BY ClientCode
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


