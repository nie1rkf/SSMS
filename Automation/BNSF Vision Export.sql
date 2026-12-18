DECLARE @Path				VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @PathAndFilename	VARCHAR(355)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
DROP TABLE #TMP_CDF_CURRENT;

SELECT	V.EXM_Employee_ID
		, V.CO_Employee_ID
		, V.LAST_NAME
		, V.FIRST_NAME
		, V.MIDDLE_NAME
		, V.EMPLOYMENT_STATUS
		, V.GENDER
		, V.BIRTH_DATE
		, CUS.City	AS CITY
		, CUS.County AS [STATE]
		, V.POSITION
		, V.DEPT
		, V.JOB
		, V.TEST_DATE
		, V.TEST_TIME
		, V.COLOR_NUMBER_CORRECT
		, V.COLOR_NUMBER_POSSIBLE
		, V.FAR_TEST_LENSES
		, V.FAR_LEFT_ACUITY
		, V.FAR_RIGHT_ACUITY
		, V.FAR_BOTH_ACUITY
		, V.FAR_VERTICAL_PHORIA
		, V.FAR_LATERAL_PHORIA
		, V.NEAR_TEST_LENSES
		, V.NEAR_LEFT_ACUITY
		, V.NEAR_RIGHT_ACUITY
		, V.NEAR_BOTH_ACUITY
		, V.NEAR_VERTICAL_PHORIA
		, V.NEAR_LATERAL_PHORIA
		, V.DEPTH_PERCEPTION
		, V.STEREO_FLY
		, V.COLOR_PASS
		, V.JAEGER_UNIT_ID
		, V.JAEGER_LEFT_UNCOR
		, V.JAEGER_RIGHT_UNCOR
		, V.JAEGER_LEFT_CORR
		, V.JAEGER_RIGHT_CORR
		, V.TONOMETRY_LEFT
		, V.TONOMETRY_RIGHT
		, V.LEFT_HVF_85
		, V.LEFT_HVF_70
		, V.LEFT_HVF_55
		, V.LEFT_HVF_45
		, V.RIGHT_HVF_85
		, V.RIGHT_HVF_70
		, V.RIGHT_HVF_55
		, V.RIGHT_HVF_45
		, V.COMMENTS
		, COALESCE(V.EXM_Employee_ID, '') + ','
			+ COALESCE(V.CO_Employee_ID, '') + ','
			+ COALESCE(V.LAST_NAME, '') + ','
			+ COALESCE(V.FIRST_NAME, '') + ','
			+ COALESCE(V.MIDDLE_NAME, '') + ','
			+ COALESCE(V.EMPLOYMENT_STATUS, '') + ','
			+ COALESCE(V.GENDER, '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), V.BIRTH_DATE, 101), '') + ','
			+ COALESCE(CUS.City COLLATE Latin1_General_100_CI_AS, '') + ','
			+ COALESCE(CUS.County COLLATE Latin1_General_100_CI_AS, '') + ','
			+ COALESCE(V.POSITION, '') + ','
			+ COALESCE(V.DEPT, '') + ','
			+ COALESCE(V.JOB, '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), V.TEST_DATE, 101), '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), V.TEST_TIME, 114), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.COLOR_NUMBER_CORRECT), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.COLOR_NUMBER_POSSIBLE), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.FAR_TEST_LENSES), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.FAR_LEFT_ACUITY), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.FAR_RIGHT_ACUITY), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.FAR_BOTH_ACUITY), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.FAR_VERTICAL_PHORIA), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.FAR_LATERAL_PHORIA), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.NEAR_TEST_LENSES), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.NEAR_LEFT_ACUITY), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.NEAR_RIGHT_ACUITY), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.NEAR_BOTH_ACUITY), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.NEAR_VERTICAL_PHORIA), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.NEAR_LATERAL_PHORIA), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.DEPTH_PERCEPTION), '') + ','
			+ COALESCE(V.STEREO_FLY, '') + ','
			+ COALESCE(V.COLOR_PASS, '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.JAEGER_UNIT_ID), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.JAEGER_LEFT_UNCOR), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.JAEGER_RIGHT_UNCOR), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.JAEGER_LEFT_CORR), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.JAEGER_RIGHT_CORR), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.TONOMETRY_LEFT), '') + ','
			+ COALESCE(CONVERT(VARCHAR(5), V.TONOMETRY_RIGHT), '') + ','
			+ COALESCE(V.LEFT_HVF_85, '') + ','
			+ COALESCE(V.LEFT_HVF_70, '') + ','
			+ COALESCE(V.LEFT_HVF_55, '') + ','
			+ COALESCE(V.LEFT_HVF_45, '') + ','
			+ COALESCE(V.RIGHT_HVF_85, '') + ','
			+ COALESCE(V.RIGHT_HVF_70, '') + ','
			+ COALESCE(V.RIGHT_HVF_55, '') + ','
			+ COALESCE(V.RIGHT_HVF_45, '') + ','
			+ COALESCE(V.COMMENTS, '') AS LINE
INTO #TMP_CDF_CURRENT
FROM dbo.EXMCDF_Generic_Vision V
	INNER JOIN EXM_NAVISION.dbo.Examinetics$Customer CUS ON CUS.No_ = V.TEST_ORG9_ID COLLATE Latin1_General_100_CI_AS
WHERE PERS_ORG2_ID = '102457'
	AND YEAR(TEST_DATE) = 2019

IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
BEGIN
	SET @Path = '\\mercator\cdf\OutGoing\BNSF\TEST\'

	SET @FileName = (SELECT	DISTINCT 'ExamineticsData.BNSF_Vision_'
							+ REPLACE(REPLACE(REPLACE(REPLACE(CONVERT(VARCHAR(27), GETDATE(), 121), '-', ''), ':', ''), '.', ''), ' ', '_')
							+ CASE	WHEN SERVERPROPERTY('ServerName') = 'MERCATOR\ALPHA' AND db_name() = 'DataPipe_Prod' THEN '_A'
									WHEN SERVERPROPERTY('ServerName') = 'VESCONTE\TANGO' AND db_name() = 'DataPipe_Prod' THEN '_T'
									WHEN SERVERPROPERTY('ServerName') = 'FraMauro\DELTA' AND db_name() = 'DataPipe_Prod' THEN '_D'
									ELSE '_Z' END 
							+ '.txt')

	SET @PathAndFilename = @Path + '\' + @Filename

	--=========================================================================================================================================================================
	-- Create temp table #DataToExport with header for exporting to file
	--=========================================================================================================================================================================
	IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
		DROP TABLE #DataToExport

		CREATE TABLE #DataToExport
		(
			Sort	INT IDENTITY
			, Line	VARCHAR(MAX)
		)

		INSERT INTO #DataToExport (Line)
			SELECT	'EXM_Employee_ID,CO_Employee_ID,LAST_NAME,FIRST_NAME,MIDDLE_NAME,EMPLOYMENT_STATUS,GENDER,BIRTH_DATE,CITY,STATE,POSITION,DEPT,JOB,TEST_DATE,TEST_TIME'
					+ ',COLOR_NUMBER_CORRECT,COLOR_NUMBER_POSSIBLE,FAR_TEST_LENSES,FAR_LEFT_ACUITY,FAR_RIGHT_ACUITY,FAR_BOTH_ACUITY,FAR_VERTICAL_PHORIA,FAR_LATERAL_PHORIA'
					+ ',NEAR_TEST_LENSES,NEAR_LEFT_ACUITY,NEAR_RIGHT_ACUITY,NEAR_BOTH_ACUITY,NEAR_VERTICAL_PHORIA,NEAR_LATERAL_PHORIA,DEPTH_PERCEPTION,STEREO_FLY,COLOR_PASS'
					+ ',JAEGER_UNIT_ID,JAEGER_LEFT_UNCOR,JAEGER_RIGHT_UNCOR,JAEGER_LEFT_CORR,JAEGER_RIGHT_CORR,TONOMETRY_LEFT,TONOMETRY_RIGHT'
					+ ',LEFT_HVF_85,LEFT_HVF_70,LEFT_HVF_55,LEFT_HVF_45,RIGHT_HVF_85,RIGHT_HVF_70,RIGHT_HVF_55,RIGHT_HVF_45,COMMENTS'

			UNION ALL
			SELECT	LINE
			FROM #TMP_CDF_CURRENT

		--SELECT * FROM #DataToExport

	--=========================================================================================================================================================================
	-- Export file
	--=========================================================================================================================================================================
	-- Greg, for some reason, does not like my BCP method below

	-- DECLARE @sql VARCHAR(8000)
	-- SELECT @sql = 'bcp "SELECT Line FROM #DataToExport" queryout ' + @PathAndFilename + ' -c -t -T -S' + @@servername
	-- EXEC MASTER..xp_cmdshell @sql
	--=========================================================================================================================================================================
		DECLARE @fso	INT
		DECLARE @hr		INT
		DECLARE @ts		INT
		DECLARE @IOMode	INT				;SET @IOMode = 2 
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
		FROM #DataToExport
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