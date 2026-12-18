	DECLARE @SOURCE_EMPLOYEE_ID	VARCHAR(25)
	DECLARE @DESTIN_EMPLOYEE_ID	VARCHAR(25)
	DECLARE @EMPLOYEE_ID		VARCHAR(25)
	DECLARE	@DESTIN_ORG2_ID		VARCHAR(12)
	DECLARE	@DESTIN_ORG9_ID		VARCHAR(12)
	DECLARE @VAR_WO_No			VARCHAR(20)
	DECLARE @VAR_ServiceStart	DATETIME
	DECLARE @VAR_ServiceEnd		DATETIME
	DECLARE @VAR_ServiceType	VARCHAR(20)
	DECLARE @VAR_RegionNo		VARCHAR(20)
	DECLARE @VAR_CurrentUser	VARCHAR(20)

	--========================================================================================================================================
	-- Create new WO
	--========================================================================================================================================
	PRINT 'Create New WO for ' + @DESTIN_ORG9_ID
	SET @SOURCE_EMPLOYEE_ID	= '18256070'
	SET @DESTIN_ORG2_ID		= '100001'
	SET @DESTIN_ORG9_ID		= '224220'
	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'
	SET @VAR_CurrentUser	= 'FACILITY COPY'
	SET @VAR_RegionNo = ''
/*
-- =======================================================================================================================
-- Insert into Personnel table
-- =======================================================================================================================
	DECLARE @Count				INT 
	DECLARE @CurrentNumberOUT	INT
	DECLARE @NewSerialNumberLow INT

	SET @Count = 1

	EXEC dbo.up_EXM_GetSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT output

	SET @DESTIN_EMPLOYEE_ID = @CurrentNumberOUT -- 18933460

	INSERT INTO dbo.PERSONNEL
		([EMPLOYEE_ID], [MOD_USR_NAME], [MOD_DATE_TIME], [SECOND_ID], [LAST_NAME], [FIRST_NAME], [MIDDLE_NAME], [FORMER_NAME], [NICKNAME], [WORK_ADDRESS], [WORK_PHONE], [WORK_FAX], [WORK_MOBILE], [WORK_PAGER], [WORK_EMAIL], [SUPERVISOR_ID], [ESTAB_NUM], [ESTAB_ID], [EMPLOYMENT_STATUS], [SENIORITY_DATE], [GRADE], [TITLE], [WORK_FREQUENCY], [FIRST_START_DATE], [CURRENT_START_DATE], [LAST_WORKED_DATE], [CONTRACTOR_ID], [EMPLOYEE_TYPE], [PAY_BASIS], [SHIFT_ESTAB_NUM], [SHIFT_ESTAB_ID], [SHIFT_ID], [GENDER], [MARITAL_STATUS], [RACE], [HOME_ADDRESS], [HOME_CITY], [HOME_COUNTY_PARISH], [HOME_STATE_PROV], [HOME_ZIP_PC], [HOME_COUNTRY], [CITIZENSHIP], [BIRTH_DATE], [SOCIAL_ID], [DEPENDENTS_NUMBER], [EMERGENCY_CONTACT], [HOME_PHONE], [HOME_MOBILE], [HOME_EMAIL], [PERSONAL_NOTES], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], [ORG2_ID], [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], [ORG9_ID], [ORG_DATE])
		SELECT @DESTIN_EMPLOYEE_ID, SYSTEM_USER, GETDATE(), [SECOND_ID], [LAST_NAME], [FIRST_NAME], [MIDDLE_NAME], [FORMER_NAME], [NICKNAME], [WORK_ADDRESS], [WORK_PHONE], [WORK_FAX], [WORK_MOBILE], [WORK_PAGER], [WORK_EMAIL], [SUPERVISOR_ID], [ESTAB_NUM], [ESTAB_ID], [EMPLOYMENT_STATUS], [SENIORITY_DATE], [GRADE], [TITLE], [WORK_FREQUENCY], [FIRST_START_DATE], [CURRENT_START_DATE], [LAST_WORKED_DATE], [CONTRACTOR_ID], [EMPLOYEE_TYPE], [PAY_BASIS], NULL, NULL, NULL, [GENDER], [MARITAL_STATUS], [RACE], [HOME_ADDRESS], [HOME_CITY], [HOME_COUNTY_PARISH], [HOME_STATE_PROV], [HOME_ZIP_PC], [HOME_COUNTRY], [CITIZENSHIP], [BIRTH_DATE], [SOCIAL_ID], [DEPENDENTS_NUMBER], [EMERGENCY_CONTACT], [HOME_PHONE], [HOME_MOBILE], [HOME_EMAIL], [PERSONAL_NOTES], [ORG0_NUM], [ORG0_ID], [ORG1_NUM], [ORG1_ID], [ORG2_NUM], @DESTIN_ORG2_ID, [ORG3_NUM], [ORG3_ID], [ORG4_NUM], [ORG4_ID], [ORG5_NUM], [ORG5_ID], [ORG6_NUM], [ORG6_ID], [ORG7_NUM], [ORG7_ID], [ORG8_NUM], [ORG8_ID], [ORG9_NUM], @DESTIN_ORG9_ID, [ORG_DATE]
		from [dbo].[PERSONNEL] 
		where EMPLOYEE_ID = @EMPLOYEE_ID
*/
/*
	-- =======================================================================================================================
	-- Create WO and Batch
	-- =======================================================================================================================
	EXEC dbo.up_EXM_WorkorderInsert @DESTIN_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_WO_No OUTPUT
	PRINT @VAR_WO_No

	EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @DESTIN_ORG9_ID 

	EXEC dbo.up_EXM_WorkorderLineInsert_DMS_5034_Only @VAR_WO_No, @DESTIN_ORG9_ID

	BEGIN TRANSACTION
		
	DECLARE @BatchCurrentNumberOUT	INT
	DECLARE @BatchNewSerialNumberLow INT

	EXEC dbo.up_EXM_GetSerialNumber 'BATCH', 1, @BatchCurrentNumberOUT OUTPUT

	IF @BatchCurrentNumberOUT <= 0 
	BEGIN
		PRINT 'ERROR: Could not acquire new IDs for new batch.' 
		RETURN
	END

	INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No)
		SELECT	@BatchCurrentNumberOUT			AS BATCH_ID
				, @VAR_CurrentUser				AS MOD_USR_NAME
				, GETDATE()						AS MOD_DATE_TIME
				, 'EMPLOYEE COPY AND MERGE'		AS DESCRIPTION
				, @VAR_WO_No					AS WO_No
				,'OTHER'						AS Source_Type
				, 'COPY AN EMPLOYEE TO ' + @DESTIN_ORG9_ID AS Source_Detail
				, @DESTIN_ORG2_ID				AS Company_No
	COMMIT

SELECT *  FROM dbo.BATCH WHERE WO_No = @VAR_WO_No

select * from BATCH where DESCRIPTION =   'EMPLOYEE COPY AND MERGE'	


*/
	SET @DESTIN_EMPLOYEE_ID = '18933460'
