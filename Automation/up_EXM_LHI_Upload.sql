USE [DataPipe_PROD]
GO
/*
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




-- ======================================================
-- Author:		Randy Frain
-- Create date: 7/25/2017
-- Description:	Stored procedure to process LHI Feed
-- ======================================================

CREATE PROCEDURE [dbo].[up_EXM_LHI_Upload]
	@PARM_FileName NVARCHAR(128)
	, @PARM_CompanyNo VARCHAR(20)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from interfering with SELECT statements.
	SET NOCOUNT ON;
*/
	DECLARE	@PARM_FileName	NVARCHAR(128)
	DECLARE	@PARM_CompanyNo VARCHAR(20)


	DECLARE	@VAR_TestLocation		VARCHAR(20) 
	DECLARE	@VAR_CompanyNo			VARCHAR(20)
	DECLARE @VAR_CurrentUser		VARCHAR(20)
	DECLARE @Vendor_ID				INT
	DECLARE @Ref_AimKey				INT
	DECLARE @Ref_OrderId			INT
	DECLARE @INT_SecondIdLength		INT
	DECLARE	@Date_DefaultTestTime	DATETIME

	SET @VAR_CompanyNo			= @PARM_CompanyNo
	SET @VAR_CurrentUser		= 'LHI_Feed'
	SET @Vendor_ID				= (SELECT vendor_id FROM dbo.EXM_Vendor WHERE Vendor_Name = 'LHI')
	SET @Ref_AimKey				= (SELECT RefType_ID FROM dbo.EXM_VendorTestRefType WHERE Name = 'UP-AIMKey')
	SET @Ref_OrderId			= (SELECT RefType_ID FROM dbo.EXM_VendorTestRefType WHERE Name = 'LHI-OrderID')
	SET @Date_DefaultTestTime	= '1900-01-01 00:00:00.000'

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
  WHERE	sourcefilename = @PARM_FileName 
	AND TestLocationCode = 'CSXFRA'


select * from dbo.EXMCDF_LHI_DataImport 
where SourceFileName = '\\MERCATOR\CDF\Incoming\LHI\AudioExam\audioresults_20170725043010.xml'
order by od
select * from dbo.EXMCDF_LHI_DataImportLog order by id desc

  ---------------------------------------------------------------------------
  
-- Update known instrument ids
UPDATE  dbo.EXMCDF_LHI_DataImport
SET		instrument_id = i.instrument_id
FROM	dbo.EXMCDF_LHI_DataImport 
JOIN	dbo.Instrument i
ON		dbo.EXMCDF_LHI_DataImport.audiometermodel = i.make_model and 
		dbo.EXMCDF_LHI_DataImport.audiometermake = i.location and 
		dbo.EXMCDF_LHI_DataImport.audiometerserialnumber = i.serial_number
WHERE	testlocationcode = @VAR_TestLocation and sourcefilename = @PARM_FileName and processeddate is null and 
		(processedstatus is null or processedstatus = '2048') and dbo.EXMCDF_LHI_DataImport.instrument_id is null

-- If instrument does not exist, create
IF EXISTS (	SELECT *		
			FROM tempdb.dbo.sysobjects o
			WHERE o.xtype in ('U')
			and o.id = object_id(N'tempdb..#TMP_NEW_INSTRUMENT'))
DROP TABLE #TMP_NEW_INSTRUMENT;

CREATE TABLE #TMP_NEW_INSTRUMENT(
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[INSTRUMENT_ID] [VARCHAR](12)NULL,
	[MOD_USR_NAME] [VARCHAR](20) NULL,
	[MOD_DATE_TIME] [DATETIME] NULL,
	[MASTER_FORM_ID] [VARCHAR](12) NULL,
	[MAKE_MODEL] [VARCHAR](20) NULL,
	[SERIAL_NUMBER] [VARCHAR](20) NULL,
	[CAL_INTERVAL] [smallint] NULL,
	[INSTRUMENT_TYPE] [VARCHAR](8) NULL,
	[LOCATION] [VARCHAR](20) NULL,
	[LAST_CALIBRATED_DATE] [DATETIME] NULL,
	[NOTE] [text] NULL,
	[ORG2_ID] [VARCHAR](12) NULL)

	INSERT INTO #TMP_NEW_INSTRUMENT([MOD_USR_NAME],	[MOD_DATE_TIME] ,	[MASTER_FORM_ID],
								[MAKE_MODEL],	[SERIAL_NUMBER],	[CAL_INTERVAL],
								[INSTRUMENT_TYPE],	[LOCATION],	[LAST_CALIBRATED_DATE],
								[NOTE],	[ORG2_ID])
								(SELECT 'LHI_Feed', max(getdate()),'Hearing',
									RIGHT(audiometermodel,20), RIGHT(audiometerserialnumber,20), NULL,
									'Audio',RIGHT(audiometermake,20),max(cast(audiometercalibrationdate as DATETIME)),
									NULL, null--@VAR_CompanyNo
								 FROM dbo.EXMCDF_LHI_DataImport
								 WHERE instrument_id is null and audiometermodel is not null and audiometerserialnumber is not null and 
								 audiometermake is not null
								 and testlocationcode = @VAR_TestLocation and sourcefilename = @PARM_FileName and processeddate is null and 
								(processedstatus is null or processedstatus = '2048')
								 GROUP BY audiometermodel, audiometermake, audiometerserialnumber)

