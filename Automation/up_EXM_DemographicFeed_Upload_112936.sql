USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_DemographicFeed_Upload_112936]    Script Date: 6/15/2017 9:06:37 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 8/11/2016
-- Description:	Stored procedure to process Vulcan Demographic file.
-- ======================================================================================================================
-- Modifications
-- 5/24/2017 - RKF - Modified the updating of the ORG9_ID from the ClientCode, using the #TBL_CC_Dups that is created
-- See comment "Pass #1 -- Match the ClientCodes"
-- ======================================================================================================================
alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_112936]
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
	-- 128		= Update ClientCode and ORG9_NAME to Marine Dept for any employees 
	--			  with RIGHT(DEPT_ID, 5) = 522 (Per Robin and Dusty from Vulcan)
	-- 256		= No ClientCode so updated ORG9_ID with current demographic ORG9_ID or if COMPANY_CODE = 'VMCCO' (Vulcan CO Corp Overhead)
	-- 512		= Employee could not be matched - re-process
	-- 1024		= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- >= 16384	= Do not reuse - records manually set
	-- ======================================================================================================================
	-- Vulcan uses a length of 6 for their SECOND_ID

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= 8

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 110630

	SET @VAR_CurrentUser	= 'Vulcan_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '112936'		-- Default ORG2_ID

	--===========================================================================================================================================
	-- Create #TMP_EMPLOYEES with all EMPLOYEE_ID and SECOND_ID
	--===========================================================================================================================================

	IF OBJECT_ID('tempdb..#TMP_EMPLOYEES') IS NOT NULL
		DROP TABLE #TMP_EMPLOYEES

	CREATE TABLE #TMP_EMPLOYEES
	(
		EMPLOYEE_ID	VARCHAR(25)
		, SECOND_ID	VARCHAR(25)
	)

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
	
	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [SOCIAL_ID] [varchar](25) 
		, [LAST_NAME] [varchar](30) 
		, [FIRST_NAME] [varchar](30) 
		, [MIDDLE_NAME] [varchar](30) 
		, [ORG2_ID] [varchar](12) 
		, [ORG9_ID] [varchar](12) 
		, [GENDER] [varchar](6) 
		, [RACE] [varchar](10) 
		, [BIRTH_DATE] [datetime] 
		, [FIRST_START_DATE] [datetime] 
		, [CURRENT_START_DATE] [datetime] NULL
		, [LAST_WORKED_DATE] [datetime] NULL
		, [EMPLOYMENT_STATUS] [varchar](12) 
		, [SUPERVISOR_ID] [varchar](25) 
		, [HOME_ADDRESS] [varchar](50)
		, [HOME_CITY] [varchar](50) 
		, [HOME_STATE_PROV] [varchar](10) 
		, [HOME_ZIP_PC] [varchar](10) 
		, [HOME_PHONE] [varchar](25) 
		, [EMERGENCY_CONTACT] [varchar](300)
		, CompSTR [varchar](8000)
	) 
	
	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		[EMPLOYEE_ID] [varchar](25) 
		, [SECOND_ID] [varchar](25) 
		, [SOCIAL_ID] [varchar](25) 
		, [LAST_NAME] [varchar](30) 
		, [FIRST_NAME] [varchar](30) 
		, [MIDDLE_NAME] [varchar](30) 
		, [ORG2_ID] [varchar](12) 
		, [ORG9_ID] [varchar](12) 
		, [GENDER] [varchar](6) 
		, [RACE] [varchar](10) 
		, [BIRTH_DATE] [datetime] 
		, [FIRST_START_DATE] [datetime] 
		, [CURRENT_START_DATE] [datetime] NULL
		, [LAST_WORKED_DATE] [datetime] NULL
		, [EMPLOYMENT_STATUS] [varchar](12) 
		, [SUPERVISOR_ID] [varchar](25) 
		, [HOME_ADDRESS] [varchar](50)
		, [HOME_CITY] [varchar](50) 
		, [HOME_STATE_PROV] [varchar](10) 
		, [HOME_ZIP_PC] [varchar](10) 
		, [HOME_PHONE] [varchar](25) 
		, [EMERGENCY_CONTACT] [varchar](300) 
		, CompSTR [varchar](8000)
	) 
	
	INSERT INTO #TMP_EMPLOYEES
		SELECT	EMPLOYEE_ID
				, RIGHT(REPLICATE('0', 8) + SECOND_ID, 6) AS SECOND_ID
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	CREATE INDEX tmp_ix0 on #TMP_EMPLOYEES (EMPLOYEE_ID, SECOND_ID)

	--===========================================================================================================================================
	-- Trim All Fields and update GENDER, RACE and EMPLOYMENT_STATUS
	--===========================================================================================================================================
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET SECOND_ID					= LTRIM(RTRIM(SECOND_ID))					
		, SOCIAL_ID					= LTRIM(RTRIM(SOCIAL_ID))					
		, LAST_NAME					= LTRIM(RTRIM(LAST_NAME))					
		, FIRST_NAME				= LTRIM(RTRIM(FIRST_NAME))				
		, MIDDLE_NAME				= LTRIM(RTRIM(MIDDLE_NAME))
		, ClientCode				= LTRIM(RTRIM(ClientCode))
		, SUPERVISOR_ID				= LTRIM(RTRIM(SUPERVISOR_ID))			
		, HOME_ADDRESS				= LTRIM(RTRIM(HOME_ADDRESS))			
		, HOME_ADDRESS_2			= LTRIM(RTRIM(HOME_ADDRESS_2))
		, HOME_CITY					= LTRIM(RTRIM(HOME_CITY))		
		, HOME_STATE_PROV			= LTRIM(RTRIM(HOME_STATE_PROV))
		, HOME_ZIP_PC				= LTRIM(RTRIM(HOME_ZIP_PC))				
		, EMERGENCY_CONTACT			= LTRIM(RTRIM(EMERGENCY_CONTACT))
		, EMERGENCY_CONTACT_PHONE	= LTRIM(RTRIM(EMERGENCY_CONTACT_PHONE))	
		, DEPT_ID					= LTRIM(RTRIM(DEPT_ID))					
		, DEPT_DESCRIPTION			= LTRIM(RTRIM(DEPT_DESCRIPTION))
		, JOB_ID					= LTRIM(RTRIM(JOB_ID))					
		, JOB_DESCRIPTION			= LTRIM(RTRIM(JOB_DESCRIPTION))
	WHERE LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update HOME_PHONE and EMERGENCY_CONTACT_PHONE to the correct format
	--===========================================================================================================================================
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET HOME_PHONE	= '(' + REPLACE(HOME_PHONE, '/', ') ')
	WHERE HOME_PHONE IS NOT NULL
		AND CHARINDEX('/', HOME_PHONE) > 0
		AND LOG_ID = @PARM_LOGID

	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET EMERGENCY_CONTACT_PHONE	= '(' + REPLACE(EMERGENCY_CONTACT_PHONE, '/', ') ')
	WHERE CHARINDEX('/', EMERGENCY_CONTACT_PHONE) > 0
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update HOME_ZIP_PC if ZIP + 4 ends in '0000' to ZIP only
	--===========================================================================================================================================
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET HOME_ZIP_PC = LEFT(HOME_ZIP_PC, 5)
	WHERE LEN(HOME_ZIP_PC) = 10 
		AND RIGHT(HOME_ZIP_PC, 5) = '-0000'
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 2 =	Conflicting or BAD SecondID
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE NULLIF(REPLACE(SECOND_ID, 0, ''), '') IS NULL
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update PERSONNEL SECOND_ID to what came in the feed based on the criteria set below
	--===========================================================================================================================================
	UPDATE P
	SET P.SECOND_ID = T.SECOND_ID
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_112936 T ON P.ORG2_ID = T.ORG2_ID
												AND P.LAST_NAME = T.LAST_NAME
												AND P.FIRST_NAME = T.FIRST_NAME
												AND P.BIRTH_DATE = T.BIRTH_DATE
												AND P.SOCIAL_ID = T.SOCIAL_ID
												AND P.GENDER = CASE WHEN T.GENDER = 'F' THEN 'Female' ELSE 'Male' END
												AND (P.SECOND_ID <> T.SECOND_ID OR P.SECOND_ID IS NULL)
	WHERE P.ORG2_ID = '112936'
		AND COALESCE(Processedstatus, 0) & 2 <> 2
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 4 = Duplicate record in file
	UPDATE T
	SET T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_112936 T
			INNER JOIN 	
				(
					SELECT	LOG_ID
							, SECOND_ID
					FROM dbo.EXM_EMPLOYEE_FEED_112936
					GROUP BY LOG_ID
							, SECOND_ID
					HAVING COUNT(SECOND_ID) > 1
				) DUP ON DUP.LOG_ID = T.LOG_ID
					AND DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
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
	FROM dbo.EXM_EMPLOYEE_FEED_112936 T
		INNER JOIN
			(
				SELECT SECOND_ID
				FROM #TMP_EMPLOYEES
				WHERE SECOND_ID IS NOT NULL
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	--===========================================================================================================================================
	UPDATE T
	SET T.EMPLOYEE_ID = X.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_112936 T
		INNER JOIN #TMP_EMPLOYEES X ON T.SECOND_ID = X.SECOND_ID
	WHERE COALESCE(T.ProcessedStatus, 0) = 0
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update various ClientCode information
	--===========================================================================================================================================
	-- 128 = Update ClientCode and ORG9_NAME to Marine Dept for any employees  with RIGHT(DEPT_ID, 5) = 522 (Per Robin and Dusty from Vulcan)
	--		Update ClientCode 101360 (Pershing Road Recycled) to ClientCode 101370 (CN Pershing Road)
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET ClientCode = '100790'
		, ORG9_NAME = 'ME Marine Department'
		, ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 128 
	WHERE LOG_ID = @PARM_LOGID
		AND RIGHT(DEPT_ID, 3) = 522
		AND ClientCode <> '100790'

	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET ClientCode = '101370'
		, ORG9_NAME = 'CN Pershing Road'
		, ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 128 
	WHERE ClientCode = '101360'
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Get ORG9_ID
	--===========================================================================================================================================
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
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	FROM dbo.EXM_EMPLOYEE_FEED_112936 T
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
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXM_EMPLOYEE_FEED_112936 T
		INNER JOIN #TBL_CC_Dups C1
			INNER JOIN
				(
					SELECT	ClientCode
					FROM #TBL_CC_Dups 
					GROUP BY ClientCode
					HAVING COUNT(*) = 1
				) CC ON CC.ClientCode = C1.ClientCode
			ON C1.ClientCode = T.ClientCode		
		--LEFT OUTER JOIN dbo.EXM_ORGINFO O ON O.COMPANY = T.ORG2_ID
		--								AND (O.ClientCode = T.ClientCode
		--									OR O.ClientCode LIKE T.ClientCode + '|%'
		--									OR O.ClientCode LIKE '%|' + T.ClientCode + '|%'
		--									OR O.ClientCode LIKE '%|' + T.ClientCode)
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus & 1024, 0) <> 1024

	--===========================================================================================================================================
	-- 256 = No ClientCode so updated ORG9_ID with current demographic ORG9_ID or if COMPANY_CODE = 'VMCCO' (Vulcan CO Corp Overhead)
	-- Pass #2 for now, updating the ORG9_ID from what is already in the PERSONNEL table
	--			or if COMPANY_CODE = 'VMCCO' (Vulcan CO Corp Overhead)
	--			or if (COMPANY_CODE = 'VMCSE' AND (LEFT(ORG9_NAME, 3) = 'SO ' OR LEFT(ORG9_NAME, 3) = 'CO ')))
	--			or if (T.COMPANY_CODE = 'VMCSW' AND LEFT(T.ORG9_NAME, 3) = 'CO ')
	UPDATE T
	SET T.ORG9_ID = P.ORG9_ID
		, T.REG_AGENCY = O.REGULATORY_AGENCY
		, ProcessedDate = CASE WHEN P.ORG9_ID IS NOT NULL 
									OR COMPANY_CODE = 'VMCCO' 
									OR  (COMPANY_CODE = 'VMCSE' AND (LEFT(ORG9_NAME, 3) = 'SO ' OR LEFT(ORG9_NAME, 3) = 'CO '))
									OR  (COMPANY_CODE = 'VMCSW' AND LEFT(ORG9_NAME, 3) = 'CO ')
								THEN GETDATE() END
		, Processedstatus = CASE WHEN P.ORG9_ID IS NOT NULL 
									OR COMPANY_CODE = 'VMCCO' 
									OR  (COMPANY_CODE = 'VMCSE' AND (LEFT(ORG9_NAME, 3) = 'SO ' OR LEFT(ORG9_NAME, 3) = 'CO ')) 
									OR  (COMPANY_CODE = 'VMCSW' AND LEFT(ORG9_NAME, 3) = 'CO ')
								THEN COALESCE(Processedstatus, 0) + 256 END
	FROM dbo.EXM_EMPLOYEE_FEED_112936 T
		LEFT OUTER JOIN dbo.PERSONNEL P 
			INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = P.ORG9_ID
				ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE (T.COMPANY_CODE = 'VMCCO'
			OR  (T.COMPANY_CODE = 'VMCSE' AND (LEFT(T.ORG9_NAME, 3) = 'SO ' OR LEFT(T.ORG9_NAME, 3) = 'CO '))
			OR  (T.COMPANY_CODE = 'VMCSW' AND LEFT(T.ORG9_NAME, 3) = 'CO '))
		AND T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus & 1024, 0) <> 1024
	--===========================================================================================================================================
	-- 32 =	No ORG9_ID
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	FROM  dbo.EXM_EMPLOYEE_FEED_112936
	WHERE NULLIF(ORG9_ID, '') IS NULL
		AND COALESCE(Processedstatus & 256, 0) <> 256 
		AND COALESCE(Processedstatus & 1024, 0) <> 1024
		AND LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
				, LAST_WORKED_DATE, BIRTH_DATE, GENDER, RACE, SUPERVISOR_ID, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, EMERGENCY_CONTACT
				, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(E.SECOND_ID, '')		AS SECOND_ID
				, NULLIF(E.SOCIAL_ID, '')		AS SOCIAL_ID
				, NULLIF(E.LAST_NAME, '')		AS LAST_NAME
				, NULLIF(E.FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF(E.MIDDLE_NAME, '')		AS MIDDLE_NAME
				, NULLIF(CASE E.EMPLOYMENT_STATUS
							WHEN 'A01' THEN 'Active'
							WHEN 'A02' THEN 'Active' --'Leave' 
							WHEN 'A03' THEN 'Active' --'Temp' 
							WHEN 'T01' THEN 'NLE' 
							ELSE E.EMPLOYMENT_STATUS END,'')	AS EMPLOYMENT_STATUS
				, NULLIF(E.FIRST_START_DATE, '')	AS FIRST_START_DATE
				, NULLIF(E.FIRST_START_DATE, '')	AS CURRENT_START_DATE
				, NULLIF(E.LAST_WORKED_DATE, '')	AS LAST_WORKED_DATE
				, NULLIF(E.BIRTH_DATE, '')		AS BIRTH_DATE
				, NULLIF(CASE WHEN E.GENDER = 'F' THEN 'Female' ELSE 'Male' END,'') AS GENDER
				, NULLIF(CASE E.RACE
							WHEN 'A' THEN 'Asian'
							WHEN 'B' THEN 'Black'
							WHEN 'H' THEN 'Hispanic'
							WHEN 'I' THEN 'Indian'
							WHEN 'W' THEN 'White' 
							ELSE E.RACE END,'')	AS RACE
				, NULLIF(T.SUPERVISOR_ID, '')	AS SUPERVISOR_ID
				, NULLIF(E.HOME_ADDRESS, '')	AS HOME_ADDRESS
				, NULLIF(E.HOME_CITY, '')		AS HOME_CITY
				, NULLIF(E.HOME_STATE_PROV, '')	AS HOME_STATE_PROV
				, NULLIF(E.HOME_ZIP_PC, '')		AS HOME_ZIP_PC
				, NULLIF(E.HOME_PHONE, '')		AS HOME_PHONE
				, NULLIF(E.EMERGENCY_CONTACT, '') + ' ' + NULLIF(E.EMERGENCY_CONTACT_PHONE, '') AS EMERGENCY_CONTACT
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID					AS ORG1_ID
				, E.ORG2_ID						AS ORG2_ID
				, E.ORG9_ID						AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_112936 E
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
				) T ON T.SECOND_ID = E.SUPERVISOR_ID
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

		INSERT INTO dbo.PERSONNEL
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
				, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
				, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
				, SENIORITY_DATE, GRADE,TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
				, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
				, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY
				, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE
				, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
				, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID ,ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
				, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ORG_DATE)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME
					, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX
					, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS
					, SENIORITY_DATE, GRADE, TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE
					, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY
					, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE
					, SOCIAL_ID, DEPENDENTS_NUMBER, EMERGENCY_CONTACT, HOME_PHONE, HOME_MOBILE, HOME_EMAIL
					, PERSONAL_NOTES, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID
					, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID
					, ORG9_NUM, ORG9_ID, ORG_DATE
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	--===========================================================================================================================================
	-- 64 = New Employee added to Personnel Table
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_112936  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID
									, GENDER, RACE, BIRTH_DATE, FIRST_START_DATE , CURRENT_START_DATE, LAST_WORKED_DATE, EMPLOYMENT_STATUS
									, SUPERVISOR_ID, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, EMERGENCY_CONTACT, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, ORG9_ID
				, GENDER
				, RACE
				, BIRTH_DATE
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, LAST_WORKED_DATE
				, EMPLOYMENT_STATUS
				, SUPERVISOR_ID
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, EMERGENCY_CONTACT
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(RACE))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), LAST_WORKED_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMERGENCY_CONTACT))),'')
					AS CompSTR
		FROM
		(
			SELECT	E.EMPLOYEE_ID
					, E.SECOND_ID
					, NULLIF(E.SOCIAL_ID,'')		AS SOCIAL_ID
					, NULLIF(E.LAST_NAME,'')		AS LAST_NAME
					, NULLIF(E.FIRST_NAME,'')		AS FIRST_NAME
					, NULLIF(E.MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(E.ORG2_ID,'')			AS ORG2_ID
					-- Keep Personnel ORG9_ID if ProcessedStatus = 1024 because of duplicate clientcode
					, CASE WHEN COALESCE(E.ProcessedStatus, 0) & 1024 = 1024 THEN P.ORG9_ID ELSE NULLIF(E.ORG9_ID,'') END AS ORG9_ID
					, NULLIF(CASE WHEN E.GENDER = 'F' THEN 'Female' ELSE 'Male' END,'') AS GENDER
					, NULLIF(CASE E.RACE
								WHEN 'A' THEN 'Asian'
								WHEN 'B' THEN 'Black'
								WHEN 'H' THEN 'Hispanic'
								WHEN 'I' THEN 'Indian'
								WHEN 'W' THEN 'White' 
								ELSE E.RACE END,'')	AS RACE
					, NULLIF(E.BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(E.FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(E.FIRST_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(E.LAST_WORKED_DATE,'')	AS LAST_WORKED_DATE
					, NULLIF(CASE E.EMPLOYMENT_STATUS
								WHEN 'A01' THEN 'Active'
								WHEN 'A02' THEN 'Active' --'Leave' 
								WHEN 'A03' THEN 'Active' --'Temp' 
								WHEN 'T01' THEN 'NLE' 
								ELSE E.EMPLOYMENT_STATUS END,'')	AS EMPLOYMENT_STATUS
					, NULLIF(T.SUPERVISOR_ID,'')	AS SUPERVISOR_ID
					, NULLIF(E.HOME_ADDRESS,'')		AS HOME_ADDRESS
					, NULLIF(E.HOME_CITY,'')		AS HOME_CITY
					, NULLIF(E.HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(E.HOME_ZIP_PC,'')		AS HOME_ZIP_PC
					, NULLIF(E.HOME_PHONE,'')		AS HOME_PHONE
					, NULLIF(E.EMERGENCY_CONTACT + ' ' + E.EMERGENCY_CONTACT_PHONE, '') AS EMERGENCY_CONTACT
					, E.ProcessedStatus
			FROM dbo.EXM_EMPLOYEE_FEED_112936 E
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = E.EMPLOYEE_ID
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
					) T ON T.SECOND_ID = E.SUPERVISOR_ID
			WHERE COALESCE(ProcessedStatus, 0) & 94 = 0  -- Do not include 2, 4, 8, 16, 64
				AND LOG_ID = @PARM_LOGID		
		) X

	CREATE INDEX tmp_ix1 ON #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--===========================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, SECOND_ID, SOCIAL_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID
										, GENDER, RACE, BIRTH_DATE, FIRST_START_DATE , CURRENT_START_DATE, LAST_WORKED_DATE, EMPLOYMENT_STATUS
										, SUPERVISOR_ID, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, EMERGENCY_CONTACT, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, SOCIAL_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, ORG9_ID
				, GENDER
				, RACE
				, BIRTH_DATE
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, LAST_WORKED_DATE
				, EMPLOYMENT_STATUS
				, SUPERVISOR_ID
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, EMERGENCY_CONTACT
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(RACE))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), LAST_WORKED_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(SUPERVISOR_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMERGENCY_CONTACT))),'')
					AS CompSTR
		FROM
		(
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, NULLIF(SOCIAL_ID,'')			AS SOCIAL_ID
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(ORG2_ID,'')			AS ORG2_ID
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, NULLIF(GENDER,'')				AS GENDER
					, NULLIF(RACE,'')				AS RACE
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(CURRENT_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(LAST_WORKED_DATE,'')	AS LAST_WORKED_DATE
					, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
					, NULLIF(SUPERVISOR_ID,'')		AS SUPERVISOR_ID
					, NULLIF(HOME_ADDRESS,'')		AS HOME_ADDRESS
					, NULLIF(HOME_CITY,'')			AS HOME_CITY
					, NULLIF(HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(HOME_ZIP_PC,'')		AS HOME_ZIP_PC
					, NULLIF(HOME_PHONE,'')			AS HOME_PHONE
					, NULLIF(CONVERT(VARCHAR(300), EMERGENCY_CONTACT),'')	AS EMERGENCY_CONTACT
			FROM dbo.PERSONNEL P
			WHERE P.ORG2_ID = @VAR_ORG2_ID
		) X
			
	CREATE INDEX tmp_ix1 on #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--===========================================================================================================================================
	-- Compare the ##TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	--===========================================================================================================================================

	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.SOCIAL_ID			= F.SOCIAL_ID		
		, P.LAST_NAME			= F.LAST_NAME
		, P.FIRST_NAME			= F.FIRST_NAME
		, P.MIDDLE_NAME			= F.MIDDLE_NAME
		, P.ORG2_ID				= F.ORG2_ID
		, P.ORG9_ID				= F.ORG9_ID
		, P.GENDER				= F.GENDER
		, P.RACE				= F.RACE
		, P.BIRTH_DATE			= F.BIRTH_DATE
		, P.FIRST_START_DATE	= F.FIRST_START_DATE
		, P.LAST_WORKED_DATE	= F.LAST_WORKED_DATE
		, P.EMPLOYMENT_STATUS	= F.EMPLOYMENT_STATUS
		, P.SUPERVISOR_ID		= F.SUPERVISOR_ID
		, P.HOME_ADDRESS		= F.HOME_ADDRESS
		, P.HOME_CITY			= F.HOME_CITY
		, P.HOME_STATE_PROV		= F.HOME_STATE_PROV
		, P.HOME_ZIP_PC			= F.HOME_ZIP_PC
		, P.HOME_PHONE			= F.HOME_PHONE
		, P.EMERGENCY_CONTACT	= F.EMERGENCY_CONTACT
	FROM dbo.PERSONNEL P
		INNER JOIN
			(
				SELECT	U.EMPLOYEE_ID
						, U.SOCIAL_ID
						, U.LAST_NAME
						, U.FIRST_NAME
						, U.MIDDLE_NAME
						, U.ORG2_ID
						, U.ORG9_ID
						, U.GENDER
						, U.RACE
						, U.BIRTH_DATE
						, U.FIRST_START_DATE
						, U.LAST_WORKED_DATE
						, U.EMPLOYMENT_STATUS
						, U.SUPERVISOR_ID
						, U.HOME_ADDRESS
						, U.HOME_CITY
						, U.HOME_STATE_PROV
						, U.HOME_ZIP_PC
						, U.HOME_PHONE
						, U.EMERGENCY_CONTACT
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID

	--===========================================================================================================================================
	-- ORG9_ID 251696 is VULCAN-HISTORICAL TERMS
	-- Any employees that have a good ORG9_ID in the feed will update the HEARING record with ORG9_ID = '251696'
	--===========================================================================================================================================
	UPDATE H
	SET H.MOD_DATE_TIME		= GETDATE()
		, H.MOD_USR_NAME	= SYSTEM_USER
		, H.ORG9_ID			= T.ORG9_ID
	FROM dbo.HEARING H
		INNER JOIN
			(
				SELECT	DISTINCT ORG2_ID
						, EMPLOYEE_ID
						, ORG9_ID
				FROM dbo.EXM_EMPLOYEE_FEED_112936 
				WHERE LOG_ID = @PARM_LOGID
					AND ORG9_ID IS NOT NULL
					AND EMPLOYEE_ID IS NOT NULL
			) T ON T.ORG2_ID = H.ORG2_ID
				AND T.EMPLOYEE_ID = H.EMPLOYEE_ID
	WHERE H.ORG2_ID = @VAR_ORG2_ID
		AND H.ORG9_ID = '251696'

	--=============================================================================================================
	-- 1 = UPDATED Record
	UPDATE F
	SET F.ProcessedStatus = 1
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_112936 F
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
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_112936 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(Processedstatus, 0) & 30 = 0 -- Don't include error codes 2, 4, 8 and 16 
		AND COALESCE(P.EMPLOYMENT_STATUS, '') <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	-- 128 = Employee could not be matched - re-process
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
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
					, T.DEPT_DESCRIPTION		AS DESCRIPTION
					, NULL						AS NOTE
					, T.ORG2_ID					AS T0
			FROM dbo.EXM_EMPLOYEE_FEED_112936 T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPT_DESCRIPTION
			WHERE T.LOG_ID = @PARM_LOGID
				AND TD.VALID_START_DATE IS NULL
				AND NULLIF(T.DEPT_DESCRIPTION, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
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
				FROM dbo.EXM_EMPLOYEE_FEED_112936 T
					INNER JOIN
							(
								SELECT MAX(TASK_ID) AS TASK_ID
										, DESCRIPTION
										, T0 
								FROM dbo.TASKDEF 
								WHERE COALESCE(VALID_END_DATE, '99991231') > @VAR_Effective_Date
								GROUP BY DESCRIPTION
										, T0
						) TD ON TD.T0 = T.ORG2_ID
							AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPT_DESCRIPTION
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
				WHERE T.LOG_ID = @PARM_LOGID
					AND PT.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PT.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.DEPT_DESCRIPTION, '') IS NOT NULL
					AND TD.DESCRIPTION <> TD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_TASK_ID = P.TASK_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, TD.TASK_ID
				, TD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_112936 T
			INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
									AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPT_DESCRIPTION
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
		WHERE T.LOG_ID = @PARM_LOGID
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
					, T.JOB_DESCRIPTION			AS DESCRIPTION
					, @VAR_ORG1_ID				AS ORG1_ID
					, T.ORG2_ID					AS ORG2_ID
			FROM dbo.EXM_EMPLOYEE_FEED_112936 T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_DESCRIPTION
			WHERE T.LOG_ID = @PARM_LOGID
				AND NULLIF(PD.DESCRIPTION, '') IS NULL
				AND NULLIF(T.JOB_DESCRIPTION, '') IS NOT NULL
		) X

	--=============================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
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
				FROM dbo.EXM_EMPLOYEE_FEED_112936 T
					INNER JOIN
							(
							SELECT MAX(POSITION_ID) AS TASK_ID
									, DESCRIPTION
									, ORG2_ID 
							FROM dbo.POSITIONDEF 
							WHERE COALESCE(VALID_END_DATE, '99991231') > @VAR_Effective_Date
							GROUP BY DESCRIPTION
									, ORG2_ID
						) PD ON PD.ORG2_ID = T.ORG2_ID
							AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_DESCRIPTION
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
				WHERE T.LOG_ID = @PARM_LOGID
					AND PP.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PP.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.JOB_DESCRIPTION, '') IS NOT NULL
					AND PD.DESCRIPTION <> PD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_POSITION_ID = P.POSITION_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=============================================================================================================
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job
	INSERT INTO dbo.PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	T.EMPLOYEE_ID
				, PD.POSITION_ID
				, PD.VALID_START_DATE
				, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXM_EMPLOYEE_FEED_112936 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_DESCRIPTION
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
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.EMPLOYEE_ID IS NOT NULL
			AND (PD.POSITION_ID <> PP.POSITION_ID
				OR PP.POSITION_ID IS NULL)
	-- ============================================================================================================
	-- Done with POSITION process
	-- ============================================================================================================

	--===========================================================================================================================================
	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_112936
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

		SET @Output_Name = 'Vulcan_Demographics'

		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_112936
							WHERE ProcessedStatus <> 0
								AND (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  32 = 32
									OR ProcessedStatus &  512 = 512
									OR ProcessedStatus &  1024 = 1024)
								AND LOG_ID = @PARM_LOGID)

		SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_112936 WHERE id = @PARM_LOGID)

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
				N'<H1><u>Vulcan Demographic Update Errors</u></H1>'
				+ N'<H4>The following errors were observed by the Vulcan Demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>EMPLOYEE_ID</th>'
				+ N'<th>SECOND_ID</th>'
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
								COALESCE(ORG9_ID, '')			AS "td"	, '',
								COALESCE(ClientCode, '')		AS "td"	, '',
								COALESCE(LAST_NAME, '')			AS "td"	, '',
								COALESCE(FIRST_NAME, '')		AS "td"	, '',
								COALESCE(ProcessStatus, '')		AS "td"	, ''
						FROM 
						(
							SELECT	EMPLOYEE_ID
									, SECOND_ID
									, ORG9_ID
									, ClientCode
									, LAST_NAME
									, FIRST_NAME
									, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad or Conflicting SECOND_ID'					ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file'						ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME'					ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table'		ELSE ' ' END
									+ CASE	WHEN PROCESSEDSTATUS &  32	 = 32	THEN 'No ORG9_ID'									ELSE ' ' END 
									+ CASE	WHEN PROCESSEDSTATUS &  512	 = 512	THEN 'Employee could not be matched - re-process'	ELSE ' ' END 
									+ CASE	WHEN PROCESSEDSTATUS &  1024 = 1024	THEN 'Duplicate Client Codes, could not update the ORG9_ID'	ELSE ' ' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_112936 T
							WHERE ProcessedStatus <> 0
								AND (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  32 = 32
									OR ProcessedStatus &  512 = 512
									OR ProcessedStatus &  1024 = 1024)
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
END

















GO


