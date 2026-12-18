USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


-- ============================================================================================================================================================================
-- Author:		Julia York
-- Create date: 09/10/2012
-- Description:	Stored procedure to process UP Demographic file.  Can be used for a different company, if 
--				file is in the same format
----------------------------------------------------
-- 20140905		GDG UPDATEd to include new HOME address,phone,email data provided by client.
-- 20141003		GDG added UPDATE Stmt to CONVERT UTF-8 character pairs to ASCII.
-- 20150216		GDG Modified to allow for default Marital_Status
-- 20160726		RKF Modified ~line 79 UPDATE EmployeeMiddleName	= REPLACE(EmployeeMiddleName, '"', '') SECOND_ID 00459445 had Quotes around their EmployeeMiddleName
-- 20160819		RKF Completed rewrite of SP	
-- 20181016		RKF Modified ~line 79 EmployeeLastName		= REPLACE(EmployeeLastName, '`', '') SECOND_ID 00493083 had a "tick" in their EmployeeLastName
--				RKF Modified ~line 79 EmployeeFirstName		= REPLACE(EmployeeFirstName, '`', '') SECOND_ID 00497915 had a "â€™" in their EmployeeFirstName
-- 20190628		RKF Modified the DEPARTMENT, JOB and GANG code to increase the performance of adding and updating changes of each element
-- ============================================================================================================================================================================
alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_100500_V2]

AS
BEGIN
	SET NOCOUNT ON;

-- ============================================================================================================
	--SET VARIABLES
	DECLARE		@VAR_CurrentUser		VARCHAR(25)		-- Current User
	DECLARE		@VAR_Org1ID				VARCHAR(25)		-- Examinetics
	DECLARE		@VAR_Org2ID				VARCHAR(25)		-- Personnel's Org2Id (Company No.)


	SET @VAR_CurrentUser	= 'UP_Demographic_Feed'	-- For MOD_USER_NAME
	SET @VAR_Org1Id			= 'EXAMINETICS'			-- Default ORG1_ID
	SET @VAR_Org2Id			= '100500'				-- Default ORG2_ID

-- ============================================================================================================
	-- Error Checking
	-- Duplicate records in Personnel for that second_id

	--	0	=   Unchanged Record
	--	1	=   UPDATED Record
	--	2	=	NEW RECORD ADDED
	--	4	=	Duplicate record in file
	--	8	=	Duplicate SecondID in PERSONNEL table
	--	16	=	Bad SECOND_ID
	--	32  =	Multiple Records
	--	64	=   Bad date of birth
-- ============================================================================================================
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_NEW_PERSONNEL'))
	DROP TABLE #TMP_NEW_PERSONNEL;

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
		, ESTAB_NUM			VARCHAR(1)
		, EMPLOYMENT_STATUS	VARCHAR(12)
		, EMPLOYEE_TYPE		VARCHAR(12)
		, HOME_ADDRESS		VARCHAR(250)
		, HOME_CITY			VARCHAR(25)
		, HOME_STATE_PROV	VARCHAR(20)
		, HOME_ZIP_PC		VARCHAR(10)
		, HOME_COUNTRY		VARCHAR(20)
		, BIRTH_DATE		DATETIME
		, HOME_PHONE		VARCHAR(25)
		, HOME_EMAIL		VARCHAR(25)
		, ORG1_ID			VARCHAR(12)
		, ORG2_ID			VARCHAR(12)
	) 

	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_UPDATE_PERSONNEL'))
		DROP TABLE #TMP_UPDATE_PERSONNEL;

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] [VARCHAR](25) NULL,
		[SECOND_ID] [VARCHAR](25) NULL,
		[LAST_NAME] [VARCHAR](30) NULL,
		[FIRST_NAME] [VARCHAR](30) NULL,
		[MIDDLE_NAME] [VARCHAR](30) NULL,
		[NICKNAME] [VARCHAR](30) NULL,
		[BIRTH_DATE] [datetime] NULL,
		[WORK_ADDRESS] [VARCHAR](250) NULL,
		[WORK_PHONE]  [VARCHAR](25) NULL,
		[WORK_EMAIL] [VARCHAR](256) NULL,
		[SUPERVISOR_ID] [VARCHAR](25) NULL,
		[EMPLOYMENT_STATUS] [VARCHAR](12) NULL,	
		[HOME_ADDRESS] [VARCHAR](250) NULL,
		[HOME_CITY] [VARCHAR](50) NULL,
		[HOME_STATE_PROV] [VARCHAR](10) NULL,
		[HOME_ZIP_PC] [VARCHAR](10) NULL,
		[HOME_COUNTRY] [VARCHAR](20) NULL,
		[HOME_PHONE] [VARCHAR](25) NULL,
		[HOME_EMAIL] [VARCHAR](256) NULL,
		CompSTR VARCHAR(800)
	)


	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_EXISTING_PERSONNEL'))
		DROP TABLE #TMP_EXISTING_PERSONNEL;

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] VARCHAR(25) not null,
		[SECOND_ID] [VARCHAR](25) NULL,
		[LAST_NAME] [VARCHAR](30) NULL,
		[FIRST_NAME] [VARCHAR](30) NULL,
		[MIDDLE_NAME] [VARCHAR](30) NULL,
		[NICKNAME] [VARCHAR](30) NULL,
		[BIRTH_DATE] [datetime] NULL,
		[WORK_ADDRESS] [VARCHAR](250) NULL,
		[WORK_PHONE]  [VARCHAR](25) NULL,
		[WORK_EMAIL] [VARCHAR](256) NULL,
		[SUPERVISOR_ID] [VARCHAR](25) NULL,
		[EMPLOYMENT_STATUS] [VARCHAR](12) NULL,	
		[HOME_ADDRESS] [VARCHAR](250) NULL,
		[HOME_CITY] [VARCHAR](50) NULL,
		[HOME_STATE_PROV] [VARCHAR](10) NULL,
		[HOME_ZIP_PC] [VARCHAR](10) NULL,
		[HOME_COUNTRY] [VARCHAR](20) NULL,
		[HOME_PHONE] [VARCHAR](25) NULL,
		[HOME_EMAIL] [VARCHAR](256) NULL,
		CompSTR VARCHAR(800)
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
		, GANG			VARCHAR(50)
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

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TMP_GANG'))
	DROP TABLE #TMP_GANG;

	CREATE TABLE #TMP_GANG
	(
		EMPLOYEE_ID		VARCHAR(25)
		, JOB_ID	VARCHAR(12)
		, FROM_DATE		DATETIME
		, DESCRIPTION	VARCHAR(50)
	)

	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_EMPLOYEES'))
		DROP TABLE #TMP_EMPLOYEES;

	CREATE TABLE #TMP_EMPLOYEES
	(
		EMPLOYEE_ID	VARCHAR(25)
		, SECOND_ID	VARCHAR(25)
	)
	
	INSERT INTO #TMP_EMPLOYEES
		SELECT	EMPLOYEE_ID
				, RIGHT(REPLICATE('0', 10) + SECOND_ID, 8) AS SECOND_ID
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_Org2ID

	CREATE INDEX tmp_ix0 on #TMP_EMPLOYEES (EMPLOYEE_ID, SECOND_ID)