IF EXISTS (SELECT TOP 1 ID FROM #TMP_NEW_INSTRUMENT)
BEGIN
BEGIN TRANSACTION
declare @CountInstrument int 
	declare @CurrentNumberOUTInstrument int
	declare @NewSerialNumberLowInstrument int
	set @CountInstrument = (select count(*) from #TMP_NEW_INSTRUMENT)

	exec up_EXM_GetSerialNumber 'INSTRUMENT', @CountInstrument, @CurrentNumberOUTInstrument output

	if @CurrentNumberOUTInstrument <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new INSTRUMENT.' 
			RETURN
		END

	set @NewSerialNumberLowInstrument = @CurrentNumberOUTInstrument - (@CountInstrument - 1)

		UPDATE #TMP_NEW_INSTRUMENT set instrument_id = @NewSerialNumberLowInstrument + (ID-1)

		INSERT INTO dbo.INSTRUMENT(INSTRUMENT_ID,MOD_USR_NAME,MOD_DATE_TIME,MASTER_FORM_ID
							,MAKE_MODEL,SERIAL_NUMBER,CAL_INTERVAL,INSTRUMENT_TYPE
							,LOCATION,LAST_CALIBRATED_DATE,NOTE,ORG2_ID)	
		(SELECT INSTRUMENT_ID,MOD_USR_NAME,MOD_DATE_TIME,MASTER_FORM_ID
							,MAKE_MODEL,SERIAL_NUMBER,CAL_INTERVAL,INSTRUMENT_TYPE
							,LOCATION,LAST_CALIBRATED_DATE,NOTE,ORG2_ID
		FROM #TMP_NEW_INSTRUMENT)
COMMIT
END

DROP TABLE #TMP_NEW_INSTRUMENT;

-- Update known instrument ids
UPDATE  dbo.EXMCDF_LHI_DataImport
SET		instrument_id = i.instrument_id
FROM	dbo.EXMCDF_LHI_DataImport 
JOIN	dbo.Instrument i
ON		dbo.EXMCDF_LHI_DataImport.audiometermodel = i.make_model and 
		dbo.EXMCDF_LHI_DataImport.audiometermake = i.location and 
		dbo.EXMCDF_LHI_DataImport.audiometerserialnumber = i.serial_number
WHERE	testlocationcode = @VAR_TestLocation and sourcefilename = @PARM_FileName and processeddate is null and 
		(processedstatus is null or processedstatus = '2048')


-- Update calibration dates
UPDATE  instrument
SET		last_calibrated_date = cast(audiometercalibrationdate as DATETIME),
		mod_usr_name = 'LHI_Feed',
		mod_date_time = getdate()
FROM	dbo.EXMCDF_LHI_DataImport h
JOIN	instrument i
ON		i.instrument_id = h.instrument_id
WHERE	i.last_calibrated_date < cast(h.audiometercalibrationdate as DATETIME)
		and Cast(audiometercalibrationdate as DATETIME) < cast(testdate as DATETIME)
		and cast(audiometercalibrationdate as DATETIME) < getdate()
		and h.instrument_id is not null
		and h.audiometercalibrationdate is not null
		and testlocationcode = @VAR_TestLocation and sourcefilename = @PARM_FileName and processeddate is null and 
     	(processedstatus is null or processedstatus = '2048')	


  ---------------------------------------------------------------------------

--Update holding tank statuses
IF EXISTS (	SELECT *		
			FROM tempdb.dbo.sysobjects o
			WHERE o.xtype in ('U')
			and o.id = object_id(N'tempdb..#TMP_Hold'))
DROP TABLE #TMP_Hold;

CREATE TABLE #TMP_Hold (
[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[LoadedDate] [DATETIME] NULL DEFAULT (getdate()),
	[ProcessedDate] [DATETIME] NULL,
	[ProcessedStatus] [int] NULL,
	[EMPLOYEE_ID] [VARCHAR](25) NULL,
	[SourceFileName] [nVARCHAR](128) NOT NULL,
	[EXM_Test_Time] [DATETIME] NULL,
	[ExamineticsSnd_Id] [numeric](20, 0) NOT NULL,
	[Order_ID] [nVARCHAR](20) NULL,
	[NationalID] [nVARCHAR](11) NULL,
	[EmployeeID] [nVARCHAR](11) NULL,
	[LastName] [nVARCHAR](32) NULL,
	[FirstName] [nVARCHAR](32) NULL,
	[MiddleInitial] [nVARCHAR](32) NULL,
	[Sex] [nVARCHAR](1) NULL,
	[BirthDate] [nVARCHAR](10) NULL,
	[AgeatTest] [nVARCHAR](2) NULL,
	[Phone] [nVARCHAR](20) NULL,
	[AIMKey] [nVARCHAR](30) NULL,
	[MailingAddress] [nVARCHAR](50) NULL,
	[MailingCity] [nVARCHAR](32) NULL,
	[MailingState] [nVARCHAR](2) NULL,
	[MailingPostalCode] [nVARCHAR](10) NULL,
	[Test_Id] [numeric](20, 0) NULL,
	[TestType] [nVARCHAR](10) NULL,
	[TestDate] [nVARCHAR](10) NULL,
	[TesterName] [nVARCHAR](25) NULL,
	[TesterCert] [nVARCHAR](25) NULL,
	[CustomerId] [nVARCHAR](15) NULL,
	[ClinicCode] [nVARCHAR](5) NULL,
	[CompanyCode] [nVARCHAR](3) NULL,
	[TestLocationCode] [nVARCHAR](20) NULL,
	[LEOtoscopics] [nVARCHAR](20) NULL,
	[LE500HZ] [nVARCHAR](2) NULL,
	[LE1KHZ] [nVARCHAR](2) NULL,
	[LE2KHZ] [nVARCHAR](2) NULL,
	[LE3KHZ] [nVARCHAR](2) NULL,
	[LE4KHZ] [nVARCHAR](2) NULL,
	[LE6KHZ] [nVARCHAR](2) NULL,
	[LE8KHZ] [nVARCHAR](2) NULL,
	[REOtoscopics] [nVARCHAR](20) NULL,
	[RE500HZ] [nVARCHAR](2) NULL,
	[RE1KHZ] [nVARCHAR](2) NULL,
	[RE2KHZ] [nVARCHAR](2) NULL,
	[RE3KHZ] [nVARCHAR](2) NULL,
	[RE4KHZ] [nVARCHAR](2) NULL,
	[RE6KHZ] [nVARCHAR](2) NULL,
	[RE8KHZ] [nVARCHAR](2) NULL,
	[AudiometerMake] [nVARCHAR](50) NULL,
	[AudiometerModel] [nVARCHAR](50) NULL,
	[AudiometerSerialNumber] [nVARCHAR](20) NULL,
	[AudiometerCalibrationDate] [nVARCHAR](10) NULL,
	[HearingLoss] [nVARCHAR](1) NULL,
	[HearingTested] [nVARCHAR](1) NULL,
	[RelativeLoss] [nVARCHAR](1) NULL,
	[WorkNoise] [nVARCHAR](1) NULL,
	[DizzinessBalance] [nVARCHAR](1) NULL,
	[RingingRoaring] [nVARCHAR](1) NULL,
	[ExcessiveWax] [nVARCHAR](1) NULL,
	[AchesDrainage] [nVARCHAR](1) NULL,
	[FirearmsExposure] [nVARCHAR](1) NULL,
	[HeadInjury] [nVARCHAR](1) NULL,
	[PrescriptionDrugs] [nVARCHAR](1) NULL,
	[NoisyHobbies] [nVARCHAR](1) NULL,
	[MilitaryService] [nVARCHAR](1) NULL,
	[EarProtectionUsed] [nVARCHAR](1) NULL,
	[RecentNoiseExposure] [nVARCHAR](1) NULL,
	[RecentCold] [nVARCHAR](1) NULL,
	[RecentPhysicianVisit] [nVARCHAR](1) NULL,
	[Instrument_id] [VARCHAR](12) NULL)



INSERT INTO #TMP_HOLD(
	       LoadedDate, 
           ProcessedDate, 
           ProcessedStatus, 
           EMPLOYEE_ID,
           SourceFileName,
           EXM_Test_Time, 
           ExamineticsSnd_Id,
           Order_ID,
           NationalID,
           EmployeeID,
           LastName,
           FirstName,
           MiddleInitial,
           Sex, 
           BirthDate,
           AgeatTest,
           Phone,
           AIMKey,
           MailingAddress,
           MailingCity,
           MailingState,
           MailingPostalCode,
           Test_Id,
           TestType,
           TestDate,
           TesterName,
           TesterCert,
           CustomerId,
           ClinicCode,
           CompanyCode,
           TestLocationCode,
           LEOtoscopics,
           LE500HZ,
           LE1KHZ,
           LE2KHZ,
           LE3KHZ,
           LE4KHZ,
           LE6KHZ,
           LE8KHZ,
           REOtoscopics,
           RE500HZ,
           RE1KHZ,
           RE2KHZ,
           RE3KHZ,
           RE4KHZ,
           RE6KHZ,
           RE8KHZ,
           AudiometerMake,
           AudiometerModel,
           AudiometerSerialNumber,
           AudiometerCalibrationDate,
           HearingLoss, 
           HearingTested, 
           RelativeLoss, 
           WorkNoise, 
           DizzinessBalance, 
           RingingRoaring, 
           ExcessiveWax, 
           AchesDrainage, 
           FirearmsExposure, 
           HeadInjury, 
           PrescriptionDrugs, 
           NoisyHobbies, 
           MilitaryService, 
           EarProtectionUsed, 
           RecentNoiseExposure, 
           RecentCold, 
           RecentPhysicianVisit,
		   Instrument_id)
(
SELECT     l.LoadedDate, 
           l.ProcessedDate, 
           l.ProcessedStatus, 
           l.EMPLOYEE_ID,
           l.SourceFileName,
           l.EXM_Test_Time, 
           l.ExamineticsSnd_Id,
           l.Order_ID,
           l.NationalID,
           l.EmployeeID,
           l.LastName,
           l.FirstName,
           l.MiddleInitial,
           l.Sex, 
           l.BirthDate,
           l.AgeatTest,
           l.Phone,
           l.AIMKey,
           l.MailingAddress,
           l.MailingCity,
           l.MailingState,
           l.MailingPostalCode,
           l.Test_Id,
           l.TestType,
           l.TestDate,
           l.TesterName,
           l.TesterCert,
           l.CustomerId,
           l.ClinicCode,
           l.CompanyCode,
           l.TestLocationCode,
           l.LEOtoscopics,
           l.LE500HZ,
           l.LE1KHZ,
           l.LE2KHZ,
           l.LE3KHZ,
           l.LE4KHZ,
           l.LE6KHZ,
           l.LE8KHZ,
           l.REOtoscopics,
           l.RE500HZ,
           l.RE1KHZ,
           l.RE2KHZ,
           l.RE3KHZ,
           l.RE4KHZ,
           l.RE6KHZ,
           l.RE8KHZ,
           l.AudiometerMake,
           l.AudiometerModel,
           l.AudiometerSerialNumber,
           l.AudiometerCalibrationDate,
           l.HearingLoss, 
           l.HearingTested, 
           l.RelativeLoss, 
           l.WorkNoise, 
           l.DizzinessBalance, 
           l.RingingRoaring, 
           l.ExcessiveWax, 
           l.AchesDrainage, 
           l.FirearmsExposure, 
           l.HeadInjury, 
           l.PrescriptionDrugs, 
           l.NoisyHobbies, 
           l.MilitaryService, 
           l.EarProtectionUsed, 
           l.RecentNoiseExposure, 
           l.RecentCold, 
           l.RecentPhysicianVisit,
		   l.Instrument_id
FROM    dbo.EXMCDF_LHI_DataImport_CSX_Holding
JOIN	dbo.EXMCDF_LHI_DataImport l
ON		dbo.EXMCDF_LHI_DataImport_CSX_Holding.nationalId = l.nationalId AND	
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.lastname = l.lastname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.firstname = l.firstname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.testdate = l.testdate AND
		coalesce(NULLIF(LTRIM(dbo.EXMCDF_LHI_DataImport_CSX_Holding.TestType), ''), 'A')  = coalesce(NULLIF(LTRIM(l.TestType), ''), 'A') AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LEOtoscopics = l.LEOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE500HZ = l.LE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE1KHZ = l.LE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE2KHZ = l.LE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE3KHZ = l.LE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE4KHZ = l.LE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE6KHZ = l.LE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE8KHZ = l.LE8KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.REOtoscopics = l.REOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE500HZ = l.RE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE1KHZ = l.RE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE2KHZ = l.RE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE3KHZ = l.RE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE4KHZ = l.RE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE6KHZ = l.RE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE8KHZ = l.RE8KHZ
WHERE	(l.employee_id is not null and l.processeddate is not null and l.processedstatus <> 4096) and
		(dbo.EXMCDF_LHI_DataImport_CSX_Holding.processeddate <> l.processeddate OR 
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.processedstatus <> l.processedstatus))



		UPDATE	 dbo.EXMCDF_LHI_DataImport_CSX_Holding
SET		Employee_id = l.employee_id,
		ProcessedDate = l.processeddate,
		processedstatus = l.processedstatus		
FROM	dbo.EXMCDF_LHI_DataImport_CSX_Holding  
JOIN	#TMP_Hold l
ON		dbo.EXMCDF_LHI_DataImport_CSX_Holding.nationalId = l.nationalId AND	
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.lastname = l.lastname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.firstname = l.firstname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.testdate = l.testdate AND
		coalesce(NULLIF(LTRIM(dbo.EXMCDF_LHI_DataImport_CSX_Holding.testtype),''),'A') = coalesce(NULLIF(LTRIM(l.testtype),''),'A') AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LEOtoscopics = l.LEOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE500HZ = l.LE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE1KHZ = l.LE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE2KHZ = l.LE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE3KHZ = l.LE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE4KHZ = l.LE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE6KHZ = l.LE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE8KHZ = l.LE8KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.REOtoscopics = l.REOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE500HZ = l.RE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE1KHZ = l.RE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE2KHZ = l.RE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE3KHZ = l.RE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE4KHZ = l.RE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE6KHZ = l.RE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE8KHZ = l.RE8KHZ AND
		l.testlocationcode = 'CSX'
WHERE	(l.employee_id is not null and l.processeddate is not null and l.processedstatus <> 4096) and
		(dbo.EXMCDF_LHI_DataImport_CSX_Holding.processeddate <> l.processeddate OR 
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.processedstatus <> l.processedstatus) 


--End


-- Error Checking

-- Ignore Future Dates
UPDATE	dbo.EXMCDF_LHI_DataImport
SET		processeddate = getdate(),
		processedstatus = 256
WHERE	processedstatus is null and processeddate is null and dbo.EXMCDF_LHI_DataImport.sourcefilename = @PARM_FileName and
		testdate > getdate()	
		


-- Check for duplicate participant/tests



---- Check if another duplicate participant/test exists in the same file = 8
UPDATE	dbo.EXMCDF_LHI_DataImport
SET		processeddate = getdate(),
		processedstatus = 8
FROM	dbo.EXMCDF_LHI_DataImport 
INNER JOIN
(SELECT  lastname, firstName,sourcefilename, testlocationcode, LEOtoscopics, coalesce(NULLIF(LTRIM(TestType),''),'A') 'TestType',LE500HZ,LE1KHZ,
		LE2KHZ,LE3KHZ,LE4KHZ,LE6KHZ,LE8KHZ,REOtoscopics,RE500HZ,RE1KHZ,
		RE2KHZ,RE3KHZ,RE4KHZ,RE6KHZ,RE8KHZ
FROM	dbo.EXMCDF_LHI_DataImport
GROUP BY lastname, firstName,sourcefilename, testlocationcode,LEOtoscopics, coalesce(NULLIF(LTRIM(TestType),''),'A'),LE500HZ,LE1KHZ,
		LE2KHZ,LE3KHZ,LE4KHZ,LE6KHZ,LE8KHZ,REOtoscopics,RE500HZ,RE1KHZ,
		RE2KHZ,RE3KHZ,RE4KHZ,RE6KHZ,RE8KHZ
HAVING	count(lastname) > 1) as dup
on		(
		dup.lastname =  dbo.EXMCDF_LHI_DataImport.lastname AND
		dup.firstname =  dbo.EXMCDF_LHI_DataImport.firstname AND
		dup.sourcefilename = dbo.EXMCDF_LHI_DataImport.sourcefilename AND 
		dup.testlocationcode = dbo.EXMCDF_LHI_DataImport.testlocationcode AND
		dup.LEOtoscopics = dbo.EXMCDF_LHI_DataImport.LEOtoscopics AND
		coalesce(NULLIF(LTRIM(dup.TestType),''),'A') = coalesce(NULLIF(LTRIM(dbo.EXMCDF_LHI_DataImport.TestType),''),'A') AND
		dup.LE500HZ = dbo.EXMCDF_LHI_DataImport.LE500HZ AND
		dup.LE1KHZ = dbo.EXMCDF_LHI_DataImport.LE1KHZ AND
		dup.LE2KHZ = dbo.EXMCDF_LHI_DataImport.LE2KHZ AND
		dup.LE3KHZ = dbo.EXMCDF_LHI_DataImport.LE3KHZ AND
		dup.LE4KHZ = dbo.EXMCDF_LHI_DataImport.LE4KHZ AND
		dup.LE6KHZ = dbo.EXMCDF_LHI_DataImport.LE6KHZ AND
		dup.LE8KHZ = dbo.EXMCDF_LHI_DataImport.LE8KHZ AND
		dup.REOtoscopics = dbo.EXMCDF_LHI_DataImport.REOtoscopics AND
		dup.RE500HZ = dbo.EXMCDF_LHI_DataImport.RE500HZ AND
		dup.RE1KHZ = dbo.EXMCDF_LHI_DataImport.RE1KHZ AND
		dup.RE2KHZ = dbo.EXMCDF_LHI_DataImport.RE2KHZ AND
		dup.RE3KHZ = dbo.EXMCDF_LHI_DataImport.RE3KHZ AND
		dup.RE4KHZ = dbo.EXMCDF_LHI_DataImport.RE4KHZ AND
		dup.RE6KHZ = dbo.EXMCDF_LHI_DataImport.RE6KHZ AND
		dup.RE8KHZ = dbo.EXMCDF_LHI_DataImport.RE8KHZ)
WHERE	id Not In (SELECT min(id) 
				FROM dbo.EXMCDF_LHI_DataImport
			GROUP BY lastname, firstName,sourcefilename, testlocationcode, LEOtoscopics, coalesce(NULLIF(LTRIM(TestType),''),'A'),LE500HZ,LE1KHZ,
		LE2KHZ,LE3KHZ,LE4KHZ,LE6KHZ,LE8KHZ,REOtoscopics,RE500HZ,RE1KHZ,
		RE2KHZ,RE3KHZ,RE4KHZ,RE6KHZ,RE8KHZ
HAVING	count(lastname) > 1) and processedstatus is null and processeddate is null and dbo.EXMCDF_LHI_DataImport.sourcefilename = @PARM_FileName

  --Move to Holding Tank
			INSERT INTO dbo.EXMCDF_LHI_DataImport_CSX_Holding
           (LoadedDate,ProcessedDate,ProcessedStatus,EMPLOYEE_ID,SourceFileName,ExamineticsSnd_Id,Order_ID,
			NationalID,EmployeeID,LastName,FirstName,MiddleInitial,Sex,BirthDate,AgeatTest,Phone,AIMKey,
			MailingAddress,MailingCity,MailingState,MailingPostalCode,Test_Id,TestType,TestDate,TesterName,TesterCert,
			CustomerId,ClinicCode,CompanyCode,TestLocationCode,LEOtoscopics,LE500HZ,LE1KHZ,LE2KHZ,LE3KHZ,LE4KHZ,LE6KHZ,
			LE8KHZ,REOtoscopics,RE500HZ,RE1KHZ,RE2KHZ,RE3KHZ,RE4KHZ,RE6KHZ,RE8KHZ,AudiometerMake,AudiometerModel,
			AudiometerSerialNumber,AudiometerCalibrationDate,HearingLoss,HearingTested,RelativeLoss,WorkNoise,
			DizzinessBalance,RingingRoaring,ExcessiveWax,AchesDrainage,FirearmsExposure,HeadInjury,PrescriptionDrugs,
			NoisyHobbies,MilitaryService,EarProtectionUsed,RecentNoiseExposure,RecentCold,RecentPhysicianVisit,instrument_id)
             (SELECT LoadedDate,ProcessedDate,ProcessedStatus,EMPLOYEE_ID,SourceFileName,ExamineticsSnd_Id,Order_ID,
			NationalID,EmployeeID,LastName,FirstName,MiddleInitial,Sex,BirthDate,AgeatTest,Phone,AIMKey,
			MailingAddress,MailingCity,MailingState,MailingPostalCode,Test_Id,TestType,TestDate,TesterName,TesterCert,
			CustomerId,ClinicCode,CompanyCode,TestLocationCode,LEOtoscopics,LE500HZ,LE1KHZ,LE2KHZ,LE3KHZ,LE4KHZ,LE6KHZ,
			LE8KHZ,REOtoscopics,RE500HZ,RE1KHZ,RE2KHZ,RE3KHZ,RE4KHZ,RE6KHZ,RE8KHZ,AudiometerMake,AudiometerModel,
			AudiometerSerialNumber,AudiometerCalibrationDate,HearingLoss,HearingTested,RelativeLoss,WorkNoise,
			DizzinessBalance,RingingRoaring,ExcessiveWax,AchesDrainage,FirearmsExposure,HeadInjury,PrescriptionDrugs,
			NoisyHobbies,MilitaryService,EarProtectionUsed,RecentNoiseExposure,RecentCold,RecentPhysicianVisit, instrument_id
			FROM	dbo.EXMCDF_LHI_DataImport
			WHERE	sourcefilename = @PARM_FileName AND TestLocationCode = 'CSX' AND NULLIF(employeeid,'') is null 
					and processedstatus is null and processeddate is null and 
					(LastName+'|'+FirstName+'|'+BirthDate+'|'
					+coalesce(NULLIF(LTRIM(TestType),''),'A')
					+'|'+TestDate+'|'+LEOtoscopics+'|'+LE500HZ+'|'+
					LE1KHZ+'|'+LE2KHZ+'|'+LE3KHZ+'|'+LE4KHZ+'|'+LE6KHZ+'|'+LE8KHZ+'|'+
					REOtoscopics+'|'+RE500HZ+'|'+RE1KHZ+'|'+RE2KHZ+'|'+RE3KHZ+'|'+RE4KHZ+'|'+ RE6KHZ
					+'|'+RE8KHZ) NOT IN
					(SELECT (LastName+'|'+FirstName+'|'+BirthDate+'|'
					+coalesce(NULLIF(LTRIM(TestType),''),'A')
					+'|'+TestDate+'|'+LEOtoscopics+'|'+LE500HZ+'|'+
					LE1KHZ+'|'+LE2KHZ+'|'+LE3KHZ+'|'+LE4KHZ+'|'+LE6KHZ+'|'+LE8KHZ+'|'+
					REOtoscopics+'|'+RE500HZ+'|'+RE1KHZ+'|'+RE2KHZ+'|'+RE3KHZ+'|'+RE4KHZ+'|'+ RE6KHZ
					+'|'+RE8KHZ) 
					 FROM dbo.EXMCDF_LHI_DataImport_CSX_Holding)) 
			
			UPDATE	dbo.EXMCDF_LHI_DataImport
			SET		processeddate = getdate(),
					processedstatus = 4096
			FROM	dbo.EXMCDF_LHI_DataImport 
			WHERE	sourcefilename = @PARM_FileName AND TestLocationCode = 'CSX' AND NULLIF(employeeid,'') is null	and 
					processedstatus is null and processeddate is null
  
END


-- Check if aim key or order key is blank = 16
IF @PARM_CompanyNo = '100500'
BEGIN
UPDATE	dbo.EXMCDF_LHI_DataImport
SET		processeddate = getdate(),
		processedstatus = 16
WHERE	sourcefilename = @PARM_FileName AND
		(NULLIF(aimkey, '') is null AND NULLIF(order_id,'') is null) AND
		TestLocationCode = @VAR_TestLocation
END



-- Check if second_id is null = 32
UPDATE	dbo.EXMCDF_LHI_DataImport
SET		processeddate = getdate(),
		processedstatus = 32 
WHERE	sourcefilename = @PARM_FileName AND
		TestLocationCode = @VAR_TestLocation AND
		(NULLIF(EmployeeID, '') is null and processeddate is null and processedstatus is null)

-- Check if first name or last name is null
UPDATE	dbo.EXMCDF_LHI_DataImport
SET		processeddate = getdate(),
		processedstatus = 64
WHERE	sourcefilename = @PARM_FileName AND
		TestLocationCode = @VAR_TestLocation AND
		(NULLIF(LastName, '') is null OR NULLIF(FirstName, '') is null)

-- Update NR = 99
--	NT = 92, Nulls =92

UPDATE	dbo.EXMCDF_LHI_DataImport
SET		LE500hz = CASE WHEN LE500hz is NULL OR LE500hz = 'NR' THEN '99' WHEN LE500hz = 'NT' THEN '92' ELSE LE500hz END,
		LE1KHZ = CASE WHEN LE1KHZ is NULL OR LE1KHZ = 'NR' THEN '99' WHEN LE1KHZ = 'NT' THEN '92' ELSE LE1KHZ END,
		LE2KHZ = CASE WHEN LE2KHZ is NULL OR LE2KHZ = 'NR' THEN '99' WHEN LE2KHZ = 'NT' THEN '92' ELSE LE2KHZ END,
		LE3KHZ = CASE WHEN LE3KHZ is NULL OR LE3KHZ = 'NR' THEN '99' WHEN LE3KHZ = 'NT' THEN '92' ELSE LE3KHZ END,
		LE4KHZ = CASE WHEN LE4KHZ is NULL OR LE4KHZ = 'NR' THEN '99' WHEN LE4KHZ = 'NT' THEN '92' ELSE LE4KHZ END,
		LE6KHZ = CASE WHEN LE6KHZ is NULL OR LE6KHZ = 'NR' THEN '99' WHEN LE6KHZ = 'NT' THEN '92' ELSE LE6KHZ END,
		LE8KHZ = CASE WHEN LE8KHZ is NULL OR LE8KHZ = 'NR' THEN '99' WHEN LE8KHZ = 'NT' THEN '92' ELSE LE8KHZ END,
		RE500hz = CASE WHEN RE500HZ is NULL OR RE500HZ = 'NR' THEN '99' WHEN RE500hz = 'NT' THEN '92' ELSE RE500HZ END,
		RE1KHZ = CASE WHEN RE1KHZ is NULL OR RE1KHZ = 'NR' THEN '99' WHEN RE1KHZ = 'NT' THEN '92' ELSE RE1KHZ END,
		RE2KHZ = CASE WHEN RE2KHZ is NULL OR RE2KHZ = 'NR' THEN '99' WHEN RE2KHZ = 'NT' THEN '92' ELSE RE2KHZ END,
		RE3KHZ = CASE WHEN RE3KHZ is NULL OR RE3KHZ = 'NR' THEN '99' WHEN RE3KHZ = 'NT' THEN '92' ELSE RE3KHZ END,
		RE4KHZ = CASE WHEN RE4KHZ is NULL OR RE4KHZ = 'NR' THEN '99' WHEN RE4KHZ = 'NT' THEN '92' ELSE RE4KHZ END,
		RE6KHZ = CASE WHEN RE6KHZ is NULL OR RE6KHZ = 'NR' THEN '99' WHEN RE6KHZ = 'NT' THEN '92' ELSE RE6KHZ END,
		RE8KHZ = CASE WHEN RE8KHZ is NULL OR RE8KHZ = 'NR' THEN '99' WHEN RE8KHZ = 'NT' THEN '92' ELSE RE8KHZ END
FROM	dbo.EXMCDF_LHI_DataImport
WHERE	(LE500hz is null OR LE500hz IN('NR','NT') OR
		LE1KHZ is null OR LE1KHZ IN('NR','NT')  OR
		LE2KHZ is null OR LE2KHZ IN('NR','NT')  OR
		LE3KHZ is null OR LE3KHZ IN('NR','NT')  OR
		LE4KHZ is null OR LE4KHZ IN('NR','NT')  OR
		LE6KHZ is null OR LE6KHZ IN('NR','NT')  OR
		LE8KHZ is null OR LE8KHZ IN('NR','NT')  OR
		RE500hz is null OR RE500hz IN('NR','NT') OR
		RE1KHZ is null OR RE1KHZ IN('NR','NT')  OR
		RE2KHZ is null OR RE2KHZ IN('NR','NT') OR
		RE3KHZ is null OR RE3KHZ IN('NR','NT')  OR
		RE4KHZ is null OR RE4KHZ IN('NR','NT')   OR
		RE6KHZ is null OR RE6KHZ IN('NR','NT')  OR
		RE8KHZ is null OR RE8KHZ IN('NR','NT')) 
		AND	sourcefilename = @PARM_FileName
		AND processeddate is null
		AND processedstatus is null
		AND TestLocationCode = @VAR_TestLocation
		

------------------------------------------------------------------------------
--Update file with Datapipe employee ids
UPDATE dbo.EXMCDF_LHI_DataImport 
SET employee_id = p.employee_id
FROM dbo.EXMCDF_LHI_DataImport 
LEFT OUTER JOIN Personnel p
ON right(replicate('0',@INT_SecondIdLength) + LTRIM(RTRIM(p.second_id)),@INT_SecondIdLength) = right(replicate('0',@INT_SecondIdLength) + LTRIM(RTRIM(EmployeeID)), @INT_SecondIdLength) and p.org2_id = @PARM_CompanyNo
WHERe sourcefilename = @PARM_FileName and testlocationcode = @VAR_TestLocation and processeddate is null and processedstatus is null

-- Update Personnel's birthdate if null
UPDATE      Personnel
SET         birth_date = coalesce(nullif(L.BirthDate, ''), '19700101'),
            mod_usr_name = @VAR_CurrentUser,
           mod_date_time = getdate()
FROM  dbo.EXMCDF_LHI_DataImport l
JOIN  Personnel
ON          l.employee_id = Personnel.employee_id
WHERE sourcefilename = @PARM_FileName
            and l.employee_id is not null 
            and 
                  (
                        (personnel.birth_date is null)
                       or 
                        (personnel.birth_date = '19700101' and coalesce(nullif(L.BirthDate, ''), '19700101') <> '19700101')
                  )
            and testlocationcode = @VAR_TestLocation and processeddate is null and processedstatus is null


--Update Personnel's Address if null
UPDATE	Personnel
SET		home_address = mailingAddress,
		home_city = MailingCity,
		home_state_prov = MailingState,
		home_zip_pc = mailingpostalcode,
		mod_usr_name = @VAR_CurrentUser,
		mod_date_time = getdate()
FROM	dbo.EXMCDF_LHI_DataImport l
JOIN	Personnel
ON		l.employee_id = Personnel.employee_id
WHERE	sourcefilename = @PARM_FileName
		and l.employee_id is not null and ((coalesce(nullif(Personnel.home_address,''), NULL) is null) or 
		(coalesce(nullif(Personnel.home_city,''), NULL) is null) or
		(coalesce(nullif(Personnel.home_state_prov ,''), NULL) is null) or
		(coalesce(nullif(Personnel.home_zip_pc ,''), NULL) is null))
		and testlocationcode = @VAR_TestLocation and processeddate is null and processedstatus is null

---- Check if test already exists
--UPDATE dbo.EXMCDF_LHI_DataImport  
--SET		processeddate = getdate(),
--		processedstatus = 2048
--WHERE sourcefilename = @PARM_FileName and testlocationcode = @VAR_TestLocation and
--	  processeddate is null and processedstatus is null
--and employee_id IN(
--SELECT l.employee_id
--FROM dbo.EXMCDF_LHI_DataImport  l
--JOIN hearing h
--ON h.employee_id = l.employee_id AND h.test_date = l.testdate
--WHERE sourcefilename = @PARM_FileName and testlocationcode = @VAR_TestLocation and 
--		processeddate is null and processedstatus is null)


IF EXISTS (	SELECT *		
			FROM tempdb.dbo.sysobjects o
			WHERE o.xtype in ('U')
			and o.id = object_id(N'tempdb..#TMP_NEW_PERSONNEL'))
DROP TABLE #TMP_NEW_PERSONNEL;

CREATE TABLE #TMP_NEW_PERSONNEL (
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[EMPLOYEE_ID] [VARCHAR](25) NULL,
	[MOD_USR_NAME] [VARCHAR](20) NULL,
	[MOD_DATE_TIME] [DATETIME] NULL,
	[SECOND_ID] [VARCHAR](25) NULL,
	[LAST_NAME] [VARCHAR](30) NULL,
	[FIRST_NAME] [VARCHAR](30) NULL,
	[MIDDLE_NAME] [VARCHAR](30) NULL,
	[FORMER_NAME] [VARCHAR](30) NULL,
	[NICKNAME] [VARCHAR](30) NULL,
	[WORK_ADDRESS] [VARCHAR](250) NULL,
	[WORK_PHONE] [VARCHAR](25) NULL,
	[WORK_FAX] [VARCHAR](25) NULL,
	[WORK_MOBILE] [VARCHAR](25) NULL,
	[WORK_PAGER] [VARCHAR](25) NULL,
	[WORK_EMAIL] [VARCHAR](256) NULL,
	[SUPERVISOR_ID] [VARCHAR](25) NULL,
	[ESTAB_NUM] [char](1) NULL,
	[ESTAB_ID] [VARCHAR](12) NULL,
	[EMPLOYMENT_STATUS] [VARCHAR](12) NULL,
	[SENIORITY_DATE] [DATETIME] NULL,
	[GRADE] [VARCHAR](12) NULL,
	[TITLE] [VARCHAR](30) NULL,
	[WORK_FREQUENCY] [VARCHAR](6) NULL,
	[FIRST_START_DATE] [DATETIME] NULL,
	[CURRENT_START_DATE] [DATETIME] NULL,
	[LAST_WORKED_DATE] [DATETIME] NULL,
	[CONTRACTOR_ID] [VARCHAR](12) NULL,
	[EMPLOYEE_TYPE] [VARCHAR](12) NULL,
	[PAY_BASIS] [VARCHAR](10) NULL,
	[SHIFT_ESTAB_NUM] [char](1) NULL,
	[SHIFT_ESTAB_ID] [VARCHAR](12) NULL,
	[SHIFT_ID] [VARCHAR](12) NULL,
	[GENDER] [VARCHAR](6) NULL,
	[MARITAL_STATUS] [VARCHAR](10) NULL,
	[RACE] [VARCHAR](10) NULL,
	[HOME_ADDRESS] [VARCHAR](250) NULL,
	[HOME_CITY] [VARCHAR](50) NULL,
	[HOME_COUNTY_PARISH] [VARCHAR](20) NULL,
	[HOME_STATE_PROV] [VARCHAR](10) NULL,
	[HOME_ZIP_PC] [VARCHAR](10) NULL,
	[HOME_COUNTRY] [VARCHAR](20) NULL,
	[CITIZENSHIP] [VARCHAR](20) NULL,
	[BIRTH_DATE] [DATETIME] NULL,
	[SOCIAL_ID] [VARCHAR](25) NULL,
	[DEPENDENTS_NUMBER] [smallint] NULL,
	[EMERGENCY_CONTACT] [text] NULL,
	[HOME_PHONE] [VARCHAR](25) NULL,
	[HOME_MOBILE] [VARCHAR](25) NULL,
	[HOME_EMAIL] [VARCHAR](256) NULL,
	[PERSONAL_NOTES] [text] NULL,
	[ORG0_NUM] [char](1) NULL DEFAULT ('0'),
	[ORG0_ID] [VARCHAR](12) NULL,
	[ORG1_NUM] [char](1) NULL DEFAULT ('1'),
	[ORG1_ID] [VARCHAR](12) NULL,
	[ORG2_NUM] [char](1) NULL DEFAULT ('2'),
	[ORG2_ID] [VARCHAR](12) NULL,
	[ORG3_NUM] [char](1) NULL DEFAULT ('3'),
	[ORG3_ID] [VARCHAR](12) NULL,
	[ORG4_NUM] [char](1) NULL DEFAULT ('4'),
	[ORG4_ID] [VARCHAR](12) NULL,
	[ORG5_NUM] [char](1) NULL DEFAULT ('5'),
	[ORG5_ID] [VARCHAR](12) NULL,
	[ORG6_NUM] [char](1) NULL DEFAULT ('6'),
	[ORG6_ID] [VARCHAR](12) NULL,
	[ORG7_NUM] [char](1) NULL DEFAULT ('7'),
	[ORG7_ID] [VARCHAR](12) NULL,
	[ORG8_NUM] [char](1) NULL DEFAULT ('8'),
	[ORG8_ID] [VARCHAR](12) NULL,
	[ORG9_NUM] [char](1) NULL DEFAULT ('9'),
	[ORG9_ID] [VARCHAR](12) NULL,
	[ORG_DATE] [DATETIME] NULL
)

INSERT INTO	#TMP_NEW_PERSONNEL(MOD_USR_NAME,MOD_DATE_TIME,second_id,last_name,first_name,middle_name,gender,birth_date,
			home_phone, home_address, home_city, HOME_STATE_PROV, HOME_ZIP_PC,ORG2_Id, ORG1_ID,EMPLOYMENT_STATUS, MARITAL_STATUS)
				 

