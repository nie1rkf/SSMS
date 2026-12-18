USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ==============================================================================================================================
-- Author:		Randy Frain
-- Create date: 6/2/2016
-- Description:	Sent to CSX the latest HEARING and RESPFIT test dates
--				Send on a monthly interval
-- ==============================================================================================================================

CREATE PROCEDURE [dbo].[up_EXM_ExportCSX_HEARING_RESPFIT]

AS
BEGIN

	IF OBJECT_ID('tempdb..#TMP_CDF_CURRENT') IS NOT NULL
		DROP TABLE #TMP_CDF_CURRENT

	SELECT	top 1000 P.SECOND_ID AS EmpID
			, P.LAST_NAME
			, P.FIRST_NAME
			, P.MIDDLE_NAME
			, MAX(R.Start_Date) AS LatestRespFitTest
			, MAX(H.TEST_DATE) as LatestAudioTest
			, COALESCE('"' + P.SECOND_ID + '"', '') + ','
				+ COALESCE('"' + P.LAST_NAME + '"', '') + ','
				+ COALESCE('"' + P.FIRST_NAME + '"', '') + ','
				+ COALESCE('"' + P.MIDDLE_NAME + '"', '') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), MAX(R.Start_Date), 121) + '"', '') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), MAX(H.TEST_DATE), 121) + '"', '') AS LINE
	INTO #TMP_CDF_CURRENT
	FROM dbo.PERSONNEL P 
		LEFT OUTER JOIN dbo.RESPFIT R ON R.EMPLOYEE_ID = P.EMPLOYEE_ID
		LEFT OUTER JOIN DBO.HEARING H ON H.employee_id = P.employee_id
	WHERE P.ORG2_ID = '110390'
	GROUP BY P.SECOND_ID
			, P.LAST_NAME
			, P.FIRST_NAME
			, P.MIDDLE_NAME
	ORDER BY P.LAST_NAME
			, P.FIRST_NAME
			, P.MIDDLE_NAME

	--select * from #TMP_CDF_CURRENT

	--=========================================================================================================================================================================
	-- Create temp table ##DataToExport with header for exporting to file
	--=========================================================================================================================================================================
	IF OBJECT_ID('tempdb..##DataToExport') IS NOT NULL
		DROP TABLE ##DataToExport

	CREATE TABLE ##DataToExport
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO ##DataToExport (Line)
		SELECT 'EmpID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,LatestRespFitTest,LatestAudioTest'
		UNION ALL
		SELECT	LINE
		FROM #TMP_CDF_CURRENT

	--SELECT * FROM ##DataToExport

	--=========================================================================================================================================================================
	-- Set @PathAndFilename
	--=========================================================================================================================================================================
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)

	SET @Path = '\\mercator\cdf\OutGoing\CSX\HOLDING\NOT_SENT'

	SET @FileName = 'HEARING_' 
						+ convert(varchar(4), DATEPART(YEAR, GETDATE()))
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
							+ '_'
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
							+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
							+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' and db_name() = 'DataPipe_Prod' THEN '_A'
									WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' and db_name() = 'DataPipe_Prod' THEN '_T'
									WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' and db_name() = 'DataPipe_Prod' THEN '_D'
									ELSE '_Z' END
						+ '.csv'

	SET @PathAndFilename = @Path + '\' + @Filename

	--=========================================================================================================================================================================
	-- Export file
	--=========================================================================================================================================================================

	DECLARE @fso	INT
	DECLARE @hr		INT
	DECLARE @ts		INT
	DECLARE @IOMode	INT	;SET @IOMode = 2 
	DECLARE @src	VARCHAR(255)
	DECLARE @desc	VARCHAR(255)

	-- Create a filesystem object
	EXEC @hr = sp_OACreate 'Scripting.FileSystemObject', @fso OUT
	IF @hr <> 0
	BEGIN
		EXEC sp_OAGetErrorInfo @fso, @src OUT, @desc OUT
		SELECT hr = CONVERT(varbinary(4),@hr), Source = @src, Description = @desc
		RETURN
	END
					
	--Open a text file
	--Parameters are object.OpenTextFile(filename[, iomode[, create[,format]]])
	--ioMode constants are: 1 (readint), 2 (writing), 8 (appending)
	EXEC @hr = sp_OAMethod @fso, 'OpenTextFile', @ts OUT, @PathAndFilename, @IOMode, true
	IF @hr <> 0
	BEGIN
		SELECT 'Error opening text file: ' + @PathAndFilename AS ReportStatus
		EXECUTE sp_OADestroy @fso
		RETURN
	END

	--Write out the custom data.
	DECLARE @DataLine VARCHAR(MAX)
	DECLARE Line_Cursor CURSOR FOR
			
	SELECT Line 
	FROM ##DataToExport
	ORDER BY Sort

	OPEN Line_Cursor
	FETCH NEXT FROM Line_Cursor INTO @DataLine

	WHILE @@FETCH_STATUS = 0
	BEGIN
		EXEC @hr = sp_OAMethod @ts, 'WriteLine', NULL, @DataLine
		IF @hr <> 0
		BEGIN
			SELECT 'Error writing text file: ' + @PathAndFilename AS ReportStatus
			EXECUTE sp_OADestroy @ts
			EXECUTE sp_OADestroy @fso
			RETURN
		END
				
		FETCH NEXT FROM Line_Cursor INTO @DataLine
	END
	CLOSE Line_Cursor
	DEALLOCATE Line_Cursor

	-- Close the text stream.
	EXEC @hr = sp_OAMethod @ts, 'Close', NULL
	IF @hr <> 0
	BEGIN
		SELECT 'Error closing text file: ' + @PathAndFilename AS ReportStatus
		EXECUTE sp_OADestroy @ts
		EXECUTE sp_OADestroy @fso
		RETURN
	END

	-- Clean up. 
	EXECUTE sp_OADestroy @ts
	EXECUTE sp_OADestroy @fso
END