-- ============================================================================================================
	UPDATE dbo.EXM_EMPLOYEE_FEED_100500 
	SET EmployeeMiddleName		= REPLACE(EmployeeMiddleName, '"', '')
		, EmployeeLastName		= REPLACE(EmployeeLastName, '`', '')
		, EmployeeFirstName		= REPLACE(EmployeeFirstName, 'â€™', '')
		, HOME_ADDRESS			= LTRIM(RTRIM(HOME_ADDRESS))	
		, HOME_CITY				= LTRIM(RTRIM(HOME_CITY))
		, HOME_STATE_PROV		= LTRIM(RTRIM(HOME_STATE_PROV))
		, HOME_ZIP_PC			= LTRIM(RTRIM(HOME_ZIP_PC))
		, HOME_COUNTRY			= LTRIM(RTRIM(HOME_COUNTRY))
		, HOME_PHONE			= LTRIM(RTRIM(HOME_PHONE))
		, HOME_EMAIL			= LTRIM(RTRIM(HOME_EMAIL ))
		, SECOND_ID				= RIGHT(REPLICATE('0', 10) + SECOND_ID, 8)
		, SupervisorEmployeeID	= RIGHT(REPLICATE('0', 10) + SupervisorEmployeeID, 8)
		, EmployeeDepartment	= LTRIM(RTRIM(EmployeeDepartment))
		, EmployeeJobTitle		= LTRIM(RTRIM(EmployeeJobTitle))
		, EmployeeGang			= LTRIM(RTRIM(EmployeeGang))

	--====================================================================================================
	-- Demo Feed has HOME_COUNTRY as USA.  Need to change to US.
	UPDATE dbo.EXM_EMPLOYEE_FEED_100500 
	SET HOME_COUNTRY = CASE HOME_COUNTRY 
							WHEN 'USA' THEN 'US'
							WHEN 'Japan' THEN 'JP'
							WHEN 'Mexico' THEN 'MX'
							WHEN 'Canada' THEN 'CA' ELSE HOME_COUNTRY END

	-- Update HOME_STATE_PROV with three characters
	UPDATE T
	SET T.HOME_STATE_PROV = S.code
	FROM dbo.EXM_EMPLOYEE_FEED_100500 T
		INNER JOIN dbo.EXM_STATE_PROV S ON S.ISO3166_3 = T.HOME_STATE_PROV
	WHERE T.HOME_COUNTRY = 'MX'

	-- Update HOME_STATE_PROV Chihuahua and Guanajuato abbrevations
	UPDATE dbo.EXM_EMPLOYEE_FEED_100500
	SET HOME_STATE_PROV = CASE HOME_STATE_PROV
							WHEN 'GTO' THEN 'GT'
							WHEN 'CHI' THEN 'CH' END
	WHERE HOME_COUNTRY = 'MX'
		AND HOME_STATE_PROV IN ('CHI', 'GTO')
	--====================================================================================================

	-- FORMAT PHONE NUMBERS
	UPDATE dbo.EXM_EMPLOYEE_FEED_100500
	SET SupervisorPhone = '(' + SUBSTRING(SupervisorPhone, 1,3) + ') ' + SUBSTRING(SupervisorPhone, 4,3) + '-' + SUBSTRING(SupervisorPhone, 7,4)
	WHERE SupervisorPhone LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'

	UPDATE dbo.EXM_EMPLOYEE_FEED_100500
	SET HOME_PHONE = '(' + SUBSTRING(HOME_PHONE, 1,3) + ') ' + SUBSTRING(HOME_PHONE, 4,3) + '-' + SUBSTRING(HOME_PHONE, 7,4)
	WHERE  HOME_PHONE LIKE '[0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'

	-- Change UTF-8 character pairs to ASCII extended characters 
	UPDATE EXM_EMPLOYEE_FEED_100500
	SET EmployeeLastName = 
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
			EmployeeLastName 
			,'Ã¡'	, 'á'), 'Ã©'	, 'é')
			,'Ã*'	, 'í'), 'Ã³'	, 'ó'), 'Ãº'	, 'ú'),	'Ã‰'	, 'É'), 'Ã' + CHAR(141), 'Í' ), 'Ã“', 'Ó' )
			,'Ãš'	, 'Ú'), 'Ã±'	, 'ñ'), 'Ã§'	, 'ç'),	'Ã‘'	, 'Ñ'), 'Ã‡'	, 'Ç'),	'Â©'	, '©' )
			,'Â®'	, '®'), 'â„¢'	, '™'), 'Ã˜ '	, 'Ø'),	'Âª'	, 'ª'), 'Ã¤'	, 'ä'),	'Ã«'	, 'ë' )
			,'Ã¯'	, 'ï'), 'Ã¶'	, 'ö'), 'Ã¼'	, 'ü'),	'Ã„'	, 'Ä'), 'Ã‹'	, 'Ë'),	'Ã '	, 'Ï' )
			,'Ã– '	, 'Ö'), 'Ãœ'	, 'Ü'), 'Ã'+ CHAR(173), 'i'),    'Ã',	'*' )	, 'Â¿'	,'¿'  )
		, EmployeeFirstName = 
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
			REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
			EmployeeFirstName 
			,'Ã¡'	, 'á'), 'Ã©'	, 'é')
			,'Ã*'	, 'í'), 'Ã³'	, 'ó'), 'Ãº'	, 'ú'),	'Ã‰'	, 'É'), 'Ã' + CHAR(141), 'Í' ), 'Ã“', 'Ó' )
			,'Ãš'	, 'Ú'), 'Ã±'	, 'ñ'), 'Ã§'	, 'ç'),	'Ã‘'	, 'Ñ'), 'Ã‡'	, 'Ç'),	'Â©'	, '©' )
			,'Â®'	, '®'), 'â„¢'	, '™'), 'Ã˜ '	, 'Ø'),	'Âª'	, 'ª'), 'Ã¤'	, 'ä'),	'Ã«'	, 'ë' )
			,'Ã¯'	, 'ï'), 'Ã¶'	, 'ö'), 'Ã¼'	, 'ü'),	'Ã„'	, 'Ä'), 'Ã‹'	, 'Ë'),	'Ã '	, 'Ï' )
			,'Ã– '	, 'Ö'), 'Ãœ'	, 'Ü'), 'Ã'+ CHAR(173), 'i'),    'Ã',	'*' )	, 'Â¿'	,'¿'  )
	WHERE EmployeeLastName LIKE '%Ã%'
		OR EmployeeFirstName LIKE '%Ã%'
		OR EmployeeLastName	 LIKE '%â%'
		OR EmployeeFirstName LIKE '%â%'

