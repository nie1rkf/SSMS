USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXMCDF_DataImport_Acuity_UP_AUDIO]    Script Date: 8/21/2025 11:26:25 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 08/21/2025
-- Description:	Stored procedure to process Aceso Medical Audio Data Feed file for Amazon Canada.
-- ======================================================================================================================
alter PROCEDURE [dbo].[up_EXMCDF_DataImport_AcesoMedical]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;
	
	--DECLARE @PARM_LOGID INT
	--SET @PARM_LOGID = 17

	-- ========================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 1		= Updated Thresholds Record
	-- 2		= Bad Thresholds
	-- 4		= Duplicate Tests in HEARING table	
	-- 8		= Duplicate Tests in CHS FEED file
	-- 64		= New Employee added to Personnel Table
	-- 128		= Employee could not be matched - re-process
	-- ========================================================================
	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 113020
	DECLARE @VAR_ORG9_ID		VARCHAR(12)
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID
	DECLARE @VAR_CT				INT			-- Count of Tests

	SET @VAR_CurrentUser	= 'AcesoMedical'-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '113020'		-- Default ORG2_ID
	SET @VAR_ServiceType	= 'DATASVCS'	-- Default Service Type

	-- Used at line 681
	DECLARE @ToolkitRulesRunAdministrator	VARCHAR(100)
	SET @ToolkitRulesRunAdministrator = 'AudioBusinessRuleService'		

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
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
		[MARITAL_STATUS] [varchar](10) NULL,
		[FIRST_START_DATE] [datetime] NULL,
		[ESTAB_NUM] [char](1) NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_ID] [varchar](12) NULL,
		[ORG9_ID] [varchar](12) NULL,
	)

	IF OBJECT_ID('tempdb..#TMP_DUPS') IS NOT NULL
		DROP TABLE #TMP_DUPS
	CREATE TABLE #TMP_DUPS
	(
		MIN_ID			INT
		, EMPLOYEE_ID	VARCHAR(25)
	)

	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
		DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID								INT IDENTITY(1,1) NOT NULL
		, WO_No							VARCHAR(20) NULL
		, BATCH_ID						VARCHAR(20) NULL
		, FirstTestDate					DATETIME NULL
		, LastTestDate					DATETIME NULL
		, Hearing_Total_Participants	INT NULL
		, Hearing_Tests_Expected		INT NULL
		, Hearing_Tests_Imported		INT NULL
	)

	--=========================================================================================================
	-- Formatting fields
	--=========================================================================================================
	Print 'Update TRIM and Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
	SET	SECOND_ID			= NULLIF(LTRIM(RTRIM(SECOND_ID)), '')
		, LAST_NAME			= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME		= LTRIM(RTRIM(FIRST_NAME))
		, MIDDLE_NAME		= NULLIF(LTRIM(RTRIM(MIDDLE_NAME)), '')
		, CLIENT_CODE		= LTRIM(RTRIM(CLIENT_CODE))
		, GENDER			= LTRIM(RTRIM(GENDER))
		, HCP				= LTRIM(RTRIM(HCP))
		, EMPLOYMENT_STATUS = LTRIM(RTRIM(EMPLOYMENT_STATUS))
		, TEST_TYPE			= 'B'
		, LEFT_500HZ		= LTRIM(RTRIM(LEFT_500HZ))
		, LEFT_1KHZ			= LTRIM(RTRIM(LEFT_1KHZ))
		, LEFT_2KHZ			= LTRIM(RTRIM(LEFT_2KHZ))
		, LEFT_3KHZ			= LTRIM(RTRIM(LEFT_3KHZ))
		, LEFT_4KHZ			= LTRIM(RTRIM(LEFT_4KHZ))
		, LEFT_6KHZ			= LTRIM(RTRIM(LEFT_6KHZ))
		, LEFT_8KHZ			= LTRIM(RTRIM(LEFT_8KHZ))
		, RIGHT_500HZ		= LTRIM(RTRIM(RIGHT_500HZ))
		, RIGHT_1KHZ		= LTRIM(RTRIM(RIGHT_1KHZ))
		, RIGHT_2KHZ		= LTRIM(RTRIM(RIGHT_2KHZ))
		, RIGHT_3KHZ		= LTRIM(RTRIM(RIGHT_3KHZ))
		, RIGHT_4KHZ		= LTRIM(RTRIM(RIGHT_4KHZ))
		, RIGHT_6KHZ		= LTRIM(RTRIM(RIGHT_6KHZ))
		, RIGHT_8KHZ		= LTRIM(RTRIM(RIGHT_8KHZ))
		, STSBaseLeft		= LTRIM(RTRIM(STSBaseLeft))
		, STSBaseRight		= LTRIM(RTRIM(STSBaseRight))
		, RECBaseLeft		= LTRIM(RTRIM(RECBaseLeft))
		, RECBaseRight		= LTRIM(RTRIM(RECBaseRight))
		, STSLeft			= LTRIM(RTRIM(STSLeft))
		, STSRight			= LTRIM(RTRIM(STSRight))
		, RECLeft			= LTRIM(RTRIM(RECLeft))
		, RECRight			= LTRIM(RTRIM(RECRight))
	WHERE LOG_ID = @PARM_LOGID
