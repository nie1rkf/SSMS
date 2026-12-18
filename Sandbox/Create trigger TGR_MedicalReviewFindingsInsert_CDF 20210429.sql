USE [DataPipe_PROD]
GO

-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------

/****** Object:  Trigger [dbo].[TGR_HearingInsert_CDF]    Script Date: 4/28/2021 2:12:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
--===========================================================================================================
-- RKF - 20210429 - 
-- Queue test when HEARING finding is entered. 
-- GDG - 20210429 - 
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

	SET @Record_Type_ID = 247 -- Hearing Finding  47
	SET @Record_Status_ID = 1 

	INSERT INTO dbo.EXMCDF_Start ([Employee_ID], [Record_Date], [Record_Time], [ORG2_id], [org9_id], [Record_Type_ID], [Record_Status_ID], [Log_DateTime], [Log_UserName])
		SELECT I.Employee_ID, I.Test_Date, I.TEST_Time, H.ORG2_ID, H.ORG9_ID, @Record_Type_ID, @Record_Status_ID, GETDATE(), SYSTEM_USER -- 'REQUEUE_AUDIO_REVIEW'
		FROM INSERTED I
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.Employee_ID
									AND H.TEST_DATE = I.Test_Date
									AND H.TEST_TIME = I.Test_Time
									AND I.Review_Category_ID = 15
		where exists 
			(select 1 from EXMCDF_Control C
				join EXMCDF_Control_Facility CF on C.ID = CF.Control_id
				join EXMCDF_Control_Record_Type CRT on C.ID = CRT.Control_id
				where c.Client_org2 = H.org2_id
						and CRT.Record_Type_ID = @Record_Type_ID
						and (CF.Org9_id = 'ALL' or CF.Org9_ID = H.org9_id) 
						and getdate() between C.start_date and coalesce(C.end_date, '99991231'))


GO

--ALTER TABLE [dbo].[EXM_MedicalReviewFindings] ENABLE TRIGGER [TGR_MedicalReviewFindingsInsert_CDF]
--GO



-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------

/****** Object:  Trigger [dbo].[TGR_HearingUpdate_CDF]    Script Date: 4/28/2021 2:12:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
--===========================================================================================================
-- RKF - 20210429 - 
-- Queue test when HEARING finding is Updated. 
-- GDG - 20210429 - 
--===========================================================================================================
CREATE TRIGGER [dbo].[TGR_MedicalReviewFindingsUpdate_CDF] 
ON [dbo].[EXM_MedicalReviewFindings]
FOR  Update
AS 
	DECLARE @Cinfo VARBINARY(128)  
	SELECT @Cinfo = Context_Info()  

	IF EXISTS
		(SELECT 1 
		-- select * 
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

	SET @Record_Type_ID = 247 -- Hearing Finding  47
	SET @Record_Status_ID = 2 

	INSERT INTO dbo.EXMCDF_Start ([Employee_ID], [Record_Date], [Record_Time], [ORG2_id], [org9_id], [Record_Type_ID], [Record_Status_ID], [Log_DateTime], [Log_UserName])
		SELECT I.Employee_ID, I.Test_Date, I.TEST_Time, H.ORG2_ID, H.ORG9_ID, @Record_Type_ID, @Record_Status_ID, GETDATE(), SYSTEM_USER -- 'REQUEUE_AUDIO_REVIEW'
		FROM 
		INSERTED I
			INNER JOIN DELETED D ON I.Finding_ID = D.Finding_ID
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.Employee_ID
									AND H.TEST_DATE = I.Test_Date
									AND H.TEST_TIME = I.Test_Time
									AND I.Review_Category_ID = 15
		where exists 
			(select 1 from EXMCDF_Control C
				join EXMCDF_Control_Facility CF on C.ID = CF.Control_id
				join EXMCDF_Control_Record_Type CRT on C.ID = CRT.Control_id
				where c.Client_org2 = H.org2_id
						and CRT.Record_Type_ID = @Record_Type_ID
						and (CF.Org9_id = 'ALL' or CF.Org9_ID = H.org9_id) 
						and getdate() between C.start_date and coalesce(C.end_date, '99991231'))

GO

--ALTER TABLE [dbo].[EXM_MedicalReviewFindings] ENABLE TRIGGER [TGR_MedicalReviewFindingsUpdate_CDF]
--GO


-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------

/****** Object:  Trigger [dbo].[TGR_HearingDelete_CDF]    Script Date: 4/28/2021 2:12:58 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO
--===========================================================================================================
-- RKF - 20210429 - 
-- Queue test when HEARING finding is deleted. 
-- GDG - 20210429 - 
-- This assumes the hearing test remains. If the hearing test was deleted, the inner join will 
-- prevent the finding deletion from being triggered, and the hearing deletion will 
-- be queued if there is a CDF control for it. 
--===========================================================================================================
CREATE TRIGGER [dbo].[TGR_MedicalReviewFindingsDelete_CDF] 
ON [dbo].[EXM_MedicalReviewFindings]
FOR  Delete
AS 
	DECLARE @Cinfo VARBINARY(128)  
	SELECT @Cinfo = Context_Info()  

	IF EXISTS
		(SELECT 1 
		-- select * 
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

	SET @Record_Type_ID = 247 -- Hearing Finding  47
	SET @Record_Status_ID = 3 

	INSERT INTO dbo.EXMCDF_Start ([Employee_ID], [Record_Date], [Record_Time], [ORG2_id], [org9_id], [Record_Type_ID], [Record_Status_ID], [Log_DateTime], [Log_UserName])
		SELECT D.Employee_ID, D.Test_Date, D.TEST_Time, H.ORG2_ID, H.ORG9_ID, @Record_Type_ID, @Record_Status_ID, GETDATE(), SYSTEM_USER -- 'REQUEUE_AUDIO_REVIEW'
		FROM 
		DELETED D 
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID	= D.Employee_ID
									AND H.TEST_DATE		= D.Test_Date
									AND H.TEST_TIME		= D.Test_Time
									AND d.Review_Category_ID = 15
		where exists 
			(select 1 from EXMCDF_Control C
				join EXMCDF_Control_Facility CF on C.ID = CF.Control_id
				join EXMCDF_Control_Record_Type CRT on C.ID = CRT.Control_id
				where c.Client_org2 = H.org2_id
						and CRT.Record_Type_ID = @Record_Type_ID --47
						and (CF.Org9_id = 'ALL' or CF.Org9_ID = H.org9_id) 
						and getdate() between C.start_date and coalesce(C.end_date, '99991231'))

GO

--ALTER TABLE [dbo].[EXM_MedicalReviewFindings] ENABLE TRIGGER [TGR_MedicalReviewFindingsDelete_CDF]
--GO