-- ============================================================================================================
	-- 4 = Duplicate record in file
	PRINT 'Start Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE T
		SET ProcessedDate = GETDATE()
			, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
		FROM dbo.EXM_EMPLOYEE_FEED_100500 T
			INNER JOIN 	
				(
					SELECT	SECOND_ID
					FROM dbo.EXM_EMPLOYEE_FEED_100500
					GROUP BY SECOND_ID
					HAVING COUNT(SECOND_ID) > 1
				) DUP ON DUP.SECOND_ID = T.SECOND_ID
	PRINT 'Start Duplicate record in file: ' + CONVERT(VARCHAR(27), GETDATE())

	-- 8	=	Duplicate SECOND_ID in PERSONNEL table
	PRINT 'Start Duplicate SECOND_ID in PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE F
		SET ProcessedDate = GETDATE()
			, Processedstatus = COALESCE(Processedstatus, 0) + 8
		FROM dbo.EXM_EMPLOYEE_FEED_100500 F
			INNER JOIN
				(
					SELECT SECOND_ID
					FROM #TMP_EMPLOYEES
					GROUP BY SECOND_ID
					HAVING COUNT(*) > 1
				) T ON T.SECOND_ID = F.SECOND_ID
		WHERE COALESCE(F.ProcessedStatus, 0) = 0
	PRINT 'End Duplicate SECOND_ID in PERSONNEL table: ' + CONVERT(VARCHAR(27), GETDATE())

	-- 16	=	Bad SECOND_ID
	PRINT 'Start Bad SECOND_IDs: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE dbo.EXM_EMPLOYEE_FEED_100500
		SET ProcessedDate = GETDATE()
			, Processedstatus = COALESCE(Processedstatus, 0) + 16
		WHERE NULLIF(REPLACE(SECOND_ID, 0, ''), '') IS NULL
			OR SECOND_ID IS NULL
	PRINT 'End Bad SECOND_IDs: ' + CONVERT(VARCHAR(27), GETDATE())

	--	32  =	Multiple Records
	--	UPDATE dbo.EXM_EMPLOYEE_FEED_100500
	--	SET ProcessedDate = GETDATE(),
	--		ProcessedStatus = 32
	--	--SELECT * 
	--	FROM dbo.EXM_EMPLOYEE_FEED_100500
	--	WHERE RIGHT('00000000' + second_id, 8) in 
	--	(SELECT RIGHT('00000000' + second_id, 8) from personnel WHERE ORG2_ID = '100500' group by RIGHT('00000000' + second_id, 8) having COUNT(*) > 1)

    --  64	=	Bad date of birth
	PRINT 'Start BAD EmployeeDOBs: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE dbo.EXM_EMPLOYEE_FEED_100500
		SET ProcessedDate = GETDATE()
			, Processedstatus = COALESCE(Processedstatus, 0) + 64
		WHERE (EmployeeDOB IS NULL OR ISDATE(EmployeeDOB) = 0)
			AND COALESCE(ProcessedStatus, 0) = 0
	PRINT 'End BAD EmployeeDOBs: ' + CONVERT(VARCHAR(27), GETDATE())