SELECT	@VAR_CurrentUser, getdate(),right(replicate('0',@INT_SecondIdLength) + LTRIM(RTRIM(EmployeeID)), @INT_SecondIdLength), LastName, FirstName, NULLIF(MiddleInitial,''), 
		Gender = 
			CASE Sex 
				WHEN 'M' THEN 'Male'
				WHEN 'F' THEN 'Female' 
				ELSE 'Male'
			END,	
		BirthDate, Phone, MailingAddress, MailingCity, MailingState, MailingPostalCode, @VAR_CompanyNo, 'Examinetics','Active','Yes'
FROM dbo.EXMCDF_LHI_DataImport
WHERE sourcefilename = @PARM_FileName and TestLocationCode = @VAR_TestLocation and processeddate is null and employee_id is null 
	  and processeddate is null and processedstatus is null

IF EXISTS (SELECT id FROM #TMP_NEW_PERSONNEL) 
BEGIN
BEGIN TRANSACTION

	declare @Count int 
	declare @CurrentNumberOUT int
	declare @NewSerialNumberLow int
	set @Count = (select count(*) from #TMP_NEW_PERSONNEL)

	exec up_EXM_GetSerialNumber 'PERSONNEL', @Count, @CurrentNumberOUT output

	if @CurrentNumberOUT <= 0 
		BEGIN
			PRINT 'ERROR: Could not acquire new IDs for new personnel.' 
			RETURN
		END

	set @NewSerialNumberLow = @CurrentNumberOUT - (@Count - 1)

		UPDATE #TMP_NEW_PERSONNEL set Employee_id = @NewSerialNumberLow + (ID-1)
--DECLARE @Next_ID int
--SET @Next_ID = CASE WHEN
--							(SELECT max(convert(int, employee_id)) FROM personnel)
--							> (SELECT convert(int, CURRENT_NUMBER) FROM SerialNumber where
--									master_form_id = 'PERSONNEL')
--							THEN (SELECT max(convert(int, employee_id)) FROM personnel)
--							ELSE (SELECT convert(int, CURRENT_NUMBER) from serialnumber where
--									master_form_id = 'PERSONNEL')
--						END
--
--	UPDATE #TMP_NEW_PERSONNEL set Employee_id = @NEXT_Id + ID
--	UPDATE serialnumber SET CURRENT_NUMBER = (select max(convert(int, employee_id)) FROM #TMP_NEW_PERSONNEL)
--	WHERE master_form_id = 'PERSONNEL'

				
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

-- For Now
COMMIT 
END

--Update file with Datapipe employee ids
UPDATE dbo.EXMCDF_LHI_DataImport 
SET employee_id = p.employee_id
FROM dbo.EXMCDF_LHI_DataImport 
LEFT OUTER JOIN Personnel p
ON right(replicate('0',@INT_SecondIdLength) + LTRIM(RTRIM(p.second_id)),@INT_SecondIdLength) = right(replicate('0',@INT_SecondIdLength) + LTRIM(RTRIM(EmployeeID)), @INT_SecondIdLength) and p.org2_id = @PARM_CompanyNo
WHERE sourcefilename = @PARM_FileName and testlocationcode = @VAR_TestLocation and processeddate is null and processedstatus is null

UPDATE	dbo.EXMCDF_LHI_DataImport
SET		processeddate = getdate(),
		processedstatus = 128
FROM	dbo.EXMCDF_LHI_DataImport l
JOIN	dbo.Hearing h
ON		h.employee_id = l.employee_id AND
		h.test_date = l.testDate AND
		coalesce(NULLIF(LTRIM(h.test_Type),''),'A') = coalesce(NULLIF(LTRIM(l.TestType),''),'A') AND
	--	h.test_time = l.exm_test_Time AND
		h.left_500hz = l.le500hz AND
		h.left_1khz = LE1KHZ AND
		h.left_2khz = LE2KHZ AND
		h.left_3khz = LE3KHZ AND
		h.left_4khz = LE4KHZ AND
		h.left_6khz = LE6KHZ AND
		h.left_8khz = LE8KHZ AND
		h.right_500hz = l.RE500hz AND
		h.right_1khz = RE1KHZ AND
		h.right_2khz = RE2KHZ AND
		h.right_3khz = RE3KHZ AND
		h.right_4khz = RE4KHZ AND
		h.right_6khz = RE6KHZ AND
		h.right_8khz = RE8KHZ 
WHERE sourcefilename = @PARM_FileName and testlocationcode = @VAR_TestLocation and 
	  processeddate is null and processedstatus is null


--Update Test Times in File

DECLARE @Test_Date DATETIME
DECLARE @Test_Time DATETIME

DECLARE @id bigint
DECLARE @Emp_id VARCHAR(25)

	declare TEST_Cursor cursor for 
			select	TESTDATE, EXM_TEST_TIME, id, employee_id
			from	dbo.EXMCDF_LHI_DataImport 
			where	sourceFileName = @PARM_FileName 
					and testlocationcode = @VAR_TestLocation 
					and processeddate is null and processedstatus is null
			order by employee_id, testdate, TestType  

		open TEST_Cursor

	
		fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME, @ID, @Emp_id
		while @@Fetch_status = 0 
			begin 
					DECLARE @NewTestTime DATETIME
					SET @NewTestTime = @Date_DefaultTestTime
				
					SET @NewTestTime=(SELECT DATEADD(mi,1,max(test_time))
					FROM 
					(SELECT	employee_id, testdate as test_date, exm_test_time as test_time
					FROM	dbo.EXMCDF_LHI_DataImport
					WHERE	sourceFileName = @PARM_FileName and testlocationcode = @VAR_TestLocation 
							and processeddate is null and processedstatus is null
							and exm_test_Time <=  @Date_DefaultTestTime
							and Employee_id = @Emp_id and testdate = @Test_Date
					UNION
					SELECT	h.employee_id, h.test_date, h.test_time
					FROM	hearing h
					JOIN	dbo.EXMCDF_LHI_DataImport l
					ON		h.employee_id = l.employee_id and h.test_date = l.testdate
					WHERE	sourceFileName = @PARM_FileName and testlocationcode = @VAR_TestLocation 
							and processeddate is null and processedstatus is null
							and test_Time <=  @Date_DefaultTestTime
							and h.Employee_id = @Emp_id and test_date = @Test_Date) as z
					GROUP BY z.employee_id, z.test_date)

			  		IF @NewTestTime is null 
					BEGIN
						SET @NewTestTime = @Date_DefaultTestTime
					END
						
				UPDATE	dbo.EXMCDF_LHI_DataImport
				SET		EXM_Test_Time = @NewTestTime
				WHERE	id = @Id
				

			fetch next from TEST_Cursor into @TEST_DATE, @TEST_TIME, @ID, @Emp_id

			end 								 

		close TEST_Cursor
		deallocate TEST_Cursor





--HEARING---------------------------------
IF EXISTS (	SELECT *		
			FROM tempdb.dbo.sysobjects o
			WHERE o.xtype in ('U')
			and o.id = object_id(N'tempdb..#TMP_NEW_HEARING'))
DROP TABLE #TMP_NEW_HEARING;


CREATE TABLE #TMP_NEW_HEARING(
	[ID] [int] IDENTITY(1,1) NOT NULL,
	[EMPLOYEE_ID] [VARCHAR](25) NULL,
	[TEST_DATE] [DATETIME] NULL,
	[TEST_TIME] [DATETIME] NULL,
	[MOD_USR_NAME] [VARCHAR](20) NULL,
	[MOD_DATE_TIME] [DATETIME] NULL,
	[ESTAB_NUM] [char](1) NULL,
	[ESTAB_ID] [VARCHAR](12) NULL,
	[ORG0_NUM] [char](1) NULL DEFAULT ('0'),
	[ORG0_ID] [VARCHAR](12) NULL,
	[ORG1_NUM] [char](1) NULL DEFAULT ('1'),
	[ORG1_ID] [VARCHAR](12) NULL,
	[ORG2_NUM] [char](1) NULL DEFAULT ('2'),
	[ORG2_ID] [VARCHAR](12) NULL,
	[ORG3_NUM] [char](1) NULL DEFAULT ('3'),
	[ORG3_ID] [VARCHAR](12) NULL,
	[ORG4_NUM] [char](1) NULL DEFAULT ('4'),
	[ORG4_ID] [VARCHAR](12) NULL,
	[ORG5_NUM] [char](1) NULL DEFAULT ('5'),
	[ORG5_ID] [VARCHAR](12) NULL,
	[ORG6_NUM] [char](1) NULL DEFAULT ('6'),
	[ORG6_ID] [VARCHAR](12) NULL,
	[ORG7_NUM] [char](1) NULL DEFAULT ('7'),
	[ORG7_ID] [VARCHAR](12) NULL,
	[ORG8_NUM] [char](1) NULL DEFAULT ('8'),
	[ORG8_ID] [VARCHAR](12) NULL,
	[ORG9_NUM] [char](1) NULL DEFAULT ('9'),
	[ORG9_ID] [VARCHAR](12) NULL,
	[TEST_TYPE] [VARCHAR](10) NULL,
	[PROTECTION_USED] [VARCHAR](6) NULL,
	[INSTRUMENT_ID] [VARCHAR](12) NULL,
	[NOISE_EXPOSURE] [numeric](5, 1) NULL,
	[UNPROTECTED_EXPOSURE] [char](1) NULL,
	[PROVIDER_ID] [VARCHAR](25) NULL,
	[VENDOR_ID] [VARCHAR](12) NULL,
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
	[LEFT_OSCOPE] [VARCHAR](8) NULL,
	[RIGHT_VOLUME] [numeric](6, 2) NULL,
	[RIGHT_PEAK_PRESSURE] [numeric](6, 2) NULL,
	[RIGHT_ME_PRESSURE] [numeric](6, 2) NULL,
	[RIGHT_TYMP_TYPE] [char](1) NULL,
	[RIGHT_OSCOPE] [VARCHAR](8) NULL,
	[SRT] [smallint] NULL,
	[SDISC] [smallint] NULL,
	[SDB] [smallint] NULL,
	[SHIFT_ESTAB_NUM] [char](1) NULL,
	[SHIFT_ESTAB_ID] [VARCHAR](12) NULL,
	[SHIFT_ID] [VARCHAR](12) NULL,
	[WORKFLOW_ID] [VARCHAR](12) NULL,
	[MASTER_FORM_ID] [VARCHAR](12) NULL,
	[BATCH_ID] [VARCHAR](20) NULL,
	[DOUBLE_CHECKED] [char](1) NULL,
	[CHK_USR_NAME] [VARCHAR](20) NULL,
	[CHK_DATE_TIME] [DATETIME] NULL,
	[REVIEW_USR_NAME_ID] [VARCHAR](20) NULL,
	[REVIEW_DATE] [DATETIME] NULL,
	[REVIEW_LOCK] [char](1) NULL,
	[REVIEW_NOTE] [text] NULL,
	[T0] [VARCHAR](200) NULL,
	[T1] [VARCHAR](200) NULL,
	[D1] [DATETIME] NULL)

INSERT INTO	#TMP_NEW_HEARING(employee_id,test_date, test_time,test_type, t1,
		LEFT_OSCOPE,LEFT_500HZ, LEFT_1KHZ,LEFT_2KHZ, LEFT_3KHZ,LEFT_4KHZ, LEFT_6KHZ,LEFT_8KHZ,
		RIGHT_OSCOPE,RIGHT_500HZ, RIGHT_1KHZ,RIGHT_2KHZ, RIGHT_3KHZ,RIGHT_4KHZ, RIGHT_6KHZ,RIGHT_8KHZ,
		t0, d1, mod_usr_name, mod_date_time, Org2_id,Org1_id,Org9_id, RIGHT_1KHZRT,NOISE_EXPOSURE,instrument_id)


SELECT	l.employee_id, testDate,exm_test_time
		, coalesce(NULLIF(LTRIM(TestType) , '') ,'A')
		, NULLIF (TesterName + ' | ' + TesterCert,' | '), 
		NULLIF(LEOtoscopics,''), LE500HZ, LE1KHZ,LE2KHZ,LE3KHZ,LE4KHZ,LE6KHZ,LE8KHZ,
		NULLIF(REOtoscopics,''), RE500HZ, RE1KHZ,RE2KHZ,RE3KHZ,RE4KHZ,RE6KHZ,RE8KHZ,
		NULLIF(AudiometerMake + ' | ' + AudiometerModel + ' | ' + AudiometerSerialNumber, ' |  | '),
		AudiometerCalibrationDate,@VAR_CurrentUser, getdate(), @VAR_CompanyNo,'EXAMINETICS',
		CASE 
		WHEN testlocationcode = 'CSX'
		THEN p.org9_id
		ELSE
			NULL
		END, RE1KHZ,'999',instrument_id
FROM	dbo.EXMCDF_LHI_DataImport l
LEFT JOIN	Personnel p
ON		p.employee_id = l.employee_id
WHERE	testlocationcode = @VAR_TestLocation and sourcefilename = @PARM_FileName and processeddate is null and 
		(processedstatus is null or processedstatus = '2048')


IF EXISTS(SELECT TOP 1 id FROM #TMP_NEW_HEARING)
BEGIN
DECLARE		@VAR_BatchID			VARCHAR(20)		-- Batch Id for LHI Import
Exec up_EXM_GetSerialNumber 'BATCH', 1, @VAR_BatchID output

		if @VAR_BatchID <= 0 
			BEGIN
				PRINT 'ERROR: Could not acquire new IDs for new batch.' 
				RETURN
			END

	INSERT INTO dbo.BATCH
           (BATCH_ID,MOD_USR_NAME,MOD_DATE_TIME,DESCRIPTION,WO_No,Source_Type
           ,Source_Detail,Company_No,Start,Stop)
     VALUES
           (@VAR_BatchID,@VAR_CurrentUser,getdate(),@VAR_CurrentUser,NULL,
			'3RD_PARTY','LHI Feed',@VAR_CompanyNo,getdate(),getdate())

-- Create Batch
--DECLARE		@VAR_BatchID			VARCHAR(20)		-- Batch Id for LHI Import
----BEGIN
--	SET @VAR_BatchID = (SELECT max(convert(int, batch_id)) + 1 FROM batch)
--	INSERT INTO dbo.BATCH
--           (BATCH_ID,MOD_USR_NAME,MOD_DATE_TIME,DESCRIPTION,WO_No,Source_Type
--           ,Source_Detail,Company_No,Start,Stop)
--     VALUES
--           (@VAR_BatchID,@VAR_CurrentUser,getdate(),@VAR_CurrentUser,NULL,
--			'3RD_PARTY','LHI Feed',@VAR_CompanyNo,getdate(),getdate())
--
--UPDATE SerialNumber 
--SET current_number = @VAR_BatchID
--WHERE master_form_id = 'BATCH'

-- End Create Batch

BEGIN TRANSACTION
INSERT INTO dbo.HEARING
           (EMPLOYEE_ID,TEST_DATE,TEST_TIME,MOD_USR_NAME,MOD_DATE_TIME,ESTAB_NUM,ESTAB_ID
			,ORG0_NUM,ORG0_ID,ORG1_NUM,ORG1_ID,ORG2_NUM,ORG2_ID,ORG3_NUM,ORG3_ID,ORG4_NUM
			,ORG4_ID,ORG5_NUM,ORG5_ID,ORG6_NUM,ORG6_ID,ORG7_NUM,ORG7_ID,ORG8_NUM,ORG8_ID
			,ORG9_NUM,ORG9_ID,TEST_TYPE,PROTECTION_USED,INSTRUMENT_ID,NOISE_EXPOSURE,
			UNPROTECTED_EXPOSURE,PROVIDER_ID,VENDOR_ID,TEST_NOTES,LEFT_250HZ,LEFT_500HZ
			,LEFT_750HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,LEFT_1KHZRT
			,RIGHT_250HZ,RIGHT_500HZ,RIGHT_750HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ
			,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT,LEFT_VOLUME,LEFT_PEAK_PRESSURE
			,LEFT_ME_PRESSURE,LEFT_TYMP_TYPE,LEFT_OSCOPE,RIGHT_VOLUME,RIGHT_PEAK_PRESSURE
			,RIGHT_ME_PRESSURE,RIGHT_TYMP_TYPE,RIGHT_OSCOPE,SRT,SDISC,SDB,SHIFT_ESTAB_NUM
			,SHIFT_ESTAB_ID,SHIFT_ID,WORKFLOW_ID,MASTER_FORM_ID,BATCH_ID,DOUBLE_CHECKED
			,CHK_USR_NAME,CHK_DATE_TIME,REVIEW_USR_NAME_ID,REVIEW_DATE,REVIEW_LOCK
			,REVIEW_NOTE,T0,T1,D1)
            SELECT EMPLOYEE_ID,TEST_DATE,TEST_TIME,MOD_USR_NAME,MOD_DATE_TIME,ESTAB_NUM,ESTAB_ID
			,ORG0_NUM,ORG0_ID,ORG1_NUM,ORG1_ID,ORG2_NUM,ORG2_ID,ORG3_NUM,ORG3_ID,ORG4_NUM
			,ORG4_ID,ORG5_NUM,ORG5_ID,ORG6_NUM,ORG6_ID,ORG7_NUM,ORG7_ID,ORG8_NUM,ORG8_ID
			,ORG9_NUM,ORG9_ID
			, TEST_TYPE
			,PROTECTION_USED,INSTRUMENT_ID,NOISE_EXPOSURE,
			UNPROTECTED_EXPOSURE,PROVIDER_ID,VENDOR_ID,TEST_NOTES,LEFT_250HZ,LEFT_500HZ
			,LEFT_750HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,LEFT_1KHZRT
			,RIGHT_250HZ,RIGHT_500HZ,RIGHT_750HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ
			,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZ,LEFT_VOLUME,LEFT_PEAK_PRESSURE
			,LEFT_ME_PRESSURE,LEFT_TYMP_TYPE,LEFT_OSCOPE,RIGHT_VOLUME,RIGHT_PEAK_PRESSURE
			,RIGHT_ME_PRESSURE,RIGHT_TYMP_TYPE,RIGHT_OSCOPE,SRT,SDISC,SDB,SHIFT_ESTAB_NUM
			,SHIFT_ESTAB_ID,SHIFT_ID,WORKFLOW_ID,MASTER_FORM_ID,
			@VAR_BatchID,DOUBLE_CHECKED
			,CHK_USR_NAME,CHK_DATE_TIME,REVIEW_USR_NAME_ID,REVIEW_DATE,REVIEW_LOCK
			,REVIEW_NOTE,T0,T1,D1 
			FROM #TMP_NEW_HEARING n
	WHERE (Employee_id+CONVERT( VARCHAR(20), test_date)+CONVERT( VARCHAR(20), test_time)+org2_id) NOT IN
			(SELECT n.Employee_id+CONVERT( VARCHAR(20), n.test_date)+CONVERT( VARCHAR(20), n.test_time)+n.org2_id
			FROM Hearing h
			INNER JOIN #TMP_NEW_HEARING n
			ON n.employee_id = h.employee_id and  n.test_date = h.test_date and n.test_time = h.test_time

)

COMMIT


END

-- Aim Key  --UP Only for now
IF @PARM_CompanyNo = '100500'
BEGIN
IF EXISTS (	SELECT *		
			FROM tempdb.dbo.sysobjects o
			WHERE o.xtype in ('U')
			and o.id = object_id(N'tempdb..#TMP_VendorTestRef'))
DROP TABLE #TMP_VendorTestRef;

CREATE TABLE [dbo].[#TMP_VendorTestRef](
	[VendorTestRef_ID] [bigint] IDENTITY(1,1) NOT NULL,
	[TestRecordType_ID] [int] NOT NULL,
	[EMPLOYEE_ID] [VARCHAR](25) NOT NULL,
	[RECORD_DATE] [DATETIME] NOT NULL,
	[RECORD_TIME] [DATETIME] NOT NULL,
	[Vendor_ID] [int] NOT NULL,
	[RefType_ID] [int] NOT NULL,
	[REF_STR] [VARCHAR](128) NOT NULL,
	[MOD_DATE_TIME] [DATETIME] NOT NULL,
	[MOD_USR_NAME] [VARCHAR](128) NOT NULL)


INSERT INTO #TMP_VendorTestRef([TestRecordType_ID]
           ,[EMPLOYEE_ID]
           ,[RECORD_DATE]
           ,[RECORD_TIME]
           ,[Vendor_ID]
           ,[RefType_ID]
           ,[REF_STR]
           ,[MOD_DATE_TIME]
           ,[MOD_USR_NAME])
(
SELECT 47, employee_id as employee_id, testdate,exm_Test_Time as testtime,@Vendor_ID,@Ref_AimKey,aimkey,getdate(),@VAR_CurrentUser
FROM dbo.EXMCDF_LHI_DataImport
WHERE	(testlocationcode = @VAR_TestLocation and sourcefilename = @PARM_FileName and NULLIF(aimkey,'') is not null and processeddate is null) 
GROUP BY employee_id, testdate, aimkey, exm_test_time
)


BEGIN TRANSACTION	
INSERT INTO [dbo].[EXM_VendorTestRef]
           ([TestRecordType_ID]
           ,[EMPLOYEE_ID]
           ,[RECORD_DATE]
           ,[RECORD_TIME]
           ,[Vendor_ID]
           ,[RefType_ID]
           ,[REF_STR]
           ,[MOD_DATE_TIME]
           ,[MOD_USR_NAME])
SELECT [TestRecordType_ID]
           ,[EMPLOYEE_ID]
           ,[RECORD_DATE]
           ,[RECORD_TIME]
           ,[Vendor_ID]
           ,[RefType_ID]
           ,[REF_STR]
           ,[MOD_DATE_TIME]
           ,[MOD_USR_NAME]
FROM #TMP_VendorTestRef
	WHERE (Employee_id+CONVERT( VARCHAR(20), record_date)+CONVERT( VARCHAR(20), record_time)+CONVERT(VARCHAR(20),RefType_ID)) NOT IN
			(SELECT n.Employee_id+CONVERT( VARCHAR(20), n.record_date)+CONVERT( VARCHAR(20), n.record_time)+CONVERT(VARCHAR(20),n.RefType_ID)
			FROM EXM_VendorTestRef h
			INNER JOIN #TMP_VendorTestRef n
			ON n.employee_id = h.employee_id and  n.record_date = h.record_date and n.record_time = h.record_time and n.RefType_ID = h.RefType_ID)
	
COMMIT  
END         

-- Order Key

IF EXISTS (	SELECT *		
			FROM tempdb.dbo.sysobjects o
			WHERE o.xtype in ('U')
			and o.id = object_id(N'tempdb..#TMP_VendorTestRefOrder'))
DROP TABLE #TMP_VendorTestRefOrder;

CREATE TABLE [dbo].[#TMP_VendorTestRefOrder](
	[VendorTestRef_ID] [bigint] IDENTITY(1,1) NOT NULL,
	[TestRecordType_ID] [int] NOT NULL,
	[EMPLOYEE_ID] [VARCHAR](25) NOT NULL,
	[RECORD_DATE] [DATETIME] NOT NULL,
	[RECORD_TIME] [DATETIME] NOT NULL,
	[Vendor_ID] [int] NOT NULL,
	[RefType_ID] [int] NOT NULL,
	[REF_STR] [VARCHAR](128) NOT NULL,
	[MOD_DATE_TIME] [DATETIME] NOT NULL,
	[MOD_USR_NAME] [VARCHAR](128) NOT NULL)


INSERT INTO #TMP_VendorTestRefOrder([TestRecordType_ID]
           ,[EMPLOYEE_ID]
           ,[RECORD_DATE]
           ,[RECORD_TIME]
           ,[Vendor_ID]
           ,[RefType_ID]
           ,[REF_STR]
           ,[MOD_DATE_TIME]
           ,[MOD_USR_NAME])
