USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_LHI_Upload]    Script Date: 12/6/2021 2:46:10 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




--====================================================================================================================
-- Author:		Julia York
-- Create date: 10/17/2012
-- Description:	Stored procedure to process LHI Feed
--====================================================================================================================
--	Modification History
--		11/15/2012 (Eric D. Deyo)
--			1.	Changed value used for RIGHT_1KHZRT FROM what LHI provides to RIGHT_1KHZ.  Per C. Bloyer, LHI does not provide the retest value so default to the primary right ear 1KHz
--      06/26/13  Modified Serial Numbering for Batch and Personnel
--      08/13/13  (JY)  Don't insert if test record including thresholds are a duplicate
--						Org1 default to Examinetics
--						Employment Stats default to Active
--						Gender lowercase						
--		12/16/13  (JY)  Default to Male if not M or F.
--      04/04/14  (JY)	Created temp table to speed up holding tank updates	
--      05/02/14  (JY)  Added instrument id 	
--		06/12/14  (JY)	Error on future dates	-- error 256		
--		06/30/14  (GG)  Fix for TestType data coming in FROM LHI...
--		07/14/14  (JY)	Update dob if dob IS NULL or 1/1/1970	
--      01/27/15  (JY)  Default  HCP (Marital Status) to 'Yes'
--====================================================================================================================
--=============================================================================================
-- Status Codes
-- 0		= 
-- 2		= 
-- 4		= 
-- 8		= Check for duplicate participant/tests
-- 16		= Check if aim key or order key is blank for UP
-- 32		= Check if SECOND_ID IS NULL
-- 64		= Check if FIRST_NAME or LAST_NAME IS NULL
-- 128		= Test already exist in database
-- 256		= Ignore Future Test Dates
-- 4096		= Flag any CSX records with no XID
-- >= 16384	= Do not reuse - records manually set
--=============================================================================================
--====================================================================================================================
CREATE PROCEDURE [dbo].[up_EXM_LHI_Upload]
	@PARM_FileName nvarchar(128),
	@PARM_CompanyNo varchar(20)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets FROM
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE	@VAR_TestLocation varchar(20) 
	DECLARE	@VAR_CompanyNo varchar(20)
	DECLARE @VAR_CurrentUser varchar(20)
	DECLARE @Vendor_ID int
	DECLARE @Ref_AimKey int
	DECLARE @Ref_OrderId int
	DECLARE @INT_SecondIdLength int
	DECLARE	@Date_DefaultTestTime datetime

	SET		@VAR_CompanyNo = @PARM_CompanyNo
	SET		@VAR_CurrentUser = 'LHI_Feed'
	SET		@Vendor_ID = (SELECT vendor_id FROM dbo.EXM_Vendor WHERE Vendor_Name = 'LHI')
	SET		@Ref_AimKey = (SELECT RefType_ID FROM dbo.EXM_VendorTestRefType WHERE Name = 'UP-AIMKey')
	SET		@Ref_OrderId = (SELECT RefType_ID FROM dbo.EXM_VendorTestRefType WHERE Name = 'LHI-OrderID')
	SET		@Date_DefaultTestTime = '1900-01-01 00:00:00.000'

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
	--====================================================================================================================
	-- Update testing location
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET	 TestLocationCode = 'CSX'
	WHERE Sourcefilename = @PARM_FileName 
	AND TestLocationCode = 'CSXFRA'

	--====================================================================================================================
	-- Update known instrument ids
	UPDATE  LHI
	SET		LHI.Instrument_Id = I.INSTRUMENT_ID
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN dbo.Instrument I ON LHI.AudiometerModel = I.MAKE_MODEL
								AND LHI.AudiometerMake = I.LOCATION
								AND LHI.AudiometerSerialNumber = I.SERIAL_NUMBER
	WHERE LHI.TestLocationCode = @VAR_TestLocation
		AND LHI.SourceFileName = @PARM_FileName
		AND LHI.Processeddate IS NULL
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Instrument_Id IS NULL

	--====================================================================================================================
	-- If instrument does not exist, create
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_NEW_INSTRUMENT'))
	DROP TABLE #TMP_NEW_INSTRUMENT;

	CREATE TABLE #TMP_NEW_INSTRUMENT
	(
		[ID] [int] IDENTITY(1,1) NOT NULL
		, [INSTRUMENT_ID] [varchar](12)NULL
		, [MOD_USR_NAME] [varchar](20) NULL
		, [MOD_DATE_TIME] [datetime] NULL
		, [MASTER_FORM_ID] [varchar](12) NULL
		, [MAKE_MODEL] [varchar](20) NULL
		, [SERIAL_NUMBER] [varchar](20) NULL
		, [CAL_INTERVAL] [smallint] NULL
		, [INSTRUMENT_TYPE] [varchar](8) NULL
		, [LOCATION] [varchar](20) NULL
		, [LAST_CALIBRATED_DATE] [datetime] NULL
		, [NOTE] [text] NULL
		, [ORG2_ID] [varchar](12) NULL
	)

	INSERT INTO #TMP_NEW_INSTRUMENT([MOD_USR_NAME],	[MOD_DATE_TIME], [MASTER_FORM_ID], [MAKE_MODEL], [SERIAL_NUMBER], [CAL_INTERVAL], [INSTRUMENT_TYPE], [LOCATION], [LAST_CALIBRATED_DATE], [NOTE], [ORG2_ID])
		SELECT 'LHI_Feed', max(GETDATE()),'Hearing'
				, RIGHT(AudiometerModel, 20)
				, RIGHT(AudiometerSerialNumber, 20)
				, NULL
				, 'Audio'
				, RIGHT(Audiometermake, 20)
				, MAX(CONVERT(DATETIME, Audiometercalibrationdate))
				, NULL
				, NULL
		FROM dbo.EXMCDF_LHI_DataImport
		WHERE Instrument_Id IS NULL
			AND AudiometerModel IS NOT NULL
			AND AudiometerSerialNumber IS NOT NULL
			AND AudiometerMake IS NOT NULL
			AND TestLocationCode = @VAR_TestLocation 
			AND SourceFileName = @PARM_FileName
			AND COALESCE(Processedstatus, 0) = 0
			AND Processedstatus IS NULL
		GROUP BY Audiometermodel
				, Audiometermake
				, Audiometerserialnumber

	IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_INSTRUMENT)
	BEGIN
	BEGIN TRANSACTION
	DECLARE @CountInstrument INT 
		DECLARE @CurrentNumberOUTInstrument INT
		DECLARE @NewSerialNumberLowInstrument INT
		SET @CountInstrument = (SELECT COUNT(*) FROM #TMP_NEW_INSTRUMENT)

		EXEC dbo.up_EXM_GetSerialNumber 'INSTRUMENT', @CountInstrument, @CurrentNumberOUTInstrument OUTPUT

		IF @CurrentNumberOUTInstrument <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new INSTRUMENT.' 
			RETURN
		END

		SET @NewSerialNumberLowInstrument = @CurrentNumberOUTInstrument - (@CountInstrument - 1)

		UPDATE #TMP_NEW_INSTRUMENT SET INSTRUMENT_ID = @NewSerialNumberLowInstrument + (ID-1)

		INSERT INTO dbo.INSTRUMENT(INSTRUMENT_ID, MOD_USR_NAME, MOD_DATE_TIME, MASTER_FORM_ID, MAKE_MODEL, SERIAL_NUMBER, CAL_INTERVAL, INSTRUMENT_TYPE, LOCATION, LAST_CALIBRATED_DATE, NOTE, ORG2_ID)	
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
				, NOTE,ORG2_ID
		FROM #TMP_NEW_INSTRUMENT
		COMMIT
	END

	--====================================================================================================================
	-- Update known instrument ids
	UPDATE LHI
	SET	LHI.Instrument_Id = I.INSTRUMENT_ID
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN dbo.Instrument I ON LHI.audiometermodel = I.MAKE_MODEL
								AND LHI.Audiometermake = I.Location
								AND LHI.AudiometerSerialNumber = I.SERIAL_NUMBER
	WHERE LHI.Testlocationcode = @VAR_TestLocation
		AND LHI.SourceFileName = @PARM_FileName
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Processeddate IS NULL

	--====================================================================================================================
	-- Update calibration dates
	UPDATE I
	SET	I.MOD_USR_NAME = 'LHI_Feed'
		, I.MOD_DATE_TIME = GETDATE()
		, I.LAST_CALIBRATED_DATE = CONVERT(DATETIME, Audiometercalibrationdate)
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN dbo.INSTRUMENT I ON I.INSTRUMENT_ID = LHI.Instrument_Id
	WHERE I.LAST_CALIBRATED_DATE < CONVERT(DATETIME, LHI.AudiometercalibrationdatE)
		AND CONVERT(DATETIME, LHI.Audiometercalibrationdate) < CONVERT(DATETIME, LHI.TestDate)
		AND CONVERT(DATETIME, LHI.Audiometercalibrationdate) < GETDATE()
		AND LHI.Instrument_Id IS NOT NULL
		AND LHI.Audiometercalibrationdate IS NOT NULL
		AND LHI.TestLocationCode = @VAR_TestLocation
		AND LHI.SourceFileName = @PARM_FileName
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Processeddate IS NULL

	--====================================================================================================================
	--Update holding tank statuses
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_Hold'))
	DROP TABLE #TMP_Hold;

	CREATE TABLE #TMP_Hold
	(
		[ID] [bigint] IDENTITY(1,1) NOT NULL
		, [LoadedDate] [datetime] NULL DEFAULT (GETDATE())
		, [Processeddate] [datetime] NULL
		, [Processedstatus] [int] NULL
		, [EMPLOYEE_ID] [varchar](25) NULL
		, [SourceFileName] [nvarchar](128) NOT NULL
		, [EXM_Test_Time] [datetime] NULL
		, [ExamineticsSnd_Id] [numeric](20,0) NOT NULL
		, [Order_ID] [nvarchar](20) NULL
		, [NationalID] [nvarchar](11) NULL
		, [EmployeeID] [nvarchar](11) NULL
		, [LastName] [nvarchar](32) NULL
		, [FirstName] [nvarchar](32) NULL
		, [MiddleInitial] [nvarchar](32) NULL
		, [Sex] [nvarchar](1) NULL
		, [BirthDate] [nvarchar](10) NULL
		, [AgeatTest] [nvarchar](2) NULL
		, [Phone] [nvarchar](20) NULL
		, [AIMKey] [nvarchar](30) NULL
		, [MailingAddress] [nvarchar](50) NULL
		, [MailingCity] [nvarchar](32) NULL
		, [MailingState] [nvarchar](2) NULL
		, [MailingPostalCode] [nvarchar](10) NULL
		, [Test_Id] [numeric](20,0) NULL
		, [TestType] [nvarchar](10) NULL
		, [TestDate] [nvarchar](10) NULL
		, [TesterName] [nvarchar](25) NULL
		, [TesterCert] [nvarchar](25) NULL
		, [CustomerId] [nvarchar](15) NULL
		, [ClinicCode] [nvarchar](5) NULL
		, [CompanyCode] [nvarchar](3) NULL
		, [TestLocationCode] [nvarchar](20) NULL
		, [LEOtoscopics] [nvarchar](20) NULL
		, [LE500HZ] [nvarchar](2) NULL
		, [LE1KHZ] [nvarchar](2) NULL
		, [LE2KHZ] [nvarchar](2) NULL
		, [LE3KHZ] [nvarchar](2) NULL
		, [LE4KHZ] [nvarchar](2) NULL
		, [LE6KHZ] [nvarchar](2) NULL
		, [LE8KHZ] [nvarchar](2) NULL
		, [REOtoscopics] [nvarchar](20) NULL
		, [RE500HZ] [nvarchar](2) NULL
		, [RE1KHZ] [nvarchar](2) NULL
		, [RE2KHZ] [nvarchar](2) NULL
		, [RE3KHZ] [nvarchar](2) NULL
		, [RE4KHZ] [nvarchar](2) NULL
		, [RE6KHZ] [nvarchar](2) NULL
		, [RE8KHZ] [nvarchar](2) NULL
		, [AudiometerMake] [nvarchar](50) NULL
		, [AudiometerModel] [nvarchar](50) NULL
		, [AudiometerSerialNumber] [nvarchar](20) NULL
		, [AudiometerCalibrationDate] [nvarchar](10) NULL
		, [HearingLoss] [nvarchar](1) NULL
		, [HearingTested] [nvarchar](1) NULL
		, [RelativeLoss] [nvarchar](1) NULL
		, [WorkNoise] [nvarchar](1) NULL
		, [DizzinessBalance] [nvarchar](1) NULL
		, [RingingRoaring] [nvarchar](1) NULL
		, [ExcessiveWax] [nvarchar](1) NULL
		, [AchesDrainage] [nvarchar](1) NULL
		, [FirearmsExposure] [nvarchar](1) NULL
		, [HeadInjury] [nvarchar](1) NULL
		, [PrescriptionDrugs] [nvarchar](1) NULL
		, [NoisyHobbies] [nvarchar](1) NULL
		, [MilitaryService] [nvarchar](1) NULL
		, [EarProtectionUsed] [nvarchar](1) NULL
		, [RecentNoiseExposure] [nvarchar](1) NULL
		, [RecentCold] [nvarchar](1) NULL
		, [RecentPhysicianVisit] [nvarchar](1) NULL
		, [Instrument_id] [varchar](12) NULL)

	INSERT INTO #TMP_HOLD (LoadedDate, Processeddate, Processedstatus, EMPLOYEE_ID,SourceFileName,EXM_Test_Time, ExamineticsSnd_Id, Order_ID, NationalID, EmployeeID, LastName, FirstName, MiddleInitial
						, Sex, BirthDate, AgeatTest, Phone, AIMKey, MailingAddress, MailingCity, MailingState, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert, CustomerId
						, ClinicCode, CompanyCode, TestLocationCode, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
						, AudiometerMake, AudiometerModel, AudiometerSerialNumber, AudiometerCalibrationDate, HearingLoss, HearingTested, RelativeLoss, WorkNoise, DizzinessBalance, RingingRoaring
						, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit, Instrument_id)
		SELECT	LHI.LoadedDate 
			   , LHI.Processeddate 
			   , LHI.Processedstatus 
			   , LHI.EMPLOYEE_ID
			   , LHI.SourceFileName
			   , LHI.EXM_Test_Time 
			   , LHI.ExamineticsSnd_Id
			   , LHI.Order_ID
			   , LHI.NationalID
			   , LHI.EmployeeID
			   , LHI.LastName
			   , LHI.FirstName
			   , LHI.MiddleInitial
			   , LHI.Sex 
			   , LHI.BirthDate
			   , LHI.AgeatTest
			   , LHI.Phone
			   , LHI.AIMKey
			   , LHI.MailingAddress
			   , LHI.MailingCity
			   , LHI.MailingState
			   , LHI.MailingPostalCode
			   , LHI.Test_Id
			   , LHI.TestType
			   , LHI.TestDate
			   , LHI.TesterName
			   , LHI.TesterCert
			   , LHI.CustomerId
			   , LHI.ClinicCode
			   , LHI.CompanyCode
			   , LHI.TestLocationCode
			   , LHI.LEOtoscopics
			   , LHI.LE500HZ
			   , LHI.LE1KHZ
			   , LHI.LE2KHZ
			   , LHI.LE3KHZ
			   , LHI.LE4KHZ
			   , LHI.LE6KHZ
			   , LHI.LE8KHZ
			   , LHI.REOtoscopics
			   , LHI.RE500HZ
			   , LHI.RE1KHZ
			   , LHI.RE2KHZ
			   , LHI.RE3KHZ
			   , LHI.RE4KHZ
			   , LHI.RE6KHZ
			   , LHI.RE8KHZ
			   , LHI.AudiometerMake
			   , LHI.AudiometerModel
			   , LHI.AudiometerSerialNumber
			   , LHI.AudiometerCalibrationDate
			   , LHI.HearingLoss 
			   , LHI.HearingTested 
			   , LHI.RelativeLoss 
			   , LHI.WorkNoise 
			   , LHI.DizzinessBalance 
			   , LHI.RingingRoaring 
			   , LHI.ExcessiveWax 
			   , LHI.AchesDrainage 
			   , LHI.FirearmsExposure 
			   , LHI.HeadInjury 
			   , LHI.PrescriptionDrugs 
			   , LHI.NoisyHobbies 
			   , LHI.MilitaryService 
			   , LHI.EarProtectionUsed 
			   , LHI.RecentNoiseExposure 
			   , LHI.RecentCold 
			   , LHI.RecentPhysicianVisit
			   , LHI.Instrument_id
	FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding CSX
		INNER JOIN dbo.EXMCDF_LHI_DataImport LHI ON CSX.NationalID = LHI.NationalID
											AND CSX.Lastname = LHI.Lastname
											AND CSX.Firstname = LHI.Firstname
											AND CSX.Testdate = LHI.Testdate
											AND COALESCE(NULLIF(LTRIM(CSX.TestType), ''), 'A')  = COALESCE(NULLIF(LTRIM(LHI.TestType), ''), 'A')
											AND CSX.LEOtoscopics = LHI.LEOtoscopics
											AND CSX.LE500HZ = LHI.LE500HZ
											AND CSX.LE1KHZ = LHI.LE1KHZ 
											AND CSX.LE2KHZ = LHI.LE2KHZ 
											AND CSX.LE3KHZ = LHI.LE3KHZ 
											AND CSX.LE4KHZ = LHI.LE4KHZ 
											AND CSX.LE6KHZ = LHI.LE6KHZ 
											AND CSX.LE8KHZ = LHI.LE8KHZ 
											AND CSX.REOtoscopics = LHI.REOtoscopics
											AND CSX.RE500HZ = LHI.RE500HZ
											AND CSX.RE1KHZ = LHI.RE1KHZ 
											AND CSX.RE2KHZ = LHI.RE2KHZ 
											AND CSX.RE3KHZ = LHI.RE3KHZ 
											AND CSX.RE4KHZ = LHI.RE4KHZ 
											AND CSX.RE6KHZ = LHI.RE6KHZ 
											AND CSX.RE8KHZ = LHI.RE8KHZ
	WHERE LHI.EMPLOYEE_ID IS NOT NULL 
		AND COALESCE(LHI.Processedstatus, 0) <> 4096
		AND LHI.Processeddate IS NOT NULL
		AND (CSX.Processeddate <> LHI.Processeddate
			OR CSX.Processedstatus <> LHI.Processedstatus)

	UPDATE CSX
	SET CSX.EMPLOYEE_ID = LHI.EMPLOYEE_ID
		, CSX.Processeddate = LHI.Processeddate
		, CSX.Processedstatus = LHI.Processedstatus		
	FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding CSX
		INNER JOIN #TMP_Hold LHI ON CSX.NationalID = LHI.NationalID
								AND CSX.LastName = LHI.LastName
								AND CSX.FirstName = LHI.FirstName
								AND CSX.TestDate = LHI.TestDate
								AND COALESCE(NULLIF(LTRIM(CSX.TestType), ''), 'A')  = COALESCE(NULLIF(LTRIM(LHI.TestType), ''), 'A')
								AND CSX.LEOtoscopics = LHI.LEOtoscopics
								AND CSX.LE500HZ = LHI.LE500HZ
								AND CSX.LE1KHZ = LHI.LE1KHZ 
								AND CSX.LE2KHZ = LHI.LE2KHZ 
								AND CSX.LE3KHZ = LHI.LE3KHZ 
								AND CSX.LE4KHZ = LHI.LE4KHZ 
								AND CSX.LE6KHZ = LHI.LE6KHZ 
								AND CSX.LE8KHZ = LHI.LE8KHZ 
								AND CSX.REOtoscopics = LHI.REOtoscopics
								AND CSX.RE500HZ = LHI.RE500HZ
								AND CSX.RE1KHZ = LHI.RE1KHZ 
								AND CSX.RE2KHZ = LHI.RE2KHZ 
								AND CSX.RE3KHZ = LHI.RE3KHZ 
								AND CSX.RE4KHZ = LHI.RE4KHZ 
								AND CSX.RE6KHZ = LHI.RE6KHZ 
								AND CSX.RE8KHZ = LHI.RE8KHZ 
								AND LHI.Testlocationcode = 'CSX'
	WHERE LHI.EMPLOYEE_ID IS NOT NULL 
		AND COALESCE(LHI.Processedstatus, 0) <> 4096
		AND LHI.Processeddate IS NOT NULL
		AND (CSX.Processeddate <> LHI.Processeddate
			OR CSX.Processedstatus <> LHI.Processedstatus)
	--====================================================================================================================
	-- Error Checking
	-- Ignore Future Dates
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET	Processeddate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 256
	WHERE SourceFileName = @PARM_FileName
		AND TestDate > GETDATE()	
		AND COALESCE(Processedstatus, 0) = 0
		AND Processeddate IS NULL

	-- Check for duplicate participant/tests
	-- Check if another duplicate participant/test exists in the same file = 8
	UPDATE LHI
	SET	LHI.Processeddate = GETDATE()
		, LHI.Processedstatus = COALESCE(Processedstatus, 0) + 8
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN
			(
				SELECT  LastName, FirstName, SourceFileName, TestLocationCode, LEOtoscopics, COALESCE(NULLIF(LTRIM(TestType),''),'A') 'TestType'
						, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics
						, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
				FROM dbo.EXMCDF_LHI_DataImport LHI
				GROUP BY  LastName, FirstName, SourceFileName, TestLocationCode, LEOtoscopics, COALESCE(NULLIF(LTRIM(TestType),''),'A')
						, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ, REOtoscopics
						, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
				HAVING	COUNT(LastName) > 1
			) DUP ON DUP.LastName =  LHI.LastName
				AND DUP.FirstName =  LHI.FirstName
				AND DUP.SourceFileName = LHI.SourceFileName
				AND DUP.TestLocationCode = LHI.TestLocationCode
				AND DUP.LEOtoscopics = LHI.LEOtoscopics
				AND COALESCE(NULLIF(LTRIM(DUP.TestType),''),'A') = COALESCE(NULLIF(LTRIM(LHI.TestType),''),'A')
				AND DUP.LE500HZ = LHI.LE500HZ
				AND DUP.LE1KHZ = LHI.LE1KHZ 
				AND DUP.LE2KHZ = LHI.LE2KHZ 
				AND DUP.LE3KHZ = LHI.LE3KHZ 
				AND DUP.LE4KHZ = LHI.LE4KHZ 
				AND DUP.LE6KHZ = LHI.LE6KHZ 
				AND DUP.LE8KHZ = LHI.LE8KHZ 
				AND DUP.REOtoscopics = LHI.REOtoscopics
				AND DUP.RE500HZ = LHI.RE500HZ
				AND DUP.RE1KHZ = LHI.RE1KHZ 
				AND DUP.RE2KHZ = LHI.RE2KHZ 
				AND DUP.RE3KHZ = LHI.RE3KHZ 
				AND DUP.RE4KHZ = LHI.RE4KHZ 
				AND DUP.RE6KHZ = LHI.RE6KHZ 
				AND DUP.RE8KHZ = LHI.RE8KHZ
	WHERE LHI.ID NOT IN (SELECT MIN(ID)
						FROM dbo.EXMCDF_LHI_DataImport
						GROUP BY LastName, FirstName, Sourcefilename, Testlocationcode, LEOtoscopics, COALESCE(NULLIF(LTRIM(TestType),''),'A')
								, LE500HZ, LE1KHZ,LE2KHZ,LE3KHZ,LE4KHZ,LE6KHZ,LE8KHZ,REOtoscopics,RE500HZ,RE1KHZ, RE2KHZ,RE3KHZ,RE4KHZ,RE6KHZ,RE8KHZ
						HAVING	COUNT(LastName) > 1) 
		AND LHI.SourceFileName = @PARM_FileName
		AND COALESCE(Processedstatus, 0) = 0
		AND Processeddate IS NULL

	--====================================================================================================================
	--Move to Holding Tank
	INSERT INTO dbo.EXMCDF_LHI_DataImport_CSX_Holding (LoadedDate, Processeddate, Processedstatus, EMPLOYEE_ID, SourceFileName, ExamineticsSnd_Id, Order_ID
													, NationalID, EmployeeID, LastName, FirstName, MiddleInitial, Sex, BirthDate, AgeatTest, Phone, AIMKey
													, MailingAddress, MailingCity, MailingState, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert
													, CustomerId, ClinicCode, CompanyCode, TestLocationCode, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ
													, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ, AudiometerMake, AudiometerMode 
													, AudiometerSerialNumber, AudiometerCalibrationDate, HearingLoss, HearingTested, RelativeLoss, WorkNoise
													, DizzinessBalance, RingingRoaring, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs
													, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit, instrument_id)
		SELECT	LoadedDate, Processeddate, Processedstatus, EMPLOYEE_ID, SourceFileName, ExamineticsSnd_Id, Order_ID
				, NationalID, EmployeeID, LastName, FirstName, MiddleInitial, Sex, BirthDate, AgeatTest, Phone, AIMKey
				, MailingAddress, MailingCity, MailingState, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert
				, CustomerId, ClinicCode, CompanyCode, TestLocationCode, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ
				, LE8KHZ, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ, AudiometerMake, AudiometerModel
				, AudiometerSerialNumber, AudiometerCalibrationDate, HearingLoss, HearingTested, RelativeLoss, WorkNoise
				, DizzinessBalance, RingingRoaring, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs
				, NoisyHobbies, MilitaryService, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisit,  instrument_id
		FROM dbo.EXMCDF_LHI_DataImport
		WHERE Sourcefilename = @PARM_FileName 
			AND TestLocationCode = 'CSX' 
			AND NULLIF(EmployeeID,'') IS NULL 
			AND COALESCE(Processedstatus, 0) = 0
			AND Processeddate IS NULL
			AND (LastName + '|' + FirstName + '|' + BirthDate + '|' + COALESCE(NULLIF(LTRIM(TestType),''),'A') + '|' + TestDate + '|' 
				+ LEOtoscopics + '|' + LE500HZ + '|' + LE1KHZ + '|' + LE2KHZ + '|' + LE3KHZ + '|' + LE4KHZ + '|' + LE6KHZ + '|' + LE8KHZ + '|'
				+ REOtoscopics + '|' + RE500HZ + '|' + RE1KHZ + '|' + RE2KHZ + '|' + RE3KHZ + '|' + RE4KHZ + '|' +  RE6KHZ + '|' + RE8KHZ)
				NOT IN (SELECT (LastName + '|' + FirstName + '|' + BirthDate + '|' + COALESCE(NULLIF(LTRIM(TestType),''),'A') + '|' + TestDate + '|' 
								+ LEOtoscopics + '|' + LE500HZ + '|' + LE1KHZ + '|' + LE2KHZ + '|' + LE3KHZ + '|' + LE4KHZ + '|' + LE6KHZ + '|' + LE8KHZ + '|'
								+ REOtoscopics + '|' + RE500HZ + '|' + RE1KHZ + '|' + RE2KHZ + '|' + RE3KHZ + '|' + RE4KHZ + '|' +  RE6KHZ + '|' + RE8KHZ) 
						FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding) 
		
		-- Flag any CSX records with no XID
		UPDATE dbo.EXMCDF_LHI_DataImport
		SET Processeddate = GETDATE()
			, Processedstatus = COALESCE(Processedstatus, 0) + 4096
		WHERE Sourcefilename = @PARM_FileName
			AND TestLocationCode = 'CSX'
			AND NULLIF(Employeeid,'') IS NULL
			AND COALESCE(Processedstatus, 0) = 0
			AND Processeddate IS NULL

	--====================================================================================================================
	-- Check if aim key or order key is blank = 16
	IF @PARM_CompanyNo = '100500'
	BEGIN
		UPDATE dbo.EXMCDF_LHI_DataImport
		SET Processeddate = GETDATE()
			, Processedstatus = COALESCE(Processedstatus, 0) + 16
		WHERE Sourcefilename = @PARM_FileName
			AND TestLocationCode = @VAR_TestLocation
			AND NULLIF(Aimkey, '') IS NULL
			AND NULLIF(Order_id,'') IS NULL
	END

	--====================================================================================================================
	-- Check if second_id IS NULL = 32
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET Processeddate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 32
	WHERE SourceFileName = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND NULLIF(EmployeeID, '') IS NULL
		AND COALESCE(Processedstatus, 0) = 0
		AND Processeddate IS NULL

	-- Check if first name or last name IS NULL
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET Processeddate = GETDATE()
		, Processedstatus = COALESCE(Processedstatus, 0) + 64
	WHERE Sourcefilename = @PARM_FileName
		AND	TestLocationCode = @VAR_TestLocation
		AND (NULLIF(LastName, '') IS NULL OR NULLIF(FirstName, '') IS NULL)

	-- Update NR = 99
	--	NT = 92, Nulls =92
	UPDATE dbo.EXMCDF_LHI_DataImport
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
	WHERE (LE500hz IS NULL  OR LE500hz IN('NR','NT') 
			OR LE1KHZ IS NULL  OR LE1KHZ IN('NR','NT')  
			OR LE2KHZ IS NULL  OR LE2KHZ IN('NR','NT')  
			OR LE3KHZ IS NULL  OR LE3KHZ IN('NR','NT')  
			OR LE4KHZ IS NULL  OR LE4KHZ IN('NR','NT')  
			OR LE6KHZ IS NULL  OR LE6KHZ IN('NR','NT')  
			OR LE8KHZ IS NULL  OR LE8KHZ IN('NR','NT')  
			OR RE500hz IS NULL OR  RE500hz IN('NR','NT') 
			OR RE1KHZ IS NULL  OR RE1KHZ IN('NR','NT')  
			OR RE2KHZ IS NULL  OR RE2KHZ IN('NR','NT') 
			OR RE3KHZ IS NULL  OR RE3KHZ IN('NR','NT')  
			OR RE4KHZ IS NULL  OR RE4KHZ IN('NR','NT')   
			OR RE6KHZ IS NULL  OR RE6KHZ IN('NR','NT')  
			OR RE8KHZ IS NULL  OR RE8KHZ IN('NR','NT')) 
		AND	Sourcefilename = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND COALESCE(Processedstatus, 0) = 0
		AND Processeddate IS NULL
		
	--====================================================================================================================
	--Update file with Datapipe employee ids
	UPDATE LHI
	SET LHI.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_LHI_DataImport LHI
		LEFT OUTER JOIN Personnel P ON RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(P.SECOND_ID)), @INT_SecondIdLength) = RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(LHI.EmployeeID)), @INT_SecondIdLength) 
								AND P.ORG2_ID = @PARM_CompanyNo
	WHERE LHI.SourceFileName = @PARM_FileName
		AND LHI.Testlocationcode = @VAR_TestLocation
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Processeddate IS NULL

	-- Update Personnel's birthdate if null
	UPDATE P
	SET	P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
		, P.BIRTH_DATE = COALESCE(NULLIF(LHI.BirthDate, ''), '19700101')
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN  Personnel P ON P.EMPLOYEE_ID = LHI.EMPLOYEE_ID
	WHERE LHI.Sourcefilename = @PARM_FileName
		AND LHI.TestLocationCode = @VAR_TestLocation
		AND LHI.Employee_id IS NOT NULL 
		AND (P.BIRTH_DATE IS NULL
			OR (P.BIRTH_DATE = '19700101' AND COALESCE(NULLIF(LHI.BirthDate, ''), '19700101') <> '19700101'))
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Processeddate IS NULL

	--Update Personnel's Address if null
	UPDATE P
	SET	P.HOME_ADDRESS = LHI.MailingAddress
		, P.HOME_CITY = LHI.MailingCity
		, P.HOME_STATE_PROV = LHI.MailingState
		, P.HOME_ZIP_PC = LHI.Mailingpostalcode
		, P.MOD_USR_NAME = @VAR_CurrentUser
		, P.MOD_DATE_TIME = GETDATE()
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN dbo.Personnel P ON P.EMPLOYEE_ID = LHI.EMPLOYEE_ID
	WHERE LHI.SourceFileName = @PARM_FileName
		AND LHI.Testlocationcode = @VAR_TestLocation 
		AND LHI.EMPLOYEE_ID IS NOT NULL 
		AND (COALESCE(NULLIF(P.HOME_ADDRESS,''), NULL) IS NULL
			OR COALESCE(NULLIF(P.HOME_CITY,''), NULL) IS NULL
			OR COALESCE(NULLIF(P.HOME_STATE_PROV ,''), NULL) IS NULL
			OR COALESCE(NULLIF(P.HOME_ZIP_PC ,''), NULL) IS NULL)
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Processeddate IS NULL

	--====================================================================================================================
	-- Add new employees
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_NEW_PERSONNEL'))
	DROP TABLE #TMP_NEW_PERSONNEL;

	CREATE TABLE #TMP_NEW_PERSONNEL (
		[ID] [int] IDENTITY(1,1) NOT NULL,
		[EMPLOYEE_ID] [varchar](25) NULL,
		[MOD_USR_NAME] [varchar](20) NULL,
		[MOD_DATE_TIME] [datetime] NULL,
		[SECOND_ID] [varchar](25) NULL,
		[LAST_NAME] [varchar](30) NULL,
		[FIRST_NAME] [varchar](30) NULL,
		[MIDDLE_NAME] [varchar](30) NULL,
		[FORMER_NAME] [varchar](30) NULL,
		[NICKNAME] [varchar](30) NULL,
		[WORK_ADDRESS] [varchar](250) NULL,
		[WORK_PHONE] [varchar](25) NULL,
		[WORK_FAX] [varchar](25) NULL,
		[WORK_MOBILE] [varchar](25) NULL,
		[WORK_PAGER] [varchar](25) NULL,
		[WORK_EMAIL] [varchar](256) NULL,
		[SUPERVISOR_ID] [varchar](25) NULL,
		[ESTAB_NUM] [char](1) NULL,
		[ESTAB_ID] [varchar](12) NULL,
		[EMPLOYMENT_STATUS] [varchar](12) NULL,
		[SENIORITY_DATE] [datetime] NULL,
		[GRADE] [varchar](12) NULL,
		[TITLE] [varchar](30) NULL,
		[WORK_FREQUENCY] [varchar](6) NULL,
		[FIRST_START_DATE] [datetime] NULL,
		[CURRENT_START_DATE] [datetime] NULL,
		[LAST_WORKED_DATE] [datetime] NULL,
		[CONTRACTOR_ID] [varchar](12) NULL,
		[EMPLOYEE_TYPE] [varchar](12) NULL,
		[PAY_BASIS] [varchar](10) NULL,
		[SHIFT_ESTAB_NUM] [char](1) NULL,
		[SHIFT_ESTAB_ID] [varchar](12) NULL,
		[SHIFT_ID] [varchar](12) NULL,
		[GENDER] [varchar](6) NULL,
		[MARITAL_STATUS] [varchar](10) NULL,
		[RACE] [varchar](10) NULL,
		[HOME_ADDRESS] [varchar](250) NULL,
		[HOME_CITY] [varchar](50) NULL,
		[HOME_COUNTY_PARISH] [varchar](20) NULL,
		[HOME_STATE_PROV] [varchar](10) NULL,
		[HOME_ZIP_PC] [varchar](10) NULL,
		[HOME_COUNTRY] [varchar](20) NULL,
		[CITIZENSHIP] [varchar](20) NULL,
		[BIRTH_DATE] [datetime] NULL,
		[SOCIAL_ID] [varchar](25) NULL,
		[DEPENDENTS_NUMBER] [smallint] NULL,
		[EMERGENCY_CONTACT] [text] NULL,
		[HOME_PHONE] [varchar](25) NULL,
		[HOME_MOBILE] [varchar](25) NULL,
		[HOME_EMAIL] [varchar](256) NULL,
		[PERSONAL_NOTES] [text] NULL,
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
		[ORG_DATE] [datetime] NULL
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
		WHERE Sourcefilename = @PARM_FileName
			AND TestLocationCode = @VAR_TestLocation
			AND EMPLOYEE_ID IS NULL 
			AND COALESCE(Processedstatus, 0) = 0
			AND Processeddate IS NULL

	IF EXISTS (SELECT ID FROM #TMP_NEW_PERSONNEL) 
	BEGIN
	BEGIN TRANSACTION

		DECLARE @Count int 
		DECLARE @CurrentNumberOUT int
		DECLARE @NewSerialNumberLow int
		SET @Count = (SELECT COUNT(*) FROM #TMP_NEW_PERSONNEL)

		EXEC dbo.up_EXM_GetSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT OUTPUT

		IF @CurrentNumberOUT <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

		SET @NewSerialNumberLow = @CurrentNumberOUT - (@Count - 1)

		UPDATE #TMP_NEW_PERSONNEL SET Employee_id = @NewSerialNumberLow + (ID-1)
				
		INSERT INTO dbo.PERSONNEL(EMPLOYEE_ID,MOD_USR_NAME,MOD_DATE_TIME,SECOND_ID,LAST_NAME,FIRST_NAME
								,MIDDLE_NAME,FORMER_NAME,NICKNAME,WORK_ADDRESS,WORK_PHONE,WORK_FAX
								,WORK_MOBILE,WORK_PAGER,WORK_EMAIL,SUPERVISOR_ID,ESTAB_NUM,ESTAB_ID,EMPLOYMENT_STATUS
								,SENIORITY_DATE,GRADE,TITLE,WORK_FREQUENCY,FIRST_START_DATE,CURRENT_START_DATE
								,LAST_WORKED_DATE,CONTRACTOR_ID,EMPLOYEE_TYPE,PAY_BASIS,SHIFT_ESTAB_NUM
								,SHIFT_ESTAB_ID,SHIFT_ID,GENDER,MARITAL_STATUS,RACE,HOME_ADDRESS,HOME_CITY
								,HOME_COUNTY_PARISH,HOME_STATE_PROV,HOME_ZIP_PC,HOME_COUNTRY,CITIZENSHIP,BIRTH_DATE
								,SOCIAL_ID,DEPENDENTS_NUMBER,EMERGENCY_CONTACT,HOME_PHONE,HOME_MOBILE,HOME_EMAIL,
								PERSONAL_NOTES,ORG0_NUM,ORG0_ID,ORG1_NUM,ORG1_ID,ORG2_NUM,ORG2_ID,ORG3_NUM,ORG3_ID,
								ORG4_NUM,ORG4_ID,ORG5_NUM,ORG5_ID,ORG6_NUM,ORG6_ID,ORG7_NUM,ORG7_ID,ORG8_NUM,ORG8_ID
								,ORG9_NUM,ORG9_ID,ORG_DATE)
			SELECT	EMPLOYEE_ID,MOD_USR_NAME,MOD_DATE_TIME,SECOND_ID,LAST_NAME,FIRST_NAME
					,MIDDLE_NAME,FORMER_NAME,NICKNAME,WORK_ADDRESS,WORK_PHONE,WORK_FAX
					,WORK_MOBILE,WORK_PAGER,WORK_EMAIL,SUPERVISOR_ID,ESTAB_NUM,ESTAB_ID,EMPLOYMENT_STATUS
					,SENIORITY_DATE,GRADE,TITLE,WORK_FREQUENCY,FIRST_START_DATE,CURRENT_START_DATE
					,LAST_WORKED_DATE,CONTRACTOR_ID,EMPLOYEE_TYPE,PAY_BASIS,SHIFT_ESTAB_NUM
					,SHIFT_ESTAB_ID,SHIFT_ID,GENDER,MARITAL_STATUS,RACE,HOME_ADDRESS,HOME_CITY
					,HOME_COUNTY_PARISH,HOME_STATE_PROV,HOME_ZIP_PC,HOME_COUNTRY,CITIZENSHIP,BIRTH_DATE
					,SOCIAL_ID,DEPENDENTS_NUMBER,EMERGENCY_CONTACT,HOME_PHONE,HOME_MOBILE,HOME_EMAIL,
					PERSONAL_NOTES,ORG0_NUM,ORG0_ID,ORG1_NUM,ORG1_ID,ORG2_NUM,ORG2_ID,ORG3_NUM,ORG3_ID,
					ORG4_NUM,ORG4_ID,ORG5_NUM,ORG5_ID,ORG6_NUM,ORG6_ID,ORG7_NUM,ORG7_ID,ORG8_NUM,ORG8_ID
					,ORG9_NUM,ORG9_ID,ORG_DATE
			FROM	#TMP_NEW_PERSONNEL
	COMMIT 
	END

	--====================================================================================================================
	--Update file with Datapipe EMPLOYEE_ID
	UPDATE LHI
	SET LHI.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM dbo.EXMCDF_LHI_DataImport LHI
		LEFT OUTER JOIN Personnel P ON RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(P.SECOND_ID)), @INT_SecondIdLength) = RIGHT(REPLICATE('0', @INT_SecondIdLength) + LTRIM(RTRIM(LHI.EmployeeID)), @INT_SecondIdLength)
							AND P.ORG2_ID = @PARM_CompanyNo
	WHERE LHI.Sourcefilename = @PARM_FileName
		AND LHI.TestLocationCode = @VAR_TestLocation
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Processeddate IS NULL

	--====================================================================================================================
	--	Test already exist in database
	UPDATE LHI
	SET LHI.Processeddate = GETDATE()
		, LHI.Processedstatus = COALESCE(LHI.Processedstatus, 0) + 128
	FROM dbo.EXMCDF_LHI_DataImport LHI
		INNER JOIN dbo.Hearing H ON H.EMPLOYEE_ID = LHI.EMPLOYEE_ID
								AND H.TEST_DATE = LHI.TestDate
								AND COALESCE(NULLIF(LTRIM(H.TEST_TYPE),''),'A') = COALESCE(NULLIF(LTRIM(LHI.TestType),''),'A')
								AND H.LEFT_500HZ = LHI.LE500HZ
								AND H.LEFT_1KHZ = LHI.LE1KHZ
								AND H.LEFT_2KHZ = LHI.LE2KHZ
								AND H.LEFT_3KHZ = LHI.LE3KHZ
								AND H.LEFT_4KHZ = LHI.LE4KHZ
								AND H.LEFT_6KHZ = LHI.LE6KHZ
								AND H.LEFT_8KHZ = LHI.LE8KHZ
								AND H.RIGHT_500HZ = LHI.RE500hz
								AND H.RIGHT_1KHZ = LHI.RE1KHZ
								AND H.RIGHT_2KHZ = LHI.RE2KHZ
								AND H.RIGHT_3KHZ = LHI.RE3KHZ
								AND H.RIGHT_4KHZ = LHI.RE4KHZ
								AND H.RIGHT_6KHZ = LHI.RE6KHZ
								AND H.RIGHT_8KHZ = LHI.RE8KHZ 
	WHERE LHI.SourceFileName = @PARM_FileName 
		AND LHI.TestLocationCode = @VAR_TestLocation
		AND COALESCE(LHI.Processedstatus, 0) = 0
		AND LHI.Processeddate IS NULL

	--====================================================================================================================
	--Update Test Times in File
	DECLARE @Test_Date DATETIME
	DECLARE @Test_Time DATETIME

	DECLARE @id BIGINT
	DECLARE @Emp_id VARCHAR(25)

	DECLARE TEST_Cursor cursor for 
		SELECT	ID
				, EMPLOYEE_ID
				, TESTDATE
				, EXM_TEST_TIME
		FROM dbo.EXMCDF_LHI_DataImport 
		where SourceFileName = @PARM_FileName 
			AND TestLocationCode = @VAR_TestLocation 
			AND COALESCE(Processedstatus, 0) = 0
			AND Processeddate IS NULL
		ORDER BY EMPLOYEE_ID
				, TestDate
				, TestType  

		OPEN TEST_Cursor
	
		FETCH NEXT FROM TEST_Cursor into @ID, @Emp_id, @TEST_DATE, @TEST_TIME
		WHILE @@Fetch_status = 0 
		BEGIN
			DECLARE @NewTestTime datetime
			SET @NewTestTime = @Date_DefaultTestTime
				
			SET @NewTestTime = (SELECT DATEADD(MINUTE, 1, MAX(Test_Time))
			FROM 
			(
				SELECT	EMPLOYEE_ID
						, TestDate AS Test_Date
						, EXM_Test_Time AS Test_Time
				FROM dbo.EXMCDF_LHI_DataImport
				WHERE SourceFileName = @PARM_FileName
					AND TestLocationCode = @VAR_TestLocation 
					AND COALESCE(Processedstatus, 0) = 0
					AND Processeddate IS NULL
					AND EXM_Test_Time <=  @Date_DefaultTestTime
					AND EMPLOYEE_ID = @Emp_id 
					AND TestDate = @Test_Date

				UNION
				SELECT	H.EMPLOYEE_ID
						, H.TEST_DATE
						, H.TEST_TIME
				FROM dbo.HEARING H
					INNER JOIN dbo.EXMCDF_LHI_DataImport LHI ON LHI.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND LHI.TestDate = H.TEST_DATE
				WHERE LHI.SourceFileName = @PARM_FileName
					AND LHI.TestLocationCode = @VAR_TestLocation 
						and LHI.Processeddate IS NULL
						AND LHI.Processedstatus IS NULL
						AND H.EMPLOYEE_ID = @Emp_id 
						AND H.TEST_DATE = @Test_Date
						AND H.TEST_TIME <=  @Date_DefaultTestTime
			) Z			
			GROUP BY Z.EMPLOYEE_ID
					, Z.Test_Date)

			IF @NewTestTime IS NULL 
			BEGIN
				SET @NewTestTime = @Date_DefaultTestTime
			END
						
			UPDATE dbo.EXMCDF_LHI_DataImport
			SET EXM_Test_Time = @NewTestTime
			WHERE id = @Id

			FETCH NEXT FROM TEST_Cursor INTO @ID, @Emp_id, @TEST_DATE, @TEST_TIME

		END

	CLOSE TEST_Cursor
	DEALLOCATE TEST_Cursor

	--====================================================================================================================
	-- HEARING
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_NEW_HEARING'))
	DROP TABLE #TMP_NEW_HEARING;


	CREATE TABLE #TMP_NEW_HEARING(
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
		[D1] [datetime] NULL)

	INSERT INTO	#TMP_NEW_HEARING (MOD_USR_NAME, MOD_DATE_TIME, EMPLOYEE_ID, TEST_DATE, TEST_TIME, TEST_TYPE, NOISE_EXPOSURE, INSTRUMENT_ID
								, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ, LEFT_OSCOPE
								, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, RIGHT_OSCOPE
								, T1, T0, D1, ORG1_ID, ORG2_ID, ORG9_ID)
		SELECT	@VAR_CurrentUser	AS MOD_USR_NAME
				, GETDATE()			AS MOD_DATE_TIME
				, LHI.EMPLOYEE_ID	AS EMPLOYEE_ID
				, LHI.TestDate		AS TEST_DATE
				, LHI.EXM_Test_Time	AS TEST_TIME
				, COALESCE(NULLIF(LTRIM(TestType) , '') ,'A') AS TEST_TYPE
				, '999'			AS NOISE_EXPOSURE
				, LHI.Instrument_Id	AS INSTRUMENT_ID
				, LHI.LE500HZ	AS LEFT_500HZ
				, LHI.LE1KHZ	AS LEFT_1KHZ
				, LHI.LE2KHZ	AS LEFT_2KHZ
				, LHI.LE3KHZ	AS LEFT_3KHZ
				, LHI.LE4KHZ	AS LEFT_4KHZ
				, LHI.LE6KHZ	AS LEFT_6KHZ
				, LHI.LE8KHZ	AS LEFT_8KHZ
				, NULLIF(LHI.LEOtoscopics,'') AS LEFT_OSCOPE
				, LHI.RE500HZ	AS RIGHT_500HZ
				, LHI.RE1KHZ	AS RIGHT_1KHZ
				, LHI.RE2KHZ	AS RIGHT_2KHZ
				, LHI.RE3KHZ	AS RIGHT_3KHZ
				, LHI.RE4KHZ	AS RIGHT_4KHZ
				, LHI.RE6KHZ	AS RIGHT_6KHZ
				, LHI.RE8KHZ	AS RIGHT_8KHZ
				, LHI.RE1KHZ	AS RIGHT_1KHZRT
				, NULLIF(LHI.REOtoscopics,'') AS RIGHT_OSCOPE
				, NULLIF(LHI.AudiometerMake + ' | ' + LHI.AudiometerModel + ' | ' + LHI.AudiometerSerialNumber, ' |  | ') AS T0
				, NULLIF (LHI.TesterName + ' | ' + LHI.TesterCert,' | ') AS T1
				, LHI.AudiometerCalibrationDate AS D1
				,'EXAMINETICS'		AS ORG1_ID
				, @VAR_CompanyNo	AS ORG2_ID
				, CASE WHEN LHI.testlocationcode = 'CSX' THEN P.ORG9_ID ELSE NULL END AS ORG9_ID
		FROM dbo.EXMCDF_LHI_DataImport LHI
			LEFT JOIN dbo.Personnel P ON P.EMPLOYEE_ID = LHI.EMPLOYEE_ID
		WHERE LHI.SourceFileName = @PARM_FileName
			AND LHI.Testlocationcode = @VAR_TestLocation 
			AND COALESCE(Processedstatus, 0) = 0
			AND LHI.Processeddate IS NULL

	IF EXISTS(SELECT TOP 1 id FROM #TMP_NEW_HEARING)
	BEGIN
		DECLARE @VAR_BatchID VARCHAR(20)
		
		EXEC dbo.up_EXM_GETSerialNumber 'BATCH', 1, @VAR_BatchID OUTPUT

		IF @VAR_BatchID <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new batch.' 
			RETURN
		END

		INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop)
			VALUES (@VAR_BatchID, @VAR_CurrentUser, GETDATE(), @VAR_CurrentUser, NULL, '3RD_PARTY', 'LHI Feed', @VAR_CompanyNo, GETDATE(), GETDATE())

		BEGIN TRANSACTION
		INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ESTAB_NUM, ESTAB_ID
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
		COMMIT
	END

	--====================================================================================================================
	-- Aim Key  --UP Only for now
	IF @PARM_CompanyNo = '100500'
	BEGIN
		IF EXISTS (	SELECT *		
					FROM tempdb.dbo.sysobjects o
					WHERE o.xtype in ('U')
					and o.id = object_id(N'tempdb..#TMP_VendorTestRef'))
		DROP TABLE #TMP_VendorTestRef;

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

		INSERT INTO #TMP_VendorTestRef([TestRecordType_ID], [EMPLOYEE_ID], [RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
			SELECT	47				AS TestRecordType_ID
					, EMPLOYEE_ID	AS EMPLOYEE_ID
					, TestDate		AS RECORD_DATE
					, EXM_Test_Time AS RECORD_TIME
					, @Vendor_ID	AS Vendor_ID
					, @Ref_AimKey	AS RefType_ID
					, AIMKey		AS REF_STR
					, GETDATE()		AS MOD_DATE_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
		FROM dbo.EXMCDF_LHI_DataImport
		WHERE Sourcefilename = @PARM_FileName
			AND TestLocationCode = @VAR_TestLocation
			AND NULLIF(AIMKey,'') IS NOT NULL
			AND Processeddate IS NULL
		GROUP BY EMPLOYEE_ID
				, TestDate
				, AIMKey
				, EXM_Test_Time
	
		BEGIN TRANSACTION	
		INSERT INTO [dbo].[EXM_VendorTestRef] ([TestRecordType_ID], [EMPLOYEE_ID], [RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
			SELECT [TestRecordType_ID]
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
								INNER JOIN #TMP_VendorTestRef N	ON N.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND N.RECORD_DATE = H.RECORD_DATE
															AND N.RECORD_TIME = H.RECORD_TIME
															AND N.RefType_ID = H.RefType_ID)
		COMMIT  
	END         

	--====================================================================================================================
	-- Order Key
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_VendorTestRefOrder'))
	DROP TABLE #TMP_VendorTestRefOrder;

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

	INSERT INTO #TMP_VendorTestRefOrder ([TestRecordType_ID], [EMPLOYEE_ID], [RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
			SELECT	47				AS TestRecordType_ID
					, EMPLOYEE_ID	AS EMPLOYEE_ID
					, TestDate		AS RECORD_DATE
					, EXM_Test_Time AS RECORD_TIME
					, @Vendor_ID	AS Vendor_ID
					, @Ref_AimKey	AS RefType_ID
					, AIMKey		AS REF_STR
					, GETDATE()		AS MOD_DATE_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
			FROM dbo.EXMCDF_LHI_DataImport
			WHERE SourceFileName = @PARM_FileName
				AND TestLocationCode = @VAR_TestLocation
				AND NULLIF(Order_ID,'') IS NOT NULL
				AND Processeddate IS NULL
			GROUP BY EMPLOYEE_ID
					, TestDate
					, Order_ID
					, EXM_Test_Time

	BEGIN TRANSACTION	
	INSERT INTO [dbo].[EXM_VendorTestRef]([TestRecordType_ID], [EMPLOYEE_ID], [RECORD_DATE], [RECORD_TIME], [Vendor_ID], [RefType_ID], [REF_STR], [MOD_DATE_TIME], [MOD_USR_NAME])
		SELECT	[TestRecordType_ID]
			   ,[EMPLOYEE_ID]
			   ,[RECORD_DATE]
			   ,[RECORD_TIME]
			   ,[Vendor_ID]
			   ,[RefType_ID]
			   ,[REF_STR]
			   ,[MOD_DATE_TIME]
			   ,[MOD_USR_NAME]
		FROM #TMP_VendorTestRefOrder
		WHERE (EMPLOYEE_ID+CONVERT(VARCHAR(20), RECORD_DATE) + CONVERT(VARCHAR(20), RECORD_TIME) + CONVERT(VARCHAR(20), RefType_ID)) 
			NOT IN (SELECT N.EMPLOYEE_ID + CONVERT(VARCHAR(20), N.RECORD_DATE) + CONVERT(VARCHAR(20), N.RECORD_TIME) + CONVERT(VARCHAR(20), N.RefType_ID)
					FROM EXM_VendorTestRef H
						INNER JOIN #TMP_VendorTestRefOrder N ON N.EMPLOYEE_ID = H.EMPLOYEE_ID
														AND N.RECORD_DATE = H.RECORD_DATE
														AND N.RECORD_TIME = H.RECORD_TIME
														AND N.RefType_ID = H.RefType_ID)
	COMMIT   

	--====================================================================================================================
	-- Mark all processed
	UPDATE dbo.EXMCDF_LHI_DataImport
	SET	Processeddate = GETDATE()
		, Processedstatus = 0
	WHERE SourceFileName = @PARM_FileName
		AND TestLocationCode = @VAR_TestLocation
		AND ProcessedDate IS NULL
		AND	Processedstatus IS NULL
   
	--====================================================================================================================
	--Update holding tank statuses
	IF EXISTS (	SELECT *		
				FROM tempdb.dbo.sysobjects o
				WHERE o.xtype in ('U')
				and o.id = object_id(N'tempdb..#TMP_Hold2'))
	DROP TABLE #TMP_Hold2;

	CREATE TABLE #TMP_Hold2 
	(
		[ID] [bigint] IDENTITY(1,1) NOT NULL,
		[LoadedDate] [datetime] NULL DEFAULT (GETDATE()),
		[Processeddate] [datetime] NULL,
		[Processedstatus] [int] NULL,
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

	INSERT INTO #TMP_HOLD2(LoadedDate, Processeddate, Processedstatus, EMPLOYEE_ID, SourceFileName, EXM_Test_Time , ExamineticsSnd_Id, Order_ID, NationalID
						, EmployeeID, LastName, FirstName, MiddleInitial, Sex , BirthDate, AgeatTest, Phone, AIMKey, MailingAddress, MailingCity, MailingState
						, MailingPostalCode, Test_Id, TestType, TestDate, TesterName, TesterCert, CustomerId, ClinicCode, CompanyCode, TestLocationCode
						, LEOtoscopics, LE500HZ, LE1KHZ, LE2KHZ, LE3KHZ, LE4KHZ, LE6KHZ, LE8KHZ
						, REOtoscopics, RE500HZ, RE1KHZ, RE2KHZ, RE3KHZ, RE4KHZ, RE6KHZ, RE8KHZ
						, AudiometerMake, AudiometerModel, AudiometerSerialNumber, AudiometerCalibrationDate, HearingLoss, HearingTested, RelativeLoss, WorkNoise 
						, DizzinessBalance, RingingRoaring, ExcessiveWax, AchesDrainage, FirearmsExposure, HeadInjury, PrescriptionDrugs, NoisyHobbies, MilitaryService
						, EarProtectionUsed, RecentNoiseExposure, RecentCold, RecentPhysicianVisi, Instrument_id)
		SELECT	LHI.LoadedDate 
				, LHI.Processeddate 
				, LHI.Processedstatus 
				, LHI.EMPLOYEE_ID
				, LHI.SourceFileName
				, LHI.EXM_Test_Time 
				, LHI.ExamineticsSnd_Id
				, LHI.Order_ID
				, LHI.NationalID
				, LHI.EmployeeID
				, LHI.LastName
				, LHI.FirstName
				, LHI.MiddleInitial
				, LHI.Sex 
				, LHI.BirthDate
				, LHI.AgeatTest
				, LHI.Phone
				, LHI.AIMKey
				, LHI.MailingAddress
				, LHI.MailingCity
				, LHI.MailingState
				, LHI.MailingPostalCode
				, LHI.Test_Id
				, LHI.TestType
				, LHI.TestDate
				, LHI.TesterName
				, LHI.TesterCert
				, LHI.CustomerId
				, LHI.ClinicCode
				, LHI.CompanyCode
				, LHI.TestLocationCode
				, LHI.LEOtoscopics
				, LHI.LE500HZ
				, LHI.LE1KHZ
				, LHI.LE2KHZ
				, LHI.LE3KHZ
				, LHI.LE4KHZ
				, LHI.LE6KHZ
				, LHI.LE8KHZ
				, LHI.REOtoscopics
				, LHI.RE500HZ
				, LHI.RE1KHZ
				, LHI.RE2KHZ
				, LHI.RE3KHZ
				, LHI.RE4KHZ
				, LHI.RE6KHZ
				, LHI.RE8KHZ
				, LHI.AudiometerMake
				, LHI.AudiometerModel
				, LHI.AudiometerSerialNumber
				, LHI.AudiometerCalibrationDate
				, LHI.HearingLoss 
				, LHI.HearingTested 
				, LHI.RelativeLoss 
				, LHI.WorkNoise 
				, LHI.DizzinessBalance 
				, LHI.RingingRoaring 
				, LHI.ExcessiveWax 
				, LHI.AchesDrainage 
				, LHI.FirearmsExposure 
				, LHI.HeadInjury 
				, LHI.PrescriptionDrugs 
				, LHI.NoisyHobbies 
				, LHI.MilitaryService 
				, LHI.EarProtectionUsed 
				, LHI.RecentNoiseExposure 
				, LHI.RecentCold 
				, LHI.RecentPhysicianVisit
				, LHI.Instrument_id
		FROM dbo.EXMCDF_LHI_DataImport LHI
			INNER JOIN dbo.EXMCDF_LHI_DataImport_CSX_Holding CSX ON CSX.NationalId = LHI.NationalID
															AND CSX.LastName = LHI.LastName 
															AND CSX.FirstName = LHI.FirstName 
															AND CSX.TestDate = LHI.TestDate 
															AND COALESCE(NULLIF(LTRIM(CSX.TestType), ''), 'A')  = COALESCE(NULLIF(LTRIM(LHI.TestType), ''), 'A') 
															AND CSX.LEOtoscopics = LHI.LEOtoscopics 
															AND CSX.LE500HZ = LHI.LE500HZ 
															AND CSX.LE1KHZ = LHI.LE1KHZ 
															AND CSX.LE2KHZ = LHI.LE2KHZ 
															AND CSX.LE3KHZ = LHI.LE3KHZ 
															AND CSX.LE4KHZ = LHI.LE4KHZ 
															AND CSX.LE6KHZ = LHI.LE6KHZ 
															AND CSX.LE8KHZ = LHI.LE8KHZ 
															AND CSX.REOtoscopics = LHI.REOtoscopics 
															AND CSX.RE500HZ = LHI.RE500HZ 
															AND CSX.RE1KHZ = LHI.RE1KHZ 
															AND CSX.RE2KHZ = LHI.RE2KHZ 
															AND CSX.RE3KHZ = LHI.RE3KHZ 
															AND CSX.RE4KHZ = LHI.RE4KHZ 
															AND CSX.RE6KHZ = LHI.RE6KHZ 
															AND CSX.RE8KHZ = LHI.RE8KHZ
		WHERE LHI.EMPLOYEE_ID IS NOT NULL
			AND COALESCE(LHI.Processedstatus, 0) <> 4096
			AND LHI.Processeddate IS NOT NULL
			AND (CSX.Processeddate <> LHI.Processeddate
				OR CSX.Processedstatus <> LHI.Processedstatus)

	UPDATE CSX
	SET CSX.EMPLOYEE_ID = LHI.EMPLOYEE_ID
		, CSX.Processeddate = LHI.Processeddate
		, CSX.Processedstatus = LHI.Processedstatus		
	FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding CSX
		INNER JOIN #TMP_Hold2 LHI ON CSX.NationalId = LHI.NationalID
								AND CSX.LastName = LHI.LastName 
								AND CSX.FirstName = LHI.FirstName 
								AND CSX.TestDate = LHI.TestDate 
								AND COALESCE(NULLIF(LTRIM(CSX.TestType), ''), 'A')  = COALESCE(NULLIF(LTRIM(LHI.TestType), ''), 'A') 
								AND CSX.LEOtoscopics = LHI.LEOtoscopics 
								AND CSX.LE500HZ = LHI.LE500HZ 
								AND CSX.LE1KHZ = LHI.LE1KHZ 
								AND CSX.LE2KHZ = LHI.LE2KHZ 
								AND CSX.LE3KHZ = LHI.LE3KHZ 
								AND CSX.LE4KHZ = LHI.LE4KHZ 
								AND CSX.LE6KHZ = LHI.LE6KHZ 
								AND CSX.LE8KHZ = LHI.LE8KHZ 
								AND CSX.REOtoscopics = LHI.REOtoscopics 
								AND CSX.RE500HZ = LHI.RE500HZ 
								AND CSX.RE1KHZ = LHI.RE1KHZ 
								AND CSX.RE2KHZ = LHI.RE2KHZ 
								AND CSX.RE3KHZ = LHI.RE3KHZ 
								AND CSX.RE4KHZ = LHI.RE4KHZ 
								AND CSX.RE6KHZ = LHI.RE6KHZ 
								AND CSX.RE8KHZ = LHI.RE8KHZ
								AND LHI.TestLocationCode = 'CSX'
	WHERE LHI.EMPLOYEE_ID IS NOT NULL
		AND COALESCE(LHI.Processedstatus, 0) <> 4096
		AND LHI.Processeddate IS NOT NULL
		AND (CSX.Processeddate <> LHI.Processeddate
			OR CSX.Processedstatus <> LHI.Processedstatus)

    
	END
GO