-- ============================================================================================================
	-- UPDATE EMPLOYEE_ID field -- 1.00 Sec
	PRINT 'Start FIND EXISTING EMPLOYEE_ID: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE F
		SET F.EMPLOYEE_ID = T.EMPLOYEE_ID
		FROM dbo.EXM_EMPLOYEE_FEED_100500 F
			INNER JOIN #TMP_EMPLOYEES T ON T.SECOND_ID = F.SECOND_ID
		WHERE COALESCE(F.ProcessedStatus, 0) = 0
	PRINT 'End FIND EXISTING EMPLOYEE_ID: ' + CONVERT(VARCHAR(27), GETDATE())

-- ============================================================================================================
	-- INSERT NEW EMPLOYEES & SUPERVISORS
	PRINT 'Start NEW EMPLOYEES: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME
									, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM
									, EMPLOYMENT_STATUS, EMPLOYEE_TYPE, HOME_ADDRESS, HOME_CITY
									, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, BIRTH_DATE, HOME_PHONE, HOME_EMAIL
									, ORG1_ID, ORG2_ID)
			SELECT	@VAR_CurrentUser					AS MOD_USR_NAME
					, GETDATE()							AS MOD_DATE_TIME
					, E.SECOND_ID						AS SECOND_ID
					, NULLIF(E.EmployeeLastName,'')		AS LAST_NAME
					, NULLIF(E.EmployeeFirstName,'')	AS FIRST_NAME
					, NULLIF(E.EmployeeMiddleName,'')	AS MIDDLE_NAME
					, NULLIF(E.EmployeeNameSuffix,'')	AS NICKNAME
					, NULLIF(E.EmployeeWorkLocation,'')	AS WORK_ADDRESS
					, NULLIF(S.SupervisorPhone, '')		AS WORK_PHONE
					, NULLIF(S.SupervisorEmail, '')		AS WORK_EMAIL
					, NULLIF(T.SUPERVISOR_ID, '')		AS SUPERVISOR_ID 
					, '9'								AS ESTAB_NUM
					, 'Active'							AS EMPLOYMENT_STATUS
					, 'Employee'						AS EMPLOYEE_TYPE
					, REPLACE(REPLACE(E.HOME_ADDRESS	, '<', ''), '>', '')	AS HOME_ADDRESS
					, REPLACE(REPLACE(E.HOME_CITY		, '<', ''), '>', '')	AS HOME_CITY
					, REPLACE(REPLACE(E.HOME_STATE_PROV	, '<', ''), '>', '')	AS HOME_STATE_PROV
					, REPLACE(REPLACE(E.HOME_ZIP_PC		, '<', ''), '>', '')	AS HOME_ZIP_PC
					, REPLACE(REPLACE(E.HOME_COUNTRY	, '<', ''), '>', '')	AS HOME_COUNTRY
					, NULLIF(E.EmployeeDOB,'')									AS BIRTH_DATE
					, REPLACE(REPLACE(E.HOME_PHONE		, '<', ''), '>', '')	AS HOME_PHONE
					, REPLACE(REPLACE(E.HOME_EMAIL 		, '<', ''), '>', '')	AS HOME_EMAIL
					, @VAR_Org1ID						AS ORG1_ID
					, E.ORG2_ID							AS ORG2_ID
			FROM dbo.EXM_EMPLOYEE_FEED_100500 E
				LEFT OUTER JOIN -- Get the SUPERVISOR_ID only if there are no duplicate SECOND_ID
					(
						SELECT	T1.EMPLOYEE_ID AS SUPERVISOR_ID
								, T1.SECOND_ID
						FROM #TMP_EMPLOYEES T1
							INNER JOIN
								(
									SELECT	SECOND_ID
											, COUNT(*) AS CT
									FROM #TMP_EMPLOYEES 
									GROUP BY SECOND_ID
									HAVING COUNT(*) = 1
								) T2 ON T2.SECOND_ID = T1.SECOND_ID
					) T ON T.SECOND_ID = E.SupervisorEmployeeID
				LEFT OUTER JOIN
					(
						SELECT	DISTINCT SupervisorEmployeeID
								, SupervisorPhone
								, SupervisorEmail
						FROM dbo.EXM_EMPLOYEE_FEED_100500 
						WHERE SupervisorEmployeeID <> '00000000'
							OR SupervisorEmployeeID IS NOT NULL
					) S ON S.SupervisorEmployeeID = E.SECOND_ID
			WHERE E.EMPLOYEE_ID IS NULL
				AND COALESCE(E.ProcessedStatus, 0) = 0

