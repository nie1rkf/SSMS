USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 7/29/2016
-- Description:	Stored procedure to process Quad Graphics Demographic file.
-- ======================================================================================================================
alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_110630]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;
-- =============================================
-- Status Codes
-- 0		= Processed successfully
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
DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 110630

SET @VAR_CurrentUser	= 'QuadGraphic_Demo'	-- For MOD_USER_NAME
SET @VAR_ORG1_ID		= 'EXAMINETICS'			-- Default ORG1_ID
SET @VAR_ORG2_ID		= '110630'				-- Default ORG2_ID

--===========================================================================================================================================
-- Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, DEPARTMENT, POSITION, WORK_EMAIL, JOB_DESCRIPTION
UPDATE dbo.EXM_EMPLOYEE_FEED_110630
SET	SECOND_ID = RIGHT('000000000' + SECOND_ID, 9)
WHERE SECOND_ID IS NOT NULL
	AND LEN(LTRIM(RTRIM([SECOND_ID]))) < 9

UPDATE dbo.EXM_EMPLOYEE_FEED_110630
SET LAST_NAME			= UPPER(LTRIM(RTRIM(LAST_NAME)))
	, FIRST_NAME		= UPPER(LTRIM(RTRIM(FIRST_NAME)))
	, MIDDLE_NAME		= UPPER(LTRIM(RTRIM(MIDDLE_NAME)))
	, GENDER			= CASE GENDER
							WHEN 'M' THEN 'Male'
							WHEN 'F' THEN 'Female' ELSE 'Male' END
	, EMPLOYMENT_STATUS	= CASE EMPLOYMENT_STATUS
							WHEN 'Y' THEN 'Active'
							WHEN 'N' THEN 'NLE' ELSE EMPLOYMENT_STATUS END
	, DEPT_DESCRIPTION	= UPPER(LTRIM(RTRIM(DEPT_DESCRIPTION)))
	, JOB_DESCRIPTION	= UPPER(LTRIM(RTRIM(JOB_DESCRIPTION)))

--===========================================================================================================================================
-- 2 =	Conflicting or BAD SecondID
UPDATE dbo.EXM_EMPLOYEE_FEED_110630
SET ProcessedDate = GETDATE()
	, Processedstatus = COALESCE(Processedstatus, 0) + 2
WHERE NULLIF(REPLACE(SECOND_ID, 0, ''), '') IS NULL

UPDATE T
SET ProcessedDate = GETDATE()
	, Processedstatus = COALESCE(Processedstatus, 0) + 2
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
							AND P.ORG9_ID = T.ORG9_ID
							AND P.LAST_NAME = T.LAST_NAME
							AND P.FIRST_NAME = T.FIRST_NAME
							AND P.BIRTH_DATE = T.BIRTH_DATE
							AND P.GENDER = T.GENDER
							AND (P.FIRST_START_DATE = T.FIRST_START_DATE OR P.FIRST_START_DATE IS NULL)
							AND P.SECOND_ID <> T.SECOND_ID
WHERE COALESCE(Processedstatus, 0) & 2 <> 2

-- 4 = Duplicate record in file
UPDATE T
SET ProcessedDate = GETDATE()
	, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	INNER JOIN 	
		(
			SELECT	SECOND_ID
			FROM dbo.EXM_EMPLOYEE_FEED_110630
			GROUP BY SECOND_ID
			HAVING COUNT(SECOND_ID) > 1
		) DUP ON DUP.SECOND_ID = T.SECOND_ID

-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
UPDATE dbo.EXM_EMPLOYEE_FEED_110630
SET	ProcessedDate = GETDATE()
	, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
WHERE ProcessedDate IS NULL
	AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

-- 16 = Duplicate SECOND_ID in Personnel table
UPDATE T
SET ProcessedDate = GETDATE()
	, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	LEFT OUTER JOIN 	
		(
			SELECT	ORG2_ID
					, SECOND_ID
					, LAST_NAME
					, FIRST_NAME					
			FROM dbo.PERSONNEL
			WHERE EMPLOYMENT_STATUS = 'Active'
		) DUP ON DUP.ORG2_ID = T.ORG2_ID 
			AND DUP.SECOND_ID = T.SECOND_ID
			AND (DUP.LAST_NAME <> T.LAST_NAME
				OR DUP.FIRST_NAME <> T.FIRST_NAME)
WHERE DUP.SECOND_ID IS NOT NULL



