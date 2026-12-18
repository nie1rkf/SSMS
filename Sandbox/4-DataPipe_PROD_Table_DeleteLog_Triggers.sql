

-- =============================================
-- Author:		Randy Frain
-- Create date: 6/10/2015
-- Description:	Keep record of data changes
--				Insert current record into DataPipe_Deleted database and proper table
--				before deleting the record	
-- =============================================

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- BLOODSAMPLE and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_BLOODATTCH_DeleteLog]
	ON  dbo.BLOODATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.BLOODATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_BLOODITEM_DeleteLog]
	ON  dbo.BLOODITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.BLOODITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_BLOODNOTE_DeleteLog]
	ON  dbo.BLOODNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.BLOODNOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_BLOODRESULT_DeleteLog]
	ON  dbo.BLOODRESULT
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.BLOODRESULT
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_BLOODSAMPLE_DeleteLog]
	ON  dbo.BLOODSAMPLE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.BLOODSAMPLE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_BLOODWORKFLOW_DeleteLog]
	ON  dbo.BLOODWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.BLOODWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- CVISIT and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISATTCH_DeleteLog]
	ON  dbo.CVISATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISATTCH
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISDIAGNOSIS_DeleteLog]
	ON  dbo.CVISDIAGNOSIS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISDIAGNOSIS
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_EXM_CVisit_DeleteLog]
	ON  dbo.EXM_CVisit
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_CVisit
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Frame_Size, Body_Mass_Index, Ideal_Weight_Index, Ideal_Weight_Difference, Ideal_Weight_Difference_Percent, Systolic_Calculated, Diastolic_Calculated, BP_Calculated_Unit_ID, Pulse_Calculated, Pulse_Calculated_Unit_ID, Respiration_Calculated, Condition_Calculated, Position_Calculated
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Frame_Size, Body_Mass_Index, Ideal_Weight_Index, Ideal_Weight_Difference, Ideal_Weight_Difference_Percent, Systolic_Calculated, Diastolic_Calculated, BP_Calculated_Unit_ID, Pulse_Calculated, Pulse_Calculated_Unit_ID, Respiration_Calculated, Condition_Calculated, Position_Calculated
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISIT_DeleteLog]
	ON  dbo.CVISIT
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISIT
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, BMI, PHYSICAL_TIME, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, T0, T1, T2
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, BMI, PHYSICAL_TIME, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, T0, T1, T2
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISITEM_DeleteLog]
	ON  dbo.CVISITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISITEM
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISMEDPROB_DeleteLog]
	ON  dbo.CVISMEDPROB
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISMEDPROB
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, MOD_USR_NAME, MOD_DATE_TIME, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM, OCCUPATIONAL, FOLLOWUP_DUE_DATE, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, MOD_USR_NAME, MOD_DATE_TIME, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM, OCCUPATIONAL, FOLLOWUP_DUE_DATE, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISNOTE_DeleteLog]
	ON  dbo.CVISNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISNOTE
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISSERVICE_DeleteLog]
	ON  dbo.CVISSERVICE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISSERVICE
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ESTAB_NUM, ESTAB_ID, SERVICE_ID, MOD_USR_NAME, MOD_DATE_TIME, QUANTITY, SERVICE_TIME, PROVIDER_ID, BILLING_STATUS
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ESTAB_NUM, ESTAB_ID, SERVICE_ID, MOD_USR_NAME, MOD_DATE_TIME, QUANTITY, SERVICE_TIME, PROVIDER_ID, BILLING_STATUS
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISVITAL_DeleteLog]
	ON  dbo.CVISVITAL
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISVITAL
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVISWORKFLOW_DeleteLog]
	ON  dbo.CVISWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVISWORKFLOW
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVMPROBATTCH_DeleteLog]
	ON  dbo.CVMPROBATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVMPROBATTCH
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVMPROBITEM_DeleteLog]
	ON  dbo.CVMPROBITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVMPROBITEM
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVMPROBNOTE_DeleteLog]
	ON  dbo.CVMPROBNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVMPROBNOTE
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_CVMPROBWORKFLOW_DeleteLog]
	ON  dbo.CVMPROBWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.CVMPROBWORKFLOW
						(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ECG and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------


ALTER TRIGGER [dbo].[TGR_ECG_DeleteLog]
	ON  dbo.ECG
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ECG
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, RESPIRATOR_OK, INSTRUMENT_ID, CLINIC_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, TOBACCO_USE, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, PHYSICAL_TIME, P_DURATION, QRS, P_AXIS, VR, QT, QRS_AXIS, PR, QTC, T_AXIS, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ECGATTCH_DeleteLog]
	ON  dbo.ECGATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ECGATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ECGITEM_DeleteLog]
	ON  dbo.ECGITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ECGITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ECGNOTE_DeleteLog]
	ON  dbo.ECGNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ECGNOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ECGVITALS_DeleteLog]
	ON  dbo.ECGVITALS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ECGVITALS
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------