--	SELECT * FROM #TMP_NEW_PERSONNEL

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_PERSONNEL)
	BEGIN
		BEGIN TRANSACTION 

		DECLARE @COUNT int 
		DECLARE @CurrentNumberOUT int
		DECLARE @NewSerialNumberLow int
		SET @COUNT = (SELECT COUNT(*) from #TMP_NEW_PERSONNEL)

		EXEC up_EXM_GetSerialNumber 'PERSONNEL', @COUNT, @CurrentNumberOUT OUTPUT

		IF @CurrentNumberOUT <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

		SET @NewSerialNumberLow = @CurrentNumberOUT - (@COUNT - 1)

		UPDATE #TMP_NEW_PERSONNEL 
		SET EMPLOYEE_ID = @NewSerialNumberLow + (ID-1)

		INSERT INTO dbo.PERSONNEL(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
								, MIDDLE_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL
								, SUPERVISOR_ID, ESTAB_NUM, EMPLOYMENT_STATUS, TITLE
								, EMPLOYEE_TYPE, GENDER, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
								, HOME_COUNTRY, BIRTH_DATE, HOME_PHONE, HOME_EMAIL
								, ORG1_ID, ORG2_ID)
						SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
								, MIDDLE_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL
								, SUPERVISOR_ID, ESTAB_NUM, EMPLOYMENT_STATUS, NULL AS TITLE
								, EMPLOYEE_TYPE, 'Male' AS GENDER, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
								, HOME_COUNTRY, BIRTH_DATE, HOME_PHONE, HOME_EMAIL
								, @VAR_Org1Id, ORG2_ID
						FROM	#TMP_NEW_PERSONNEL

				--ROLLBACK -- For Now

			COMMIT 
			END

	-- 2 = New record added
	UPDATE F
	SET F.ProcessedStatus = 2
		, F.ProcessedDate = GETDATE()
		, F.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_100500 F
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = F.SECOND_ID

	PRINT 'End NEW EMPLOYEES: ' + CONVERT(VARCHAR(27), GETDATE())

-- ============================================================================================================
	-- Prepare to update Personnel records
	-- Create #TMP_UPDATE_PERSONNEL table
-- ============================================================================================================
	PRINT 'Start UPDATE EMPLOYEES: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL(	EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME
										, BIRTH_DATE, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL, SUPERVISOR_ID, EMPLOYMENT_STATUS
										, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, HOME_EMAIL, CompSTR)
		SELECT  EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, NICKNAME
				, BIRTH_DATE
				, WORK_ADDRESS
				, WORK_PHONE
				, WORK_EMAIL
				, SUPERVISOR_ID 
				, EMPLOYMENT_STATUS
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_COUNTRY
				, HOME_PHONE
				, HOME_EMAIL
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(NICKNAME))),'') + '~' + 
					COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE), '') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(WORK_ADDRESS))),'') + '~' + 
					COALESCE(WORK_PHONE,'') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(WORK_EMAIL))),'') + '~' + 
					COALESCE(SUPERVISOR_ID,'') + '~' + 
					CONVERT(VARCHAR(12), EMPLOYMENT_STATUS) + '~' + 
					-- SCRIPTING TAGS WILL BE REMOVED DURING UPDATE, SO REMOVE FROM SUPPLIED DATA FOR COMPARISON
					COALESCE(REPLACE(REPLACE(HOME_ADDRESS	,'<', ''),'>', '')		, '') + '~' +
					COALESCE(REPLACE(REPLACE(HOME_CITY	 	,'<', ''),'>', '')		, '') + '~' +
					COALESCE(REPLACE(REPLACE(HOME_STATE_PROV,'<', ''),'>', '') 		, '') + '~' +
					COALESCE(REPLACE(REPLACE(HOME_ZIP_PC 	,'<', ''),'>', '')		, '') + '~' +
					COALESCE(REPLACE(REPLACE(HOME_COUNTRY 	,'<', ''),'>', '')		, '') + '~' +
					COALESCE(REPLACE(REPLACE(HOME_PHONE 	,'<', ''),'>', '')		, '') + '~' +
					COALESCE(REPLACE(REPLACE(HOME_EMAIL 	,'<', ''),'>', '')		, '') 
					AS CompSTR
		FROM 
		(
			SELECT	E.EMPLOYEE_ID
					, E.SECOND_ID
					, NULLIF(E.EmployeeLastName,'')		AS LAST_NAME
					, NULLIF(E.EmployeeFirstName,'')	AS FIRST_NAME
					, NULLIF(E.EmployeeMiddleName,'')	AS MIDDLE_NAME
					, NULLIF(E.EmployeeNameSuffix,'')	AS NICKNAME
					, NULLIF(E.EmployeeDOB,'')			AS BIRTH_DATE
					, NULLIF(E.EmployeeWorkLocation,'')	AS WORK_ADDRESS
					, NULLIF(S.SupervisorPhone, '')		AS WORK_PHONE
					, NULLIF(S.SupervisorEmail, '')		AS WORK_EMAIL
					, NULLIF(T.SUPERVISOR_ID, '')		AS SUPERVISOR_ID 
					, 'Active'							AS EMPLOYMENT_STATUS
					, NULLIF(E.HOME_ADDRESS, '')		AS HOME_ADDRESS
					, NULLIF(E.HOME_CITY, '')			AS HOME_CITY
					, NULLIF(E.HOME_STATE_PROV, '')		AS HOME_STATE_PROV
					, NULLIF(E.HOME_ZIP_PC, '')			AS HOME_ZIP_PC
					, NULLIF(E.HOME_COUNTRY, '')		AS HOME_COUNTRY
					, NULLIF(E.HOME_PHONE, '')			AS HOME_PHONE
					, NULLIF(E.HOME_EMAIL, '') 			AS HOME_EMAIL
			FROM dbo.EXM_EMPLOYEE_FEED_100500 E
				LEFT OUTER JOIN -- Get the SUPERVISOR_ID only if there are no duplicate SECOND_ID
					(
						SELECT	T1.EMPLOYEE_ID AS SUPERVISOR_ID
								, T1.SECOND_ID
						FROM #TMP_EMPLOYEES T1
							INNER JOIN
								(
									SELECT	SECOND_ID
											, COUNT(*) AS CT
									FROM #TMP_EMPLOYEES 
									GROUP BY SECOND_ID
									HAVING COUNT(*) = 1
								) T2 ON T2.SECOND_ID = T1.SECOND_ID
					) T ON T.SECOND_ID = E.SupervisorEmployeeID
				LEFT OUTER JOIN
					(
						SELECT	DISTINCT SupervisorEmployeeID
								, SupervisorPhone
								, SupervisorEmail
						FROM dbo.EXM_EMPLOYEE_FEED_100500 
						WHERE SupervisorEmployeeID <> '00000000'
							OR SupervisorEmployeeID IS NOT NULL
					) S ON S.SupervisorEmployeeID = E.SECOND_ID
			WHERE COALESCE(E.ProcessedStatus, 0) = 0
		) T1

	CREATE INDEX tmp_ix1 ON #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--SELECT * FROM #TMP_UPDATE_PERSONNEL
