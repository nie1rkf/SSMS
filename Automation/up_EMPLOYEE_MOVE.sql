USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_EmployeeMove]    Script Date: 8/3/2018 9:55:36 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


ALTER PROC [dbo].[up_EXM_EmployeeMove]
(
	  @emp_ID		VARCHAR(25) = NULL
	, @org2_FROM	VARCHAR(12) = NULL 
	, @org9_FROM	VARCHAR(12) = NULL 
	, @org2_TO		VARCHAR(12) = NULL 
	, @org9_TO		VARCHAR(12) = NULL 
	, @ListOrMove	VARCHAR(50) = NULL
)
AS 
BEGIN 
	SET XACT_ABORT ON

	DECLARE @Attachment_Check	BIT = 0
	DECLARE @SCOPE_IDENTITY		INT

	-- @ListOrMove may be: 'ListAll', 'Move', 'MoveALL', 'Move AND make BATCH_IDs NULL. I will fix them.'
	IF COALESCE(@Emp_ID, 'HELP') = 'HELP'
	BEGIN
		PRINT '[up_EXM_EmployeeMove] Usage'
		PRINT '------------------------------------------'
		PRINT '@emp_ID      The EMPLOYEE_ID of the person to be moved.'
		PRINT '@org2_FROM   Required filter to move only those records currently IN this ORG2. '
		PRINT '             "<NULL>" will UPDATE only records with no ORG2_ID.'
		PRINT '             "<ALL>" will UPDATE ALL records for EMPLOYEE_ID regardless of current assignment.'
		PRINT '@org9_FROM   Required filter to move only those records currently IN this ORG9.'
		PRINT '             "<NULL>" will UPDATE only records with no ORG2_ID.'
		PRINT '             "<ALL>" will UPDATE ALL records for EMPLOYEE_ID regardless of current assignment.'
		PRINT '@org2_TO     Required. This is the company (ORG2_ID) that the records will be moved to.'
		PRINT '@org9_TO     Required. This is the facility (ORG9_ID) that the records will be moved to.'
		PRINT '@ListOrMove  "LIST" will list all existing records for the EMPLOYEE_ID (even those that do not meet the other filter criteria).'
		PRINT '             "MOVE" will move records which meet the criteria.'
		PRINT '             "Move AND make BATCH_IDs NULL. I will fix them." will move all records for the EMPLOYEE_ID AND SET BATCH_ID to NULL.'
		PRINT '                 This overrides the batch mis-match check.'
		PRINT '                 You must go back AND add the correct BATCH_ID of all tests for this '
		PRINT '                 person after the move.'
		PRINT '             "Move AND I will fix Attachments." will move all records for the EMPLOYEE_ID '
		PRINT '             AND SET BATCH_ID to NULL. You agree to fix all attachments. '
		PRINT '                 You must go back AND add fix all attachments for this '
		PRINT '                 person after the move.'
		PRINT '             "Move AND I will fix Batch IDs AND Attachments." will move all records for the EMPLOYEE_ID '
		PRINT '             AND SET BATCH_ID to NULL. You agree to fix all attachments. '
		PRINT '                 This overrides the batch mis-match check.'
		PRINT '                 You must go back AND add the correct BATCH_ID of all tests for this '
		PRINT '                 person after the move.'
		PRINT '                 You must also go back AND add fix all attachments for this '
		PRINT '                 person after the move.'
		PRINT ''
		RETURN 

	END

	IF @ListOrMove IS NULL OR @ListOrMove = 'ListALL'
		SET @ListOrMove = 'LIST'

	IF @ListOrMove IN ('LIST') 
	BEGIN 
		SELECT 'BLOODSAMPLE' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM BLOODSAMPLE T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
		
		UNION ALL
		SELECT 'CVISIT' AS TableName, T.EMPLOYEE_ID, T.VISIT_DATE, T.VISIT_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM CVISIT T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'ECG' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM ECG T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'EXM_Clearance' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM EXM_Clearance T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'HEARING' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID  
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM HEARING T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'ILOX' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM ILOX T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'IMMUNIZATION' AS TableName, T.EMPLOYEE_ID, T.IMMUNIZATION_DATE, NULL Immunization_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM IMMUNIZATION T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'NOISEEXP' AS TableName, T.EMPLOYEE_ID, T.START_DATE, T.START_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM NOISEEXP T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'PERSONNEL' AS TableName, T.EMPLOYEE_ID, NULL TEST_DATE, NULL TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, NULL AS BATCH_ID 
			, '' AS DataCheck
		FROM PERSONNEL T
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'QUESTIONNAIRE' AS TableName, T.EMPLOYEE_ID, T.APPLY_DATE, T.Apply_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM QUESTIONNAIRE T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'RESPFIT' AS TableName, T.EMPLOYEE_ID, T.START_DATE, T.START_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM RESPFIT T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'SPIROMETRY' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM SPIROMETRY T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'SPUTUMSAMPLE' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM SPUTUMSAMPLE T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'URINESAMPLE' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM URINESAMPLE T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'VISION' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM VISION T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'VISIONOTHER' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, P.ORG2_ID, P.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM EXM_VisionOther T
			INNER JOIN personnel p ON p.EMPLOYEE_ID = t.EMPLOYEE_ID 
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	
		UNION ALL
		SELECT 'XRAY' AS TableName, T.EMPLOYEE_ID, T.TEST_DATE, T.TEST_TIME, T.ORG2_ID, T.ORG9_ID, T.MOD_USR_NAME, T.MOD_DATE_TIME, T.BATCH_ID 
				, CASE	WHEN B.BATCH_ID IS NULL OR T.BATCH_ID IS NULL THEN 'NO BATCH' 
						WHEN B.Company_No IS NOT NULL AND B.Company_No <> @org2_TO THEN 'BATCH MUST CHANGE'
						ELSE '' END AS DataCheck
		FROM XRAY T
			LEFT OUTER JOIN dbo.BATCH B ON T.BATCH_ID = B.BATCH_ID
		WHERE T.EMPLOYEE_ID = @emp_ID
	END		  

	IF @ListOrMove IN ('Move', 'Move AND make BATCH_IDs NULL. I will fix them.', 'Move AND I will fix Attachments.', 'Move AND I will fix Batch IDs AND Attachments.') 
	BEGIN
		IF @ListOrMove NOT IN ('Move AND I will fix Attachments.', 'Move AND I will fix Batch IDs AND Attachments.') 
		BEGIN 
			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM PERSATTCH ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has PERSATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM BLOODATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has BLOODATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM CVISATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has CVISATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM ECGATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has ECGATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM HEARATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has HEARATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM EXM_ClearanceAttch  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has EXM_ClearanceAttch records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM ILOXATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has ILOXATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM IMUNATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has IMUNATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM NOIXATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has NOIXATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM QUESATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has QUESATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM RESPFITATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has RESPFITATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM SPIROATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has SPIROATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM SPUTUMATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has SPUTUMATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM URINEATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has URINEATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM VISNATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has VISNATTCH records.'
			END 

			IF @emp_ID IN (SELECT EMPLOYEE_ID FROM XRAYATTCH  ) 
			BEGIN
				SET @Attachment_Check = 1
				PRINT 'This employee has XRAYATTCH records.'
			END 

			IF @Attachment_Check = 1
			BEGIN
				RETURN 
			END
		END			

		IF @org2_TO IS NULL 
		BEGIN
			PRINT 'A destination ORG2_ID must be provided even IF it is the same one.'
			RETURN 
		END 

		IF @org9_TO IS NOT NULL AND @org2_To <> (SELECT COMPANY FROM dbo.EXM_ORGINFO WHERE ORG_ID = @org9_TO)
		BEGIN 
			PRINT 'The destination org9 is not a facility for the destination org2 indicated.'
			RETURN
		END

		IF OBJECT_ID('tempdb..#CE13D475C5E4407FBCF15FFAE1F8B5A1') IS NOT NULL
			DROP TABLE #CE13D475C5E4407FBCF15FFAE1F8B5A1;

		CREATE TABLE #CE13D475C5E4407FBCF15FFAE1F8B5A1
		(
			TableName		NVARCHAR(128)
			, EMPLOYEE_ID	VARCHAR(25)
			, TEST_DATE		DATETIME
			, TEST_TIME		DATETIME
			, ORG2_ID		VARCHAR(12)
			, ORG9_ID		VARCHAR(12)
			, MOD_USR_NAME	VARCHAR(20)
			, MOD_DATE_TIME DATETIME
			, BATCH_ID		VARCHAR(20)
			, DataCheck		VARCHAR(250)
		)

		INSERT INTO #CE13D475C5E4407FBCF15FFAE1F8B5A1 (TableName, EMPLOYEE_ID, TEST_DATE, TEST_TIME, ORG2_ID, ORG9_ID, MOD_USR_NAME, MOD_DATE_TIME, BATCH_ID, DataCheck)
			EXEC dbo.up_EXM_EmployeeMove @emp_ID, NULL, NULL, @org2_TO, @org9_TO, 'LIST'

		--SELECT * FROM #CE13D475C5E4407FBCF15FFAE1F8B5A1

		-- Insert Move Log Record
		INSERT INTO dbo.EXM_EMPLOYEE_MOVE_LOG 
			(EMPLOYEE_ID, Source_ORG2_ID, Source_ORG9_ID, Destin_ORG2_ID, Destin_ORG9_ID, ListOrMove, Move_Completed, RECORD_MOVED_BY, RECORD_MOVED_DATE, RECORD_MOVED_HOST_NAME)
		SELECT @emp_ID, @org2_FROM, @org9_FROM, @org2_TO, @org9_TO, @ListOrMove, 0, SYSTEM_USER, GETDATE(), COALESCE(NULLIF(HOST_NAME(), '') + ' ', '') + '[' + CONVERT(VARCHAR(15), CONNECTIONPROPERTY('client_net_address')) + ']'

		SET @SCOPE_IDENTITY = SCOPE_IDENTITY() 

		IF EXISTS (SELECT 1 FROM #CE13D475C5E4407FBCF15FFAE1F8B5A1 WHERE DataCheck = 'BATCH MUST CHANGE')
		BEGIN
			PRINT 'This would leave TESTS IN BATCHES that belong to a different company.'
			IF @ListOrMove NOT IN ('Move AND make BATCH_IDs NULL. I will fix them.','Move AND I will fix Batch IDs AND Attachments.')
				BEGIN
					PRINT 'You can make me, (but please don''t make me).'
					RETURN
				END 
			PRINT 'OKAY. Since you insist. I will now force the BATCH_ID ON these tests to NULL.'
		END 

		BEGIN TRY
			BEGIN TRANSACTION 
				IF @ListOrMove IN ('Move', 'Move AND make BATCH_IDs NULL. I will fix them.', 'Move AND I will fix Batch IDs AND Attachments.')
				BEGIN
					-- Check SHIFT table if SHIFTS need to be added
					IF EXISTS (	SELECT 1
								FROM
								(
									SELECT	ESTAB_NUM, SHIFT_ID, DESCRIPTION FROM dbo.SHIFT WHERE ESTAB_ID = @org2_FROM
									EXCEPT
									SELECT	ESTAB_NUM, SHIFT_ID, DESCRIPTION FROM dbo.SHIFT WHERE ESTAB_ID = @org2_TO
								) T)
					BEGIN
						INSERT INTO dbo.SHIFT (ESTAB_NUM, ESTAB_ID, SHIFT_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, ORG_DATE)
							SELECT	ESTAB_NUM
									, @org2_TO
									, SHIFT_ID
									, SYSTEM_USER	AS MOD_USR_NAME
									, GETDATE()		AS MOD_DATE_TIME
									, DESCRIPTION
									, GETDATE()		AS ORG_DATE
								FROM
								(
									SELECT	ESTAB_NUM, SHIFT_ID, DESCRIPTION FROM dbo.SHIFT WHERE ESTAB_ID = @org2_FROM
									EXCEPT
									SELECT	ESTAB_NUM, SHIFT_ID, DESCRIPTION FROM dbo.SHIFT WHERE ESTAB_ID = @org2_TO
								) T
					END
				END

				-- UPDATE 
				IF @ListOrMove = 'Move'
				BEGIN
					IF NOT (IS_MEMBER('TPA\db_DMS') = 1 OR IS_MEMBER('TPA\db_DBA') = 1 )
					BEGIN
						PRINT 'You do not have permission to make this change. Please contact a memeber of DMS.'
						RETURN 
					END 

					DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
					DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
					DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
					DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
					DECLARE @VAR_BATCH_No		VARCHAR(20)	-- Batch ID

					SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
					SET @VAR_ServiceType	= 'DATASVCS'

					IF OBJECT_ID('tempdb..#TMP_Batch') IS NOT NULL
						DROP TABLE #TMP_Batch

					CREATE TABLE #TMP_Batch
					(
						ID	INT IDENTITY(1,1) NOT NULL
						, EMPLOYEE_ID		VARCHAR(25)
						, OLD_BATCH_ID		VARCHAR(20)
						, NEW_BATCH_ID		VARCHAR(20)
						, DESCRIPTION		VARCHAR(25)
						, WO_No				VARCHAR(20)
						, Source_Type		VARCHAR(20)
						, Source_Detail		VARCHAR(100)
						, OLD_COMPANY_NO	VARCHAR(20)
						, NEW_COMPANY_NO	VARCHAR(20)
						, Start				DATETIME
						, Stop				DATETIME
						, Date_Received_DCP	DATETIME
						, Historical		BIT
					)

					IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
						DROP TABLE #TMP_Batch_Creation

					CREATE TABLE #TMP_Batch_Creation
					(
						BATCH_ID						VARCHAR(20)
						, WO_No							VARCHAR(20)
						, Source_Type					VARCHAR(20)
						, Source_Detail					VARCHAR(100)
						, Company_No					VARCHAR(20)
						, Start							DATETIME
						, Stop							DATETIME
						, Date_Received_DCP				DATETIME
						, Historical					BIT
						, MMP_Total_Participants		INT
						, Blood_Sample_Tests_Expected	INT
						, Clinic_Visit_Tests_Expected	INT
						, ECG_Tests_Expected			INT
						, Hearing_Total_Participants	INT
						, Hearing_Tests_Expected		INT
						, ILOX_Tests_Expected			INT
						, Immunization_Tests_Expected	INT
						, Questionnaire_Tests_Expected	INT
						, RespFit_Tests_Expected		INT
						, Spirometry_Tests_Expected		INT
						, Sputum_Sample_Tests_Expected	INT
						, Urine_Sample_Tests_Expected	INT
						, Vision_Tests_Expected			INT
						, XRay_Tests_Expected			INT
						, Resp_Clearance_Tests_Expected	INT
					)

					-- Create #TMP_Batch with DISTINCT old BATCH information 
					PRINT 'Create #TMP_Batch with DISTINCT old BATCH information ' + CONVERT(VARCHAR(27), GETDATE()) 
					INSERT INTO #TMP_Batch (EMPLOYEE_ID, OLD_BATCH_ID, NEW_BATCH_ID, DESCRIPTION, WO_No, Source_Type, Source_Detail, OLD_COMPANY_NO, NEW_COMPANY_NO, Start, Stop, Date_Received_DCP)
						SELECT	DISTINCT T.EMPLOYEE_ID
								, B.BATCH_ID AS OLD_BATCH_ID
								, NULL AS NEW_BATCH_ID
								, B.DESCRIPTION
								, NULL AS WO_No
								, B.Source_Type
								, B.Source_Detail
								, B.Company_No AS OLD_COMPANY_NO
								, @org2_TO AS NEW_COMPANY_NO
								, B.Start
								, B.Stop
								, B.Date_Received_DCP
						FROM BATCH B
							INNER JOIN #CE13D475C5E4407FBCF15FFAE1F8B5A1 T ON T.BATCH_ID = B.BATCH_ID
																		AND T.BATCH_ID IS NOT NULL
						--	SELECT * FROM #TMP_Batch
					--=========================================================================================================
					-- Create WO in Navision
					--=========================================================================================================
					-- dbo.[Examinetics$Work Order Header]
					PRINT 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
					-- Parameters Customer_No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
					EXEC dbo.up_EXM_WorkorderInsert @org9_TO, 'SVCEMPLOYEEMOVE', @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '', @WO_No = @VAR_WO_No OUTPUT

					--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

					-- dbo.[Examinetics$Work Order Customers]
					PRINT 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
					-- Parameters Wo_No, Customer_No
					EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @org9_TO 

					--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

					-- dbo.[Examinetics$Work Order Line]
					PRINT 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
					-- Parameters Wo_No, Customer_No, TEST, 5034 (Employee Move: DMS Non-billable Services), 1 (one employee, Schd, Svc, Inv Rdy, Comp)
					EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @org9_TO, 'TEST', '5034', 1

					--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No

					UPDATE #TMP_Batch
					SET WO_No = @VAR_WO_No
					--=========================================================================================================
					-- END Create WO in Navision
					--=========================================================================================================

					--=======================================================================================================================================================
					-- Batch Creation
					--=======================================================================================================================================================
					PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
					IF EXISTS (SELECT TOP 1 ID FROM #TMP_Batch)
					BEGIN
						BEGIN TRANSACTION
		
						DECLARE @BatchCount				INT 
						DECLARE @BatchCurrentNumberOUT	INT
						DECLARE @BatchNewSerialNumberLow INT
						SET @BatchCount = 1

						EXEC dbo.up_EXM_GetSerialNumber 'BATCH', @BatchCount, @BatchCurrentNumberOUT OUTPUT

						IF @BatchCurrentNumberOUT <= 0 
						BEGIN
							PRINT 'ERROR: Could not acquire new IDs for new batch.' 
							RETURN
						END

						SET @BatchNewSerialNumberLow = @BatchCurrentNumberOUT - (@BatchCount - 1)

						UPDATE #TMP_Batch
						SET NEW_BATCH_ID = @BatchNewSerialNumberLow + (ID-1)
						COMMIT
					END

					PRINT 'INSERT INTO dbo.EXM_EMPLOYEE_MOVE_BATCH_LOG ' + CONVERT(VARCHAR(27), GETDATE()) 
					INSERT INTO dbo.EXM_EMPLOYEE_MOVE_BATCH_LOG (EMPLOYEE_ID, OLD_BATCH_ID, NEW_BATCH_ID, DESCRIPTION, WO_No, Source_Type, Source_Detail
																, OLD_COMPANY_NO, NEW_COMPANY_NO, Start, Stop, Date_Received_DCP, Historical)
						SELECT	EMPLOYEE_ID
								, OLD_BATCH_ID
								, NEW_BATCH_ID
								, DESCRIPTION
								, WO_No
								, Source_Type
								, Source_Detail
								, OLD_COMPANY_NO
								, NEW_COMPANY_NO
								, Start
								, Stop
								, Date_Received_DCP
								, Historical
						FROM #TMP_Batch

					PRINT 'INSERT INTO #TMP_Batch_Creation ' + CONVERT(VARCHAR(27), GETDATE()) 
					INSERT INTO #TMP_Batch_Creation (BATCH_ID, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Date_Received_DCP, Historical, MMP_Total_Participants, Blood_Sample_Tests_Expected, Clinic_Visit_Tests_Expected, ECG_Tests_Expected, Hearing_Total_Participants
													, Hearing_Tests_Expected, ILOX_Tests_Expected, Immunization_Tests_Expected, Questionnaire_Tests_Expected, RespFit_Tests_Expected, Spirometry_Tests_Expected
													, Sputum_Sample_Tests_Expected, Urine_Sample_Tests_Expected, Vision_Tests_Expected, XRay_Tests_Expected, Resp_Clearance_Tests_Expected)
						SELECT	NEW_BATCH_ID	AS BATCH_ID
								, WO_No
								, Source_Type
								, Source_Detail
								, NEW_Company_No AS Company_No
								, Start
								, Stop
								, Date_Received_DCP
								, Historical
								, (	SELECT COALESCE(MAX(TEST_CT), 0)
									FROM (SELECT BATCH_ID, TABLENAME, COUNT(*) AS TEST_CT FROM #CE13D475C5E4407FBCF15FFAE1F8B5A1 WHERE TABLENAME <> 'PERSONNEL' GROUP BY BATCH_ID, TABLENAME) T
									WHERE TABLENAME IN ('BLOODSAMPLE', 'CVISIT', 'ECG', 'ILOX', 'IMMUNIZATION', 'RESPFIT', 'SPIROMETRY', 'SPUTUMSAMPLE', 'URINESAMPLE', 'VISION', 'XRAY'))AS MMP_Total_Participants
								, COUNT(CASE WHEN T.TABLENAME = 'BLOODSAMPLE'	THEN T.EMPLOYEE_ID END)	AS Blood_Sample_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'CVISIT'		THEN T.EMPLOYEE_ID END)	AS Clinic_Visit_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'ECG'			THEN T.EMPLOYEE_ID END)	AS ECG_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'HEARING'		THEN T.EMPLOYEE_ID END)	AS Hearing_Total_Participants
								, COUNT(CASE WHEN T.TABLENAME = 'HEARING'		THEN T.EMPLOYEE_ID END)	AS Hearing_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'ILOX'			THEN T.EMPLOYEE_ID END)	AS ILOX_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'IMMUNIZATION'	THEN T.EMPLOYEE_ID END)	AS Immunization_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'QUESTIONNAIRE'	THEN T.EMPLOYEE_ID END)	AS Questionnaire_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'RESPFIT'		THEN T.EMPLOYEE_ID END)	AS RespFit_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'SPIROMETRY'	THEN T.EMPLOYEE_ID END)	AS Spirometry_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'SPUTUMSAMPLE'	THEN T.EMPLOYEE_ID END)	AS Sputum_Sample_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'URINESAMPLE'	THEN T.EMPLOYEE_ID END)	AS Urine_Sample_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'VISION'		THEN T.EMPLOYEE_ID END)	AS Vision_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'XRAY'			THEN T.EMPLOYEE_ID END)	AS XRay_Tests_Expected
								, COUNT(CASE WHEN T.TABLENAME = 'EXM_Clearance'	THEN T.EMPLOYEE_ID END)	AS Resp_Clearance_Tests_Expected
						FROM #TMP_Batch B
							INNER JOIN #CE13D475C5E4407FBCF15FFAE1F8B5A1 T ON T.EMPLOYEE_ID = B.EMPLOYEE_ID
																		AND T.BATCH_ID = B.OLD_BATCH_ID
						GROUP BY NEW_BATCH_ID
								, WO_No
								, Source_Type
								, Source_Detail
								, NEW_Company_No
								, Start
								, Stop
								, Date_Received_DCP
								, Stop

						-- SELECT * FROM #TMP_Batch_Creation

					PRINT 'Create BATCH(s) ' + CONVERT(VARCHAR(27), GETDATE()) 
					INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP, MMP_Total_Participants
												, Blood_Sample_Tests_Expected, Blood_Sample_Tests_Imported, Blood_Sample_Date_Imported, Blood_Sample_Name_Importer
												, Clinic_Visit_Tests_Expected, Clinic_Visit_Tests_Imported, Clinic_Visit_Date_Imported, Clinic_Visit_Name_Importer
												, ECG_Tests_Expected, ECG_Tests_Imported, ECG_Date_Imported, ECG_Name_Importer
												, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer
												, ILOX_Tests_Expected, ILOX_Tests_Imported, ILOX_Date_Imported, ILOX_Name_Importer
												, Immunization_Tests_Expected, Immunization_Tests_Imported, Immunization_Date_Imported, Immunization_Name_Importer, Questionnaire_Tests_Expected, Questionnaire_Tests_Imported
												, Questionnaire_Date_Imported, Questionnaire_Name_Importer, RespFit_Tests_Expected, RespFit_Tests_Imported, RespFit_Date_Imported, RespFit_Name_Importer, Spirometry_Tests_Expected
												, Spirometry_Tests_Imported, Spirometry_Date_Imported, Spirometry_Name_Importer, Sputum_Sample_Tests_Expected, Sputum_Sample_Tests_Imported, Sputum_Sample_Date_Imported
												, Sputum_Sample_Name_Importer, Urine_Sample_Tests_Expected, Urine_Sample_Tests_Imported, Urine_Sample_Date_Imported, Urine_Sample_Name_Importer, Vision_Tests_Expected
												, Vision_Tests_Imported, Vision_Date_Imported, Vision_Name_Importer, XRay_Tests_Expected, XRay_Tests_Imported, XRay_Date_Imported, XRay_Name_Importer, Resp_Clearance_Tests_Expected
												, Resp_Clearance_Tests_Imported, Resp_Clearance_Date_Imported, Resp_Clearance_Name_Importer, Name_Owner, Date_Created)
						SELECT	BATCH_ID
								, SYSTEM_USER			AS MOD_USR_NAME
								, GETDATE()				AS MOD_DATE_TIME
								, 'Employee Move'		AS DESCRIPTION
								, WO_No
								, Source_Type
								, Source_Detail
								, Company_No
								, Start
								, Stop
								, Historical
								, Date_Received_DCP
								, MMP_Total_Participants
								, Blood_Sample_Tests_Expected
								, Blood_Sample_Tests_Expected AS Blood_Sample_Tests_Imported
								, CASE WHEN Blood_Sample_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Blood_Sample_Date_Imported
								, CASE WHEN Blood_Sample_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Blood_Sample_Name_Importer
								, Clinic_Visit_Tests_Expected
								, Clinic_Visit_Tests_Expected AS Clinic_Visit_Tests_Imported
								, CASE WHEN Clinic_Visit_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Clinic_Visit_Date_Imported
								, CASE WHEN Clinic_Visit_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Clinic_Visit_Name_Importer
								, ECG_Tests_Expected
								, ECG_Tests_Expected	AS ECG_Tests_Imported
								, CASE WHEN ECG_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS ECG_Date_Imported
								, CASE WHEN ECG_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS ECG_Name_Importer
								, Hearing_Total_Participants
								, Hearing_Tests_Expected
								, Hearing_Tests_Expected AS Hearing_Tests_Imported
								, CASE WHEN Hearing_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Hearing_Date_Imported
								, CASE WHEN Hearing_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Hearing_Name_Importer
								, ILOX_Tests_Expected
								, ILOX_Tests_Expected	AS ILOX_Tests_Imported
								, CASE WHEN ILOX_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS ILOX_Date_Imported
								, CASE WHEN ILOX_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS ILOX_Name_Importer
								, Immunization_Tests_Expected
								, Immunization_Tests_Expected AS Immunization_Tests_Imported
								, CASE WHEN Immunization_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Immunization_Date_Imported
								, CASE WHEN Immunization_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Immunization_Name_Importer
								, Questionnaire_Tests_Expected
								, Questionnaire_Tests_Expected AS Questionnaire_Tests_Imported
								, CASE WHEN Questionnaire_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Questionnaire_Date_Imported
								, CASE WHEN Questionnaire_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Questionnaire_Name_Importer
								, RespFit_Tests_Expected
								, RespFit_Tests_Expected AS RespFit_Tests_Imported
								, CASE WHEN RespFit_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS RespFit_Date_Imported
								, CASE WHEN RespFit_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS RespFit_Name_Importer
								, Spirometry_Tests_Expected
								, Spirometry_Tests_Expected AS Spirometry_Tests_Imported
								, CASE WHEN Spirometry_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Spirometry_Date_Imported
								, CASE WHEN Spirometry_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Spirometry_Name_Importer
								, Sputum_Sample_Tests_Expected
								, Sputum_Sample_Tests_Expected AS Sputum_Sample_Tests_Imported
								, CASE WHEN Sputum_Sample_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Sputum_Sample_Date_Imported
								, CASE WHEN Sputum_Sample_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Sputum_Sample_Name_Importer
								, Urine_Sample_Tests_Expected
								, Urine_Sample_Tests_Expected AS Urine_Sample_Tests_Imported
								, CASE WHEN Urine_Sample_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Urine_Sample_Date_Imported
								, CASE WHEN Urine_Sample_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Urine_Sample_Name_Importer
								, Vision_Tests_Expected
								, Vision_Tests_Expected AS Vision_Tests_Imported
								, CASE WHEN Vision_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Vision_Date_Imported
								, CASE WHEN Vision_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Vision_Name_Importer
								, XRay_Tests_Expected
								, XRay_Tests_Expected	AS XRay_Tests_Imported
								, CASE WHEN XRay_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS XRay_Date_Imported
								, CASE WHEN XRay_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS XRay_Name_Importer
								, Resp_Clearance_Tests_Expected
								, Resp_Clearance_Tests_Expected AS Resp_Clearance_Tests_Imported
								, CASE WHEN Resp_Clearance_Tests_Expected IS NOT NULL THEN GETDATE()			END	AS Resp_Clearance_Date_Imported
								, CASE WHEN Resp_Clearance_Tests_Expected IS NOT NULL THEN 'SVCEMPLOYEEMOVE'	END	AS Resp_Clearance_Name_Importer
								, 'SVCEMPLOYEEMOVE' AS Name_Owner
								, GETDATE()			AS Date_Created
						FROM #TMP_Batch_Creation
					--=======================================================================================================================================================
					-- End Batch Creation
					--=======================================================================================================================================================

					UPDATE X
					SET X.ORG2_ID = @org2_TO, X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID
					FROM BLOODSAMPLE X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM CVISIT X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM ECG X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM EXM_Clearance X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM HEARING X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM ILOX X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM IMMUNIZATION X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM NOISEEXP X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM QUESTIONNAIRE X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM RESPFIT X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM SPIROMETRY X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM SPUTUMSAMPLE X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM URINESAMPLE X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM VISION X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					-- EXM_VisionOther: No Changes Required 
					UPDATE X
					SET X.ORG2_ID = @org2_TO , X.ORG9_ID = @org9_TO, X.MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), X.MOD_DATE_TIME = GETDATE(), X.BATCH_ID = B.NEW_BATCH_ID 
					FROM XRAY X
						INNER JOIN #TMP_Batch B ON B.OLD_BATCH_ID = X.BATCH_ID
					WHERE X.EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND X.ORG2_ID IS NULL) OR X.ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND X.ORG9_ID IS NULL) OR X.ORG9_ID = @org9_FROM)

					UPDATE PERSONNEL SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE() 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)
				END
				ELSE 
				IF @ListOrMove IN ('Move AND make BATCH_IDs NULL. I will fix them.', 'Move AND I will fix Batch IDs AND Attachments.')
				BEGIN 
					IF NOT (IS_MEMBER('TPA\db_dms') = 1 OR IS_MEMBER('TPA\db_DBA') = 1 )
					BEGIN
						PRINT 'You do not have permission to make this change. Please contact a memeber of DMS.'
						RETURN 
					END 
			
					UPDATE BLOODSAMPLE SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE CVISIT SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE ECG SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE EXM_Clearance SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE HEARING SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE() , BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE ILOX SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE() , BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE IMMUNIZATION SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE NOISEEXP SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE PERSONNEL SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE() 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE QUESTIONNAIRE SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE RESPFIT SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE SPIROMETRY SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE SPUTUMSAMPLE SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE() , BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE URINESAMPLE SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE VISION SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)

					UPDATE EXM_VisionOther  SET MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE	EMPLOYEE_ID = @emp_ID 

					UPDATE XRAY SET ORG2_ID = @org2_TO , ORG9_ID = @org9_TO, MOD_USR_NAME = RIGHT(SYSTEM_USER, 20), MOD_DATE_TIME = GETDATE(), BATCH_ID =  NULL 
					WHERE EMPLOYEE_ID = @emp_ID 
						AND (@org2_FROM = '<ALL>' OR (@org2_FROM = '<NULL>' AND ORG2_ID IS NULL) OR ORG2_ID = @org2_FROM) 
						AND (@org9_FROM = '<ALL>' OR (@org9_FROM = '<NULL>' AND ORG9_ID IS NULL) OR ORG9_ID = @org9_FROM)
		
			END

		--=============================================================================================================
		-- Start DEPARTMENT, POSITION and CRAFT
		--=============================================================================================================
		IF @org2_FROM <> @org2_TO
		BEGIN
			--=============================================================================================================
			--	Start DEPARTMENT process (dbo.TASKDEF and  dbo.PERSTASK)
			--=============================================================================================================
			IF EXISTS (	SELECT 1
						FROM dbo.PERSTASK PT
							INNER JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
							LEFT OUTER JOIN dbo.TASKDEF TD1 ON TD1.T0 = @org2_TO
														AND LTRIM(RTRIM(TD1.DESCRIPTION)) = LTRIM(RTRIM(TD.DESCRIPTION))
						WHERE PT.EMPLOYEE_ID = @emp_ID
							AND TD1.TASK_ID IS NULL)
			BEGIN
				-- Insert new TASKS
				DECLARE @TASK_ID INT
				SET @TASK_ID = (SELECT MAX(CONVERT(INT, TASK_ID)) FROM dbo.TASKDEF)

				INSERT INTO dbo.TASKDEF (TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, T0)
					SELECT CONVERT(VARCHAR(12), @TASK_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS TASK_ID
							, '1900-01-01 00:00:00.000'	AS VALID_START_DATE
							, 'Emp_MOVE_' + @org2_FROM	AS MOD_USR_NAME
							, GETDATE()					AS MOD_DATE_TIME
							, NULL						AS VALID_END_DATE
							, DESCRIPTION				AS DESCRIPTION
							, @org2_TO					AS T0
					FROM
					(
						SELECT 	DISTINCT  LTRIM(RTRIM(TD.DESCRIPTION)) AS DESCRIPTION
						FROM dbo.PERSTASK PT
							INNER JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
							LEFT OUTER JOIN dbo.TASKDEF TD1 ON TD1.T0 = @org2_TO
														AND LTRIM(RTRIM(TD1.DESCRIPTION)) = LTRIM(RTRIM(TD.DESCRIPTION))
						WHERE PT.EMPLOYEE_ID = @emp_ID
							AND TD1.TASK_ID IS NULL
					) X

				-- Update Employee's TASKS
				UPDATE PT
				SET PT.TASK_ID = TD1.TASK_ID
					, PT.MOD_USR_NAME = 'Emp_MOVE_' + @org2_FROM
					, PT.MOD_DATE_TIME = GETDATE()
				FROM dbo.PERSTASK PT
					INNER JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
					INNER JOIN dbo.TASKDEF TD1 ON TD1.T0 = @org2_TO
											AND LTRIM(RTRIM(TD1.DESCRIPTION)) = LTRIM(RTRIM(TD.DESCRIPTION))
											AND TD1.TASK_ID = (	SELECT MIN(TDi.TASK_ID ) 
																FROM dbo.TASKDEF TDi 
																WHERE LTRIM(RTRIM(TDi.DESCRIPTION)) = LTRIM(RTRIM(TD1.DESCRIPTION))
																	AND TDi.T0 = @org2_TO 
																	AND COALESCE(TDi.VALID_END_DATE, '99991231') > GETDATE())
				WHERE PT.EMPLOYEE_ID = @emp_ID
			END

			--=============================================================================================================
			--	Start POSITION process (dbo.POSITIONDEF and  dbo.PERSPOSITION)
			--=============================================================================================================
			IF EXISTS (	SELECT 1
						FROM dbo.PERSPOSITION PP
							INNER JOIN dbo.POSITIONDEF PD ON PD.POSITION_ID = PP.POSITION_ID
							LEFT OUTER JOIN dbo.POSITIONDEF PD1 ON PD1.ORG2_ID = @org2_TO
														AND LTRIM(RTRIM(PD1.DESCRIPTION)) = LTRIM(RTRIM(PD.DESCRIPTION))
						WHERE PP.EMPLOYEE_ID = @emp_ID
							AND PD1.POSITION_ID IS NULL)
			BEGIN
				-- Check to see if the POSITIONS already exist in the POSITIONDEF table
				-- Need to look for JOB_ID first and if it does not exist, INSERT
				DECLARE @JOB_ID					VARCHAR(12)
				DECLARE @JOB_Valid_Start_Date	DATETIME

				IF EXISTS (SELECT 1 FROM dbo.JOBDEF WHERE T0 = @org2_TO AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job')
				BEGIN
					-- Use Existing JOBDEF
					SELECT	@JOB_ID = JOB_ID
							, @JOB_Valid_Start_Date = VALID_START_DATE 
					FROM dbo.JOBDEF 
					WHERE T0 = @org2_TO
						AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job'
						AND VALID_START_DATE = (SELECT MAX(VALID_START_DATE) 
												FROM dbo.JOBDEF
												WHERE T0 = @org2_TO
													AND CONVERT(VARCHAR(MAX), NOTE) = 'POSITIONDEF job')
				END 
				ELSE 
				BEGIN
					-- Insert new JOBDEF
					SET @JOB_ID = (SELECT MAX(CONVERT(INT, JOB_ID)) + 1 FROM dbo.JOBDEF)
					SET @JOB_Valid_Start_Date = '1900-01-01 00:00:00.000'

					INSERT INTO dbo.JOBDEF (JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, NOTE, T0)
						VALUES (@JOB_ID, @JOB_Valid_Start_Date, RIGHT(SYSTEM_USER, 20), GETDATE(), NULL, @org2_TO + '|CLIENT|jobdef', 'POSITIONDEF job', @org2_TO)
				END

				-- Insert new POSITIONS
				DECLARE @POSITION_ID INT
				SET @POSITION_ID = (SELECT MAX(CONVERT(INT, POSITION_ID)) FROM dbo.POSITIONDEF)

				INSERT INTO dbo.POSITIONDEF (POSITION_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, JOB_ID, JOB_START_DATE, DESCRIPTION, ORG1_ID, ORG2_ID)
					SELECT	CONVERT(VARCHAR(12), @POSITION_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS POSITION_ID
							,'1900-01-01 00:00:00.000'	AS VALID_START_DATE
							, 'Emp_MOVE_' + @org2_FROM	AS MOD_USR_NAME
							, GETDATE()					AS MOD_DATE_TIME
							, NULL						AS VALID_END_DATE
							, @JOB_ID					AS JOB_ID
							, @JOB_Valid_Start_Date		AS JOB_START_DATE
							, DESCRIPTION				AS DESCRIPTION
							, 'EXAMINETICS'				AS ORG1_ID
							, @org2_TO					AS ORG2_ID
					FROM
					(
						SELECT 	DISTINCT LTRIM(RTRIM(PD.DESCRIPTION)) AS DESCRIPTION
						FROM dbo.PERSPOSITION PP
							INNER JOIN dbo.POSITIONDEF PD ON PD.POSITION_ID = PP.POSITION_ID
							LEFT OUTER JOIN dbo.POSITIONDEF PD1 ON PD1.ORG2_ID = @org2_TO
														AND LTRIM(RTRIM(PD1.DESCRIPTION)) = LTRIM(RTRIM(PD.DESCRIPTION))
						WHERE PP.EMPLOYEE_ID = @emp_ID
							AND PD1.POSITION_ID IS NULL
					) X

				-- Update Employee's TASKS
				UPDATE PP
				SET PP.POSITION_ID = PD1.POSITION_ID
					, PP.MOD_USR_NAME = 'Emp_MOVE_' + @org2_FROM
					, PP.MOD_DATE_TIME = GETDATE()
				FROM dbo.PERSPOSITION PP
					INNER JOIN dbo.POSITIONDEF PD ON PD.POSITION_ID = PP.POSITION_ID
					INNER JOIN dbo.POSITIONDEF PD1 ON PD1.ORG2_ID = @org2_TO
												AND LTRIM(RTRIM(PD1.DESCRIPTION)) = LTRIM(RTRIM(PD.DESCRIPTION))
												AND PD1.POSITION_ID = (	SELECT MIN(PDi.POSITION_ID ) 
																		FROM dbo.POSITIONDEF PDi 
																		WHERE LTRIM(RTRIM(PDi.DESCRIPTION)) = LTRIM(RTRIM(PD1.DESCRIPTION))
																			AND PDi.ORG2_ID = @org2_TO 
																			AND COALESCE(PDi.VALID_END_DATE, '99991231') > GETDATE())
				WHERE PP.EMPLOYEE_ID = @emp_ID
			END

			--=============================================================================================================
			--	Start CRAFT process (dbo.JOBDEF and  dbo.PERSJOB)
			--=============================================================================================================
			IF EXISTS (	SELECT 1
						FROM dbo.PERSJOB PJ
							INNER JOIN dbo.JOBDEF JD ON JD.JOB_ID = PJ.JOB_ID
							LEFT OUTER JOIN dbo.JOBDEF JD1 ON JD1.T0 = @org2_TO
														AND LTRIM(RTRIM(JD1.DESCRIPTION)) = LTRIM(RTRIM(JD.DESCRIPTION))
						WHERE PJ.EMPLOYEE_ID = @emp_ID
							AND JD1.JOB_ID IS NULL)
			BEGIN
				-- Insert new JOBS
				SET @JOB_ID = (SELECT MAX(CONVERT(INT, JOB_ID)) FROM dbo.JOBDEF)

				INSERT INTO dbo.JOBDEF (JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION, T0)
					SELECT CONVERT(VARCHAR(12), @JOB_ID + ROW_NUMBER() OVER (ORDER BY DESCRIPTION)) AS JOB_ID
							, '1900-01-01 00:00:00.000'	AS VALID_START_DATE
							, 'Emp_MOVE_' + @org2_FROM	AS MOD_USR_NAME
							, GETDATE()					AS MOD_DATE_TIME
							, NULL						AS VALID_END_DATE
							, DESCRIPTION				AS DESCRIPTION
							, @org2_TO					AS T0
					FROM
					(
						SELECT 	DISTINCT LTRIM(RTRIM(JD.DESCRIPTION)) AS DESCRIPTION
						FROM dbo.PERSJOB PJ
							INNER JOIN dbo.JOBDEF JD ON JD.JOB_ID = PJ.JOB_ID
							LEFT OUTER JOIN dbo.JOBDEF JD1 ON JD1.T0 = @org2_TO
														AND LTRIM(RTRIM(JD1.DESCRIPTION)) = LTRIM(RTRIM(JD.DESCRIPTION))
						WHERE PJ.EMPLOYEE_ID = @emp_ID
							AND JD1.JOB_ID IS NULL
					) X

				-- Update Employee's JOBS
				UPDATE PJ
				SET PJ.JOB_ID = JD1.JOB_ID
					, PJ.MOD_USR_NAME = 'Emp_MOVE_' + @org2_FROM
					, PJ.MOD_DATE_TIME = GETDATE()
				FROM dbo.PERSJOB PJ
					INNER JOIN dbo.JOBDEF JD ON JD.JOB_ID = PJ.JOB_ID
					INNER JOIN dbo.JOBDEF JD1 ON JD1.T0 = @org2_TO
											AND LTRIM(RTRIM(JD1.DESCRIPTION)) = LTRIM(RTRIM(JD.DESCRIPTION))
											AND JD1.JOB_ID = (	SELECT MIN(JDi.JOB_ID ) 
																FROM dbo.JOBDEF JDi 
																WHERE LTRIM(RTRIM(JDi.DESCRIPTION)) = LTRIM(RTRIM(JD1.DESCRIPTION))
																	AND JDi.T0 = @org2_TO 
																	AND COALESCE(JDi.VALID_END_DATE, '99991231') > GETDATE())
				WHERE PJ.EMPLOYEE_ID = @emp_ID
			END
		END

		-- Update as Move Completed
		UPDATE dbo.EXM_EMPLOYEE_MOVE_LOG
		SET Move_Completed = 1
		WHERE ID = @SCOPE_IDENTITY 

	END TRY
	BEGIN CATCH
		WHILE @@TRANCOUNT > 0 
			BEGIN
				ROLLBACK
			END 
	END CATCH

	IF @@TRANCOUNT > 0 
		COMMIT TRANSACTION

	END
END 

GO


