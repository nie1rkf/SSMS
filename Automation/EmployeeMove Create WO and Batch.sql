--========================================================================================================
-- Variables from up_EXM_EmployeeMove
--========================================================================================================
	DECLARE  @emp_ID		VARCHAR(25)
	DECLARE  @org2_FROM		VARCHAR(12)
	DECLARE  @org9_FROM		VARCHAR(12)
	DECLARE  @org2_TO		VARCHAR(12)
	DECLARE  @org9_TO		VARCHAR(12)
	DECLARE  @ListOrMove	VARCHAR(50)

	SET @emp_ID		= '17518447'
	SET @org2_FROM	= '103984'
	SET @org9_FROM	= '248642'
	SET @org2_TO	= '162892'
	SET @org9_TO	= '271319'
	SET @ListOrMove	= 'MOVE'
--========================================================================================================

	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_No		VARCHAR(20)	-- Batch ID

	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'
/*
	IF OBJECT_ID('tempdb..#CE13D475C5E4407FBCF15FFAE1F8B5A1') IS NOT NULL
		DROP TABLE #CE13D475C5E4407FBCF15FFAE1F8B5A1

	CREATE TABLE #CE13D475C5E4407FBCF15FFAE1F8B5A1
	(
		TABLENAME		NVARCHAR(128)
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
*/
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

	--INSERT INTO #CE13D475C5E4407FBCF15FFAE1F8B5A1 (TableName, EMPLOYEE_ID, TEST_DATE, TEST_TIME, ORG2_ID, ORG9_ID, MOD_USR_NAME, MOD_DATE_TIME, BATCH_ID, DataCheck)
	--INSERT INTO #CE13D475C5E4407FBCF15FFAE1F8B5A1 (TableName, EMPLOYEE_ID, TEST_DATE, TEST_TIME, ORG2_ID, ORG9_ID, MOD_USR_NAME, MOD_DATE_TIME, DataCheck)
	--	EXEC dbo.up_EXM_EmployeeMove @emp_ID, NULL, NULL, @org2_TO, @org9_TO, 'LIST'

	SELECT * FROM #CE13D475C5E4407FBCF15FFAE1F8B5A1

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
				, Historical

		-- SELECT * FROM #TMP_Batch_Creation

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

select  *
from BATCH
where BATCH_ID = '4563823'



select *
from #TMP_Batch