--===========================================================================================================================================
-- Update EMPLOYEE_ID from dbo.PERSONNEL
UPDATE T
SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.SECOND_ID = T.SECOND_ID
WHERE COALESCE(T.ProcessedStatus, 0) = 0

--===========================================================================================================================================
-- Get ORG9_ID
 --Pass #1 -- For Speed
UPDATE T
SET T.ORG9_ID = O.ORG_ID
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	INNER JOIN dbo.EXM_ORGINFO O ON O.ClientCode = T.ClientCode
WHERE T.ORG9_ID IS NULL

 --Pass #2 -- For Speed using the secondary ClientCode (DUP_ClientCode)
UPDATE T
SET T.ORG9_ID = O.ORG_ID
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	INNER JOIN dbo.EXM_ORGINFO O ON O.ClientCode = T.DUP_ClientCode
WHERE T.ORG9_ID IS NULL

-- Pass #3 -- Match the remaining ClientCodes
UPDATE T
SET T.ORG9_ID = O.ORG_ID
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	LEFT OUTER JOIN dbo.EXM_ORGINFO O ON (O.ClientCode LIKE T.ClientCode + '|%'
										OR O.ClientCode LIKE '%|' + T.ClientCode + '|%'
										OR O.ClientCode LIKE '%|' + T.ClientCode)
WHERE T.ORG9_ID IS NULL

-- Pass #4 -- Match the remaining ClientCodes using the secondary ClientCode (DUP_ClientCode)
UPDATE T
SET T.ORG9_ID = O.ORG_ID
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	LEFT OUTER JOIN dbo.EXM_ORGINFO O ON (O.ClientCode LIKE T.DUP_ClientCode + '|%'
										OR O.ClientCode LIKE '%|' + T.DUP_ClientCode + '|%'
										OR O.ClientCode LIKE '%|' + T.DUP_ClientCode)
WHERE T.ORG9_ID IS NULL


-- Pass #5 -- Use the current ORG9_ID that is in the Personnel table
UPDATE T
SET T.ORG9_ID = P.ORG9_ID
FROM dbo.EXM_EMPLOYEE_FEED_110630 T
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
WHERE T.ORG9_ID IS NULL

-- 32 =	No ORG9_ID
UPDATE dbo.EXM_EMPLOYEE_FEED_110630
SET ProcessedDate = GETDATE()
	, Processedstatus = COALESCE(Processedstatus, 0) + 32
WHERE NULLIF(ORG9_ID, '') IS NULL
	AND ClientCode NOT IN ('001', '014', '015', '034', '041', '051', '05E', '074', '0L3', '0Q3', '01C', '01D', '02D', '02X', '03N', '03R', '04K', '04L', '0E6', '0K8', '137', '177')
	AND DUP_ClientCode NOT IN ('001', '02U', '034', '0L3', '137')