(
SELECT 47, employee_id as employee_id, testdate,exm_test_time as testtime,@Vendor_Id,@Ref_OrderId,order_id,getdate(),@VAR_CurrentUser
FROM dbo.EXMCDF_LHI_DataImport
--LEFT OUTER JOIN personnel p
--ON		right(replicate('0',@INT_SecondIdLength) + LTRIM(RTRIM(p.second_id)),@INT_SecondIdLength) = right(replicate('0',@INT_SecondIdLength) + LTRIM(RTRIM(EmployeeID)), @INT_SecondIdLength)  and p.org2_id = @VAR_CompanyNo
WHERE	(testlocationcode = @VAR_TestLocation and sourcefilename = @PARM_FileName and NULLIF(order_id,'') is not null and processeddate is null) 

GROUP BY employee_id, testdate,order_id, exm_test_time
)


BEGIN TRANSACTION	
INSERT INTO [dbo].[EXM_VendorTestRef]
           ([TestRecordType_ID]
           ,[EMPLOYEE_ID]
           ,[RECORD_DATE]
           ,[RECORD_TIME]
           ,[Vendor_ID]
           ,[RefType_ID]
           ,[REF_STR]
           ,[MOD_DATE_TIME]
           ,[MOD_USR_NAME])
SELECT [TestRecordType_ID]
           ,[EMPLOYEE_ID]
           ,[RECORD_DATE]
           ,[RECORD_TIME]
           ,[Vendor_ID]
           ,[RefType_ID]
           ,[REF_STR]
           ,[MOD_DATE_TIME]
           ,[MOD_USR_NAME]
