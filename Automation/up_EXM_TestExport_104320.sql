USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================================================
-- Author:		Randy Frain
-- Create date: 04/07/2016
-- Description:	Stored procedure to process Spectra Energy Hearing Test Data
--				Looks for any batches created 2 days ago and creates a csv file
--				Stored on \\mercator\CDF\OutGoing\SpectraEnergy\HOLDING\NOT_SENT
-- =============================================================================
CREATE PROCEDURE [dbo].[up_EXM_Export_104320_AUDIO]

AS
BEGIN

	SET NOCOUNT ON;

	DECLARE @FileDirectory	VARCHAR(256)
	DECLARE @FileDate		VARCHAR(8)
	DECLARE @FileLocation	VARCHAR(256)
	DECLARE @Delim			VARCHAR(3)
	DECLARE @ALTDelim		VARCHAR(3) 
	DECLARE @DAYS			INT
	DECLARE @ORG2_ID		VARCHAR(12)

	SET @FileDirectory = '\\Mercator\cdf\OutGoing\SpectraEnergy\HOLDING\NOT_SENT\'
	SET @FileDate = REPLACE(CONVERT(VARCHAR(10), CONVERT(DATE, GETDATE())), '-', '')
	SET @FileLocation = @FileDirectory + 'SpectraExport_' + @FileDate
	SET @Delim = '"'
	SET @ALTDelim = ''''''
	SET @DAYS = 2
	SET @ORG2_ID = '104320'

	IF OBJECT_ID('tempdb..##DataToExport') IS NOT NULL
		DROP TABLE ##DataToExport

	CREATE TABLE ##DataToExport
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	IF EXISTS
		(	
			SELECT	1
			FROM dbo.BATCH
			WHERE Company_No = @ORG2_ID
				AND Hearing_Name_Importer = 'AutoUnitAudioImport'
				AND Hearing_Tests_Imported = Hearing_Tests_Expected
				AND CONVERT(DATETIME, CONVERT(DATE, Date_Created)) = DATEADD(DAY, -@DAYS, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
		)
	BEGIN
		INSERT INTO ##DataToExport (Line)
			SELECT 'EXM_Employee_ID,CO_Employee_ID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,EMPLOYMENT_STATUS,GENDER,BIRTH_DATE,LOCATION,POSITION,DEPT,JOB,'
					+ 'TEST_DATE,TEST_TIME,TEST_TYPE,PROTECTION_USED,NOISE_EXPOSURE,TEST_NOTES,'
					+ 'LEFT_500HZ,LEFT_1KHZ,LEFT_2KHZ,LEFT_3KHZ,LEFT_4KHZ,LEFT_6KHZ,LEFT_8KHZ,RIGHT_500HZ,RIGHT_1KHZ,RIGHT_2KHZ,RIGHT_3KHZ,RIGHT_4KHZ,RIGHT_6KHZ,RIGHT_8KHZ,RIGHT_1KHZRT,'
					+ 'LEFT_VOLUME,LEFT_PEAK_PRESSURE,LEFT_ME_PRESSURE,LEFT_TYMP_TYPE,LEFT_OSCOPE,RIGHT_VOLUME,RIGHT_PEAK_PRESSURE,RIGHT_ME_PRESSURE,RIGHT_TYMP_TYPE,RIGHT_OSCOPE,'
					+ 'SRT,SDISC,SDB,AUDMAKE,AUDMODEL,AUDSN,CAHOC,AUDCALDATE,Left_10dB_Baseline,Left_25dB_Baseline,Right_10dB_Baseline,Right_25dB_Baseline'

			UNION ALL
			SELECT	COALESCE(@Delim + E.EXM_Employee_ID + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.CO_Employee_ID + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.LAST_NAME + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.FIRST_NAME + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.MIDDLE_NAME + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.EMPLOYMENT_STATUS + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.GENDER + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.BIRTH_DATE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + REPLACE(E.FACILITY, ',', '') + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + E.POSITION + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + DEPT + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + JOB + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + CONVERT(VARCHAR(10), RECORD_DATE, 121) + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + TEST_TIME + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + TEST_TYPE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + PROTECTION_USED + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + NOISE_EXPOSURE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + TEST_NOTES + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_500HZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_1KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_2KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_3KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_4KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_6KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_8KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_500HZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_1KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_2KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_3KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_4KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_6KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_8KHZ + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_1KHZRT + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_VOLUME + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_PEAK_PRESSURE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_ME_PRESSURE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_TYMP_TYPE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + LEFT_OSCOPE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_VOLUME + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_PEAK_PRESSURE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_ME_PRESSURE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_TYMP_TYPE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + RIGHT_OSCOPE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + SRT + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + SDISC + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + SDB + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + AUDMAKE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + AUDMODEL + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + AUDSN + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + REPLACE(CAHOC, ',', '') + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + AUDCALDATE + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + Left_10dB_Baseline + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + Left_25dB_Baseline + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + Right_10dB_Baseline + @Delim, @ALTDelim) + ','
					+ COALESCE(@Delim + Right_25dB_Baseline + @Delim, @ALTDelim)
			FROM dbo.EXMCDF_Generic_Audio E
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = E.EXM_Employee_ID
			WHERE E.BATCH_ID IN (SELECT	BATCH_ID
								FROM dbo.BATCH
								WHERE Company_No = @ORG2_ID
									AND Hearing_Name_Importer = 'AutoUnitAudioImport'
									AND Hearing_Tests_Imported = Hearing_Tests_Expected
									AND CONVERT(DATETIME, CONVERT(DATE, Date_Created)) = DATEADD(DAY, -@DAYS, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
				AND P.MARITAL_STATUS = 'Yes'

		--select * from ##DataToExport

		DECLARE @sql VARCHAR(8000)
		SELECT @sql = 'bcp "SELECT Line FROM ##DataToExport" queryout ' + @FileLocation + '.csv -c -t -T -S' + @@servername
		EXEC MASTER..xp_cmdshell @sql
END
END
GO