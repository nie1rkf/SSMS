USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_12a]    Script Date: 12/4/2017 1:22:17 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 12/4/2017
-- Description:	Stored procedure to process weekly export of Baseline test for UP to LHI
-- ======================================================================================================================

CREATE PROC [dbo].[up_EXM_UP_Weekly_Baseline_Export] 
AS
BEGIN

	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)

	IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
	DROP TABLE #TBL_TEMP

	CREATE TABLE #TBL_TEMP
	(
		EXM_EMPLOYEE_ID			VARCHAR(25)
		, EMPLOYEE_ID			VARCHAR(25)
		, LAST_NAME				VARCHAR(30)
		, FIRST_NAME			VARCHAR(30)
		, BIRTH_DATE			DATETIME
		, GENDER				VARCHAR(6)
		, BL_LEFT_TEST_TIME		DATETIME
		, LEFT_500HZ			VARCHAR(6)
		, LEFT_1KHZ				VARCHAR(6)
		, LEFT_2KHZ				VARCHAR(6)
		, LEFT_3KHZ				VARCHAR(6)
		, LEFT_4KHZ				VARCHAR(6)
		, LEFT_6KHZ				VARCHAR(6)
		, LEFT_8KHZ				VARCHAR(6)
		, BL_RIGHT_TEST_TIME	DATETIME
		, RIGHT_500HZ			VARCHAR(6)
		, RIGHT_1KHZ			VARCHAR(6)
		, RIGHT_2KHZ			VARCHAR(6)
		, RIGHT_3KHZ			VARCHAR(6)
		, RIGHT_4KHZ			VARCHAR(6)
		, RIGHT_6KHZ			VARCHAR(6)
		, RIGHT_8KHZ			VARCHAR(6)
	)

	IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
		DROP TABLE #DataToExport

		CREATE TABLE #DataToExport
		(
			Sort	INT IDENTITY
			, Line	VARCHAR(MAX)
		)

	INSERT INTO #TBL_TEMP
		SELECT	P.EMPLOYEE_ID	AS EXM_EMPLOYEE_ID
				, P.SECOND_ID	AS EMPLOYEE_ID
				, P.LAST_NAME	AS LAST_NAME
				, P.FIRST_NAME	AS FIRST_NAME
				, P.BIRTH_DATE	AS BIRTH_DATE
				, P.GENDER		AS GENDER
				, L.MAX_TEST_DATETIME AS BL_LEFT_TEST_TIME
				, H.LEFT_500HZ	AS LEFT_500HZ
				, H.LEFT_1KHZ	AS LEFT_1KHZ
				, H.LEFT_2KHZ	AS LEFT_2KHZ
				, H.LEFT_3KHZ	AS LEFT_3KHZ
				, H.LEFT_4KHZ	AS LEFT_4KHZ
				, H.LEFT_6KHZ	AS LEFT_6KHZ
				, H.LEFT_8KHZ	AS LEFT_8KHZ
				, R.MAX_TEST_DATETIME AS BL_RIGHT_TEST_TIME
				, H.RIGHT_500HZ	AS RIGHT_500HZ
				, H.RIGHT_1KHZ	AS RIGHT_1KHZ
				, H.RIGHT_2KHZ	AS RIGHT_2KHZ
				, H.RIGHT_3KHZ	AS RIGHT_3KHZ
				, H.RIGHT_4KHZ	AS RIGHT_4KHZ
				, H.RIGHT_6KHZ	AS RIGHT_6KHZ
				, H.RIGHT_8KHZ	AS RIGHT_8KHZ
		FROM dbo.PERSONNEL P
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = P.EMPLOYEE_ID
			INNER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
					FROM dbo.EXM_Hearing
					WHERE ((Left_10dB_Baseline_Age_Corr IN ('B', 'RB') AND Age_Correction_Applied <> 0)
							OR (Left_10dB_Baseline_Age_Corr IN ('B', 'RB') AND Age_Correction_Applied = 0))
					GROUP BY EMPLOYEE_ID
				) L ON L.EMPLOYEE_ID = H.EMPLOYEE_ID
					AND L.MAX_TEST_DATETIME = H.TEST_DATE + H.TEST_TIME
			INNER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
					FROM dbo.EXM_Hearing
					WHERE ((Right_10dB_Baseline_Age_Corr IN ('B', 'RB') AND Age_Correction_Applied <> 0)
							OR (Right_10dB_Baseline_Age_Corr IN ('B', 'RB') AND Age_Correction_Applied = 0))
					GROUP BY EMPLOYEE_ID
				) R ON R.EMPLOYEE_ID = H.EMPLOYEE_ID
					AND R.MAX_TEST_DATETIME = H.TEST_DATE + H.TEST_TIME
		WHERE P.ORG2_ID = '100500'
			AND P.EMPLOYMENT_STATUS = 'Active'
		ORDER BY P.LAST_NAME
				, P.FIRST_NAME

	INSERT INTO #DataToExport (Line)
		SELECT	'EXM_EMPLOYEE_ID'			
				+ ',EMPLOYEE_ID'
				+ ',LAST_NAME'
				+ ',FIRST_NAME'
				+ ',BIRTH_DATE'
				+ ',GENDER'
				+ ',BL_LEFT_TEST_TIME'
				+ ',LEFT_500HZ'
				+ ',LEFT_1KHZ'
				+ ',LEFT_2KHZ'
				+ ',LEFT_3KHZ'
				+ ',LEFT_4KHZ'
				+ ',LEFT_6KHZ'
				+ ',LEFT_8KHZ'
				+ ',BL_RIGHT_TEST_TIME'
				+ ',RIGHT_500HZ'
				+ ',RIGHT_1KHZ'
				+ ',RIGHT_2KHZ'
				+ ',RIGHT_3KHZ'
				+ ',RIGHT_4KHZ'
				+ ',RIGHT_6KHZ'
				+ ',RIGHT_8KHZ'
		UNION ALL
		SELECT	COALESCE(EXM_EMPLOYEE_ID, '') + ','
				+ COALESCE(EMPLOYEE_ID, '') + ','
				+ COALESCE(LAST_NAME, '') + ','
				+ COALESCE(FIRST_NAME, '') + ','
				+ COALESCE(CONVERT(VARCHAR(10), BIRTH_DATE, 101), '') + ','
				+ COALESCE(GENDER, '') + ','
				+ COALESCE(CONVERT(VARCHAR(20), BL_LEFT_TEST_TIME, 20), '') + ','
				+ COALESCE(LEFT_500HZ, '') + ','
				+ COALESCE(LEFT_1KHZ, '') + ','
				+ COALESCE(LEFT_2KHZ, '') + ','
				+ COALESCE(LEFT_3KHZ, '') + ','
				+ COALESCE(LEFT_4KHZ, '') + ','
				+ COALESCE(LEFT_6KHZ, '') + ','
				+ COALESCE(LEFT_8KHZ, '') + ','
				+ COALESCE(CONVERT(VARCHAR(20), BL_RIGHT_TEST_TIME, 20), '') + ','
				+ COALESCE(RIGHT_500HZ, '') + ','
				+ COALESCE(RIGHT_1KHZ, '') + ','
				+ COALESCE(RIGHT_2KHZ, '') + ','
				+ COALESCE(RIGHT_3KHZ, '') + ','
				+ COALESCE(RIGHT_4KHZ, '') + ','
				+ COALESCE(RIGHT_6KHZ, '') + ','
				+ COALESCE(RIGHT_8KHZ, '')
		FROM #TBL_TEMP

		--SELECT * FROM #DataToExport
	
		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		SET @Path = '\\Mercator\cdf\OutGoing\UnionPacific\BaseLine'	
		SET @FileName = (	SELECT	'UP_Baselines_' 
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
										+ '.csv')

		SET @PathAndFilename = @Path + '\' + @Filename
	
		--SELECT @PathAndFilename

		--=========================================================================================================================================================================
		-- Export file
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
GO