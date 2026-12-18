USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXMCDF_DataImport_Acuity_UP_AUDIO]    Script Date: 1/23/2025 8:08:38 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 01/22/2025
-- Description:	Stored procedure to process Union Pacific Acuity Audio Data Feed file.
-- ======================================================================================================================
CREATE PROCEDURE [dbo].[up_EXMCDF_DataImport_Acuity_UP_AUDIO]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;
	
	--DECLARE @PARM_LOGID INT
	--SET @PARM_LOGID = 1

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
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 100500
	DECLARE	@VAR_ORG9_ID		VARCHAR(12)	-- 158880 - UPRR-OMAHA NE - LHI
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @VAR_CurrentUser	= 'UP_ACUITY'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '100500'		-- Default ORG2_ID
	SET @VAR_ORG9_ID		= '158880'		-- Default ORG9_ID
	SET @VAR_ServiceType	= 'DATASVCS'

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
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[BIRTH_DATE] [datetime] DEFAULT CONVERT([datetime],'19700101',0),
		[GENDER] [varchar](6) NULL DEFAULT ('Male'),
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
		, WO_No							VARCHAR(20) NOT NULL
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
	UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
	SET	SECOND_ID		= LTRIM(RTRIM(SECOND_ID))
		, LAST_NAME		= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME	= LTRIM(RTRIM(FIRST_NAME))
		, GENDER		= LTRIM(RTRIM(GENDER))
		, TEST_TYPE		= LTRIM(RTRIM(TEST_TYPE))
		, LEFT_500HZ	= LTRIM(RTRIM(LEFT_500HZ))
		, LEFT_1KHZ		= LTRIM(RTRIM(LEFT_1KHZ))
		, LEFT_2KHZ		= LTRIM(RTRIM(LEFT_2KHZ))
		, LEFT_3KHZ		= LTRIM(RTRIM(LEFT_3KHZ))
		, LEFT_4KHZ		= LTRIM(RTRIM(LEFT_4KHZ))
		, LEFT_6KHZ		= LTRIM(RTRIM(LEFT_6KHZ))
		, LEFT_8KHZ		= LTRIM(RTRIM(LEFT_8KHZ))
		, RIGHT_500HZ	= LTRIM(RTRIM(RIGHT_500HZ))
		, RIGHT_1KHZ	= LTRIM(RTRIM(RIGHT_1KHZ))
		, RIGHT_2KHZ	= LTRIM(RTRIM(RIGHT_2KHZ))
		, RIGHT_3KHZ	= LTRIM(RTRIM(RIGHT_3KHZ))
		, RIGHT_4KHZ	= LTRIM(RTRIM(RIGHT_4KHZ))
		, RIGHT_6KHZ	= LTRIM(RTRIM(RIGHT_6KHZ))
		, RIGHT_8KHZ	= LTRIM(RTRIM(RIGHT_8KHZ))
		, EXAMINEE_ID	= LTRIM(RTRIM(EXAMINEE_ID))
	WHERE LOG_ID = @PARM_LOGID

	-- Update GENDER
	Print 'Update GENDER ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
	SET GENDER = CASE WHEN GENDER NOT IN ('M', 'F') THEN 'M' ELSE GENDER END
	WHERE LOG_ID = @PARM_LOGID
	--=========================================================================================================
	-- END Formatting fields
	--=========================================================================================================

	--=========================================================================================================
	-- Start Update EMPLOYEE_ID
	--=========================================================================================================
	Print 'Start Update EMPLOYEE_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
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
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	DISTINCT @VAR_CurrentUser		AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')			AS SECOND_ID
				, NULLIF(LAST_NAME, '')			AS LAST_NAME
				, NULLIF(FIRST_NAME, '')		AS FIRST_NAME
				, 'Active'						AS EMPLOYMENT_STATUS
				, NULLIF(BIRTH_DATE, '')		AS BIRTH_DATE
				, CASE WHEN GENDER = 'F' 
						THEN 'Female'
						ELSE 'Male' END			AS GENDER
				, '9'							AS ESTAB_NUM
				, 'Employee'					AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID					AS ORG1_ID
				, ORG2_ID						AS ORG2_ID
				, '228502'						AS ORG9_ID --UPDATE ORG9_ID to 228502 (UPRR-ALL LOCATIONS)
		FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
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

		INSERT INTO dbo.PERSONNEL
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID, ORG9_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	-- 64 = New Employee added to Personnel Table
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID
		AND T.EMPLOYEE_ID IS NULL
	--=========================================================================================================
	-- END Add new employees to dbo.PERSONNEL table
	--=========================================================================================================

	--=========================================================================================================
	-- Update TEST_TIME TO 03:00 or greater depending of the number of tests for each employee
	--=========================================================================================================
	Print 'Update TEST_TIME TO 03:00 or greater depending of the number of tests for each employee ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.TEST_TIME = B.TEST_TIME
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
		INNER JOIN
			(
				SELECT	 ID
						, TOTAL_THRESHOLD
						, DATEADD(MINUTE, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, TEST_DATE ORDER BY TOTAL_THRESHOLD DESC) - 1, CONVERT(DATETIME, '03:00')) AS TEST_TIME
				FROM
				(
					SELECT	 ID
							, EMPLOYEE_ID
							, TEST_DATE
							, LEFT_500HZ + LEFT_1KHZ + LEFT_2KHZ + LEFT_3KHZ + LEFT_4KHZ + LEFT_6KHZ + LEFT_8KHZ	
								+ RIGHT_500HZ + RIGHT_1KHZ + RIGHT_2KHZ + RIGHT_3KHZ + RIGHT_4KHZ + RIGHT_6KHZ + RIGHT_8KHZ AS TOTAL_THRESHOLD
					FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
					WHERE LOG_ID = @PARM_LOGID
				) A
			) B ON B.ID = T.ID

	--=========================================================================================================
	-- Update ORIG_AUDIO_STRING with a XML string of values
	--=========================================================================================================
	Print 'Update ORIG_AUDIO_STRING with a XML string of values ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ORIG_THRESHOLD_STRING = X.ORIG_THRESHOLD_STRING
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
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
						FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
						WHERE LOG_ID = T.LOG_ID
							AND EMPLOYEE_ID = T.EMPLOYEE_ID
							AND TEST_DATE = T.TEST_DATE
							AND TEST_TIME = T.TEST_TIME
						FOR XML PATH('')
							, TYPE
					) AS ORIG_THRESHOLD_STRING
			) X
	WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update Thresholds if there are any NULL
	--=========================================================================================================
	Print 'Update Thresholds if there are any NULL ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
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
	-- Update Thresholds if there are any < 0 or > 99
	--=========================================================================================================
	Print 'Update Thresholds if there are any < 0 or > 99 ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
	SET   LEFT_500HZ	= CASE WHEN CONVERT(INT, LEFT_500HZ)	< 0 THEN 0 WHEN CONVERT(INT, LEFT_500HZ)	> 99 THEN 99 ELSE LEFT_500HZ	END
		, LEFT_1KHZ		= CASE WHEN CONVERT(INT, LEFT_1KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_1KHZ) 	> 99 THEN 99 ELSE LEFT_1KHZ 	END
		, LEFT_2KHZ		= CASE WHEN CONVERT(INT, LEFT_2KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_2KHZ) 	> 99 THEN 99 ELSE LEFT_2KHZ 	END
		, LEFT_3KHZ		= CASE WHEN CONVERT(INT, LEFT_3KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_3KHZ) 	> 99 THEN 99 ELSE LEFT_3KHZ 	END
		, LEFT_4KHZ		= CASE WHEN CONVERT(INT, LEFT_4KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_4KHZ) 	> 99 THEN 99 ELSE LEFT_4KHZ 	END
		, LEFT_6KHZ		= CASE WHEN CONVERT(INT, LEFT_6KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_6KHZ) 	> 99 THEN 99 ELSE LEFT_6KHZ 	END
		, LEFT_8KHZ		= CASE WHEN CONVERT(INT, LEFT_8KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, LEFT_8KHZ) 	> 99 THEN 99 ELSE LEFT_8KHZ 	END
		, RIGHT_500HZ	= CASE WHEN CONVERT(INT, RIGHT_500HZ)	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_500HZ)	> 99 THEN 99 ELSE RIGHT_500HZ	END
		, RIGHT_1KHZ	= CASE WHEN CONVERT(INT, RIGHT_1KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_1KHZ) 	> 99 THEN 99 ELSE RIGHT_1KHZ 	END
		, RIGHT_2KHZ	= CASE WHEN CONVERT(INT, RIGHT_2KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_2KHZ) 	> 99 THEN 99 ELSE RIGHT_2KHZ 	END
		, RIGHT_3KHZ	= CASE WHEN CONVERT(INT, RIGHT_3KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_3KHZ) 	> 99 THEN 99 ELSE RIGHT_3KHZ 	END
		, RIGHT_4KHZ	= CASE WHEN CONVERT(INT, RIGHT_4KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_4KHZ) 	> 99 THEN 99 ELSE RIGHT_4KHZ 	END
		, RIGHT_6KHZ	= CASE WHEN CONVERT(INT, RIGHT_6KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_6KHZ) 	> 99 THEN 99 ELSE RIGHT_6KHZ 	END
		, RIGHT_8KHZ	= CASE WHEN CONVERT(INT, RIGHT_8KHZ) 	< 0 THEN 0 WHEN CONVERT(INT, RIGHT_8KHZ) 	> 99 THEN 99 ELSE RIGHT_8KHZ 	END
	WHERE LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update REV_AUDIO_STRING with a XML string of values with updated Threshold value changes
	--=========================================================================================================
	Print 'Update REV_AUDIO_STRING with a XML string of values with updated Threshold value changes ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.REV_THRESHOLD_STRING = X.REV_THRESHOLD_STRING
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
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
						FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
						WHERE LOG_ID = T.LOG_ID
							AND EMPLOYEE_ID = T.EMPLOYEE_ID
							AND TEST_DATE = T.TEST_DATE
							AND TEST_TIME = T.TEST_TIME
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
	UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 1
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND CONVERT(VARCHAR(MAX), ORIG_THRESHOLD_STRING) <> CONVERT(VARCHAR(MAX), REV_THRESHOLD_STRING)

	-- 2 = Bad Thresholds
	Print 'Error Checking: 2 = Bad Thresholds ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND REV_THRESHOLD_STRING IS NULL

	-- 4 = Duplicate Tests in HEARING table
	Print 'Error Checking: 4 = Duplicate Tests in HEARING table ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 4
		, T.ProcessedDate = GETDATE()
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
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
				AND H.TEST_DATE = T.TEST_DATE
				AND CONVERT(VARCHAR(MAX), H.THRESHOLD_STRING) = CONVERT(VARCHAR(MAX), T.REV_THRESHOLD_STRING)
	WHERE H.EMPLOYEE_ID IS NOT NULL
		AND T.LOG_ID = @PARM_LOGID

	-- 8 = Duplicate Tests in CHS FEED file
	Print 'Error Checking: 8 = Duplicate Tests in CHS FEED file ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_DUPS
		SELECT	MIN(T.ID) AS MIN_ID
				, T.EMPLOYEE_ID
		FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
			INNER JOIN
				(
					SELECT	LOG_ID
							, EMPLOYEE_ID
							, TEST_DATE
							, CONVERT(VARCHAR(MAX), REV_THRESHOLD_STRING) AS REV_THRESHOLD_STRING
							, COUNT(*) AS CT
					FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
					GROUP BY LOG_ID
							, EMPLOYEE_ID
							, TEST_DATE
							, CONVERT(VARCHAR(MAX), REV_THRESHOLD_STRING)
					HAVING COUNT(*) > 1
				) A ON A.LOG_ID = T.LOG_ID
					AND A.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND A.TEST_DATE = T.TEST_DATE
					AND A.REV_THRESHOLD_STRING = CONVERT(VARCHAR(MAX), T.REV_THRESHOLD_STRING)
		WHERE T.LOG_ID = @PARM_LOGID
		GROUP BY T.EMPLOYEE_ID

	UPDATE T
	SET T.ProcessedDate		= CASE WHEN T.ID <> D.MIN_ID THEN GETDATE() END
		, T.ProcessedStatus	=  CASE WHEN T.ID <> D.MIN_ID THEN COALESCE(T.ProcessedStatus, 0) + 8 END
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
		INNER JOIN #TMP_DUPS D ON D.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	-- Get count to be used in the dbo.[Examinetics$Work Order Line] table
	DECLARE @VAR_CT			INT
	DECLARE @MIN_TEST_DATE	DATETIME
	DECLARE @MAX_TEST_DATE	DATETIME
	DECLARE @DESCRIPTION	VARCHAR(200)

	SELECT	@VAR_CT = COUNT(*)
			, @MIN_TEST_DATE = MIN(TEST_DATE)
			, @MAX_TEST_DATE = MAX(TEST_DATE)
	FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T 
	WHERE LOG_ID = @PARM_LOGID
		AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4, 8
						
	IF @VAR_CT > 0
	BEGIN
		-- SET @VAR_ServiceStart and @VAR_ServiceEnd
		SET @VAR_ServiceStart = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
		SET @VAR_ServiceEnd = @VAR_ServiceStart

		-- dbo.[Examinetics$Work Order Header]
		Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, 'SVCDATAIMPORT', @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '100829', @WO_No = @VAR_WO_No OUTPUT

		SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Customers]
		Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Line]
		Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '5036', @VAR_CT

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line] SET [No_ Completed] = @VAR_CT WHERE [Work Order No_] = @VAR_WO_No AND Type = 'TEST' AND No_ = '5036'
		
		-- Add WO Line Source:  Acuity
		SET @DESCRIPTION = 'Source:  Acuity'
		EXEC dbo.up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'NOTE', @DESCRIPTION, 1

		SET @DESCRIPTION = CONVERT(VARCHAR(10), @VAR_CT) + ' Tests, Dates: ' + CONVERT(VARCHAR(10), @MIN_TEST_DATE, 101) + ' - ' + CONVERT(VARCHAR(10), @MAX_TEST_DATE, 101) + ' Recvd. ' + CONVERT(VARCHAR(10),@VAR_ServiceStart, 101)
		EXEC dbo.up_EXM_WorkorderLineInsert_BNSF @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'NOTE', @DESCRIPTION, 1

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line] 
		SET [Billing Option] = 'BILLABLE'
		WHERE [Work Order No_] = @VAR_WO_No
			AND [Billing Option] = 'NON-BILLABLE'
			AND Type = 'CHARGE'
			AND No_ = 'NOTE'

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No

		--=========================================================================================================
		-- END Create WO in Navision
		--=========================================================================================================
		--=========================================================================================================
		-- Create BATCH_ID in DataPipe_PROD
		--=========================================================================================================
		Print 'Create BATCH_ID in DataPipe_PROD ' + CONVERT(VARCHAR(27), GETDATE()) 
		INSERT INTO #TMP_Batch_Creation (WO_No, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
			SELECT	@VAR_WO_No			AS WO_No
					, @VAR_ServiceStart AS FirstTestDate
					, @VAR_ServiceEnd	AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported
			FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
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
			SET @Filename = (SELECT	LTRIM(RTRIM(REVERSE(SUBSTRING(REVERSE(SourceFileName), 9, CHARINDEX('\', REVERSE(SourceFileName)) - 9))))
							FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO_Log
							WHERE id = @PARM_LOGID)

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail
									, Company_No, Start, Stop, Historical, Date_Received_DCP, Hearing_Total_Participants, Hearing_Tests_Expected
									, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Date_QC_Completed
									, Hearing_Date_Proofed, Hearing_Tests_Proofed, Hearing_Name_Proofer)
				SELECT	BATCH_ID				AS BATCH_ID
						, @VAR_CurrentUser		AS MOD_USR_NAME
						, GETDATE()				AS MOD_DATE_TIME
						, 'UP_Acuity Audio'		AS DESCRIPTION
						, WO_No					AS WO_No
						, '3RD_PARTY'			AS Source_Type
						, 'Acuity Data Imported-File:' + @Filename	AS Source_Detail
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
			-- Update BATCH_ID in dbo.EXMCDF_DataImport_Acuity_UP_AUDIO table
			--=========================================================================================================
			Print 'Update BATCH_ID in EXMCDF_DataImport_Acuity_UP_AUDIO ' + CONVERT(VARCHAR(27), GETDATE()) 
			UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
			SET BATCH_ID = (SELECT BATCH_ID FROM #TMP_Batch_Creation)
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
						, T.TEST_DATE		AS TEST_DATE
						, CASE	WHEN H.MAX_TEST_TIME IS NULL
								THEN T.TEST_TIME
								ELSE DATEADD(SECOND, ROW_NUMBER() OVER (PARTITION BY T.EMPLOYEE_ID, T.TEST_DATE ORDER BY T.ID), H.MAX_TEST_TIME) END AS TEST_TIME
						, @VAR_CurrentUser	AS MOD_USR_NAME
						, GETDATE()			AS MOD_DATE_TIME
						, '9'				AS ESTAB_NUM
						, @VAR_ORG1_ID		AS ORG1_ID
						, T.ORG2_ID			AS ORG2_ID
						, CASE WHEN P.ORG9_ID IS NULL THEN '228502' ELSE P.ORG9_ID END AS ORG9_ID -- UPDATE ORG9_ID to 228502 (UPRR-ALL LOCATIONS)
						, CASE WHEN T.TEST_TYPE = 'Baseline' THEN 'B' ELSE 'A' END AS TEST_TYPE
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
				FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO T
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
					LEFT OUTER JOIN
						(
							SELECT EMPLOYEE_ID
									, TEST_DATE
									, MAX(TEST_TIME) AS MAX_TEST_TIME
							FROM dbo.HEARING
							WHERE ORG2_ID = @VAR_ORG2_ID
							GROUP BY EMPLOYEE_ID
									, TEST_DATE
						) H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
							AND H.TEST_DATE = T.TEST_DATE
				WHERE T.LOG_ID = @PARM_LOGID
					AND COALESCE(T.ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4 and 8
			COMMIT

			--=======================================================================================================================================================
			-- Inserting into EXM_QCRulesLastRun table for rules to be ran
			--=======================================================================================================================================================
			INSERT INTO dbo.EXM_QCRulesLastRun (Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors)
				SELECT DISTINCT EMPLOYEE_ID, @VAR_WO_No, 'Hearing', BATCH_ID, GETDATE(), 0 as errors
				FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
				WHERE LOG_ID = @PARM_LOGID
					AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4 and 8


			--=======================================================================================================================================================
			-- Inserting into EXMDTK_BusinessRuleBatchLog table for rules to be ran
			--=======================================================================================================================================================
			INSERT INTO dbo.EXMDTK_BusinessRuleBatchLog (Employee_ID, Table_Ref, Batch_ID, User_ID, Status_Code)
				SELECT DISTINCT EMPLOYEE_ID, 'HEARING', BATCH_ID, @ToolkitRulesRunAdministrator, 'PENDING'
				FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
				WHERE LOG_ID = @PARM_LOGID
					AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4 and 8

			--========================================================================================================================================
			--	Adds Workflow entries.  Hearing entities sent to RTE-AUDIO-REVIEW, Questionnaire entires set to Completed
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
					EXEC dbo.up_EXM_Portal_Batch_WorkFlow @VAR_BASE_BATCHID, 0
			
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
			UPDATE dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
			SET ProcessedDate		= GETDATE()
				, ProcessedStatus	= 0
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) = 0

		END
	END

	--=======================================================================================================================================================
	-- Send Email for Batch Creation
	--=======================================================================================================================================================
	Print 'Send Email for Batch Creation ' + CONVERT(VARCHAR(27), GETDATE()) 
	DECLARE @Output_Name VARCHAR(50)
	SET @Output_Name = 'UPDataFeedAUDIOBatchCreation'

	IF EXISTS (	SELECT	1  FROM #TMP_Batch_Creation WHERE Hearing_Total_Participants <> 0)
		AND EXISTS (SELECT	1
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
			N'<H1>Union Pacific AUDIO Batch Creation</H1>'
			+ N'<H4>The following batch records have been created by the Union Pacific AUDIO data feed from Acuity.</H4>'
			+ N'<H4>File : ' + @Filename +'</H4>'
			+ N'<H4>' + CONVERT(VARCHAR(128), serverproperty('servername')) + ':' + db_name() +'</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>WO No</th>'
			+ N'<th>Batch ID</th>'
			+ N'<th>From</th>'
			+ N'<th>To</th>'
			+ N'<th>Tests Loaded</th>'
			+ N'</tr>' 
			+ N'<center>'
			+ CAST(( SELECT td = CR.WO_No, '',
							td = CR.BATCH_ID, '',
							td = CONVERT(CHAR(10), CR.FirstTestDate, 101), '',
							td = CONVERT(CHAR(10), CR.LastTestDate, 101), '',
							td = CONVERT(CHAR(10), CNT.testcount), ''
						FROM #TMP_Batch_Creation CR
							LEFT OUTER JOIN
								(
									SELECT	BATCH_ID
											, COUNT(*) AS TestCount 
									FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
									WHERE LOG_ID = @PARM_LOGID
										AND BATCH_ID IS NOT NULL
										AND EMPLOYEE_ID IS NOT NULL
										AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4 and 8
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
	IF EXISTS (	SELECT 1 
				FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
				WHERE LOG_ID = @PARM_LOGID
					AND ProcessedStatus & 2 = 2)   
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
			N'<H1>Union Pacific AUDIO Errors from Acuity</H1>'
			+ N'<H4>The following errors have been created by the Union Pacific AUDIO data feed from Acuity.</H4>'
			+ N'<H4>File : ' + @Filename +'</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<th>ID</th>'
			+ N'<th>Employee ID</th>'
			+ N'<th>Second ID</th>'		
			+ N'<th>Last Name</th>'
			+ N'<th>First Name</th>'
			+ N'<th>Birth Date</th>'
			+ N'<th>Processed Status</th>'
			+ N'<th>Comment</th>'
			+ N'</tr>' 
			+ CAST ((SELECT td = coalesce(			ID			, '')	, '',
							td = coalesce(			EMPLOYEE_ID	, '')	, '',
							td = coalesce(			SECOND_ID	, '')	, '',
							td = coalesce(			LAST_NAME	, '')	, '',
							td = coalesce(			FIRST_NAME	, '')	, '',
							td = CONVERT(CHAR(15),	BIRTH_DATE	, 101)	, '',	
							td = coalesce(			ProcessedStatus	, '')	, '',
							td = coalesce(			'Bad Thresholds', '') , ''
					FROM dbo.EXMCDF_DataImport_Acuity_UP_AUDIO
					WHERE LOG_ID = @PARM_LOGID
						AND ProcessedStatus & 2 = 2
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
										AND ProcessedStatus & 2 = 2)) 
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


