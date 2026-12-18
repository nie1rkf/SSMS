USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_LHI_Upload]    Script Date: 9/6/2017 2:26:40 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




-- =============================================
-- Author:		Julia York
-- Create date: 10/17/2012
-- Description:	Stored procedure to process LHI Feed
-- =============================================
--	Modification History
--		11/15/2012 (Eric D. Deyo)
--			1.	Changed value used for RIGHT_1KHZRT from what LHI provides to RIGHT_1KHZ.  Per C. Bloyer, LHI does not provide the retest value so default to the primary right ear 1KHz
--      06/26/13  Modified Serial Numbering for Batch and Personnel
--      08/13/13  (JY)  Don't insert if test record including thresholds are a duplicate
--						Org1 default to Examinetics
--						Employment Stats default to Active
--						Gender lowercase						
--		12/16/13  (JY)  Default to Male if not M or F.
--      04/04/14  (JY)	Created temp table to speed up holding tank updates	
--      05/02/14  (JY)  Added instrument id 	
--		06/12/14  (JY)	Error on future dates	-- error 256		
--		06/30/14  (GG)  Fix for TestType data coming in from LHI...
--		07/14/14  (JY)	Update dob if dob IS NULL or 1/1/1970	
--      01/27/15  (JY)  Default  HCP (Marital Status) to 'Yes'
-- =============================================
-- =============================================
CREATE PROCEDURE [dbo].[up_EXM_LHI_Upload]
	@PARM_FileName		NVARCHAR(128)
	, @PARM_CompanyNo	VARCHAR(20)
