
	DECLARE @VAR_CLIENTID	VARCHAR(12)
	DECLARE @VAR_START		DATETIME
	DECLARE @VAR_STOP		DATETIME
	DECLARE @ReportName		VARCHAR(50)

	SET @VAR_CLIENTID	= '104320'
	SET @VAR_START		= DATEADD(YEAR, DATEDIFF(YEAR, 0, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), 0)
	SET @VAR_STOP		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	-- For creating @Path + '\' + @FileName = @PathAndFilename
	DECLARE @ControlID			INT			; SET @ControlID = 12
	DECLARE @DestinationID		INT			
	DECLARE @Path				VARCHAR(100)
	DECLARE @Filename			VARCHAR(100)
	DECLARE @PathAndFilename	VARCHAR(355)

	-- For Export file
	DECLARE @fso		INT
	DECLARE @hr			INT
	DECLARE @ts			INT
	DECLARE @IOMode		INT				;SET @IOMode = 2 
	DECLARE @src		VARCHAR(255)
	DECLARE @desc		VARCHAR(255)
	DECLARE @DataLine	VARCHAR(MAX)

	SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = (SELECT Destination_ID
																	FROM dbo.EXMCDF_Control
																	WHERE ID = @ControlID))
	--======================================================================================================================================================================================================
	--  AU0060 Audio Review Summary
	----======================================================================================================================================================================================================
	SET @ReportName = 'AUDIO_REVIEW_SUMMARY'
	
	IF OBJECT_ID('tempdb..#TBL_AU0060_FINAL') IS NOT NULL
		DROP TABLE #TBL_AU0060_FINAL

	CREATE TABLE #TBL_AU0060_FINAL
	(
		EXM_EMPLOYEE_ID		VARCHAR (25)
		, CO_EMPLOYEE_ID	VARCHAR (25)
		, LNF_NAME			VARCHAR (250)
		, ORG2_ID			VARCHAR(12)
		, ORG9_ID			VARCHAR(12)
		, EVENT_ID			VARCHAR(20)
		, TEST_DATETIME		DATETIME
		, STS_TAG			VARCHAR(20)
		, REC_TAG			VARCHAR(20)
		, OTO_TAG			VARCHAR(20)
		, MED_TAG			VARCHAR(20)
		, ASYM_TAG			VARCHAR(20)
		, RETEST_TAG		VARCHAR(20)
		, AREF_TAG			VARCHAR(20)
		, HIGH_TAG			VARCHAR(20)
		, OTHER_FINAL		VARCHAR(MAX)
	)

	IF OBJECT_ID('tempdb..#TBL_TEMP') IS NOT NULL
		DROP TABLE #TBL_TEMP

	CREATE TABLE #TBL_TEMP
	(
		EMPLOYEE_ID			VARCHAR (25)
		, LNF_NAME			VARCHAR (250)
		, USE_ID			VARCHAR(10)
		, USE_ID_VALUE		VARCHAR(25) 
		, ORG2_ID			VARCHAR(12)
		, ORG9_ID			VARCHAR(12) 
		, BATCH_ID			VARCHAR(20)
		, EVENT_ID			VARCHAR(20) 
		, TEST_DATE			DATETIME 
		, TEST_DATETIME		DATETIME 
		, Type_ID			INT 
		, EARS_AFFECTED		VARCHAR(5)
		, Review_Type_Name	VARCHAR (MAX)
		, MED_TAG			VARCHAR(20)
		, ASYM_TAG			VARCHAR(20)
		, RETEST_TAG		VARCHAR(20)
		, AREF_TAG			VARCHAR(20)
		, HIGH_TAG			VARCHAR(20)
	)

	IF OBJECT_ID('tempdb..#TBL_STS') IS NOT NULL
		DROP TABLE #TBL_STS

	CREATE TABLE #TBL_STS
	(
		EMPLOYEE_ID		VARCHAR(25)
		, TEST_DATETIME	DATETIME
		, Type_ID		INT
		, STS_TAG		VARCHAR(20)
	)

	IF OBJECT_ID('tempdb..#TBL_REC') IS NOT NULL
		DROP TABLE #TBL_REC

	CREATE TABLE #TBL_REC
	(
		EMPLOYEE_ID		VARCHAR(25)
		, TEST_DATETIME	DATETIME
		, Type_ID		INT
		, REC_TAG			VARCHAR(20)
	)

	IF OBJECT_ID('tempdb..#TBL_OTO') IS NOT NULL
		DROP TABLE #TBL_OTO

	CREATE TABLE #TBL_OTO
	(
		EMPLOYEE_ID		VARCHAR(25)
		, TEST_DATETIME	DATETIME
		, OTO_TAG		VARCHAR(20)
	)

	IF OBJECT_ID('tempdb..#TBL_OTHER') IS NOT NULL
		DROP TABLE #TBL_OTHER

	CREATE TABLE #TBL_OTHER
	(
		EMPLOYEE_ID		VARCHAR(25)
		, TEST_DATETIME	DATETIME
		, OTHER_TAG		VARCHAR(MAX)
	)

	IF OBJECT_ID('tempdb..#TBL_OTHER_FINAL') IS NOT NULL
		DROP TABLE #TBL_OTHER_FINAL

	CREATE TABLE #TBL_OTHER_FINAL
	(
		EMPLOYEE_ID		VARCHAR(25)
		, TEST_DATETIME	DATETIME
		, OTHER_FINAL	VARCHAR(MAX)
	)

	IF OBJECT_ID('tempdb..#DataToExport_AUDIO_REVIEW_SUMMARY') IS NOT NULL
			DROP TABLE #DataToExport_AUDIO_REVIEW_SUMMARY

	CREATE TABLE #DataToExport_AUDIO_REVIEW_SUMMARY
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_TEMP 
		SELECT	H.EMPLOYEE_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
				, COALESCE(O9.USE_ID, O2.USE_ID) AS USE_ID
				, CASE WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'EID' THEN SECOND_ID
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'GID' THEN SOCIAL_ID	
						WHEN COALESCE(O9.USE_ID, O2.USE_ID) = 'NONE' THEN ''
						ELSE H.EMPLOYEE_ID END AS USE_ID_VALUE
				, H.ORG2_ID
				, H.ORG9_ID
				, H.BATCH_ID
				, COALESCE(B.WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
				, H.TEST_DATE
				, H.TEST_DATE + ' ' + H.TEST_TIME AS TEST_DATETIME
				, MR.Type_ID
				, MR.Hearing_Ears_Affected
				, MRI.Review_Type_Name
				, CASE WHEN MR.Type_ID IN (1, 3, 46, 50) THEN
					CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END END AS MED_TAG
				, CASE WHEN MR.Type_ID IN (2, 4, 36) THEN
					CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END END AS ASYM_TAG
				, CASE WHEN MR.Type_ID IN (7, 15, 16, 30, 33) THEN
					CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END END AS RETEST_TAG
				, CASE WHEN MR.Type_ID IN (21, 27) THEN
					CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END END AS AREF_TAG
				, CASE WHEN MR.Type_ID IN (8, 18) THEN
					CASE WHEN MR.Hearing_Ears_Affected = 'LEFT' THEN 'Left'
						WHEN MR.Hearing_Ears_Affected = 'RIGHT' THEN 'Right'
						ELSE 'Both' END END AS HIGH_TAG

		FROM dbo.HEARING H
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
				INNER JOIN dbo.EXM_MedicalReviewIssues MR 
					INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRI ON MRI.Review_Type_ID = MR.Type_ID
					INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.EMPLOYEE_ID = MR.EMPLOYEE_ID 
																AND MR.TEST_DATE = MR.TEST_DATE 
																AND MRF.TEST_TIME = MR.TEST_TIME
																AND MRF.Review_Issue_ID = MR.Issue_ID
																AND MRF.Review_Action = 2
																AND MRF.Review_Status = 2
						ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
							AND MR.TEST_DATE = H.TEST_DATE 
							AND MR.TEST_TIME = H.TEST_TIME	
		WHERE H.ORG2_ID = @VAR_CLIENTID
			AND H.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP


	--SELECT * FROM #TBL_EVENTID order by LNF_NAME
	--SELECT * FROM #TBL_TEMP order by LNF_NAME

	INSERT INTO #TBL_STS
		SELECT 	T.EMPLOYEE_ID
				, T.TEST_DATETIME
				, T.Type_ID
				, CASE WHEN T.Type_ID IN (13, 20) THEN 
					CASE WHEN EARS_AFFECTED = 'LEFT' THEN 'Left'
						WHEN EARS_AFFECTED = 'RIGHT' THEN 'Right'
						ELSE 'Both' END
					WHEN T.Type_ID IN (38) THEN 'Conf' + '(' + 
						CASE WHEN EARS_AFFECTED = 'LEFT' THEN 'Left'
							WHEN EARS_AFFECTED = 'RIGHT' THEN 'Right'
							ELSE 'Both' END + ')'
					WHEN T.Type_ID IN (43) THEN 'Repeal' + '(' + 
						CASE WHEN EARS_AFFECTED = 'LEFT' THEN 'Left'
							WHEN EARS_AFFECTED = 'RIGHT' THEN 'Right'
							ELSE 'Both' END + ')' END AS STS_TAG
		FROM #TBL_TEMP T
			INNER JOIN
				(
					SELECT 	EMPLOYEE_ID
							, TEST_DATETIME
							, MIN(Type_ID) AS Type_ID
					FROM #TBL_TEMP
					WHERE Type_ID IN (13, 20, 38, 43)
					GROUP BY EMPLOYEE_ID
						, TEST_DATETIME
				) STS ON STS.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND STS.TEST_DATETIME = T.TEST_DATETIME
					AND STS.Type_ID = T.Type_ID

	INSERT INTO #TBL_REC
		SELECT 	T.EMPLOYEE_ID
				, T.TEST_DATETIME
				, T.Type_ID
 				, CASE WHEN T.Type_ID IN (12) THEN 
					CASE WHEN EARS_AFFECTED = 'LEFT' THEN 'Left'
						WHEN EARS_AFFECTED = 'RIGHT' THEN 'Right'
						ELSE 'Both' END
					WHEN T.Type_ID IN (37) THEN 'Conf' + '(' +
						CASE WHEN EARS_AFFECTED = 'LEFT' THEN 'Left'
						WHEN EARS_AFFECTED = 'RIGHT' THEN 'Right'
						ELSE 'Both' END + ')'
					WHEN T.Type_ID IN (42) THEN 'Repeal' + '(' + 
						CASE WHEN EARS_AFFECTED = 'LEFT' THEN 'Left'
						WHEN EARS_AFFECTED = 'RIGHT' THEN 'Right'
						ELSE 'Both' END + ')' END AS REC_TAG
		FROM #TBL_TEMP T
			INNER JOIN
				(
					SELECT 	EMPLOYEE_ID
						, TEST_DATETIME
						, MIN(Type_ID) AS Type_ID
					FROM #TBL_TEMP
					WHERE Type_ID IN (12, 37, 42)
					GROUP BY EMPLOYEE_ID
						, TEST_DATETIME
				) STS ON STS.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND STS.TEST_DATETIME = T.TEST_DATETIME
					AND STS.Type_ID = T.Type_ID	

	INSERT INTO #TBL_OTO 
		SELECT 	T.EMPLOYEE_ID
				, T.TEST_DATETIME
				, CASE WHEN T.Type_ID IN (9) THEN 'Problem' 
						WHEN T.Type_ID IN (10) THEN 'Blockage' 
						WHEN T.Type_ID IN (20) THEN 'Abnormal' 
						END + '(' + EARS_AFFECTED + ')' AS OTO_TAG
		FROM #TBL_TEMP T
			INNER JOIN 
				(
					SELECT 	EMPLOYEE_ID
							, TEST_DATETIME
							, MIN(Type_ID) AS Type_ID
					FROM #TBL_TEMP
					WHERE Type_ID IN (9, 10, 20)
					GROUP BY EMPLOYEE_ID
							, TEST_DATETIME
				) T1 ON T1.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND T1.TEST_DATETIME = T.TEST_DATETIME
					AND T1.Type_ID = T.Type_ID

	INSERT INTO #TBL_OTHER
		SELECT 	EMPLOYEE_ID
				, TEST_DATETIME
				, Review_Type_Name + ' (' + 					
					CASE WHEN EARS_AFFECTED = 'LEFT' THEN 'Left'
						WHEN EARS_AFFECTED = 'RIGHT' THEN 'Right'
						ELSE 'Both' END + ')' AS OTHER_TAG
		FROM #TBL_TEMP
		WHERE Type_ID IN (5, 6, 11, 14, 17, 19, 22, 23, 24, 25, 26, 28, 29, 31, 32, 34, 35, 39, 40, 41, 47, 48, 49, 51)

	-- ============================================
	-- Concatenating the Other issues into one field
	;WITH CTE (EMPLOYEE_ID, TEST_DATETIME, OTHER_FINAL, OTHERTAG, length)
		AS (
			SELECT	EMPLOYEE_ID
					, TEST_DATETIME
					, CONVERT(VARCHAR(MAX), '')
					, CONVERT(VARCHAR(MAX), '')
					, 0
			FROM #TBL_OTHER 
			GROUP BY EMPLOYEE_ID
					, TEST_DATETIME

			UNION ALL
			SELECT	P.EMPLOYEE_ID
					, P.TEST_DATETIME
					, CONVERT(VARCHAR(MAX), OTHER_FINAL +
							CASE WHEN length = 0 THEN '' END + OTHER_TAG)
					, CONVERT(VARCHAR(MAX), OTHER_TAG)
					, length + 1
			FROM CTE C
				INNER JOIN #TBL_OTHER P ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
										AND P.TEST_DATETIME = C.TEST_DATETIME
			WHERE P.OTHER_TAG > C.OTHERTAG 
			)
 
			INSERT INTO #TBL_OTHER_FINAL
			SELECT	EMPLOYEE_ID
					, TEST_DATETIME 
					, OTHER_FINAL
			FROM
			(
				SELECT	EMPLOYEE_ID
						, TEST_DATETIME 
						, OTHER_FINAL
						, RANK() OVER ( PARTITION BY EMPLOYEE_ID ORDER BY length DESC)
				FROM CTE
			) D ( EMPLOYEE_ID, TEST_DATETIME, OTHER_FINAL, RANK )
		 WHERE RANK = 1

	INSERT INTO #TBL_AU0060_FINAL
		SELECT	EMPLOYEE_ID AS EXM_EMPLOYEE_ID
				, USE_ID_VALUE AS CO_EMPLOYEE_ID
				, LNF_NAME
				, ORG2_ID
				, ORG9_ID
				, EVENT_ID
				, TEST_DATETIME
				, STS_TAG
				, REC_TAG
				, OTO_TAG
				, MED_TAG
				, ASYM_TAG
				, RETEST_TAG
				, AREF_TAG
				, HIGH_TAG
				, OTHER_FINAL
		FROM 
		(
			SELECT	DISTINCT T.EMPLOYEE_ID
					, USE_ID_VALUE
					, LNF_NAME
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, T.TEST_DATETIME
					, STS_TAG
					, CASE WHEN STS_TAG IS NOT NULL THEN 1 ELSE 0 END AS STS_TAG_CT
					, REC_TAG
					, CASE WHEN REC_TAG IS NOT NULL THEN 1 ELSE 0 END AS REC_TAG_CT
					, OTO_TAG
					, CASE WHEN OTO_TAG IS NOT NULL THEN 1 ELSE 0 END AS OTO_TAG_CT
					, MED_TAG
					, CASE WHEN MED_TAG IS NOT NULL THEN 1 ELSE 0 END AS MED_TAG_CT
					, ASYM_TAG
					, CASE WHEN ASYM_TAG IS NOT NULL THEN 1 ELSE 0 END AS ASYM_TAG_CT
					, RETEST_TAG
					, CASE WHEN RETEST_TAG IS NOT NULL THEN 1 ELSE 0 END AS RETEST_TAG_CT
					, AREF_TAG
					, CASE WHEN AREF_TAG IS NOT NULL THEN 1 ELSE 0 END AS AREF_TAG_CT
					, HIGH_TAG
					, CASE WHEN HIGH_TAG IS NOT NULL THEN 1 ELSE 0 END AS HIGH_TAG_CT
					, OTHER_FINAL
					, CASE WHEN OTHER_FINAL IS NOT NULL THEN 1 ELSE 0 END AS OTHER_FINAL_CT
			FROM #TBL_TEMP T
				LEFT OUTER JOIN #TBL_STS STS ON STS.EMPLOYEE_ID = T.EMPLOYEE_ID
											AND STS.TEST_DATETIME = T.TEST_DATETIME
				LEFT OUTER JOIN #TBL_REC REC ON REC.EMPLOYEE_ID = T.EMPLOYEE_ID
											AND REC.TEST_DATETIME = T.TEST_DATETIME
				LEFT OUTER JOIN #TBL_OTO OTO ON OTO.EMPLOYEE_ID = T.EMPLOYEE_ID
											AND OTO.TEST_DATETIME = T.TEST_DATETIME
				LEFT OUTER JOIN #TBL_OTHER_FINAL OTHER ON OTHER.EMPLOYEE_ID = T.EMPLOYEE_ID
														AND OTHER.TEST_DATETIME = T.TEST_DATETIME
		) T
		WHERE (STS_TAG_CT + REC_TAG_CT + OTO_TAG_CT + MED_TAG_CT + ASYM_TAG_CT + RETEST_TAG_CT + AREF_TAG_CT + HIGH_TAG_CT + OTHER_FINAL_CT) > 0
		ORDER BY LNF_NAME, TEST_DATETIME DESC

	--SELECT * FROM #TBL_AU0060_FINAL

	INSERT INTO #DataToExport_AUDIO_REVIEW_SUMMARY
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG2_ID'
				+ ',ORG9_ID'
				+ ',EVENT_ID'
				+ ',TEST_DATETIME'
				+ ',STS_TAG'
				+ ',REC_TAG'
				+ ',OTO_TAG'
				+ ',MED_TAG'
				+ ',ASYM_TAG'
				+ ',RETEST_TAG'
				+ ',AREF_TAG'
				+ ',HIGH_TAG'
				+ ',OTHER_FINAL' AS LINE
		UNION ALL
		SELECT	COALESCE('"' + EXM_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + CO_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','		
				+ COALESCE('"' + ORG2_ID + '"', '""') + ','		
				+ COALESCE('"' + ORG9_ID + '"', '""') + ','		
				+ COALESCE('"' + EVENT_ID + '"', '""') + ','	
				+ COALESCE('"' + CONVERT(VARCHAR(10), TEST_DATETIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TEST_DATETIME)) + '"', '""') + ','
				+ COALESCE('"' + STS_TAG + '"', '""') + ','
				+ COALESCE('"' + REC_TAG + '"', '""') + ','
				+ COALESCE('"' + OTO_TAG + '"', '""') + ','
				+ COALESCE('"' + MED_TAG + '"', '""') + ','
				+ COALESCE('"' + ASYM_TAG + '"', '""') + ','
				+ COALESCE('"' + RETEST_TAG + '"', '""') + ','
				+ COALESCE('"' + AREF_TAG + '"', '""') + ','
				+ COALESCE('"' + HIGH_TAG + '"', '""') + ','
				+ COALESCE('"' + OTHER_FINAL + '"', '""') AS LINE
		FROM #TBL_AU0060_FINAL

	--SELECT * FROM #DataToExport_AUDIO_REVIEW_SUMMARY
	--=========================================================================================================================================================================
	-- Create @Path + '\' + @FileName = @PathAndFilename
	--=========================================================================================================================================================================
		SET @FileName = (	SELECT	@ReportName + '_' 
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
		DECLARE Line_Cursor CURSOR FOR
			
		SELECT Line 
		FROM #DataToExport_AUDIO_REVIEW_SUMMARY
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