-- ============================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, NICKNAME
										, BIRTH_DATE, WORK_ADDRESS, WORK_PHONE, WORK_EMAIL, SUPERVISOR_ID, EMPLOYMENT_STATUS
										, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, HOME_PHONE, HOME_EMAIL, CompSTR)
		SELECT  P.EMPLOYEE_ID
				, RIGHT(REPLICATE('0', 10) + P.SECOND_ID, 8) AS SECOND_ID
				, P.LAST_NAME
				, P.FIRST_NAME
				, P.MIDDLE_NAME
				, P.NICKNAME
				, P.BIRTH_DATE
				, P.WORK_ADDRESS
				, P.WORK_PHONE
				, P.WORK_EMAIL
				, P.SUPERVISOR_ID
				, P.EMPLOYMENT_STATUS
				, P.HOME_ADDRESS
				, P.HOME_CITY
				, P.HOME_STATE_PROV
				, P.HOME_ZIP_PC
				, P.HOME_COUNTRY
				, P.HOME_PHONE
				, P.HOME_EMAIL 
				, COALESCE(UPPER(LTRIM(RTRIM(P.LAST_NAME))),'')	+ '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(P.FIRST_NAME))),'') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(P.MIDDLE_NAME))),'') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(P.NICKNAME))),'') + '~' + 
					COALESCE(CONVERT(VARCHAR(27), P.BIRTH_DATE), '') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(P.WORK_ADDRESS))),'') + '~' + 
					COALESCE(P.WORK_PHONE,'') + '~' + 
					COALESCE(UPPER(LTRIM(RTRIM(P.WORK_EMAIL))),'') + '~' + 
					COALESCE(P.SUPERVISOR_ID,'') + '~' + 
					COALESCE(P.EMPLOYMENT_STATUS, '') + '~' + 
					COALESCE(LTRIM(RTRIM(P.HOME_ADDRESS	)), '') + '~' +
					COALESCE(LTRIM(RTRIM(P.HOME_CITY)), '') + '~' +
					COALESCE(LTRIM(RTRIM(P.HOME_STATE_PROV)), '') + '~' +
					COALESCE(LTRIM(RTRIM(P.HOME_ZIP_PC)), '') + '~' +
					COALESCE(LTRIM(RTRIM(P.HOME_COUNTRY)), '') + '~' +
					COALESCE(LTRIM(RTRIM(P.HOME_PHONE)), '') + '~' +
					COALESCE(LTRIM(RTRIM(P.HOME_EMAIL)), '')
					AS CompSTR
		FROM dbo.PERSONNEL P
		WHERE P.ORG2_ID = @VAR_Org2ID
			
	CREATE INDEX tmp_ix1 on #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--SELECT * from #TMP_EXISTING_PERSONNEL