AS
BEGIN
	-- ======================================================================================================================
	-- Status Codes
	--	0		=
	--	2		= Future test date (not loaded)
	--	4		= Duplicate record in file
	-- 	8		= Missing LHI AIMKEY and ORDER_ID for UP(100500) test
	--	16		= SECOND_ID is missing
	--	32		= Missing First or Last name
	--	64		= New Employee added to Personnel Table
	--	128		= Duplicate record in database
	--	256		= 
	-- >= 16384	= Do not reuse - records manually set
	-- ======================================================================================================================

	SET NOCOUNT ON;

	DECLARE	@VAR_TestLocation varchar(20) 
	DECLARE	@VAR_CompanyNo varchar(20)
	DECLARE @VAR_CurrentUser varchar(20)
	DECLARE @Vendor_ID int
	DECLARE @Ref_AimKey int
	DECLARE @Ref_OrderId int
	DECLARE @INT_SecondIdLength int
	DECLARE	@Date_DefaultTestTime datetime

	SET	@VAR_CompanyNo		= @PARM_CompanyNo
	SET	@VAR_CurrentUser	= 'LHI_Feed'
	SET	@Vendor_ID			= (SELECT vendor_id FROM dbo.EXM_Vendor WHERE Vendor_Name = 'LHI')
	SET	@Ref_AimKey			= (SELECT RefType_ID FROM dbo.EXM_VendorTestRefType WHERE Name = 'UP-AIMKey')
	SET	@Ref_OrderId		= (SELECT RefType_ID FROM dbo.EXM_VendorTestRefType WHERE Name = 'LHI-OrderID')
	SET	@Date_DefaultTestTime = '1900-01-01 00:00:00.000'

	-- Set Test Location
	IF @PARM_CompanyNo = '100500' 
	BEGIN
	  SET @VAR_TestLocation = 'UP'
	  SET @INT_SecondIdLength = 8
	END

	IF @PARM_CompanyNo = '102457'
	BEGIN
	  SET @VAR_TestLocation = 'BNSF'
	  SET @INT_SecondIdLength = 7
	END

	IF @PARM_CompanyNo = '110390'
	BEGIN  
	  SET @VAR_TestLocation = 'CSX'
	  SET @INT_SecondIdLength = 6
	END

	-- Update testing location
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET	 TestLocationCode = 'CSX'
	WHERE sourcefilename = @PARM_FileName 
		AND TestLocationCode = 'CSXFRA'

	--=======================================================================================================================
	-- Instrument ID's updates and additions
	--=======================================================================================================================
	-- Update known Instrument ID'S
	UPDATE  LHI
	SET	Instrument_Id = I.instrument_id
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN dbo.Instrument I ON LHI.audiometermodel = I.make_model 
								AND LHI.audiometermake = I.location 
								AND LHI.audiometerserialnumber = I.serial_number
	WHERE LHI.testlocationcode = @VAR_TestLocation 
		AND LHI.SourceFileName = @PARM_FileName 
		AND LHI.ProcessedDate IS NULL
		AND LHI.ProcessedStatus IS NULL
		AND LHI.Instrument_Id IS NULL

	--=======================================================================================================================
	-- If instrument does not exist, create
	IF OBJECT_ID('tempdb..#TMP_NEW_INSTRUMENT') IS NOT NULL
		DROP TABLE #TMP_NEW_INSTRUMENT

	CREATE TABLE #TMP_NEW_INSTRUMENT
	(
		[ID]						INT IDENTITY(1,1) NOT NULL
		, [INSTRUMENT_ID]			VARCHAR(12)	NULL
		, [MOD_USR_NAME]			VARCHAR(20) NULL
		, [MOD_DATE_TIME]			DATETIME	NULL
		, [MASTER_FORM_ID]			VARCHAR(12) NULL
		, [MAKE_MODEL]				VARCHAR(20) NULL
		, [SERIAL_NUMBER]			VARCHAR(20) NULL
		, [CAL_INTERVAL]			INT			NULL
		, [INSTRUMENT_TYPE]			VARCHAR(8)	NULL
		, [LOCATION]				VARCHAR(20) NULL
		, [LAST_CALIBRATED_DATE]	DATETIME	NULL
		, [NOTE]					TEXT		NULL
		, [ORG2_ID]					VARCHAR(12) NULL
	)

	INSERT INTO #TMP_NEW_INSTRUMENT ([MOD_USR_NAME], [MOD_DATE_TIME], [MASTER_FORM_ID], [MAKE_MODEL], [SERIAL_NUMBER]
									, [CAL_INTERVAL], [INSTRUMENT_TYPE], [LOCATION], [LAST_CALIBRATED_DATE], [NOTE], [ORG2_ID])
		SELECT	DISTINCT @VAR_CurrentUser			AS MOD_USR_NAME
				, GETDATE()							AS MOD_DATE_TIME
				,'Hearing'							AS MASTER_FORM_ID
				, RIGHT(AudiometerModel, 20)		AS MAKE_MODEL
				, RIGHT(AudiometerSerialNumber, 20)	AS SERIAL_NUMBER
				, NULL								AS CAL_INTERVAL
				, 'Audio'							AS INSTRUMENT_TYPE
				, RIGHT(AudiometerMake, 20)			AS LOCATION
				, CONVERT(DATETIME, Audiometercalibrationdate) AS LAST_CALIBRATED_DATE
				, NULL								AS NOTE
				, NULL								AS ORG2_ID
		FROM dbo.EXMCDF_LHI_DataImport
		WHERE TestLocationCode = @VAR_TestLocation
			AND SourceFileName = @PARM_FileName 
			AND ProcessedDate IS NULL
			AND ProcessedStatus IS NULL
			AND Instrument_Id IS NULL
			AND AudiometerModel IS NOT NULL 
			AND AudiometerSerialNumber IS NOT NULL 
			AND Audiometermake IS NOT NULL

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_INSTRUMENT)
	BEGIN
		BEGIN TRANSACTION
		DECLARE @CountInstrument INT 
		DECLARE @CurrentNumberOUTInstrument INT
		DECLARE @NewSerialNumberLowInstrument INT
		SET @CountInstrument = (SELECT count(*) FROM #TMP_NEW_INSTRUMENT)

		EXEC dbo.up_EXM_GETSerialNumber 'INSTRUMENT', @CountInstrument, @CurrentNumberOUTInstrument OUTPUT

		IF @CurrentNumberOUTInstrument <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new INSTRUMENT.' 
			RETURN
		END

		SET @NewSerialNumberLowInstrument = @CurrentNumberOUTInstrument - (@CountInstrument - 1)
		
		UPDATE #TMP_NEW_INSTRUMENT 
		SET INSTRUMENT_ID = @NewSerialNumberLowInstrument + (ID - 1)

		INSERT INTO dbo.INSTRUMENT (INSTRUMENT_ID, MOD_USR_NAME, MOD_DATE_TIME, MASTER_FORM_ID, MAKE_MODEL, SERIAL_NUMBER
									, CAL_INTERVAL, INSTRUMENT_TYPE, LOCATION, LAST_CALIBRATED_DATE, NOTE, ORG2_ID)	
			SELECT	INSTRUMENT_ID
					, MOD_USR_NAME
					, MOD_DATE_TIME
					, MASTER_FORM_ID
					, MAKE_MODEL
					, SERIAL_NUMBER
					, CAL_INTERVAL
					, INSTRUMENT_TYPE
					, LOCATION
					, LAST_CALIBRATED_DATE
					, NOTE
					, ORG2_ID
			FROM #TMP_NEW_INSTRUMENT
		COMMIT
	END

	--=======================================================================================================================
	-- Update known Instrument ID's
	UPDATE  LHI
	SET	LHI.Instrument_id = I.INSTRUMENT_ID
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN dbo.Instrument I ON LHI.audiometermodel = I.MAKE_MODEL
								AND LHI.Audiometermake = I.LOCATION
								AND LHI.Audiometerserialnumber = I.SERIAL_NUMBER
	WHERE LHI.TestLocationCode = @VAR_TestLocation
		AND LHI.SourceFileName = @PARM_FileName
		AND LHI.ProcessedDate IS NULL
		AND LHI.ProcessedStatus IS NULL

	--=======================================================================================================================
	-- Update calibration dates
	UPDATE I
	SET	I.LAST_CALIBRATED_DATE = CONVERT(DATETIME, LHI.AudiometerCalibrationDate)
		, I.MOD_USR_NAME = @VAR_CurrentUser
		, I.MOD_DATE_TIME = GETDATE()
	FROM dbo.INSTRUMENT I
		INNER JOIN dbo.EXMCDF_LHI_DataImport LHI ON LHI.Instrument_Id = I.INSTRUMENT_ID
	WHERE LHI.TestLocationCode = @VAR_TestLocation 
		AND LHI.SourceFileName = @PARM_FileName 
		AND LHI.ProcessedDate IS NULL
     	AND LHI.ProcessedStatus IS NULL
		AND I.LAST_CALIBRATED_DATE < CONVERT(DATETIME, LHI.Audiometercalibrationdate)
		AND CONVERT(DATETIME, AudiometerCalibrationDate) < CONVERT(DATETIME, TestDate)
		AND CONVERT(DATETIME, AudiometerCalibrationDate) < GETDATE()
		AND LHI.Instrument_Id IS NOT NULL
		AND LHI.Audiometercalibrationdate IS NOT NULL
	--=======================================================================================================================
	-- END Instrument ID's updates and additions
	--=======================================================================================================================

	--=======================================================================================================================
	--Update holding tank statuses
	--=======================================================================================================================
	IF OBJECT_ID('tempdb..#TMP_Hold') IS NOT NULL
		DROP TABLE #TMP_Hold

	CREATE TABLE #TMP_Hold 
	(
		[ID] [bigint] IDENTITY(1,1) NOT NULL,
		[LoadedDate] [datetime] NULL DEFAULT (getdate()),
		[ProcessedDate] [datetime] NULL,
		[ProcessedStatus] [int] NULL,
		[EMPLOYEE_ID] [varchar](25) NULL,
		[SourceFileName] [nvarchar](128) NOT NULL,
		[EXM_Test_Time] [datetime] NULL,
		[ExamineticsSnd_Id] [numeric](20, 0) NOT NULL,
		[Order_ID] [nvarchar](20) NULL,
		[NationalID] [nvarchar](11) NULL,
		[EmployeeID] [nvarchar](11) NULL,
		[LastName] [nvarchar](32) NULL,
		[FirstName] [nvarchar](32) NULL,
		[MiddleInitial] [nvarchar](32) NULL,
		[Sex] [nvarchar](1) NULL,
		[BirthDate] [nvarchar](10) NULL,
		[AgeatTest] [nvarchar](2) NULL,
		[Phone] [nvarchar](20) NULL,
		[AIMKey] [nvarchar](30) NULL,
		[MailingAddress] [nvarchar](50) NULL,
		[MailingCity] [nvarchar](32) NULL,
		[MailingState] [nvarchar](2) NULL,
		[MailingPostalCode] [nvarchar](10) NULL,
		[Test_Id] [numeric](20, 0) NULL,
		[TestType] [nvarchar](10) NULL,
		[TestDate] [nvarchar](10) NULL,
		[TesterName] [nvarchar](25) NULL,
		[TesterCert] [nvarchar](25) NULL,
		[CustomerId] [nvarchar](15) NULL,
		[ClinicCode] [nvarchar](5) NULL,
		[CompanyCode] [nvarchar](3) NULL,
		[TestLocationCode] [nvarchar](20) NULL,
		[LEOtoscopics] [nvarchar](20) NULL,
		[LE500HZ] [nvarchar](2) NULL,
		[LE1KHZ] [nvarchar](2) NULL,
		[LE2KHZ] [nvarchar](2) NULL,
		[LE3KHZ] [nvarchar](2) NULL,
		[LE4KHZ] [nvarchar](2) NULL,
		[LE6KHZ] [nvarchar](2) NULL,
		[LE8KHZ] [nvarchar](2) NULL,
		[REOtoscopics] [nvarchar](20) NULL,
		[RE500HZ] [nvarchar](2) NULL,
		[RE1KHZ] [nvarchar](2) NULL,
		[RE2KHZ] [nvarchar](2) NULL,
		[RE3KHZ] [nvarchar](2) NULL,
		[RE4KHZ] [nvarchar](2) NULL,
		[RE6KHZ] [nvarchar](2) NULL,
		[RE8KHZ] [nvarchar](2) NULL,
		[AudiometerMake] [nvarchar](50) NULL,
		[AudiometerModel] [nvarchar](50) NULL,
		[AudiometerSerialNumber] [nvarchar](20) NULL,
		[AudiometerCalibrationDate] [nvarchar](10) NULL,
		[HearingLoss] [nvarchar](1) NULL,
		[HearingTested] [nvarchar](1) NULL,
		[RelativeLoss] [nvarchar](1) NULL,
		[WorkNoise] [nvarchar](1) NULL,
		[DizzinessBalance] [nvarchar](1) NULL,
		[RingingRoaring] [nvarchar](1) NULL,
		[ExcessiveWax] [nvarchar](1) NULL,
		[AchesDrainage] [nvarchar](1) NULL,
		[FirearmsExposure] [nvarchar](1) NULL,
		[HeadInjury] [nvarchar](1) NULL,
		[PrescriptionDrugs] [nvarchar](1) NULL,
		[NoisyHobbies] [nvarchar](1) NULL,
		[MilitaryService] [nvarchar](1) NULL,
		[EarProtectionUsed] [nvarchar](1) NULL,
		[RecentNoiseExposure] [nvarchar](1) NULL,
		[RecentCold] [nvarchar](1) NULL,
		[RecentPhysicianVisit] [nvarchar](1) NULL,
		[Instrument_id] [varchar](12) NULL)

	INSERT INTO #TMP_HOLD
				(LoadedDate, ProcessedDate, ProcessedStatu, EMPLOYEE_ID, SourceFileName, EXM_Test_Time, ExamineticsSnd_Id, Order_ID, NationalID, EmployeeID, LastName, FirstName, MiddleInitial
				, Sex, BirthDate, AgeatTest, Phone, AIMKey, MailingAddress, MailingCity, MailingState, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert, CustomerId, ClinicCode
				, CompanyCode, TestLocationCode, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
				, AudiometerMake, AudiometerModel, AudiometerSerialNumber, AudiometerCalibrationDate, HearingLoss , HearingTested , RelativeLoss , WorkNoise , DizzinessBalance , RingingRoaring 
				, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit, Instrument_id)
		SELECT	L.LoadedDate 
				, L.ProcessedDate 
				, L.ProcessedStatus 
				, L.EMPLOYEE_ID
				, L.SourceFileName
				, L.EXM_Test_Time 
				, L.ExamineticsSnd_Id
				, L.Order_ID
				, L.NationalID
				, L.EmployeeID
				, L.LastName
				, L.FirstName
				, L.MiddleInitial
				, L.Sex 
				, L.BirthDate
				, L.AgeatTest
				, L.Phone
				, L.AIMKey
				, L.MailingAddress
				, L.MailingCity
				, L.MailingState
				, L.MailingPostalCode
				, L.Test_Id
				, L.TestType
				, L.TestDate
				, L.TesterName
				, L.TesterCert
				, L.CustomerId
				, L.ClinicCode
				, L.CompanyCode
				, L.TestLocationCode
				, L.LEOtoscopics
				, L.LE500HZ
				, L.LE1KHZ
				, L.LE2KHZ
				, L.LE3KHZ
				, L.LE4KHZ
				, L.LE6KHZ
				, L.LE8KHZ
				, L.REOtoscopics
				, L.RE500HZ
				, L.RE1KHZ
				, L.RE2KHZ
				, L.RE3KHZ
				, L.RE4KHZ
				, L.RE6KHZ
				, L.RE8KHZ
				, L.AudiometerMake
				, L.AudiometerModel
				, L.AudiometerSerialNumber
				, L.AudiometerCalibrationDate
				, L.HearingLoss 
				, L.HearingTested 
				, L.RelativeLoss 
				, L.WorkNoise 
				, L.DizzinessBalance 
				, L.RingingRoaring 
				, L.ExcessiveWax 
				, L.AchesDrainage 
				, L.FirearmsExposure 
				, L.HeadInjury 
				, L.PrescriptionDrugs 
				, L.NoisyHobbies 
				, L.MilitaryService 
				, L.EarProtectionUsed 
				, L.RecentNoiseExposure 
				, L.RecentCold 
				, L.RecentPhysicianVisit
				, L.Instrument_id
		FROM dbo.EXMCDF_LHI_DataImport L
			INNER JOIN dbo.EXMCDF_LHI_DataImport_CSX_Holding H ON H.NationalID = L.NationalID 	
															AND H.LastName = L.LastName 
															AND H.FirstName = L.FirstName 
															AND H.TestDate = L.TestDate 
															AND COALESCE(NULLIF(LTRIM(H.TestType), ''), 'A')  = COALESCE(NULLIF(LTRIM(L.TestType), ''), 'A') 
															AND H.LEOtoscopics = L.LEOtoscopics 
															AND H.LE500HZ = L.LE500HZ 
															AND H.LE1KHZ = L.LE1KHZ 
															AND H.LE2KHZ = L.LE2KHZ 
															AND H.LE3KHZ = L.LE3KHZ 
															AND H.LE4KHZ = L.LE4KHZ 
															AND H.LE6KHZ = L.LE6KHZ 
															AND H.LE8KHZ = L.LE8KHZ 
															AND H.REOtoscopics = L.REOtoscopics 
															AND H.RE500HZ = L.RE500HZ 
															AND H.RE1KHZ = L.RE1KHZ 
															AND H.RE2KHZ = L.RE2KHZ 
															AND H.RE3KHZ = L.RE3KHZ 
															AND H.RE4KHZ = L.RE4KHZ 
															AND H.RE6KHZ = L.RE6KHZ 
															AND H.RE8KHZ = L.RE8KHZ
		WHERE L.EMPLOYEE_ID IS NOT NULL 
			AND L.ProcessedDate IS NOT NULL 
			AND L.ProcessedStatus <> 4096
			AND (H.ProcessedDate <> L.ProcessedDate OR H.ProcessedStatus <> L.ProcessedStatus)

	UPDATE H
	SET	H.Employee_id = L.EMPLOYEE_ID
		, H.ProcessedDate = L.ProcessedDate
		, H.Processedstatus = L.ProcessedStatus		
	FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding H
		INNER JOIN #TMP_Hold L ON L.NationalID = H.NationalID 	
							AND L.LastName = H.LastName 
							AND L.FirstName = H.FirstName 
							AND L.TestDate = H.TestDate 
							AND COALESCE(NULLIF(LTRIM(L.TestType), ''), 'A')  = COALESCE(NULLIF(LTRIM(H.TestType), ''), 'A') 
							AND L.LEOtoscopics = H.LEOtoscopics 
							AND L.LE500HZ = H.LE500HZ 
							AND L.LE1KHZ = H.LE1KHZ 
							AND L.LE2KHZ = H.LE2KHZ 
							AND L.LE3KHZ = H.LE3KHZ 
							AND L.LE4KHZ = H.LE4KHZ 
							AND L.LE6KHZ = H.LE6KHZ 
							AND L.LE8KHZ = H.LE8KHZ 
							AND L.REOtoscopics = H.REOtoscopics 
							AND L.RE500HZ = H.RE500HZ 
							AND L.RE1KHZ = H.RE1KHZ 
							AND L.RE2KHZ = H.RE2KHZ 
							AND L.RE3KHZ = H.RE3KHZ 
							AND L.RE4KHZ = H.RE4KHZ 
							AND L.RE6KHZ = H.RE6KHZ 
							AND L.RE8KHZ = H.RE8KHZ
							AND L.TestLocationCode = 'CSX'
	WHERE L.EMPLOYEE_ID IS NOT NULL 
		AND L.Processeddate IS NOT NULL 
		AND COALESCE(L.processedstatus, 0) <> 4096
		AND (H.Processeddate <> L.Processeddate OR H.Processedstatus <> L.Processedstatus)
	--=======================================================================================================================
	-- END Update holding tank statuses
	--=======================================================================================================================

	--=======================================================================================================================
	-- Error Checking
	--=======================================================================================================================
	--	2	= Future test date (not loaded)
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET Processeddate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 2
	WHERE Sourcefilename = @PARM_FileName 
		AND COALESCE(ProcessedStatus, 0) <> 4096
		AND TestDate > GETDATE()	

	--=======================================================================================================================
	-- 4	= Duplicate record in file
	UPDATE L
	SET	Processeddate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 4
	FROM dbo.EXMCDF_LHI_DataImport L
		INNER JOIN
			(
				SELECT  Lastname, FirstName, Sourcefilename, TestLocationCode, LEOtoscopics, COALESCE(NULLIF(LTRIM(TestType), ''), 'A') AS TestType
						, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
				FROM dbo.EXMCDF_LHI_DataImport
				WHERE SourceFileName = @PARM_FileName
				GROUP BY Lastname, FirstName, Sourcefilename, TestLocationCode, LEOtoscopics, COALESCE(NULLIF(LTRIM(TestType), ''), 'A')
						, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
				HAVING COUNT(LastName) > 1
			) DUP ON DUP.Lastname =  L.Lastname 
					AND DUP.FirstName =  L.FirstName 
					AND DUP.Sourcefilename = L.Sourcefilename  
					AND DUP.TestLocationCode = L.TestLocationCode 
					AND DUP.LEOtoscopics = L.LEOtoscopics 
					AND COALESCE(NULLIF(LTRIM(DUP.TestType),''),'A') = COALESCE(NULLIF(LTRIM(L.TestType),''),'A') 
					AND DUP.LE500HZ = L.LE500HZ 
					AND DUP.LE1KHZ = L.LE1KHZ 
					AND DUP.LE2KHZ = L.LE2KHZ 
					AND DUP.LE3KHZ = L.LE3KHZ 
					AND DUP.LE4KHZ = L.LE4KHZ 
					AND DUP.LE6KHZ = L.LE6KHZ 
					AND DUP.LE8KHZ = L.LE8KHZ 
					AND DUP.REOtoscopics = L.REOtoscopics 
					AND DUP.RE500HZ = L.RE500HZ 
					AND DUP.RE1KHZ = L.RE1KHZ 
					AND DUP.RE2KHZ = L.RE2KHZ 
					AND DUP.RE3KHZ = L.RE3KHZ 
					AND DUP.RE4KHZ = L.RE4KHZ 
					AND DUP.RE6KHZ = L.RE6KHZ 
					AND DUP.RE8KHZ = L.RE8KHZ
			WHERE L.ID NOT IN (SELECT MIN(ID)
							FROM dbo.EXMCDF_LHI_DataImport
							GROUP BY Lastname, FirstName, Sourcefilename, TestLocationCode, LEOtoscopics, COALESCE(NULLIF(LTRIM(TestType), ''), 'A')
									, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
							HAVING COUNT(Lastname) > 1) 
				AND L.SourceFileName = @PARM_FileName
				AND COALESCE(ProcessedStatus, 0) <> 4096

 	--=======================================================================================================================
	 --Move to Holding Tank
	INSERT INTO dbo.EXMCDF_LHI_DataImport_CSX_Holding
			(LoadedDate, ProcessedDate, ProcessedStatus, EMPLOYEE_ID, SourceFileName, ExamineticsSnd_Id, Order_ID, NationalID, EmployeeID, LastName, FirstName, MiddleInitial
			, Sex, BirthDate, AgeatTest, Phone, AIMKey,	MailingAddress, MailingCity, MailingState, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert
			, CustomerId, ClinicCode, CompanyCode, TestLocationCode, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics
			, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ, AudiometerMake, AudiometerModel, AudiometerSerialNumber, AudiometerCalibrationDate
			, HearingLoss, HearingTested, RelativeLoss, WorkNoise, DizzinessBalance, RingingRoaring, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs
			, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit, instrument_id)
		SELECT LoadedDate, ProcessedDate, ProcessedStatus, EMPLOYEE_ID, SourceFileName, ExamineticsSnd_Id, Order_ID, NationalID, EmployeeID, LastName, FirstName, MiddleInitial
				, Sex, BirthDate, AgeatTest, Phone, AIMKey, MailingAddress, MailingCity, MailingState, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert
				, CustomerId, ClinicCode, CompanyCode, TestLocationCode, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics
				, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ, AudiometerMake, AudiometerModel, AudiometerSerialNumber, AudiometerCalibrationDate
				, HearingLoss, HearingTested, RelativeLoss, WorkNoise, DizzinessBalance, RingingRoaring, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs
				, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit,  instrument_id
		FROM dbo.EXMCDF_LHI_DataImport
		WHERE Sourcefilename = @PARM_FileName 
			AND TestLocationCode = 'CSX' 
			AND NULLIF(EmployeeID,'') IS NULL 
			AND ProcessedDate IS NULL
			AND COALESCE(ProcessedStatus, 0) = 0
			AND (LastName + '|' + FirstName + '|' + BirthDate + '|' + COALESCE(NULLIF(LTRIM(TestType),''),'A')+ '|' + TestDate + '|' 
				+ LEOtoscopics + '|' + LE500HZ + '|' + LE1KHZ + '|' + LE2KHZ + '|' + LE3KHZ + '|' + LE4KHZ + '|' + LE6KHZ + '|' + LE8KHZ+'|'
				+ REOtoscopics + '|' + RE500HZ + '|' + RE1KHZ + '|' + RE2KHZ + '|' + RE3KHZ + '|' + RE4KHZ + '|' + RE6KHZ + '|' + RE8KHZ) 
				NOT IN (SELECT LastName + '|' + FirstName + '|' + BirthDate + '|' + COALESCE(NULLIF(LTRIM(TestType),''),'A')+ '|' + TestDate + '|' 
							+ LEOtoscopics + '|' + LE500HZ + '|' + LE1KHZ + '|' + LE2KHZ + '|' + LE3KHZ + '|' + LE4KHZ + '|' + LE6KHZ + '|' + LE8KHZ+'|'
							+ REOtoscopics + '|' + RE500HZ + '|' + RE1KHZ + '|' + RE2KHZ + '|' + RE3KHZ + '|' + RE4KHZ + '|' + RE6KHZ + '|' + RE8KHZ
						FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding) 
		
		UPDATE dbo.EXMCDF_LHI_DataImport
		SET Processeddate = GETDATE()
			, Processedstatus = 4096
		WHERE Sourcefilename = @PARM_FileName 
			AND ProcessedDate IS NULL
			AND COALESCE(ProcessedStatus, 0) = 0
			AND TestLocationCode = 'CSX' 
			AND NULLIF(EmployeeID,'') IS NULL
  
 	--=======================================================================================================================
	-- 8 = Missing LHI AIMKEY and ORDER_ID for UP(100500) test
	IF @PARM_CompanyNo = '100500'
	BEGIN
		UPDATE dbo.EXMCDF_LHI_DataImport
		SET ProcessedDate = GETDATE()
			, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
		WHERE Sourcefilename = @PARM_FileName
			AND TestLocationCode = @VAR_TestLocation
			AND NULLIF(AIMKey, '') IS NULL 
			AND NULLIF(Order_ID,'') IS NULL
			AND COALESCE(ProcessedStatus, 0) <> 4096
	END

 	--=======================================================================================================================
	-- 16	= SECOND_ID is missing
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET Processeddate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	WHERE Sourcefilename = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND NULLIF(EmployeeID, '') IS NULL
		AND COALESCE(ProcessedStatus, 0) <> 4096

 	--=======================================================================================================================
	--	32	= Missing first or last name
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET Processeddate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	WHERE Sourcefilename = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND (NULLIF(LastName, '') IS NULL OR NULLIF(FirstName, '') IS NULL)
		AND COALESCE(ProcessedStatus, 0) <> 4096

 	--=======================================================================================================================
	-- Update NR = 99, NT = 92, NULL = 92
	UPDATE	dbo.EXMCDF_LHI_DataImport
	SET	LE500hz = CASE WHEN LE500hz IS NULL OR LE500hz = 'NR'	THEN '99' WHEN LE500hz = 'NT'	THEN '92' ELSE LE500hz END
		, LE1KHZ = CASE WHEN LE1KHZ IS NULL OR LE1KHZ = 'NR'	THEN '99' WHEN LE1KHZ = 'NT'	THEN '92' ELSE LE1KHZ END
		, LE2KHZ = CASE WHEN LE2KHZ IS NULL OR LE2KHZ = 'NR'	THEN '99' WHEN LE2KHZ = 'NT'	THEN '92' ELSE LE2KHZ END
		, LE3KHZ = CASE WHEN LE3KHZ IS NULL OR LE3KHZ = 'NR'	THEN '99' WHEN LE3KHZ = 'NT'	THEN '92' ELSE LE3KHZ END
		, LE4KHZ = CASE WHEN LE4KHZ IS NULL OR LE4KHZ = 'NR'	THEN '99' WHEN LE4KHZ = 'NT'	THEN '92' ELSE LE4KHZ END
		, LE6KHZ = CASE WHEN LE6KHZ IS NULL OR LE6KHZ = 'NR'	THEN '99' WHEN LE6KHZ = 'NT'	THEN '92' ELSE LE6KHZ END
		, LE8KHZ = CASE WHEN LE8KHZ IS NULL OR LE8KHZ = 'NR'	THEN '99' WHEN LE8KHZ = 'NT'	THEN '92' ELSE LE8KHZ END
		, RE500hz = CASE WHEN RE500HZ IS NULL OR RE500HZ = 'NR' THEN '99' WHEN RE500hz = 'NT'	THEN '92' ELSE RE500HZ END
		, RE1KHZ = CASE WHEN RE1KHZ IS NULL OR RE1KHZ = 'NR'	THEN '99' WHEN RE1KHZ = 'NT'	THEN '92' ELSE RE1KHZ END
		, RE2KHZ = CASE WHEN RE2KHZ IS NULL OR RE2KHZ = 'NR'	THEN '99' WHEN RE2KHZ = 'NT'	THEN '92' ELSE RE2KHZ END
		, RE3KHZ = CASE WHEN RE3KHZ IS NULL OR RE3KHZ = 'NR'	THEN '99' WHEN RE3KHZ = 'NT'	THEN '92' ELSE RE3KHZ END
		, RE4KHZ = CASE WHEN RE4KHZ IS NULL OR RE4KHZ = 'NR'	THEN '99' WHEN RE4KHZ = 'NT'	THEN '92' ELSE RE4KHZ END
		, RE6KHZ = CASE WHEN RE6KHZ IS NULL OR RE6KHZ = 'NR'	THEN '99' WHEN RE6KHZ = 'NT'	THEN '92' ELSE RE6KHZ END
		, RE8KHZ = CASE WHEN RE8KHZ IS NULL OR RE8KHZ = 'NR'	THEN '99' WHEN RE8KHZ = 'NT'	THEN '92' ELSE RE8KHZ END
	WHERE SourceFileName = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND ProcessedDate IS NULL
		AND COALESCE(ProcessedStatus, 0) = 0
		AND (LE500hz IS NULL OR LE500hz IN('NR','NT')
			OR LE1KHZ IS NULL OR LE1KHZ IN ('NR','NT')
			OR LE2KHZ IS NULL OR LE2KHZ IN ('NR','NT')
			OR LE3KHZ IS NULL OR LE3KHZ IN ('NR','NT')
			OR LE4KHZ IS NULL OR LE4KHZ IN ('NR','NT')
			OR LE6KHZ IS NULL OR LE6KHZ IN ('NR','NT')
			OR LE8KHZ IS NULL OR LE8KHZ IN ('NR','NT')
			OR RE500hz IS NULL OR RE500hz IN ('NR','NT')
			OR RE1KHZ IS NULL OR RE1KHZ IN ('NR','NT')
			OR RE2KHZ IS NULL OR RE2KHZ IN ('NR','NT')
			OR RE3KHZ IS NULL OR RE3KHZ IN ('NR','NT')
			OR RE4KHZ IS NULL OR RE4KHZ IN ('NR','NT')
			OR RE6KHZ IS NULL OR RE6KHZ IN ('NR','NT')
			OR RE8KHZ IS NULL OR RE8KHZ IN ('NR','NT')) 
		
 	--=======================================================================================================================
	--Update file with Datapipe EMPLOYEE_ID
	UPDATE L
	SET L.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_LHI_DataImport L
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = @PARM_CompanyNo
									AND RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(P.SECOND_ID)), @INT_SecondIdLength) = RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(L.EmployeeID)), @INT_SecondIdLength) 
	WHERE L.SourceFileName = @PARM_FileName
		AND L.TestLocationCode = @VAR_TestLocation
		AND L.ProcessedDate IS NULL
		AND COALESCE(L.ProcessedStatus, 0) = 0

 	--=======================================================================================================================
	-- Update Personnel table
	UPDATE	P
	SET	P.MOD_USR_NAME		= @VAR_CurrentUser
		, P.MOD_DATE_TIME	= GETDATE()
		, P.LAST_NAME		= L.LastName
		, P.FIRST_NAME		= L.FirstName
		, P.MIDDLE_NAME		= L.MiddleInitial
		, P.GENDER			= CASE WHEN L.Sex = 'F' THEN 'FEMALE' ELSE 'MALE' END
		, P.BIRTH_DATE		= L.BirthDate
		, P.HOME_PHONE		= L.Phone
		, P.HOME_ADDRESS	= L.MailingAddress
		, P.HOME_CITY		= L.MailingCity
		, P.HOME_STATE_PROV = L.MailingState
		, P.HOME_ZIP_PC		= L.MailingPostalCode
	FROM dbo.PERSONNEL P
		INNER JOIN dbo.EXMCDF_LHI_DataImport L ON L.EMPLOYEE_ID = P.EMPLOYEE_ID
											AND L.Sourcefilename = @PARM_FileName
											AND L.TestLocationCode = @VAR_TestLocation
											AND L.ProcessedDate IS NULL
											AND COALESCE(L.ProcessedStatus, 0) = 0
	WHERE COALESCE(UPPER(LTRIM(RTRIM(P.LAST_NAME))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(P.FIRST_NAME))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(P.MIDDLE_NAME))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(LEFT(P.GENDER, 1)))),'') + '~'
		+ COALESCE(CONVERT(VARCHAR(10), P.BIRTH_DATE, 101),'19700101') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_PHONE))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_ADDRESS))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_CITY))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_STATE_PROV))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(P.HOME_ZIP_PC))),'') 
		<>
		COALESCE(UPPER(LTRIM(RTRIM(L.LastName))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(L.FirstName))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(L.MiddleInitial))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(L.Sex))),'') + '~'
		+ COALESCE(NULLIF(CONVERT(VARCHAR(10), L.BirthDate, 101), ''),'19700101') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(L.Phone))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(L.MailingAddress))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(L.MailingCity))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(L.MailingState))),'') + '~'
		+ COALESCE(UPPER(LTRIM(RTRIM(REPLACE(L.MailingPostalCode, '-0000', '')))),'') 

 	--=======================================================================================================================
	-- Insert new employees
 	--=======================================================================================================================
	IF OBJECT_ID('tempdb..#TMP_NEW_PERSONNEL') IS NOT NULL
		DROP TABLE #TMP_NEW_PERSONNEL

	CREATE TABLE #TMP_NEW_PERSONNEL 
	(
		[ID] [int] IDENTITY(1,1) NOT NULL
		, [EMPLOYEE_ID] [varchar](25) NULL
		, [MOD_USR_NAME] [varchar](20) NULL
		, [MOD_DATE_TIME] [datetime] NULL
		, [SECOND_ID] [varchar](25) NULL
		, [LAST_NAME] [varchar](30) NULL
		, [FIRST_NAME] [varchar](30) NULL
		, [MIDDLE_NAME] [varchar](30) NULL
		, [FORMER_NAME] [varchar](30) NULL
		, [NICKNAME] [varchar](30) NULL
		, [WORK_ADDRESS] [varchar](250) NULL
		, [WORK_PHONE] [varchar](25) NULL
		, [WORK_FAX] [varchar](25) NULL
		, [WORK_MOBILE] [varchar](25) NULL
		, [WORK_PAGER] [varchar](25) NULL
		, [WORK_EMAIL] [varchar](256) NULL
		, [SUPERVISOR_ID] [varchar](25) NULL
		, [ESTAB_NUM] [char](1) NULL
		, [ESTAB_ID] [varchar](12) NULL
		, [EMPLOYMENT_STATUS] [varchar](12) NULL
		, [SENIORITY_DATE] [datetime] NULL
		, [GRADE] [varchar](12) NULL
		, [TITLE] [varchar](30) NULL
		, [WORK_FREQUENCY] [varchar](6) NULL
		, [FIRST_START_DATE] [datetime] NULL
		, [CURRENT_START_DATE] [datetime] NULL
		, [LAST_WORKED_DATE] [datetime] NULL
		, [CONTRACTOR_ID] [varchar](12) NULL
		, [EMPLOYEE_TYPE] [varchar](12) NULL
		, [PAY_BASIS] [varchar](10) NULL
		, [SHIFT_ESTAB_NUM] [char](1) NULL
		, [SHIFT_ESTAB_ID] [varchar](12) NULL
		, [SHIFT_ID] [varchar](12) NULL
		, [GENDER] [varchar](6) NULL
		, [MARITAL_STATUS] [varchar](10) NULL
		, [RACE] [varchar](10) NULL
		, [HOME_ADDRESS] [varchar](250) NULL
		, [HOME_CITY] [varchar](50) NULL
		, [HOME_COUNTY_PARISH] [varchar](20) NULL
		, [HOME_STATE_PROV] [varchar](10) NULL
		, [HOME_ZIP_PC] [varchar](10) NULL
		, [HOME_COUNTRY] [varchar](20) NULL
		, [CITIZENSHIP] [varchar](20) NULL
		, [BIRTH_DATE] [datetime] NULL
		, [SOCIAL_ID] [varchar](25) NULL
		, [DEPENDENTS_NUMBER] [smallint] NULL
		, [EMERGENCY_CONTACT] [text] NULL
		, [HOME_PHONE] [varchar](25) NULL
		, [HOME_MOBILE] [varchar](25) NULL
		, [HOME_EMAIL] [varchar](256) NULL
		, [PERSONAL_NOTES] [text] NULL
		, [ORG0_NUM] [char](1) NULL DEFAULT ('0')
		, [ORG0_ID] [varchar](12) NULL
		, [ORG1_NUM] [char](1) NULL DEFAULT ('1')
		, [ORG1_ID] [varchar](12) NULL
		, [ORG2_NUM] [char](1) NULL DEFAULT ('2')
		, [ORG2_ID] [varchar](12) NULL
		, [ORG3_NUM] [char](1) NULL DEFAULT ('3')
		, [ORG3_ID] [varchar](12) NULL
		, [ORG4_NUM] [char](1) NULL DEFAULT ('4')
		, [ORG4_ID] [varchar](12) NULL
		, [ORG5_NUM] [char](1) NULL DEFAULT ('5')
		, [ORG5_ID] [varchar](12) NULL
		, [ORG6_NUM] [char](1) NULL DEFAULT ('6')
		, [ORG6_ID] [varchar](12) NULL
		, [ORG7_NUM] [char](1) NULL DEFAULT ('7')
		, [ORG7_ID] [varchar](12) NULL
		, [ORG8_NUM] [char](1) NULL DEFAULT ('8')
		, [ORG8_ID] [varchar](12) NULL
		, [ORG9_NUM] [char](1) NULL DEFAULT ('9')
		, [ORG9_ID] [varchar](12) NULL
		, [ORG_DATE] [datetime] NULL
	)

	INSERT INTO	#TMP_NEW_PERSONNEL(MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE
									, HOME_PHONE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, ORG1_ID, ORG2_ID, EMPLOYMENT_STATUS, MARITAL_STATUS)
	SELECT	@VAR_CurrentUser	AS MOD_USR_NAME
			, GETDATE()			AS MOD_DATE_TIME
			, RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(EmployeeID)), @INT_SecondIdLength) AS SECOND_ID
			, LastName			AS LAST_NAME
			, FirstName			AS FIRST_NAME
			, NULLIF(MiddleInitial,'')	AS MIDDLE_NAME
			, CASE WHEN Sex = 'F' THEN 'Female' ELSE 'Male' END AS GENDER
			, BirthDate			AS BIRTH_DATE
			, Phone				AS HOME_PHONE
			, MailingAddress	AS HOME_ADDRESS
			, MailingCity		AS HOME_CITY
			, MailingState		AS HOME_STATE_PROV
			, MailingPostalCode	AS HOME_ZIP_PC
			, 'Examinetics'		AS ORG1_ID
			, @VAR_CompanyNo	AS ORG2_ID
			, 'Active'			AS EMPLOYMENT_STATUS
			, 'Yes'				AS MARITAL_STATUS
	FROM dbo.EXMCDF_LHI_DataImport
	WHERE SourceFileName = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND ProcessedDate IS NULL
		AND COALESCE(L.ProcessedStatus, 0) = 0
		AND EMPLOYEE_ID IS NULL 

	IF EXISTS (SELECT ID FROM #TMP_NEW_PERSONNEL) 
	BEGIN
		BEGIN TRANSACTION

		DECLARE @Count				INT 
		DECLARE @CurrentNumberOUT	INT
		DECLARE @NewSerialNumberLow INT
		
		SET @Count = (SELECT COUNT(*) FROM #TMP_NEW_PERSONNEL)

		EXEC dbo.up_EXM_GETSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT OUTPUT

		IF @CurrentNumberOUT <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

		SET @NewSerialNumberLow = @CurrentNumberOUT - (@Count - 1)

		UPDATE #TMP_NEW_PERSONNEL 
		SET EMPLOYEE_ID = @NewSerialNumberLow + (ID - 1)
				
		INSERT INTO dbo.PERSONNEL (MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE
							, HOME_PHONE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, ORG1_ID, ORG2_ID, EMPLOYMENT_STATUS, MARITAL_STATUS)
			SELECT	MOD_USR_NAME, MOD_DATE_TIME, SECOND_ID, LAST_NAME, FIRST_NAME, MIDDLE_NAME, GENDER, BIRTH_DATE
					, HOME_PHONE, HOME_ADDRESS, HOME_CITY, HOME_STATE_PROV, HOME_ZIP_PC, ORG1_ID, ORG2_ID, EMPLOYMENT_STATUS, MARITAL_STATUS
			FROM #TMP_NEW_PERSONNEL

	COMMIT 
	END

 	--=======================================================================================================================
	--	64	= New Employee added to Personnel Table
	UPDATE L
	SET L.EMPLOYEE_ID = P.EMPLOYEE_ID
		, L.ProcessedDate = GETDATE()
		, L.ProcessedStatus = COALESCE(L.ProcessedStatus, 0) + 64
	FROM dbo.EXMCDF_LHI_DataImport L
		LEFT OUTER JOIN #TMP_NEW_PERSONNEL P ON P.ORG2_ID = @PARM_CompanyNo
											AND P.SECOND_ID = RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(EmployeeID)), @INT_SecondIdLength) 
	WHERE L.Sourcefilename = @PARM_FileName
		AND L.TestLocationCode = @VAR_TestLocation
		AND L.ProcessedDate IS NULL 
		AND COALESCE(L.ProcessedStatus, 0) = 0
		AND L.EMPLOYEE_ID IS NULL
 	--=======================================================================================================================
	-- END Insert new employees
 	--=======================================================================================================================
	
 	--=======================================================================================================================
	--	128	= Duplicate record in database
	UPDATE	dbo.EXMCDF_LHI_DataImport
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 128
	FROM dbo.EXMCDF_LHI_DataImport L
		INNER JOIN dbo.Hearing H ON H.EMPLOYEE_ID = L.EMPLOYEE_ID 
			AND H.TEST_DATE = L.TestDate
			AND COALESCE(NULLIF(LTRIM(H.TEST_TYPE), ''), 'A') = COALESCE(NULLIF(LTRIM(L.TestType), ''), 'A')
			AND H.LEFT_500hz = L.LE500HZ
			AND H.LEFT_1khz = L.LE1KHZ
			AND H.LEFT_2khz = L.LE2KHZ
			AND H.LEFT_3khz = L.LE3KHZ
			AND H.LEFT_4khz = L.LE4KHZ
			AND H.LEFT_6khz = L.LE6KHZ
			AND H.LEFT_8khz = L.LE8KHZ
			AND H.RIGHT_500hz = L.RE500HZ
			AND H.RIGHT_1khz = L.RE1KHZ
			AND H.RIGHT_2khz = L.RE2KHZ
			AND H.RIGHT_3khz = L.RE3KHZ
			AND H.RIGHT_4khz = L.RE4KHZ
			AND H.RIGHT_6khz = L.RE6KHZ
			AND H.RIGHT_8khz = L.RE8KHZ 
	WHERE L.Sourcefilename = @PARM_FileName 
		AND L.Testlocationcode = @VAR_TestLocation
		AND L.ProcessedDate IS NULL
		AND (COALESCE(L.ProcessedStatus, 0) = 0
			OR COALESCE(L.ProcessedStatus, 0) = 64) -- Include new employees

 	--=======================================================================================================================
	--Update Test Times in File
 	--=======================================================================================================================
	DECLARE @Test_Date DATETIME
	DECLARE @Test_Time DATETIME

	DECLARE @ID		BIGINT
	DECLARE @Emp_ID VARCHAR(25)

	DECLARE TEST_Cursor CURSOR FOR 
		SELECT	ID
				, EMPLOYEE_ID
				, TestDate
				, EXM_Test_Time
		FROM dbo.EXMCDF_LHI_DataImport 
		WHERE SourceFileName = @PARM_FileName 
			AND TestLocationCode = @VAR_TestLocation 
			AND ProcessedDate IS NULL
			AND (COALESCE(L.ProcessedStatus, 0) = 0
				OR COALESCE(L.ProcessedStatus, 0) = 64) -- Include new employees
		ORDER BY EMPLOYEE_ID
				, TestDate
				, TestType

		OPEN TEST_Cursor
			FETCH NEXT FROM TEST_Cursor INTO @ID, @Emp_ID, @TEST_DATE, @TEST_TIME
			WHILE @@FETCH_STATUS = 0 
			BEGIN
				DECLARE @NewTestTime DATETIME
				SET @NewTestTime = @Date_DefaultTestTime
				
				SET @NewTestTime= (	SELECT DATEADD(MINUTE, 1, MAX(TEST_TIME))
									FROM 
									(
										SELECT	EMPLOYEE_ID
												, TestDate AS TEST_DATE
												, EXM_Test_Time AS TEST_TIME
										FROM dbo.EXMCDF_LHI_DataImport
										WHERE SourceFileName = @PARM_FileName 
											AND TestLocationCode = @VAR_TestLocation 
											AND ProcessedDate IS NULL 
											AND (COALESCE(L.ProcessedStatus, 0) = 0
												OR COALESCE(L.ProcessedStatus, 0) = 64) -- Include new employees
											AND EXM_Test_Time <=  @Date_DefaultTestTime
											AND EMPLOYEE_ID = @Emp_ID 
											AND TestDate = @Test_Date
										UNION
										SELECT	H.EMPLOYEE_ID
												, H.TEST_DATE
												, H.TEST_TIME
										FROM dbo.HEARING H
											INNER JOIN dbo.EXMCDF_LHI_DataImport L ON L.EMPLOYEE_ID = H.EMPLOYEE_ID 
																				AND L.TestDate = H.TEST_DATE
																				AND L.SourceFileName = @PARM_FileName 
																				AND L.TestLocationCode = @VAR_TestLocation 
																				AND (COALESCE(L.ProcessedStatus, 0) = 0
																					OR COALESCE(L.ProcessedStatus, 0) = 64) -- Include new employees
										WHERE H.EMPLOYEE_ID = @Emp_ID 
											AND H.TEST_TIME <=  @Date_DefaultTestTime
											AND H.TEST_DATE = @Test_Date
									) Z
									GROUP BY Z.EMPLOYEE_ID
											,Z.TEST_DATE)

			  	IF @NewTestTime IS NULL 
				BEGIN
					SET @NewTestTime = @Date_DefaultTestTime
				END
						
				UPDATE dbo.EXMCDF_LHI_DataImport
				SET	 EXM_Test_Time = @NewTestTime
				WHERE ID = @ID
				
				FETCH NEXT FROM TEST_Cursor INTO @ID, @Emp_ID, @TEST_DATE, @TEST_TIME
			END 								 

			CLOSE TEST_Cursor
			DEALLOCATE TEST_Cursor
 	--=======================================================================================================================
	--	END Update Test Times in File
 	--=======================================================================================================================

 	--=======================================================================================================================
	-- Insert into dbo.HEARING table
	--=======================================================================================================================
	IF OBJECT_ID('tempdb..#TMP_NEW_HEARING') IS NOT NULL
	DROP TABLE #TMP_NEW_HEARING

	CREATE TABLE #TMP_NEW_HEARING
	(
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] [varchar](25) NULL,
		[TEST_DATE] [datetime] NULL,
		[TEST_TIME] [datetime] NULL,
		[MOD_USR_NAME] [varchar](20) NULL,
		[MOD_DATE_TIME] [datetime] NULL,
		[ESTAB_NUM] [char](1) NULL,
		[ESTAB_ID] [varchar](12) NULL,
		[ORG0_NUM] [char](1) NULL DEFAULT ('0'),
		[ORG0_ID] [varchar](12) NULL,
		[ORG1_NUM] [char](1) NULL DEFAULT ('1'),
		[ORG1_ID] [varchar](12) NULL,
		[ORG2_NUM] [char](1) NULL DEFAULT ('2'),
		[ORG2_ID] [varchar](12) NULL,
		[ORG3_NUM] [char](1) NULL DEFAULT ('3'),
		[ORG3_ID] [varchar](12) NULL,
		[ORG4_NUM] [char](1) NULL DEFAULT ('4'),
		[ORG4_ID] [varchar](12) NULL,
		[ORG5_NUM] [char](1) NULL DEFAULT ('5'),
		[ORG5_ID] [varchar](12) NULL,
		[ORG6_NUM] [char](1) NULL DEFAULT ('6'),
		[ORG6_ID] [varchar](12) NULL,
		[ORG7_NUM] [char](1) NULL DEFAULT ('7'),
		[ORG7_ID] [varchar](12) NULL,
		[ORG8_NUM] [char](1) NULL DEFAULT ('8'),
		[ORG8_ID] [varchar](12) NULL,
		[ORG9_NUM] [char](1) NULL DEFAULT ('9'),
		[ORG9_ID] [varchar](12) NULL,
		[TEST_TYPE] [varchar](10) NULL,
		[PROTECTION_USED] [varchar](6) NULL,
		[INSTRUMENT_ID] [varchar](12) NULL,
		[NOISE_EXPOSURE] [numeric](5, 1) NULL,
		[UNPROTECTED_EXPOSURE] [char](1) NULL,
		[PROVIDER_ID] [varchar](25) NULL,
		[VENDOR_ID] [varchar](12) NULL,
		[TEST_NOTES] [text] NULL,
		[LEFT_250HZ] [smallint] NULL,
		[LEFT_500HZ] [smallint] NULL,
		[LEFT_750HZ] [smallint] NULL,
		[LEFT_1KHZ] [smallint] NULL,
		[LEFT_2KHZ] [smallint] NULL,
		[LEFT_3KHZ] [smallint] NULL,
		[LEFT_4KHZ] [smallint] NULL,
		[LEFT_6KHZ] [smallint] NULL,
		[LEFT_8KHZ] [smallint] NULL,
		[LEFT_1KHZRT] [smallint] NULL,
		[RIGHT_250HZ] [smallint] NULL,
		[RIGHT_500HZ] [smallint] NULL,
		[RIGHT_750HZ] [smallint] NULL,
		[RIGHT_1KHZ] [smallint] NULL,
		[RIGHT_2KHZ] [smallint] NULL,
		[RIGHT_3KHZ] [smallint] NULL,
		[RIGHT_4KHZ] [smallint] NULL,
		[RIGHT_6KHZ] [smallint] NULL,
		[RIGHT_8KHZ] [smallint] NULL,
		[RIGHT_1KHZRT] [smallint] NULL,
		[LEFT_VOLUME] [numeric](6, 2) NULL,
		[LEFT_PEAK_PRESSURE] [numeric](6, 2) NULL,
		[LEFT_ME_PRESSURE] [numeric](6, 2) NULL,
		[LEFT_TYMP_TYPE] [char](1) NULL,
		[LEFT_OSCOPE] [varchar](8) NULL,
		[RIGHT_VOLUME] [numeric](6, 2) NULL,
		[RIGHT_PEAK_PRESSURE] [numeric](6, 2) NULL,
		[RIGHT_ME_PRESSURE] [numeric](6, 2) NULL,
		[RIGHT_TYMP_TYPE] [char](1) NULL,
		[RIGHT_OSCOPE] [varchar](8) NULL,
		[SRT] [smallint] NULL,
		[SDISC] [smallint] NULL,
		[SDB] [smallint] NULL,
		[SHIFT_ESTAB_NUM] [char](1) NULL,
		[SHIFT_ESTAB_ID] [varchar](12) NULL,
		[SHIFT_ID] [varchar](12) NULL,
		[WORKFLOW_ID] [varchar](12) NULL,
		[MASTER_FORM_ID] [varchar](12) NULL,
		[BATCH_ID] [varchar](20) NULL,
		[DOUBLE_CHECKED] [char](1) NULL,
		[CHK_USR_NAME] [varchar](20) NULL,
		[CHK_DATE_TIME] [datetime] NULL,
		[REVIEW_USR_NAME_ID] [varchar](20) NULL,
		[REVIEW_DATE] [datetime] NULL,
		[REVIEW_LOCK] [char](1) NULL,
		[REVIEW_NOTE] [text] NULL,
		[T0] [varchar](200) NULL,
		[T1] [varchar](200) NULL,
		[D1] [datetime] NULL
	)

	INSERT INTO	#TMP_NEW_HEARING (MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_TYPE, NOISE_EXPOSURE, INSTRUMENT_ID
									, LEFT_OSCOPE, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
									, RIGHT_OSCOPE, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT
									, ORG1_ID, ORG2_ID, ORG9_ID, T0, T1, D1)
		SELECT	@VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, L.EMPLOYEE_ID		AS EMPLOYEE_ID
				, L.TestDate		AS TEST_DATE
				, L.EXM_Test_Time	AS TEST_TIME
				, COALESCE(NULLIF(LTRIM(L.TestType) , '') ,'A') AS TEST_TYPE
				, '999'				AS NOISE_EXPOSURE
				, L.Instrument_Id	AS INSTRUMENT_ID
				, NULLIF(L.LEOtoscopics,'') AS LEFT_OSCOPE
				, L.LE500HZ			AS LEFT_500HZ
				, L.LE1KHZ			AS LEFT_1KHZ
				, L.LE2KHZ			AS LEFT_2KHZ
				, L.LE3KHZ			AS LEFT_3KHZ
				, L.LE4KHZ			AS LEFT_4KHZ
				, L.LE6KHZ			AS LEFT_6KHZ
				, L.LE8KHZ			AS LEFT_8KHZ
				, NULLIF(REOtoscopics,'') AS RIGHT_OSCOPE
				, RE500HZ			AS RIGHT_500HZ
				, RE1KHZ			AS RIGHT_1KHZ
				, RE2KHZ			AS RIGHT_2KHZ
				, RE3KHZ			AS RIGHT_3KHZ
				, RE4KHZ			AS RIGHT_4KHZ
				, RE6KHZ			AS RIGHT_6KHZ
				, RE8KHZ			AS RIGHT_8KHZ
				, RE1KHZ			AS RIGHT_1KHZRT
				,'EXAMINETICS'		AS ORG1_ID
				, @VAR_CompanyNo	AS ORG2_ID
				, CASE WHEN L.TestLocationCode = 'CSX' THEN P.ORG9_ID ELSE NULL	END	AS ORG9_ID
				, NULLIF(L.AudiometerMake + ' | ' + L.AudiometerModel + ' | ' + L.AudiometerSerialNumber, ' |  | ') AS T0
				, NULLIF (L.TesterName + ' | ' + L.TesterCert,' | ') AS T1
				, L.AudiometerCalibrationDate AS D1
		FROM dbo.EXMCDF_LHI_DataImport L
			LEFT JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = L.EMPLOYEE_ID
		WHERE L.SourceFileName = @PARM_FileName
			AND L.TestLocationCode = @VAR_TestLocation 
			AND L.ProcessedDate IS NULL
			AND (COALESCE(L.ProcessedStatus, 0) = 0
				OR COALESCE(L.ProcessedStatus, 0) = 64) -- Include new employees

 	--=======================================================================================================================
	-- Create BATCH_ID
	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_HEARING)
	BEGIN
	DECLARE @VAR_BatchID VARCHAR(20) -- Batch Id for LHI Import
	EXEC dbo.up_EXM_GETSerialNumber 'BATCH', 1, @VAR_BatchID OUTPUT

	IF @VAR_BatchID <= 0 
	BEGIN
		PRINT 'ERROR: Could not acquire new IDs for new batch.' 
		RETURN
	END

		INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop)
			VALUES (@VAR_BatchID, @VAR_CurrentUser, GETDATE(), @VAR_CurrentUser, NULL, '3RD_PARTY', 'LHI Feed', @VAR_CompanyNo, GETDATE(), GETDATE())

 	--=======================================================================================================================
	-- Insert HEARING records
		BEGIN TRANSACTION
		INSERT INTO dbo.HEARING
				   (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID
					, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM
					, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID
					, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE 
					, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ
					, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT
					, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ
					, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, LEFT_VOLUME, LEFT_PEAK_PRESSURE
					, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE
					, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, BATCH_ID, DOUBLE_CHECKED
					, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
					, REVIEW_NOTE, T0, T1, D1)
			SELECT	EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID
					, ORG0_NUM, ORG0_ID, ORG1_NUM, ORG1_ID, ORG2_NUM, ORG2_ID, ORG3_NUM, ORG3_ID, ORG4_NUM
					, ORG4_ID, ORG5_NUM, ORG5_ID, ORG6_NUM, ORG6_ID, ORG7_NUM, ORG7_ID, ORG8_NUM, ORG8_ID
					, ORG9_NUM, ORG9_ID, TEST_TYPE, PROTECTION_USED, INSTRUMENT_ID, NOISE_EXPOSURE
					, UNPROTECTED_EXPOSURE, PROVIDER_ID, VENDOR_ID, TEST_NOTES, LEFT_250HZ, LEFT_500HZ
					, LEFT_750HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_1KHZRT
					, RIGHT_250HZ, RIGHT_500HZ, RIGHT_750HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ
					, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZ, LEFT_VOLUME, LEFT_PEAK_PRESSURE
					, LEFT_ME_PRESSURE, LEFT_TYMP_TYPE, LEFT_OSCOPE, RIGHT_VOLUME, RIGHT_PEAK_PRESSURE
					, RIGHT_ME_PRESSURE, RIGHT_TYMP_TYPE, RIGHT_OSCOPE, SRT, SDISC, SDB, SHIFT_ESTAB_NUM
					, SHIFT_ESTAB_ID, SHIFT_ID, WORKFLOW_ID, MASTER_FORM_ID, @VAR_BatchID, DOUBLE_CHECKED
					, CHK_USR_NAME, CHK_DATE_TIME, REVIEW_USR_NAME_ID, REVIEW_DATE, REVIEW_LOCK
					, REVIEW_NOTE, T0, T1, D1 
				FROM #TMP_NEW_HEARING
				WHERE (EMPLOYEE_ID + CONVERT(VARCHAR(20), TEST_DATE) + CONVERT(VARCHAR(20),  TEST_TIME) + ORG2_ID) 
						NOT IN (SELECT N.EMPLOYEE_ID + CONVERT(VARCHAR(20), N.TEST_DATE) + CONVERT(VARCHAR(20), N.TEST_TIME) + N.ORG2_ID
								FROM dbo.Hearing H
									INNER JOIN #TMP_NEW_HEARING N ON N.EMPLOYEE_ID = H.EMPLOYEE_ID 
																AND N.TEST_DATE = H.TEST_DATE 
																AND N.TEST_TIME = H.TEST_TIME)
		COMMIT
	END
 	--=======================================================================================================================
	-- Insert into dbo.HEARING table
	--=======================================================================================================================

	--=======================================================================================================================
	-- Aim Key  --UP Only for now
	IF @PARM_CompanyNo = '100500'
	BEGIN
		IF OBJECT_ID('tempdb..#TMP_VendorTestRef') IS NOT NULL
		DROP TABLE #TMP_VendorTestRef

		CREATE TABLE [dbo].[#TMP_VendorTestRef]
		(
			[VendorTestRef_ID] [bigint] IDENTITY(1,1) NOT NULL,
			[TestRecordType_ID] [int] NOT NULL,
			[EMPLOYEE_ID] [varchar](25) NOT NULL,
			[RECORD_DATE] [datetime] NOT NULL,
			[RECORD_TIME] [datetime] NOT NULL,
			[Vendor_ID] [int] NOT NULL,
			[RefType_ID] [int] NOT NULL,
			[REF_STR] [varchar](128) NOT NULL,
			[MOD_DATE_TIME] [datetime] NOT NULL,
			[MOD_USR_NAME] [varchar](128) NOT NULL
		)

		INSERT INTO #TMP_VendorTestRef([TestRecordType_ID], [EMPLOYEE_ID], RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
			SELECT	47
					, EMPLOYEE_ID AS EMPLOYEE_ID
					, TestDate
					, EXM_Test_Time AS TestTime
					, @Vendor_ID
					, @Ref_AimKey
					, AIMKey
					, GETDATE()
					, @VAR_CurrentUser
			FROM dbo.EXMCDF_LHI_DataImport
			WHERE Sourcefilename = @PARM_FileName
				AND TestLocationCode = @VAR_TestLocation
				AND ProcessedDate IS NULL
				AND (COALESCE(ProcessedStatus, 0) = 0
					OR COALESCE(ProcessedStatus, 0) = 64) -- Include new employees
				AND NULLIF(AIMKey, '') IS NOT NULL
			GROUP BY EMPLOYEE_ID
					, TestDate
					, EXM_Test_Time
					, AIMKey

		BEGIN TRANSACTION	
		INSERT INTO [dbo].[EXM_VendorTestRef]([TestRecordType_ID], [EMPLOYEE_ID], [RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
			SELECT	[TestRecordType_ID]
					, [EMPLOYEE_ID]
					, [RECORD_DATE]
					, [RECORD_TIME]
					, [Vendor_ID]
					, [RefType_ID]
					, [REF_STR]
					, [MOD_DATE_TIME]
					, [MOD_USR_NAME]
		FROM #TMP_VendorTestRef
		WHERE (EMPLOYEE_ID + CONVERT(VARCHAR(20), RECORD_DATE) + CONVERT(VARCHAR(20), RECORD_TIME) + CONVERT(VARCHAR(20), RefType_ID))
				NOT IN (SELECT N.EMPLOYEE_ID + CONVERT(VARCHAR(20), N.RECORD_DATE) + CONVERT(VARCHAR(20), N.RECORD_TIME) + CONVERT(VARCHAR(20), N.RefType_ID)
						FROM EXM_VendorTestRef H
							INNER JOIN #TMP_VendorTestRef N ON N.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND N.RECORD_DATE = H.RECORD_DATE 
															AND N.RECORD_TIME = H.RECORD_TIME 
															AND N.RefType_ID = H.RefType_ID)
		COMMIT  
	END         

	--=======================================================================================================================
	-- Order Key
	IF OBJECT_ID('tempdb..#TMP_VendorTestRefOrder') IS NOT NULL
		DROP TABLE #TMP_VendorTestRefOrder

	CREATE TABLE [dbo].[#TMP_VendorTestRefOrder]
	(
		[VendorTestRef_ID] [bigint] IDENTITY(1,1) NOT NULL,
		[TestRecordType_ID] [int] NOT NULL,
		[EMPLOYEE_ID] [varchar](25) NOT NULL,
		[RECORD_DATE] [datetime] NOT NULL,
		[RECORD_TIME] [datetime] NOT NULL,
		[Vendor_ID] [int] NOT NULL,
		[RefType_ID] [int] NOT NULL,
		[REF_STR] [varchar](128) NOT NULL,
		[MOD_DATE_TIME] [datetime] NOT NULL,
		[MOD_USR_NAME] [varchar](128) NOT NULL
	)

	INSERT INTO #TMP_VendorTestRefOrder([TestRecordType_ID], [EMPLOYEE_ID], [RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
		SELECT	47
				, EMPLOYEE_ID AS EMPLOYEE_ID
				, TestDate
				, EXM_Test_Time AS TestTime
				, @Vendor_ID
				, @Ref_AimKey
				, AIMKey
				, GETDATE()
				, @VAR_CurrentUser
		FROM dbo.EXMCDF_LHI_DataImport
		WHERE SourceFileName = @PARM_FileName
			AND TestLocationCode = @VAR_TestLocation
			AND ProcessedDate IS NULL
			AND (COALESCE(ProcessedStatus, 0) = 0
				OR COALESCE(ProcessedStatus, 0) = 64) -- Include new employees
			AND NULLIF(Order_ID, '') IS NOT NULL
		GROUP BY EMPLOYEE_ID
				, TestDate
				, EXM_Test_Time
				, Order_ID

	BEGIN TRANSACTION	
	INSERT INTO [dbo].[EXM_VendorTestRef]([TestRecordType_ID], [EMPLOYEE_ID], [RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
		SELECT	[TestRecordType_ID]
				, [EMPLOYEE_ID]
				, [RECORD_DATE]
				, [RECORD_TIME]
				, [Vendor_ID]
				, [RefType_ID]
				, [REF_STR]
				, [MOD_DATE_TIME]
				, [MOD_USR_NAME]
		FROM #TMP_VendorTestRefOrder
		WHERE (EMPLOYEE_ID + CONVERT(VARCHAR(20), RECORD_DATE) + CONVERT(VARCHAR(20), RECORD_TIME) + CONVERT(VARCHAR(20), RefType_ID))
				NOT IN (SELECT N.EMPLOYEE_ID + CONVERT(VARCHAR(20), N.RECORD_DATE) + CONVERT(VARCHAR(20), N.RECORD_TIME) + CONVERT(VARCHAR(20), N.RefType_ID)
						FROM EXM_VendorTestRef H
							INNER JOIN #TMP_VendorTestRef N ON N.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND N.RECORD_DATE = H.RECORD_DATE 
															AND N.RECORD_TIME = H.RECORD_TIME 
															AND N.RefType_ID = H.RefType_ID)
	COMMIT   

	--=======================================================================================================================
	-- Mark all processed
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET ProcessedDate = GETDATE()
		, ProcessedStatus = 0
	WHERE SourceFileName = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND ProcessedDate IS NULL
		AND COALESCE(Processedstatus, 0) = 0
   
	--=======================================================================================================================
	--Update holding tank statuses
	IF OBJECT_ID('tempdb..#TMP_Hold2') IS NOT NULL
		DROP TABLE #TMP_Hold2

	CREATE TABLE #TMP_Hold2
	(
		[ID] [bigint] IDENTITY(1,1) NOT NULL,
		[LoadedDate] [datetime] NULL DEFAULT (getdate()),
		[ProcessedDate] [datetime] NULL,
		[ProcessedStatus] [int] NULL,
		[EMPLOYEE_ID] [varchar](25) NULL,
		[SourceFileName] [nvarchar](128) NOT NULL,
		[EXM_Test_Time] [datetime] NULL,
		[ExamineticsSnd_Id] [numeric](20, 0) NOT NULL,
		[Order_ID] [nvarchar](20) NULL,
		[NationalID] [nvarchar](11) NULL,
		[EmployeeID] [nvarchar](11) NULL,
		[LastName] [nvarchar](32) NULL,
		[FirstName] [nvarchar](32) NULL,
		[MiddleInitial] [nvarchar](32) NULL,
		[Sex] [nvarchar](1) NULL,
		[BirthDate] [nvarchar](10) NULL,
		[AgeatTest] [nvarchar](2) NULL,
		[Phone] [nvarchar](20) NULL,
		[AIMKey] [nvarchar](30) NULL,
		[MailingAddress] [nvarchar](50) NULL,
		[MailingCity] [nvarchar](32) NULL,
		[MailingState] [nvarchar](2) NULL,
		[MailingPostalCode] [nvarchar](10) NULL,
		[Test_Id] [numeric](20, 0) NULL,
		[TestType] [nvarchar](10) NULL,
		[TestDate] [nvarchar](10) NULL,
		[TesterName] [nvarchar](25) NULL,
		[TesterCert] [nvarchar](25) NULL,
		[CustomerId] [nvarchar](15) NULL,
		[ClinicCode] [nvarchar](5) NULL,
		[CompanyCode] [nvarchar](3) NULL,
		[TestLocationCode] [nvarchar](20) NULL,
		[LEOtoscopics] [nvarchar](20) NULL,
		[LE500HZ] [nvarchar](2) NULL,
		[LE1KHZ] [nvarchar](2) NULL,
		[LE2KHZ] [nvarchar](2) NULL,
		[LE3KHZ] [nvarchar](2) NULL,
		[LE4KHZ] [nvarchar](2) NULL,
		[LE6KHZ] [nvarchar](2) NULL,
		[LE8KHZ] [nvarchar](2) NULL,
		[REOtoscopics] [nvarchar](20) NULL,
		[RE500HZ] [nvarchar](2) NULL,
		[RE1KHZ] [nvarchar](2) NULL,
		[RE2KHZ] [nvarchar](2) NULL,
		[RE3KHZ] [nvarchar](2) NULL,
		[RE4KHZ] [nvarchar](2) NULL,
		[RE6KHZ] [nvarchar](2) NULL,
		[RE8KHZ] [nvarchar](2) NULL,
		[AudiometerMake] [nvarchar](50) NULL,
		[AudiometerModel] [nvarchar](50) NULL,
		[AudiometerSerialNumber] [nvarchar](20) NULL,
		[AudiometerCalibrationDate] [nvarchar](10) NULL,
		[HearingLoss] [nvarchar](1) NULL,
		[HearingTested] [nvarchar](1) NULL,
		[RelativeLoss] [nvarchar](1) NULL,
		[WorkNoise] [nvarchar](1) NULL,
		[DizzinessBalance] [nvarchar](1) NULL,
		[RingingRoaring] [nvarchar](1) NULL,
		[ExcessiveWax] [nvarchar](1) NULL,
		[AchesDrainage] [nvarchar](1) NULL,
		[FirearmsExposure] [nvarchar](1) NULL,
		[HeadInjury] [nvarchar](1) NULL,
		[PrescriptionDrugs] [nvarchar](1) NULL,
		[NoisyHobbies] [nvarchar](1) NULL,
		[MilitaryService] [nvarchar](1) NULL,
		[EarProtectionUsed] [nvarchar](1) NULL,
		[RecentNoiseExposure] [nvarchar](1) NULL,
		[RecentCold] [nvarchar](1) NULL,
		[RecentPhysicianVisit] [nvarchar](1) NULL,
		[Instrument_id] [varchar](12) NULL
	)

	INSERT INTO #TMP_HOLD2(LoadedDate,  ProcessedDate,  ProcessedStatus,  EMPLOYEE_ID, SourceFileName, EXM_Test_Time,  ExamineticsSnd_Id, Order_ID, NationalID, EmployeeID, LastName, FirstName, MiddleInitial
							, Sex, BirthDate, AgeatTest, Phone, AIMKey, MailingAddress, MailingCity, MailingState, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert, CustomerId, ClinicCode
							, CompanyCode, TestLocationCode, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, E3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
							, AudiometerMake, AudiometerModel, AudiometerSerialNumber, AudiometerCalibrationDate, HearingLoss, HearingTested, RelativeLoss, WorkNoise, DizzinessBalance, RingingRoaring
							, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury,PrescriptionDrugs, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit, Instrument_id)
		SELECT	L.LoadedDate, L.ProcessedDate, L.ProcessedStatus, L.EMPLOYEE_ID, L.SourceFileName, L.EXM_Test_Time, L.ExamineticsSnd_Id, L.Order_ID, L.NationalID, L.EmployeeID, L.LastName, L.FirstName, L.MiddleInitial
				, L.Sex, L.BirthDate, L.AgeatTest, L.Phone, L.AIMKey, L.MailingAddress, L.MailingCity, L.MailingState, L.MailingPostalCode, L.Test_Id, L.TestType, L.TestDate, L.TesterName, L.TesterCert, L.CustomerId, L.ClinicCode
				, L.CompanyCode, L.TestLocationCode, L.LEOtoscopics, L.LE500HZ, L.LE1KHZ, L.LE2KHZ, L.LE3KHZ, L.LE4KHZ, L.LE6KHZ, L.LE8KHZ, L.REOtoscopics, L.RE500HZ, L.RE1KHZ, L.RE2KHZ, L.RE3KHZ, L.RE4KHZ, L.RE6KHZ, L.RE8KHZ
				, L.AudiometerMake, L.AudiometerModel, L.AudiometerSerialNumber, L.AudiometerCalibrationDate, L.HearingLoss , L.HearingTested , L.RelativeLoss , L.WorkNoise , L.DizzinessBalance , L.RingingRoaring 
				, L.ExcessiveWax , L.AchesDrainage , L.FirearmsExposure , L.HeadInjury , L.PrescriptionDrugs , L.NoisyHobbies , L.MilitaryService , L.EarProtectionUsed , L.RecentNoiseExposure , L.RecentCold , L.RecentPhysicianVisit, L.Instrument_id
		FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding H
			INNER JOIN dbo.EXMCDF_LHI_DataImport L ON L.NationalID = H.NationalID 	
													AND L.LastName = H.LastName 
													AND L.FirstName = H.FirstName 
													AND L.TestDate = H.TestDate 
													AND COALESCE(NULLIF(LTRIM(H.TestType), ''), 'A')  = coalesce(NULLIF(LTRIM(H.TestType), ''), 'A') 
													AND L.LEOtoscopics = H.LEOtoscopics 
													AND L.LE500HZ = H.LE500HZ 
													AND L.LE1KHZ = H.LE1KHZ 
													AND L.LE2KHZ = H.LE2KHZ 
													AND L.LE3KHZ = H.LE3KHZ 
													AND L.LE4KHZ = H.LE4KHZ 
													AND L.LE6KHZ = H.LE6KHZ 
													AND L.LE8KHZ = H.LE8KHZ 
													AND L.REOtoscopics = H.REOtoscopics 
													AND L.RE500HZ = H.RE500HZ 
													AND L.RE1KHZ = H.RE1KHZ 
													AND L.RE2KHZ = H.RE2KHZ 
													AND L.RE3KHZ = H.RE3KHZ 
													AND L.RE4KHZ = H.RE4KHZ 
													AND L.RE6KHZ = H.RE6KHZ 
													AND L.RE8KHZ = H.RE8KHZ
	WHERE L.EMPLOYEE_ID IS NOT NULL
		AND L.ProcessedDate IS NOT NULL
		AND L.ProcessedStatus <> 4096
		AND (H.ProcessedDate <> L.ProcessedDate OR H.ProcessedStatus <> L.Processedstatus)

	UPDATE H
	SET	H.EMPLOYEE_ID = L.EMPLOYEE_ID
		, H.ProcessedDate = L.ProcessedDate
		, H.ProcessedStatus = L.ProcessedStatus		
	FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding H
		INNER JOIN #TMP_Hold2 L ON L.NationalId = L.NationalID
								AND L.LastName = H.LastName 
								AND L.FirstName = H.FirstName 
								AND L.TestDate = H.TestDate 
								AND COALESCE(NULLIF(LTRIM(H.TestType), ''), 'A')  = coalesce(NULLIF(LTRIM(H.TestType), ''), 'A') 
								AND L.LEOtoscopics = H.LEOtoscopics 
								AND L.LE500HZ = H.LE500HZ 
								AND L.LE1KHZ = H.LE1KHZ 
								AND L.LE2KHZ = H.LE2KHZ 
								AND L.LE3KHZ = H.LE3KHZ 
								AND L.LE4KHZ = H.LE4KHZ 
								AND L.LE6KHZ = H.LE6KHZ 
								AND L.LE8KHZ = H.LE8KHZ 
								AND L.REOtoscopics = H.REOtoscopics 
								AND L.RE500HZ = H.RE500HZ 
								AND L.RE1KHZ = H.RE1KHZ 
								AND L.RE2KHZ = H.RE2KHZ 
								AND L.RE3KHZ = H.RE3KHZ 
								AND L.RE4KHZ = H.RE4KHZ 
								AND L.RE6KHZ = H.RE6KHZ 
								AND L.RE8KHZ = H.RE8KHZ
								AND L.TestLocationCode = 'CSX'
	WHERE L.EMPLOYEE_ID IS NOT NULL
		AND L.ProcessedDate IS NOT NULL
		AND L.ProcessedStatus <> 4096
		AND (H.ProcessedDate <> L.ProcessedDate OR H.ProcessedStatus <> L.Processedstatus)
    
END

GO


