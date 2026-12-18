DECLARE @VAR_ORG2_ID		VARCHAR(12)
DECLARE @VAR_ORG9_ID		VARCHAR(12)
DECLARE @VAR_CurrentUser	VARCHAR(65)
DECLARE @VAR_ServiceStart	DATETIME
DECLARE @VAR_ServiceEnd		DATETIME
DECLARE @VAR_ServiceType	VARCHAR(20)
DECLARE @VAR_RegionNo		VARCHAR(20)
DECLARE @VAR_WO_No			VARCHAR(20)
DECLARE @VAR_PARTICIPANTS	INT
DECLARE @DCP_NameOwner		VARCHAR(20)
DECLARE @VAR_Description	VARCHAR(150)

SET @VAR_ORG2_ID		= '164174'
SET @VAR_ORG9_ID		= '290694'
SET @VAR_CurrentUser	= 'SVCDATA.CREATEWO'
SET @VAR_ServiceStart	= '1/26/2026'
SET @VAR_ServiceEnd		= '03/11/2026'
SET @VAR_ServiceType	= 'DATASVCS'
SET @VAR_RegionNo		= ''
SET @VAR_PARTICIPANTS	= 6
SET @DCP_NameOwner		= 'ALEXUS.PARKER' --'INGRID.SINCLAIR'
--SET @VAR_WO_No			= '663233'
--SELECT * FROM dbo.BATCH WHERE Company_No = '164174' order by wo_no

	--=======================================================================================================================================================
	-- WO Creation
	--=======================================================================================================================================================
	EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_WO_No OUTPUT
	EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 
	EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '2416', @VAR_PARTICIPANTS

	DECLARE Cursor_WOL cursor FOR
		SELECT	LAST_NAME + ', ' + FIRST_NAME AS Description
		FROM dbo.PERSONNEL
		WHERE EMPLOYEE_ID IN (
 '24119214'
, '24119212'
, '24119213'
, '24119210'
, '24119211'
, '19445937'
)
		ORDER BY LAST_NAME, FIRST_NAME

		OPEN Cursor_WOL
		FETCH NEXT
		FROM Cursor_WOL
		INTO @VAR_Description

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			EXEC dbo.up_EXM_WorkorderLineInsert_Misc @VAR_WO_No, @VAR_ORG9_ID, 'CHARGE', 'NOTE', @VAR_Description, 1

			-- fetch next record
			FETCH NEXT
			FROM Cursor_WOL
			INTO @VAR_Description
		END

	-- Release cursor
	CLOSE Cursor_WOL
	DEALLOCATE Cursor_WOL


	PRINT @VAR_WO_No
	--=======================================================================================================================================================
	-- Batch Creation
	--=======================================================================================================================================================
	PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
	BEGIN TRANSACTION
		
	DECLARE @BatchCount				INT 
	DECLARE @BatchCurrentNumberOUT	INT

	SET @BatchCount = 1

	EXEC dbo.up_EXM_GetSerialNumber 'BATCH', @BatchCount, @BatchCurrentNumberOUT OUTPUT

	IF @BatchCurrentNumberOUT <= 0 
	BEGIN
		PRINT 'ERROR: Could not acquire new IDs for new batch.' 
		RETURN
	END

	INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
							, MMP_Total_Participants, ILOX_Tests_Expected, ILOX_Tests_Imported, ILOX_Date_Imported, ILOX_Name_Importer, Name_Owner)
		SELECT	@BatchCurrentNumberOUT			AS BATCH_ID
				, SYSTEM_USER					AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, 'Avita Health Systems ILOX'	AS DESCRIPTION
				, @VAR_WO_No					AS WO_No
				,'3RD_PARTY'					AS Source_Type
				, 'AVITAHS'						AS Source_Detail
				, @VAR_ORG2_ID					AS Company_No
				, @VAR_ServiceStart				AS Start
				, @VAR_ServiceEnd				AS Stop
				, 0								AS Historical
				, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
				, @VAR_PARTICIPANTS				AS MMP_Total_Participants
				, @VAR_PARTICIPANTS				AS ILOX_Tests_Expected	
				, @VAR_PARTICIPANTS				AS ILOX_Tests_Imported	
				, GETDATE()						AS ILOX_Date_Imported		
				, SYSTEM_USER					AS ILOX_Name_Importer		
				, @DCP_NameOwner				AS Name_Owner
	COMMIT

SELECT * FROM dbo.BATCH WHERE WO_No = @VAR_WO_No

