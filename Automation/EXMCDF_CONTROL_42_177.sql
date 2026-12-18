USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_38]    Script Date: 10/9/2025 12:04:06 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO





-- ================================================================================================================================
-- Author:		Randy Frain
-- Create date: 10/16/2025
-- Description:	Stored procedure to process Associated Electric Cooperative (AECI) ARespirator Clearance Determination Letters.
-- =================================================================================================================================


ALTER PROC [dbo].[EXMCDF_CONTROL_42_177]
AS
BEGIN

DECLARE @ControlID			INT			; SET @ControlID = 42
DECLARE @RecordTypeID		INT			; SET @RecordTypeID = 177
DECLARE @DestinationID		INT	
DECLARE @Format_ID			INT		
DECLARE @Start_DateTime		DATETIME	; SET @Start_DateTime = GETDATE()
DECLARE @Execute_Log_ID		INT
DECLARE @Path				VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @PathAndFilename	VARCHAR(355)

IF EXISTS (SELECT 1 FROM dbo.EXMCDF_Control WHERE ID = @ControlID AND GETDATE() BETWEEN Start_Date AND COALESCE(END_Date, '99991231'))
	BEGIN
		SELECT	@DestinationID = Destination_ID
				, @Format_ID = Format_ID
		FROM dbo.EXMCDF_Control
		WHERE ID = @ControlID

		--=========================================================================================================================================================================
		-- Insert starting record into dbo.EXMCDF_Execute_Log
		--=========================================================================================================================================================================
		INSERT INTO dbo.EXMCDF_Execute_Log (CDF_ID, Record_Type_ID, Destination_id, Format_id, Start_DateTime)
			VALUES(@ControlID, @RecordTypeID, @DestinationID, @Format_id, @Start_DateTime)
		SET @Execute_Log_ID = @@IDENTITY		
		
		--===========================================================================================================================
		-- INSERT INTO dbo.EXMCDF_Record_Log
		--===========================================================================================================================
		INSERT INTO dbo.EXMCDF_Record_Log (Execute_Log_ID, Record_id)
			SELECT DISTINCT @Execute_Log_ID AS Execute_Log_ID
					, S.START_RECORD_ID
			FROM dbo.EXMCDF_START_STATUS S
				INNER JOIN dbo.EXM_Clearance C
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.BATCH_ID
					ON C.EMPLOYEE_ID = S.Employee_ID
					AND C.TEST_DATE = S.Record_Date
					AND C.TEST_TIME = S.Record_Time
			WHERE S.CDF_ID = @ControlID
				AND S.Record_Type_ID = @RecordTypeID
				AND S.isLiveStartRecord = 1
				AND S.isLastStartRecord = 1
				AND S.isDelayExpired = 1
				AND S.isPersDeleted = 0
				AND S.isTerminal = 0
				AND S.Record_Date >= S.Start_Date
				AND S.Log_DateTime >= '2025-01-1'
				AND B.WO_No IS NOT NULL


	--===========================================================================================================================
	-- Execute MP3200P_ClearanceLetter subcription saving graphs under "\\mercator\CDF\OutGoing\AECI" folder
	--===========================================================================================================================
	EXEC ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='7A64EF3B-22C8-4B84-A9B3-D21D9AC339D5'
/*
	DECLARE @ControlID		INT
	DECLARE @RecordTypeID	INT

	SET @ControlID		= 42
	SET @RecordTypeID	= 177
	
	SELECT	S.Employee_ID
			, B.WO_No
			, S.Record_Date + S.Record_Time AS TEST_DATETIME
			, 'EMPLOYER' AS PARM_USAGE
			, 'eng'		AS PARM_LANGUAGE
			, 1			AS PARM_RUN
			, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Respirator Clearance Determination Letters' AS FileName
			, D.[Path]	AS [Path]
			, 'pdf'		AS RenderFormat
			, 'TPA\svcSSRS-ClientReport'	AS UserName
			, 'R638Drs3aQ'		AS Password
	FROM dbo.EXMCDF_Start S
		INNER JOIN dbo.EXMCDF_Control CDF 
				INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
			ON CDF.ID = @ControlID
		INNER JOIN
			(
				SELECT Record_id
				FROM dbo.EXMCDF_Record_Log
				WHERE Execute_Log_ID = (SELECT MAX(ID) FROM dbo.EXMCDF_Execute_Log WHERE CDF_ID = @ControlID AND Record_Type_ID = @RecordTypeID AND End_DateTime IS NULL)
			) R ON R.Record_id = S.ID
		INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = S.Employee_ID
								AND C.Test_Date = S.Record_Date
								AND C.Test_Time = S.Record_Time
								AND C.Review_Category_ID = 2
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
*/
	END
END
GO