/*
select d.EMPLOYEE_ID, d.VISIT_DATE
into #tbl_CVISIT
from DataPipe_Deleted.dbo.CVISIT d
	left outer join dbo.CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
where d.BATCH_ID in ( 	select BATCH_ID
						from DataPipe_Deleted.dbo.BATCH 
						where WO_No = '364419')
	and c.EMPLOYEE_ID is null

PRINT 'CVISIT'
INSERT INTO DataPipe_PROD.dbo.CVISIT
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, MOD_USR_NAME, MOD_DATE_TIME, RETURN_VISIT, OCC_VISIT, PURPOSE_ID, DISPOSITION_ID, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, REPORT_ESTAB_NUM, REPORT_ESTAB_ID, CASE_NUMBER, PRIMARY_PROVIDER_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, FOLLOWUP_PROVIDER_ID, TEMP_F, WEIGHT, WEIGHT_UNIT_ID, SMOKER, TEMP_C, HEIGHT, HEIGHT_UNIT_ID, BMI, PHYSICAL_TIME, ALLERGIES, MEDICATION, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, T0, T1, T2)
select d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, 'Restore_SWA', GETDATE(), d.RETURN_VISIT, d.OCC_VISIT, d.PURPOSE_ID, d.DISPOSITION_ID, d.ORG0_NUM, d.ORG0_ID, d.ORG1_NUM, d.ORG1_ID, d.ORG2_NUM, d.ORG2_ID, d.ORG3_NUM, d.ORG3_ID, d.ORG4_NUM, d.ORG4_ID, d.ORG5_NUM, d.ORG5_ID, d.ORG6_NUM, d.ORG6_ID, d.ORG7_NUM, d.ORG7_ID, d.ORG8_NUM, d.ORG8_ID, d.ORG9_NUM, d.ORG9_ID, d.REPORT_ESTAB_NUM, d.REPORT_ESTAB_ID, d.CASE_NUMBER, d.PRIMARY_PROVIDER_ID, d.FOLLOWUP_DUE_DATE, d.FOLLOWUP_DONE_DATE, d.FOLLOWUP_PROVIDER_ID, d.TEMP_F, d.WEIGHT, d.WEIGHT_UNIT_ID, d.SMOKER, d.TEMP_C, d.HEIGHT, d.HEIGHT_UNIT_ID, d.BMI, d.PHYSICAL_TIME, d.ALLERGIES, d.MEDICATION, d.WORKFLOW_ID, d.MASTER_FORM_ID, '4395707', d.DOUBLE_CHECKED, d.CHK_USR_NAME, d.CHK_DATE_TIME, d.REVIEW_USR_NAME_ID, d.REVIEW_DATE, d.REVIEW_LOCK, d.REVIEW_NOTE, d.T0, d.T1, d.T2
from DataPipe_Deleted.dbo.CVISIT d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'EXM_CVisit'
INSERT INTO DataPipe_PROD.dbo.EXM_CVisit
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, Frame_Size, Body_Mass_Index, Ideal_Weight_Index, Ideal_Weight_Difference, Ideal_Weight_Difference_Percent, Systolic_Calculated, Diastolic_Calculated, BP_Calculated_Unit_ID, Pulse_Calculated, Pulse_Calculated_Unit_ID, Respiration_Calculated, Condition_Calculated, Position_Calculated)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, '4395707', 'Restore_SWA', GETDATE(), d.Frame_Size, d.Body_Mass_Index, d.Ideal_Weight_Index, d.Ideal_Weight_Difference, d.Ideal_Weight_Difference_Percent, d.Systolic_Calculated, d.Diastolic_Calculated, d.BP_Calculated_Unit_ID, d.Pulse_Calculated, d.Pulse_Calculated_Unit_ID, d.Respiration_Calculated, d.Condition_Calculated, d.Position_Calculated
FROM DataPipe_Deleted.dbo.EXM_CVisit d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISATTCH'
INSERT INTO DataPipe_PROD.dbo.CVISATTCH
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.PAGE_ID, 'Restore_SWA', GETDATE(), d.FILE_SOURCE, d.DESCRIPTION, d.INTERNAL_ATTCH
FROM DataPipe_Deleted.dbo.CVISATTCH d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISDIAGNOSIS'
INSERT INTO DataPipe_PROD.dbo.CVISDIAGNOSIS
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.DIAGNOSIS_ID, 'Restore_SWA', GETDATE()
FROM DataPipe_Deleted.dbo.CVISDIAGNOSIS d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISITEM'
INSERT INTO DataPipe_PROD.dbo.CVISITEM
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.ITEM_ID, d.MASTER_FORM_ID, d.USER_FORM_ID, d.EFFECTIVE_DATE, 'Restore_SWA', GETDATE(), d.DATA_VALUE
FROM DataPipe_Deleted.dbo.CVISITEM d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISMEDPROB'
INSERT INTO DataPipe_PROD.dbo.CVISMEDPROB
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, MOD_USR_NAME, MOD_DATE_TIME, IS_CVISIT, IDENTIFIED_DATE, RESOLVED_DATE, LONG_TERM, OCCUPATIONAL, DESCRIPTION, SOAP_SUBJECTIVE, SOAP_OBJECTIVE, SOAP_ASSESSMENT, SOAP_PLAN, DISPOSITION, FOLLOWUP_DUE_DATE, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DONE_DATE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.PROBLEM_ID, 'Restore_SWA', GETDATE(), d.IS_CVISIT, d.IDENTIFIED_DATE, d.RESOLVED_DATE, d.LONG_TERM, d.OCCUPATIONAL, d.DESCRIPTION, d.SOAP_SUBJECTIVE, d.SOAP_OBJECTIVE, d.SOAP_ASSESSMENT, d.SOAP_PLAN, d.DISPOSITION, d.FOLLOWUP_DUE_DATE, d.PROVIDER_EMPLOYEE_ID, d.FOLLOWUP_DONE_DATE, d.WORKFLOW_ID, d.MASTER_FORM_ID, '4395707', d.DOUBLE_CHECKED, d.CHK_USR_NAME, d.CHK_DATE_TIME, d.REVIEW_USR_NAME_ID, d.REVIEW_DATE, d.REVIEW_LOCK, d.REVIEW_NOTE
FROM DataPipe_Deleted.dbo.CVISMEDPROB d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISNOTE'
INSERT INTO DataPipe_PROD.dbo.CVISNOTE
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.CREATE_DATE, d.CREATE_TIME, d.USR_NAME_ID, 'Restore_SWA', GETDATE(), d.NOTE, d.NOTE_TYPE
FROM DataPipe_Deleted.dbo.CVISNOTE d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISSERVICE'
INSERT INTO DataPipe_PROD.dbo.CVISSERVICE
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, ESTAB_NUM, ESTAB_ID, SERVICE_ID, MOD_USR_NAME, MOD_DATE_TIME, QUANTITY, SERVICE_TIME, PROVIDER_ID, BILLING_STATUS, NOTE)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.ESTAB_NUM, d.ESTAB_ID, d.SERVICE_ID, 'Restore_SWA', GETDATE(), d.QUANTITY, d.SERVICE_TIME, d.PROVIDER_ID, d.BILLING_STATUS, d.NOTE
FROM DataPipe_Deleted.dbo.CVISSERVICE d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISVITAL'
INSERT INTO DataPipe_PROD.dbo.CVISVITAL
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, VITAL_TIME, MOD_USR_NAME, MOD_DATE_TIME, PULSE, BP_LEFT_SYSTOLIC, BP_LEFT_DIASTOLIC, CONDITION, RESPIRATION, BP_RIGHT_SYSTOLIC, BP_RIGHT_DIASTOLIC, POSITION)
SELECT d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.VITAL_TIME, 'Restore_SWA', GETDATE(), d.PULSE, d.BP_LEFT_SYSTOLIC, d.BP_LEFT_DIASTOLIC, d.CONDITION, d.RESPIRATION, d.BP_RIGHT_SYSTOLIC, d.BP_RIGHT_DIASTOLIC, d.POSITION
FROM DataPipe_Deleted.dbo.CVISVITAL d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVISWORKFLOW'
INSERT INTO DataPipe_PROD.dbo.CVISWORKFLOW
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.WORKFLOW_ID, d.MASTER_FORM_ID, d.ORDER_NUM, 'Restore_SWA', GETDATE(), d.GROUP_ACTION, d.USR_NAME_ID, d.CURRENT_RECORD, d.NOTE, d.GROUP_ID
FROM DataPipe_Deleted.dbo.CVISWORKFLOW d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVMPROBATTCH'
INSERT INTO DataPipe_PROD.dbo.CVMPROBATTCH
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.PROBLEM_ID, d.PAGE_ID, 'Restore_SWA', GETDATE(), d.FILE_SOURCE, d.DESCRIPTION, d.INTERNAL_ATTCH
FROM DataPipe_Deleted.dbo.CVMPROBATTCH d
	inner join DataPipe_Deleted.dbo.CVISIT a  on a.EMPLOYEE_ID = d.EMPLOYEE_ID
											and a.VISIT_DATE = d.VISIT_DATE
	left outer join dbo.CVMPROBATTCH c on c.EMPLOYEE_ID = a.EMPLOYEE_ID
									and c.VISIT_DATE = a.VISIT_DATE
where a.BATCH_ID in ( 	select BATCH_ID
						from DataPipe_Deleted.dbo.BATCH 
						where WO_No = '364419')
	and c.EMPLOYEE_ID is null
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVMPROBITEM'
INSERT INTO DataPipe_PROD.dbo.CVMPROBITEM
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.PROBLEM_ID, d.ITEM_ID, d.MASTER_FORM_ID, d.USER_FORM_ID, d.EFFECTIVE_DATE, 'Restore_SWA', GETDATE(), d.DATA_VALUE
FROM DataPipe_Deleted.dbo.CVMPROBITEM d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVMPROBNOTE'
INSERT INTO DataPipe_PROD.dbo.CVMPROBNOTE
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.PROBLEM_ID, d.CREATE_DATE, d.CREATE_TIME, d.USR_NAME_ID, 'Restore_SWA', GETDATE(), d.NOTE, d.NOTE_TYPE
FROM DataPipe_Deleted.dbo.CVMPROBNOTE d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'CVMPROBWORKFLOW'
INSERT INTO DataPipe_PROD.dbo.CVMPROBWORKFLOW
		(EMPLOYEE_ID, VISIT_DATE, VISIT_TIME, PROBLEM_ID, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
SELECT	d.EMPLOYEE_ID, d.VISIT_DATE, d.VISIT_TIME, d.PROBLEM_ID, d.WORKFLOW_ID, d.MASTER_FORM_ID, d.ORDER_NUM, 'Restore_SWA', GETDATE(), d.GROUP_ACTION, d.USR_NAME_ID, d.CURRENT_RECORD, d.NOTE, d.GROUP_ID
FROM DataPipe_Deleted.dbo.CVMPROBWORKFLOW d
	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.VISIT_DATE = d.VISIT_DATE
*/
/*
select distinct d.EMPLOYEE_ID, d.TEST_DATE
into #tbl_SPIROMETRY
FROM DataPipe_Deleted.dbo.SPIROMETRY d
	left outer join dbo.SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
where d.BATCH_ID in ( 	select BATCH_ID
						from DataPipe_Deleted.dbo.BATCH 
						where WO_No = '364419')
	and c.EMPLOYEE_ID is null

------------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'SPIROMETRY'
INSERT INTO DataPipe_PROD.dbo.SPIROMETRY
		(EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, WEIGHT, WEIGHT_UNIT_ID, SMOKER, HEIGHT, HEIGHT_UNIT_ID, PREDICT_METHOD, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID, ORG9_NUM, ORG9_ID, PROVIDER_EMPLOYEE_ID, FOLLOWUP_DUE_DATE, FOLLOWUP_DONE_DATE, INSTRUMENT_ID, CLINIC_ID, PHYSICIAN_EMPLOYEE_ID, REVIEWED_DATE, NOTE, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK, REVIEW_NOTE, N0)
SELECT	d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, 'Restore_SWA', GETDATE(), d.WEIGHT, d.WEIGHT_UNIT_ID, d.SMOKER, d.HEIGHT, d.HEIGHT_UNIT_ID, d.PREDICT_METHOD, d.ORG0_NUM, d.ORG0_ID, d.ORG1_NUM, d.ORG1_ID, d.ORG2_NUM, d.ORG2_ID, d.ORG3_NUM, d.ORG3_ID, d.ORG4_NUM, d.ORG4_ID, d.ORG5_NUM, d.ORG5_ID, d.ORG6_NUM, d.ORG6_ID, d.ORG7_NUM, d.ORG7_ID, d.ORG8_NUM, d.ORG8_ID, d.ORG9_NUM, d.ORG9_ID, d.PROVIDER_EMPLOYEE_ID, d.FOLLOWUP_DUE_DATE, d.FOLLOWUP_DONE_DATE, d.INSTRUMENT_ID, d.CLINIC_ID, d.PHYSICIAN_EMPLOYEE_ID, d.REVIEWED_DATE, d.NOTE, d.WORKFLOW_ID, d.MASTER_FORM_ID, '4395707', d.DOUBLE_CHECKED, d.CHK_USR_NAME, d.CHK_DATE_TIME, d.REVIEW_USR_NAME_ID, d.REVIEW_DATE, d.REVIEW_LOCK, d.REVIEW_NOTE, d.N0
FROM DataPipe_Deleted.dbo.SPIROMETRY d
	inner join #tbl_SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'SPIROEFFORT'
INSERT INTO DataPipe_PROD.dbo.SPIROEFFORT
		(EMPLOYEE_ID, TEST_DATE, TEST_TIME, EFFORT_NUM, MOD_USR_NAME, MOD_DATE_TIME, EFFORT_NOTE, FVC, FEF_75_85, FEV_P5, FEF_25, FIF_25, FEV_1, FEF_50, FIF_50, FEV_2, FEF_75, FIF_75, FEV_3, FET, FIVC, MMEF, MVV, PIFR, MVR, PEFR, MVT, FEF_25_75, FIF_25_75, SVC)
SELECT d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, d.EFFORT_NUM, 'Restore_SWA', GETDATE(), d.EFFORT_NOTE, d.FVC, d.FEF_75_85, d.FEV_P5, d.FEF_25, d.FIF_25, d.FEV_1, d.FEF_50, d.FIF_50, d.FEV_2, d.FEF_75, d.FIF_75, d.FEV_3, d.FET, d.FIVC, d.MMEF, d.MVV, d.PIFR, d.MVR, d.PEFR, d.MVT, d.FEF_25_75, d.FIF_25_75, d.SVC
FROM DataPipe_Deleted.dbo.SPIROEFFORT d
	inner join #tbl_SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'SPIROATTCH'
INSERT INTO DataPipe_PROD.dbo.SPIROATTCH
		(EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION, INTERNAL_ATTCH)
SELECT	d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, d.PAGE_ID, 'Restore_SWA', GETDATE(), d.FILE_SOURCE, d.DESCRIPTION, d.INTERNAL_ATTCH
FROM DataPipe_Deleted.dbo.SPIROATTCH d
	inner join #tbl_SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'SPIRODIAGNOSIS'
INSERT INTO DataPipe_PROD.dbo.SPIRODIAGNOSIS
		(EMPLOYEE_ID, TEST_DATE, TEST_TIME, DIAGNOSIS_ID, MOD_USR_NAME, MOD_DATE_TIME)
SELECT	d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, d.DIAGNOSIS_ID, 'Restore_SWA', GETDATE()
FROM DataPipe_Deleted.dbo.SPIRODIAGNOSIS d
	inner join #tbl_SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'SPIROITEM'
INSERT INTO DataPipe_PROD.dbo.SPIROITEM
		(EMPLOYEE_ID, TEST_DATE, TEST_TIME, ITEM_ID, MASTER_FORM_ID, USER_FORM_ID, EFFECTIVE_DATE, MOD_USR_NAME, MOD_DATE_TIME, DATA_VALUE)
SELECT	d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, d.ITEM_ID, d.MASTER_FORM_ID, d.USER_FORM_ID, d.EFFECTIVE_DATE, 'Restore_SWA', GETDATE(), d.DATA_VALUE
FROM DataPipe_Deleted.dbo.SPIROITEM d
	inner join #tbl_SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'SPIRONOTE'
INSERT INTO DataPipe_PROD.dbo.SPIRONOTE
		(EMPLOYEE_ID, TEST_DATE, TEST_TIME, CREATE_DATE, CREATE_TIME, USR_NAME_ID, MOD_USR_NAME, MOD_DATE_TIME, NOTE, NOTE_TYPE)
SELECT	d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, d.CREATE_DATE, d.CREATE_TIME, d.USR_NAME_ID, 'Restore_SWA', GETDATE(), d.NOTE, d.NOTE_TYPE
FROM DataPipe_Deleted.dbo.SPIRONOTE d
	inner join #tbl_SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
----------------------------------------------------------------------------------------------------------------------------------------------------------
PRINT 'SPIROWORKFLOW'
INSERT INTO DataPipe_PROD.dbo.SPIROWORKFLOW
		(EMPLOYEE_ID, TEST_DATE, TEST_TIME, WORKFLOW_ID, MASTER_FORM_ID, ORDER_NUM, MOD_USR_NAME, MOD_DATE_TIME, GROUP_ACTION, USR_NAME_ID, CURRENT_RECORD, NOTE, GROUP_ID)
SELECT	d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, d.WORKFLOW_ID, d.MASTER_FORM_ID, d.ORDER_NUM, 'Restore_SWA', GETDATE(), d.GROUP_ACTION, d.USR_NAME_ID, d.CURRENT_RECORD, d.NOTE, d.GROUP_ID
FROM DataPipe_Deleted.dbo.SPIROWORKFLOW d
	inner join #tbl_SPIROMETRY c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
								and c.TEST_DATE = d.TEST_DATE
*/