FROM #TMP_VendorTestRefOrder
	WHERE (Employee_id+CONVERT( VARCHAR(20), record_date)+CONVERT( VARCHAR(20), record_time)+CONVERT(VARCHAR(20),RefType_ID)) NOT IN
			(SELECT n.Employee_id+CONVERT( VARCHAR(20), n.record_date)+CONVERT( VARCHAR(20), n.record_time)+CONVERT(VARCHAR(20),n.RefType_ID)
			FROM EXM_VendorTestRef h
			INNER JOIN #TMP_VendorTestRefOrder n
			ON n.employee_id = h.employee_id and  n.record_date = h.record_date and n.record_time = h.record_time and n.RefType_ID = h.RefType_ID)
	
COMMIT   

-- Mark all processed
UPDATE	dbo.EXMCDF_LHI_DataImport
SET		processeddate = getdate(),
		processedstatus = 0
WHERE	sourcefilename = @PARM_FileName AND
		processeddate is null AND
		TestLocationCode = @VAR_TestLocation AND
		processedstatus is null
   
--Update holding tank statuses
IF EXISTS (	SELECT *		
			FROM tempdb.dbo.sysobjects o
			WHERE o.xtype in ('U')
			and o.id = object_id(N'tempdb..#TMP_Hold2'))
