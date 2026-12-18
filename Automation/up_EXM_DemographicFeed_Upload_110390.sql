	-- ======================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= UPDATED Record
	-- 2		= Reject if SECOND_ID is missing
	-- 4		= Reject if employee id is non-numeric
	-- 8		= Reject if LEN of SECOND_ID is greater than 6
	-- 16		= Reject if LAST_NAME or FIRST_NAME is missing
	-- 32		= If WorkGroup does not exist, error, no ORG9_ID
	-- 64		= New Employee added to Personnel Table
	-- 128		= 
	-- 256		= 
	-- 512		= 
	-- 1024		= 
	-- 4096		= Check for Duplicate EmployeeNumber in file
	-- 8192		= 
	-- >= 16384	= Do not reuse - records manually set
	-- ======================================================================================================================

	DECLARE		@VAR_CurrentUser		varchar(25)		-- Current User
	DECLARE		@VAR_ORG1_ID				varchar(25)		-- Examinetics
	DECLARE		@VAR_ORG2_ID				varchar(25)		-- Personnel's Org2Id (Company No.)


	SET @VAR_CurrentUser	= 'CSX_Demographics'	-- MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'			-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '110390'				-- Default ORG2_ID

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
		, [BIRTH_DATE] [datetime]
		, [FIRST_START_DATE] [datetime]
		, [CURRENT_START_DATE] [datetime]
		, [EMPLOYMENT_STATUS] [varchar](12)
		, [HOME_ADDRESS] [varchar](250)
		, [HOME_CITY] [varchar](50)
		, [HOME_STATE_PROV] [varchar](10)
		, [HOME_ZIP_PC] [varchar](10)
		, [HOME_PHONE] [varchar](25)
		, [GENDER] [varchar](6)
		, CompSTR [varchar](8000)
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
		, [BIRTH_DATE] [datetime]
		, [FIRST_START_DATE] [datetime]
		, [CURRENT_START_DATE] [datetime]
		, [EMPLOYMENT_STATUS] [varchar](12)
		, [HOME_ADDRESS] [varchar](250)
		, [HOME_CITY] [varchar](50)
		, [HOME_STATE_PROV] [varchar](10)
		, [HOME_ZIP_PC] [varchar](10)
		, [HOME_PHONE] [varchar](25)
		, [GENDER] [varchar](6)
		, CompSTR [varchar](8000)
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

	--===============================================================================================
	-- LTRIM and RTRIM all fields and ZipCode and Phone Number re-formatting
	--===============================================================================================
	UPDATE EXM_EMPLOYEE_FEED_110390
	SET	SECOND_ID			= LTRIM(RTRIM(SECOND_ID))
		, LAST_NAME			= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME		= LTRIM(RTRIM(FIRST_NAME))
		, MIDDLE_NAME		= LTRIM(RTRIM(MIDDLE_NAME))
		, BIRTH_DATE		= LTRIM(RTRIM(BIRTH_DATE))
		, FIRST_START_DATE	= LTRIM(RTRIM(FIRST_START_DATE))
		, DIVISION_CODE		= LTRIM(RTRIM(DIVISION_CODE))
		, DEPARTMENT		= LTRIM(RTRIM(DEPARTMENT))
		, EMPLOYMENT_STATUS	= LTRIM(RTRIM(EMPLOYMENT_STATUS))
		, ORG9_NAME			= LTRIM(RTRIM(ORG9_NAME))
		, ORG9_CITY			= LTRIM(RTRIM(ORG9_CITY))
		, ORG9_STATE		= LTRIM(RTRIM(ORG9_STATE))
		, HOME_ADDRESS		= LTRIM(RTRIM(HOME_ADDRESS))
		, HOME_ADDRESS2		= LTRIM(RTRIM(HOME_ADDRESS2))
		, HOME_CITY			= LTRIM(RTRIM(HOME_CITY))
		, HOME_STATE_PROV	= LTRIM(RTRIM(HOME_STATE_PROV))
		, HOME_ZIP_PC		= LTRIM(RTRIM(HOME_ZIP_PC))
		, HOME_PHONE		= LTRIM(RTRIM(HOME_PHONE))
		, ICCCode			= LTRIM(RTRIM(ICCCode))
		, GENDER			= LTRIM(RTRIM(GENDER))
		, SSNDOBName		= LTRIM(RTRIM(SSNDOBName))

	-- Update ZipCodes to 10 chars
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET	HOME_ZIP_PC = LEFT(HOME_ZIP_PC, 10)
	WHERE LEN(HOME_ZIP_PC) > 10

	-- Format PhoneHome
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET HOME_PHONE = '(' + SUBSTRING(HOME_PHONE, 1, 3) + ') ' + SUBSTRING(HOME_PHONE, 5, 12)  
	WHERE HOME_PHONE LIKE '[0-9][0-9][0-9]-[0-9][0-9][0-9]-[0-9][0-9][0-9][0-9]'


	-- Update Dates to DT
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET	BIRTH_DATE_DT			= CONVERT(VARCHAR, CONVERT(DATETIME, SUBSTRING(BIRTH_DATE, 5,4) + SUBSTRING(BIRTH_DATE, 1,2) + SUBSTRING(BIRTH_DATE, 3,2)), 111)
		, FIRST_START_DATE_DT	= CONVERT(VARCHAR, CONVERT(DATETIME, SUBSTRING(FIRST_START_DATE, 5,4) + SUBSTRING(FIRST_START_DATE, 1,2) + SUBSTRING(FIRST_START_DATE, 3,2)), 111)

	--===============================================================================================
	-- Error Checking
	--===============================================================================================
	-- 2 = Reject if SECOND_ID is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
	WHERE ProcessedDate IS NULL
		AND NULLIF(SECOND_ID, '') IS NULL 

	-- 4 = Reject if SECOND_ID is non-numeric
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 4
	WHERE ProcessedDate IS NULL
		AND ASCII(SECOND_ID) NOT BETWEEN 48 and 57

	-- 4096 = Check for Duplicate EmployeeNumber in file
	UPDATE T
	SET	 T.ProcessedDate = GETDATE()	
		, T.ProcessedStatus = COALESCE(ProcessedStatus, 0) + 4096
	FROM dbo.EXM_EMPLOYEE_FEED_110390 T
		INNER JOIN
			(
				SELECT	SECOND_ID
				FROM dbo.EXM_EMPLOYEE_FEED_110390
				GROUP BY SECOND_ID
				HAVING COUNT(*) > 1
			) A ON A.SECOND_ID = T.SECOND_ID

	-- 8 = Reject if LEN of SECOND_ID is greater than 6
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	WHERE ProcessedDate IS NULL
		AND LEN(SECOND_ID) > 6

	-- 16 = Reject if LAST_NAME or FIRST_NAME is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	WHERE ProcessedDate IS NULL 
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	--==============================================================================================================
	-- Update ORG9_ID (WorkGroup)
	--==============================================================================================================
	-- If Location is null, workgroup is all locations
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET ORG9_NAME = 'CSX Catch All Location'
	WHERE ProcessedDate IS NULL
		AND ORG9_NAME IS NULL

	-- If job is an INTERMODAL job (POSITIONDEF-NOTE = 'INTERMODAL') update ORG9_ID to 260700 (CSX- Intermodal)
	UPDATE T
	SET T.ORG9_ID = '260700'
	FROM dbo.EXM_EMPLOYEE_FEED_110390 T
		INNER JOIN dbo.POSITIONDEF PD ON PD.DESCRIPTION = T.JOB
									AND CONVERT(VARCHAR(25), PD.NOTE) = 'INTERMODAL'
	WHERE ProcessedDate IS NULL

	-- Update ORG9_ID base on WorkGroup
	UPDATE T
	SET T.ORG9_ID = W.ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110390 T
		LEFT OUTER JOIN	dbo.EXM_EMPLOYEE_FEED_110390_WorkGroups W ON REPLACE(REPLACE(T.ORG9_NAME, ' ',''),'-','') = REPLACE(REPLACE(W.LocationDescription, ' ',''),'-','')
	WHERE ProcessedDate IS NULL
		AND T.ORG9_ID IS NULL

	-- 32 = If WorkGroup does not exist, error, no ORG9_ID
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET	ProcessedDate = GETDATE()	
		, ProcessedStatus = 32
	WHERE ProcessedDate IS NULL
		AND ORG9_ID IS NULL

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	-- Existing Personnel
	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE, FIRST_START_DATE
										, CURRENT_START_DATE, EMPLOYMENT_STATUS, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, GENDER, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, EMPLOYMENT_STATUS
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, GENDER
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					AS CompSTR
		FROM
		(
			SELECT	EMPLOYEE_ID
					, SECOND_ID
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(ORG2_ID,'')			AS ORG2_ID
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(CURRENT_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(EMPLOYMENT_STATUS,'')	AS EMPLOYMENT_STATUS
					, NULLIF(HOME_ADDRESS,'')		AS HOME_ADDRESS
					, NULLIF(HOME_CITY,'')			AS HOME_CITY
					, NULLIF(HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(HOME_ZIP_PC,'')		AS HOME_ZIP_PC
					, NULLIF(HOME_PHONE,'')			AS HOME_PHONE
					, NULLIF(GENDER,'')				AS GENDER
			FROM dbo.PERSONNEL
			WHERE ORG2_ID = @VAR_ORG2_ID
		) X

	--===========================================================================================================================================
	-- See if EMPLOYEE_ID Record exists in the dbo.PERSONNEL table
	UPDATE T
	SET	EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110390 T
		INNER JOIN	#TMP_EXISTING_PERSONNEL P ON P.SECOND_ID = T.SECOND_ID
											AND P.LAST_NAME = T.LAST_NAME
											AND P.FIRST_NAME = T.FIRST_NAME
											AND P.BIRTH_DATE = T.BIRTH_DATE_DT
	WHERE COALESCE(T.ProcessedStatus, 0) & 4126 = 0 -- Do not include 2, 4, 8, 16, 4096

	--===========================================================================================================================================
	-- Feed Personnel
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG2_ID, ORG9_ID, BIRTH_DATE, FIRST_START_DATE
									, CURRENT_START_DATE, EMPLOYMENT_STATUS, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, GENDER, CompSTR)
		SELECT	EMPLOYEE_ID
				, SECOND_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, ORG2_ID
				, ORG9_ID
				, BIRTH_DATE
				, FIRST_START_DATE
				, CURRENT_START_DATE
				, EMPLOYMENT_STATUS
				, HOME_ADDRESS
				, HOME_CITY
				, HOME_STATE_PROV
				, HOME_ZIP_PC
				, HOME_PHONE
				, GENDER
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG2_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(EMPLOYMENT_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_PHONE))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					AS CompSTR
		FROM
		(
			SELECT	E.EMPLOYEE_ID
					, E.SECOND_ID
					, NULLIF(E.LAST_NAME,'')			AS LAST_NAME
					, NULLIF(E.FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(E.MIDDLE_NAME,'')			AS MIDDLE_NAME
					, NULLIF(E.ORG2_ID,'')				AS ORG2_ID
					-- Keep Personnel ORG9_ID if ProcessedStatus = 32 because WorkGroup does not exist
					, CASE WHEN COALESCE(E.ProcessedStatus, 0) & 32 = 32 THEN P.ORG9_ID ELSE NULLIF(E.ORG9_ID,'') END AS ORG9_ID
					, NULLIF(E.BIRTH_DATE_DT,'')		AS BIRTH_DATE
					, NULLIF(E.FIRST_START_DATE_DT,'')	AS FIRST_START_DATE
					, NULLIF(E.FIRST_START_DATE_DT,'')	AS CURRENT_START_DATE
					, NULLIF(CASE WHEN E.EMPLOYMENT_STATUS = 'A' THEN 'Active' ELSE 'NLE' END,'')	AS EMPLOYMENT_STATUS
					, NULLIF(COALESCE(E.HOME_ADDRESS, '') + ' ' + COALESCE(E.HOME_ADDRESS2, ''),'')		AS HOME_ADDRESS
					, NULLIF(E.HOME_CITY,'')			AS HOME_CITY
					, NULLIF(E.HOME_STATE_PROV,'')		AS HOME_STATE_PROV
					, NULLIF(E.HOME_ZIP_PC,'')			AS HOME_ZIP_PC
					, NULLIF(E.HOME_PHONE,'')			AS HOME_PHONE
					, NULLIF(CASE WHEN E.GENDER = 'F' THEN 'Female' ELSE 'Male' END,'') AS GENDER
			FROM dbo.EXM_EMPLOYEE_FEED_110390 E
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = E.EMPLOYEE_ID
			WHERE COALESCE(E.ProcessedStatus, 0) & 4126 = 0  -- Do not include 2, 4, 8, 16, 4096
		) X

	--===========================================================================================================================================
	-- Compare the ##TMP_UPDATE_PERSONNEL and the #TMP_EXISTING_PERSONNEL tables and UPDATE only the differences in the PERSONNEL table
	-- Position, Job and Gang updates will be done later
	--===========================================================================================================================================
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.LAST_NAME			= F.LAST_NAME
		, P.FIRST_NAME			= F.FIRST_NAME
		, P.MIDDLE_NAME			= F.MIDDLE_NAME
		, P.ORG2_ID				= F.ORG2_ID
		, P.ORG9_ID				= F.ORG9_ID
		, P.BIRTH_DATE			= F.BIRTH_DATE
		, P.FIRST_START_DATE	= F.FIRST_START_DATE
		, P.CURRENT_START_DATE	= F.CURRENT_START_DATE
		, P.EMPLOYMENT_STATUS	= F.EMPLOYMENT_STATUS
		, P.HOME_ADDRESS		= F.HOME_ADDRESS
		, P.HOME_CITY			= F.HOME_CITY
		, P.HOME_STATE_PROV		= F.HOME_STATE_PROV
		, P.HOME_ZIP_PC			= F.HOME_ZIP_PC
		, P.HOME_PHONE			= F.HOME_PHONE
		, P.GENDER				= F.GENDER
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
						, U.BIRTH_DATE
						, U.FIRST_START_DATE
						, U.CURRENT_START_DATE
						, U.EMPLOYMENT_STATUS
						, U.HOME_ADDRESS
						, U.HOME_CITY
						, U.HOME_STATE_PROV
						, U.HOME_ZIP_PC
						, U.HOME_PHONE
						, U.GENDER
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID

	-- 1 = UPDATED Record
	UPDATE F
	SET F.ProcessedStatus = 1
		, F.ProcessedDate = GETDATE()
	FROM dbo.EXM_EMPLOYEE_FEED_110390 F
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR
			ON U.EMPLOYEE_ID = F.EMPLOYEE_ID
	WHERE COALESCE(F.ProcessedStatus, 0) = 0

	--===========================================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
				, BIRTH_DATE, GENDER, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, HOME_PHONE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser			AS MOD_USR_NAME
				, GETDATE()					AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')		AS SECOND_ID
				, NULLIF(LAST_NAME, '')		AS LAST_NAME
				, NULLIF(FIRST_NAME, '')	AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')	AS MIDDLE_NAME
				, NULLIF(CASE WHEN EMPLOYMENT_STATUS = 'A' THEN 'Active' ELSE 'NLE' END,'')	AS EMPLOYMENT_STATUS
				, NULLIF(FIRST_START_DATE_DT,'')	AS FIRST_START_DATE
				, NULLIF(FIRST_START_DATE_DT,'')	AS CURRENT_START_DATE
				, NULLIF(BIRTH_DATE_DT,'')		AS BIRTH_DATE
				, NULLIF(CASE WHEN GENDER = 'F' THEN 'Female' ELSE 'Male' END,'') AS GENDER
				, NULLIF(COALESCE(HOME_ADDRESS, '') + ' ' + COALESCE(HOME_ADDRESS2, ''),'')		AS HOME_ADDRESS
				, NULLIF(HOME_CITY,'')			AS HOME_CITY
				, NULLIF(HOME_STATE_PROV,'')	AS HOME_STATE_PROV
				, NULLIF(HOME_ZIP_PC,'')		AS HOME_ZIP_PC
				, NULLIF(HOME_PHONE,'')			AS HOME_PHONE
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID					AS ORG1_ID
				, NULLIF(ORG2_ID, '')			AS ORG2_ID
				, NULLIF(ORG9_ID, '')			AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_110390
		WHERE EMPLOYEE_ID IS NULL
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
	FROM dbo.EXM_EMPLOYEE_FEED_110390  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL

	-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL where the employee does not exist in the staging table
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_110390 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(T.ProcessedStatus, 0) & 4126 = 0  -- Do not include 2, 4, 8, 16, 4096
		AND COALESCE(P.EMPLOYMENT_STATUS, '') <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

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
					, T.DEPARTMENT				AS DESCRIPTION
					, NULL						AS NOTE
					, T.ORG2_ID					AS T0
		FROM dbo.EXM_EMPLOYEE_FEED_110390 T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
			WHERE TD.VALID_START_DATE IS NULL
				AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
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
				FROM dbo.EXM_EMPLOYEE_FEED_110390 T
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
				WHERE PT.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PT.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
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
		FROM dbo.EXM_EMPLOYEE_FEED_110390 T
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
		WHERE T.EMPLOYEE_ID IS NOT NULL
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
					, T.JOB				AS DESCRIPTION
					, @VAR_ORG1_ID				AS ORG1_ID
					, T.ORG2_ID					AS ORG2_ID
			FROM dbo.EXM_EMPLOYEE_FEED_110390 T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
			WHERE NULLIF(PD.DESCRIPTION, '') IS NULL
				AND NULLIF(T.JOB, '') IS NOT NULL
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
				FROM dbo.EXM_EMPLOYEE_FEED_110390 T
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
							AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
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
				WHERE PP.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PP.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.JOB, '') IS NOT NULL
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
		FROM dbo.EXM_EMPLOYEE_FEED_110390 T
			INNER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
									AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB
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
	-- ============================================================================================================
	-- Done with POSITION process
	-- ============================================================================================================

	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_110390
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE ProcessedDate IS NULL
		AND ProcessedStatus IS NULL
		AND EMPLOYEE_ID IS NOT NULL

	-- ===================================================================================================================
	-- UPDATE ORG9_ID in the dbo.HEARING table from the ORG9_ID in the demographics, only for tests in the past 30 days
	-- ===================================================================================================================
	UPDATE H
	SET	 H.ORG9_ID = T.ORG9_ID
		, H.MOD_USR_NAME = @VAR_CurrentUser
		, H.MOD_DATE_TIME = GETDATE()
	FROM dbo.HEARING H
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_110390 T ON T.ORG2_ID = H.ORG2_ID
												AND T.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND T.ORG9_ID <> H.ORG9_ID
	WHERE H.TEST_DATE > DATEADD(MONTH, -1, DATEADD(DAY, 0, DATEDIFF(DAY, 0, CONVERT(DATETIME, CONVERT(DATE, T.ProcessedDate)))))

	-- ===================================================================================================================
	-- Insert and process any test records that are in the dbo.EXMCDF_LHI_DataImport_CSX_Holding '
	-- for employees in the demographic file
	-- ===================================================================================================================
	DECLARE	@VAR_SourceFileName varchar(50)
	SET @VAR_SourceFileName = REPLACE('CSX_Holding|' + CONVERT(VARCHAR(8), GETDATE(), 1) + '|' + CONVERT(VARCHAR(8),GETDATE(),108), ' ','') 

	INSERT INTO dbo.EXMCDF_LHI_DataImport
			(LoadedDate, ProcessedDate, ProcessedStatus
			, EMPLOYEE_ID, SourceFileName
			, ExamineticsSnd_Id, Order_ID, NationalID
			, EmployeeID, LastName, FirstName, MiddleInitial
			, Sex, BirthDate, AgeatTest, Phone, AIMKey
			, MailingAddress, MailingCity, MailingState, MailingPostalCode
			, Test_Id, TestType, TestDate, TesterName, TesterCert
			, CustomerId, ClinicCode, CompanyCode, TestLocationCode
			, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ
			, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
			, AudiometerMake, AudiometerModel, AudiometerSerialNumber, AudiometerCalibrationDate
			, HearingLoss, HearingTested, RelativeLoss, WorkNoise, DizzinessBalance
			, RingingRoaring, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs
			, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit)
	SELECT	DISTINCT L.LoadedDate, L.ProcessedDate, L.ProcessedStatus
			, D.EMPLOYEE_ID, @VAR_SourceFileName + RIGHT(L.SourceFileName,19)
			, L.ExamineticsSnd_Id, L.Order_ID, L.NationalID
			, D.SECOND_ID, L.LastName, L.FirstName, L.MiddleInitial
			, L.Sex, L.BirthDate, L.AgeatTest, L.Phone, L.AIMKey
			, L.MailingAddress, L.MailingCity, L.MailingState, L.MailingPostalCode
			, L.Test_Id, L.TestType, L.TestDate, L.TesterName, L.TesterCert
			, L.CustomerId, L.ClinicCode, L.CompanyCode, L.TestLocationCode
			, L.LEOtoscopics, L.LE500HZ, L.LE1KHZ, L.LE2KHZ, L.LE3KHZ, L.LE4KHZ, L.LE6KHZ, L.LE8KHZ
			, L.REOtoscopics, L.RE500HZ, L.RE1KHZ, L.RE2KHZ, L.RE3KHZ, L.RE4KHZ, L.RE6KHZ, L.RE8KHZ
			, L.AudiometerMake, L.AudiometerModel, L.AudiometerSerialNumber, L.AudiometerCalibrationDate
			, L.HearingLoss, L.HearingTested, L.RelativeLoss, L.WorkNoise, L.DizzinessBalance
			, L.RingingRoaring, L.ExcessiveWax, L.AchesDrainage, L.FirearmsExposure, L.HeadInjury, L.PrescriptionDrugs
			, L.NoisyHobbies, L.MilitaryService, L.EarProtectionUsed, L.RecentNoiseExposure, L.RecentCold, L.RecentPhysicianVisit
	FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding L
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_110390 D ON D.SSNDOBName = RIGHT(L.NationalID, 4)	+ RIGHT('00' + CONVERT(VARCHAR(2),DATEPART(MONTH, L.BirthDate)), 2)
																							+ RIGHT('00' + CONVERT(VARCHAR(2),DATEPART(DAY, L.BirthDate)),2)
																							+ LEFT(L.LastName, 3) + LEFT(L.FirstName, 2)
	WHERE L.ProcessedDate IS NULL
		AND L.ProcessedStatus IS NULL 
		AND D.EMPLOYEE_ID IS NOT NULL
		AND ((CONVERT(VARCHAR(12), L.LoadedDate) + '|' + L.Order_ID + '|' + CONVERT(VARCHAR(10), L.TestDate) + '|'
			+ L.LE500HZ + '|' + L.LE1KHZ + '|' + L.LE2KHZ + '|' + L.LE3KHZ + '|' + L.LE4KHZ + '|' + L.LE6KHZ + '|' + L.LE8KHZ
			+ '|' + L.RE500HZ + '|' + L.RE1KHZ + '|' + L.RE2KHZ + '|' + L.RE3KHZ + '|' + L.RE4KHZ + '|' + L.RE6KHZ + '|' + L.RE8KHZ
			+ '|' + D.EMPLOYEE_ID) NOT IN
				(SELECT CONVERT(VARCHAR(12), L.LoadedDate) + '|' + L.Order_ID + '|' + CONVERT(VARCHAR(10), L.TestDate) + '|'
						+ L.LE500HZ + '|' + L.LE1KHZ + '|' + L.LE2KHZ + '|' + L.LE3KHZ + '|' + L.LE4KHZ + '|' + L.LE6KHZ + '|' + L.LE8KHZ
						+ '|' + L.RE500HZ + '|' + L.RE1KHZ + '|' + L.RE2KHZ + '|' + L.RE3KHZ + '|' + L.RE4KHZ + '|' + L.RE6KHZ + '|' + L.RE8KHZ
						+ '|' + D.EMPLOYEE_ID
				FROM dbo.EXMCDF_LHI_DataImport 
				WHERE EMPLOYEE_ID IS NOT NULL))

	-- Show as processed in the dbo.EXMCDF_LHI_DataImport_CSX_Holding table
	UPDATE	X
	SET	X.EMPLOYEE_ID = L.EMPLOYEE_ID
		, X.ProcessedDate = L.ProcessedDate
		, X.Processedstatus = L.ProcessedStatus		
	FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding X
		INNER JOIN dbo.EXMCDF_LHI_DataImport L ON X.NationalID = L.NationalID
												AND X.LastName = L.LastName
												AND X.FirstName = L.FirstName
												AND X.TestDate = L.TestDate
												AND X.LEOtoscopics = L.LEOtoscopics
												AND X.LE500HZ = L.LE500HZ
												AND X.LE1KHZ = L.LE1KHZ
												AND X.LE2KHZ = L.LE2KHZ
												AND X.LE3KHZ = L.LE3KHZ
												AND X.LE4KHZ = L.LE4KHZ
												AND X.LE6KHZ = L.LE6KHZ
												AND X.LE8KHZ = L.LE8KHZ
												AND X.REOtoscopics = l.REOtoscopics
												AND X.RE500HZ = L.RE500HZ
												AND X.RE1KHZ = L.RE1KHZ
												AND X.RE2KHZ = L.RE2KHZ
												AND X.RE3KHZ = L.RE3KHZ
												AND X.RE4KHZ = L.RE4KHZ
												AND X.RE6KHZ = L.RE6KHZ
												AND X.RE8KHZ = L.RE8KHZ
	WHERE L.EMPLOYEE_ID IS NOT NULL
		AND L.ProcessedDate IS NOT NULL
		AND L.ProcessedStatus <> 4096
		AND X.ProcessedDate IS NULL
		AND X.Processedstatus IS NULL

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

	SET @Output_Name = 'CSX_Demographics'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_100313
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus &		2	= 2
								OR ProcessedStatus &	4	= 4
								OR ProcessedStatus &	8	= 8
								OR ProcessedStatus &	16	= 16
								OR ProcessedStatus &	32	= 32
								OR ProcessedStatus &	4096 = 4096))

	SET @SourceFileName = (SELECT TOP 1 SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_110390 ORDER BY ID DESC)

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
			N'<H1><u>' + @Output_Name + ' Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the ' + @Output_Name + ' update.<br>'
			+ N'<H4>File Name ' + @SourceFileName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>EMPLOYEE_ID</th>'
			+ N'<th>SECOND_ID</th>'
			+ N'<th>LAST_NAME</th>'
			+ N'<th>FIRST_NAME</th>'
			+ N'<th>ORG9_ID</th>'
			+ N'<th>ProcessStatus</th>'
			+ N'</tr>'
			+ CAST (( 
					SELECT	'vertical-align:top'			AS "@style",
							COALESCE(EMPLOYEE_ID, 'N/A')	AS "td"	, '', 
							COALESCE(SECOND_ID, '')			AS "td"	, '',
							COALESCE(LAST_NAME, '')			AS "td"	, '',
							COALESCE(FIRST_NAME, '')		AS "td"	, '',
							COALESCE(ORG9_ID, '')			AS "td"	, '',
							COALESCE(ProcessStatus, '')		AS "td"	, ''
					FROM      
					(
						SELECT	EMPLOYEE_ID
								, SECOND_ID
								, LAST_NAME
								, FIRST_NAME
								, ORG9_ID
								, CASE	WHEN PROCESSEDSTATUS &  2	= 2		THEN 'SECOND_ID is missing'						ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  4	= 4		THEN 'SECOND_ID is non-numeric'					ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  8	= 8		THEN 'Length of SECOND_ID is greater than 6'	ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  16	= 16	THEN 'LAST_NAME or FIRST_NAME is missing'		ELSE ' ' END
								+ CASE	WHEN PROCESSEDSTATUS &  32	= 32	THEN 'WorkGroup does not exist, no ORG9_ID'		ELSE ' ' END 
								+ CASE	WHEN PROCESSEDSTATUS &  4096 = 4096	THEN 'Duplicate SECOND_ID in file'				ELSE ' ' END AS ProcessStatus
						FROM dbo.EXM_EMPLOYEE_FEED_110390 T
						WHERE ProcessedStatus <> 0
							AND (ProcessedStatus &		2	= 2
								OR ProcessedStatus &	4	= 4
								OR ProcessedStatus &	8	= 8
								OR ProcessedStatus &	16	= 16
								OR ProcessedStatus &	32	= 32
								OR ProcessedStatus &	4096 = 4096)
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