ALTER TRIGGER [dbo].[TGR_ECGWORKFLOW_DeleteLog]
	ON  dbo.ECGWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ECGWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- EXM_Clearance and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_Clearance_DeleteLog]
	ON  dbo.EXM_Clearance
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_Clearance
						(Employee_ID, Test_Date, Test_Time, Review_Category_ID, Mod_Usr_Name, Mod_Date_Time, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID, Batch_ID, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance, Requested_HCP_Contact_Call, Export_Flag, Export_Date, Questionnaire_ID, Office_Use_Comments, Questionnaire_Date_Time, Client_Oriented_Comments
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	Employee_ID, Test_Date, Test_Time, Review_Category_ID, Mod_Usr_Name, Mod_Date_Time, Org0_Num, Org0_ID, Org1_Num, Org1_ID, Org2_Num, Org2_ID, Org3_Num, Org3_ID, Org4_Num, Org4_ID, Org5_Num, Org5_ID, Org6_Num, Org6_ID, Org7_Num, Org7_ID, Org8_Num, Org8_ID, Org9_Num, Org9_ID, Batch_ID, Protocol_ID, Target_Minimum_Level_ID, Level_ID, Review_Responsibility, Status, Regulatory_Agency_ID, Date_Initialized, Date_Completed, Issue_Display_Format, Expired, Ignore_As_Effective_Clearance, Requested_HCP_Contact_Call, Export_Flag, Export_Date, Questionnaire_ID, Office_Use_Comments, Questionnaire_Date_Time, Client_Oriented_Comments
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- EXM_MedicalReview*, EXM_OptionsXref, EXM_QCRulesLastRun, EXM_ResultAbnormalStatus, EXM_VendorTestRef, ExmSchd_Personnel, ExmSchd_PersonnelRequiredExams
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_MedicalReviewFindings_DeleteLog]
	ON  dbo.EXM_MedicalReviewFindings
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_MedicalReviewFindings
						(Finding_ID, Employee_ID, Test_Date, Test_Time, Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	Finding_ID, Employee_ID, Test_Date, Test_Time, Review_Category_ID, Review_Issue_ID, Reviewer_Name, Review_Date, Reviewer_Role, Review_Action, Review_Status, ReviewComments, Clearance_Effective_Level_Flag, Clearance_Not_Reached, Date_Created, Name_Creator
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_MedicalReviewIssues_DeleteLog]
	ON  dbo.EXM_MedicalReviewIssues
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_MedicalReviewIssues
						(Issue_ID, Employee_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	Issue_ID, Employee_ID, Test_Date, Test_Time, Review_Category_ID, Type_ID, Level_ID, Clearance_Issue_Result_Name, Clearance_Issue_Result, Clearance_Print_Flag, Clearance_Effective_Level_Flag, Hearing_Ears_Affected, Date_Created, Name_Creator, Clearance_Rule_Type
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_OptionsXref_DeleteLog]
	ON  dbo.EXM_OptionsXref
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_OptionsXref
						(optionxref_id, option_type, option_id, table_ref, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, date_start, date_stop, owner
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	optionxref_id, option_type, option_id, table_ref, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, date_start, date_stop, owner
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_QCRulesLastRun_DeleteLog]
	ON  dbo.EXM_QCRulesLastRun
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_QCRulesLastRun
						(Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors, Mail_Date
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	Employee_ID, Event_ID, Table_Ref, Batch_ID, Rules_Date, Errors, Mail_Date
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_ResultAbnormalStatus_DeleteLog]
	ON  dbo.EXM_ResultAbnormalStatus
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_ResultAbnormalStatus
						(Abnormal_ID, Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	Abnormal_ID, Table_Ref, Employee_ID, Test_Date, Test_Time, Column_Ref, Other_Key3, Other_Key4, StatusDescription, created, created_by, MOD_DATE_TIME, MOD_USR_NAME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_VendorTestRef_DeleteLog]
	ON  dbo.EXM_VendorTestRef
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_VendorTestRef
						(VendorTestRef_ID, TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	VendorTestRef_ID, TestRecordType_ID, EMPLOYEE_ID, RECORD_DATE, RECORD_TIME, Vendor_ID, RefType_ID, REF_STR, MOD_DATE_TIME, MOD_USR_NAME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ExmSchd_Personnel_DeleteLog]
	ON  dbo.ExmSchd_Personnel
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ExmSchd_Personnel
						(ScheduleId, Employee_id, Workorder_No, ScheduledDate, ExamType, Status, CreateDate, CreatedBy, ModifiedDate, ModifiedBy
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ScheduleId, Employee_id, Workorder_No, ScheduledDate, ExamType, Status, CreateDate, CreatedBy, ModifiedDate, ModifiedBy
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ExmSchd_PersonnelRequiredExams_DeleteLog]
	ON  dbo.ExmSchd_PersonnelRequiredExams
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ExmSchd_PersonnelRequiredExams
						(Employee_id, ExamType
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	Employee_id, ExamType
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- EXMPGM tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXMPGM_Exam_Cycle_DeleteLog]
	ON  dbo.EXMPGM_Exam_Cycle
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXMPGM_Exam_Cycle
						(ID, Definition_Type, Org2_ID, Org9_ID, Group_ID, EMPLOYEE_ID, TEST_ID, Years, Months, Days, DefaultScheduleWindowDays, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ID, Definition_Type, Org2_ID, Org9_ID, Group_ID, EMPLOYEE_ID, TEST_ID, Years, Months, Days, DefaultScheduleWindowDays, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXMPGM_Pers_PersonnelGroup_DeleteLog]
	ON  dbo.EXMPGM_Pers_PersonnelGroup
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXMPGM_Pers_PersonnelGroup
						(ID, EMPLOYEE_ID, GROUP_ID, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ID, EMPLOYEE_ID, GROUP_ID, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXMPGM_Required_Exam_DeleteLog]
	ON  dbo.EXMPGM_Required_Exam
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXMPGM_Required_Exam
						(ID, Definition_Type, org2_id, org9_id, GROUP_ID, EMPLOYEE_ID, Requirement_Type, Requirement_ID, Exclusive, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ID, Definition_Type, org2_id, org9_id, GROUP_ID, EMPLOYEE_ID, Requirement_Type, Requirement_ID, Exclusive, Start_Date, End_Date, Date_Created, Created_By, Deleted, Deleted_Date, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- HEARING and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARATTCH_DeleteLog]
	ON  dbo.HEARATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARDIAGNOSIS_DeleteLog]
	ON  dbo.HEARDIAGNOSIS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARDIAGNOSIS
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_Hearing_DeleteLog]
	ON  dbo.EXM_Hearing
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_Hearing
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, Test_Year, Test_Reason, Age, Left_Mid_Range_Avg, Left_Mid_Range_Avg_Age_Corr, Left_10dB_Change, Left_10dB_Change_Age_Corr, Left_25dB_Change, Left_25dB_Change_Age_Corr, Left_10dB_Shift, Left_10dB_Shift_Age_Corr, Left_25dB_Shift, Left_25dB_Shift_Age_Corr, Left_10dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline, Left_25dB_Baseline_Age_Corr, Left_Impairment, Left_Baseline_Eligible, Right_Mid_Range_Avg, Right_Mid_Range_Avg_Age_Corr, Right_10dB_Change, Right_10dB_Change_Age_Corr, Right_25dB_Change, Right_25dB_Change_Age_Corr, Right_10dB_Shift, Right_10dB_Shift_Age_Corr, Right_25dB_Shift, Right_25dB_Shift_Age_Corr, Right_10dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline, Right_25dB_Baseline_Age_Corr, Right_Impairment, Right_Baseline_Eligible, Binaural_Impairment, Impairment_Formula, Profile_State, Profile_State_Revision_Date, Left_10dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date, Left_25dB_BL_Revision_Date_Age_Corr, Left_10dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name, Left_25dB_BL_Revision_Name_Age_Corr, Left_10dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason_Age_Corr, Right_10dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date, Right_25dB_BL_Revision_Date_Age_Corr, Right_10dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name, Right_25dB_BL_Revision_Name_Age_Corr, Right_10dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason_Age_Corr, Left_STS, Left_STS_Change, Left_STS_Shift, Left_STS_Baseline, Left_STS_Revision_Date, Left_STS_Revision_Name, Left_STS_Revision_Reason, Right_STS, Right_STS_Change, Right_STS_Shift, Right_STS_Baseline, Right_STS_Revision_Date, Right_STS_Revision_Name, Right_STS_Revision_Reason, Left_PR, Left_PR_Change, Left_PR_Shift, Left_PR_Baseline, Left_PR_Revision_Date, Left_PR_Revision_Name, Left_PR_Revision_Reason, Right_PR, Right_PR_Change, Right_PR_Shift, Right_PR_Baseline, Right_PR_Revision_Date, Right_PR_Revision_Name, Right_PR_Revision_Reason, Age_Correction_Applied, Age_Correction_Factor, Date_Created, Date_Work_Relatedness_Evaluation_Received, Left_10dB_Age_Correction_Factor, Left_25dB_Age_Correction_Factor, Right_10dB_Age_Correction_Factor, Right_25dB_Age_Correction_Factor, Baseline_Revision_Notes, Left_10dB_BL_DateTime, Left_25dB_BL_DateTime, Right_10dB_BL_DateTime, Right_25dB_BL_DateTime
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, Test_Year, Test_Reason, Age, Left_Mid_Range_Avg, Left_Mid_Range_Avg_Age_Corr, Left_10dB_Change, Left_10dB_Change_Age_Corr, Left_25dB_Change, Left_25dB_Change_Age_Corr, Left_10dB_Shift, Left_10dB_Shift_Age_Corr, Left_25dB_Shift, Left_25dB_Shift_Age_Corr, Left_10dB_Baseline, Left_10dB_Baseline_Age_Corr, Left_25dB_Baseline, Left_25dB_Baseline_Age_Corr, Left_Impairment, Left_Baseline_Eligible, Right_Mid_Range_Avg, Right_Mid_Range_Avg_Age_Corr, Right_10dB_Change, Right_10dB_Change_Age_Corr, Right_25dB_Change, Right_25dB_Change_Age_Corr, Right_10dB_Shift, Right_10dB_Shift_Age_Corr, Right_25dB_Shift, Right_25dB_Shift_Age_Corr, Right_10dB_Baseline, Right_10dB_Baseline_Age_Corr, Right_25dB_Baseline, Right_25dB_Baseline_Age_Corr, Right_Impairment, Right_Baseline_Eligible, Binaural_Impairment, Impairment_Formula, Profile_State, Profile_State_Revision_Date, Left_10dB_BL_Revision_Date, Left_10dB_BL_Revision_Date_Age_Corr, Left_25dB_BL_Revision_Date, Left_25dB_BL_Revision_Date_Age_Corr, Left_10dB_BL_Revision_Name, Left_10dB_BL_Revision_Name_Age_Corr, Left_25dB_BL_Revision_Name, Left_25dB_BL_Revision_Name_Age_Corr, Left_10dB_BL_Revision_Reason, Left_10dB_BL_Revision_Reason_Age_Corr, Left_25dB_BL_Revision_Reason, Left_25dB_BL_Revision_Reason_Age_Corr, Right_10dB_BL_Revision_Date, Right_10dB_BL_Revision_Date_Age_Corr, Right_25dB_BL_Revision_Date, Right_25dB_BL_Revision_Date_Age_Corr, Right_10dB_BL_Revision_Name, Right_10dB_BL_Revision_Name_Age_Corr, Right_25dB_BL_Revision_Name, Right_25dB_BL_Revision_Name_Age_Corr, Right_10dB_BL_Revision_Reason, Right_10dB_BL_Revision_Reason_Age_Corr, Right_25dB_BL_Revision_Reason, Right_25dB_BL_Revision_Reason_Age_Corr, Left_STS, Left_STS_Change, Left_STS_Shift, Left_STS_Baseline, Left_STS_Revision_Date, Left_STS_Revision_Name, Left_STS_Revision_Reason, Right_STS, Right_STS_Change, Right_STS_Shift, Right_STS_Baseline, Right_STS_Revision_Date, Right_STS_Revision_Name, Right_STS_Revision_Reason, Left_PR, Left_PR_Change, Left_PR_Shift, Left_PR_Baseline, Left_PR_Revision_Date, Left_PR_Revision_Name, Left_PR_Revision_Reason, Right_PR, Right_PR_Change, Right_PR_Shift, Right_PR_Baseline, Right_PR_Revision_Date, Right_PR_Revision_Name, Right_PR_Revision_Reason, Age_Correction_Applied, Age_Correction_Factor, Date_Created, Date_Work_Relatedness_Evaluation_Received, Left_10dB_Age_Correction_Factor, Left_25dB_Age_Correction_Factor, Right_10dB_Age_Correction_Factor, Right_25dB_Age_Correction_Factor, Baseline_Revision_Notes, Left_10dB_BL_DateTime, Left_25dB_BL_DateTime, Right_10dB_BL_DateTime, Right_25dB_BL_DateTime
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_Hearing_Test_ID_DeleteLog]
	ON  dbo.EXM_Hearing_Test_ID
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_Hearing_Test_ID
						(id, Employee_id, Record_Date, Record_Time
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	id, Employee_id, Record_Date, Record_Time
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_HearingBaselineRevisionHistory_DeleteLog]
	ON  dbo.EXM_HearingBaselineRevisionHistory
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_HearingBaselineRevisionHistory
						(ID, Employee_ID, Test_Date, Test_Time, Change_Scope, Baseline_Type, Ear_Affected, Decibal_Scope, Age_Corrected, Date_Time_Changed
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ID, Employee_ID, Test_Date, Test_Time, Change_Scope, Baseline_Type, Ear_Affected, Decibal_Scope, Age_Corrected, Date_Time_Changed
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARING_DeleteLog]
	ON  dbo.HEARING
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARING
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, T0, T1, D1
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, LEFT_250HZ, LEFT_500HZ, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, T0, T1, D1
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARITEM_DeleteLog]
	ON  dbo.HEARITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARJOB_DeleteLog]
	ON  dbo.HEARJOB
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARJOB
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, JOB_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARNOTE_DeleteLog]
	ON  dbo.HEARNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARNOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARPOSITION_DeleteLog]
	ON  dbo.HEARPOSITION
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARPOSITION
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, POSITION_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, POSITION_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARTASK_DeleteLog]
	ON  dbo.HEARTASK
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARTASK
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, TASK_ID, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, PCNT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_HEARWORKFLOW_DeleteLog]
	ON  dbo.HEARWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.HEARWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ILOX and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ILOX_DeleteLog]
	ON  dbo.ILOX
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ILOX
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, C_4E_NOTIFY_PHYS, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, INSTRUMENT_ID, FILM_NEG_YES, FILM_NEG_NO_1, FILM_NEG_NO_2, READING_A, READING_B, READING_P, FILM_QUAL_1, FILM_QUAL_2, FILM_QUAL_3, FILM_QUAL_UR, FILM_QUAL_OVEREXP, FILM_QUAL_IMPROP_POS, FILM_QUAL_UNDINFLATE, FILM_QUAL_UNDEREXP, FILM_QUAL_PCONTRAST, FILM_QUAL_MOTTLE, FILM_QUAL_ARTIFACTS, FILM_QUAL_PPROCESS, FILM_QUAL_OTHER, C_2A_PARE_ABNORMAL, C_2B_PRI_P, C_2B_PRI_Q, C_2B_PRI_R, C_2B_PRI_S, C_2B_PRI_T, C_2B_PRI_U, C_2B_SEC_P, C_2B_SEC_Q, C_2B_SEC_R, C_2B_SEC_S, C_2B_SEC_T, C_2B_SEC_U, C_2B_ZONER_UP, C_2B_ZONER_MID, C_2B_ZONER_LO, C_2B_ZONEL_UP, C_2B_ZONEL_MID, C_2B_ZONEL_LO, C_2B_PROF_0N, C_2B_PROF_00, C_2B_PROF_01, C_2B_PROF_10, C_2B_PROF_11, C_2B_PROF_12, C_2B_PROF_21, C_2B_PROF_22, C_2B_PROF_23, C_2B_PROF_32, C_2B_PROF_33, C_2B_PROF_3P, C_2C_O, C_2C_A, C_2C_B, C_2C_C, C_3A_PLEURAL_ABNORMAL, C_3B_SITE_INPRO_O, C_3B_SITE_INPRO_R, C_3B_SITE_INPRO_L, C_3B_SITE_FACE_O, C_3B_SITE_FACE_R, C_3B_SITE_FACE_L, C_3B_SITE_DIAPH_O, C_3B_SITE_DIAPH_R, C_3B_SITE_DIAPH_L, C_3B_SITE_OTHER_O, C_3B_SITE_OTHER_R, C_3B_SITE_OTHER_L, C_3B_CALC_INPRO_O, C_3B_CALC_INPRO_R, C_3B_CALC_INPRO_L, C_3B_CALC_FACE_O, C_3B_CALC_FACE_R, C_3B_CALC_FACE_L, C_3B_CALC_DIAPH_O, C_3B_CALC_DIAPH_R, C_3B_CALC_DIAPH_L, C_3B_CALC_OTHER_O, C_3B_CALC_OTHER_R, C_3B_CALC_OTHER_L, C_3B_EXT_R_O, C_3B_EXT_R_1, C_3B_EXT_R_2, C_3B_EXT_R_3, C_3B_EXT_L_O, C_3B_EXT_L_1, C_3B_EXT_L_2, C_3B_EXT_L_3, C_3B_WIDTH_R_O, C_3B_WIDTH_R_A, C_3B_WIDTH_R_B, C_3B_WIDTH_R_C, C_3B_WIDTH_L_O, C_3B_WIDTH_L_A, C_3B_WIDTH_L_B, C_3B_WIDTH_L_C, C_3C_R, C_3C_L, C_3C_NO, C_3D_SITE_INPRO_O, C_3D_SITE_INPRO_R, C_3D_SITE_INPRO_L, C_3D_SITE_FACE_O, C_3D_SITE_FACE_R, C_3D_SITE_FACE_L, C_3D_CALC_INPRO_O, C_3D_CALC_INPRO_R, C_3D_CALC_INPRO_L, C_3D_CALC_FACE_O, C_3D_CALC_FACE_R, C_3D_CALC_FACE_L, C_3D_EXT_R_O, C_3D_EXT_R_1, C_3D_EXT_R_2, C_3D_EXT_R_3, C_3D_EXT_L_O, C_3D_EXT_L_1, C_3D_EXT_L_2, C_3D_EXT_L_3, C_3D_WIDTH_R_O, C_3D_WIDTH_R_A, C_3D_WIDTH_R_B, C_3D_WIDTH_R_C, C_3D_WIDTH_L_O, C_3D_WIDTH_L_A, C_3D_WIDTH_L_B, C_3D_WIDTH_L_C, C_4A_OTHER_ABNORMS, C_4B_AA, C_4B_AT, C_4B_AX, C_4B_BU, C_4B_CA, C_4B_CG, C_4B_CN, C_4B_CO, C_4B_CP, C_4B_CV, C_4B_DI, C_4B_EF, C_4B_EM, C_4B_ES, C_4B_FR, C_4B_HI, C_4B_HO, C_4B_ID, C_4B_IH, C_4B_KL, C_4B_ME, C_4B_PA, C_4B_PB, C_4B_PI, C_4B_PX, C_4B_RA, C_4B_RP, C_4B_TB, C_4B_OD, C_4E_NOTIFY_PHYS, NOTIFIED_DATE, READER_EMPLOYEE_ID, READER_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ILOXATTCH_DeleteLog]
	ON  dbo.ILOXATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ILOXATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ILOXDIAGNOSIS_DeleteLog]
	ON  dbo.ILOXDIAGNOSIS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ILOXDIAGNOSIS
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME, DIAG_COMMENT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME, DIAG_COMMENT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ILOXITEM_DeleteLog]
	ON  dbo.ILOXITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ILOXITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ILOXNOTE_DeleteLog]
	ON  dbo.ILOXNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ILOXNOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ILOXWORKFLOW_DeleteLog]
	ON  dbo.ILOXWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ILOXWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- IMMUNIZATION and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_IMMUNIZATION_DeleteLog]
	ON  dbo.IMMUNIZATION
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.IMMUNIZATION
						(IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SEQUENCE_NUMBER, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, LOT_IDENTIFIER, TITER, SEROLOGY_DATE, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SEQUENCE_NUMBER, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, LOT_IDENTIFIER, TITER, SEROLOGY_DATE, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_IMUNATTCH_DeleteLog]
	ON  dbo.IMUNATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.IMUNATTCH
						(IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_IMUNITEM_DeleteLog]
	ON  dbo.IMUNITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.IMUNITEM
						(IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_IMUNNOTE_DeleteLog]
	ON  dbo.IMUNNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.IMUNNOTE
						(IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_IMUNWORKFLOW_DeleteLog]
	ON  dbo.IMUNWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.IMUNWORKFLOW
						(IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	IMMUNIZATION_ID, IMMUNIZATION_DATE, EMPLOYEE_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- INJURYILLNESS table
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_INJURYILLNESS_DeleteLog]
	ON  dbo.INJURYILLNESS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.INJURYILLNESS
						(REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, PRIVACY_CASE, ON_PREMISES, RECORDABLE_CASE, II_DATE, II_TIME, RECORDABLE_DATE, CASE_STATUS, STATUS_INVESTIGATE, STATUS_WC, STATUS_ACTION, STATUS_MEDICAL, STATUS_LITIGATE, STATUS_CONTROVERT, STATUS_OTHER, WC_NUMBER, INCIDENT_ESTAB_NUM, INCIDENT_ESTAB_ID, INCIDENT_ID, REGULAR_JOB_ID, REGULAR_JOB_VALID_START_DATE, REGULAR_START_DATE, REGULAR_TIME_AT_JOB, ACTUAL_JOB_ID, ACTUAL_JOB_VALID_START_DATE, TASK_ID, VALID_START_DATE, OVERTIME, START_WORK_TIME, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, EMPLOYMENT_DATE, CLASS_BASIS_ID, EMPLOYMENT_LENGTH, SEVERITY_ID, REPORT_DATE, REPORT_TIME, REPORT_EMPLOYEE_ID, REPORT_ORG0_NUM, REPORT_ORG0_ID, REPORT_ORG1_NUM, REPORT_ORG1_ID, REPORT_ORG2_NUM, REPORT_ORG2_ID, REPORT_ORG3_NUM, REPORT_ORG3_ID, REPORT_ORG4_NUM, REPORT_ORG4_ID, REPORT_ORG5_NUM, REPORT_ORG5_ID, REPORT_ORG6_NUM, REPORT_ORG6_ID, REPORT_ORG7_NUM, REPORT_ORG7_ID, REPORT_ORG8_NUM, REPORT_ORG8_ID, REPORT_ORG9_NUM, REPORT_ORG9_ID, REGULAR_ORG0_NUM, REGULAR_ORG0_ID, REGULAR_ORG1_NUM, REGULAR_ORG1_ID, REGULAR_ORG2_NUM, REGULAR_ORG2_ID, REGULAR_ORG3_NUM, REGULAR_ORG3_ID, REGULAR_ORG4_NUM, REGULAR_ORG4_ID, REGULAR_ORG5_NUM, REGULAR_ORG5_ID, REGULAR_ORG6_NUM, REGULAR_ORG6_ID, REGULAR_ORG7_NUM, REGULAR_ORG7_ID, REGULAR_ORG8_NUM, REGULAR_ORG8_ID, REGULAR_ORG9_NUM, REGULAR_ORG9_ID, ACTUAL_ORG0_NUM, ACTUAL_ORG0_ID, ACTUAL_ORG1_NUM, ACTUAL_ORG1_ID, ACTUAL_ORG2_NUM, ACTUAL_ORG2_ID, ACTUAL_ORG3_NUM, ACTUAL_ORG3_ID, ACTUAL_ORG4_NUM, ACTUAL_ORG4_ID, ACTUAL_ORG5_NUM, ACTUAL_ORG5_ID, ACTUAL_ORG6_NUM, ACTUAL_ORG6_ID, ACTUAL_ORG7_NUM, ACTUAL_ORG7_ID, ACTUAL_ORG8_NUM, ACTUAL_ORG8_ID, ACTUAL_ORG9_NUM, ACTUAL_ORG9_ID, WS_DAYS_AWAY, WS_DAYS_AWAY_TYPE, WS_DAYS_OUT, WS_DAYS_OUT_TYPE, WS_RETURN_DATE, WS_RETURN_DATE_TYPE, WS_WORK_STATUS, WS_DEATH_DATE, CASE_TYPE, ILLNESS_TYPE, INJURY_TYPE_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, PRIVACY_CASE, ON_PREMISES, RECORDABLE_CASE, II_DATE, II_TIME, RECORDABLE_DATE, CASE_STATUS, STATUS_INVESTIGATE, STATUS_WC, STATUS_ACTION, STATUS_MEDICAL, STATUS_LITIGATE, STATUS_CONTROVERT, STATUS_OTHER, WC_NUMBER, INCIDENT_ESTAB_NUM, INCIDENT_ESTAB_ID, INCIDENT_ID, REGULAR_JOB_ID, REGULAR_JOB_VALID_START_DATE, REGULAR_START_DATE, REGULAR_TIME_AT_JOB, ACTUAL_JOB_ID, ACTUAL_JOB_VALID_START_DATE, TASK_ID, VALID_START_DATE, OVERTIME, START_WORK_TIME, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, EMPLOYMENT_DATE, CLASS_BASIS_ID, EMPLOYMENT_LENGTH, SEVERITY_ID, REPORT_DATE, REPORT_TIME, REPORT_EMPLOYEE_ID, REPORT_ORG0_NUM, REPORT_ORG0_ID, REPORT_ORG1_NUM, REPORT_ORG1_ID, REPORT_ORG2_NUM, REPORT_ORG2_ID, REPORT_ORG3_NUM, REPORT_ORG3_ID, REPORT_ORG4_NUM, REPORT_ORG4_ID, REPORT_ORG5_NUM, REPORT_ORG5_ID, REPORT_ORG6_NUM, REPORT_ORG6_ID, REPORT_ORG7_NUM, REPORT_ORG7_ID, REPORT_ORG8_NUM, REPORT_ORG8_ID, REPORT_ORG9_NUM, REPORT_ORG9_ID, REGULAR_ORG0_NUM, REGULAR_ORG0_ID, REGULAR_ORG1_NUM, REGULAR_ORG1_ID, REGULAR_ORG2_NUM, REGULAR_ORG2_ID, REGULAR_ORG3_NUM, REGULAR_ORG3_ID, REGULAR_ORG4_NUM, REGULAR_ORG4_ID, REGULAR_ORG5_NUM, REGULAR_ORG5_ID, REGULAR_ORG6_NUM, REGULAR_ORG6_ID, REGULAR_ORG7_NUM, REGULAR_ORG7_ID, REGULAR_ORG8_NUM, REGULAR_ORG8_ID, REGULAR_ORG9_NUM, REGULAR_ORG9_ID, ACTUAL_ORG0_NUM, ACTUAL_ORG0_ID, ACTUAL_ORG1_NUM, ACTUAL_ORG1_ID, ACTUAL_ORG2_NUM, ACTUAL_ORG2_ID, ACTUAL_ORG3_NUM, ACTUAL_ORG3_ID, ACTUAL_ORG4_NUM, ACTUAL_ORG4_ID, ACTUAL_ORG5_NUM, ACTUAL_ORG5_ID, ACTUAL_ORG6_NUM, ACTUAL_ORG6_ID, ACTUAL_ORG7_NUM, ACTUAL_ORG7_ID, ACTUAL_ORG8_NUM, ACTUAL_ORG8_ID, ACTUAL_ORG9_NUM, ACTUAL_ORG9_ID,WS_DAYS_AWAY, WS_DAYS_AWAY_TYPE, WS_DAYS_OUT, WS_DAYS_OUT_TYPE, WS_RETURN_DATE, WS_RETURN_DATE_TYPE, WS_WORK_STATUS, WS_DEATH_DATE, CASE_TYPE, ILLNESS_TYPE, INJURY_TYPE_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- INSTRCOGPERSON table
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_INSTRCOGPERSON_DeleteLog]
	ON  dbo.INSTRCOGPERSON
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.INSTRCOGPERSON
						(INSTRUMENT_ID, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, MATTER_ROLE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	INSTRUMENT_ID, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, MATTER_ROLE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- NOISEEXP and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_NOISEEXP_DeleteLog]
	ON  dbo.NOISEEXP
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.NOISEEXP
						(EMPLOYEE_ID, START_DATE, START_TIME, MOD_USR_NAME, MOD_DATE_TIME, END_DATE, END_TIME, TWA_TIME, UNEXP_TIME, SHIFT_TIME, UNEXP_SHIFT_TIME, LOCATION, PPE_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ACTUAL_JOB_ID, ACTUAL_JOB_VALID_START_DATE, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, OVERTIME, SHIFT_START_TIME, TASK_ID, TASK_VALID_START_DATE, INCIDENT_ESTAB_NUM, INCIDENT_ESTAB_ID, INCIDENT_ID, INSTRUMENT_ID, INVESTIGATOR_ID, FILTER_TYPE, TIME_CONSTANT, RMS_LEVEL, RMS_COUNT, RMS_DURATION, PEAK_LEVEL, PEAK_COUNT, PEAK_DURATION, TOTAL_LEQ, TOTAL_SEL, LMIN, LMIN_DATE, LMIN_TIME, LMAX, LMAX_DATE, LMAX_TIME, LPEAK, LPEAK_DATE, LPEAK_TIME, CRITERION_1, THRESHOLD_1, EXCH_RATE_1, LEQ_1, TWA_1, DOSE_1, PROJ_DOSE_1, CRITERION_2, THRESHOLD_2, EXCH_RATE_2, LEQ_2, TWA_2, DOSE_2, PROJ_DOSE_2, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, MOD_USR_NAME, MOD_DATE_TIME, END_DATE, END_TIME, TWA_TIME, UNEXP_TIME, SHIFT_TIME, UNEXP_SHIFT_TIME, LOCATION, PPE_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ACTUAL_JOB_ID, ACTUAL_JOB_VALID_START_DATE, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, OVERTIME, SHIFT_START_TIME, TASK_ID, TASK_VALID_START_DATE, INCIDENT_ESTAB_NUM, INCIDENT_ESTAB_ID, INCIDENT_ID, INSTRUMENT_ID, INVESTIGATOR_ID, FILTER_TYPE, TIME_CONSTANT, RMS_LEVEL, RMS_COUNT, RMS_DURATION, PEAK_LEVEL, PEAK_COUNT, PEAK_DURATION, TOTAL_LEQ, TOTAL_SEL, LMIN, LMIN_DATE, LMIN_TIME, LMAX, LMAX_DATE, LMAX_TIME, LPEAK, LPEAK_DATE, LPEAK_TIME, CRITERION_1, THRESHOLD_1, EXCH_RATE_1, LEQ_1, TWA_1, DOSE_1, PROJ_DOSE_1, CRITERION_2, THRESHOLD_2, EXCH_RATE_2, LEQ_2, TWA_2, DOSE_2, PROJ_DOSE_2, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_NOISEMEAS_DeleteLog]
	ON  dbo.NOISEMEAS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.NOISEMEAS
						(TEST_DATE, TEST_TIME, ORG_ID_REFERENCE, MOD_USR_NAME, MOD_DATE_TIME, LOCATION_ORG0_NUM, LOCATION_ORG0_ID, LOCATION_ORG1_NUM, LOCATION_ORG1_ID, LOCATION_ORG2_NUM, LOCATION_ORG2_ID, LOCATION_ORG3_NUM, LOCATION_ORG3_ID, LOCATION_ORG4_NUM, LOCATION_ORG4_ID, LOCATION_ORG5_NUM, LOCATION_ORG5_ID, LOCATION_ORG6_NUM, LOCATION_ORG6_ID, LOCATION_ORG7_NUM, LOCATION_ORG7_ID, LOCATION_ORG8_NUM, LOCATION_ORG8_ID, LOCATION_ORG9_NUM, LOCATION_ORG9_ID, EMPLOYEE_ID, X_COORDINATE, Y_COORDINATE, Z_COORDINATE, INSTRUMENT_ID, SAMPLE_BY_EMPLOYEE_ID, CALIBRATED, POSITION_ID, VALID_START_DATE, JOB_ID, JOB_VALID_START_DATE, TASK_ID, TASK_VALID_START_DATE, ESTAB_NUM, ESTAB_ID, SHIFT_ID, INCIDENT_ESTAB_NUM, INCIDENT_ESTAB_ID, INCIDENT_ID, PROFILE_ID, PROF_VALID_START_DATE, DURATION, DBA, DBC, DBLINEAR, TIME_CONSTANT, EXCHANGE_RATE, DUTY_CYCLE, DBPEAK, FREQ_BAND, MEASURE_LMIN, MEASURE_LEQ, MEASURE_LMAX, LMIN_BN11, LEQ_BN11, LMAX_BN11, LMIN_BN12, LEQ_BN12, LMAX_BN12, LMIN_BN13, LEQ_BN13, LMAX_BN13, LMIN_BN14, LEQ_BN14, LMAX_BN14, LMIN_BN15, LEQ_BN15, LMAX_BN15, LMIN_BN16, LEQ_BN16, LMAX_BN16, LMIN_BN17, LEQ_BN17, LMAX_BN17, LMIN_BN18, LEQ_BN18, LMAX_BN18, LMIN_BN19, LEQ_BN19, LMAX_BN19, LMIN_BN20, LEQ_BN20, LMAX_BN20, LMIN_BN21, LEQ_BN21, LMAX_BN21, LMIN_BN22, LEQ_BN22, LMAX_BN22, LMIN_BN23, LEQ_BN23, LMAX_BN23, LMIN_BN24, LEQ_BN24, LMAX_BN24, LMIN_BN25, LEQ_BN25, LMAX_BN25, LMIN_BN26, LEQ_BN26, LMAX_BN26, LMIN_BN27, LEQ_BN27, LMAX_BN27, LMIN_BN28, LEQ_BN28, LMAX_BN28, LMIN_BN29, LEQ_BN29, LMAX_BN29, LMIN_BN30, LEQ_BN30, LMAX_BN30, LMIN_BN31, LEQ_BN31, LMAX_BN31, LMIN_BN32, LEQ_BN32, LMAX_BN32, LMIN_BN33, LEQ_BN33, LMAX_BN33, LMIN_BN34, LEQ_BN34, LMAX_BN34, LMIN_BN35, LEQ_BN35, LMAX_BN35, LMIN_BN36, LEQ_BN36, LMAX_BN36, LMIN_BN37, LEQ_BN37, LMAX_BN37, LMIN_BN38, LEQ_BN38, LMAX_BN38, LMIN_BN39, LEQ_BN39, LMAX_BN39, LMIN_BN40, LEQ_BN40, LMAX_BN40, LMIN_BN41, LEQ_BN41, LMAX_BN41, LMIN_BN42, LEQ_BN42, LMAX_BN42, LMIN_BN43, LEQ_BN43, LMAX_BN43, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	TEST_DATE, TEST_TIME, ORG_ID_REFERENCE, MOD_USR_NAME, MOD_DATE_TIME, LOCATION_ORG0_NUM, LOCATION_ORG0_ID, LOCATION_ORG1_NUM, LOCATION_ORG1_ID, LOCATION_ORG2_NUM, LOCATION_ORG2_ID, LOCATION_ORG3_NUM, LOCATION_ORG3_ID, LOCATION_ORG4_NUM, LOCATION_ORG4_ID, LOCATION_ORG5_NUM, LOCATION_ORG5_ID, LOCATION_ORG6_NUM, LOCATION_ORG6_ID, LOCATION_ORG7_NUM, LOCATION_ORG7_ID, LOCATION_ORG8_NUM, LOCATION_ORG8_ID, LOCATION_ORG9_NUM, LOCATION_ORG9_ID, EMPLOYEE_ID, X_COORDINATE, Y_COORDINATE, Z_COORDINATE, INSTRUMENT_ID, SAMPLE_BY_EMPLOYEE_ID, CALIBRATED, POSITION_ID, VALID_START_DATE, JOB_ID, JOB_VALID_START_DATE, TASK_ID, TASK_VALID_START_DATE, ESTAB_NUM, ESTAB_ID, SHIFT_ID, INCIDENT_ESTAB_NUM, INCIDENT_ESTAB_ID, INCIDENT_ID, PROFILE_ID, PROF_VALID_START_DATE, DURATION, DBA, DBC, DBLINEAR, TIME_CONSTANT, EXCHANGE_RATE, DUTY_CYCLE, DBPEAK, FREQ_BAND, MEASURE_LMIN, MEASURE_LEQ, MEASURE_LMAX, LMIN_BN11, LEQ_BN11, LMAX_BN11, LMIN_BN12, LEQ_BN12, LMAX_BN12, LMIN_BN13, LEQ_BN13, LMAX_BN13, LMIN_BN14, LEQ_BN14, LMAX_BN14, LMIN_BN15, LEQ_BN15, LMAX_BN15, LMIN_BN16, LEQ_BN16, LMAX_BN16, LMIN_BN17, LEQ_BN17, LMAX_BN17, LMIN_BN18, LEQ_BN18, LMAX_BN18, LMIN_BN19, LEQ_BN19, LMAX_BN19, LMIN_BN20, LEQ_BN20, LMAX_BN20, LMIN_BN21, LEQ_BN21, LMAX_BN21, LMIN_BN22, LEQ_BN22, LMAX_BN22, LMIN_BN23, LEQ_BN23, LMAX_BN23, LMIN_BN24, LEQ_BN24, LMAX_BN24, LMIN_BN25, LEQ_BN25, LMAX_BN25, LMIN_BN26, LEQ_BN26, LMAX_BN26, LMIN_BN27, LEQ_BN27, LMAX_BN27, LMIN_BN28, LEQ_BN28, LMAX_BN28, LMIN_BN29, LEQ_BN29, LMAX_BN29, LMIN_BN30, LEQ_BN30, LMAX_BN30, LMIN_BN31, LEQ_BN31, LMAX_BN31, LMIN_BN32, LEQ_BN32, LMAX_BN32, LMIN_BN33, LEQ_BN33, LMAX_BN33, LMIN_BN34, LEQ_BN34, LMAX_BN34, LMIN_BN35, LEQ_BN35, LMAX_BN35, LMIN_BN36, LEQ_BN36, LMAX_BN36, LMIN_BN37, LEQ_BN37, LMAX_BN37, LMIN_BN38, LEQ_BN38, LMAX_BN38, LMIN_BN39, LEQ_BN39, LMAX_BN39, LMIN_BN40, LEQ_BN40, LMAX_BN40, LMIN_BN41, LEQ_BN41, LMAX_BN41, LMIN_BN42, LEQ_BN42, LMAX_BN42, LMIN_BN43, LEQ_BN43, LMAX_BN43, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_NOIXATTCH_DeleteLog]
	ON  dbo.NOIXATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.NOIXATTCH
						(EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_NOIXITEM_DeleteLog]
	ON  dbo.NOIXITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.NOIXITEM
						(EMPLOYEE_ID, START_DATE, START_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_NOIXNOTE_DeleteLog]
	ON  dbo.NOIXNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.NOIXNOTE
						(EMPLOYEE_ID, START_DATE, START_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_NOIXWORKFLOW_DeleteLog]
	ON  dbo.NOIXWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.NOIXWORKFLOW
						(EMPLOYEE_ID, START_DATE, START_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- ORGCONTACT and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ORGCONTACT_DeleteLog]
	ON  dbo.ORGCONTACT
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ORGCONTACT
						(ORG_INFO_ID, EMPLOYEE_ID, CATEGORY, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ORG_INFO_ID, EMPLOYEE_ID, CATEGORY, VALID_START_DATE, MOD_USR_NAME, MOD_DATE_TIME, VALID_END_DATE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_ORGINFOCOGPERSON_DeleteLog]
	ON  dbo.ORGINFOCOGPERSON
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.ORGINFOCOGPERSON
						(ORG_INFO_ID, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, MATTER_ROLE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ORG_INFO_ID, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, MATTER_ROLE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- PERS and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSATTCH_DeleteLog]
	ON  dbo.PERSATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSATTCH
						(EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSITEM_DeleteLog]
	ON  dbo.PERSITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSITEM
						(EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSJOB_DeleteLog]
	ON  dbo.PERSJOB
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSJOB
						(EMPLOYEE_ID, JOB_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, JOB_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSNOTE_DeleteLog]
	ON  dbo.PERSNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSNOTE
						(EMPLOYEE_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSPOSITION_DeleteLog]
	ON  dbo.PERSPOSITION
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSPOSITION
						(EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, POSITION_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSSALARY_DeleteLog]
	ON  dbo.PERSSALARY
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSSALARY
						(EMPLOYEE_ID, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, RATE, CURRENCY_ID, TITLE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, RATE, CURRENCY_ID, TITLE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSSKILL_DeleteLog]
	ON  dbo.PERSSKILL
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSSKILL
						(EMPLOYEE_ID, SKILL_ID, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, SET_GOAL
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, SKILL_ID, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, SET_GOAL
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSTASK_DeleteLog]
	ON  dbo.PERSTASK
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSTASK
						(EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TASK_ID, VALID_START_DATE, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PCNT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- PERSONNEL table
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PERSONNEL_DeleteLog]
	ON  dbo.PERSONNEL
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PERSONNEL
						(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS, SENIORITY_DATE, GRADE, TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE, SOCIAL_ID, DEPENDENTS_NUMBER, HOME_PHONE, HOME_MOBILE, HOME_EMAIL, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ORG_DATE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, FORMER_NAME, NICKNAME, WORK_ADDRESS, WORK_PHONE, WORK_FAX, WORK_MOBILE, WORK_PAGER, WORK_EMAIL, SUPERVISOR_ID, ESTAB_NUM, ESTAB_ID, EMPLOYMENT_STATUS, SENIORITY_DATE, GRADE, TITLE, WORK_FREQUENCY, FIRST_START_DATE, CURRENT_START_DATE, LAST_WORKED_DATE, CONTRACTOR_ID, EMPLOYEE_TYPE, PAY_BASIS, SHIFT_ESTAB_NUM, SHIFT_ESTAB_ID, SHIFT_ID, GENDER, MARITAL_STATUS, RACE, HOME_ADDRESS, HOME_CITY, HOME_COUNTY_PARISH, HOME_STATE_PROV, HOME_ZIP_PC, HOME_COUNTRY, CITIZENSHIP, BIRTH_DATE, SOCIAL_ID, DEPENDENTS_NUMBER, HOME_PHONE, HOME_MOBILE, HOME_EMAIL, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, ORG_DATE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- PPE and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PPEUSE_DeleteLog]
	ON  dbo.PPEUSE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PPEUSE
						(EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PPEUSEATTACH_DeleteLog]
	ON  dbo.PPEUSEATTACH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PPEUSEATTACH
						(EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PPEUSEISSUED_DeleteLog]
	ON  dbo.PPEUSEISSUED
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PPEUSEISSUED
						(EMPLOYEE_ID, PPE_ID, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PROVIDER_ID, SERIAL_NUMBER, ITEM_SIZE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, PPE_ID, FROM_DATE, MOD_USR_NAME, MOD_DATE_TIME, TO_DATE, PROVIDER_ID, SERIAL_NUMBER, ITEM_SIZE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PPEUSEITEM_DeleteLog]
	ON  dbo.PPEUSEITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PPEUSEITEM
						(EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PPEUSENOTE_DeleteLog]
	ON  dbo.PPEUSENOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PPEUSENOTE
						(EMPLOYEE_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_PPEUSEWORKFLOW_DeleteLog]
	ON  dbo.PPEUSEWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.PPEUSEWORKFLOW
						(EMPLOYEE_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- QUESTIONNAIRE and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_QUESASK_DeleteLog]
	ON  dbo.QUESASK
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.QUESASK
						(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, ORDER_L1, ORDER_L2, ORDER_L3, ORDER_L4, ORDER_L5, ORDER_L6, MOD_USR_NAME, MOD_DATE_TIME, QUESTION_ID, ANSWER
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, ORDER_L1, ORDER_L2, ORDER_L3, ORDER_L4, ORDER_L5, ORDER_L6, MOD_USR_NAME, MOD_DATE_TIME, QUESTION_ID, ANSWER
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_QUESATTCH_DeleteLog]
	ON  dbo.QUESATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.QUESATTCH
						(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_QUESITEM_DeleteLog]
	ON  dbo.QUESITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.QUESITEM
						(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_QUESTIONNAIRE_DeleteLog]
	ON  dbo.QUESTIONNAIRE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.QUESTIONNAIRE
						(QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, INCIDENT_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROCTOR_ID, VERSION_DATE, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, T0
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	QUESTIONNAIRE_ID, APPLY_DATE, APPLY_TIME, EMPLOYEE_ID, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID, INCIDENT_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROCTOR_ID, VERSION_DATE, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, T0
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- RESPFIT and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_RESPFIT_DeleteLog]
	ON  dbo.RESPFIT
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.RESPFIT
						(EMPLOYEE_ID, START_DATE, START_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2, QNFT_OVERALL, QLFT_OVERALL, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, C1
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, INSTRUMENT_ID, PROVIDER_EMPLOYEE_ID, PPE_ID, FACE_COVERAGE, CHECK_POSITIVE, TEST_TYPE, MASK_SIZE, CHECK_NEGATIVE, CARD_ISSUE_DATE, MED_EXAM_DATE, GLASSES_WORN, OVERALL_EVALUATION, SIZE_CHECK, QNFT_NORM_BREATHING1, QLFT_NORM_BREATHING1, QNFT_DEEP_BREATHING, QLFT_DEEP_BREATHING, QNFT_TURN_HEAD, QLFT_TURN_HEAD, QNFT_NOD_HEAD, QLFT_NOD_HEAD, QNFT_READING, QLFT_READING, QNFT_GRIMACE, QNFT_BENDING, QLFT_BENDING, QNFT_NORM_BREATHING2, QLFT_NORM_BREATHING2, QNFT_OVERALL, QLFT_OVERALL, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, C1
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_RESPFITATTCH_DeleteLog]
	ON  dbo.RESPFITATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.RESPFITATTCH
						(EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_RESPFITITEM_DeleteLog]
	ON  dbo.RESPFITITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.RESPFITITEM
						(EMPLOYEE_ID, START_DATE, START_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_RESPFITNOTE_DeleteLog]
	ON  dbo.RESPFITNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.RESPFITNOTE
						(EMPLOYEE_ID, START_DATE, START_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_RESPFITWORKFLOW_DeleteLog]
	ON  dbo.RESPFITWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.RESPFITWORKFLOW
						(EMPLOYEE_ID, START_DATE, START_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, START_DATE, START_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SPIROMETRY and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPIROATTCH_DeleteLog]
	ON  dbo.SPIROATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPIROATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPIRODIAGNOSIS_DeleteLog]
	ON  dbo.SPIRODIAGNOSIS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPIRODIAGNOSIS
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPIROEFFORT_DeleteLog]
	ON  dbo.SPIROEFFORT
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPIROEFFORT
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, EFFORT_NOTE, FVC, FEF_75_85, FEV_P5, FEF_25, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, MMEF, MVV, PIFR, MVR, PEFR, MVT, FEF_25_75, FIF_25_75, SVC
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, EFFORT_NOTE, FVC, FEF_75_85, FEV_P5, FEF_25, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, MMEF, MVV, PIFR, MVR, PEFR, MVT, FEF_25_75, FIF_25_75, SVC
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------