DROP TABLE #TMP_Hold2;

CREATE TABLE #TMP_Hold2 (
[ID] [bigint] IDENTITY(1,1) NOT NULL,
	[LoadedDate] [DATETIME] NULL DEFAULT (getdate()),
	[ProcessedDate] [DATETIME] NULL,
	[ProcessedStatus] [int] NULL,
	[EMPLOYEE_ID] [VARCHAR](25) NULL,
	[SourceFileName] [nVARCHAR](128) NOT NULL,
	[EXM_Test_Time] [DATETIME] NULL,
	[ExamineticsSnd_Id] [numeric](20, 0) NOT NULL,
	[Order_ID] [nVARCHAR](20) NULL,
	[NationalID] [nVARCHAR](11) NULL,
	[EmployeeID] [nVARCHAR](11) NULL,
	[LastName] [nVARCHAR](32) NULL,
	[FirstName] [nVARCHAR](32) NULL,
	[MiddleInitial] [nVARCHAR](32) NULL,
	[Sex] [nVARCHAR](1) NULL,
	[BirthDate] [nVARCHAR](10) NULL,
	[AgeatTest] [nVARCHAR](2) NULL,
	[Phone] [nVARCHAR](20) NULL,
	[AIMKey] [nVARCHAR](30) NULL,
	[MailingAddress] [nVARCHAR](50) NULL,
	[MailingCity] [nVARCHAR](32) NULL,
	[MailingState] [nVARCHAR](2) NULL,
	[MailingPostalCode] [nVARCHAR](10) NULL,
	[Test_Id] [numeric](20, 0) NULL,
	[TestType] [nVARCHAR](10) NULL,
	[TestDate] [nVARCHAR](10) NULL,
	[TesterName] [nVARCHAR](25) NULL,
	[TesterCert] [nVARCHAR](25) NULL,
	[CustomerId] [nVARCHAR](15) NULL,
	[ClinicCode] [nVARCHAR](5) NULL,
	[CompanyCode] [nVARCHAR](3) NULL,
	[TestLocationCode] [nVARCHAR](20) NULL,
	[LEOtoscopics] [nVARCHAR](20) NULL,
	[LE500HZ] [nVARCHAR](2) NULL,
	[LE1KHZ] [nVARCHAR](2) NULL,
	[LE2KHZ] [nVARCHAR](2) NULL,
	[LE3KHZ] [nVARCHAR](2) NULL,
	[LE4KHZ] [nVARCHAR](2) NULL,
	[LE6KHZ] [nVARCHAR](2) NULL,
	[LE8KHZ] [nVARCHAR](2) NULL,
	[REOtoscopics] [nVARCHAR](20) NULL,
	[RE500HZ] [nVARCHAR](2) NULL,
	[RE1KHZ] [nVARCHAR](2) NULL,
	[RE2KHZ] [nVARCHAR](2) NULL,
	[RE3KHZ] [nVARCHAR](2) NULL,
	[RE4KHZ] [nVARCHAR](2) NULL,
	[RE6KHZ] [nVARCHAR](2) NULL,
	[RE8KHZ] [nVARCHAR](2) NULL,
	[AudiometerMake] [nVARCHAR](50) NULL,
	[AudiometerModel] [nVARCHAR](50) NULL,
	[AudiometerSerialNumber] [nVARCHAR](20) NULL,
	[AudiometerCalibrationDate] [nVARCHAR](10) NULL,
	[HearingLoss] [nVARCHAR](1) NULL,
	[HearingTested] [nVARCHAR](1) NULL,
	[RelativeLoss] [nVARCHAR](1) NULL,
	[WorkNoise] [nVARCHAR](1) NULL,
	[DizzinessBalance] [nVARCHAR](1) NULL,
	[RingingRoaring] [nVARCHAR](1) NULL,
	[ExcessiveWax] [nVARCHAR](1) NULL,
	[AchesDrainage] [nVARCHAR](1) NULL,
	[FirearmsExposure] [nVARCHAR](1) NULL,
	[HeadInjury] [nVARCHAR](1) NULL,
	[PrescriptionDrugs] [nVARCHAR](1) NULL,
	[NoisyHobbies] [nVARCHAR](1) NULL,
	[MilitaryService] [nVARCHAR](1) NULL,
	[EarProtectionUsed] [nVARCHAR](1) NULL,
	[RecentNoiseExposure] [nVARCHAR](1) NULL,
	[RecentCold] [nVARCHAR](1) NULL,
	[RecentPhysicianVisit] [nVARCHAR](1) NULL,
	[Instrument_id] [VARCHAR](12) NULL)



