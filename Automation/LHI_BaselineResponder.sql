
IF EXISTS (SELECT  * FROM tempdb.dbo.sysobjects O	WHERE O.xtype IN ('U')  AND O.id = object_id(N'tempdb..##TBL_TEMP'))
DROP TABLE ##TBL_TEMP;

CREATE TABLE ##TBL_TEMP
(
	  ORG2_ID       VARCHAR(12)
	, EMPLOYEE_ID	VARCHAR(25)
	, SECOND_ID     VARCHAR(25)
	, LAST_NAME		VARCHAR(30)
	, BIRTH_DATE    DATETIME 
	, COMMENTS		VARCHAR(128)
)


insert into ##TBL_TEMP (ORG2_ID, SECOND_ID, LAST_NAME, BIRTH_DATE)
SELECT '100500', SECOND_ID, LAST_NAME, BIRTH_DATE
FROM [framauro\delta].datapipe_prod.dbo.EXM_LHI_Baseline_Requests

--select * from ##TBL_TEMP 

	--DECLARE @Path				VARCHAR(100)
	--DECLARE @Filename			VARCHAR(100)
	--DECLARE @PathAndFilename	VARCHAR(355)

	IF OBJECT_ID('tempdb..#TBL_BASELINES') IS NOT NULL
	DROP TABLE #TBL_BASELINES

	CREATE TABLE #TBL_BASELINES
	(
		EMPLOYEE_ID	VARCHAR(25)
		, EID		VARCHAR(25)
		, L_TEST_DATETIME	DATETIME
		, Left_10dB_Baseline	VARCHAR(10)
		, LL_500	VARCHAR(3)
		, LL_1K		VARCHAR(3)
		, LL_2K		VARCHAR(3)
		, LL_3K		VARCHAR(3)
		, LL_4K		VARCHAR(3)
		, LL_6K		VARCHAR(3)
		, LL_8K		VARCHAR(3)
		, LR_500	VARCHAR(3)
		, LR_1K		VARCHAR(3)
		, LR_2K		VARCHAR(3)
		, LR_3K		VARCHAR(3)
		, LR_4K		VARCHAR(3)
		, LR_6K		VARCHAR(3)
		, LR_8K		VARCHAR(3)
		, LR_1Kz	VARCHAR(3)
		, R_TEST_DATETIME	DATETIME
		, Right_10dB_Baseline	VARCHAR(10)
		, RL_500	VARCHAR(3)
		, RL_1K		VARCHAR(3)
		, RL_2K		VARCHAR(3)
		, RL_3K		VARCHAR(3)
		, RL_4K		VARCHAR(3)
		, RL_6K		VARCHAR(3)
		, RL_8K		VARCHAR(3)
		, RR_500	VARCHAR(3)
		, RR_1K		VARCHAR(3)
		, RR_2K		VARCHAR(3)
		, RR_3K		VARCHAR(3)
		, RR_4K		VARCHAR(3)
		, RR_6K		VARCHAR(3)
		, RR_8K		VARCHAR(3)
		, RR_1Kz	VARCHAR(3)
	)

	IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
		DROP TABLE #TBL_FINAL

	CREATE TABLE #TBL_FINAL
	(
		EMPLOYEE_ID	VARCHAR(25)
		, EID		VARCHAR(25)
		, TEST_DATE	DATETIME
		, L_500		VARCHAR(3)	
		, L_1K		VARCHAR(3)
		, L_2K		VARCHAR(3)
		, L_3K		VARCHAR(3)
		, L_4K		VARCHAR(3)
		, L_6K		VARCHAR(3)
		, L_8K		VARCHAR(3)
		, R_500		VARCHAR(3)
		, R_1K		VARCHAR(3)
		, R_2K		VARCHAR(3)
		, R_3K		VARCHAR(3)
		, R_4K		VARCHAR(3)
		, R_6K		VARCHAR(3)
		, R_8K		VARCHAR(3)
		, R1Kz		VARCHAR(3)
		, Baseline_10DB	VARCHAR(10)
		, Comments	VARCHAR(128)
	)

	IF OBJECT_ID('tempdb..#DataToExport') IS NOT NULL
		DROP TABLE #DataToExport

		CREATE TABLE #DataToExport
		(
			Sort	INT IDENTITY
			, Line	VARCHAR(MAX)
		)

	-- ============================================================================================================
	-- Error Checking
	-- Duplicate records in Personnel for that second_id

	--	0	=   Unchanged Record
	--	1	=   UPDATED Record
	--	2	=	Duplicate SecondID in PERSONNEL table
	--	4	=	Name or DOB mismatch for EID
	--	32  =	Multiple Records
	--	64	=   Bad date of birth
	-- ============================================================================================================

	PRINT '2 = Duplicate SECOND_ID in Personnel table: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET COMMENTS = 'Multiple employee matches for EID ' + T.SECOND_ID
	FROM ##TBL_TEMP T
		INNER JOIN
			(
				SELECT	ORG2_ID
						, SECOND_ID
				FROM dbo.PERSONNEL
				WHERE SECOND_ID IS NOT NULL
				GROUP BY ORG2_ID
						, SECOND_ID
				HAVING COUNT(*) > 1
			) DUP ON DUP.ORG2_ID = T.ORG2_ID
				AND RIGHT(REPLICATE('0', 10) + DUP.SECOND_ID, 8) = RIGHT(REPLICATE('0', 10) + T.SECOND_ID, 8)

	PRINT '4 = Name or DOB mismatch for EID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET COMMENTS = 'Name or DOB mismatch for EID ' + T.SECOND_ID
	FROM ##TBL_TEMP T
		LEFT OUTER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND RIGHT(REPLICATE('0', 10) + P.SECOND_ID, 8) = RIGHT(REPLICATE('0', 10) + T.SECOND_ID, 8)
								AND P.LAST_NAME = T.LAST_NAME
								AND P.BIRTH_DATE = T.BIRTH_DATE
	WHERE P.SECOND_ID IS NULL

	PRINT 'Update EMPLOYEE_ID: ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.EMPLOYEE_ID = P.EMPLOYEE_ID
	FROM ##TBL_TEMP T
		INNER JOIN dbo.PERSONNEL P ON P.ORG2_ID = T.ORG2_ID
								AND RIGHT(REPLICATE('0', 10) + P.SECOND_ID, 8) = RIGHT(REPLICATE('0', 10) + T.SECOND_ID, 8)
	WHERE COMMENTS IS NULL

	--SELECT * FROM ##TBL_TEMP
	-- ============================================================================================================
	INSERT INTO #TBL_BASELINES
		SELECT	T.EMPLOYEE_ID
				, RIGHT(T.SECOND_ID, 7)	AS EID
				, L.L_TEST_DATETIME
				, L.Left_10dB_Baseline
				, L.LL_500
				, L.LL_1K
				, L.LL_2K
				, L.LL_3K
				, L.LL_4K
				, L.LL_6K
				, L.LL_8K
				, L.LR_500
				, L.LR_1K
				, L.LR_2K
				, L.LR_3K
				, L.LR_4K
				, L.LR_6K
				, L.LR_8K
				, L.LR_1Kz
				, R.R_TEST_DATETIME
				, R.Right_10dB_Baseline
				, R.RL_500
				, R.RL_1K
				, R.RL_2K
				, R.RL_3K
				, R.RL_4K
				, R.RL_6K
				, R.RL_8K
				, R.RR_500
				, R.RR_1K
				, R.RR_2K
				, R.RR_3K
				, R.RR_4K
				, R.RR_6K
				, R.RR_8K
				, R.RR_1Kz
		FROM ##TBL_TEMP T
			INNER JOIN
				(
					SELECT	HL.EMPLOYEE_ID
							, HL.TEST_DATE + HL.TEST_TIME AS L_TEST_DATETIME
							, COALESCE(EHL.Left_10dB_Baseline_Age_Corr, EHL.Left_10dB_Baseline) AS Left_10dB_Baseline
							, HL.LEFT_500HZ		AS LL_500
							, HL.LEFT_1KHZ		AS LL_1K
							, HL.LEFT_2KHZ		AS LL_2K
							, HL.LEFT_3KHZ		AS LL_3K
							, HL.LEFT_4KHZ		AS LL_4K
							, HL.LEFT_6KHZ		AS LL_6K
							, HL.LEFT_8KHZ		AS LL_8K
							, HL.RIGHT_500HZ	AS LR_500
							, HL.RIGHT_1KHZ		AS LR_1K
							, HL.RIGHT_2KHZ		AS LR_2K
							, HL.RIGHT_3KHZ		AS LR_3K
							, HL.RIGHT_4KHZ		AS LR_4K
							, HL.RIGHT_6KHZ		AS LR_6K
							, HL.RIGHT_8KHZ		AS LR_8K
							, HL.RIGHT_1KHZRT	AS LR_1Kz
					FROM dbo.HEARING HL 
						INNER JOIN dbo.EXM_Hearing EHL ON EHL.EMPLOYEE_ID = HL.EMPLOYEE_ID
													AND EHL.TEST_DATE = HL.TEST_DATE
													AND EHL.TEST_TIME = HL.TEST_TIME
						INNER JOIN 
							(
								SELECT	EMPLOYEE_ID
										, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
								FROM dbo.EXM_Hearing
								WHERE ((Left_10dB_Baseline_Age_Corr IN ('B', 'RB') AND Age_Correction_Applied <> 0)
										OR (Left_10dB_Baseline IN ('B', 'RB') AND Age_Correction_Applied = 0))
								GROUP BY EMPLOYEE_ID
							) ML ON ML.EMPLOYEE_ID = HL.EMPLOYEE_ID
								AND ML.MAX_TEST_DATETIME = HL.TEST_DATE + HL.TEST_TIME
				) L	ON L.EMPLOYEE_ID = T.EMPLOYEE_ID
			INNER JOIN
				(
					SELECT	HR.EMPLOYEE_ID
							, HR.TEST_DATE + HR.TEST_TIME AS R_TEST_DATETIME
							, COALESCE(EHR.Right_10dB_Baseline_Age_Corr, EHR.Right_10dB_Baseline) AS Right_10dB_Baseline
							, HR.LEFT_500HZ		AS RL_500
							, HR.LEFT_1KHZ		AS RL_1K
							, HR.LEFT_2KHZ		AS RL_2K
							, HR.LEFT_3KHZ		AS RL_3K
							, HR.LEFT_4KHZ		AS RL_4K
							, HR.LEFT_6KHZ		AS RL_6K
							, HR.LEFT_8KHZ		AS RL_8K
							, HR.RIGHT_500HZ	AS RR_500
							, HR.RIGHT_1KHZ		AS RR_1K
							, HR.RIGHT_2KHZ		AS RR_2K
							, HR.RIGHT_3KHZ		AS RR_3K
							, HR.RIGHT_4KHZ		AS RR_4K
							, HR.RIGHT_6KHZ		AS RR_6K
							, HR.RIGHT_8KHZ		AS RR_8K
							, HR.RIGHT_1KHZRT	AS RR_1Kz
					FROM dbo.HEARING HR
						INNER JOIN dbo.EXM_Hearing EHR ON EHR.EMPLOYEE_ID = HR.EMPLOYEE_ID
													AND EHR.TEST_DATE = HR.TEST_DATE
													AND EHR.TEST_TIME = HR.TEST_TIME
						INNER JOIN 
							(
								SELECT	EMPLOYEE_ID
										, MAX(TEST_DATE + TEST_TIME) AS MAX_TEST_DATETIME
								FROM dbo.EXM_Hearing
								WHERE ((Right_10dB_Baseline_Age_Corr IN ('B', 'RB') AND Age_Correction_Applied <> 0)
										OR (Right_10dB_Baseline IN ('B', 'RB') AND Age_Correction_Applied = 0))
								GROUP BY EMPLOYEE_ID
							) MR ON MR.EMPLOYEE_ID = HR.EMPLOYEE_ID
								AND MR.MAX_TEST_DATETIME = HR.TEST_DATE + HR.TEST_TIME
				) R	ON R.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.COMMENTS IS NULL

	--SELECT * FROM #TBL_TEMP

	INSERT INTO #TBL_FINAL (EMPLOYEE_ID, EID, TEST_DATE, L_500, L_1K, L_2K, L_3K, L_4K, L_6K, L_8K, R_500, R_1K, R_2K, R_3K, R_4K, R_6K, R_8K, R1Kz, Baseline_10DB, Comments)
		SELECT	T.EMPLOYEE_ID
				, T.SECOND_ID AS EID			
				, T1.TEST_DATE
				, T1.L_500, T1.L_1K, T1.L_2K, T1.L_3K, T1.L_4K, T1.L_6K, T1.L_8K		
				, T1.R_500, T1.R_1K, T1.R_2K, T1.R_3K, T1.R_4K, T1.R_6K, T1.R_8K, T1.R1Kz
				, T1.Baseline_10DB
				, T.Comments	
		FROM ##TBL_TEMP T
			INNER JOIN 
				(
					SELECT	EMPLOYEE_ID
							, L_TEST_DATETIME AS TEST_DATE
							, LL_500 AS L_500, LL_1K AS L_1K, LL_2K AS L_2K, LL_3K AS L_3K, LL_4K AS L_4K, LL_6K AS L_6K, LL_8K AS L_8K
							, LR_500 AS R_500, LR_1K AS R_1K, LR_2K AS R_2K, LR_3K AS R_3K, LR_4K AS R_4K, LR_6K AS R_6K, LR_8K AS R_8K, LR_1Kz AS R1Kz
							, CASE WHEN Left_10dB_Baseline IN ('B', 'RB') THEN 'Left' END AS Baseline_10DB
					FROM #TBL_BASELINES

					UNION ALL
					SELECT	EMPLOYEE_ID
							, R_TEST_DATETIME
							, RL_500 AS L_500, RL_1K AS L_1K, RL_2K AS L_2K, RL_3K AS L_3K, RL_4K AS L_4K, RL_6K AS L_61K, RL_8K AS L_8K
							, RR_500 AS R_500, RR_1K AS R_1K, RR_2K AS R_2K, RR_3K AS R_3K, RR_4K AS R_4K, RR_6K AS R_6K, RR_8K AS R_8K, RR_1Kz AS R1Kz
							, CASE WHEN Right_10dB_Baseline IN ('B', 'RB') THEN 'Right' END AS Baseline_10DB
					FROM #TBL_BASELINES
				) T1 ON T1.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.EMPLOYEE_ID IN (	SELECT EMPLOYEE_ID
								FROM #TBL_BASELINES
								WHERE L_TEST_DATETIME <> R_TEST_DATETIME)
		ORDER BY T.SECOND_ID

	INSERT INTO #TBL_FINAL (EMPLOYEE_ID, EID, TEST_DATE, L_500, L_1K, L_2K, L_3K, L_4K, L_6K, L_8K, R_500, R_1K, R_2K, R_3K, R_4K, R_6K, R_8K, R1Kz, Baseline_10DB, Comments)
		SELECT	T.EMPLOYEE_ID
				, T.SECOND_ID AS EID			
				, T1.L_TEST_DATETIME
				, T1.LL_500, T1.LL_1K, T1.LL_2K, T1.LL_3K, T1.LL_4K, T1.LL_6K, T1.LL_8K
				, T1.LR_500, T1.LR_1K, T1.LR_2K, T1.LR_3K, T1.LR_4K, T1.LR_6K, T1.LR_8K, T1.LR_1Kz
				, 'Both' AS Baseline_10DB
				, T.Comments	
		FROM ##TBL_TEMP T
			INNER JOIN #TBL_BASELINES T1 ON T1.EMPLOYEE_ID = T.EMPLOYEE_ID
		WHERE T.EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID	FROM #TBL_FINAL)
		ORDER BY T.SECOND_ID

	--SELECT * FROM #TBL_FINAL

	-- ============================================================================================================
	-- Create file
	-- ============================================================================================================
	INSERT INTO #DataToExport (Line)
		SELECT	'EID' + CHAR(9)
				+ 'TEST_DATE' + CHAR(9)
				+ 'L_500' + CHAR(9)
				+ 'L_1K' + CHAR(9)		
				+ 'L_2K' + CHAR(9)		
				+ 'L_3K' + CHAR(9)		
				+ 'L_4K' + CHAR(9)		
				+ 'L_6K' + CHAR(9)		
				+ 'L_8K' + CHAR(9)		
				+ 'R_500' + CHAR(9)	
				+ 'R_1K' + CHAR(9)
				+ 'R_2K' + CHAR(9)		
				+ 'R_3K' + CHAR(9)		
				+ 'R_4K' + CHAR(9)		
				+ 'R_6K' + CHAR(9)		
				+ 'R_8K' + CHAR(9)
				+ 'R1Kz' + CHAR(9)
				+ 'Baseline_10DB' + CHAR(9)
				+ 'Comments'
		UNION ALL
		SELECT	COALESCE(EID, '') + CHAR(9)
				+ COALESCE(CONVERT(VARCHAR(25), TEST_DATE, 120), '') + CHAR(9)
				+ COALESCE(L_500, '') + CHAR(9)
				+ COALESCE(L_1K, '') + CHAR(9)		
				+ COALESCE(L_2K, '') + CHAR(9)		
				+ COALESCE(L_3K, '') + CHAR(9)		
				+ COALESCE(L_4K, '') + CHAR(9)		
				+ COALESCE(L_6K, '') + CHAR(9)		
				+ COALESCE(L_8K, '') + CHAR(9)		
				+ COALESCE(R_500, '') + CHAR(9)
				+ COALESCE(R_1K, '') + CHAR(9)
				+ COALESCE(R_2K, '') + CHAR(9)
				+ COALESCE(R_3K, '') + CHAR(9)
				+ COALESCE(R_4K, '') + CHAR(9)
				+ COALESCE(R_6K, '') + CHAR(9)
				+ COALESCE(R_8K, '') + CHAR(9)
				+ COALESCE(R1Kz, '') + CHAR(9)
				+ COALESCE(Baseline_10DB, '') + CHAR(9)
				+ ''
		FROM #TBL_FINAL

--	 SELECT * FROM #DataToExport

		--=========================================================================================================================================================================
		-- Create @Path + '\' + @FileName = @PathAndFilename
		--=========================================================================================================================================================================
		DECLARE @Path				VARCHAR(100)
		DECLARE @Filename			VARCHAR(100)
		DECLARE @PathAndFilename	VARCHAR(355)

		SET @Path = '\\mercator\CDF\OutGoing\LHI\BaselineResponder'
		SET @FileName = (	SELECT	'baselineresponse_' 
									+ CONVERT(varchar(4), DATEPART(YEAR, GETDATE()))
										+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MONTH, GETDATE())), 2)
										+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(DAY, GETDATE())), 2)
										+ '_'
										+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(HOUR, GETDATE())), 2)
										+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(MINUTE, GETDATE())), 2)
										+ RIGHT('00' + CONVERT(VARCHAR(2), DATEPART(SECOND, GETDATE())), 2)
										+ '.txt')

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
--END
--GO
