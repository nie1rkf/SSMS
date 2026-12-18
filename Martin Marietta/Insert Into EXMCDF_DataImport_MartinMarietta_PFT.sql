	DECLARE @Date_DefaultTime	DATETIME
	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Current User
	DECLARE	@VAR_ORG1_ID		VARCHAR(12)	-- Examinetics
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Personnel's ORG2_ID
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID
	DECLARE @VAR_Source_Detail	VARCHAR(100)-- Source_Detail
	DECLARE @VAR_Description	VARCHAR(50)	-- Description
	DECLARE @VAR_Participants	INT

	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_CurrentUser	= 'Ohio_Hearing_Feed'				-- Default MOD_USER_NAME
	SET @VAR_ORG1_ID		= 'EXAMINETICS'				-- Default ORG1ID
	SET @VAR_ORG2_ID		= '100813'					-- Default ORG2_ID
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_Source_Detail	= 'Ohio_Hearing'
	SET @VAR_Description	= 'Ohio Hearing Vendor For Martin Marietta'
	SET @VAR_WO_No			= '636619'
	SET @VAR_Participants	= 1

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


		INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
								, MMP_Total_Participants, Spirometry_Tests_Expected, Spirometry_Tests_Imported, Spirometry_Date_Imported, Spirometry_Name_Importer, Spirometry_Date_QC_Completed)
			SELECT	@BatchCurrentNumberOUT			AS BATCH_ID
					, @VAR_CurrentUser				AS MOD_USR_NAME
					, GETDATE()						AS MOD_DATE_TIME
					, @VAR_Description				AS DESCRIPTION
					, @VAR_WO_No					AS WO_No
					, '3RD_PARTY'					AS Source_Type
					, @VAR_Source_Detail			AS Source_Detail
					, @VAR_ORG2_ID					AS Company_No
					, '7/7/2022'					AS Start
					, '7/7/2022'					AS Stop
					, 0								AS Historical
					, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
					, @VAR_Participants				AS MMP_Total_Participants
					, @VAR_Participants				AS Spirometry_Tests_Expected	
					, @VAR_Participants				AS Spirometry_Tests_Imported	
					, GETDATE()						AS Spirometry_Date_Imported		
					, @VAR_CurrentUser				AS Spirometry_Name_Importer		
					, GETDATE()						AS Spirometry_Date_QC_Completed
		COMMIT

		select @BatchCurrentNumberOUT