--=======================================================================================================================
-- Change File names below
--=======================================================================================================================
INSERT INTO dbo.BATCHATTCH (BATCH_ID, PAGE_ID, AttachmentType, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION)
VALUES (@BatchCurrentNumberOUT, 1, 3, SYSTEM_USER, GETDATE(), '\\zebi\clients\164174_AVITA_HEALTH_SYSTEM\Internal\' + CONVERT(VARCHAR(20), @BatchCurrentNumberOUT) + '\WO ' + CONVERT(VARCHAR(20), @VAR_WO_No) + ' Disposition.pdf', 'WO Disposition')
	 , (@BatchCurrentNumberOUT, 2, 3, SYSTEM_USER, GETDATE(), '\\zebi\clients\164174_AVITA_HEALTH_SYSTEM\Internal\' + CONVERT(VARCHAR(20), @BatchCurrentNumberOUT) + '\WO ' + CONVERT(VARCHAR(20), @VAR_WO_No) + ' Avita Health B-reads 01-12-2026 to 03-11-2026.pdf', 'Orders List')
	 --, (@BatchCurrentNumberOUT, 3, 3, SYSTEM_USER, GETDATE(), '\\zebi\clients\164174_AVITA_HEALTH_SYSTEM\Internal\' + CONVERT(VARCHAR(20), @BatchCurrentNumberOUT) + '\WO ' + CONVERT(VARCHAR(20), @VAR_WO_No) + ' Aveta Health 5-22 thru 7-3 CPQ.pdf', 'CPQ')

SELECT * FROM dbo.BATCHATTCH WHERE BATCH_ID = @BatchCurrentNumberOUT

	IF OBJECT_ID('tempdb..#TMP_NEW_ILOX') IS NOT NULL
	DROP TABLE #TMP_NEW_ILOX

	CREATE TABLE #TMP_NEW_ILOX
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
		, BATCH_ID		VARCHAR(20)
	)

	DECLARE @Date_DefaultTime	DATETIME
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @Date_DefaultTime	= '1900-01-01 00:00:00.000'
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'

		--=======================================================================================================================================================
	-- Insert into ILOX table
	--=======================================================================================================================================================
	PRINT 'Start Insert into ILOX table ' + CONVERT(VARCHAR(27), GETDATE())
	INSERT INTO	#TMP_NEW_ILOX (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, BATCH_ID)
		VALUES
    ('24119214', '03/04/2026', @Date_DefaultTime, 'SVCDATA.CREATEWO', getdate(), 'EXAMINETICS', '164174', '290694', @BatchCurrentNumberOUT)
  , ('24119212', '02/24/2026', @Date_DefaultTime, 'SVCDATA.CREATEWO', getdate(), 'EXAMINETICS', '164174', '290694', @BatchCurrentNumberOUT)
  , ('24119213', '03/04/2026', @Date_DefaultTime, 'SVCDATA.CREATEWO', getdate(), 'EXAMINETICS', '164174', '290694', @BatchCurrentNumberOUT)
  , ('24119210', '01/14/2026', @Date_DefaultTime, 'SVCDATA.CREATEWO', getdate(), 'EXAMINETICS', '164174', '290694', @BatchCurrentNumberOUT)
  , ('19445937', '03/06/2026', @Date_DefaultTime, 'SVCDATA.CREATEWO', getdate(), 'EXAMINETICS', '164174', '290694', @BatchCurrentNumberOUT)
  , ('24119211', '02/10/2026', @Date_DefaultTime, 'SVCDATA.CREATEWO', getdate(), 'EXAMINETICS', '164174', '290694', @BatchCurrentNumberOUT)

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_ILOX)
	BEGIN
		BEGIN TRANSACTION

		INSERT INTO dbo.ILOX (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, BATCH_ID)
			SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, BATCH_ID
			FROM #TMP_NEW_ILOX
	
		COMMIT
	END

	SELECT * FROM dbo.ILOX WHERE BATCH_ID = @BatchCurrentNumberOUT

--=============================================================================================================
-- Hydra WO Advancement to Pending QAQC Review
--=============================================================================================================
	--SELECT * FROM dbo.EXMFLW_UserAccounts WHERE ID = 282

	EXEC dbo.up_EXMFLW_Transition_CreatedToPendingInitialAssignmentDCP

	DECLARE @EntityID INT

	SELECT @EntityID = ID
	FROM dbo.EXMFLW_Entities
	WHERE Batch_ID = @BatchCurrentNumberOUT
		AND Table_Ref = 'ILOX'

	INSERT INTO dbo.EXMFLW_EntityStateHistory (EntityID, CurrentFlowStateID, PreviousFlowStateID, TransitionID, CreatedDateTime, CreatedName, Deleted)
		VALUES (@EntityID, 993,		992,	2,	GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 1371,	993,	96, GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 994,		1371,	98, GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 995,		994,	7,	GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 996,		995,	8,	GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 997,		996,	12, GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 998,		997,	13, GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 999,		998,	14, GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 1020,	999,	81, GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 1021,	1020,	82, GETDATE(), SYSTEM_USER, 0)
			 , (@EntityID, 1022,	1021,	83, GETDATE(), SYSTEM_USER, 0)


	INSERT INTO dbo.EXMFLW_EntityOwnershipHistory (EntityID, OwnerUserAccountID, OwnerDateTime, AssignerUserAccountID, CreatedDateTime, CreatedName, Deleted)
		VALUES (@EntityID, 282, GETDATE(), -1, GETDATE(), SYSTEM_USER, 0)

--=============================================================================================================
-- DONE Hydra WO Advancement to Pending QAQC Review
--=============================================================================================================
