USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_DemographicFeed_Upload_103207_V2]    Script Date: 11/2/2017 2:53:01 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




	--=======================================================================================================================================================
	-- Author:		Randy Frain
	-- Create date: 04/27/2017
	-- Description:	NEW Stored procedure to process BASF Demographic Feed
	--=======================================================================================================================================================
	--=======================================================================================================================================================
	-- Modifications
	-- RKF - 20170918	- Added a check for duplicate Client Codes as there were a couple that started appearing
	--					- Add temp table structure, addition code and error checking with email notificaton
	--=======================================================================================================================================================

alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_103207_V2]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;
	--=======================================================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Any Date is not 8 CHARacters
	-- 4		= Location did not exist in Navision - Re-process
	-- 8		= Employee could not be matched - Re-process
	-- 16		= Duplicate record in file with the same thresholds
	-- 32		= Duplicate record in hearing table with the same thresholds
	-- 64		= The test record in DataPipe Hearing table has different thresholds
	-- 128		= New Employee added to Personnel Table
	-- 256		= Duplicate Client Codes
	-- >= 16384	= Do not reuse - records manually set
	--=======================================================================================================================================================

	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID	= 192

	DECLARE @Date_DefaultTime	DATETIME
	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Personnel's ORG2_ID
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @VAR_CurrentUser	= 'BASF_Feed'				-- Default MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'				-- Default ORG1ID
	SET @VAR_ORG2_ID		= '103207'					-- Default ORG2_ID
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_ServiceType	= 'DATASVCS'

	IF OBJECT_ID('tempdb..#TBL_CC_Dups') IS NOT NULL
		DROP TABLE #TBL_CC_Dups

	CREATE TABLE #TBL_CC_Dups
	(
		ORG_ID			VARCHAR(12)
		, ClientCode	VARCHAR(30)
	)

	IF OBJECT_ID('tempdb..#TMP_Locations') IS NOT NULL
		DROP TABLE #TMP_Locations

	CREATE TABLE #TMP_Locations
	(
		[ID]					INT IDENTITY(1,1) NOT NULL
		, [No_]					VARCHAR(20)
		, [Last Date Modified]	DATETIME
		, [No_ Series]			VARCHAR(10)
		, [Type]				INT
		, [Company No_]			VARCHAR(20)
		, [Company Name]		VARCHAR(30)
		, [Last Time Modified]	DATETIME
		, [set_code]			VARCHAR(30)
		, [Inactive]			TINYINT     
		, [creation_date]		DATETIME
	)

	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25) 
		, LAST_NAME				VARCHAR(30) 
		, FIRST_NAME			VARCHAR(30) 
		, MIDDLE_NAME			VARCHAR(30) 
		, BIRTH_DATE			DATETIME 
		, CURRENT_START_DATE	DATETIME
		, FIRST_START_DATE		DATETIME 
		, GENDER				VARCHAR(6) 
		, EMPLOYMENT_STATUS		VARCHAR(12) 
		, ORG1_ID				VARCHAR(12) 
		, ORG9_ID				VARCHAR(12) 
		, CompSTR				VARCHAR(8000)
	) 

	IF OBJECT_ID('tempdb..#TMP_EXISTING_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_EXISTING_PERSONNEL

	CREATE TABLE #TMP_EXISTING_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25) 
		, LAST_NAME				VARCHAR(30) 
		, FIRST_NAME			VARCHAR(30) 
		, MIDDLE_NAME			VARCHAR(30) 
		, BIRTH_DATE			DATETIME 
		, CURRENT_START_DATE	DATETIME
		, FIRST_START_DATE		DATETIME 
		, GENDER				VARCHAR(6) 
		, EMPLOYMENT_STATUS		VARCHAR(12) 
		, ORG1_ID				VARCHAR(12) 
		, ORG9_ID				VARCHAR(12) 
		, CompSTR				VARCHAR(8000)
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
		[LAST_NAME] [VARCHAR](30) NULL,
		[FIRST_NAME] [VARCHAR](30) NULL,
		[MIDDLE_NAME] [VARCHAR](30) NULL,
		[FORMER_NAME] [VARCHAR](30) NULL,
		[NICKNAME] [VARCHAR](30) NULL,
		[WORK_ADDRESS] [VARCHAR](250) NULL,
		[WORK_PHONE] [VARCHAR](25) NULL,
		[WORK_FAX] [VARCHAR](25) NULL,
		[WORK_MOBILE] [VARCHAR](25) NULL,
		[WORK_PAGER] [VARCHAR](25) NULL,
		[WORK_EMAIL] [VARCHAR](256) NULL,
		[SUPERVISOR_ID] [VARCHAR](25) NULL,
		[ESTAB_NUM] [CHAR](1) NULL,
		[ESTAB_ID] [VARCHAR](12) NULL,
		[EMPLOYMENT_STATUS] [VARCHAR](12) NULL,
		[SENIORITY_DATE] [DATETIME] NULL,
		[GRADE] [VARCHAR](12) NULL,
		[TITLE] [VARCHAR](30) NULL,
		[WORK_FREQUENCY] [VARCHAR](6) NULL,
		[FIRST_START_DATE] [DATETIME] NULL,
		[CURRENT_START_DATE] [DATETIME] NULL,
		[LAST_WORKED_DATE] [DATETIME] NULL,
		[CONTRACTOR_ID] [VARCHAR](12) NULL,
		[EMPLOYEE_TYPE] [VARCHAR](12) NULL,
		[PAY_BASIS] [VARCHAR](10) NULL,
		[SHIFT_ESTAB_NUM] [CHAR](1) NULL,
		[SHIFT_ESTAB_ID] [VARCHAR](12) NULL,
		[SHIFT_ID] [VARCHAR](12) NULL,
		[GENDER] [VARCHAR](6) NULL,
		[MARITAL_STATUS] [VARCHAR](10) NULL,
		[RACE] [VARCHAR](10) NULL,
		[HOME_ADDRESS] [VARCHAR](250) NULL,
		[HOME_CITY] [VARCHAR](50) NULL,
		[HOME_COUNTY_PARISH] [VARCHAR](20) NULL,
		[HOME_STATE_PROV] [VARCHAR](10) NULL,
		[HOME_ZIP_PC] [VARCHAR](10) NULL,
		[HOME_COUNTRY] [VARCHAR](20) NULL,
		[CITIZENSHIP] [VARCHAR](20) NULL,
		[BIRTH_DATE] [DATETIME] NULL,
		[SOCIAL_ID] [VARCHAR](25) NULL,
		[DEPENDENTS_NUMBER] [smallint] NULL,
		[EMERGENCY_CONTACT] [text] NULL,
		[HOME_PHONE] [VARCHAR](25) NULL,
		[HOME_MOBILE] [VARCHAR](25) NULL,
		[HOME_EMAIL] [VARCHAR](256) NULL,
		[PERSONAL_NOTES] [text] NULL,
		[ORG0_NUM] [CHAR](1) NULL DEFAULT ('0'),
		[ORG0_ID] [VARCHAR](12) NULL,
		[ORG1_NUM] [CHAR](1) NULL DEFAULT ('1'),
		[ORG1_ID] [VARCHAR](12) NULL,
		[ORG2_NUM] [CHAR](1) NULL DEFAULT ('2'),
		[ORG2_ID] [VARCHAR](12) NULL,
		[ORG3_NUM] [CHAR](1) NULL DEFAULT ('3'),
		[ORG3_ID] [VARCHAR](12) NULL,
		[ORG4_NUM] [CHAR](1) NULL DEFAULT ('4'),
		[ORG4_ID] [VARCHAR](12) NULL,
		[ORG5_NUM] [CHAR](1) NULL DEFAULT ('5'),
		[ORG5_ID] [VARCHAR](12) NULL,
		[ORG6_NUM] [CHAR](1) NULL DEFAULT ('6'),
		[ORG6_ID] [VARCHAR](12) NULL,
		[ORG7_NUM] [CHAR](1) NULL DEFAULT ('7'),
		[ORG7_ID] [VARCHAR](12) NULL,
		[ORG8_NUM] [CHAR](1) NULL DEFAULT ('8'),
		[ORG8_ID] [VARCHAR](12) NULL,
		[ORG9_NUM] [CHAR](1) NULL DEFAULT ('9'),
		[ORG9_ID] [VARCHAR](12) NULL,
		[ORG_DATE] [DATETIME] NULL
	)

	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
		DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID								INT IDENTITY(1,1) NOT NULL
		, WO_No							VARCHAR(20) NOT NULL
		, ContactEmail					VARCHAR(50) NULL
		, FirstTestDate					DATETIME NULL
		, LastTestDate					DATETIME NULL
		, BATCH_ID						VARCHAR(20) NULL
		, Hearing_Total_Participants	INT NULL
		, Hearing_Tests_Expected		INT NULL
		, Hearing_Tests_Imported		INT NULL
	)

	IF OBJECT_ID('tempdb..#TMP_NEW_HEARING') IS NOT NULL
		DROP TABLE #TMP_NEW_HEARING

		CREATE TABLE #TMP_NEW_HEARING
		(
			ID				INT IDENTITY(1,1) NOT NULL
			, EMPLOYEE_ID	VARCHAR(25) 
			, TEST_DATE		DATETIME 
			, TEST_TIME		DATETIME 
			, MOD_USR_NAME	VARCHAR(20) 
			, MOD_DATE_TIME DATETIME 
			, ORG1_ID		VARCHAR(12) 
			, ORG2_ID		VARCHAR(12) 
			, ORG9_ID		VARCHAR(12) 
			, TEST_TYPE		VARCHAR(10) 
			, NOISE_EXPOSURE DEC(5,1) 
			, TEST_NOTES	TEXT 
			, LEFT_500HZ	SMALLINT 
			, LEFT_1KHZ		SMALLINT 
			, LEFT_2KHZ		SMALLINT 
			, LEFT_3KHZ		SMALLINT 
			, LEFT_4KHZ		SMALLINT 
			, LEFT_6KHZ		SMALLINT 
			, LEFT_8KHZ		SMALLINT 
			, RIGHT_500HZ	SMALLINT 
			, RIGHT_1KHZ	SMALLINT 
			, RIGHT_2KHZ	SMALLINT 
			, RIGHT_3KHZ	SMALLINT 
			, RIGHT_4KHZ	SMALLINT 
			, RIGHT_6KHZ	SMALLINT 
			, RIGHT_8KHZ	SMALLINT 
			, RIGHT_1KHZRT	SMALLINT 
			, BATCH_ID		VARCHAR(20) 
		)

	--=======================================================================================================================================================
	-- Re-process records where location did not exist in Navision, DP
	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	ProcessedDate		= NULL
		, ProcessedStatus	= NULL
		, EMPLOYEE_ID		= NULL
		, ORG9_ID			= NULL
		, BIRTH_DATE_DT		= NULL
		, FIRST_START_DATE_DT	= NULL
		, SECOND_ID			= NULL
		, TEST_DATE_DT		= NULL
		, TEST_TIME_DT		= NULL
		, BATCH_ID			= NULL
	WHERE ProcessedStatus = 4

	--=======================================================================================================================================================
	-- Re-process records where employee could not be matched first time around
	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	ProcessedDate		= NULL
		, ProcessedStatus	= NULL
		, EMPLOYEE_ID		= NULL
		, ORG9_ID			= NULL
		, BIRTH_DATE_DT		= NULL
		, FIRST_START_DATE_DT	= NULL
		, TEST_DATE_DT		= NULL
		, TEST_TIME_DT		= NULL
		, BATCH_ID			= NULL
	WHERE ProcessedStatus = 8

	
	PRINT 'Start formatting cleanup ' + CONVERT(VARCHAR(27), GETDATE())
	--=======================================================================================================================================================
	-- Trim all fields
	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	LAST_NAME				= NULLIF(RTRIM(LTRIM(LAST_NAME)),'')
		, FIRST_NAME			= NULLIF(RTRIM(LTRIM(FIRST_NAME)),'')
		, MIDDLE_NAME			= NULLIF(RTRIM(LTRIM(MIDDLE_NAME)),'')
		, DEPARTMENT			= NULLIF(RTRIM(LTRIM(DEPARTMENT)),'')
		, JOB_TITLE				= NULLIF(RTRIM(LTRIM(JOB_TITLE)),'')
		, EMPLOYMENT_STATUS		= NULLIF(RTRIM(LTRIM(EMPLOYMENT_STATUS)),'')
		, TestLocationCode		= NULLIF(RTRIM(LTRIM(TestLocationCode)),'')
		, Audiometer_SN			= NULLIF(RTRIM(LTRIM(Audiometer_SN)),'')
		, ContactEmail			= NULLIF(RTRIM(LTRIM(ContactEmail)),'')
	WHERE LOG_ID = @PARM_LOGID

	--=======================================================================================================================================================
	-- CONVERT UTF8 to ASCII -- ADDED 20150910 GDG
	--=======================================================================================================================================================
	UPDATE dbo.EXMCDF_DataImport_BASF 
	SET	LAST_NAME = dbo.CONVERT_UTF8_ASCII(LAST_NAME)
	WHERE LOG_ID = @PARM_LOGID
		AND LAST_NAME LIKE '%['+ CHAR(194) + CHAR(195)+']%' 

	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	FIRST_NAME = dbo.CONVERT_UTF8_ASCII(FIRST_NAME) 			
	WHERE LOG_ID = @PARM_LOGID
		AND FIRST_NAME LIKE '%['+ CHAR(194) + CHAR(195)+']%' 

	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	MIDDLE_NAME = dbo.CONVERT_UTF8_ASCII(MIDDLE_NAME)	
	WHERE LOG_ID = @PARM_LOGID
		AND MIDDLE_NAME	LIKE '%['+ CHAR(194) + CHAR(195) + ']%'

	--=======================================================================================================================================================
	-- 2 = Error if dates are not 8 CHARacters
	UPDATE	dbo.EXMCDF_DataImport_BASF
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = 2
	WHERE LOG_ID = @PARM_LOGID
		AND (Len(BIRTH_DATE) <> 8 
			OR Len(TEST_DATE) <> 8 
			OR TEST_DATE IS NULL) 

	--=======================================================================================================================================================
	-- Update Dates to DT
	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	BIRTH_DATE_DT			= CONVERT(VARCHAR, CONVERT(DATETIME, SUBSTRING(BIRTH_DATE, 5,4) + SUBSTRING(BIRTH_DATE, 1,2) + SUBSTRING(BIRTH_DATE, 3,2)), 111)
		, FIRST_START_DATE_DT	= CONVERT(VARCHAR, CONVERT(DATETIME, SUBSTRING(FIRST_START_DATE, 5,4) + SUBSTRING(FIRST_START_DATE, 1,2) + SUBSTRING(FIRST_START_DATE, 3,2)), 111)
		, TEST_DATE_DT			= CONVERT(VARCHAR, CONVERT(DATETIME, SUBSTRING(TEST_DATE, 5,4) + SUBSTRING(TEST_DATE, 1,2) + SUBSTRING(TEST_DATE, 3,2)), 111)
	WHERE LOG_ID = @PARM_LOGID

	--=======================================================================================================================================================
	-- Update Test time if NULL
	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	TEST_TIME_DT = @Date_DefaultTime
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(RTRIM(LTRIM(TEST_TIME)),'') IS NULL

	--=======================================================================================================================================================
	-- Update Genders
	UPDATE dbo.EXMCDF_DataImport_BASF
	SET Gender = 'M'
	WHERE LOG_ID = @PARM_LOGID
		AND Gender NOT IN ('F','M') 

	--=======================================================================================================================================================
	-- Update Second ID
	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	SECOND_ID = REPLACE(LTRIM(REPLACE(REPLACE(RTRIM(LTRIM(EMPLOYEE_NUMBER)),'-',''),'0', ' ')), ' ', '0') 
	WHERE LOG_ID = @PARM_LOGID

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
				AND Inactive = 0
				AND ClientCode IS NOT NULL
		) A
			CROSS APPLY STRING.nodes ('/M') AS Split(A)

	--===========================================================================================================================================
	-- 256 = Duplicate Client Codes
	PRINT 'Start 256 = Duplicate Client Codes ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 256
		FROM dbo.EXMCDF_DataImport_BASF T
		INNER JOIN
			(
				SELECT	ClientCode
				FROM #TBL_CC_Dups 
				GROUP BY ClientCode
				HAVING COUNT(*) > 1
			) CC ON CC.ClientCode = 'BAS' + T.TestLocationCode
	WHERE T.LOG_ID = @PARM_LOGID
	
	--===========================================================================================================================================
	-- Update ORG9_ID
	PRINT 'Start Update ORG9_ID ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ORG9_ID = C1.ORG_ID
	FROM dbo.EXMCDF_DataImport_BASF T
		INNER JOIN #TBL_CC_Dups C1
			INNER JOIN
				(
					SELECT	ClientCode
					FROM #TBL_CC_Dups 
					GROUP BY ClientCode
					HAVING COUNT(*) = 1
				) CC ON CC.ClientCode = C1.ClientCode
			ON C1.ClientCode = 'BAS' + TestLocationCode
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus & 256, 0) <> 256


	--=======================================================================================================================================================
	-- If they do not exist, create new locations
	--=======================================================================================================================================================
	PRINT 'Start If they do not exist, create new locations ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_Locations([No_], [Last Date Modified], [No_ Series], [Type], [Company No_], [Company Name], [Last Time Modified], [set_code], [Inactive], [creation_date])
		SELECT	T.[No_]
				, T.[Last Date Modified]
				, T.[No_ Series]
				, T.[Type]
				, T.[Company No_]
				, T.[Company Name]
				, T.[Last Time Modified]
				, T.[set_code]
				, T.[Inactive]
				, T.[creation_date]
		FROM
		(
			SELECT	DISTINCT NULL									AS [No_]
					, DATEADD(DAY, 0, DATEDIFF(DAY, 0, GETDATE()))	AS [Last Date Modified]
					, 'CONT'										AS [No_ Series]
					, 2												AS [Type]
					, ORG2_ID										AS [Company No_]
					, 'BASF CORPORATION USA'						AS [Company Name]
					, DATEADD(SECOND, DATEPART(SECOND, GETDATE()), DATEADD(MILLISECOND, DATEPART(MILLISECOND, GETDATE()), DATEADD(MINUTE, DATEPART(MINUTE, GETDATE()), (DATEADD(hh,DATEPART(hh,GETDATE()),'1754-01-01'))))) AS [Last Time Modified]
					, 'BAS'+ REPLACE(TestLocationCode, ' ', '')		AS [set_code]
					, 1												AS [Inactive]
					, DATEADD(DAY, 0, DATEDIFF(DAY, 0, GETDATE()))	AS [creation_date]
			FROM dbo.EXMCDF_DataImport_BASF
			WHERE TestLocationCode IS NOT NULL
		) T
			LEFT OUTER JOIN dbo.EXM_ORGINFO O ON O.COMPANY = T.[Company No_]
											AND O.SET_CODE = T.[set_code]
		WHERE O.SET_CODE IS NULL

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_Locations)
	BEGIN
		BEGIN TRANSACTION
		DECLARE @Current_ID int
		SET @Current_ID =	(SELECT [Last No_ Used] 
							FROM EXM_NAVISION.dbo.[Examinetics$No_ Series Line]
							WHERE [Series Code] = 'CONT')
			
		UPDATE #TMP_Locations 
		SET No_ = @Current_Id + ID

		UPDATE EXM_NAVISION.dbo.[Examinetics$No_ Series Line] 
		SET [Last No_ Used] = (SELECT MAX(CONVERT(INT, No_)) FROM #TMP_Locations)
		WHERE [Series Code] = 'CONT'

		INSERT INTO EXM_NAVISION.dbo.Examinetics$Contact
				([No_],[Name],[Search Name],[Name 2],[Address],[Address 2],[City],[Phone No_],[Telex No_]
				,[Territory Code],[Currency Code],[Language Code],[Salesperson Code],[Country_Region Code],[Last Date Modified]
				,[Fax No_],[Telex Answer Back],[VAT Registration No_],[Picture],[Post Code],[County],[E-Mail],[Home Page]
				,[No_ Series],[Type],[Company No_],[Company Name],[Lookup Contact No_],[First Name],[Middle Name],[Surname]
				,[Job Title],[Initials],[Extension No_],[Mobile Phone No_],[Pager],[Organizational Level Code],[Exclude from Segment]
				,[External ID],[Correspondence Type],[Salutation Code],[Search E-Mail],[Last Time Modified]
				,[Facility No_],[Inherit Address],[Region],[Previous Name]
				,[set_code],[XM_Client_ID],[MDP_Client_Pkey],[GP ID],[Time Zone],[Employees],[Testable Employees],[Revenue]
				,[Ticker Symbol],[Secondary e-Mail Address],[Source],[Inactive],[CDT_ICode],[MDP_Location_Pkey],[person_admsuper]
				,[person_opsuper],[contact_mergedwith],[person_title],[person_dept],[last_modified_by],[regulatory_agency],[NAISC_code]
				,[hierarchy_parent],[exploding_company],[creation_date],[consolidated_billing],[contract_parent],[preclearance_rerun]
				,[contact_subsidiary],[XM_Location_ID],[company_abbrev],[spiro_ref],[datapipe_conversion],[email_opt_out]
				,[CTAS_Loc],[CTAS_Rep],[CTAS_Position],[conversion_date],[conversion_pending],[Client_Code],[Sales_Date]
				,[Division], [Auto_VanSprint_Download],[CTAS_Email],[CTAS_GM],[CTAS_GM_Email],[Monthly_Billing],[E-Mail 2]
				)

			SELECT	[No_],'','','','','','','',''
					, '','','','','',[Last Date Modified]
					, '','','','','','','',''
					, [No_ Series],[Type],[Company No_],[Company Name],'','','',''
					, '','','','','','',0
					, '',0,'','',[Last Time Modified]
					, '',0,'',''
					, [set_code],0,0,0,'',0,0,0
					, '','','',[Inactive],'','',''
					, '','','','','','',''
					, '','',[creation_date],0,0,0
					, 0,0,'','',0,0
					, '','','','1753-01-01 00:00:00.000',0,'','1753-01-01 00:00:00.000'
					,0,0,'','','',0,''			
			FROM #TMP_Locations
		COMMIT
	END

	UPDATE dbo.EXMCDF_DataImport_BASF
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = 4
	WHERE ORG9_ID IS NOT NULL
		AND ProcessedStatus IS NULL
		AND ID NOT IN (	SELECT ID 
						FROM dbo.EXMCDF_DataImport_BASF T
							INNER JOIN dbo.EXM_ORGINFO O ON	O.ORG_ID = T.ORG9_ID
						WHERE T.ORG9_ID IS NOT NULL
							AND T.ProcessedStatus IS NULL)

	UPDATE dbo.EXMCDF_DataImport_BASF
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = 4
	WHERE TestLocationCode IS NOT NULL
		AND ORG9_ID IS NULL
		AND ProcessedStatus IS NULL

	--=======================================================================================================================================================
	-- End Create new locations
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Update EMPLOYEE_ID, SECOND_ID must match plus one of the following, DOB, LAST_NAME or FIRST_NAME
	PRINT 'Start Update EMPLOYEE_ID, SECOND_ID must match plus one of the following, DOB, LAST_NAME or FIRST_NAME ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_BASF T
		INNER JOIN dbo.Personnel P ON P.ORG2_ID = T.ORG2_ID 
								AND REPLACE(LTRIM(REPLACE(REPLACE(RTRIM(LTRIM(P.SECOND_ID)),'-',''),'0', ' ')), ' ', '0') = T.SECOND_ID
	WHERE (P.BIRTH_DATE = T.BIRTH_DATE_DT 
			OR P.LAST_NAME = T.LAST_NAME 
			OR P.FIRST_NAME = T.FIRST_NAME) 
		AND (T.ProcessedStatus IS NULL
			OR (T.ProcessedStatus = 2 AND LEN(T.BIRTH_DATE_DT) = 8))
		AND T.EMPLOYEE_ID IS NULL

	--=======================================================================================================================================================
	-- Prepare to update Personnel records
	-- Create #TMP_UPDATE_PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Start Create #TMP_UPDATE_PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, BIRTH_DATE, CURRENT_START_DATE
										, FIRST_START_DATE, GENDER, EMPLOYMENT_STATUS, ORG1_ID, ORG9_ID, CompSTR)
		SELECT	EMPLOYEE_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, BIRTH_DATE
				, CURRENT_START_DATE
				, FIRST_START_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, ORG1_ID
				, ORG9_ID
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ CONVERT(VARCHAR(12), EMPLOYMENT_STATUS) + '~'
					+ COALESCE(ORG1_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'')
					AS CompSTR
		FROM
		(
			SELECT	DISTINCT EMPLOYEE_ID
					, LAST_NAME
					, FIRST_NAME
					, MIDDLE_NAME
					, BIRTH_DATE_DT AS BIRTH_DATE
					, FIRST_START_DATE_DT AS CURRENT_START_DATE
					, FIRST_START_DATE_DT AS FIRST_START_DATE
					, CASE GENDER WHEN 'F' THEN 'Female' ELSE 'Male' END AS GENDER
					, CASE EMPLOYMENT_STATUS WHEN 'T' THEN 'NLE' ELSE 'Active' END AS EMPLOYMENT_STATUS
					, @VAR_ORG1_ID AS ORG1_ID
					, ORG9_ID
			FROM dbo.EXMCDF_DataImport_BASF
			WHERE LOG_ID = @PARM_LOGID
				AND EMPLOYEE_ID IS NOT NULL
		) T

	--CREATE INDEX tmp_ix1 ON #TMP_UPDATE_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--select * from #TMP_UPDATE_PERSONNEL

	--=======================================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	PRINT 'Start Create #TMP_EXISTING_PERSONNEL table' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_EXISTING_PERSONNEL(EMPLOYEE_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, BIRTH_DATE, CURRENT_START_DATE
										, FIRST_START_DATE, GENDER, EMPLOYMENT_STATUS, ORG1_ID, ORG9_ID, CompSTR)
		SELECT	EMPLOYEE_ID
				, LAST_NAME
				, FIRST_NAME
				, MIDDLE_NAME
				, BIRTH_DATE
				, CURRENT_START_DATE
				, FIRST_START_DATE
				, GENDER
				, EMPLOYMENT_STATUS
				, ORG1_ID
				, ORG9_ID
				, COALESCE(EMPLOYEE_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ CONVERT(VARCHAR(12), EMPLOYMENT_STATUS) + '~'
					+ COALESCE(ORG1_ID,'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'')
					AS CompSTR
		FROM dbo.PERSONNEL
		WHERE ORG2_ID = @VAR_ORG2_ID

	--CREATE INDEX tmp_ix1 ON #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, CompSTR)

	--select * from #TMP_EXISTING_PERSONNEL

	--=======================================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	PRINT 'Start Update demographic information for all employees ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE P
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.LAST_NAME			= U.LAST_NAME
		, P.FIRST_NAME			= U.FIRST_NAME
		, P.MIDDLE_NAME			= U.MIDDLE_NAME
		, P.BIRTH_DATE			= U.BIRTH_DATE
		, P.CURRENT_START_DATE	= U.CURRENT_START_DATE
		, P.FIRST_START_DATE	= U.FIRST_START_DATE
		, P.GENDER				= U.GENDER
		, P.EMPLOYMENT_STATUS	= U.EMPLOYMENT_STATUS
		, P.ORG1_ID				= U.ORG1_ID
		, P.ORG9_ID				= U.ORG9_ID
	FROM dbo.PERSONNEL P
		INNER JOIN #TMP_UPDATE_PERSONNEL U
			INNER JOIN #TMP_EXISTING_PERSONNEL E ON E.EMPLOYEE_ID = U.EMPLOYEE_ID
												AND E.CompSTR <> U.CompSTR	
			ON U.EMPLOYEE_ID = P.EMPLOYEE_ID
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- Add new employees to dbo.PERSONNEL table
	--=======================================================================================================================================================
	PRINT 'Start Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO #TMP_NEW_PERSONNEL 
		(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
		, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE, GENDER, EMPLOYMENT_STATUS
		, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	DISTINCT @VAR_CurrentUser AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, SECOND_ID			AS SECOND_ID
				, LAST_NAME			AS LAST_NAME
				, FIRST_NAME		AS FIRST_NAME
				, MIDDLE_NAME		AS MIDDLE_NAME
				, BIRTH_DATE_DT		AS BIRTH_DATE
				, FIRST_START_DATE_DT AS FIRST_START_DATE
				, FIRST_START_DATE_DT AS CURRENT_START_DATE
				, CASE GENDER WHEN 'F' THEN 'Female' ELSE 'Male' END AS GENDER
				, CASE EMPLOYMENT_STATUS WHEN  'T' THEN 'NLE' ELSE 'Active' END AS EMPLOYMENT_STATUS
				, 'Yes'				AS MARITAL_STATUS
				, '9'				AS ESTAB_NUM
				, 'Employee'		AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID		AS ORG1_ID
				, ORG2_ID			AS ORG2_ID
				, ORG9_ID			AS ORG9_ID
		FROM dbo.EXMCDF_DataImport_BASF
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
				, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE, GENDER, EMPLOYMENT_STATUS
				, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME
				, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE, GENDER, EMPLOYMENT_STATUS
				, MARITAL_STATUS, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
		FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	-- 128 = New Employee added to Personnel Table
	PRINT 'Start 128 = New Employee added to Personnel Table' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 128
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_BASF  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL
	--=======================================================================================================================================================
	-- Done Personnel Records for the rest
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- 8 = Error if can't match to personnel
	PRINT 'Start 8 = Error if can not match to personnel ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_BASF
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = 8
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
		AND EMPLOYEE_ID IS NULL	

	--=======================================================================================================================================================
	-- Start DEPARTMENT process
	--=======================================================================================================================================================
	-- Insert into dbo.PERSTASK new DEPARTMENTs if they do not currently exist
	-- Set an Effective Date to be use through out the updating of TASKs, POSITIONs and GANGs
	PRINT 'Start DEPARTMENT process ' + CONVERT(VARCHAR(27), GETDATE())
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
			FROM dbo.EXMCDF_DataImport_BASF T
				LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
											AND LTRIM(RTRIM(TD.DESCRIPTION)) = T.DEPARTMENT
			WHERE T.LOG_ID = @PARM_LOGID
				AND TD.VALID_START_DATE IS NULL
				AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
		) X

	--=======================================================================================================================================================
	--  Update dbo.PERSTASK (DEPARTMENT) TO_DATE for employees that are no longer in their current department
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	FROM dbo.PERSTASK P
		INNER JOIN
			(
				SELECT	DISTINCT T.EMPLOYEE_ID
						, M.MAX_TASK_ID
						, M.MAX_FROM_DATE
				FROM dbo.EXMCDF_DataImport_BASF T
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
				WHERE T.LOG_ID = @PARM_LOGID
					AND PT.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PT.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.DEPARTMENT, '') IS NOT NULL
					AND TD.DESCRIPTION <> TD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_TASK_ID = P.TASK_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=======================================================================================================================================================
	--  Insert into dbo.PERSTASK (DEPARTMENT) employees that have started into a new department
	INSERT INTO dbo.PERSTASK (EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	DISTINCT T.EMPLOYEE_ID
				, TD.TASK_ID
				, TD.VALID_START_DATE
				, CASE WHEN PT.TASK_ID IS NULL THEN T.FIRST_START_DATE ELSE CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) END AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXMCDF_DataImport_BASF T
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
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.EMPLOYEE_ID IS NOT NULL
			AND (TD.TASK_ID <> PT.TASK_ID
				OR PT.TASK_ID IS NULL)
	--=======================================================================================================================================================
	-- Done with DEPARTMENT process
	--=======================================================================================================================================================
	--=======================================================================================================================================================
	-- Start POSITION process
	--=======================================================================================================================================================
	-- Check to see if the POSITIONS already exist in the POSITIONDEF table
	-- Need to look for JOB_ID first and if it does not exist, INSERT
	PRINT 'Start POSITION process ' + CONVERT(VARCHAR(27), GETDATE())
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
					, T.JOB_TITLE				AS DESCRIPTION
					, @VAR_ORG1_ID				AS ORG1_ID
					, T.ORG2_ID					AS ORG2_ID
			FROM dbo.EXMCDF_DataImport_BASF T
				LEFT OUTER JOIN dbo.POSITIONDEF PD ON PD.ORG2_ID = T.ORG2_ID
												AND LTRIM(RTRIM(PD.DESCRIPTION)) = T.JOB_TITLE
			WHERE T.LOG_ID = @PARM_LOGID
				AND NULLIF(PD.DESCRIPTION, '') IS NULL
				AND NULLIF(T.JOB_TITLE, '') IS NOT NULL
		) X

	--=======================================================================================================================================================
	--  Update dbo.PERSPOSITION (POSITION) TO_DATE for employees that are no longer in their current department
	UPDATE P
	SET P.TO_DATE = DATEADD(MINUTE, -1, CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)))
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = @VAR_Effective_Date
	FROM dbo.PERSPOSITION P
		INNER JOIN
			(
				SELECT	DISTINCT T.EMPLOYEE_ID
						, M.MAX_POSITION_ID
						, M.MAX_FROM_DATE
				FROM dbo.EXMCDF_DataImport_BASF T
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
				WHERE T.LOG_ID = @PARM_LOGID
					AND PP.FROM_DATE < CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))
					AND COALESCE(PP.TO_DATE, '99991231') >= CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date))	-- IS NULL
					AND NULLIF(T.JOB_TITLE, '') IS NOT NULL
					AND PD.DESCRIPTION <> PD_DP.DESCRIPTION
			) X ON X.EMPLOYEE_ID = P.EMPLOYEE_ID
				AND X.MAX_POSITION_ID = P.POSITION_ID
				AND X.MAX_FROM_DATE = P.FROM_DATE
	WHERE P.TO_DATE IS NULL

	--=======================================================================================================================================================
	--  Insert into dbo.PERSPOSITION (POSITION) employees that have started into a new job
	INSERT INTO dbo.PERSPOSITION (EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME)
		SELECT	DISTINCT T.EMPLOYEE_ID
				, PD.POSITION_ID
				, PD.VALID_START_DATE
				, CASE WHEN PP.POSITION_ID IS NULL THEN T.FIRST_START_DATE ELSE CONVERT(DATETIME, CONVERT(DATE, @VAR_Effective_Date)) END AS FROM_DATE
				, @VAR_CurrentUser		AS MOD_USR_NAME
				, @VAR_Effective_Date	AS MOD_DATE_TIME
		FROM dbo.EXMCDF_DataImport_BASF T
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
		WHERE T.LOG_ID = @PARM_LOGID
			AND T.EMPLOYEE_ID IS NOT NULL
			AND (PD.POSITION_ID <> PP.POSITION_ID
				OR PP.POSITION_ID IS NULL)
	--=======================================================================================================================================================
	-- Done with POSITION process
	--=======================================================================================================================================================

	--=======================================================================================================================================================
	-- 16 = Check for Duplicate tests in the Feed Table with the same thresholds, error is dup exists
	PRINT 'Start 16 = Check for Duplicate tests in the Feed Table with the same thresholds, error is dup exists ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE	dbo.EXMCDF_DataImport_BASF
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = 16
	WHERE ProcessedDate IS NULL
		AND EMPLOYEE_ID IN (SELECT	EMPLOYEE_ID
							FROM dbo.EXMCDF_DataImport_BASF
							WHERE LOG_ID = @PARM_LOGID
							GROUP BY EMPLOYEE_ID, TEST_DATE_DT, L_500HZ, L_2KHZ, L_3KHZ, L_4KHZ,L_6KHZ, L_8KHZ, R_500HZ, R_2KHZ, R_3KHZ, R_4KHZ, R_6KHZ, R_8KHZ
							HAVING COUNT(EMPLOYEE_ID) > 1) 
		AND NOT ID IN (SELECT MIN(ID)
						FROM dbo.EXMCDF_DataImport_BASF
						WHERE ProcessedDate IS NULL
						GROUP BY EMPLOYEE_ID, TEST_DATE_DT, L_500HZ, L_2KHZ, L_3KHZ, L_4KHZ, L_6KHZ, L_8KHZ, R_500HZ, R_2KHZ, R_3KHZ, R_4KHZ, R_6KHZ, R_8KHZ
						HAVING COUNT(EMPLOYEE_ID) > 1)

	--=======================================================================================================================================================
	-- 32 = Check for Duplicate in Hearing table with the same thresholds
	PRINT 'Start 32 = Check for Duplicate in Hearing table with the same thresholds ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = 32
	FROM dbo.EXMCDF_DataImport_BASF T
		INNER JOIN Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE_DT 
							AND H.ORG2_ID = T.ORG2_ID 
							AND H.LEFT_500HZ = T.L_500hz
							AND H.LEFT_1KHZ = T.L_1KHZ
							AND H.LEFT_2KHZ = T.L_2KHZ
							AND H.LEFT_3KHZ = T.L_3KHZ
							AND H.LEFT_4KHZ = T.L_4KHZ
							AND H.LEFT_6KHZ = T.L_6KHZ
							AND H.LEFT_8KHZ = T.L_8KHZ
							AND H.RIGHT_500HZ = T.R_500hz
							AND H.RIGHT_1KHZ = T.R_1KHZ
							AND H.RIGHT_2KHZ = T.R_2KHZ
							AND H.RIGHT_3KHZ = T.R_3KHZ
							AND H.RIGHT_4KHZ = T.R_4KHZ
							AND H.RIGHT_6KHZ = T.R_6KHZ
							AND H.RIGHT_8KHZ = T.R_8KHZ
	WHERE T.ProcessedDate IS NULL

	--=======================================================================================================================================================
	-- 64 = Check for Duplicate in Hearing table with different thresholds
	PRINT 'Start 64 = Check for Duplicate in Hearing table with different thresholds ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = 64
	FROM dbo.EXMCDF_DataImport_BASF T
		INNER JOIN Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE_DT 
							AND H.ORG2_ID = T.ORG2_ID 
	WHERE T.ProcessedDate IS NULL

	--=======================================================================================================================================================
	-- Update Test Times if there are multiple tests for the same employee on the same date
	PRINT 'Start Update Test Times if there are multiple tests for the same employee on the same date ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.TEST_TIME_DT = B.TEST_TIME_DT
	FROM EXMCDF_DataImport_BASF T
		INNER JOIN
			(
				SELECT	ID
						, DATEADD(MINUTE, ROW_NO, TEST_TIME_DT) AS TEST_TIME_DT
				FROM
				(
					SELECT	ID
							, EMPLOYEE_ID
							, TEST_TIME_DT
							, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, TEST_DATE_DT, TEST_TIME_DT ORDER BY ID) - 1 AS ROW_NO
					FROM EXMCDF_DataImport_BASF 
					WHERE ProcessedDate IS NULL
						AND ProcessedStatus IS NULL
				) A 
				WHERE ROW_NO > 0
			) B ON B.ID = T.ID

	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	PRINT 'Start Create WO in Navision ' + CONVERT(VARCHAR(27), GETDATE())
	-- Get count to be used in the dbo.[Examinetics$Work Order Line] table
	DECLARE @VAR_CT AS INT
	SET @VAR_CT = (	SELECT COUNT(*) 
					FROM dbo.EXMCDF_DataImport_BASF T 
					WHERE LOG_ID = @PARM_LOGID
						AND COALESCE(ProcessedStatus, 0) & 122 = 0)	-- Do not include errors 2, 8, 16, 32, 64

	IF @VAR_CT > 0
	BEGIN
		-- SET @VAR_ServiceStart and @VAR_ServiceEnd
		SET @VAR_ServiceStart = (SELECT MIN(TEST_DATE_DT) 
								FROM dbo.EXMCDF_DataImport_BASF
								WHERE LOG_ID = @PARM_LOGID
									AND COALESCE(ProcessedStatus, 0) & 122 = 0	-- Do not include errors 2, 8, 16, 32, 64
									AND EMPLOYEE_ID IS NOT NULL
									AND BATCH_ID IS NULL)

		SET @VAR_ServiceEnd = (SELECT MAX(TEST_DATE_DT) 
								FROM dbo.EXMCDF_DataImport_BASF
								WHERE LOG_ID = @PARM_LOGID
									AND COALESCE(ProcessedStatus, 0) & 122 = 0	-- Do not include errors 2, 8, 16, 32, 64
									AND EMPLOYEE_ID IS NOT NULL
									AND BATCH_ID IS NULL)

		-- dbo.[Examinetics$Work Order Header]
		Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG2_ID, 'SVCDATAIMPORT', @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '', @WO_No = @VAR_WO_No OUTPUT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Customers]
		Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG2_ID 

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Line]
		Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG2_ID, 'TEST', '5033', @VAR_CT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No
		--=========================================================================================================
		-- END Create WO in Navision
		--=========================================================================================================
		--=======================================================================================================================================================
		-- Batch Creation
		--=======================================================================================================================================================
		PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO #TMP_Batch_Creation (WO_No, ContactEmail, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
			SELECT	@VAR_WO_No			AS WO_No
					, ContactEmail
					, MIN(TEST_DATE_DT) AS FirstTestDate
					, MAX(TEST_DATE_DT) AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported	
			FROM dbo.EXMCDF_DataImport_BASF
			WHERE LOG_ID = @PARM_LOGID
				AND ProcessedStatus IS NULL
				AND EMPLOYEE_ID IS NOT NULL
			GROUP BY ContactEmail

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_Batch_Creation)
		BEGIN
			BEGIN TRANSACTION
		
			DECLARE @BatchCount				INT 
			DECLARE @BatchCurrentNumberOUT	INT
			DECLARE @BatchNewSerialNumberLow INT
			SET @BatchCount = (SELECT COUNT(*) from #TMP_Batch_Creation)

			EXEC dbo.up_EXM_GetSerialNumber 'BATCH', @BatchCount, @BatchCurrentNumberOUT OUTPUT

			IF @BatchCurrentNumberOUT <= 0 
			BEGIN
				PRINT 'ERROR: Could not acquire new IDs for new batch.' 
				RETURN
			END

			SET @BatchNewSerialNumberLow = @BatchCurrentNumberOUT - (@BatchCount - 1)

			UPDATE #TMP_Batch_Creation
			SET BATCH_ID = @BatchNewSerialNumberLow + (ID-1)

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop
									, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Date_QC_Completed)

				SELECT	BATCH_ID						AS BATCH_ID
						, @VAR_CurrentUser				AS MOD_USR_NAME
						, GETDATE()						AS MOD_DATE_TIME
						, LEFT((CONVERT(VARCHAR(10), FirstTestDate, 101) + ' - ' 
							+ CONVERT(VARCHAR(10), LastTestDate, 101) + ', ' 
							+ ContactEmail), 50)		AS DESCRIPTION
						, WO_No							AS WO_No
						,'CLIENT'						AS Source_Type
						, @VAR_CurrentUser				AS Source_Detail
						, @VAR_ORG2_ID					AS Company_No
						, FirstTestDate					AS Start
						, LastTestDate					AS Stop
						, Hearing_Total_Participants	AS Hearing_Total_Participants
						, Hearing_Tests_Expected		AS Hearing_Tests_Expected	
						, Hearing_Tests_Imported		AS Hearing_Tests_Imported	
						, GETDATE()						AS Hearing_Date_Imported		
						, @VAR_CurrentUser				AS Hearing_Name_Importer		
						, GETDATE()						AS Hearing_Date_QC_Completed		
				FROM #TMP_Batch_Creation
			COMMIT
		END

		UPDATE B
		SET	BATCH_ID = T.BATCH_ID
		FROM dbo.EXMCDF_DataImport_BASF B
			INNER JOIN #TMP_Batch_Creation T ON T.ContactEmail = B.ContactEmail
		WHERE B.LOG_ID = @PARM_LOGID
			AND B.ProcessedStatus IS NULL
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================

		--=======================================================================================================================================================
		-- Insert into Hearing table
		--=======================================================================================================================================================
		PRINT 'Start Insert into Hearing table ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO	#TMP_NEW_HEARING
			SELECT	EMPLOYEE_ID
					, TEST_DATE_DT
					, TEST_TIME_DT
					, @VAR_CurrentUser	AS MOD_USR_NAME
					, GETDATE()			AS MOD_DATE_TIME
					, @VAR_ORG1_ID		AS ORG1_ID
					, ORG2_ID
					, ORG9_ID
					, 'A'				AS TEST_TYPE
					,'999'				AS NOISE_EXPOSURE
					,'Audiometer: ' + Audiometer_SN AS TEST_NOTES
					, L_500HZ			AS LEFT_500HZ
					, L_1KHZ			AS LEFT_1KHZ
					, L_2KHZ			AS LEFT_2KHZ
					, L_3KHZ			AS LEFT_3KHZ
					, L_4KHZ			AS LEFT_4KHZ
					, L_6KHZ			AS LEFT_6KHZ
					, L_8KHZ			AS LEFT_8KHZ
					, R_500HZ			AS RIGHT_500HZ
					, R_1KHZ			AS RIGHT_1KHZ
					, R_2KHZ			AS RIGHT_2KHZ
					, R_3KHZ			AS RIGHT_3KHZ
					, R_4KHZ			AS RIGHT_4KHZ
					, R_6KHZ			AS RIGHT_6KHZ
					, R_8KHZ			AS RIGHT_8KHZ
					, R_1KHZ			AS RIGHT_1KHZRT
					, BATCH_ID			AS BATCH_ID
			FROM dbo.EXMCDF_DataImport_BASF
			WHERE LOG_ID = @PARM_LOGID
				AND ProcessedStatus IS NULL

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_HEARING)
		BEGIN
			BEGIN TRANSACTION

			INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE, TEST_NOTES
										, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
										, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID)
				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE, TEST_NOTES
						, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
						, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID
				FROM #TMP_NEW_HEARING
	
			COMMIT
		--=======================================================================================================================================================
		-- End inserting into Hearing table
		--=======================================================================================================================================================

		--=======================================================================================================================================================
		-- 0 = Processed successfully
		--=======================================================================================================================================================
			UPDATE dbo.EXMCDF_DataImport_BASF
			SET	ProcessedDate = GETDATE()
				, ProcessedStatus = 0
			WHERE LOG_ID = @PARM_LOGID
				AND ProcessedStatus IS NULL
		END
	END

	--=======================================================================================================================================================
	-- Send Emails
	--=======================================================================================================================================================
	-- Batch Creation Email
	PRINT 'Start Batch Creation Email ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @Output_Name VARCHAR(50)
	SET @Output_Name = 'BASFDataFeedBatchCreation'

	IF EXISTS (	SELECT 1 
				FROM #TMP_Batch_Creation CR
					LEFT OUTER JOIN 
						(
							SELECT	BATCH_ID
									, COUNT(*) AS TestCount 
							FROM dbo.EXMCDF_DataImport_BASF
							WHERE LOG_ID  = @PARM_LOGID
								AND BATCH_ID IS NOT NULL
								AND EMPLOYEE_ID IS NOT NULL
								AND ProcessedStatus = 0
							GROUP BY BATCH_ID
						) CNT on CNT.BATCH_ID = CR.BATCH_ID
				WHERE CR.BATCH_ID IS NOT NULL)
		AND 
			EXISTS (SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0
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

		SELECT	@EmailSubject		= EmailSubject
				--, @EmailTO = 'randy.frain@examinetics.com'
				, @EmailTO			= EmailTo
				, @EmailCC			= EmailCC
				, @EmailBC			= EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom		= NULLIF(EmailFrom , 'Default')
				, @EmailImportance	= EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date AND End_Date 
			AND Deleted = 0  

		DECLARE @tableHTML  NVARCHAR(MAX) ;

		SET @tableHTML =
			N'<H1>BASF Batch Creation</H1>'
			+ N'<H4>The following batch records have been created by the BASF data feed.</H4>'
			+ N'<H4>' + CONVERT(VARCHAR(128), serverproperty('servername')) + ':' + db_name() +'</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>WO No</th>'
			+ N'<th>Batch ID</th>'
			+ N'<th>Site Contact</th>'
			+ N'<th>From</th>'
			+ N'<th>To</th>'
			+ N'<th>Tests Loaded</th>'
			+ N'</tr>' + '<center>'
			+ CAST ( ( SELECT	td = CR.WO_No, '',
								td = CR.BATCH_ID, '',
								td = CR.ContactEmail, '',
								td = CONVERT(CHAR(10), CR.FirstTestDate, 101), '',
								td = CONVERT(CHAR(10), CR.LastTestDate, 101), '',
								td = CONVERT(CHAR(10), CNT.testcount), ''
						FROM #TMP_Batch_Creation CR
							LEFT OUTER JOIN
								(
									SELECT	BATCH_ID
											, COUNT(*) AS TestCount 
									FROM dbo.EXMCDF_DataImport_BASF 
									WHERE LOG_ID = @PARM_LOGID
										AND BATCH_ID IS NOT NULL
										AND EMPLOYEE_ID IS NOT NULL
										AND ProcessedStatus = 0
									GROUP BY BATCH_ID
								) CNT on CNT.BATCH_ID = CR.BATCH_ID
						WHERE CR.BATCH_ID IS NOT NULL
						ORDER BY CR.BATCH_ID
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX) ) 
				+ N'</table>' ;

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
				, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
	END 
	--=======================================================================================================================================================
	-- SEND ERRORS EMAIL
	PRINT 'Start SEND ERRORS EMAIL ' + CONVERT(VARCHAR(27), GETDATE())
	SET @Output_Name = 'BASFDataFeedErrors'

	IF EXISTS (	SELECT 1 
				FROM dbo.EXMCDF_DataImport_BASF
				WHERE LOG_ID = @PARM_LOGID
					AND ProcessedStatus BETWEEN 1 AND 16383
					AND ProcessedStatus & 16 <> 16 
					AND processedStatus & 32 <> 32 
					AND ProcessedStatus & 128 <> 128 
				)   
		AND 
			EXISTS (SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0
					)
	BEGIN
		SELECT	@EmailSubject		= EmailSubject
				--, @EmailTO = 'randy.frain@examinetics.com'
				, @EmailTO			= EmailTo
				, @EmailCC			= EmailCC
				, @EmailBC			= EmailBC
				, @EmailProfileName = EmailProfileName 
				, @EmailFrom		= NULLIF(EmailFrom , 'Default')
				, @EmailImportance	= EmailImportance 
				, @EmailSensitivity = EmailSensitivity 
		FROM EXM_QC_DESTINATION 
		WHERE Output_Server = @@SERVERNAME 
			AND Output_Name = @Output_Name
			AND Output_Type = 'Email'
			AND GETDATE() BETWEEN Start_Date AND End_Date 
			AND Deleted = 0  
			
		SET @tableHTML =
			+ N'<H1>BASF Demographic Update Errors</H1>'
			+ N'<H4>The following errors were observed by the BASF demographic update.</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>ID</th>'
			+ N'<th>Last Name</th>'
			+ N'<th>First Name</th>'
			+ N'<th>Middle Name</th>'
			+ N'<th>Birth Date</th>'
			+ N'<th>Second ID</th>'
			+ N'<th>ORG9_ID</th>'
			+ N'<th>Client Code</th>'
			+ N'<th>Processed Status</th>'
			+ N'<th>Comment</th>'
			+ N'</tr>' 
			+ CAST ((SELECT td = coalesce(			ID				, '')	, '',
							td = coalesce(			LAST_NAME		, '')	, '',
							td = coalesce(			FIRST_NAME		, '')	, '',
							td = coalesce(			MIDDLE_NAME		, '')	, '',
							td = CONVERT(CHAR(15),	BIRTH_DATE_DT	, 101)	, '',	
							td = coalesce(			SECOND_ID		, '')	, '',
							td = coalesce(			ORG9_ID			, '')	, '',
							td = coalesce(			'BASF' + TestLocationCode	, '')	, '',
							td = coalesce(			ProcessedStatus	, '')	, '',
							td = coalesce(			
											CASE WHEN ProcessedStatus &  2	 = 2	THEN '[A date is not 8 Characters as expected]' ELSE '' END +  
											CASE WHEN ProcessedStatus &  4	 = 4	THEN '[Location did not exist in Navision - will be re-processed]' ELSE '' END + 
											CASE WHEN ProcessedStatus &  8	 = 8	THEN '[employee could not be matched - will be re-processed]' ELSE '' END + 
											CASE WHEN ProcessedStatus &  64	 = 64	THEN '[The test record in DataPipe Hearing table has different thresholds]' ELSE '' END +
											CASE WHEN ProcessedStatus &  256 = 256	THEN '[Duplicate Client Codes]' ELSE '' END, '') , ''
					FROM dbo.EXMCDF_DataImport_BASF
					WHERE LOG_ID = @PARM_LOGID
						AND ProcessedStatus BETWEEN 1 AND 16383
						AND ProcessedStatus & 16 <> 16 
						AND ProcessedStatus & 32 <> 32 
						AND ProcessedStatus & 128 <> 128 
					ORDER BY LAST_NAME
							, FIRST_NAME
							, SECOND_ID
							, EMPLOYEE_ID 
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX) ) 
			+ N'</table>' 
			+ N'<i>' 
			+ CONVERT(VARCHAR(128), (SELECT COUNT(*) 
									FROM  EXMCDF_DataImport_BASF
									WHERE LOG_ID = @PARM_LOGID
										AND ProcessedStatus BETWEEN 1 AND 16383
										AND ProcessedStatus & 16 <> 16 
										AND ProcessedStatus & 32 <> 32 
										AND ProcessedStatus & 128 <> 128)) 
			+'</i></p>' 
			+ N'<i>' 
			+ CONVERT(VARCHAR(128), serverproperty('servername')) + ':' + db_name() 
			+'</i>';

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
			, @sensitivity = @EmailSensitivity  -- 'Normal|Personal|Private|Confidential'
	END 
END


GO