ALTER TRIGGER [dbo].[TGR_SPIROITEM_DeleteLog]
	ON  dbo.SPIROITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPIROITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPIROMETRY_DeleteLog]
	ON  dbo.SPIROMETRY
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPIROMETRY
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, N0
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, N0
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPIRONOTE_DeleteLog]
	ON  dbo.SPIRONOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPIRONOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPIROWORKFLOW_DeleteLog]
	ON  dbo.SPIROWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPIROWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- SPUTUMSAMPLE and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPUTUMATTCH_DeleteLog]
	ON  dbo.SPUTUMATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPUTUMATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPUTUMITEM_DeleteLog]
	ON  dbo.SPUTUMITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPUTUMITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPUTUMNOTE_DeleteLog]
	ON  dbo.SPUTUMNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPUTUMNOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPUTUMSAMPLE_DeleteLog]
	ON  dbo.SPUTUMSAMPLE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPUTUMSAMPLE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, COLLECTION_SOURCE, TEST_RESULT, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, COLLECTION_SOURCE, TEST_RESULT, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_SPUTUMWORKFLOW_DeleteLog]
	ON  dbo.SPUTUMWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.SPUTUMWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- URINE and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_URINEATTCH_DeleteLog]
	ON  dbo.URINEATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.URINEATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_URINEITEM_DeleteLog]
	ON  dbo.URINEITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.URINEITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_URINENOTE_DeleteLog]
	ON  dbo.URINENOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.URINENOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_URINERESULT_DeleteLog]
	ON  dbo.URINERESULT
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.URINERESULT
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_ID, MOD_USR_NAME, MOD_DATE_TIME, TEST_RESULT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_URINESAMPLE_DeleteLog]
	ON  dbo.URINESAMPLE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.URINESAMPLE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, LAB_ID, ESTAB_NUM, ESTAB_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_URINEWORKFLOW_DeleteLog]
	ON  dbo.URINEWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.URINEWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- VISION and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_VISION_DeleteLog]
	ON  dbo.VISION
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.VISION
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, VISION_STANDARD_ID, REFERRAL, RX_CHANGE, ILLUMINATION, FAR_TEST_LENSES, FAR_BINOCULAR_PASS, COLOR_NUMBER_CORRECT, COLOR_NUMBER_POSSIBLE, FAR_LEFT_ACUITY, FAR_BOTH_ACUITY, FAR_RIGHT_ACUITY, TISC_YELLOW, TISC_GREEN, DEPTH_PERCEPTION, STEREO_FLY, TISC_RED, TISC_BLUE, COLOR_PASS, FAR_VERTICAL_PHORIA, FAR_LATERAL_PHORIA, INTERMEDIATE_TEST_LENSES, INTERMEDIATE_DISTANCE, INTERMEDIATE_DISTANCE_UNIT_ID, INTERMEDIATE_LEFT_ACUITY, INTERMEDIATE_BOTH_ACUITY, INTERMEDIATE_RIGHT_ACUITY, JAEGER_UNIT_ID, NEAR_TEST_LENSES, NEAR_BINOCULAR_PASS, NEAR_LEFT_ACUITY, NEAR_BOTH_ACUITY, NEAR_RIGHT_ACUITY, JAEGER_LEFT_UNCOR, JAEGER_RIGHT_UNCOR, JAEGER_LEFT_CORR, JAEGER_RIGHT_CORR, NEAR_VERTICAL_PHORIA, NEAR_LATERAL_PHORIA, TONOMETRY_LEFT, TONOMETRY_RIGHT, RIGHT_HVF_85, RIGHT_HVF_70, RIGHT_HVF_55, RIGHT_HVF_45, LEFT_HVF_85, LEFT_HVF_70, LEFT_HVF_55, LEFT_HVF_45, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_Vision_DeleteLog]
	ON  dbo.EXM_Vision
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_Vision
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Near_Acuity_Abnormal_Count, Far_Acuity_Abnormal_Count, Phoria_Abnormal_Count, Peripheral_Abnormal_Count
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Near_Acuity_Abnormal_Count, Far_Acuity_Abnormal_Count, Phoria_Abnormal_Count, Peripheral_Abnormal_Count
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_VisionOther_DeleteLog]
	ON  dbo.EXM_VisionOther
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_VisionOther
						(ID, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	ID, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, CREATED_BY, CREATED_DATE_TIME, TestEye, VisionOtherTestRef_ID, Result, TestData
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_VISNATTCH_DeleteLog]
	ON  dbo.VISNATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.VISNATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_VISNDIAGNOSIS_DeleteLog]
	ON  dbo.VISNDIAGNOSIS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.VISNDIAGNOSIS
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_VISNITEM_DeleteLog]
	ON  dbo.VISNITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.VISNITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_VISNNOTE_DeleteLog]
	ON  dbo.VISNNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.VISNNOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_VISNWORKFLOW_DeleteLog]
	ON  dbo.VISNWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.VISNWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- XRAY and related tables
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_XRAY_DeleteLog]
	ON  dbo.XRAY
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.XRAY
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, INSTRUMENT_ID, CLINIC_ID, FOLLOWUP_DUE_DATE, TECHNICIAN_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, RADIOLOGIST_EMPLOYEE_ID, RADIOLOGIST_BREADER, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_XRAYATTCH_DeleteLog]
	ON  dbo.XRAYATTCH
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.XRAYATTCH
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_XRAYBODYPART_DeleteLog]
	ON  dbo.XRAYBODYPART
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.XRAYBODYPART
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, BODY_PART_ID, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, BODY_PART_ID, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_XRAYDIAGNOSIS_DeleteLog]
	ON  dbo.XRAYDIAGNOSIS
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.XRAYDIAGNOSIS
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_XRAYITEM_DeleteLog]
	ON  dbo.XRAYITEM
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.XRAYITEM
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_XRAYNOTE_DeleteLog]
	ON  dbo.XRAYNOTE
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.XRAYNOTE
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE_TYPE
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_XRAYWORKFLOW_DeleteLog]
	ON  dbo.XRAYWORKFLOW
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.XRAYWORKFLOW
						(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, GROUP_ID
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
-- MISC
------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_INSTRACTIVITY_DeleteLog]
	ON  dbo.INSTRACTIVITY
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.INSTRACTIVITY
						(INSTRUMENT_ID, ACTIVITY_DATE, MOD_USR_NAME, MOD_DATE_TIME, RETURNED_DATE, CALIBRATED, USER_EMPLOYEE_ID, USE_DESCRIPTION, USE_COMMENT
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	INSTRUMENT_ID, ACTIVITY_DATE, MOD_USR_NAME, MOD_DATE_TIME, RETURNED_DATE, CALIBRATED, USER_EMPLOYEE_ID, USE_DESCRIPTION, USE_COMMENT
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO

------------------------------------------------------------------------------------------------------------------------------------------------------------
 
ALTER TRIGGER [dbo].[TGR_EXM_RuleLogTemplateTable_DeleteLog]
	ON  dbo.EXM_RuleLogTemplateTable
	AFTER DELETE
AS
	BEGIN
		DECLARE @Cinfo VARBINARY(128)
		SELECT @Cinfo = Context_Info()
		IF	@Cinfo = 0x446F4E6F74457865637574655472696767657273
			OR
			@Cinfo = 0x4E6F44656C6574654C6F6767696E675472696767657273
			RETURN

			SET NOCOUNT ON;

			INSERT INTO DataPipe_Deleted.dbo.EXM_RuleLogTemplateTable
						(WorkOrderNumber, BatchID, EmployeeID, TestDate, TestTime, ModuleName, ElementName, EntryType, Category, Description
						, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)

				SELECT	WorkOrderNumber, BatchID, EmployeeID, TestDate, TestTime, ModuleName, ElementName, EntryType, Category, Description
						, SYSTEM_USER, GETDATE(), HOST_NAME()
				FROM DELETED D
	END
GO


