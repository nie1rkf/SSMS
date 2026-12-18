USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_EmployeeDelete]    Script Date: 7/10/2015 11:57:15 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


ALTER PROC [dbo].[up_EXM_EmployeeDelete]
(
	@EMPLOYEE_ID			VARCHAR(25)
	, @Employee_Merge_ID	INT
	, @Reason				VARCHAR(250) = NULL
)

AS
BEGIN 
SET XACT_ABORT ON

-- @ListOrMove may be: 'ListAll', 'Move', 'MoveALL', 'Move and make BATCH_IDs NULL. I will fix them.'
IF COALESCE(@EMPLOYEE_ID, 'HELP') = 'HELP'
	OR (@EMPLOYEE_ID IS NULL AND @Employee_Merge_ID IS NULL AND @Reason IS NULL)
BEGIN
	PRINT '[up_EXM_EmployeeDelete'
	PRINT '------------------------------------------'
	PRINT '@EMPLOYEE_ID			The EMPLOYEE_ID of the person to be moved.'
	PRINT '@Employee_Merge_ID	The Merge to EMPLOYEE_ID of the person to be merged to.'
	PRINT '@Reason				The REASON for the Merge and Delete'
	PRINT ''
	RETURN 

END

IF @EMPLOYEE_ID IS NULL OR NOT EXISTS (SELECT 1 FROM dbo.PERSONNEL WHERE EMPLOYEE_ID = @EMPLOYEE_ID)
	BEGIN
		PRINT 'ERROR: A valid EMPLOYEE_ID must be supplied'
		RETURN 1
	END

	DECLARE	@User VARCHAR(128);			SET @User = LEFT(SYSTEM_USER, 20)
	DECLARE @DELETED_DATETIME DATETIME; SET @DELETED_DATETIME = GETDATE()

IF (@Reason IS NULL or LTRIM(@Reason) = '') and @Employee_Merge_ID IS NULL 
	BEGIN
		PRINT 'ERROR: A reason or an Employee_Merge_ID must be provided.'
		RETURN 2
	END 

BEGIN TRANSACTION 
	BEGIN TRY
-------------------------------------------------------------------------------------------------------------------------
-- BLOOD
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.BLOODATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.BLOODITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.BLOODNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.BLOODWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.BLOODRESULT		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.BLOODSAMPLE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- CVISIT
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.CVISATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISDIAGNOSIS	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISMEDPROB		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISSERVICE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVMPROBATTCH	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVMPROBITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVMPROBNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVMPROBWORKFLOW WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISVITAL		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_CVisit		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.CVISIT			WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- ECG
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.ECGATTCH	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ECGITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ECGNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ECGVITALS	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ECGWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ECG			WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- EXM_Clearance
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.EXM_ClearanceAttch	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_Clearance		WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- Hearing
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.EXM_HearingBaselineRevisionHistory	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARATTCH							WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARDIAGNOSIS						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARITEM							WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARJOB								WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARNOTE							WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARPOSITION						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARTASK							WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARWORKFLOW						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_Hearing							WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.HEARING								WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- ILOX
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.ILOXATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ILOXDIAGNOSIS	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ILOXITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ILOXNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ILOXWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ILOX			WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- IMMUNIZATION
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.IMUNATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.IMUNITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.IMUNNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.IMUNWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.IMMUNIZATION	WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- PPE
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.PPEUSEATTACH	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PPEUSEISSUED	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PPEUSEITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PPEUSENOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PPEUSEWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PPEUSE			WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- QUESTIONNAIRE
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.QUESASK			WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.QUESATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.QUESITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.QUESTIONNAIRE	WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- RESPFIT
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.RESPFITATTCH	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.RESPFITITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.RESPFITNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.RESPFITWORKFLOW WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.RESPFIT			WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- SPIROMETRY
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.SPIROATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPIRODIAGNOSIS	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPIROEFFORT		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPIROITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPIRONOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPIROWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPIROMETRY		WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- SPUTUMSAMPLE
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.SPUTUMATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPUTUMITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPUTUMNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPUTUMWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.SPUTUMSAMPLE	WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- URINESAMPLE
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.URINEATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.URINEITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.URINENOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.URINEWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.URINERESULT		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.URINESAMPLE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- VISION
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.VISNATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.VISNDIAGNOSIS	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.VISNITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.VISNNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.VISNWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_VisionOther WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_Vision		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.VISION			WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- XRAY
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.XRAYATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.XRAYBODYPART	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.XRAYDIAGNOSIS	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.XRAYITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.XRAYNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.XRAYWORKFLOW	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.XRAY			WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- EXM_MedicalReview*, EXM_OptionsXref, EXM_ResultAbnormalStatus
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.EXM_MedicalReviewFindings	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_MedicalReviewIssues		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_OptionsXref				WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_ResultAbnormalStatus	WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- PERS
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.PERSATTCH		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSITEM		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSJOB			WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSNOTE		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSPOSITION	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSSALARY		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSSKILL		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSTASK		WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- MISC
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.INJURYILLNESS					WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.INSTRACTIVITY					WHERE USER_EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.INSTRCOGPERSON					WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.NOISEEXP						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.NOISEMEAS						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.NOIXATTCH						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.NOIXITEM						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.NOIXNOTE						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.NOIXWORKFLOW					WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ORGCONTACT						WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ORGINFOCOGPERSON				WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_QCRulesLastRun				WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_RuleLogTemplateTable		WHERE EmployeeID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_VendorTestRef				WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ExmSchd_Personnel				WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.ExmSchd_PersonnelRequiredExams	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_Attachment					WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXM_DECLINATION					WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-------------------------------------------------------------------------------------------------------------------------
-- EXMPGM
-------------------------------------------------------------------------------------------------------------------------
		DELETE FROM dbo.EXMPGM_Exam_Cycle			WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXMPGM_Pers_PersonnelGroup	WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.EXMPGM_Required_Exam		WHERE EMPLOYEE_ID = @EMPLOYEE_ID
		DELETE FROM dbo.PERSONNEL					WHERE EMPLOYEE_ID = @EMPLOYEE_ID

-----------------------------------------------------------------------------------------------------
-- PERSONNEL
-----------------------------------------------------------------------------------------------------
		BEGIN
			DELETE FROM	dbo.PERSONNEL WHERE EMPLOYEE_ID = @EMPLOYEE_ID

			INSERT INTO dbo.EXM_EMPLOYEE_DELETE_LOG 
						(EMPLOYEE_MERGE_ID, EMPLOYEE_ID, REASON, MOD_USR_NAME, MOD_USR_DATE, HostName)
			VALUES (@Employee_Merge_ID, @EMPLOYEE_ID, @REASON, SYSTEM_USER, @DELETED_DATETIME, Host_Name())
		END
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > 0 
		ROLLBACK
	PRINT 'An Unexpected error occurred during delete. The TRANSACTION has been rolled back.'
	RETURN 4	
END CATCH

COMMIT
PRINT 'EMPLOYEE DELETED: ' + @EMPLOYEE_ID
END 


GO