--===================================================================================================================
-- All new employees to dbo.PERSONNEL table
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
		(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, EMPLOYMENT_STATUS, FIRST_START_DATE, CURRENT_START_DATE
			, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
	SELECT	@VAR_CurrentUser							AS MOD_USR_NAME
			, GETDATE()									AS MOD_DATE_TIME
			, NULLIF(SECOND_ID, '')						AS SECOND_ID
			, NULLIF(LAST_NAME, '')						AS LAST_NAME
			, NULLIF(FIRST_NAME, '')					AS FIRST_NAME
			, NULLIF(MIDDLE_NAME, '')					AS MIDDLE_NAME
			, NULLIF(EMPLOYMENT_STATUS, '')				AS EMPLOYMENT_STATUS
			, NULLIF(FIRST_START_DATE, '')				AS FIRST_START_DATE
			, NULLIF(FIRST_START_DATE, '')				AS CURRENT_START_DATE
			, NULLIF(BIRTH_DATE, '')					AS BIRTH_DATE
			, NULLIF(GENDER, '')						AS GENDER
			, '9'										AS ESTAB_NUM
			, 'Employee'								AS EMPLOYEE_TYPE
			, @VAR_ORG1_ID								AS ORG1_ID
			, ORG2_ID									AS ORG2_ID
			, ORG9_ID									AS ORG9_ID
	FROM dbo.EXM_EMPLOYEE_FEED_110630
	WHERE EMPLOYEE_ID IS NULL
		AND COALESCE(Processedstatus, 0) & 16 = 0 -- Don't include error codes 2, 4, 8 and 16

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
UPDATE T
SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
	, T.ProcessedDate = GETDATE()
	, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
FROM dbo.EXM_EMPLOYEE_FEED_110630  T
	INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
WHERE T.EMPLOYEE_ID IS NULL

-- 128 = Employee could not be matched - re-process
UPDATE dbo.EXM_EMPLOYEE_FEED_110630
SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
	, ProcessedDate = GETDATE()
WHERE EMPLOYEE_ID IS NULL

--=============================================================================================================
-- Update demographic information for all employees in the Personnel table
UPDATE P
SET	P.MOD_USR_NAME			= @VAR_CurrentUser
	, P.MOD_DATE_TIME		= GETDATE()
	, P.LAST_NAME			= T.LAST_NAME
	, P.FIRST_NAME			= T.FIRST_NAME
	, P.MIDDLE_NAME			= T.MIDDLE_NAME
	, P.ORG9_ID				= T.ORG9_ID
	, P.GENDER				= T.GENDER
	, P.BIRTH_DATE			= T.BIRTH_DATE
	, P.FIRST_START_DATE	= T.FIRST_START_DATE
	, P.CURRENT_START_DATE	= T.FIRST_START_DATE
	, P.EMPLOYMENT_STATUS	= T.EMPLOYMENT_STATUS
FROM dbo.PERSONNEL P
	INNER JOIN dbo.EXM_EMPLOYEE_FEED_110630  T ON T.ORG2_ID = P.ORG2_ID
											AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
WHERE P.ORG2_ID = @VAR_ORG2_ID

--=============================================================================================================
-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL where the employee does not exist in the staging table
UPDATE P
SET	P.MOD_USR_NAME			= @VAR_CurrentUser
	, P.MOD_DATE_TIME		= GETDATE()
	, P.EMPLOYMENT_STATUS	= 'NLE'
FROM dbo.PERSONNEL P
	LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_110630 T ON T.ORG2_ID = P.ORG2_ID
												AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
WHERE P.ORG2_ID = @VAR_ORG2_ID
	AND P.EMPLOYMENT_STATUS <> 'NLE'
	AND T.EMPLOYEE_ID IS NULL

--=============================================================================================================
--  Insert into dbo.PERSTASK new DEPARTMENTs if they do not currently exist
--=============================================================================================================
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
				, T.DEPT_DESCRIPTION	AS DESCRIPTION
				, NULL			AS NOTE
				, T.ORG2_ID		AS T0
		FROM dbo.EXM_EMPLOYEE_FEED_110630 T
			LEFT OUTER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
										AND TD.DESCRIPTION = T.DEPT_DESCRIPTION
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
	FROM dbo.EXM_EMPLOYEE_FEED_110630 T
		INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
								AND TD.DESCRIPTION = T.DEPT_DESCRIPTION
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
	FROM dbo.EXM_EMPLOYEE_FEED_110630 T
		INNER JOIN dbo.TASKDEF TD ON TD.T0 = T.ORG2_ID
								AND TD.DESCRIPTION = T.DEPT_DESCRIPTION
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
	FROM dbo.EXM_EMPLOYEE_FEED_110630 T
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
	FROM dbo.EXM_EMPLOYEE_FEED_110630 T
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

--=============================================================================================================
-- 0 = Processed successfully
UPDATE dbo.EXM_EMPLOYEE_FEED_110630
SET ProcessedStatus = 0
	, ProcessedDate = GETDATE()
WHERE ProcessedDate IS NULL
	AND ProcessedStatus IS NULL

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

	SET @Output_Name = 'Quad_Graphics_Demographics'

	SET @ReportCount = (SELECT COUNT(*) AS CT
						FROM dbo.EXM_EMPLOYEE_FEED_110630
						WHERE ProcessedStatus <> 0
							AND ProcessedStatus &  64 <> 64)

	SET @SourceFileName = (SELECT SourceFileName FROM dbo.EXM_EMPLOYEE_FEED_LOG_110630 WHERE id = @PARM_LOGID)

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
			N'<H1><u>Quad Graphics Demographic Update Errors</u></H1>'
			+ N'<H4>The following errors were observed by the Quad Graphics Demographic update.<br>'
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
						FROM dbo.EXM_EMPLOYEE_FEED_110630 T
						WHERE T.ProcessedStatus <> 0
							AND T.ProcessedStatus &  64 <> 64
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