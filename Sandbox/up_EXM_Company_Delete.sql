
USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_COMPANY_Delete]    Script Date: 7/9/2015 2:39:09 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		RKF
-- Create date: 7/10/2015
-- 
-- Complete rewrite of query to include all 
-- test tables and improve performance
-- =============================================

ALTER PROCEDURE [dbo].[up_EXM_COMPANY_Delete]
		@PARM_company	varchar(12) = NULL			-- client id to remove
AS
BEGIN

	--DECLARE @PARM_company	VARCHAR(12)
	--set  @PARM_company = '111367'

	BEGIN TRANSACTION
		BEGIN try
				-- only certain users may actually DELETE data
		IF SYSTEM_USER NOT IN ('TPA\GGODWIN','TPA\RFRAIN') 
		BEGIN
			PRINT 'You are not authorized to run this procedure.  '
			PRINT 'Please contact your DBA.'
			-- Later add sENDing email notice to DBA
			RETURN
		END

		DECLARE @PARM_table	VARCHAR(40)
				-- company to delete

		-- =======================================================================================================================================
		-- PERSONNEL - SELECT a list of all relevant people
		-- table will be used to delete people without any other tests

			IF EXISTS (	SELECT  * 
						FROM tempdb.dbo.sysobjects o
						WHERE o.xtype in ('U')  
							AND o.id = object_id(N'tempdb..#temp_PERSONS'))
			DROP TABLE #temp_PERSONS;

			SELECT	EMPLOYEE_ID
			INTO #temp_PERSONS
			FROM dbo.PERSONNEL
			WHERE ORG2_ID = @PARM_company

		-- =======================================================================================================================================
		-- MISC-series tables
			print 'EXM_MedicalReviewFindings'
			DELETE FROM	S
			FROM dbo.EXM_MedicalReviewFindings S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_MedicalReviewIssues'
			DELETE FROM	S
			FROM dbo.EXM_MedicalReviewIssues S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_OptionsXref'
			DELETE FROM	S
			FROM dbo.EXM_OptionsXref S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_QCRulesLastRun'
			DELETE FROM	S
			FROM dbo.EXM_QCRulesLastRun S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_ResultAbnormalStatus'
			DELETE FROM	S
			FROM dbo.EXM_ResultAbnormalStatus S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID			print 'EXM_RuleLogTemplateTable'
			DELETE FROM	S
			FROM dbo.EXM_RuleLogTemplateTable S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EmployeeID
			print 'EXM_VendorTestRef'
			DELETE FROM	S
			FROM dbo.EXM_VendorTestRef S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID	-- =======================================================================================================================================
		-- BLOOD-series tables
			print 'BLOODATTCH'
			DELETE FROM	S
			FROM dbo.BLOODATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'BLOODITEM'
			DELETE FROM	S
			FROM dbo.BLOODITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'BLOODNOTE'
			DELETE FROM	S
			FROM dbo.BLOODNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'BLOODRESULT'
			DELETE FROM	S
			FROM dbo.BLOODRESULT S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'BLOODWORKFLOW'
			DELETE FROM	S
			FROM dbo.BLOODWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'BLOODSAMPLE'
			DELETE FROM	S
			FROM dbo.BLOODSAMPLE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID		-- =======================================================================================================================================
		-- CVISIT-series tables
			print 'CVISATTCH'
			DELETE FROM	S
			FROM dbo.CVISATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVISDIAGNOSIS'
			DELETE FROM	S
			FROM dbo.CVISDIAGNOSIS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVISITEM'
			DELETE FROM	S
			FROM dbo.CVISITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVISNOTE'
			DELETE FROM	S
			FROM dbo.CVISNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVISSERVICE'
			DELETE FROM	S
			FROM dbo.CVISSERVICE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVISVITAL'
			DELETE FROM	S
			FROM dbo.CVISVITAL S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVISWORKFLOW'
			DELETE FROM	S
			FROM dbo.CVISWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_CVisit'
			DELETE FROM	S
			FROM dbo.EXM_CVisit S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'CVISIT'
			DELETE FROM	S
			FROM dbo.CVISIT S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- CVM-series tables
			print 'CVMPROBATTCH'
			DELETE FROM	S
			FROM dbo.CVMPROBATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVMPROBITEM'
			DELETE FROM	S
			FROM dbo.CVMPROBITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVMPROBNOTE'
			DELETE FROM	S
			FROM dbo.CVMPROBNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVMPROBWORKFLOW'
			DELETE FROM	S
			FROM dbo.CVMPROBWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'CVISMEDPROB'
			DELETE FROM	S
			FROM dbo.CVISMEDPROB S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
		-- =======================================================================================================================================
		-- ECG-series tables
			print 'ECGATTCH'
			DELETE FROM	S
			FROM dbo.ECGATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ECGITEM'
			DELETE FROM	S
			FROM dbo.ECGITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ECGNOTE'
			DELETE FROM	S
			FROM dbo.ECGNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ECGVITALS'
			DELETE FROM	S
			FROM dbo.ECGVITALS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ECGWORKFLOW'
			DELETE FROM	S
			FROM dbo.ECGWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ECG'
			DELETE FROM	S
			FROM dbo.ECG S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- EXM_Clearance-series tables
			print 'EXM_ClearanceAttch'
			DELETE FROM	S
			FROM dbo.EXM_ClearanceAttch S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'EXM_Clearance'
			DELETE FROM	S
			FROM dbo.EXM_Clearance S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
		-- =======================================================================================================================================
		-- HEARING-series tables
			print 'HEARATTCH'
			DELETE FROM	S
			FROM dbo.HEARATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'HEARDIAGNOSIS'
			DELETE FROM	S
			FROM dbo.HEARDIAGNOSIS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_HearingBaselineRevisionHistory'
			DELETE FROM	S
			FROM dbo.EXM_HearingBaselineRevisionHistory S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'HEARITEM'
			DELETE FROM	S
			FROM dbo.HEARITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'HEARJOB'
			DELETE FROM	S
			FROM dbo.HEARJOB S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'HEARNOTE'
			DELETE FROM	S
			FROM dbo.HEARNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'HEARPOSITION'
			DELETE FROM	S
			FROM dbo.HEARPOSITION S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'HEARTASK'
			DELETE FROM	S
			FROM dbo.HEARTASK S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'HEARWORKFLOW'
			DELETE FROM	S
			FROM dbo.HEARWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_Hearing'
			DELETE FROM	S
			FROM dbo.EXM_Hearing S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'HEARING'
			DELETE FROM	S
			FROM dbo.HEARING S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- ILOX-series tables
			print 'ILOXATTCH'
			DELETE FROM	S
			FROM dbo.ILOXATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ILOXDIAGNOSIS'
			DELETE FROM	S
			FROM dbo.ILOXDIAGNOSIS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ILOXITEM'
			DELETE FROM	S
			FROM dbo.ILOXITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ILOXNOTE'
			DELETE FROM	S
			FROM dbo.ILOXNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ILOXWORKFLOW'
			DELETE FROM	S
			FROM dbo.ILOXWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ILOX'
			DELETE FROM	S
			FROM dbo.ILOX S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- IMMUNIZATION-series tables
			print 'IMUNATTCH'
			DELETE FROM	S
			FROM dbo.IMUNATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'IMUNITEM'
			DELETE FROM	S
			FROM dbo.IMUNITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'IMUNNOTE'
			DELETE FROM	S
			FROM dbo.IMUNNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'IMUNWORKFLOW'
			DELETE FROM	S
			FROM dbo.IMUNWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'IMMUNIZATION'
			DELETE FROM	S
			FROM dbo.IMMUNIZATION S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- OTHER TEST TABLES-series tables
			print 'EXM_Attachment'
			DELETE FROM	S
			FROM dbo.EXM_Attachment S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_DECLINATION'
			DELETE FROM	S
			FROM dbo.EXM_DECLINATION S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'INJURYILLNESS'
			DELETE FROM	S
			FROM dbo.INJURYILLNESS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'INSTRCOGPERSON'
			DELETE FROM	S
			FROM dbo.INSTRCOGPERSON S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'INSTRACTIVITY'
			DELETE FROM	S
			FROM dbo.INSTRACTIVITY S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.USER_EMPLOYEE_ID
			print 'NOISEEXP'
			DELETE FROM	S
			FROM dbo.NOISEEXP S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'NOISEMEAS'
			DELETE FROM	S
			FROM dbo.NOISEMEAS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'NOIXATTCH'
			DELETE FROM	S
			FROM dbo.NOIXATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'NOIXITEM'
			DELETE FROM	S
			FROM dbo.NOIXITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'NOIXNOTE'
			DELETE FROM	S
			FROM dbo.NOIXNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'NOIXWORKFLOW'
			DELETE FROM	S
			FROM dbo.NOIXWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ORGCONTACT'
			DELETE FROM	S
			FROM dbo.ORGCONTACT S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'ORGINFOCOGPERSON'
			DELETE FROM	S
			FROM dbo.ORGINFOCOGPERSON S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
		-- =======================================================================================================================================
		-- PPEUSE-series tables
			print 'PPEUSEATTACH'
			DELETE FROM	S
			FROM dbo.PPEUSEATTACH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PPEUSEISSUED'
			DELETE FROM	S
			FROM dbo.PPEUSEISSUED S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PPEUSEITEM'
			DELETE FROM	S
			FROM dbo.PPEUSEITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PPEUSENOTE'
			DELETE FROM	S
			FROM dbo.PPEUSENOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PPEUSEWORKFLOW'
			DELETE FROM	S
			FROM dbo.PPEUSEWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PPEUSE'
			DELETE FROM	S
			FROM dbo.PPEUSE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- QUESTIONNAIRE-series tables
			print 'QUESASK'
			DELETE FROM	S
			FROM dbo.QUESASK S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'QUESATTCH'
			DELETE FROM	S
			FROM dbo.QUESATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'QUESITEM'
			DELETE FROM	S
			FROM dbo.QUESITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'QUESTIONNAIRE'
			DELETE FROM	S
			FROM dbo.QUESTIONNAIRE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
		-- =======================================================================================================================================
		-- RESPFIT-series tables
			print 'RESPFITATTCH'
			DELETE FROM	S
			FROM dbo.RESPFITATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'RESPFITITEM'
			DELETE FROM	S
			FROM dbo.RESPFITITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'RESPFITNOTE'
			DELETE FROM	S
			FROM dbo.RESPFITNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'RESPFITWORKFLOW'
			DELETE FROM	S
			FROM dbo.RESPFITWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'RESPFIT'
			DELETE FROM	S
			FROM dbo.RESPFIT S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- SPIROMETRY-series tables
			print 'SPIROATTCH'
			DELETE FROM	S
			FROM dbo.SPIROATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPIRODIAGNOSIS'
			DELETE FROM	S
			FROM dbo.SPIRODIAGNOSIS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPIROEFFORT'
			DELETE FROM	S
			FROM dbo.SPIROEFFORT S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPIROITEM'
			DELETE FROM	S
			FROM dbo.SPIROITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPIRONOTE'
			DELETE FROM	S
			FROM dbo.SPIRONOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPIROWORKFLOW'
			DELETE FROM	S
			FROM dbo.SPIROWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPIROMETRY'
			DELETE FROM	S
			FROM dbo.SPIROMETRY S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- SPUTUMSAMPLE-series tables
			print 'SPUTUMATTCH'
			DELETE FROM	S
			FROM dbo.SPUTUMATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPUTUMITEM'
			DELETE FROM	S
			FROM dbo.SPUTUMITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPUTUMNOTE'
			DELETE FROM	S
			FROM dbo.SPUTUMNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPUTUMWORKFLOW'
			DELETE FROM	S
			FROM dbo.SPUTUMWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'SPUTUMSAMPLE'
			DELETE FROM	S
			FROM dbo.SPUTUMSAMPLE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- URINESAMPLE-series tables
			print 'URINEATTCH'
			DELETE FROM	S
			FROM dbo.URINEATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'URINEITEM'
			DELETE FROM	S
			FROM dbo.URINEITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'URINENOTE'
			DELETE FROM	S
			FROM dbo.URINENOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'URINERESULT'
			DELETE FROM	S
			FROM dbo.URINERESULT S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'URINEWORKFLOW'
			DELETE FROM	S
			FROM dbo.URINEWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'URINESAMPLE'
			DELETE FROM	S
			FROM dbo.URINESAMPLE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- VISION-series tables
			print 'VISNATTCH'
			DELETE FROM	S
			FROM dbo.VISNATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'VISNDIAGNOSIS'
			DELETE FROM	S
			FROM dbo.VISNDIAGNOSIS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'VISNITEM'
			DELETE FROM	S
			FROM dbo.VISNITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'VISNNOTE'
			DELETE FROM	S
			FROM dbo.VISNNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'VISNWORKFLOW'
			DELETE FROM	S
			FROM dbo.VISNWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXM_VisionOther'
			DELETE FROM	S
			FROM dbo.EXM_VisionOther S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'EXM_Vision'
			DELETE FROM	S
			FROM dbo.EXM_Vision S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'VISION'
			DELETE FROM	S
			FROM dbo.VISION S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

		-- =======================================================================================================================================
		-- XRAY-series tables
			print 'XRAYATTCH'
			DELETE FROM	S
			FROM dbo.XRAYATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'XRAYBODYPART'
			DELETE FROM	S
			FROM dbo.XRAYBODYPART S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'XRAYDIAGNOSIS'
			DELETE FROM	S
			FROM dbo.XRAYDIAGNOSIS S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'XRAYITEM'
			DELETE FROM	S
			FROM dbo.XRAYITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'XRAYNOTE'
			DELETE FROM	S
			FROM dbo.XRAYNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'XRAYWORKFLOW'
			DELETE FROM	S
			FROM dbo.XRAYWORKFLOW S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID			print 'XRAY'
			DELETE FROM	S
			FROM dbo.XRAY S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID		-- =======================================================================================================================================
		-- EXMPGM-series tables
			print 'EXMPGM_Exam_Cycle'
			DELETE FROM	S
			FROM dbo.EXMPGM_Exam_Cycle S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXMPGM_Pers_PersonnelGroup'
			DELETE FROM	S
			FROM dbo.EXMPGM_Pers_PersonnelGroup S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'EXMPGM_Required_Exam'
			DELETE FROM	S
			FROM dbo.EXMPGM_Required_Exam S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
		-- =======================================================================================================================================
		-- PERS and DEF-series tables
			print 'PERSATTCH'
			DELETE FROM	S
			FROM dbo.PERSATTCH S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PERSITEM'
			DELETE FROM	S
			FROM dbo.PERSITEM S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PERSJOB'
			DELETE FROM	S
			FROM dbo.PERSJOB S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PERSNOTE'
			DELETE FROM	S
			FROM dbo.PERSNOTE S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PERSPOSITION'
			DELETE FROM	S
			FROM dbo.PERSPOSITION S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PERSSALARY'
			DELETE FROM	S
			FROM dbo.PERSSALARY S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PERSSKILL'
			DELETE FROM	S
			FROM dbo.PERSSKILL S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
			print 'PERSTASK'
			DELETE FROM	S
			FROM dbo.PERSTASK S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'JOBTASK'
			DELETE FROM S
			FROM dbo.JOBTASK S
				INNER JOIN dbo.JOBDEF JF ON JF.JOB_ID = S.JOB_ID
			WHERE JF.T0 = @PARM_company

			print 'TASKREL'
			DELETE FROM dbo.TASKREL
			WHERE ORG2_ID = @PARM_company

			print 'POSITIONDEF'
			DELETE FROM	dbo.POSITIONDEF
			WHERE ORG2_ID = @PARM_company

			print 'JOBDEF'
			DELETE FROM dbo.JOBDEF
			WHERE T0 = @PARM_company

			print 'TASKDEF'
			DELETE FROM dbo.TASKDEF
			WHERE T0 = @PARM_company

		-- =======================================================================================================================================
		-- PERSONNEL-series tables
			print 'ExmSchd_PersonnelRequiredExams'
			DELETE S
			FROM dbo.ExmSchd_PersonnelRequiredExams S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'ExmSchd_Personnel'
			DELETE S
			FROM dbo.ExmSchd_Personnel S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID

			print 'PERSONNEL'
			DELETE FROM	S
			FROM dbo.PERSONNEL S
				INNER JOIN #temp_PERSONS P ON P.EMPLOYEE_ID = S.EMPLOYEE_ID
		-- =======================================================================================================================================
		-- BATCH
			print 'BATCH'
			DELETE FROM dbo.BATCH
			WHERE COMPANY_NO = @PARM_company

		-- =======================================================================================================================================
		-- CLEANUP
			DROP TABLE #temp_PERSONS

	END TRY
		-- report was UNSUCCESSFULL
		BEGIN CATCH
			IF @@TRANCOUNT > 0 
			BEGIN
				ROLLBACK
				PRINT 'An Unexpected error occurred during delete. The TRANSACTION has been rolled back.'
				SELECT 4
			END
		END CATCH

		-- report SUCCESS
		COMMIT
		PRINT 'Company Delete: '+ @PARM_company

END

GO


