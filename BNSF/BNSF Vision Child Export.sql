
DECLARE @Path				VARCHAR(100)
DECLARE @Filename			VARCHAR(100)
DECLARE @PathAndFilename	VARCHAR(355)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TMP_CDF_CURRENT'))
DROP TABLE #TMP_CDF_CURRENT;

SELECT	EXM_EMPLOYEE_ID
		, CO_EMPLOYEE_ID
		, TEST_DATE
		, TEST_TIME 
		, TestEye
		, Result 
		, F1
		, F2
		, F3
		, F4
		, F5
		, F6
		, F7
		, F8
		, F9
		, F10
		, F11
		, F12
		, F13
		, F14
		, F15
		, COALESCE(EXM_EMPLOYEE_ID, '') + ','
			+ COALESCE(CO_EMPLOYEE_ID, '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), TEST_DATE, 101), '') + ','
			+ COALESCE(CONVERT(VARCHAR(10), TEST_TIME, 114), '') + ','
			+ COALESCE(TestEye, '') + ','
			+ COALESCE(Result , '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F1), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F2), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F3), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F4), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F5), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F6), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F7), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F8), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F9), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F10), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F11), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F12), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F13), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F14), '') + ','
			+ COALESCE(CONVERT(VARCHAR(2), F15), '') AS LINE
INTO #TMP_CDF_CURRENT
FROM
(
	SELECT	T.EMPLOYEE_ID AS EXM_EMPLOYEE_ID
			, P.SECOND_ID AS CO_EMPLOYEE_ID
			, T.TEST_DATE
			, T.TEST_TIME 
			, T.TestEye
			, CASE WHEN T.Result  = 'Pass' THEN 'P' ELSE 'F' END AS Result
			, TD.xTD.query('./v1').value('(.)', 'int') AS F1
			, TD.xTD.query('./v2').value('(.)', 'int') AS F2
			, TD.xTD.query('./v3').value('(.)', 'int') AS F3
			, TD.xTD.query('./v4').value('(.)', 'int') AS F4
			, TD.xTD.query('./v5').value('(.)', 'int') AS F5
			, TD.xTD.query('./v6').value('(.)', 'int') AS F6
			, TD.xTD.query('./v7').value('(.)', 'int') AS F7
			, TD.xTD.query('./v8').value('(.)', 'int') AS F8
			, TD.xTD.query('./v9').value('(.)', 'int') AS F9
			, TD.xTD.query('./v10').value('(.)', 'int') AS F10
			, TD.xTD.query('./v11').value('(.)', 'int') AS F11
			, TD.xTD.query('./v12').value('(.)', 'int') AS F12
			, TD.xTD.query('./v13').value('(.)', 'int') AS F13
			, TD.xTD.query('./v14').value('(.)', 'int') AS F14
			, TD.xTD.query('./v15').value('(.)', 'int') AS F15
	FROM 
	(
		SELECT	F.EMPLOYEE_ID
				, F.TEST_DATE
				, F.TEST_TIME
				, F.TestEye
				, F.Result
				, CONVERT(XML, F.TestData) AS X_TESTDATA 
		FROM dbo.EXM_VisionOther F
			INNER JOIN dbo.EXM_VisionOtherTestRef VTO ON VTO.ID = F.VisionOtherTestRef_ID
		WHERE VTO.ID = 1 -- Farnsworth D-15
			AND YEAR(F.TEST_DATE) = 2019
	) T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
		CROSS APPLY X_TESTDATA.nodes('/testdata') TD (xTD)
	WHERE P.ORG2_ID = '102457'
) X

IF (SELECT COUNT(*) FROM #TMP_CDF_CURRENT) > 0
BEGIN
	SET @Path = '\\mercator\cdf\OutGoing\BNSF\TEST\'

	SET @FileName = (SELECT	DISTINCT 'ExamineticsData.BNSF_Vision_Child_'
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
			SELECT	'EXM_EMPLOYEE_ID,CO_EMPLOYEE_ID,TEST_DATE,TEST_TIME ,TestEye,Result ,F1,F2,F3,F4,F5,F6,F7,F8,F9,F10,F11,F12,F13,F14,F15'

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