INSERT INTO #TMP_HOLD2(
	       LoadedDate, 
           ProcessedDate, 
           ProcessedStatus, 
           EMPLOYEE_ID,
           SourceFileName,
           EXM_Test_Time, 
           ExamineticsSnd_Id,
           Order_ID,
           NationalID,
           EmployeeID,
           LastName,
           FirstName,
           MiddleInitial,
           Sex, 
           BirthDate,
           AgeatTest,
           Phone,
           AIMKey,
           MailingAddress,
           MailingCity,
           MailingState,
           MailingPostalCode,
           Test_Id,
           TestType,
           TestDate,
           TesterName,
           TesterCert,
           CustomerId,
           ClinicCode,
           CompanyCode,
           TestLocationCode,
           LEOtoscopics,
           LE500HZ,
           LE1KHZ,
           LE2KHZ,
           LE3KHZ,
           LE4KHZ,
           LE6KHZ,
           LE8KHZ,
           REOtoscopics,
           RE500HZ,
           RE1KHZ,
           RE2KHZ,
           RE3KHZ,
           RE4KHZ,
           RE6KHZ,
           RE8KHZ,
           AudiometerMake,
           AudiometerModel,
           AudiometerSerialNumber,
           AudiometerCalibrationDate,
           HearingLoss, 
           HearingTested, 
           RelativeLoss, 
           WorkNoise, 
           DizzinessBalance, 
           RingingRoaring, 
           ExcessiveWax, 
           AchesDrainage, 
           FirearmsExposure, 
           HeadInjury, 
           PrescriptionDrugs, 
           NoisyHobbies, 
           MilitaryService, 
           EarProtectionUsed, 
           RecentNoiseExposure, 
           RecentCold, 
           RecentPhysicianVisit,
		   Instrument_id)