/*
	IF EXISTS (SELECT 1 FROM dbo.BLOODSAMPLE WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'BLOODSAMPLE'
		INSERT INTO DataPipe_PROD.dbo.BLOODSAMPLE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, @DESTIN_ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, @DESTIN_ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.BLOODSAMPLE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'BLOODRESULT'
		INSERT INTO DataPipe_PROD.dbo.BLOODRESULT
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT, NOTE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, SYSTEM_USER, GETDATE(), TEST_RESULT, NOTE
			FROM dbo.BLOODRESULT
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'BLOODATTCH'
		INSERT INTO DataPipe_PROD.dbo.BLOODATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.BLOODATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'BLOODITEM'
		INSERT INTO DataPipe_PROD.dbo.BLOODITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.BLOODITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'BLOODNOTE'
		INSERT INTO DataPipe_PROD.dbo.BLOODNOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.BLOODNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'BLOODWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.BLOODWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.BLOODWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.CVISIT WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'CVISIT'
		INSERT INTO DataPipe_PROD.dbo.CVISIT
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, BMI, PHYSICAL_TIME, ALLERGIES, MEDICATION, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, T2)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, SYSTEM_USER, GETDATE(), RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, BMI, PHYSICAL_TIME, ALLERGIES, MEDICATION, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, T2
			FROM dbo.CVISIT
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_CVisit'
		INSERT INTO DataPipe_PROD.dbo.EXM_CVisit
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Frame_Size, Body_Mass_Index, Ideal_Weight_Index, Ideal_Weight_Difference, Ideal_Weight_Difference_Percent, Systolic_Calculated, Diastolic_Calculated, BP_Calculated_Unit_ID, Pulse_Calculated, Pulse_Calculated_Unit_ID, Respiration_Calculated, Condition_Calculated, Position_Calculated)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, BATCH_ID, SYSTEM_USER, GETDATE(), Frame_Size, Body_Mass_Index, Ideal_Weight_Index, Ideal_Weight_Difference, Ideal_Weight_Difference_Percent, Systolic_Calculated, Diastolic_Calculated, BP_Calculated_Unit_ID, Pulse_Calculated, Pulse_Calculated_Unit_ID, Respiration_Calculated, Condition_Calculated, Position_Calculated
			FROM dbo.EXM_CVisit
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISATTCH'
		INSERT INTO DataPipe_PROD.dbo.CVISATTCH
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.CVISATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISDIAGNOSIS'
		INSERT INTO DataPipe_PROD.dbo.CVISDIAGNOSIS
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, DIAGNOSIS_ID, SYSTEM_USER, GETDATE()
			FROM dbo.CVISDIAGNOSIS
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISITEM'
		INSERT INTO DataPipe_PROD.dbo.CVISITEM
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.CVISITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISMEDPROB'
		INSERT INTO DataPipe_PROD.dbo.CVISMEDPROB
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, MOD_USR_NAME, MOD_DATE_TIME, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM, OCCUPATIONAL, DESCRIPTION, SOAP_SUBJECTIVE, SOAP_OBJECTIVE, SOAP_ASSESSMENT, SOAP_PLAN, DISPOSITION, FOLLOWUP_DUE_DATE, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, SYSTEM_USER, GETDATE(), IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM, OCCUPATIONAL, DESCRIPTION, SOAP_SUBJECTIVE, SOAP_OBJECTIVE, SOAP_ASSESSMENT, SOAP_PLAN, DISPOSITION, FOLLOWUP_DUE_DATE, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.CVISMEDPROB
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISNOTE'
		INSERT INTO DataPipe_PROD.dbo.CVISNOTE
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.CVISNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISSERVICE'
		INSERT INTO DataPipe_PROD.dbo.CVISSERVICE
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ESTAB_NUM, ESTAB_ID, SERVICE_ID, MOD_USR_NAME, MOD_DATE_TIME, QUANTITY, SERVICE_TIME, PROVIDER_ID, BILLING_STATUS, NOTE)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ESTAB_NUM, ESTAB_ID, SERVICE_ID, SYSTEM_USER, GETDATE(), QUANTITY, SERVICE_TIME, PROVIDER_ID, BILLING_STATUS, NOTE
			FROM dbo.CVISSERVICE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISVITAL'
		INSERT INTO DataPipe_PROD.dbo.CVISVITAL
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, SYSTEM_USER, GETDATE(), PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
			FROM dbo.CVISVITAL
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVISWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.CVISWORKFLOW
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.CVISWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVMPROBATTCH'
		INSERT INTO DataPipe_PROD.dbo.CVMPROBATTCH
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.CVMPROBATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVMPROBITEM'
		INSERT INTO DataPipe_PROD.dbo.CVMPROBITEM
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.CVMPROBITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVMPROBNOTE'
		INSERT INTO DataPipe_PROD.dbo.CVMPROBNOTE
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.CVMPROBNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'CVMPROBWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.CVMPROBWORKFLOW
				(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT @DESTIN_EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.CVMPROBWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.ECG WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'ECG'
		INSERT INTO DataPipe_PROD.dbo.ECG
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS, MEDICATION, INTERPRETATION, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS, MEDICATION, INTERPRETATION, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.ECG
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ECG'
		INSERT INTO DataPipe_PROD.dbo.ECGATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.ECGATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ECGITEM'
		INSERT INTO DataPipe_PROD.dbo.ECGITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.ECGITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ECGNOTE'
		INSERT INTO DataPipe_PROD.dbo.ECGNOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.ECGNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ECGVITALS'
		INSERT INTO DataPipe_PROD.dbo.ECGVITALS
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, VITAL_TIME, SYSTEM_USER, GETDATE(), PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
			FROM dbo.ECGVITALS
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ECGWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.ECGWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.ECGWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END

		------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.EXM_Clearance WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'EXM_Clearance'
		INSERT INTO DataPipe_PROD.dbo.EXM_Clearance
				(Employee_ID, Test_Date, Test_Time, Review_Category_ID, Mod_Usr_Name, Mod_Date_Time, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID, Batch_ID, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance, Requested_HCP_Contact_Call, Export_Flag, Export_Date, Questionnaire_ID, Office_Use_Comments, Questionnaire_Date_Time, Client_Oriented_Comments, Special_Processing_Code , Medical_Review_Completed )
			SELECT @DESTIN_EMPLOYEE_ID, Test_Date, Test_Time, Review_Category_ID, SYSTEM_USER, GETDATE(), Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, @DESTIN_ORG2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, @DESTIN_ORG9_ID, '4713960', Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance, Requested_HCP_Contact_Call, Export_Flag, Export_Date, Questionnaire_ID, Office_Use_Comments, Questionnaire_Date_Time, Client_Oriented_Comments, Special_Processing_Code , Medical_Review_Completed 
			FROM dbo.EXM_Clearance
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END
*/
	------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.HEARING WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'HEARING'
		INSERT INTO DataPipe_PROD.dbo.HEARING
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, @DESTIN_ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, @DESTIN_ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, '4713960', DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, D1
			FROM dbo.HEARING
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_Hearing'
		INSERT INTO DataPipe_PROD.dbo.EXM_Hearing
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, Test_Year, Test_Reason, Age, Left_Mid_Range_Avg, Left_Mid_Range_Avg_Age_Corr, Left_10dB_Change, Left_10dB_Change_Age_Corr, Left_25dB_Change, Left_25dB_Change_Age_Corr, Left_10dB_Shift, Left_10dB_Shift_Age_Corr, Left_25dB_Shift, Left_25dB_Shift_Age_Corr, Left_10dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline, Left_25dB_Baseline_Age_Corr, Left_Impairment, Left_Baseline_Eligible, Right_Mid_Range_Avg, Right_Mid_Range_Avg_Age_Corr, Right_10dB_Change, Right_10dB_Change_Age_Corr, Right_25dB_Change, Right_25dB_Change_Age_Corr, Right_10dB_Shift, Right_10dB_Shift_Age_Corr, Right_25dB_Shift, Right_25dB_Shift_Age_Corr, Right_10dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline, Right_25dB_Baseline_Age_Corr, Right_Impairment, Right_Baseline_Eligible, Binaural_Impairment, Impairment_Formula, Profile_State, Profile_State_Revision_Date, Left_10dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date, Left_25dB_BL_Revision_Date_Age_Corr, Left_10dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name, Left_25dB_BL_Revision_Name_Age_Corr, Left_10dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason_Age_Corr, Right_10dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date, Right_25dB_BL_Revision_Date_Age_Corr, Right_10dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name, Right_25dB_BL_Revision_Name_Age_Corr, Right_10dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason_Age_Corr, Left_STS, Left_STS_Change, Left_STS_Shift, Left_STS_Baseline, Left_STS_Revision_Date, Left_STS_Revision_Name, Left_STS_Revision_Reason, Right_STS, Right_STS_Change, Right_STS_Shift, Right_STS_Baseline, Right_STS_Revision_Date, Right_STS_Revision_Name, Right_STS_Revision_Reason, Left_PR, Left_PR_Change, Left_PR_Shift, Left_PR_Baseline, Left_PR_Revision_Date, Left_PR_Revision_Name, Left_PR_Revision_Reason, Right_PR, Right_PR_Change, Right_PR_Shift, Right_PR_Baseline, Right_PR_Revision_Date, Right_PR_Revision_Name, Right_PR_Revision_Reason, Age_Correction_Applied, Age_Correction_Factor, Date_Created, Date_Work_Relatedness_Evaluation_Received, Left_10dB_Age_Correction_Factor, Left_25dB_Age_Correction_Factor, Right_10dB_Age_Correction_Factor, Right_25dB_Age_Correction_Factor, Baseline_Revision_Notes, Left_10dB_BL_DateTime, Left_25dB_BL_DateTime, Right_10dB_BL_DateTime, Right_25dB_BL_DateTime)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), Test_Year, Test_Reason, Age, Left_Mid_Range_Avg, Left_Mid_Range_Avg_Age_Corr, Left_10dB_Change, Left_10dB_Change_Age_Corr, Left_25dB_Change, Left_25dB_Change_Age_Corr, Left_10dB_Shift, Left_10dB_Shift_Age_Corr, Left_25dB_Shift, Left_25dB_Shift_Age_Corr, Left_10dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline, Left_25dB_Baseline_Age_Corr, Left_Impairment, Left_Baseline_Eligible, Right_Mid_Range_Avg, Right_Mid_Range_Avg_Age_Corr, Right_10dB_Change, Right_10dB_Change_Age_Corr, Right_25dB_Change, Right_25dB_Change_Age_Corr, Right_10dB_Shift, Right_10dB_Shift_Age_Corr, Right_25dB_Shift, Right_25dB_Shift_Age_Corr, Right_10dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline, Right_25dB_Baseline_Age_Corr, Right_Impairment, Right_Baseline_Eligible, Binaural_Impairment, Impairment_Formula, Profile_State, Profile_State_Revision_Date, Left_10dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date, Left_25dB_BL_Revision_Date_Age_Corr, Left_10dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name, Left_25dB_BL_Revision_Name_Age_Corr, Left_10dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason_Age_Corr, Right_10dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date, Right_25dB_BL_Revision_Date_Age_Corr, Right_10dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name, Right_25dB_BL_Revision_Name_Age_Corr, Right_10dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason_Age_Corr, Left_STS, Left_STS_Change, Left_STS_Shift, Left_STS_Baseline, Left_STS_Revision_Date, Left_STS_Revision_Name, Left_STS_Revision_Reason, Right_STS, Right_STS_Change, Right_STS_Shift, Right_STS_Baseline, Right_STS_Revision_Date, Right_STS_Revision_Name, Right_STS_Revision_Reason, Left_PR, Left_PR_Change, Left_PR_Shift, Left_PR_Baseline, Left_PR_Revision_Date, Left_PR_Revision_Name, Left_PR_Revision_Reason, Right_PR, Right_PR_Change, Right_PR_Shift, Right_PR_Baseline, Right_PR_Revision_Date, Right_PR_Revision_Name, Right_PR_Revision_Reason, Age_Correction_Applied, Age_Correction_Factor, Date_Created, Date_Work_Relatedness_Evaluation_Received, Left_10dB_Age_Correction_Factor, Left_25dB_Age_Correction_Factor, Right_10dB_Age_Correction_Factor, Right_25dB_Age_Correction_Factor, Baseline_Revision_Notes, Left_10dB_BL_DateTime, Left_25dB_BL_DateTime, Right_10dB_BL_DateTime, Right_25dB_BL_DateTime
			FROM dbo.EXM_Hearing
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARATTCH'
		INSERT INTO DataPipe_PROD.dbo.HEARATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.HEARATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARDIAGNOSIS'
		INSERT INTO DataPipe_PROD.dbo.HEARDIAGNOSIS
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, SYSTEM_USER, GETDATE()
			FROM dbo.HEARDIAGNOSIS
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARITEM'
		INSERT INTO DataPipe_PROD.dbo.HEARITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.HEARITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARJOB'
		INSERT INTO DataPipe_PROD.dbo.HEARJOB
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, JOB_ID, VALID_START_DATE, SYSTEM_USER, GETDATE(), PCNT
			FROM dbo.HEARJOB
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARNOTE'
		INSERT INTO DataPipe_PROD.dbo.HEARNOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.HEARNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARPOSITION'
		INSERT INTO DataPipe_PROD.dbo.HEARPOSITION
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, POSITION_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, POSITION_ID, VALID_START_DATE, SYSTEM_USER, GETDATE(), PCNT
			FROM dbo.HEARPOSITION
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARTASK'
		INSERT INTO DataPipe_PROD.dbo.HEARTASK
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, TASK_ID, VALID_START_DATE, SYSTEM_USER, GETDATE(), PCNT
			FROM dbo.HEARTASK
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'HEARWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.HEARWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.HEARWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END
/*
	------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.ILOX WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'ILOX'
		INSERT INTO DataPipe_PROD.dbo.ILOX
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, M_4B_NOTE, C_4E_NOTIFY_PHYS, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.ILOX
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ILOXATTCH'
		INSERT INTO DataPipe_PROD.dbo.ILOXATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.ILOXATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ILOXDIAGNOSIS'
		INSERT INTO DataPipe_PROD.dbo.ILOXDIAGNOSIS
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME, DIAG_COMMENT)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, SYSTEM_USER, GETDATE(), DIAG_COMMENT
			FROM dbo.ILOXDIAGNOSIS
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ILOXITEM'
		INSERT INTO DataPipe_PROD.dbo.ILOXITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.ILOXITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ILOXNOTE'
		INSERT INTO DataPipe_PROD.dbo.ILOXNOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.ILOXNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'ILOXWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.ILOXWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.ILOXWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END

	------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.QUESTIONNAIRE WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'QUESTIONNAIRE'
		INSERT INTO DataPipe_PROD.dbo.QUESTIONNAIRE
				(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, INCIDENT_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROCTOR_ID, NOTE, VERSION_DATE, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0)
			SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, @DESTIN_EMPLOYEE_ID, SYSTEM_USER, GETDATE(), ESTAB_NUM, ESTAB_ID, INCIDENT_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROCTOR_ID, NOTE, VERSION_DATE, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0
			FROM dbo.QUESTIONNAIRE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'QUESASK'
		INSERT INTO DataPipe_PROD.dbo.QUESASK
				(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, ORDER_L1, ORDER_L2, ORDER_L3, ORDER_L4, ORDER_L5, ORDER_L6, MOD_USR_NAME, MOD_DATE_TIME, QUESTION_ID, ANSWER)
			SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, @DESTIN_EMPLOYEE_ID, ORDER_L1, ORDER_L2, ORDER_L3, ORDER_L4, ORDER_L5, ORDER_L6, SYSTEM_USER, GETDATE(), QUESTION_ID, ANSWER
			FROM dbo.QUESASK
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'QUESATTCH'
		INSERT INTO DataPipe_PROD.dbo.QUESATTCH
				(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, @DESTIN_EMPLOYEE_ID, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.QUESATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'QUESITEM'
		INSERT INTO DataPipe_PROD.dbo.QUESITEM
				(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, @DESTIN_EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.QUESITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	END
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.RESPFIT WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'RESPFIT'
		INSERT INTO DataPipe_PROD.dbo.RESPFIT
				(EMPLOYEE_ID, START_DATE, START_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2, QNFT_OVERALL, QLFT_OVERALL, TEST_NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, C1)
			SELECT	@DESTIN_EMPLOYEE_ID, START_DATE, START_TIME, SYSTEM_USER, GETDATE(), ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2, QNFT_OVERALL, QLFT_OVERALL, TEST_NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, C1
			FROM dbo.RESPFIT
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'RESPFITATTCH'
		INSERT INTO DataPipe_PROD.dbo.RESPFITATTCH
				(EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	@DESTIN_EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.RESPFITATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'RESPFITITEM'
		INSERT INTO DataPipe_PROD.dbo.RESPFITITEM
				(EMPLOYEE_ID, START_DATE, START_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	@DESTIN_EMPLOYEE_ID, START_DATE, START_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.RESPFITITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'RESPFITNOTE'
		INSERT INTO DataPipe_PROD.dbo.RESPFITNOTE
				(EMPLOYEE_ID, START_DATE, START_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT	@DESTIN_EMPLOYEE_ID, START_DATE, START_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.RESPFITNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'RESPFITWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.RESPFITWORKFLOW
				(EMPLOYEE_ID, START_DATE, START_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT	@DESTIN_EMPLOYEE_ID, START_DATE, START_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.RESPFITWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.SPIROMETRY WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'SPIROMETRY'
		INSERT INTO DataPipe_PROD.dbo.SPIROMETRY
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, N0)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, N0
			FROM dbo.SPIROMETRY
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPIROEFFORT'
		INSERT INTO DataPipe_PROD.dbo.SPIROEFFORT
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, EFFORT_NOTE, FVC, FEF_75_85, FEV_P5, FEF_25, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, MMEF, MVV, PIFR, MVR, PEFR, MVT, FEF_25_75, FIF_25_75, SVC)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, SYSTEM_USER, GETDATE(), EFFORT_NOTE, FVC, FEF_75_85, FEV_P5, FEF_25, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, MMEF, MVV, PIFR, MVR, PEFR, MVT, FEF_25_75, FIF_25_75, SVC
			FROM dbo.SPIROEFFORT
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPIROATTCH'
		INSERT INTO DataPipe_PROD.dbo.SPIROATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.SPIROATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPIRODIAGNOSIS'
		INSERT INTO DataPipe_PROD.dbo.SPIRODIAGNOSIS
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, SYSTEM_USER, GETDATE()
			FROM dbo.SPIRODIAGNOSIS
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPIROITEM'
		INSERT INTO DataPipe_PROD.dbo.SPIROITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.SPIROITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPIRONOTE'
		INSERT INTO DataPipe_PROD.dbo.SPIRONOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.SPIRONOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPIROWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.SPIROWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.SPIROWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPUTUMSAMPLE'
		INSERT INTO DataPipe_PROD.dbo.SPUTUMSAMPLE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, COLLECTION_SOURCE, TEST_RESULT, NOTE, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, COLLECTION_SOURCE, TEST_RESULT, NOTE, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.SPUTUMSAMPLE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPUTUMATTCH'
		INSERT INTO DataPipe_PROD.dbo.SPUTUMATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.SPUTUMATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPUTUMITEM'
		INSERT INTO DataPipe_PROD.dbo.SPUTUMITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.SPUTUMITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPUTUMNOTE'
		INSERT INTO DataPipe_PROD.dbo.SPUTUMNOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.SPUTUMNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'SPUTUMWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.SPUTUMWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.SPUTUMWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.URINESAMPLE WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'URINESAMPLE'
		INSERT INTO DataPipe_PROD.dbo.URINESAMPLE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.URINESAMPLE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'URINERESULT'
		INSERT INTO DataPipe_PROD.dbo.URINERESULT
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT, NOTE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, SYSTEM_USER, GETDATE(), TEST_RESULT, NOTE
			FROM dbo.URINERESULT
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'URINEATTCH'
		INSERT INTO DataPipe_PROD.dbo.URINEATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.URINEATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'URINEITEM'
		INSERT INTO DataPipe_PROD.dbo.URINEITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.URINEITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'URINENOTE'
		INSERT INTO DataPipe_PROD.dbo.URINENOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.URINENOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'URINEWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.URINEWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.URINEWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	IF EXISTS (SELECT 1 FROM dbo.VISION WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'VISION'
		INSERT INTO DataPipe_PROD.dbo.VISION
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.VISION
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_Vision'
		INSERT INTO DataPipe_PROD.dbo.EXM_Vision
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Near_Acuity_Abnormal_Count, Far_Acuity_Abnormal_Count, Phoria_Abnormal_Count, Peripheral_Abnormal_Count)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, SYSTEM_USER, GETDATE(), Near_Acuity_Abnormal_Count, Far_Acuity_Abnormal_Count, Phoria_Abnormal_Count, Peripheral_Abnormal_Count
			FROM dbo.EXM_Vision
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_VisionOther'
		INSERT INTO DataPipe_PROD.dbo.EXM_VisionOther
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData)
			SELECT @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, SYSTEM_USER, GETDATE(), CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData
			FROM dbo.EXM_VisionOther
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_FRAExceptionsResolution'
		INSERT INTO DataPipe_PROD.dbo.EXM_FRAExceptionsResolution
				(MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, TEST_DATE, EXCEPTION_CODE, EXCEPTION, RESOLUTION_DATE, NOTES, CREATED_BY, CREATED_BY_HOST, CREATED_DATE, DELETED, DELETED_BY, DELETED_DATE)
			SELECT SYSTEM_USER, GETDATE(), @DESTIN_EMPLOYEE_ID, TEST_DATE, EXCEPTION_CODE, EXCEPTION, RESOLUTION_DATE, NOTES, CREATED_BY, CREATED_BY_HOST, CREATED_DATE, DELETED, DELETED_BY, DELETED_DATE
			FROM dbo.EXM_FRAExceptionsResolution
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'VISNATTCH'
		INSERT INTO DataPipe_PROD.dbo.VISNATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.VISNATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'VISNDIAGNOSIS'
		INSERT INTO DataPipe_PROD.dbo.VISNDIAGNOSIS
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, SYSTEM_USER, GETDATE()
			FROM dbo.VISNDIAGNOSIS
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'VISNITEM'
		INSERT INTO DataPipe_PROD.dbo.VISNITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.VISNITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'VISNNOTE'
		INSERT INTO DataPipe_PROD.dbo.VISNNOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.VISNNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'VISNWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.VISNWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.VISNWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
	END

	IF EXISTS (SELECT 1 FROM dbo.XRAY WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		PRINT 'XRAY'
		INSERT INTO DataPipe_PROD.dbo.XRAY
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER, EVALUATION, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, SYSTEM_USER, GETDATE(), PURPOSE, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER, EVALUATION, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE
			FROM dbo.XRAY
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'XRAYATTCH'
		INSERT INTO DataPipe_PROD.dbo.XRAYATTCH
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, SYSTEM_USER, GETDATE(), FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH
			FROM dbo.XRAYATTCH
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'XRAYBODYPART'
		INSERT INTO DataPipe_PROD.dbo.XRAYBODYPART
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, BODY_PART_ID, MOD_USR_NAME, MOD_DATE_TIME)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, BODY_PART_ID, SYSTEM_USER, GETDATE()
			FROM dbo.XRAYBODYPART
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'XRAYDIAGNOSIS'
		INSERT INTO DataPipe_PROD.dbo.XRAYDIAGNOSIS
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, SYSTEM_USER, GETDATE()
			FROM dbo.XRAYDIAGNOSIS
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'XRAYITEM'
		INSERT INTO DataPipe_PROD.dbo.XRAYITEM
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, SYSTEM_USER, GETDATE(), DATA_VALUE
			FROM dbo.XRAYITEM
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'XRAYNOTE'
		INSERT INTO DataPipe_PROD.dbo.XRAYNOTE
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, SYSTEM_USER, GETDATE(), NOTE, NOTE_TYPE
			FROM dbo.XRAYNOTE
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'XRAYWORKFLOW'
		INSERT INTO DataPipe_PROD.dbo.XRAYWORKFLOW
				(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
			SELECT	@DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, SYSTEM_USER, GETDATE(), GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID
			FROM dbo.XRAYWORKFLOW
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END

	IF EXISTS (SELECT 1 FROM dbo.EXM_MedicalReviewIssues WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_MedicalReviewIssues'
		INSERT INTO DataPipe_PROD.dbo.EXM_MedicalReviewIssues
				(Employee_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type)
			SELECT	@DESTIN_EMPLOYEE_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type
			FROM dbo.EXM_MedicalReviewIssues
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 

		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_MedicalReviewFindings'
		INSERT INTO DataPipe_PROD.dbo.EXM_MedicalReviewFindings
				(Employee_ID, Test_Date, Test_Time, Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator)
			SELECT	@DESTIN_EMPLOYEE_ID, Test_Date, Test_Time, Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator
			FROM dbo.EXM_MedicalReviewFindings
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END

	IF EXISTS (SELECT 1 FROM dbo.EXM_OptionsXref WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID)
	BEGIN
		------------------------------------------------------------------------------------------------------------------------------------------------------------
		PRINT 'EXM_OptionsXref'
		INSERT INTO DataPipe_PROD.dbo.EXM_OptionsXref
				(option_type, option_id, table_ref, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
			SELECT	option_type, option_id, table_ref, @DESTIN_EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner
			FROM dbo.EXM_OptionsXref
			WHERE EMPLOYEE_ID = @SOURCE_EMPLOYEE_ID 
	END

*/
--SELECT *
--FROM dbo.PERSONNEL
--WHERE EMPLOYEE_ID = '18933460'

--exec [dbo].[up_EXM_EmployeeMove] '18256070', '100692', null, '100001', null, 'LIST'
