USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXMCDF_DataImport_CHS_BNSF_RESPFIT]    Script Date: 11/2/2017 2:59:52 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 11/22/2016
-- Description:	Stored procedure to process BNSF CHS RespFit Data Feed file.
-- ======================================================================================================================

ALTER PROCEDURE [dbo].[up_EXMCDF_DataImport_CHS_BNSF_RESPFIT]
	@PARM_LOGID	INT

AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @PARM_LOGID INT
	--SET @PARM_LOGID = 4

	-- ========================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= No PPE_ID
	-- 4		= Duplicate Tests in RESPFIT table	
	-- 8		= Duplicate Tests in CHS FEED file
	-- 64		= New Employee added to Personnel Table
	-- 128		= Employee could not be matched - re-process
	-- ========================================================================

	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- 102457
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @VAR_CurrentUser	= 'BNSF_CHS'	-- For MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'	-- Default ORG1_ID
	SET @VAR_ORG2_ID		= '102457'		-- Default ORG2_ID
	SET @VAR_ServiceType	= 'DATASVCS'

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
		ID							INT IDENTITY(1,1) NOT NULL
		, WO_No						VARCHAR(20) NOT NULL
		, BATCH_ID					VARCHAR(20) NULL
		, FirstTestDate				DATETIME NULL
		, LastTestDate				DATETIME NULL
		, MMP_Total_Participants	INT NULL
		, RespFit_Tests_Expected	INT NULL
		, RespFit_Tests_Imported	INT NULL
	)

	--=========================================================================================================
	-- Formatting fields
	--=========================================================================================================
	Print 'Update TRIM and Blank fields ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
	SET	SECOND_ID				= LTRIM(RTRIM(SECOND_ID))
		, LAST_NAME				= LTRIM(RTRIM(LAST_NAME))
		, FIRST_NAME			= LTRIM(RTRIM(FIRST_NAME))
		, GENDER				= LTRIM(RTRIM(GENDER))
		, TEST_TYPE				= LTRIM(RTRIM(TEST_TYPE))
		, CHS_MASK_DESC			= LTRIM(RTRIM(CHS_MASK_DESC))
		, OVERALL_EVALUATION	= LTRIM(RTRIM(OVERALL_EVALUATION))
		, QNFT_OVERALL			= LTRIM(RTRIM(QNFT_OVERALL))
		, QLFT_OVERALL			= LTRIM(RTRIM(QLFT_OVERALL))
		, EXAMINEE_ID			= LTRIM(RTRIM(EXAMINEE_ID))
	WHERE LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update GENDER
	--=========================================================================================================
	Print 'Update GENDER ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
	SET GENDER = CASE WHEN GENDER NOT IN ('M', 'F') THEN 'M' ELSE GENDER END
	WHERE LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update EMPLOYEE_ID
	--=========================================================================================================
	Print 'Start Update EMPLOYEE_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.SECOND_ID = T.SECOND_ID
	WHERE T.LOG_ID = @PARM_LOGID

	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND P.LAST_NAME = T.LAST_NAME
								AND P.FIRST_NAME = T.FIRST_NAME
								AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--===================================================================================================================
	-- All new employees to dbo.PERSONNEL table
	--===================================================================================================================
	Print 'START Add new employees to dbo.PERSONNEL table ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_NEW_PERSONNEL
			(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID)
		SELECT	@VAR_CurrentUser			AS MOD_USR_NAME
				, GETDATE()					AS MOD_DATE_TIME
				, NULLIF(SECOND_ID, '')		AS SECOND_ID
				, NULLIF(LAST_NAME, '')		AS LAST_NAME
				, NULLIF(FIRST_NAME, '')	AS FIRST_NAME
				, 'Active'					AS EMPLOYMENT_STATUS
				, NULLIF(BIRTH_DATE, '')	AS BIRTH_DATE
				, CASE WHEN GENDER = 'F'	
						THEN 'Female'
						ELSE 'Male' END		AS GENDER
				, '9'						AS ESTAB_NUM
				, 'Employee'				AS EMPLOYEE_TYPE
				, @VAR_ORG1_ID				AS ORG1_ID
				, ORG2_ID					AS ORG2_ID
		FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
		WHERE EMPLOYEE_ID IS NULL
			AND LOG_ID = @PARM_LOGID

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
				(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID)
			SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, EMPLOYMENT_STATUS, BIRTH_DATE, GENDER, ESTAB_NUM, EMPLOYEE_TYPE, ORG1_ID, ORG2_ID
			FROM #TMP_NEW_PERSONNEL

		--	ROLLBACK 
			COMMIT 
	END

	-- 64 = New Employee added to Personnel Table
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
		, T.ProcessedDate = GETDATE()
		, T.EMPLOYEE_ID = NP.EMPLOYEE_ID
	FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT  T
		INNER JOIN #TMP_NEW_PERSONNEL NP ON NP.SECOND_ID = T.SECOND_ID
	WHERE T.EMPLOYEE_ID IS NULL
		AND T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update TEST_TIME TO 03:00 or greater depending of the number of tests for each employee
	--=========================================================================================================
	Print 'Update TEST_TIME TO 03:00 or greater depending of the number of tests for each employee ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET TEST_TIME = B.TEST_TIME
	FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T
		INNER JOIN
			(
				SELECT	 ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, TEST_DATE ORDER BY ID) AS ROWNO
						, LOG_ID
						, EMPLOYEE_ID
						, TEST_DATE
						, DATEADD(MINUTE, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, TEST_DATE ORDER BY ID) - 1, CONVERT(DATETIME, '03:00')) AS TEST_TIME
				FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
			) B ON B.LOG_ID = T.LOG_ID
				AND B.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND B.TEST_DATE	 = T.TEST_DATE
				AND B.ROWNO > 1
	WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Update Mask Information from dbo.EXM_ClientMaskRef and dbo.PPE tables
	--=========================================================================================================
	Print 'Update Mask Information from dbo.EXM_ClientMaskRef and dbo.PPE tables ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE R
	SET	R.PPE_ID			= EX.PPE_ID
		, R.MASK_MAKE		= PPE.T0
		, R.MASK_MODEL		= PPE.T1
		, R.FACE_COVERAGE	= PPE.T2
		, R.MASK_SIZE		= PPE.L0
	FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT R
		INNER JOIN dbo.EXM_ClientMaskRef EX
			INNER JOIN dbo.PPE ON PPE.PPE_ID = EX.PPE_ID
				ON EX.ClientRespString = R.CHS_MASK_DESC
				AND EX.ORG2_ID = R.ORG2_ID
				AND R.TEST_DATE + R.TEST_TIME BETWEEN EX.Start_Date AND EX.End_Date
	WHERE R.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- 2 = No PPE_ID
	Print 'Error Checking: 2 = No PPE_ID ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
	SET ProcessedStatus = COALESCE(ProcessedStatus, 0) + 2
		, ProcessedDate = GETDATE()
	WHERE LOG_ID = @PARM_LOGID
		AND PPE_ID IS NULL

	--=========================================================================================================
	-- 4 = Duplicate Tests in RESPFIT table
	Print 'Error Checking: 4 = Duplicate Tests in RESPFIT table ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE T
	SET T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 4
		, T.ProcessedDate = GETDATE()
	FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T
		LEFT OUTER JOIN dbo.RESPFIT R ON R.EMPLOYEE_ID = T.EMPLOYEE_ID
									AND R.START_DATE = T.TEST_DATE
									AND R.PPE_ID = T.PPE_ID
									AND R.TEST_TYPE = CASE T.TEST_TYPE
														WHEN 'Qualitative' THEN 'QLFT'
														WHEN 'Quanitative' THEN 'QNFT' END
	WHERE T.LOG_ID = @PARM_LOGID
		AND R.EMPLOYEE_ID IS NOT NULL

	--=========================================================================================================
	-- 8 = Duplicate Tests in CHS FEED file
	Print 'Error Checking: 8 = Duplicate Tests in CHS FEED file ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TMP_DUPS
		SELECT	MIN(T.ID) AS MIN_ID
				, T.EMPLOYEE_ID
		FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T
			INNER JOIN
				(
					SELECT	LOG_ID
							, EMPLOYEE_ID
							, TEST_DATE
							, PPE_ID
							, COUNT(*) AS CT
					FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
					GROUP BY LOG_ID
							, EMPLOYEE_ID
							, TEST_DATE
							, PPE_ID
					HAVING COUNT(*) > 1
				) A ON A.LOG_ID = T.LOG_ID
					AND A.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND A.TEST_DATE = T.TEST_DATE
					AND A.PPE_ID = T.PPE_ID
		WHERE T.LOG_ID = @PARM_LOGID
		GROUP BY T.EMPLOYEE_ID

	UPDATE T
	SET T.ProcessedDate		= CASE WHEN T.ID <> D.MIN_ID THEN GETDATE() END
		, T.ProcessedStatus	=  CASE WHEN T.ID <> D.MIN_ID THEN COALESCE(T.ProcessedStatus, 0) + 8 END
	FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T
		INNER JOIN #TMP_DUPS D ON D.EMPLOYEE_ID = T.EMPLOYEE_ID
	WHERE T.LOG_ID = @PARM_LOGID

	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	-- Get count to be used in the dbo.[Examinetics$Work Order Line] table
	DECLARE @VAR_CT AS INT
	SET @VAR_CT = (	SELECT COUNT(*) 
				FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T 
				WHERE COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4, 8
					AND LOG_ID = @PARM_LOGID)
	IF @VAR_CT > 0
	BEGIN

		-- SET @VAR_ServiceStart and @VAR_ServiceEnd
		SET @VAR_ServiceStart = (SELECT MIN(TEST_DATE) 
								FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
								WHERE LOG_ID = @PARM_LOGID
									AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4, 8
									AND EMPLOYEE_ID IS NOT NULL
									AND BATCH_ID IS NULL)

		SET @VAR_ServiceEnd = (SELECT MAX(TEST_DATE) 
								FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
								WHERE LOG_ID = @PARM_LOGID
									AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4, 8
									AND EMPLOYEE_ID IS NOT NULL
									AND BATCH_ID IS NULL)

		-- dbo.[Examinetics$Work Order Header]
		Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG2_ID, 'SVCDATAIMPORT', @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '100407', @WO_No = @VAR_WO_No OUTPUT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Customers]
		Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG2_ID 

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Line]
		Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG2_ID, 'TEST', '5036', @VAR_CT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No

		--=========================================================================================================
		-- END Create WO in Navision
		--=========================================================================================================

		--=========================================================================================================
		-- Create BATCH_ID in DataPipe_PROD
		--=========================================================================================================
		Print 'Create BATCH_ID in DataPipe_PROD ' + CONVERT(VARCHAR(27), GETDATE()) 
		INSERT INTO #TMP_Batch_Creation (WO_No, FirstTestDate, LastTestDate, MMP_Total_Participants, RespFit_Tests_Expected, RespFit_Tests_Imported)
			SELECT	@VAR_WO_No		AS WO_No
					, MIN(TEST_DATE) AS FirstTestDate
					, MAX(TEST_DATE) AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS MMP_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS RespFit_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS RespFit_Tests_Imported
			FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4, 8
				AND EMPLOYEE_ID IS NOT NULL
				AND BATCH_ID IS NULL

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_Batch_Creation WHERE MMP_Total_Participants <> 0)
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
							FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT_Log
							WHERE id = @PARM_LOGID)

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail
									, Company_No, Start, Stop, Historical, MMP_Total_Participants, RespFit_Tests_Expected
									, RespFit_Tests_Imported, RespFit_Date_Imported, RespFit_Name_Importer, RespFit_Date_QC_Completed)
				SELECT	BATCH_ID				AS BATCH_ID
						, @VAR_CurrentUser		AS MOD_USR_NAME
						, GETDATE()				AS MOD_DATE_TIME
						, 'BNSF_CHS RespFit'	AS DESCRIPTION
						, WO_No					AS WO_No
						, '3RD_PARTY'			AS Source_Type
						, 'CHS Data Imported-File:' + @Filename	AS Source_Detail
						, @VAR_ORG2_ID			AS Company_No
						, FirstTestDate			AS Start
						, LastTestDate			AS Stop
						, 0						AS Historical
						, MMP_Total_Participants	AS MMP_Total_Participants
						, RespFit_Tests_Expected	AS RespFit_Tests_Expected
						, RespFit_Tests_Imported	AS RespFit_Tests_Imported
						, GETDATE()				AS RespFit_Date_Imported
						, @VAR_CurrentUser		AS RespFit_Name_Importer
						, GETDATE()				AS RespFit_Date_QC_Completed
				FROM #TMP_Batch_Creation

			COMMIT
			--=========================================================================================================
			-- Update BATCH_ID in dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT table
			--=========================================================================================================
			UPDATE dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
			SET BATCH_ID	= (SELECT BATCH_ID FROM #TMP_Batch_Creation)
			WHERE LOG_ID = @PARM_LOGID
				AND COALESCE(ProcessedStatus, 0) &  14 = 0 -- Don't include error codes 2, 4 and 8

			--=========================================================================================================
			-- Insert records into the RESPFIT table in DataPipe_PROD
			--=========================================================================================================
			BEGIN TRANSACTION
			INSERT INTO dbo.RESPFIT (EMPLOYEE_ID, START_DATE, START_TIME, MOD_USR_NAME, MOD_DATE_TIME
									, ORG1_ID, ORG2_ID, ORG9_ID, PPE_ID, FACE_COVERAGE, TEST_TYPE, MASK_SIZE
									, OVERALL_EVALUATION, QNFT_OVERALL, QLFT_OVERALL, TEST_NOTE, BATCH_ID)
				SELECT	T.EMPLOYEE_ID		AS EMPLOYEE_ID
						, T.TEST_DATE		AS TEST_DATE
						, CASE	WHEN R.MAX_TEST_TIME IS NULL
								THEN T.TEST_TIME
								ELSE DATEADD(SECOND, ROW_NUMBER() OVER (PARTITION BY T.EMPLOYEE_ID, T.TEST_DATE ORDER BY T.ID), R.MAX_TEST_TIME) END AS TEST_TIME
						, @VAR_CurrentUser	AS MOD_USR_NAME
						, GETDATE()			AS MOD_DATE_TIME
						, @VAR_ORG1_ID		AS ORG1_ID
						, T.ORG2_ID			AS ORG2_ID
						, CASE WHEN P.ORG9_ID IS NULL THEN '228871' ELSE P.ORG9_ID END AS ORG9_ID
						, T.PPE_ID
						, T.FACE_COVERAGE
						, CASE T.TEST_TYPE
								WHEN 'Qualitative' THEN 'QLFT'
								WHEN 'Quanitative' THEN 'QNFT' END AS TEST_TYPE
						, T.MASK_SIZE
						, CASE T.OVERALL_EVALUATION
							WHEN 'Pass' THEN 'T'
							WHEN 'Fail' THEN 'F' END AS OVERALL_EVALUATION
						, CASE T.QNFT_OVERALL
							WHEN 'Pass' THEN 'T'
							WHEN 'Fail' THEN 'F' END AS QNFT_OVERALL
						, CASE T.QLFT_OVERALL
							WHEN 'Pass' THEN 'T'
							WHEN 'Fail' THEN 'F' END AS QLFT_OVERALL
						, PPE.DESCRIPTION AS TEST_NOTE
						, T.BATCH_ID		AS BATCH_ID
				FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT T
					INNER JOIN dbo.PPE ON PPE.PPE_ID = T.PPE_ID
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
					LEFT OUTER JOIN
						(
							SELECT EMPLOYEE_ID
									, START_DATE
									, MAX(START_TIME) AS MAX_TEST_TIME
							FROM dbo.RESPFIT
							WHERE ORG2_ID = @VAR_ORG2_ID
							GROUP BY EMPLOYEE_ID
									, START_DATE
						) R ON R.EMPLOYEE_ID = T.EMPLOYEE_ID
							AND R.START_DATE = T.TEST_DATE
				WHERE T.LOG_ID = @PARM_LOGID
					AND COALESCE(T.ProcessedStatus, 0) & 14 = 0	-- Do not include errors 2, 4 and 8
			COMMIT

			--=========================================================================================================
			-- 0 = Processed successfully
			--=========================================================================================================
				UPDATE dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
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
	SET @Output_Name = 'BNSFDataFeedBatchCreation'

	IF EXISTS (SELECT	1 FROM #TMP_Batch_Creation WHERE MMP_Total_Participants <> 0)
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
			N'<H1>BNSF RESPFIT Batch Creation</H1>'
			+ N'<H4>The following batch records have been created by the BNSF RESPFIT data feed from CHS.</H4>'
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
									FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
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
	SET @Output_Name = 'BNSFDataFeedBatchCreation'

	IF EXISTS (	SELECT 1 
				FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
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
			N'<H1>BNSF RESPFIT Errors from CHS</H1>'
			+ N'<H4>The following errors have been created by the BNSF RESPFIT data feed from CHS.</H4>'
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
							td = coalesce(			'No PPE_ID'	, '') , ''
					FROM dbo.EXMCDF_DataImport_CHS_BNSF_RESPFIT
					WHERE LOG_ID = @PARM_LOGID
						AND ProcessedStatus & 2 = 2
					ORDER BY LAST_NAME
							, FIRST_NAME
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