(
SELECT     l.LoadedDate, 
           l.ProcessedDate, 
           l.ProcessedStatus, 
           l.EMPLOYEE_ID,
           l.SourceFileName,
           l.EXM_Test_Time, 
           l.ExamineticsSnd_Id,
           l.Order_ID,
           l.NationalID,
           l.EmployeeID,
           l.LastName,
           l.FirstName,
           l.MiddleInitial,
           l.Sex, 
           l.BirthDate,
           l.AgeatTest,
           l.Phone,
           l.AIMKey,
           l.MailingAddress,
           l.MailingCity,
           l.MailingState,
           l.MailingPostalCode,
           l.Test_Id,
           l.TestType,
           l.TestDate,
           l.TesterName,
           l.TesterCert,
           l.CustomerId,
           l.ClinicCode,
           l.CompanyCode,
           l.TestLocationCode,
           l.LEOtoscopics,
           l.LE500HZ,
           l.LE1KHZ,
           l.LE2KHZ,
           l.LE3KHZ,
           l.LE4KHZ,
           l.LE6KHZ,
           l.LE8KHZ,
           l.REOtoscopics,
           l.RE500HZ,
           l.RE1KHZ,
           l.RE2KHZ,
           l.RE3KHZ,
           l.RE4KHZ,
           l.RE6KHZ,
           l.RE8KHZ,
           l.AudiometerMake,
           l.AudiometerModel,
           l.AudiometerSerialNumber,
           l.AudiometerCalibrationDate,
           l.HearingLoss, 
           l.HearingTested, 
           l.RelativeLoss, 
           l.WorkNoise, 
           l.DizzinessBalance, 
           l.RingingRoaring, 
           l.ExcessiveWax, 
           l.AchesDrainage, 
           l.FirearmsExposure, 
           l.HeadInjury, 
           l.PrescriptionDrugs, 
           l.NoisyHobbies, 
           l.MilitaryService, 
           l.EarProtectionUsed, 
           l.RecentNoiseExposure, 
           l.RecentCold, 
           l.RecentPhysicianVisit,
		   l.Instrument_id
FROM    dbo.EXMCDF_LHI_DataImport_CSX_Holding
JOIN	dbo.EXMCDF_LHI_DataImport l
ON		dbo.EXMCDF_LHI_DataImport_CSX_Holding.nationalId = l.nationalId AND	
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.lastname = l.lastname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.firstname = l.firstname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.testdate = l.testdate AND
		coalesce(NULLIF(LTRIM(dbo.EXMCDF_LHI_DataImport_CSX_Holding.TestType), ''), 'A')  = coalesce(NULLIF(LTRIM(l.TestType), ''), 'A') AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LEOtoscopics = l.LEOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE500HZ = l.LE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE1KHZ = l.LE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE2KHZ = l.LE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE3KHZ = l.LE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE4KHZ = l.LE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE6KHZ = l.LE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE8KHZ = l.LE8KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.REOtoscopics = l.REOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE500HZ = l.RE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE1KHZ = l.RE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE2KHZ = l.RE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE3KHZ = l.RE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE4KHZ = l.RE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE6KHZ = l.RE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE8KHZ = l.RE8KHZ
WHERE	(l.employee_id is not null and l.processeddate is not null and l.processedstatus <> 4096) and
		(dbo.EXMCDF_LHI_DataImport_CSX_Holding.processeddate <> l.processeddate OR 
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.processedstatus <> l.processedstatus))


UPDATE	 dbo.EXMCDF_LHI_DataImport_CSX_Holding
SET		Employee_id = l.employee_id,
		ProcessedDate = l.processeddate,
		processedstatus = l.processedstatus		
FROM	dbo.EXMCDF_LHI_DataImport_CSX_Holding  
JOIN	#TMP_Hold2 l
ON		dbo.EXMCDF_LHI_DataImport_CSX_Holding.nationalId = l.nationalId AND	
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.lastname = l.lastname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.firstname = l.firstname AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.testdate = l.testdate AND
		coalesce(NULLIF(LTRIM(dbo.EXMCDF_LHI_DataImport_CSX_Holding.testtype),''),'A') = coalesce(NULLIF(LTRIM(l.testtype),''),'A') AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LEOtoscopics = l.LEOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE500HZ = l.LE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE1KHZ = l.LE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE2KHZ = l.LE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE3KHZ = l.LE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE4KHZ = l.LE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE6KHZ = l.LE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.LE8KHZ = l.LE8KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.REOtoscopics = l.REOtoscopics AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE500HZ = l.RE500HZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE1KHZ = l.RE1KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE2KHZ = l.RE2KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE3KHZ = l.RE3KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE4KHZ = l.RE4KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE6KHZ = l.RE6KHZ AND
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.RE8KHZ = l.RE8KHZ AND
		l.testlocationcode = 'CSX'
WHERE	(l.employee_id is not null and l.processeddate is not null and l.processedstatus <> 4096) and
		(dbo.EXMCDF_LHI_DataImport_CSX_Holding.processeddate <> l.processeddate OR 
		dbo.EXMCDF_LHI_DataImport_CSX_Holding.processedstatus <> l.processedstatus) 

    
END





GO


