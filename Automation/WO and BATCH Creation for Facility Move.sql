USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE	PROCEDURE [dbo].[up_EXM_CopyFacility_V6] 
(
	@SOURCE_ORG2_ID		VARCHAR(12)	= NULL
	, @SOURCE_ORG9_ID	VARCHAR(12)	= NULL
	, @DESTIN_ORG2_ID	VARCHAR(12)	= NULL
	, @DESTIN_ORG9_ID	VARCHAR(12)	= NULL
	, @CopyOrCheck		VARCHAR(12)	= NULL -- COPY or CHECK
)
AS 
-- =============================================================================================================
-- Author:		Randy
-- Created:		03/05/2021
-- 
-- This allows you to set the source server and database to copy from.
-- Destination is the current database.  (Both must be DataPipe schema)
-- Creates WO and Batch for Facility Copy then executes the dbo.up_EXM_CopyFacility_V5 store procedure
-- 
-- =============================================================================================================
BEGIN

SET XACT_ABORT on

	DECLARE	@DESTIN_ORG9_NAME	VARCHAR(50)
	DECLARE @VAR_WO_No			VARCHAR(20)
	DECLARE @VAR_ServiceStart	DATETIME
	DECLARE @VAR_ServiceEnd		DATETIME
	DECLARE @VAR_ServiceType	VARCHAR(20)
	DECLARE @VAR_RegionNo		VARCHAR(20)
	DECLARE @VAR_CurrentUser	VARCHAR(20)

	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'
	SET @VAR_CurrentUser	= 'FACILITY COPY'

	IF @CopyOrCheck = 'CHECK'
	BEGIN
		SELECT	@DESTIN_ORG9_ID = ORG_ID	
				, @DESTIN_ORG9_NAME = ORG_NAME
		FROM dbo.EXM_ORGINFO 
		WHERE ORG_ID = @DESTIN_ORG9_ID

		SELECT 'Destination Facility ' + @DESTIN_ORG9_NAME + ' (' + @DESTIN_ORG9_ID + ') exits in Hydra'
		EXEC dbo.up_EXM_CopyFacility_V5 null, null, null, @CopyOrCheck, @SOURCE_ORG2_ID, @SOURCE_ORG9_ID, @DESTIN_ORG2_ID, @DESTIN_ORG9_ID
	END
	ELSE
	BEGIN
		--========================================================================================================================================
		-- Create new WO
		--========================================================================================================================================
		PRINT 'Create New WO for ' + @DESTIN_ORG9_ID

		-- Get the Region Number based on the Customer
		SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
								FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
									INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
								WHERE RR.type = 'CUSTOMER'
									AND RR.target = @DESTIN_ORG2_ID
									AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
									AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
								ORDER BY RM.priority 
										, RM.date_start desc)

		IF @VAR_RegionNo IS NULL
		BEGIN
			-- Get the Region Number based on the Company
			SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
									FROM EXM_NAVISION.dbo.Examinetics$region_rule RR
										INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
									WHERE RR.type = 'COMPANY'
										AND RR.target = @DESTIN_ORG2_ID
										AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
										AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
									ORDER BY RM.priority 
											, RM.date_start desc)
		END
			
		IF @VAR_RegionNo IS NULL
		BEGIN
			-- Get the Region Number based on the ZIPCODE
			SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
									FROM EXM_NAVISION.dbo.Examinetics$Customer C 
										INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
												INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
											ON RR.target = C.[Post Code]
												AND RR.type = 'ZIPCODE'
												AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
												AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
									WHERE C.company_no = @DESTIN_ORG2_ID
									ORDER BY RM.priority 
											, RM.date_start desc)
		END

		IF @VAR_RegionNo IS NULL
		BEGIN
			-- Get the Region Number based on the STATE
			SET @VAR_RegionNo = (	SELECT TOP 1 RR.region_no
									FROM EXM_NAVISION.dbo.Examinetics$Customer C
										INNER JOIN EXM_NAVISION.dbo.Examinetics$region_rule RR 
												INNER JOIN EXM_NAVISION.dbo.Examinetics$region_mgmt RM ON RM.region_no = RR.region_no
											ON RR.target = C.County
												AND RR.type = 'STATE'
												AND COALESCE(NULLIF(RM.date_start, '17530101'), '99991231') <= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
												AND COALESCE(NULLIF(RM.date_stop, '17530101'), '99991231') > CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
									WHERE C.company_no = @DESTIN_ORG2_ID
									ORDER BY RM.priority 
											, RM.date_start desc)
		END

		IF @VAR_RegionNo IS NULL
		BEGIN
			SET @VAR_RegionNo = ''
		END

		-- dbo.[Examinetics$Work Order Header]
		PRINT 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @DESTIN_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_WO_No OUTPUT
		PRINT @VAR_WO_No

		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @DESTIN_ORG9_ID 

		EXEC dbo.up_EXM_WorkorderLineInsert_DMS_5034_Only @VAR_WO_No, @DESTIN_ORG9_ID
/*
		--=======================================================================================================================================================
		-- Batch Creation
		--=======================================================================================================================================================
		PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
		BEGIN TRANSACTION
		
		DECLARE @BatchCount				INT 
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
					, 'FACILITY COPY AND MERGE'		AS DESCRIPTION
					, @VAR_WO_No					AS WO_No
					,'OTHER'						AS Source_Type
					, 'COPY FROM COMPANY:' + @SOURCE_ORG2_ID + 'FACILITY:' + @SOURCE_ORG9_ID AS Source_Detail
					, @DESTIN_ORG2_ID				AS Company_No
		COMMIT
*/
		EXEC dbo.up_EXM_CopyFacility_V5 @VAR_WO_No, null, null, @CopyOrCheck, @SOURCE_ORG2_ID, @SOURCE_ORG9_ID, @DESTIN_ORG2_ID, @DESTIN_ORG9_ID

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
		SET Closed = 1
			, date_closed = @VAR_ServiceEnd
			, Status = 'CLOSED'
			, Modified_By = 'FACILITY.COPY'
			, Modified_Date = @VAR_ServiceEnd 
		WHERE No_ = @VAR_WO_No

		PRINT 'Facility copy successful - WO ' + @VAR_WO_No
	END
END