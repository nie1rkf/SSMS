USE [DataPipe_PROD]
GO

/****** Object:  Trigger [dbo].[TGR_BatchDelete]    Script Date: 6/18/2015 3:00:34 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		GDG
-- Create date: 20140617
-- Description:	Log Deleted Batch Records to Datapipe_Deleted
-- =============================================
ALTER TRIGGER [dbo].[TGR_BatchDelete] 
   ON  [dbo].[BATCH]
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
	
	INSERT INTO DataPipe_Deleted.dbo.BATCH 
				(BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
				, MMP_Total_Participants, Blood_Sample_Tests_Expected, Blood_Sample_Tests_Keyed, Blood_Sample_Date_Keyed, Blood_Sample_Name_Keyer
				, Blood_Sample_Tests_Imported, Blood_Sample_Date_Imported, Blood_Sample_Name_Importer, Blood_Sample_Date_QC_Completed, Blood_Sample_Tests_Out_To_Lab
				, Blood_Sample_Date_Out_To_Lab, Blood_Sample_Tests_In_From_Lab, Blood_Sample_Date_In_From_Lab, Blood_Sample_Tests_Out_To_Review
				, Blood_Sample_Date_Out_To_Review, Blood_Sample_Tests_In_From_Review, Blood_Sample_Date_In_From_Review, Clinic_Visit_Tests_Expected
				, Clinic_Visit_Tests_Keyed, Clinic_Visit_Date_Keyed, Clinic_Visit_Name_Keyer, Clinic_Visit_Tests_Imported, Clinic_Visit_Date_Imported
				, Clinic_Visit_Name_Importer, Clinic_Visit_Date_QC_Completed, ECG_Tests_Expected, ECG_Tests_Keyed, ECG_Date_Keyed, ECG_Name_Keyer, ECG_Tests_Imported
				, ECG_Date_Imported, ECG_Name_Importer, ECG_Date_QC_Completed, ECG_Tests_Out_To_Review, ECG_Date_Out_To_Review, ECG_Tests_In_From_Review
				, ECG_Date_In_From_Review, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Keyed, Hearing_Date_Keyed, Hearing_Name_Keyer
				, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Keying_Errors, Hearing_Date_QC_Completed, Hearing_Tests_Proofed
				, Hearing_Date_Proofed, Hearing_Name_Proofer, Hearing_Proofing_Errors, Hearing_Name_Reviewer, Hearing_Date_Reviewed, Hearing_Tests_Reviewed
				, Hearing_Tests_Review_Approved, Hearing_Date_Mailed, ILOX_Tests_Expected, ILOX_Tests_Keyed, ILOX_Date_Keyed, ILOX_Name_Keyer, ILOX_Tests_Imported
				, ILOX_Date_Imported, ILOX_Name_Importer, ILOX_Date_QC_Completed, ILOX_Tests_Out_To_Review, ILOX_Date_Out_To_Review, ILOX_Tests_In_From_Review
				, ILOX_Date_In_From_Review, Immunization_Tests_Expected, Immunization_Tests_Keyed, Immunization_Date_Keyed, Immunization_Name_Keyer
				, Immunization_Tests_Imported, Immunization_Date_Imported, Immunization_Name_Importer, Immunization_Date_QC_Completed, Questionnaire_Tests_Expected
				, Questionnaire_Tests_Keyed, Questionnaire_Date_Keyed, Questionnaire_Name_Keyer, Questionnaire_Tests_Imported, Questionnaire_Date_Imported
				, Questionnaire_Name_Importer, Questionnaire_Date_QC_Completed, RespFit_Tests_Expected, RespFit_Tests_Keyed, RespFit_Date_Keyed, RespFit_Name_Keyer
				, RespFit_Tests_Imported, RespFit_Date_Imported, RespFit_Name_Importer, RespFit_Date_QC_Completed, Spirometry_Tests_Expected, Spirometry_Tests_Keyed
				, Spirometry_Date_Keyed, Spirometry_Name_Keyer, Spirometry_Tests_Imported, Spirometry_Date_Imported, Spirometry_Name_Importer
				, Spirometry_Date_QC_Completed, Sputum_Sample_Tests_Expected, Sputum_Sample_Tests_Keyed, Sputum_Sample_Date_Keyed, Sputum_Sample_Name_Keyer
				, Sputum_Sample_Tests_Imported, Sputum_Sample_Date_Imported, Sputum_Sample_Name_Importer, Sputum_Sample_Date_QC_Completed, Urine_Sample_Tests_Expected
				, Urine_Sample_Tests_Keyed, Urine_Sample_Date_Keyed, Urine_Sample_Name_Keyer, Urine_Sample_Tests_Imported, Urine_Sample_Date_Imported
				, Urine_Sample_Name_Importer, Urine_Sample_Date_QC_Completed, Urine_Sample_Tests_Out_To_Lab, Urine_Sample_Date_Out_To_Lab, Urine_Sample_Tests_In_From_Lab
				, Urine_Sample_Date_In_From_Lab, Urine_Sample_Tests_Out_To_Review, Urine_Sample_Date_Out_To_Review, Urine_Sample_Tests_In_From_Review
				, Urine_Sample_Date_In_From_Review, Vision_Tests_Expected, Vision_Tests_Keyed, Vision_Date_Keyed, Vision_Name_Keyer, Vision_Tests_Imported
				, Vision_Date_Imported, Vision_Name_Importer, Vision_Date_QC_Completed, XRay_Tests_Expected, XRay_Tests_Keyed, XRay_Date_Keyed, XRay_Name_Keyer
				, XRay_Tests_Imported, XRay_Date_Imported, XRay_Name_Importer, XRay_Date_QC_Completed, XRay_Tests_Out_To_Review, XRay_Date_Out_To_Review
				, XRay_Tests_In_From_Review, XRay_Date_In_From_Review, Resp_Clearance_Tests_Expected, Resp_Clearance_Tests_Keyed, Resp_Clearance_Date_Keyed
				, Resp_Clearance_Name_Keyer, Resp_Clearance_Tests_Imported, Resp_Clearance_Date_Imported, Resp_Clearance_Name_Importer
				, Resp_Clearance_Tests_Marked_For_Review, Resp_Clearance_Date_Marked_For_Review, Resp_Clearance_Tests_Review_Completed
				, Resp_Clearance_Date_Review_Completed, Resp_Clearance_Tests_Completed, Other_Clearance_Tests_Expected, Other_Clearance_Tests_Keyed
				, Other_Clearance_Date_Keyed, Other_Clearance_Name_Keyer, Other_Clearance_Tests_Imported, Other_Clearance_Date_Imported, Other_Clearance_Name_Importer
				, Other_Clearance_Tests_Marked_For_Review, Other_Clearance_Date_Marked_For_Review, Other_Clearance_Tests_Review_Completed
				, Other_Clearance_Date_Review_Completed, Other_Clearance_Tests_Completed, Hearing_Comments, Multiphasic_Comments, Name_Owner
				, Special_Notifications_Performed, Special_Notifications_Date, Special_Notifications_Name, DOT_Clearances_Performed, DOT_Clearances_Date
				, DOT_Clearances_Name, PMD_Letters_Performed, PMD_Letters_Date, PMD_Letters_Name, Date_Created
				, RECORD_DELETED_BY, RECORD_DELETED_DATE, RECORD_DELETED_HOST_NAME)
	
		SELECT	BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
				, MMP_Total_Participants, Blood_Sample_Tests_Expected, Blood_Sample_Tests_Keyed, Blood_Sample_Date_Keyed, Blood_Sample_Name_Keyer
				, Blood_Sample_Tests_Imported, Blood_Sample_Date_Imported, Blood_Sample_Name_Importer, Blood_Sample_Date_QC_Completed, Blood_Sample_Tests_Out_To_Lab
				, Blood_Sample_Date_Out_To_Lab, Blood_Sample_Tests_In_From_Lab, Blood_Sample_Date_In_From_Lab, Blood_Sample_Tests_Out_To_Review
				, Blood_Sample_Date_Out_To_Review, Blood_Sample_Tests_In_From_Review, Blood_Sample_Date_In_From_Review, Clinic_Visit_Tests_Expected
				, Clinic_Visit_Tests_Keyed, Clinic_Visit_Date_Keyed, Clinic_Visit_Name_Keyer, Clinic_Visit_Tests_Imported, Clinic_Visit_Date_Imported
				, Clinic_Visit_Name_Importer, Clinic_Visit_Date_QC_Completed, ECG_Tests_Expected, ECG_Tests_Keyed, ECG_Date_Keyed, ECG_Name_Keyer, ECG_Tests_Imported
				, ECG_Date_Imported, ECG_Name_Importer, ECG_Date_QC_Completed, ECG_Tests_Out_To_Review, ECG_Date_Out_To_Review, ECG_Tests_In_From_Review
				, ECG_Date_In_From_Review, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Keyed, Hearing_Date_Keyed, Hearing_Name_Keyer
				, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Keying_Errors, Hearing_Date_QC_Completed, Hearing_Tests_Proofed
				, Hearing_Date_Proofed, Hearing_Name_Proofer, Hearing_Proofing_Errors, Hearing_Name_Reviewer, Hearing_Date_Reviewed, Hearing_Tests_Reviewed
				, Hearing_Tests_Review_Approved, Hearing_Date_Mailed, ILOX_Tests_Expected, ILOX_Tests_Keyed, ILOX_Date_Keyed, ILOX_Name_Keyer, ILOX_Tests_Imported
				, ILOX_Date_Imported, ILOX_Name_Importer, ILOX_Date_QC_Completed, ILOX_Tests_Out_To_Review, ILOX_Date_Out_To_Review, ILOX_Tests_In_From_Review
				, ILOX_Date_In_From_Review, Immunization_Tests_Expected, Immunization_Tests_Keyed, Immunization_Date_Keyed, Immunization_Name_Keyer
				, Immunization_Tests_Imported, Immunization_Date_Imported, Immunization_Name_Importer, Immunization_Date_QC_Completed, Questionnaire_Tests_Expected
				, Questionnaire_Tests_Keyed, Questionnaire_Date_Keyed, Questionnaire_Name_Keyer, Questionnaire_Tests_Imported, Questionnaire_Date_Imported
				, Questionnaire_Name_Importer, Questionnaire_Date_QC_Completed, RespFit_Tests_Expected, RespFit_Tests_Keyed, RespFit_Date_Keyed, RespFit_Name_Keyer
				, RespFit_Tests_Imported, RespFit_Date_Imported, RespFit_Name_Importer, RespFit_Date_QC_Completed, Spirometry_Tests_Expected, Spirometry_Tests_Keyed
				, Spirometry_Date_Keyed, Spirometry_Name_Keyer, Spirometry_Tests_Imported, Spirometry_Date_Imported, Spirometry_Name_Importer
				, Spirometry_Date_QC_Completed, Sputum_Sample_Tests_Expected, Sputum_Sample_Tests_Keyed, Sputum_Sample_Date_Keyed, Sputum_Sample_Name_Keyer
				, Sputum_Sample_Tests_Imported, Sputum_Sample_Date_Imported, Sputum_Sample_Name_Importer, Sputum_Sample_Date_QC_Completed, Urine_Sample_Tests_Expected
				, Urine_Sample_Tests_Keyed, Urine_Sample_Date_Keyed, Urine_Sample_Name_Keyer, Urine_Sample_Tests_Imported, Urine_Sample_Date_Imported
				, Urine_Sample_Name_Importer, Urine_Sample_Date_QC_Completed, Urine_Sample_Tests_Out_To_Lab, Urine_Sample_Date_Out_To_Lab, Urine_Sample_Tests_In_From_Lab
				, Urine_Sample_Date_In_From_Lab, Urine_Sample_Tests_Out_To_Review, Urine_Sample_Date_Out_To_Review, Urine_Sample_Tests_In_From_Review
				, Urine_Sample_Date_In_From_Review, Vision_Tests_Expected, Vision_Tests_Keyed, Vision_Date_Keyed, Vision_Name_Keyer, Vision_Tests_Imported
				, Vision_Date_Imported, Vision_Name_Importer, Vision_Date_QC_Completed, XRay_Tests_Expected, XRay_Tests_Keyed, XRay_Date_Keyed, XRay_Name_Keyer
				, XRay_Tests_Imported, XRay_Date_Imported, XRay_Name_Importer, XRay_Date_QC_Completed, XRay_Tests_Out_To_Review, XRay_Date_Out_To_Review
				, XRay_Tests_In_From_Review, XRay_Date_In_From_Review, Resp_Clearance_Tests_Expected, Resp_Clearance_Tests_Keyed, Resp_Clearance_Date_Keyed
				, Resp_Clearance_Name_Keyer, Resp_Clearance_Tests_Imported, Resp_Clearance_Date_Imported, Resp_Clearance_Name_Importer
				, Resp_Clearance_Tests_Marked_For_Review, Resp_Clearance_Date_Marked_For_Review, Resp_Clearance_Tests_Review_Completed
				, Resp_Clearance_Date_Review_Completed, Resp_Clearance_Tests_Completed, Other_Clearance_Tests_Expected, Other_Clearance_Tests_Keyed
				, Other_Clearance_Date_Keyed, Other_Clearance_Name_Keyer, Other_Clearance_Tests_Imported, Other_Clearance_Date_Imported, Other_Clearance_Name_Importer
				, Other_Clearance_Tests_Marked_For_Review, Other_Clearance_Date_Marked_For_Review, Other_Clearance_Tests_Review_Completed
				, Other_Clearance_Date_Review_Completed, Other_Clearance_Tests_Completed, Hearing_Comments, Multiphasic_Comments, Name_Owner
				, Special_Notifications_Performed, Special_Notifications_Date, Special_Notifications_Name, DOT_Clearances_Performed, DOT_Clearances_Date
				, DOT_Clearances_Name, PMD_Letters_Performed, PMD_Letters_Date, PMD_Letters_Name, Date_Created
				, SYSTEM_USER, GETDATE(), HOST_NAME()
	FROM DELETED D



END



GO


