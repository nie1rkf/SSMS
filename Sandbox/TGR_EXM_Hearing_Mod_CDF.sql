USE [DataPipe_PROD]
GO


SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================================================================
-- Author:  Randy Frain
-- Create date: 5/20/2020
-- Description:	Insert into EXMCDF_Start any STS/REC changes in the EXM_Hearing table
-- =============================================================================================

CREATE TRIGGER [dbo].[TGR_EXM_Hearing_Mod_CDF] 
   ON  [dbo].[EXM_Hearing] 
   AFTER UPDATE
AS 
BEGIN

	DECLARE @Cinfo VARBINARY(128)  
	SELECT @Cinfo = Context_Info()  

	IF EXISTS (	SELECT 1 
				FROM dbo.EXM_TriggerControl
				WHERE code = @Cinfo
					AND SYSTEM_USER = username 
					AND GETDATE() BETWEEN DateCreated and Expires 
					AND AffectedTriggerType = 'CDF')
	BEGIN
		PRINT 'Trigger Muted' 
		RETURN  
	END 

	DECLARE @HEARING_TABLE	INT
	DECLARE @UPDATED_RECORD	INT

	SET @HEARING_TABLE = 47
	SET @UPDATED_RECORD = 2

	SET NOCOUNT ON;

	INSERT INTO dbo.EXMCDF_Start (Employee_ID, Record_Date, Record_Time, Org2_ID, Org9_ID, Record_Type_ID, Record_Status_ID)
		SELECT	I.EMPLOYEE_ID
				, I.TEST_DATE
				, I.TEST_TIME 
				, H.ORG2_ID
				, H.ORG9_ID
				, @HEARING_TABLE
				, @UPDATED_RECORD
			FROM INSERTED I
				INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.EMPLOYEE_ID
										AND H.TEST_DATE = I.TEST_DATE
										AND H.TEST_TIME = I.TEST_TIME
				INNER JOIN DELETED D ON I.EMPLOYEE_ID = D.EMPLOYEE_ID 
									AND I.TEST_DATE = D.TEST_DATE 
									AND I.TEST_TIME = D.TEST_TIME
			WHERE EXISTS(	SELECT 1 
							FROM dbo.EXMCDF_Control C
								INNER JOIN dbo.EXMCDF_Control_Facility CF on C.ID = CF.Control_ID
								INNER JOIN dbo.EXMCDF_Control_Record_Type CRT on C.ID = CRT.Control_ID
							WHERE C.Client_Org2 = H.ORG2_ID
								AND CRT.Record_Type_ID = @HEARING_TABLE
								AND (CF.Org9_id = 'ALL' OR CF.Org9_ID = H.ORG9_ID) 
								AND GETDATE() BETWEEN C.Start_Date and coalesce(C.End_Date, '99991231'))
				AND (UPDATE(Left_STS) AND (I.Left_STS <> D.Left_STS))
					OR (UPDATE(Right_STS) AND (I.Right_STS <> D.Right_STS))
					OR (UPDATE(Left_PR) AND (I.Left_PR <> D.Left_PR))
					OR (UPDATE(Right_PR) AND (I.Right_PR <> D.Right_PR))
					OR (UPDATE(Date_Work_Relatedness_Evaluation_Received) AND (I.Date_Work_Relatedness_Evaluation_Received <> D.Date_Work_Relatedness_Evaluation_Received))
	
END