-- ============================================================================================================
-- Compare the #TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
-- Position, Job and Gang updates will be done later
-- ============================================================================================================
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.LAST_NAME			= F.LAST_NAME
		, P.FIRST_NAME			= F.FIRST_NAME
		, P.MIDDLE_NAME			= F.MIDDLE_NAME
		, P.NICKNAME			= F.NICKNAME
		, P.BIRTH_DATE			= F.BIRTH_DATE
		, P.WORK_ADDRESS		= F.WORK_ADDRESS
		, P.WORK_PHONE			= F.WORK_PHONE
		, P.WORK_EMAIL			= F.WORK_EMAIL
		, P.SUPERVISOR_ID		= F.SUPERVISOR_ID
		, P.EMPLOYMENT_STATUS	= F.EMPLOYMENT_STATUS
		, P.HOME_ADDRESS		= F.HOME_ADDRESS
		, P.HOME_CITY			= F.HOME_CITY
		, P.HOME_STATE_PROV		= F.HOME_STATE_PROV
		, P.HOME_ZIP_PC			= F.HOME_ZIP_PC
		, P.HOME_COUNTRY		= F.HOME_COUNTRY
		, P.HOME_PHONE			= F.HOME_PHONE
		, P.HOME_EMAIL 			= F.HOME_EMAIL 
	FROM dbo.PERSONNEL P
		INNER JOIN
			(
				SELECT	U.EMPLOYEE_ID
						, U.LAST_NAME
						, U.FIRST_NAME
						, U.MIDDLE_NAME
						, U.NICKNAME
						, U.BIRTH_DATE
						, U.WORK_ADDRESS
						, U.WORK_PHONE
						, U.WORK_EMAIL
						, U.SUPERVISOR_ID
						, U.EMPLOYMENT_STATUS
						, U.HOME_ADDRESS
						, U.HOME_CITY
						, U.HOME_STATE_PROV
						, U.HOME_ZIP_PC
						, U.HOME_COUNTRY
						, U.HOME_PHONE
						, U.HOME_EMAIL
				FROM #TMP_UPDATE_PERSONNEL U
					INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
				WHERE U.CompSTR <> E.CompSTR	
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID

	-- ============================================================================================================
	PRINT 'Start UPDATED EMPLOYEE stats: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE F
		SET ProcessedStatus = 1
			, ProcessedDate = GETDATE()
		FROM dbo.EXM_EMPLOYEE_FEED_100500 F
			INNER JOIN
				(
					SELECT U.EMPLOYEE_ID
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
				) X ON X.EMPLOYEE_ID = F.EMPLOYEE_ID
	PRINT 'End UPDATED EMPLOYEE stats: ' + CONVERT(VARCHAR(27), GETDATE())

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
				, EmployeeDepartment	AS DEPARTMENT
				, EmployeeJobTitle		AS JOB
				, EmployeeGang			AS GANG
		FROM dbo.EXM_EMPLOYEE_FEED_100500
		WHERE COALESCE(ProcessedStatus & 60, 0) = 0 -- Don't include error codes 4, 8, 16, 32

		--SELECT * FROM #TMP_FEED_DEPT_JOB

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
					, T.DEPARTMENT				AS DESCRIPTION
					, NULL						AS NOTE
					, @VAR_Org2Id				AS T0
			FROM #TMP_FEED_DEPT_JOB T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = @VAR_Org2Id
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
			WHERE TD.DESCRIPTION IS NULL
				AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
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
		AND NULLIF(F.DEPARTMENT, '') IS NOT NULL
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
			INNER JOIN dbo.TASKDEF PD ON PD.T0 = @VAR_Org2Id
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
	DECLARE @JOB_ID					VARCHAR(12)
	DECLARE @JOB_Valid_Start_Date	DATETIME

	IF EXISTS (SELECT 1 FROM dbo.JOBDEF WHERE T0 = @VAR_Org2Id AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job')
	BEGIN
		-- Use Existing JOBDEF
		SELECT	@JOB_ID = JOB_ID
				, @JOB_Valid_Start_Date = VALID_START_DATE 
		FROM dbo.JOBDEF 
		WHERE T0 = @VAR_Org2Id
			AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job'
			AND VALID_START_DATE = (SELECT MAX(VALID_START_DATE) 
									FROM dbo.JOBDEF
									WHERE T0 = @VAR_Org2Id
										AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job')
	END 
	ELSE 
	BEGIN
		-- Insert new JOBDEF
		SET @JOB_ID = (SELECT MAX(CONVERT(INT, JOB_ID)) + 1 FROM dbo.JOBDEF)
		SET @JOB_Valid_Start_Date = '1900-01-01 00:00:00.000'

		INSERT INTO dbo.JOBDEF (JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, NOTE, T0)
			VALUES (@JOB_ID, @JOB_Valid_Start_Date, @VAR_CurrentUser, @VAR_Effective_Date, NULL, @VAR_Org2Id + '|CLIENT|jobdef', 'POSITIONDEF job', @VAR_Org2Id)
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
					, T.JOB						AS DESCRIPTION
					, @VAR_ORG1ID				AS ORG1_ID
					, @VAR_ORG2ID				AS ORG2_ID
			FROM #TMP_FEED_DEPT_JOB T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = @VAR_ORG2ID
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
		AND NULLIF(F.JOB, '') IS NOT NULL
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
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = @VAR_Org2ID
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

	--=============================================================================================================
	--	Start GANG process
	--  Insert into dbo.JOBDEF new JOBS if they do not currently exist
	--=============================================================================================================
	DECLARE @GANG_ID INT
	SET @GANG_ID = (SELECT TOP 1 CONVERT(INT, JOB_ID) FROM dbo.JOBDEF ORDER BY CONVERT(INT, JOB_ID) DESC)

	INSERT INTO dbo.JOBDEF (JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, NOTE, T0)
		SELECT 	CONVERT(VARCHAR(12), @GANG_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS JOB_ID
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
					, T.GANG					AS DESCRIPTION
					, NULL						AS NOTE
					, @VAR_Org2ID				AS T0
			FROM #TMP_FEED_DEPT_JOB T
				LEFT OUTER JOIN dbo.JOBDEF JD ON JD.T0 = @VAR_Org2ID
											AND LTRIM(RTRIM(JD.DESCRIPTION)) = T.GANG
			WHERE JD.VALID_START_DATE IS NULL
				AND NULLIF(T.GANG, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Create #TMP_GANG table
	PRINT 'Create #TMP_GANG table: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_GANG
		SELECT	PJ.EMPLOYEE_ID
				, PJ.JOB_ID
				, PJ.FROM_DATE
				, LTRIM(RTRIM(JD.DESCRIPTION)) AS DESCRIPTION
		FROM dbo.PERSJOB PJ
			INNER JOIN dbo.JOBDEF JD ON JD.JOB_ID = PJ.JOB_ID
			INNER JOIN 
					(
						SELECT	A.EMPLOYEE_ID
								, MAX(A.FROM_DATE) AS FROM_DATE
						FROM dbo.PERSJOB A
							INNER JOIN #TMP_FEED_DEPT_JOB B ON B.EMPLOYEE_ID = A.EMPLOYEE_ID
						GROUP BY A.EMPLOYEE_ID
					) LD ON LD.EMPLOYEE_ID = PJ.EMPLOYEE_ID
							AND LD.FROM_DATE = PJ.FROM_DATE
		WHERE COALESCE(PJ.TO_DATE, '99991231') >= DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))

	--SELECT * FROM #TMP_GANG

	--=============================================================================================================
	--  Update dbo.PERSJOB (GANG) TO_DATE for employees that are no longer in their current department
	PRINT 'Update dbo.PERSJOB (GANG) TO_DATE for employees that are no longer in their current department: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	FROM dbo.PERSJOB P
		INNER JOIN #TMP_FEED_DEPT_JOB F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID
		INNER JOIN #TMP_GANG T ON T.EMPLOYEE_ID = P.EMPLOYEE_ID
									AND T.JOB_ID = P.JOB_ID
									AND T.FROM_DATE = P.FROM_DATE
	WHERE F.GANG <> T.DESCRIPTION
		AND NULLIF(F.GANG, '') IS NOT NULL
		AND P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSJOB (GANG) employees that have started into a new job
	PRINT 'Insert into dbo.PERSJOB (GANG) employees that have started into a new job: ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO dbo.PERSJOB (EMPLOYEE_ID, JOB_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, JD.JOB_ID
				, JD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM #TMP_FEED_DEPT_JOB T
			INNER JOIN dbo.JOBDEF JD ON JD.T0 = @VAR_Org2ID
									AND LTRIM(RTRIM(JD.DESCRIPTION)) = T.GANG
									AND JD.VALID_END_DATE IS NULL
			LEFT OUTER JOIN dbo.PERSJOB PJ 
				INNER JOIN #TMP_GANG T1 ON T1.EMPLOYEE_ID = PJ.EMPLOYEE_ID
											AND T1.JOB_ID = PJ.JOB_ID
											AND T1.FROM_DATE = PJ.FROM_DATE
				ON PJ.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.EMPLOYEE_ID IS NOT NULL
			AND (JD.JOB_ID <> PJ.JOB_ID
				OR PJ.JOB_ID IS NULL)
	-- ============================================================================================================
	-- Done with GANG process
	-- ============================================================================================================

	-- ============================================================================================================
	-- Update EMPLOYMENT_STATUS to 'NLE' for any employees in the PERSONNEL but not in the EXM_EMPLOYEE_FEED_100500 table
	PRINT 'Start NLE EMPLOYEE: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE P
		SET P.EMPLOYMENT_STATUS = 'NLE'
			, P.MOD_USR_NAME	= @VAR_CurrentUser
			, P.MOD_DATE_TIME	= GETDATE()
		FROM dbo.PERSONNEL P
			INNER JOIN 
			(
				SELECT	T.EMPLOYEE_ID
				FROM #TMP_EMPLOYEES T
					LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_100500 F ON F.EMPLOYEE_ID = T.EMPLOYEE_ID
				WHERE F.EMPLOYEE_ID IS NULL
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
		WHERE P.ORG2_ID = @VAR_Org2ID
			AND P.EMPLOYMENT_STATUS = 'Active'
	PRINT CONVERT(VARCHAR(5), @@RowCOUNT ) + ' ROWS Set to NLE'
	PRINT 'End NLE EMPLOYEE: ' + CONVERT(VARCHAR(27), GETDATE())

	PRINT 'Start UNCHANGED EMPLOYEE stats: ' + CONVERT(VARCHAR(27), GETDATE())
		UPDATE F 
		SET ProcessedStatus = 0
			, ProcessedDate = GETDATE() 
		FROM dbo.EXM_EMPLOYEE_FEED_100500 F
			INNER JOIN
				(
					SELECT U.EMPLOYEE_ID
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
					WHERE U.CompSTR = E.CompSTR
				) X ON X.EMPLOYEE_ID = F.EMPLOYEE_ID
		WHERE ProcessedDate IS NULL
	PRINT 'End UNCHANGED EMPLOYEE stats: ' + CONVERT(VARCHAR(27), GETDATE())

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

	SET @Output_Name = 'UP_DemographicUpdate'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_100500
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  32 = 32
								OR ProcessedStatus &  64 = 64))

	SET @SourceFileName = (SELECT TOP 1 SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_100500 ORDER BY ID DESC)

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
			N'<H1><u>UP Demographic Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the UP Demographic update.<br>'
			+ N'<H4>File Name ' + @SourceFileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>SECOND_ID</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>ProcessStatus</th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'			AS "@style",
							COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
							COALESCE(SECOND_ID, '')			AS "td"	, '',
							COALESCE(LAST_NAME, '')			AS "td"	, '',
							COALESCE(FIRST_NAME, '')		AS "td"	, '',
							COALESCE(ProcessStatus, '')		AS "td"	, ''
					FROM 
					(
						SELECT	EMPLOYEE_ID
								, SECOND_ID
								, EmployeeLastName AS LAST_NAME
								, EmployeeFirstName AS FIRST_NAME
								, CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'						ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'Duplicate SecondID in PERSONNEL table'		ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Bad SECOND_ID'								ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'Multiple Records'								ELSE ' ' END 
								+ CASE	WHEN PROCESSEDSTATUS &  64	 = 64	THEN 'Bad date of birth'							ELSE ' ' END AS ProcessStatus
						FROM dbo.EXM_EMPLOYEE_FEED_100500
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus &  4 = 4
								OR ProcessedStatus &  8 = 8
								OR ProcessedStatus &  16 = 16
								OR ProcessedStatus &  32 = 32
								OR ProcessedStatus &  64 = 64)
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


