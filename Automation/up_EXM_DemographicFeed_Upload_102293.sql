USE [DataPipe_PROD]
GO
--select * from dbo.EXM_EMPLOYEE_FEED_102293

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 4/28/2016
-- Description:	Stored procedure to process Amtrak Demographic file.
-- ======================================================================================================================
-- Modifications
-- 7/14/2017 - RKF - Modified the updating of the ORG9_ID from the ClientCode, using the #TBL_CC_Dups that is created
-- See comment "Pass #1 -- Match the ClientCodes"
-- ======================================================================================================================
-- Modifications
-- 1/9/2018 - RKF - Added the HOME_ADDRESS_2 field to be added to the HOME_ADDRESS with adding or updating employees
--				- Also not include Client Code DC13 as those Employees at Amtrak Corporate HQ are not included
-- ======================================================================================================================

alter PROCEDURE [dbo].[up_EXM_DemographicFeed_Upload_102293]
	@PARM_LOGID	INT
AS
BEGIN

	SET NOCOUNT ON;

	-- =============================================
	-- Status Codes
	-- 0	= Processed successfully
	-- 2	= Bad SECOND_ID
	-- 4	= Duplicate record in file
	-- 8	= No LAST_NAME or FIRST_NAME
	-- 16	= Duplicate SECOND_ID in Personnel table
	-- 32	= No ORG9_ID
	-- 64	= New Employee added to Personnel Table
	-- 128	= Employee IS NULL, ORG9_ID IS NOT NULL
	-- 256	= Employee currently not in Personnel table.  Do Not Add.
	-- 1024	= Duplicate Client Codes to be excluded in updating the ORG9_ID
	-- >= 16384	= Do not reuse - records manually set
	-- =============================================	--DECLARE @PARM_LOGID	INT
	--SET @PARM_LOGID			= 114


	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 111225

	SET @VAR_CurrentUser	= 'Amtrak_Demo'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '102293'		-- Default ORG2_ID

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
		, MIDDLE_NAME			VARCHAR(30)
		, GENDER				VARCHAR(6)
		, BIRTH_DATE			DATETIME
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, MARITAL_STATUS		VARCHAR(10)
		, EMPLOYMENT_STATUS		VARCHAR(12)
		, EMPLOYEE_TYPE			VARCHAR(12)
		, HOME_ADDRESS			VARCHAR(250)
		, HOME_CITY				VARCHAR(50)
		, HOME_STATE_PROV		VARCHAR(10)
		, HOME_ZIP_PC			VARCHAR(10)
		, ORG1_ID				VARCHAR(12)
		, ORG2_ID				VARCHAR(12)
		, ORG9_ID				VARCHAR(12)
	)


	IF OBJECT_ID('tempdb..#TMP_UPDATE_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_UPDATE_PERSONNEL

	CREATE TABLE #TMP_UPDATE_PERSONNEL
	(
		EMPLOYEE_ID				VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, MIDDLE_NAME			VARCHAR(30)
		, ORG9_ID				VARCHAR(12)
		, GENDER				VARCHAR(6)
		, BIRTH_DATE			DATETIME
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, MARITAL_STATUS		VARCHAR(10)
		, HOME_ADDRESS			VARCHAR(250)
		, HOME_CITY				VARCHAR(50)
		, HOME_STATE_PROV		VARCHAR(10)
		, HOME_ZIP_PC			VARCHAR(10)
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
		, ORG9_ID				VARCHAR(12)
		, GENDER				VARCHAR(6)
		, BIRTH_DATE			DATETIME
		, FIRST_START_DATE		DATETIME
		, CURRENT_START_DATE	DATETIME
		, MARITAL_STATUS		VARCHAR(10)
		, HOME_ADDRESS			VARCHAR(250)
		, HOME_CITY				VARCHAR(50)
		, HOME_STATE_PROV		VARCHAR(10)
		, HOME_ZIP_PC			VARCHAR(10)
		, CompSTR				VARCHAR(8000)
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
		, TASK_ID		VARCHAR(12)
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
				AND O.id = object_id(N'tempdb..#TBL_HCP'))
DROP TABLE #TBL_HCP

CREATE TABLE #TBL_HCP
(
	JOBCODE	VARCHAR(50)
)
 INSERT INTO #TBL_HCP
 VALUES ('70001077')
, ('70001081')
, ('70001076')
, ('70001068')
, ('70001082')
, ('70001080')
, ('70001079')
, ('70001072')
, ('70001069')
, ('70001071')
, ('70001078')
, ('70001077')
, ('70001073')
, ('70001319')
, ('70001306')
, ('70001074')
, ('70001347')
, ('70001658')
, ('70001635')
, ('70006613')
, ('70001570')
, ('70006612')
, ('70001576')
, ('70001348')
, ('70006701')
, ('70001375')
, ('70001569')
, ('70001655')
, ('70001638')
, ('70001541')
, ('70001559')
, ('70001566')
, ('70001642')
, ('70001637')
, ('70001639')
, ('70001650')
, ('70001645')
, ('70001610')
, ('70001628')
, ('70001571')
, ('70001649')
, ('70001636')
, ('70001533')
, ('70001640')
, ('70001555')
, ('70001534')
, ('70001557')
, ('70001535')
, ('70006775')
, ('70001626')
, ('70001600')
, ('70001601')
, ('70001542')
, ('70001548')
, ('70001562')
, ('70001561')
, ('70001560')
, ('70001583')
, ('70001582')
, ('70001617')
, ('70001546')
, ('70001616')
, ('70001300')
, ('70001578')
, ('70001586')
, ('70001648')
, ('70001624')
, ('70001625')
, ('70001634')
, ('70001602')
, ('70001609')
, ('70001627')
, ('70001536')
, ('70001595')
, ('70001532')
, ('70001593')
, ('70001553')
, ('70001558')
, ('70001590')
, ('70001621')
, ('70001589')
, ('70001592')
, ('70001606')
, ('70001603')
, ('70001604')
, ('70001591')
, ('70001632')
, ('70001529')
, ('70001631')
, ('70001630')
, ('70001605')
, ('70001551')
, ('70001549')
, ('70001550')
, ('70001620')
, ('70001629')
, ('70001530')
, ('70001367')
, ('70001354')
, ('70001402')
, ('70001611')
, ('70001352')
, ('70001358')
, ('70001382')
, ('70001356')
, ('70001353')
, ('70001357')
, ('70001360')
, ('70001370')
, ('70001368')
, ('70001371')
, ('70001363')
, ('70001321')
, ('70001369')
, ('70001403')
, ('70001362')
, ('70001422')
, ('70001395')
, ('70001411')
, ('70001304')
, ('70001361')
, ('70007576')
, ('70007651')
, ('70001399')
, ('70001644')
, ('70001643')
, ('70001322')
, ('70001383')
, ('70001653')
, ('70001301')
, ('70001381')
, ('70001420')
, ('70001390')
, ('70001598')
, ('70001614')
, ('70001388')
, ('70001615')
, ('70001302')
, ('70001330')
, ('70007176')
, ('70007200')
, ('70001458')
, ('70001457')
, ('70001062')
, ('70001066')
, ('70001538')
, ('70001251')
, ('70001067')
, ('70001326')
, ('70001061')
, ('70001274')
, ('70001473')
, ('70001276')
, ('70006925')
, ('70001425')
, ('70001437')
, ('70001438')
, ('70001439')
, ('70001428')
, ('70001424')
, ('70001426')
, ('70001229')
, ('70001241')
, ('70001238')
, ('70001239')
, ('70001233')
, ('70001232')
, ('70001236')
, ('70001237')
, ('70001248')
, ('70006159')
, ('70001277')
, ('70001318')
, ('70001290')
, ('70001316')
, ('70001313')
, ('70001292')
, ('70001307')
, ('70001309')
, ('70001279')
, ('70001315')
, ('70001325')
, ('70001272')
, ('70001308')
, ('70001281')
, ('70001317')
, ('70001298')
, ('70001282')
, ('70001323')
, ('70001284')
, ('70001312')
, ('70001283')
, ('70006101')
, ('70001299')
, ('70001454')
, ('70001453')
, ('70001462')
, ('70001468')
, ('70001451')
, ('70001464')
, ('70001469')
, ('70001461')
, ('70001456')
, ('70001459')
, ('70001472')
, ('70001256')
, ('70001267')
, ('70001260')
, ('70001261')
, ('70001264')
, ('70001266')
, ('70001259')
, ('70001258')
, ('70001263')
, ('70001269')
, ('70001271')
, ('70001253')
, ('70001278')
, ('70001230')
, ('70001250')
, ('70010500')
, ('70010501')
, ('70010502')
, ('70010475')
, ('70001340')
, ('70007375')
, ('70007875')

-- SELECT * FROM #TBL_HCP

	--===================================================================================================================
	-- Fix SECOND_ID and UPPER case LAST_NAME, FIRST_NAME, MIDDLE_NAME, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, DEPARTMENT, JOB_DESCRIPTION
	UPDATE dbo.EXM_EMPLOYEE_FEED_102293
	SET	SECOND_ID = RIGHT('00000000' + SECOND_ID,8)
	WHERE SECOND_ID IS NOT NULL
		AND LEN(LTRIM(RTRIM([SECOND_ID]))) < 8

	UPDATE dbo.EXM_EMPLOYEE_FEED_102293
	SET	LAST_NAME			= UPPER(LTRIM(RTRIM(LAST_NAME)))
		, FIRST_NAME		= UPPER(LTRIM(RTRIM(FIRST_NAME)))
		, MIDDLE_NAME		= UPPER(LTRIM(RTRIM(MIDDLE_NAME)))
		, GENDER			= UPPER(LTRIM(RTRIM(GENDER)))
		, HOME_ADDRESS		= UPPER(LTRIM(RTRIM(HOME_ADDRESS)))
		, HOME_ADDRESS_2	= UPPER(LTRIM(RTRIM(HOME_ADDRESS_2)))
		, HOME_CITY			= UPPER(LTRIM(RTRIM(HOME_CITY)))
		, HOME_STATE_PROV	= UPPER(LTRIM(RTRIM(HOME_STATE_PROV)))
		, DEPARTMENT		= UPPER(LTRIM(RTRIM(DEPARTMENT)))
		, JOB_DESCRIPTION	= UPPER(LTRIM(RTRIM(JOB_DESCRIPTION)))
		, JOB_CODE			= UPPER(LTRIM(RTRIM(JOB_CODE)))
		, FIRST_START_DATE	= CASE WHEN YEAR(FIRST_START_DATE) = 1899 THEN DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) ELSE FIRST_START_DATE END

	-- 2 =	Conflicting or BAD SecondID
	UPDATE dbo.EXM_EMPLOYEE_FEED_102293
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE NULLIF(SECOND_ID, '') IS NULL

	-- 4 = Duplicate record in file
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXM_EMPLOYEE_FEED_102293 T
		INNER JOIN 	
			(
				SELECT	SECOND_ID
						, LOG_ID
				FROM dbo.EXM_EMPLOYEE_FEED_102293
				GROUP BY SECOND_ID
						, LOG_ID
				HAVING COUNT(SECOND_ID) > 1
			) DUP ON DUP.SECOND_ID = T.SECOND_ID
				AND DUP.LOG_ID = T.LOG_ID

	-- 8 = Reject if LAST_NAME or FIRST_NAME is missing
	UPDATE dbo.EXM_EMPLOYEE_FEED_102293
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 8
	WHERE ProcessedDate IS NULL
		AND (NULLIF(LAST_NAME, '') IS NULL OR NULLIF(FIRST_NAME, '') IS NULL)

	-- 16 = Duplicate SECOND_ID in Personnel table
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(Processedstatus, 0) + 16
	FROM dbo.EXM_EMPLOYEE_FEED_102293 T
		LEFT OUTER JOIN 	
			(
				SELECT	ORG2_ID
						, EMPLOYEE_ID
						, SECOND_ID
						, LAST_NAME
						, FIRST_NAME
						, EMPLOYMENT_STATUS					
				FROM dbo.PERSONNEL
			) DUP ON DUP.ORG2_ID = T.ORG2_ID
				AND DUP.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND (DUP.LAST_NAME <> T.LAST_NAME
					OR DUP.FIRST_NAME <> T.FIRST_NAME)
	WHERE DUP.EMPLOYEE_ID IS NOT NULL


	--===========================================================================================================================================
	-- Update PERSONNEL SECOND_ID to what came in the feed based on the criteria set below
	--===========================================================================================================================================
	UPDATE P
	SET P.SECOND_ID = T.SECOND_ID
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102293 T ON T.ORG2_ID = P.ORG2_ID
												AND T.LAST_NAME = P.LAST_NAME
												AND T.FIRST_NAME = P.FIRST_NAME
												AND T.BIRTH_DATE = P.BIRTH_DATE
												AND (T.SECOND_ID <> P.SECOND_ID OR P.SECOND_ID IS NULL)
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND COALESCE(T.Processedstatus, 0) & 14 <> 14 -- Don't include 2, 4, or 8

	--===================================================================================================================
	-- Update EMPLOYEE_ID from dbo.PERSONNEL
	--===========================================================================================================================================
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102293 T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND COALESCE(T.ProcessedStatus, 0) &  2 <> 2
		AND COALESCE(T.ProcessedStatus, 0) &  16 <> 16

	--===================================================================================================================
	-- Update HCP from JOB_CODES
	--===========================================================================================================================================
	UPDATE T
	SET T.HCP = CASE WHEN H.JOBCODE IS NOT NULL THEN 'Yes' ELSE 'No' END
	FROM dbo.EXM_EMPLOYEE_FEED_102293 T
		LEFT OUTER JOIN #TBL_HCP H ON H.JOBCODE = T.JOB_CODE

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
	-- 1024 =	Duplicate Client Codes
	UPDATE T
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1024
	FROM dbo.EXM_EMPLOYEE_FEED_102293 T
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
	FROM dbo.EXM_EMPLOYEE_FEED_102293 T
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
	-- 32 =	No ORG9_ID
	UPDATE dbo.EXM_EMPLOYEE_FEED_102293
	SET ProcessedDate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	WHERE LOG_ID = @PARM_LOGID
		AND NULLIF(ORG9_ID, '') IS NULL
		AND ClientCode <> 'DC13' -- Employees at Amtrak Corporate HQ are not included

	--===================================================================================================================
	-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL to NLE if the employee is not in the FEED dbo.EXM_EMPLOYEE_FEED_102293 table
	UPDATE P
	SET P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'NLE'
	FROM dbo.PERSONNEL P
		LEFT OUTER JOIN dbo.EXM_EMPLOYEE_FEED_102293 T ON T.ORG2_ID = P.ORG2_ID
													AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
													AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'NLE'
		AND T.EMPLOYEE_ID IS NULL

	-- Update EMPLOYMENT_STATUS in dbo.PERSONNEL to 'Active' if not 'Active' and the employee is in the FEED dbo.EXM_EMPLOYEE_FEED_102293 table
	UPDATE P
	SET P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.EMPLOYMENT_STATUS	= 'Active'
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102293 T ON T.ORG2_ID = P.ORG2_ID
												AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
												AND T.LOG_ID = @PARM_LOGID
	WHERE P.ORG2_ID = @VAR_ORG2_ID
		AND P.EMPLOYMENT_STATUS <> 'Active'

	--===================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===================================================================================================================
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE
				, MARITAL_STATUS, EMPLOYMENT_STATUS, EMPLOYEE_TYPE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
				, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')			AS SECOND_ID
				, NULLIF(LAST_NAME, '')			AS LAST_NAME
				, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')		AS MIDDLE_NAME
				, COALESCE(NULLIF(GENDER, ''), 'Male')		AS GENDER
				, NULLIF(BIRTH_DATE, '')		AS BIRTH_DATE
				, NULLIF(FIRST_START_DATE, '')	AS FIRST_START_DATE
				, NULLIF(FIRST_START_DATE, '')	AS CURRENT_START_DATE
				, NULLIF(HCP, '')				AS MARITAL_STATUS
				, 'Active'						AS EMPLOYMENT_STATUS
				, 'Employee'					AS EMPLOYEE_TYPE
				, CASE WHEN NULLIF(HOME_ADDRESS_2, '') IS NOT NULL THEN HOME_ADDRESS + ' ' + HOME_ADDRESS_2 ELSE NULLIF(HOME_ADDRESS, '') END AS HOME_ADDRESS
				, NULLIF(HOME_CITY, '')			AS HOME_CITY
				, NULLIF(HOME_STATE_PROV, '')	AS HOME_STATE_PROV
				, NULLIF(HOME_ZIP_PC, '')		AS HOME_ZIP_PC
				, @VAR_ORG1_ID					AS ORG1_ID
				, ORG2_ID						AS ORG2_ID
				, NULLIF(ORG9_ID, '')			AS ORG9_ID
		FROM dbo.EXM_EMPLOYEE_FEED_102293
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL
			AND COALESCE(ProcessedStatus, 0) &  2 <> 2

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE
					, MARITAL_STATUS, EMPLOYMENT_STATUS, EMPLOYEE_TYPE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
					, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID
					, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE
					, MARITAL_STATUS, EMPLOYMENT_STATUS, EMPLOYEE_TYPE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC
					, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL
	
		COMMIT
	END

	-- 64 = New Employee added to Personnel Table
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXM_EMPLOYEE_FEED_102293  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	-- 128 = Employee could not be matched - re-process
	UPDATE dbo.EXM_EMPLOYEE_FEED_102293
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND EMPLOYEE_ID IS NULL

	--===================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	UPDATE P -- Only if ORG9_ID has changed
	SET	P.MOD_USR_NAME			= @VAR_CurrentUser
		, P.MOD_DATE_TIME		= GETDATE()
		, P.ORG9_ID				= T.ORG9_ID
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXM_EMPLOYEE_FEED_102293 T ON T.ORG2_ID = P.ORG2_ID
												AND T.EMPLOYEE_ID = P.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND P.ORG9_ID <> T.ORG9_ID 
		AND T.ORG9_ID IS NOT NULL

	--===========================================================================================================================================
	-- Update demographic information for all employees in the Personnel table
	--===========================================================================================================================================
	INSERT INTO #TMP_UPDATE_PERSONNEL(EMPLOYEE_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG9_ID, GENDER, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE
										, MARITAL_STATUS, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, CompSTR)
		SELECT	EMPLOYEE_ID
				, LAST_NAME				
				, FIRST_NAME			
				, MIDDLE_NAME
				, ORG9_ID
				, GENDER
				, BIRTH_DATE			
				, FIRST_START_DATE	
				, CURRENT_START_DATE
				, MARITAL_STATUS
				, HOME_ADDRESS		
				, HOME_CITY			
				, HOME_STATE_PROV		
				, HOME_ZIP_PC			
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MARITAL_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'')
					AS CompSTR
		FROM
		(
			SELECT	T.EMPLOYEE_ID
					, NULLIF(T.LAST_NAME,'')		AS LAST_NAME
					, NULLIF(T.FIRST_NAME,'')		AS FIRST_NAME
					, NULLIF(T.MIDDLE_NAME,'')		AS MIDDLE_NAME
					-- Keep Personnel ORG9_ID if ProcessedStatus = 1024 because of duplicate clientcode
					, CASE WHEN COALESCE(T.ProcessedStatus, 0) & 1024 = 1024 THEN P.ORG9_ID ELSE NULLIF(T.ORG9_ID,'') END AS ORG9_ID
					, COALESCE(NULLIF(T.GENDER, ''),'Male')		AS GENDER
					, NULLIF(T.BIRTH_DATE,'')		AS BIRTH_DATE
					, NULLIF(T.FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(T.FIRST_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(T.HCP,'')				AS MARITAL_STATUS
					, CASE WHEN NULLIF(T.HOME_ADDRESS_2, '') IS NOT NULL THEN T.HOME_ADDRESS + ' ' + T.HOME_ADDRESS_2 ELSE NULLIF(T.HOME_ADDRESS, '') END AS HOME_ADDRESS
					, NULLIF(T.HOME_CITY,'')		AS HOME_CITY
					, NULLIF(T.HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(T.HOME_ZIP_PC,'')		AS HOME_ZIP_PC
			FROM dbo.EXM_EMPLOYEE_FEED_102293 T
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) & 94 = 0  -- Do not include 2, 4, 8, 16, 64
		) X
		-- SELECT DISTINCT GENDER FROM #TMP_UPDATE_PERSONNEL
	--===========================================================================================================================================
	-- Create #TMP_EXISTING_PERSONNEL table
	--===========================================================================================================================================
	INSERT INTO #TMP_EXISTING_PERSONNEL (EMPLOYEE_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, ORG9_ID, GENDER, BIRTH_DATE, FIRST_START_DATE, CURRENT_START_DATE
											, MARITAL_STATUS, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, CompSTR)
		SELECT	EMPLOYEE_ID
				, LAST_NAME				
				, FIRST_NAME			
				, MIDDLE_NAME
				, ORG9_ID
				, GENDER		
				, BIRTH_DATE			
				, FIRST_START_DATE	
				, CURRENT_START_DATE
				, MARITAL_STATUS
				, HOME_ADDRESS		
				, HOME_CITY			
				, HOME_STATE_PROV		
				, HOME_ZIP_PC			
				, COALESCE(UPPER(LTRIM(RTRIM(LAST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(FIRST_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MIDDLE_NAME))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(ORG9_ID))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(GENDER))),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), BIRTH_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), FIRST_START_DATE),'') + '~'
					+ COALESCE(CONVERT(VARCHAR(27), CURRENT_START_DATE),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(MARITAL_STATUS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ADDRESS))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_CITY))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_STATE_PROV))),'') + '~'
					+ COALESCE(UPPER(LTRIM(RTRIM(HOME_ZIP_PC))),'')
					AS CompSTR
		FROM
		(
			SELECT	EMPLOYEE_ID
					, NULLIF(LAST_NAME,'')			AS LAST_NAME
					, NULLIF(FIRST_NAME,'')			AS FIRST_NAME
					, NULLIF(MIDDLE_NAME,'')		AS MIDDLE_NAME
					, NULLIF(ORG9_ID,'')			AS ORG9_ID
					, COALESCE(NULLIF(GENDER, ''),'Male') AS GENDER
					, NULLIF(BIRTH_DATE,'')			AS BIRTH_DATE
					, NULLIF(FIRST_START_DATE,'')	AS FIRST_START_DATE
					, NULLIF(CURRENT_START_DATE,'')	AS CURRENT_START_DATE
					, NULLIF(MARITAL_STATUS,'')		AS MARITAL_STATUS
					, NULLIF(HOME_ADDRESS,'')		AS HOME_ADDRESS
					, NULLIF(HOME_CITY,'')			AS HOME_CITY
					, NULLIF(HOME_STATE_PROV,'')	AS HOME_STATE_PROV
					, NULLIF(HOME_ZIP_PC,'')		AS HOME_ZIP_PC
			FROM dbo.PERSONNEL P
			WHERE P.ORG2_ID = @VAR_ORG2_ID
		) X
		-- SELECT DISTINCT GENDER FROM #TMP_EXISTING_PERSONNEL
			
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
		, P.ORG9_ID				= F.ORG9_ID
		, P.GENDER				= F.GENDER
		, P.BIRTH_DATE			= F.BIRTH_DATE
		, P.FIRST_START_DATE	= F.FIRST_START_DATE
		, P.CURRENT_START_DATE	= F.CURRENT_START_DATE
		, P.MARITAL_STATUS		= F.MARITAL_STATUS
		, P.HOME_ADDRESS		= F.HOME_ADDRESS
		, P.HOME_CITY			= F.HOME_CITY
		, P.HOME_STATE_PROV		= F.HOME_STATE_PROV
		, P.HOME_ZIP_PC			= F.HOME_ZIP_PC
	FROM dbo.PERSONNEL P
		INNER JOIN
			(
				SELECT	U.EMPLOYEE_ID
						, U.LAST_NAME
						, U.FIRST_NAME
						, U.MIDDLE_NAME
						, U.ORG9_ID
						, U.GENDER
						, U.BIRTH_DATE
						, U.FIRST_START_DATE
						, U.CURRENT_START_DATE
						, U.MARITAL_STATUS
						, U.HOME_ADDRESS
						, U.HOME_CITY
						, U.HOME_STATE_PROV
						, U.HOME_ZIP_PC
					FROM #TMP_UPDATE_PERSONNEL U
						INNER JOIN #TMP_EXISTING_PERSONNEL E ON U.EMPLOYEE_ID = E.EMPLOYEE_ID
					WHERE U.CompSTR <> E.CompSTR
			) F ON F.EMPLOYEE_ID = P.EMPLOYEE_ID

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
				, DEPARTMENT AS DEPARTMENT
				, JOB_DESCRIPTION AS JOB
		FROM dbo.EXM_EMPLOYEE_FEED_102293
		WHERE COALESCE(ProcessedStatus & 30, 0) = 0 -- Don't include error codes 2, 4, 8, 16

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

	-- 0 = Processed successfully
	UPDATE dbo.EXM_EMPLOYEE_FEED_102293
	SET ProcessedStatus = 0
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND ProcessedDate IS NULL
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

		SET @Output_Name = 'Amtrak_Demographics'

		SET @SourceFileName = (SELECT SourceFileName
								FROM dbo.EXM_EMPLOYEE_FEED_LOG_102293
								WHERE ID = @PARM_LOGID)

	--===================================================================================================================
		--  Email demographic errors
		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_102293
							WHERE ProcessedStatus <> 0
								AND (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  128 = 128)
								AND LOG_ID = @PARM_LOGID)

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
				N'<H1><u>Amtrak Demographic Update Errors</u></H1>'
				+ N'<H4>The following errors were observed by the Amtrak demographic update.<br>'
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
						SELECT	'vertical-align:top'		AS "@style",
								COALESCE(EMPLOYEE_ID, '')	AS "td"	, '', 
								COALESCE(SECOND_ID, '')		AS "td"	, '',
								COALESCE(ORG2_ID, '')		AS "td"	, '',
								COALESCE(ORG9_ID, '')		AS "td"	, '',
								COALESCE(ClientCode, '')	AS "td"	, '',
								COALESCE(LAST_NAME, '')		AS "td"	, '',
								COALESCE(FIRST_NAME, '')	AS "td"	, '',
								COALESCE(MIDDLE_NAME, '')	AS "td"	, '',
								COALESCE(ProcessStatus, '')	AS "td"	, ''
						FROM 
						(
							SELECT	EMPLOYEE_ID
									, SECOND_ID
									, ORG2_ID
									, ORG9_ID
									, ClientCode
									, LAST_NAME
									, FIRST_NAME
									, MIDDLE_NAME
									, CASE	WHEN PROCESSEDSTATUS &  2	 = 2	THEN 'Bad SECOND_ID '								ELSE '' END
									+ CASE	WHEN PROCESSEDSTATUS &  4	 = 4	THEN 'Duplicate record in file '					ELSE '' END
									+ CASE	WHEN PROCESSEDSTATUS &  8	 = 8	THEN 'No LAST_NAME or FIRST_NAME '					ELSE '' END
									+ CASE	WHEN PROCESSEDSTATUS &  16	 = 16	THEN 'Duplicate SECOND_ID in Personnel table '		ELSE '' END
									+ CASE	WHEN PROCESSEDSTATUS &  128	 = 128	THEN 'Employee could not be matched - re-process'	ELSE '' END AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_102293 T
							WHERE LOG_ID = @PARM_LOGID 
								AND ProcessedStatus <> 0
								AND (ProcessedStatus &  2 = 2
									OR ProcessedStatus &  4 = 4
									OR ProcessedStatus &  8 = 8
									OR ProcessedStatus &  16 = 16
									OR ProcessedStatus &  128 = 128)
						)T	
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
	--===================================================================================================================
		--  Email no ORG9_ID for Client Codes
		SET @Output_Name = 'Amtrak_Missing_Facilities'
		
		SET @ReportCount = (SELECT COUNT(*) AS CT
							FROM dbo.EXM_EMPLOYEE_FEED_102293
							WHERE ProcessedStatus &  32 = 32
								AND LOG_ID = @PARM_LOGID)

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
				N'<H1><u>Amtrak Demographic Client Codes Errors</u></H1>'
				+ N'<H4>The following are Client Codes with No Facility in Navision observed by the Amtrak demographic update.<br>'
				+ N'<H4>File Name ' + @SourceFileName + '</H4>'
				+ N'<table border="1">'
				+ N'<tr>'
				+ N'<th>Client Code</th>'
				+ N'<th>ORG9_ID</th>'
				+ N'<th>ORG9_NAME</th>'
				+ N'<th>ORG9_ADDRESS</th>'
				+ N'<th>ORG9_CITY</th>'
				+ N'<th>ORG9_STATE_PROV</th>'
				+ N'<th>ORG9_ZIP_PC</th>'
				+ N'<th>Count</th>'
				+ N'<th>ProcessStatus</th>'
				+ N'</tr>'
				+ CAST (( 
						SELECT	'vertical-align:top'		AS "@style",
								COALESCE(ClientCode, '')	AS "td"	, '', 
								COALESCE(ORG9_ID, '')		AS "td"	, '',
								COALESCE(ORG9_NAME, '')		AS "td"	, '',
								COALESCE(ORG9_ADDRESS, '')	AS "td"	, '',
								COALESCE(ORG9_CITY, '')		AS "td"	, '',
								COALESCE(ORG9_STATE_PROV, '')	AS "td"	, '',
								COALESCE(ORG9_ZIP_PC, '')	AS "td"	, '',
								COALESCE(CT, '')	AS "td"	, '',
								COALESCE(ProcessStatus, '')	AS "td"	, ''
						FROM 
						(
							SELECT	ClientCode
									, ORG9_ID
									, ORG9_NAME
									, ORG9_ADDRESS
									, ORG9_CITY
									, ORG9_STATE_PROV
									, ORG9_ZIP_PC
									, COUNT(*) AS CT
									, 'No ORG9_ID - ClientCode invalid' AS ProcessStatus
							FROM dbo.EXM_EMPLOYEE_FEED_102293 T
							WHERE LOG_ID = @PARM_LOGID 
								AND ProcessedStatus &  32 = 32
							GROUP BY ClientCode
									, ORG9_ID
									, ORG9_NAME
									, ORG9_ADDRESS
									, ORG9_CITY
									, ORG9_STATE_PROV
									, ORG9_ZIP_PC
						)T	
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


