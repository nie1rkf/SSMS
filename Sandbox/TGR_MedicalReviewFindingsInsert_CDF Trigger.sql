USE [DataPipe_PROD]
GO

/****** Object:  Trigger [dbo].[TGR_HearingInsert_CDF]    Script Date: 4/28/2021 2:12:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
--===========================================================================================================
-- RKF - 20210429 - Pepsico requires another CDF export of an employee when a Review Date has been added.
--===========================================================================================================
CREATE TRIGGER [dbo].[TGR_MedicalReviewFindingsInsert_CDF] 
ON [dbo].[EXM_MedicalReviewFindings]
FOR  INSERT 
AS 
	DECLARE @Cinfo VARBINARY(128)  
	SELECT @Cinfo = Context_Info()  

	IF EXISTS
		(SELECT 1 
			FROM dbo.EXM_TriggerControl
			WHERE code = @Cinfo
				AND SYSTEM_USER = username 
				AND GETDATE() BETWEEN DateCreated and Expires 
					AND AffectedTriggerType = 'CDF'
		)
	BEGIN
		PRINT 'Trigger Muted' 
		RETURN  
	END 

	DECLARE @Record_Type_ID		INT
	DECLARE @Record_Status_ID	INT

	SET @Record_Type_ID = 47
	SET @Record_Status_ID = 2

	INSERT INTO dbo.EXMCDF_Start ([Employee_ID], [Record_Date], [Record_Time], [ORG2_id], [org9_id], [Record_Type_ID], [Record_Status_ID], [Log_DateTime], [Log_UserName])
		SELECT I.Employee_ID, I.Test_Date, I.TEST_Time, H.ORG2_ID, H.ORG9_ID, @Record_Type_ID, @Record_Status_ID, GETDATE(), 'REQUEUE_AUDIO_REVIEW'
		FROM INSERTED I
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.Employee_ID
									AND H.TEST_DATE = I.Test_Date
									AND H.TEST_TIME = I.Test_Time
		WHERE EXISTS (	SELECT 1 
						FROM dbo.EXMCDF_Control C
							INNER JOIN dbo.EXMCDF_Control_Record_Type CRT ON CRT.Control_ID = C.ID
						WHERE C.Client_Org2 = '110654' -- Pepsico Inc only
							AND CRT.Record_Type_ID = @Record_Type_ID
							AND GETDATE() BETWEEN C.Start_Date and coalesce(C.End_Date, '99991231'))

GO

ALTER TABLE [dbo].[EXM_MedicalReviewFindings] ENABLE TRIGGER [TGR_MedicalReviewFindingsInsert_CDF]
GO