/*
	-- Update CLIENT_CODE to YYC4
	Print 'Update CLIENT_CODE to YYC4 ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
	SET CLIENT_CODE	= 'YYC4'
	WHERE LOG_ID = @PARM_LOGID
*/
	-- Update BIRTH_DATE, FIRST_START_DATE, TEST_DATE, TEST_TIME, GENDER
	Print 'Update BIRTH_DATE, FIRST_START_DATE, TEST_DATE, TEST_TIME, GENDER ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
	SET BIRTH_DATE_DT			= COALESCE(NULLIF(CONVERT(DATETIME, CONVERT(DATE, BIRTH_DATE)), ''), '19700101')
		, FIRST_START_DATE_DT	= CASE WHEN FIRST_START_DATE IS NOT NULL THEN CONVERT(DATETIME, CONVERT(DATE, FIRST_START_DATE)) ELSE NULL END
		, TEST_DATE_DT			= CONVERT(DATETIME, CONVERT(DATE, TEST_DATE))
		, TEST_TIME_DT			= CONVERT(TIME, TEST_TIME)
		, GENDER				= CASE WHEN GENDER IN ('F', 'Female') THEN 'Female' ELSE 'Male' END
	WHERE LOG_ID = @PARM_LOGID
	--=========================================================================================================
	-- END Formatting fields
	--=========================================================================================================

	--=========================================================================================================
	-- Start Update ORG9_ID
	--=========================================================================================================
	Print 'Start Update EMPLOYEE_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORG9_ID = O.ORG_ID
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
		INNER JOIN dbo.EXM_ORGINFO O ON O.ClientCode = T.CLIENT_CODE
	WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Start Update EMPLOYEE_ID
	--=========================================================================================================
	Print 'Start Update EMPLOYEE_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.LAST_NAME = T.LAST_NAME
								AND P.FIRST_NAME = T.FIRST_NAME
								AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.EMPLOYEE_ID IS NULL
	--=========================================================================================================
	-- END Start Update EMPLOYEE_ID
	--=========================================================================================================

	--=========================================================================================================
	-- START Add new employees to dbo.PERSONNEL table
	--=========================================================================================================

	Print 'START Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, EMPLOYMENT_STATUS, BIRTH_DATE
			, GENDER, MARITAL_STATUS, FIRST_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	DISTINCT @VAR_CurrentUser		AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')			AS SECOND_ID
				, NULLIF(LAST_NAME, '')			AS LAST_NAME
				, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
				, NULLIF(MIDDLE_NAME, '')		AS MIDDLE_NAME
				, NULLIF(EMPLOYMENT_STATUS, '')	AS EMPLOYMENT_STATUS
				, NULLIF(BIRTH_DATE_DT, '')		AS BIRTH_DATE
				, NULLIF(GENDER, '')			AS GENDER
				, NULLIF(HCP, '')				AS MARITAL_STATUS
				, NULLIF(FIRST_START_DATE_DT, '') AS FIRST_START_DATE
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID					AS ORG1_ID
				, ORG2_ID						AS ORG2_ID
				, ORG9_ID						AS ORG9_ID
		FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
		WHERE LOG_ID = @PARM_LOGID
			AND EMPLOYEE_ID IS NULL

	SELECT * FROM #TMP_NEW_PERSONNEL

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

		INSERT INTO dbo.PERSONNEL (EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, EMPLOYMENT_STATUS, BIRTH_DATE
									, GENDER, MARITAL_STATUS, FIRST_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, EMPLOYMENT_STATUS, BIRTH_DATE
					, GENDER, MARITAL_STATUS, FIRST_START_DATE, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	-- 64 = New Employee added to Personnel Table
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.LAST_NAME = T.LAST_NAME
										AND NP.FIRST_NAME = T.FIRST_NAME
										AND NP.BIRTH_DATE = T.BIRTH_DATE_DT
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.EMPLOYEE_ID IS NULL
	--=========================================================================================================
	-- END Add new employees to dbo.PERSONNEL table
	--=========================================================================================================

	--=========================================================================================================
	-- Update ORIG_AUDIO_STRING with a XML string of values
	--=========================================================================================================
	--Print 'Update ORIG_AUDIO_STRING with a XML string of values ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORIG_THRESHOLD_STRING = X.ORIG_THRESHOLD_STRING
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
		OUTER APPLY
			(
				SELECT
					(
						SELECT	LEFT_500HZ	AS [L500]
								, LEFT_1KHZ	AS [L1K]
								, LEFT_2KHZ	AS [L2K]
								, LEFT_3KHZ	AS [L3K]
								, LEFT_4KHZ	AS [L4K]
								, LEFT_6KHZ	AS [L6K]
								, LEFT_8KHZ	AS [L8K]
								, RIGHT_500HZ	AS [R500]
								, RIGHT_1KHZ	AS [R1K]
								, RIGHT_2KHZ	AS [R2K]
								, RIGHT_3KHZ	AS [R3K]
								, RIGHT_4KHZ	AS [R4K]
								, RIGHT_6KHZ	AS [R6K]
								, RIGHT_8KHZ	AS [R8K]
						FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
						WHERE LOG_ID = T.LOG_ID
							AND EMPLOYEE_ID = T.EMPLOYEE_ID
							AND TEST_DATE_DT = T.TEST_DATE_DT
							AND TEST_TIME_DT = T.TEST_TIME_DT
						FOR XML PATH('')
							, TYPE
					) AS ORIG_THRESHOLD_STRING
			) X
	WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update Thresholds if there are any NULL
	--=========================================================================================================
	Print 'Update Thresholds if there are any NULL ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
	SET LEFT_500HZ		= CASE WHEN LEFT_500HZ	IS NULL THEN 92 ELSE LEFT_500HZ		END 
		, LEFT_1KHZ 	= CASE WHEN LEFT_1KHZ	IS NULL THEN 92 ELSE LEFT_1KHZ		END 
		, LEFT_2KHZ 	= CASE WHEN LEFT_2KHZ	IS NULL THEN 92 ELSE LEFT_2KHZ		END 
		, LEFT_3KHZ 	= CASE WHEN LEFT_3KHZ	IS NULL THEN 92 ELSE LEFT_3KHZ		END 
		, LEFT_4KHZ 	= CASE WHEN LEFT_4KHZ	IS NULL THEN 92 ELSE LEFT_4KHZ		END 
		, LEFT_6KHZ 	= CASE WHEN LEFT_6KHZ	IS NULL THEN 92 ELSE LEFT_6KHZ		END 
		, LEFT_8KHZ 	= CASE WHEN LEFT_8KHZ	IS NULL THEN 92 ELSE LEFT_8KHZ		END 
		, RIGHT_500HZ	= CASE WHEN RIGHT_500HZ	IS NULL THEN 92 ELSE RIGHT_500HZ	END 
		, RIGHT_1KHZ 	= CASE WHEN RIGHT_1KHZ	IS NULL THEN 92 ELSE RIGHT_1KHZ		END 
		, RIGHT_2KHZ 	= CASE WHEN RIGHT_2KHZ	IS NULL THEN 92 ELSE RIGHT_2KHZ		END 
		, RIGHT_3KHZ 	= CASE WHEN RIGHT_3KHZ	IS NULL THEN 92 ELSE RIGHT_3KHZ		END 
		, RIGHT_4KHZ 	= CASE WHEN RIGHT_4KHZ	IS NULL THEN 92 ELSE RIGHT_4KHZ		END 
		, RIGHT_6KHZ 	= CASE WHEN RIGHT_6KHZ	IS NULL THEN 92 ELSE RIGHT_6KHZ		END 
		, RIGHT_8KHZ	= CASE WHEN RIGHT_8KHZ	IS NULL THEN 92 ELSE RIGHT_8KHZ		END
	WHERE LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update Thresholds if there are any < 0 or > 100
	--=========================================================================================================
	Print 'Update Thresholds if there are any < 0 or > 99 ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
	SET   LEFT_500HZ	= CASE WHEN CONVERT(INT, LEFT_500HZ)	< 0 THEN 0 WHEN CONVERT(INT, LEFT_500HZ)	> 100 THEN 99 ELSE LEFT_500HZ	END
		, LEFT_1KHZ		= CASE WHEN CONVERT(INT, LEFT_1KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_1KHZ) 	> 100 THEN 99 ELSE LEFT_1KHZ 	END
		, LEFT_2KHZ		= CASE WHEN CONVERT(INT, LEFT_2KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_2KHZ) 	> 100 THEN 99 ELSE LEFT_2KHZ 	END
		, LEFT_3KHZ		= CASE WHEN CONVERT(INT, LEFT_3KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_3KHZ) 	> 100 THEN 99 ELSE LEFT_3KHZ 	END
		, LEFT_4KHZ		= CASE WHEN CONVERT(INT, LEFT_4KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_4KHZ) 	> 100 THEN 99 ELSE LEFT_4KHZ 	END
		, LEFT_6KHZ		= CASE WHEN CONVERT(INT, LEFT_6KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_6KHZ) 	> 100 THEN 99 ELSE LEFT_6KHZ 	END
		, LEFT_8KHZ		= CASE WHEN CONVERT(INT, LEFT_8KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_8KHZ) 	> 100 THEN 99 ELSE LEFT_8KHZ 	END
		, RIGHT_500HZ	= CASE WHEN CONVERT(INT, RIGHT_500HZ)	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_500HZ)	> 100 THEN 99 ELSE RIGHT_500HZ	END
		, RIGHT_1KHZ	= CASE WHEN CONVERT(INT, RIGHT_1KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_1KHZ) 	> 100 THEN 99 ELSE RIGHT_1KHZ 	END
		, RIGHT_2KHZ	= CASE WHEN CONVERT(INT, RIGHT_2KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_2KHZ) 	> 100 THEN 99 ELSE RIGHT_2KHZ 	END
		, RIGHT_3KHZ	= CASE WHEN CONVERT(INT, RIGHT_3KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_3KHZ) 	> 100 THEN 99 ELSE RIGHT_3KHZ 	END
		, RIGHT_4KHZ	= CASE WHEN CONVERT(INT, RIGHT_4KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_4KHZ) 	> 100 THEN 99 ELSE RIGHT_4KHZ 	END
		, RIGHT_6KHZ	= CASE WHEN CONVERT(INT, RIGHT_6KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_6KHZ) 	> 100 THEN 99 ELSE RIGHT_6KHZ 	END
		, RIGHT_8KHZ	= CASE WHEN CONVERT(INT, RIGHT_8KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_8KHZ) 	> 100 THEN 99 ELSE RIGHT_8KHZ 	END
	WHERE LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update REV_AUDIO_STRING with a XML string of values with updated Threshold value changes
	--=========================================================================================================
	Print 'Update REV_AUDIO_STRING with a XML string of values with updated Threshold value changes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.REV_THRESHOLD_STRING = X.REV_THRESHOLD_STRING
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
		OUTER APPLY
			(
				SELECT
					(
						SELECT	LEFT_500HZ		AS [L500]
								, LEFT_1KHZ		AS [L1K]
								, LEFT_2KHZ		AS [L2K]
								, LEFT_3KHZ		AS [L3K]
								, LEFT_4KHZ		AS [L4K]
								, LEFT_6KHZ		AS [L6K]
								, LEFT_8KHZ		AS [L8K]
								, RIGHT_500HZ	AS [R500]
								, RIGHT_1KHZ	AS [R1K]
								, RIGHT_2KHZ	AS [R2K]
								, RIGHT_3KHZ	AS [R3K]
								, RIGHT_4KHZ	AS [R4K]
								, RIGHT_6KHZ	AS [R6K]
								, RIGHT_8KHZ	AS [R8K]
						FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
						WHERE LOG_ID = T.LOG_ID
							AND EMPLOYEE_ID = T.EMPLOYEE_ID
							AND TEST_DATE_DT = T.TEST_DATE_DT
							AND TEST_TIME_DT = T.TEST_TIME_DT
						FOR XML PATH('')
							, TYPE
					) AS REV_THRESHOLD_STRING
			) X
	WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Error Checking
	--=========================================================================================================
	-- 1 = Updated Thresholds Record
	Print 'Error Checking: 1 = Updated Thresholds Record ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND CONVERT(VARCHAR(MAX), ORIG_THRESHOLD_STRING) <> CONVERT(VARCHAR(MAX), REV_THRESHOLD_STRING)

	-- 2 = Bad Thresholds
	Print 'Error Checking: 2 = Bad Thresholds ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND REV_THRESHOLD_STRING IS NULL

	-- 4 = Duplicate Tests in HEARING table
	Print 'Error Checking: 4 = Duplicate Tests in HEARING table ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 4
		, T.ProcessedDate = GETDATE()
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
		LEFT OUTER JOIN 
			(
				SELECT	EMPLOYEE_ID
						, TEST_DATE
						, TEST_TIME
						, TEST_TYPE
						, (
							SELECT	LEFT_500HZ	AS [L500]
									, LEFT_1KHZ	AS [L1K]
									, LEFT_2KHZ	AS [L2K]
									, LEFT_3KHZ	AS [L3K]
									, LEFT_4KHZ	AS [L4K]
									, LEFT_6KHZ	AS [L6K]
									, LEFT_8KHZ	AS [L8K]
									, RIGHT_500HZ	AS [R500]
									, RIGHT_1KHZ	AS [R1K]
									, RIGHT_2KHZ	AS [R2K]
									, RIGHT_3KHZ	AS [R3K]
									, RIGHT_4KHZ	AS [R4K]
									, RIGHT_6KHZ	AS [R6K]
									, RIGHT_8KHZ	AS [R8K]
							FROM dbo.HEARING B
							WHERE B.EMPLOYEE_ID = A.EMPLOYEE_ID
								AND B.TEST_DATE = A.TEST_DATE
								AND B.TEST_TIME = A.TEST_TIME
							FOR XML PATH('')
								, TYPE
						) AS THRESHOLD_STRING
				FROM dbo.HEARING A
			) H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND H.TEST_DATE = T.TEST_DATE_DT
				AND CONVERT(VARCHAR(MAX), H.THRESHOLD_STRING) = CONVERT(VARCHAR(MAX), T.REV_THRESHOLD_STRING)
	WHERE H.EMPLOYEE_ID IS NOT NULL
		AND T.LOG_ID = @PARM_LOGID

	-- 8 = Duplicate Tests in Aceso Medical FEED file
	Print 'Error Checking: 8 = Duplicate Tests in CHS FEED file ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_DUPS
		SELECT	MIN(T.ID) AS MIN_ID
				, T.EMPLOYEE_ID
		FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
			INNER JOIN
				(
					SELECT	LOG_ID
							, EMPLOYEE_ID
							, TEST_DATE_DT
							, CONVERT(VARCHAR(MAX), REV_THRESHOLD_STRING) AS REV_THRESHOLD_STRING
							, COUNT(*) AS CT
					FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
					GROUP BY LOG_ID
							, EMPLOYEE_ID
							, TEST_DATE_DT
							, CONVERT(VARCHAR(MAX), REV_THRESHOLD_STRING)
					HAVING COUNT(*) > 1
				) A ON A.LOG_ID = T.LOG_ID
					AND A.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND A.TEST_DATE_DT = T.TEST_DATE_DT
					AND A.REV_THRESHOLD_STRING = CONVERT(VARCHAR(MAX), T.REV_THRESHOLD_STRING)
		WHERE T.LOG_ID = @PARM_LOGID
		GROUP BY T.EMPLOYEE_ID

	UPDATE T
	SET T.ProcessedDate		= CASE WHEN T.ID <> D.MIN_ID THEN GETDATE() END
		, T.ProcessedStatus	=  CASE WHEN T.ID <> D.MIN_ID THEN COALESCE(T.ProcessedStatus, 0) + 8 END
	FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
		INNER JOIN #TMP_DUPS D ON D.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Check and see if there is already an OnSite WO created for this location
	--=========================================================================================================
	SELECT DISTINCT @VAR_WO_No = WOH.No_
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T ON T.LOG_ID = @PARM_LOGID
														AND T.ORG9_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS 
														AND T.TEST_DATE_DT BETWEEN WOH.[Service Start Date] AND WOH.[Service End Date]
	--SELECT @VAR_WO_No
	--=========================================================================================================
	-- Create WO in Navision if needed
	--=========================================================================================================
	IF @VAR_WO_No IS NULL
	BEGIN
		SET @VAR_ORG9_ID	= (SELECT DISTINCT ORG9_ID FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO WHERE LOG_ID = @PARM_LOGID)
		SET @VAR_ServiceStart = (SELECT MIN(TEST_DATE_DT) FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO WHERE LOG_ID = @PARM_LOGID)
		SET @VAR_ServiceEnd = (SELECT MAX(TEST_DATE_DT) FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO WHERE LOG_ID = @PARM_LOGID)
		SET @VAR_CT			= (SELECT COUNT(*) FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO WHERE LOG_ID = @PARM_LOGID AND COALESCE(ProcessedStatus, 0) & 14 = 0)	-- Do not include errors 2, 4, 8

			-- dbo.[Examinetics$Work Order Header]
		Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, 'SVCDATAIMPORT', @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '', @WO_No = @VAR_WO_No OUTPUT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Customers]
		Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Line]
		Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '5036', @VAR_CT

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
		SET [No_ Completed] = @VAR_CT
			, Description = 'Aceso Medical Submitted Data'
		WHERE [Work Order No_] = @VAR_WO_No
			AND Type = 'TEST' 
			AND No_ = '5036'

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header] 
		SET Closed = 1
			, date_closed = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
			, Status = 'CLOSED'
		WHERE No_ = @VAR_WO_No
	END

		--=========================================================================================================
		-- Create BATCH_ID in DataPipe_PROD
		--=========================================================================================================
		Print 'Create BATCH_ID in DataPipe_PROD ' + CONVERT(VARCHAR(27), GETDATE()) 
		INSERT INTO #TMP_Batch_Creation (WO_No, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
			SELECT	@VAR_WO_No			AS WO_No
					, MIN(TEST_DATE_DT)	AS FirstTestDate
					, MAX(TEST_DATE_DT)	AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported
			FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4, 8
				AND EMPLOYEE_ID IS NOT NULL
				AND BATCH_ID IS NULL

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_Batch_Creation WHERE Hearing_Total_Participants <> 0)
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

			DECLARE @Filename VARCHAR(50)
			SET @Filename = (SELECT	LTRIM(RTRIM(REVERSE(SUBSTRING(REVERSE(SourceFileName), 5, CHARINDEX('\', REVERSE(SourceFileName)) - 5))))
							FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO_Log
							WHERE id = @PARM_LOGID)

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail
									, Company_No, Start, Stop, Historical, Date_Received_DCP, Hearing_Total_Participants, Hearing_Tests_Expected
									, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Date_QC_Completed
									, Hearing_Date_Proofed, Hearing_Tests_Proofed, Hearing_Name_Proofer)
				SELECT	BATCH_ID				AS BATCH_ID
						, @VAR_CurrentUser		AS MOD_USR_NAME
						, GETDATE()				AS MOD_DATE_TIME
						, 'Aceso Medical Audio' AS DESCRIPTION
						, WO_No					AS WO_No
						, '3RD_PARTY'			AS Source_Type
						, 'Aceso Medical Data Imported-File:' + @Filename	AS Source_Detail
						, @VAR_ORG2_ID			AS Company_No
						, FirstTestDate			AS Start
						, LastTestDate			AS Stop
						, 0						AS Historical
						, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
						, Hearing_Total_Participants	AS Hearing_Total_Participants
						, Hearing_Tests_Expected		AS Hearing_Tests_Expected
						, Hearing_Tests_Imported		AS Hearing_Tests_Imported
						, GETDATE()						AS Hearing_Date_Imported
						, 'AutoUnitAudioImport'			AS Hearing_Name_Importer		
						, GETDATE()						AS Hearing_Date_QC_Completed
						, GETDATE()						AS Hearing_Date_Proofed
						, Hearing_Tests_Imported		AS Hearing_Tests_Proofed
						, 'AutoUnitAudioImport'			AS Hearing_Name_Proofer
				FROM #TMP_Batch_Creation

			COMMIT
		--=========================================================================================================
		-- Update BATCH_ID in dbo.EXMCDF_DataImport_AcesoMedical_AUDIO table
		--=========================================================================================================
		Print 'Update BATCH_ID in EXMCDF_DataImport_AcesoMedical_AUDIO ' + CONVERT(VARCHAR(27), GETDATE()) 
		UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
		SET BATCH_ID = (SELECT DISTINCT BATCH_ID FROM #TMP_Batch_Creation)
		WHERE LOG_ID = @PARM_LOGID
			AND COALESCE(ProcessedStatus, 0) &  14 = 0 -- Don't include error codes 2, 4 and 8
	

		--=========================================================================================================
		-- Insert records into the HEARING tabele in DataPipe_PROD
		--=========================================================================================================
		Print 'Insert records into the HEARING table in DataPipe_PROD ' + CONVERT(VARCHAR(27), GETDATE()) 
		BEGIN TRANSACTION
		INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME
								, ESTAB_NUM, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
								, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
								, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT
								, LEFT_OSCOPE, RIGHT_OSCOPE, BATCH_ID)
			SELECT	T.EMPLOYEE_ID		AS EMPLOYEE_ID
					, T.TEST_DATE_DT	AS TEST_DATE
					, T.TEST_TIME_DT	AS TEST_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
					, GETDATE()			AS MOD_DATE_TIME
					, '9'				AS ESTAB_NUM
					, @VAR_ORG1_ID		AS ORG1_ID
					, T.ORG2_ID			AS ORG2_ID
					, T.ORG9_ID			AS ORG9_ID
					, T.TEST_TYPE		AS TEST_TYPE
					, 999.0				AS NOISE_EXPOSURE
					, T.LEFT_500HZ		AS LEFT_500HZ
					, T.LEFT_1KHZ		AS LEFT_1KHZ
					, T.LEFT_2KHZ		AS LEFT_2KHZ
					, T.LEFT_3KHZ		AS LEFT_3KHZ
					, T.LEFT_4KHZ		AS LEFT_4KHZ
					, T.LEFT_6KHZ		AS LEFT_6KHZ
					, T.LEFT_8KHZ		AS LEFT_8KHZ
					, T.RIGHT_500HZ		AS RIGHT_500HZ
					, T.RIGHT_1KHZ		AS RIGHT_1KHZ
					, T.RIGHT_2KHZ		AS RIGHT_2KHZ
					, T.RIGHT_3KHZ		AS RIGHT_3KHZ
					, T.RIGHT_4KHZ		AS RIGHT_4KHZ
					, T.RIGHT_6KHZ		AS RIGHT_6KHZ
					, T.RIGHT_8KHZ		AS RIGHT_8KHZ
					, T.RIGHT_1KHZ		AS RIGHT_1KHZRT
					, 'U'				AS LEFT_OSCOPE
					, 'U'				AS RIGHT_OSCOPE
					, T.BATCH_ID		AS BATCH_ID
			FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO T
			WHERE T.LOG_ID = @PARM_LOGID
				AND COALESCE(T.ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4 and 8


		INSERT INTO dbo.EXM_HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, Test_Year
									, Left_PR, Left_PR_Shift, Left_STS, Left_STS_Shift, Right_STS, Right_STS_Shift, Right_PR, Right_PR_Shift
									, Left_10dB_Baseline, Left_25dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline_Age_Corr
									, Left_10dB_BL_Revision_Date, Left_25dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date_Age_Corr
									, Left_10dB_BL_Revision_Name, Left_25dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name_Age_Corr
									, Left_10dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason_Age_Corr
									, Right_10dB_Baseline, Right_25dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline_Age_Corr
									, Right_10dB_BL_Revision_Date, Right_25dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date_Age_Corr
									, Right_10dB_BL_Revision_Name, Right_25dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name_Age_Corr
									, Right_10dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason_Age_Corr)
			SELECT	EMPLOYEE_ID			AS EMPLOYEE_ID
					, TEST_DATE_DT		AS TEST_DATE
					, TEST_TIME_DT		AS TEST_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
					, GETDATE()			AS MOD_DATE_TIME
					, YEAR(TEST_DATE)	AS Test_Year
					, CASE WHEN STSLeft = 'Y'		THEN 1 ELSE 0 END AS Left_PR
					, CASE WHEN STSLeft = 'Y'		THEN 1 ELSE 0 END AS Left_PR_Shift
					, CASE WHEN RECLeft = 'Y'		THEN 1 ELSE 0 END AS Left_STS
					, CASE WHEN RECLeft = 'Y'		THEN 1 ELSE 0 END AS Left_STS_Shift
					, CASE WHEN STSRight = 'Y'		THEN 1 ELSE 0 END AS Right_STS
					, CASE WHEN STSRight = 'Y'		THEN 1 ELSE 0 END AS Right_STS_Shift
					, CASE WHEN RECRight = 'Y'		THEN 1 ELSE 0 END AS Right_PR
					, CASE WHEN RECRight = 'Y'		THEN 1 ELSE 0 END AS Right_PR_Shift
					, CASE WHEN STSBaseLeft = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_10dB_Baseline
					, CASE WHEN RECBaseLeft = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_25dB_Baseline
					, CASE WHEN STSBaseLeft = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_10dB_Baseline_Age_Corr
					, CASE WHEN RECBaseLeft = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Left_25dB_Baseline_Age_Corr
					, CASE WHEN STSBaseLeft = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_10dB_BL_Revision_Date
					, CASE WHEN RECBaseLeft = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_25dB_BL_Revision_Date
					, CASE WHEN STSBaseLeft = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_10dB_BL_Revision_Date_Age_Corr
					, CASE WHEN RECBaseLeft = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Left_25dB_BL_Revision_Date_Age_Corr
					, CASE WHEN STSBaseLeft = 'Y'	THEN 'Vendor' END AS Left_10dB_BL_Revision_Name
					, CASE WHEN RECBaseLeft = 'Y'	THEN 'Vendor' END AS Left_25dB_BL_Revision_Name
					, CASE WHEN STSBaseLeft = 'Y'	THEN 'Vendor' END AS Left_10dB_BL_Revision_Name_Age_Corr
					, CASE WHEN RECBaseLeft = 'Y'	THEN 'Vendor' END AS Left_25dB_BL_Revision_Name_Age_Corr
					, CASE WHEN STSBaseLeft = 'Y'	THEN 'Vendor' END AS Left_10dB_BL_Revision_Reason
					, CASE WHEN RECBaseLeft = 'Y'	THEN 'Vendor' END AS Left_25dB_BL_Revision_Reason
					, CASE WHEN STSBaseLeft = 'Y'	THEN 'Vendor' END AS Left_10dB_BL_Revision_Reason_Age_Corr
					, CASE WHEN RECBaseLeft = 'Y'	THEN 'Vendor' END AS Left_25dB_BL_Revision_Reason_Age_Corr
					, CASE WHEN STSBaseRight = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_10dB_Baseline
					, CASE WHEN RECBaseRight = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_25dB_Baseline
					, CASE WHEN STSBaseRight = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_10dB_Baseline_Age_Corr
					, CASE WHEN RECBaseRight = 'Y'	THEN CASE WHEN TEST_TYPE = 'B' THEN 'B' ELSE 'RB' END END AS Right_25dB_Baseline_Age_Corr
					, CASE WHEN STSBaseRight = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_10dB_BL_Revision_Date
					, CASE WHEN RECBaseRight = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_25dB_BL_Revision_Date
					, CASE WHEN STSBaseRight = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_10dB_BL_Revision_Date_Age_Corr
					, CASE WHEN RECBaseRight = 'Y'	THEN CONVERT(DATETIME, CONVERT(DATE, GETDATE())) END AS Right_25dB_BL_Revision_Date_Age_Corr
					, CASE WHEN STSBaseRight = 'Y'	THEN 'Vendor' END AS Right_10dB_BL_Revision_Name
					, CASE WHEN RECBaseRight = 'Y'	THEN 'Vendor' END AS Right_25dB_BL_Revision_Name
					, CASE WHEN STSBaseRight = 'Y'	THEN 'Vendor' END AS Right_10dB_BL_Revision_Name_Age_Corr
					, CASE WHEN RECBaseRight = 'Y'	THEN 'Vendor' END AS Right_25dB_BL_Revision_Name_Age_Corr
					, CASE WHEN STSBaseRight = 'Y'	THEN 'Vendor' END AS Right_10dB_BL_Revision_Reason
					, CASE WHEN RECBaseRight = 'Y'	THEN 'Vendor' END AS Right_25dB_BL_Revision_Reason
					, CASE WHEN STSBaseRight = 'Y'	THEN 'Vendor' END AS Right_10dB_BL_Revision_Reason_Age_Corr
					, CASE WHEN RECBaseRight = 'Y'	THEN 'Vendor' END AS Right_25dB_BL_Revision_Reason_Age_Corr
			FROM dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4 and 8
			COMMIT

			--========================================================================================================================================
			--	Adds Workflow entries, Hearing entities set to Completed
			--========================================================================================================================================
			DECLARE @VAR_BASE_BATCHID	VARCHAR(20)
			
			DECLARE Cursor_BATCHWORKFLOW cursor FOR
				SELECT	DISTINCT BATCH_ID
				FROM #TMP_Batch_Creation
				ORDER BY BATCH_ID

				OPEN Cursor_BATCHWORKFLOW
				FETCH NEXT
				FROM Cursor_BATCHWORKFLOW
				INTO @VAR_BASE_BATCHID

				-- Loop until no more records fetched
				WHILE (@@FETCH_STATUS = 0)
				BEGIN

					PRINT  @VAR_BASE_BATCHID
					EXEC dbo.up_EXM_Portal_Batch_WorkFlow @VAR_BASE_BATCHID, 1
			
					-- fetch next record
					FETCH NEXT
					FROM Cursor_BATCHWORKFLOW
					INTO @VAR_BASE_BATCHID
				END

			-- Release cursor
			CLOSE Cursor_BATCHWORKFLOW
			DEALLOCATE Cursor_BATCHWORKFLOW
			--========================================================================================================================================

			--=========================================================================================================
			-- 0 = Processed successfully
			--=========================================================================================================
			UPDATE dbo.EXMCDF_DataImport_AcesoMedical_AUDIO
			SET ProcessedDate		= GETDATE()
				, ProcessedStatus	= 0
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) = 0
		END
END

GO