--select EMPLOYEE_ID, VISIT_DATE, VISIT_TIME
--into #tbl_CVISIT
--from dbo.CVISIT
--where MOD_USR_NAME = 'Restore_SWA'

--select EMPLOYEE_ID, TEST_DATE, TEST_TIME
--into #tbl_SPIROMETRY
--from dbo.SPIROMETRY
--where MOD_USR_NAME = 'Restore_SWA'

--SELECT	d.*
--FROM DataPipe_Deleted.dbo.EXM_OptionsXref d
--	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
--								and c.VISIT_DATE = d.TEST_DATE
--								and c.VISIT_TIME = d.TEST_TIME
--where d.table_ref = 'CVISIT'

--insert into dbo.EXM_OptionsXref 
--	(option_type, option_id, table_ref, EMPLOYEE_ID, TEST_DATE, TEST_TIME, BATCH_ID, other_key2, created, created_by, MOD_DATE_TIME, MOD_USR_NAME, notes, date_start, date_stop, owner)
--SELECT	option_type, option_id, table_ref, d.EMPLOYEE_ID, d.TEST_DATE, d.TEST_TIME, '4395707', other_key2, created, created_by, GETDATE(), 'Restore_SWA', notes, date_start, date_stop, owner
--select d.*
--FROM DataPipe_Deleted.dbo.EXM_MedicalReviewIssues d
--	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
--								and c.visit_DATE = d.TEST_DATE
--								and c.VISIT_TIME = d.TEST_TIME

--select d.*
--FROM DataPipe_Deleted.dbo.EXM_MedicalReviewFindings d
--	inner join #tbl_CVISIT c on c.EMPLOYEE_ID = d.EMPLOYEE_ID
--								and c.visit_DATE = d.TEST_DATE
--								and c.VISIT_TIME = d.TEST_TIME
