USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[EXMCDF_CONTROL_12a]    Script Date: 3/28/2018 10:35:42 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 1/4/2017
-- Description:	Stored procedure to process SpectraEnergy Reports and send individual data files
-- ======================================================================================================================


CREATE PROC [dbo].[EXMCDF_CONTROL_12a] 
AS
BEGIN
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
	--  AU0140 Stats Summary
	--======================================================================================================================================================================================================
	SET @ReportName = 'STATS_SUMMARY'

	IF OBJECT_ID('tempdb..#TBL_AU0140_FINAL') IS NOT NULL
		DROP TABLE #TBL_AU0140_FINAL

	CREATE TABLE #TBL_AU0140_FINAL
	(
		EMPLOYEE_ID	VARCHAR (25)
		, ROWNO		INT
		, TEST_TYPE	VARCHAR(10)
		, TEST_DATE	DATETIME
		, TEST_TIME	DATETIME
	)

	IF OBJECT_ID('tempdb..#TBL_AU0140_STS_REC') IS NOT NULL
		DROP TABLE #TBL_AU0140_STS_REC

	CREATE TABLE #TBL_AU0140_STS_REC
	(	EMPLOYEE_ID			VARCHAR(25)
		, ROWNO				INT
		, TEST_DATE_TIME	DATETIME
		, TEST_TYPE			VARCHAR(11)
		, LEFT_STS_BEFORE	INT
		, RIGHT_STS_BEFORE	INT
		, LEFT_REC_BEFORE	INT
		, RIGHT_REC_BEFORE	INT
		, LEFT_STS_AFTER	INT
		, RIGHT_STS_AFTER	INT
		, LEFT_REC_AFTER	INT
		, RIGHT_REC_AFTER	INT
	)

	IF OBJECT_ID('tempdb..#TBL_OTO') IS NOT NULL
		DROP TABLE #TBL_OTO

	CREATE TABLE #TBL_OTO
	(
		EMPLOYEE_ID				VARCHAR(25)
		, TEST_DATE_TIME		DATETIME
		, LEFT_LOW_LOSS_TAG		VARCHAR(25)
		, RIGHT_LOW_LOSS_TAG	VARCHAR(25)
		, LEFT_LOW_LOSS_RATE	INT
		, RIGHT_LOW_LOSS_RATE	INT
		, LEFT_HIGH_LOSS_TAG	VARCHAR(25)
		, RIGHT_HIGH_LOSS_TAG	VARCHAR(25)
		, LEFT_HIGH_LOSS_RATE	INT
		, RIGHT_HIGH_LOSS_RATE	INT
		, LEFT_OSCOPE_RATE		INT
		, RIGHT_OSCOPE_RATE		INT
		, LEFT_OSCOPE_TRANS		VARCHAR(300)
		, RIGHT_OSCOPE_TRANS	VARCHAR(300)
	)

	IF OBJECT_ID('tempdb..#TMP_STATS_SUMMARY') IS NOT NULL
		DROP TABLE #TMP_STATS_SUMMARY

	CREATE TABLE #TMP_STATS_SUMMARY
	(
		EXM_EMPLOYEE_ID			VARCHAR(25)
		, CO_EMPLOYEE_ID		VARCHAR(25)
		, LNF_NAME				VARCHAR(200)
		, ORG9_NAME				VARCHAR(50)
		, TEST_TYPE				VARCHAR(10)
		, TEST_DATE_TIME		DATETIME
		, FINAL_OSCOPE_TRANS	VARCHAR(200)
		, FINAL_LOW_LOSS_TRANS	VARCHAR(200)
		, FINAL_HIGH_LOSS_TRANS	VARCHAR(200)
		, CONCAT_STSREC			VARCHAR(200)
		, CONCAT_STSREC_AFTER	VARCHAR(200)
		, TECHNICIAN			VARCHAR(200)
	)

	IF OBJECT_ID('tempdb..#DataToExport_STATS_SUMMARY') IS NOT NULL
			DROP TABLE #DataToExport_STATS_SUMMARY

	CREATE TABLE #DataToExport_STATS_SUMMARY
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_AU0140_FINAL 
		SELECT	EMPLOYEE_ID
				, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID ORDER BY EMPLOYEE_ID, TEST_DATE + TEST_TIME DESC) AS ROWNO
				, TEST_TYPE
				, TEST_DATE
				, TEST_TIME
		FROM dbo.HEARING
		WHERE ORG2_ID = @VAR_CLIENTID
			AND TEST_DATE BETWEEN @VAR_START AND @VAR_STOP

	--SELECT * FROM #TBL_AU0140_FINAL

	--======================================================================================================
	--  Get initial and final test STS_REC information
	INSERT INTO #TBL_AU0140_STS_REC
		SELECT	H.EMPLOYEE_ID
				, V.ROWNO
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
				, H.TEST_TYPE
				, CASE WHEN COALESCE(EX.Left_STS, 0) <> 0					THEN 1 ELSE 0 END AS LEFT_STS_BEFORE
				, CASE WHEN COALESCE(EX.Right_STS, 0) <> 0					THEN 1 ELSE 0 END AS RIGHT_STS_BEFORE
				, CASE WHEN COALESCE(EX.Left_PR, 0) <> 0					THEN 1 ELSE 0 END AS LEFT_REC_BEFORE
				, CASE WHEN COALESCE(EX.Right_PR, 0) <> 0					THEN 1 ELSE 0 END AS RIGHT_REC_BEFORE
				, CASE WHEN COALESCE(EX.Left_STS, 0) <> 0	AND V.ROWNO = 1	THEN 1 ELSE 0 END AS LEFT_STS_AFTER
				, CASE WHEN COALESCE(EX.Right_STS, 0) <> 0	AND V.ROWNO = 1	THEN 1 ELSE 0 END AS RIGHT_STS_AFTER
				, CASE WHEN COALESCE(EX.Left_PR, 0) <> 0	AND V.ROWNO = 1	THEN 1 ELSE 0 END AS LEFT_REC_AFTER
				, CASE WHEN COALESCE(EX.Right_PR, 0) <> 0	AND V.ROWNO = 1	THEN 1 ELSE 0 END AS RIGHT_REC_AFTER
		FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EX.TEST_DATE = H.TEST_DATE
												AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_AU0140_FINAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND V.TEST_DATE = H.TEST_DATE
											AND V.TEST_TIME = H.TEST_TIME
				INNER JOIN 
					(
						SELECT EMPLOYEE_ID
								, MAX(ROWNO) AS ROWNO
						FROM #TBL_AU0140_FINAL
						GROUP BY EMPLOYEE_ID
					) M ON M.EMPLOYEE_ID = V.EMPLOYEE_ID
						AND M.ROWNO = V.ROWNO

	INSERT INTO #TBL_AU0140_STS_REC
		SELECT	H.EMPLOYEE_ID
				, V.ROWNO
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
				, H.TEST_TYPE
				, NULL AS LEFT_STS_BEFORE
				, NULL AS RIGHT_STS_BEFORE
				, NULL AS LEFT_REC_BEFORE
				, NULL AS RIGHT_REC_BEFORE
				, CASE WHEN COALESCE(Left_STS, 0) <> 0 THEN 1 ELSE 0 END AS LEFT_STS_AFTER
				, CASE WHEN COALESCE(Right_STS, 0) <> 0 THEN 1 ELSE 0 END AS RIGHT_STS_AFTER
				, CASE WHEN COALESCE(Left_PR, 0) <> 0 THEN 1 ELSE 0 END AS LEFT_REC_AFTER
				, CASE WHEN COALESCE(Right_PR, 0) <> 0 THEN 1 ELSE 0 END AS RIGHT_REC_AFTER
		FROM	dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
															AND	EX.TEST_DATE = H.TEST_DATE
															AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_AU0140_FINAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND V.TEST_DATE = H.TEST_DATE
											AND V.TEST_TIME = H.TEST_TIME
				INNER JOIN 
					(
						SELECT EMPLOYEE_ID
								, MIN(ROWNO) AS ROWNO
						FROM #TBL_AU0140_FINAL
						WHERE TEST_TYPE <> 'X'
						GROUP BY EMPLOYEE_ID
					) M ON M.EMPLOYEE_ID = V.EMPLOYEE_ID
						AND M.ROWNO = V.ROWNO
				INNER JOIN #TBL_AU0140_STS_REC STS ON STS.EMPLOYEE_ID = V.EMPLOYEE_ID
												AND STS.ROWNO <> 1

	--SELECT * FROM #TBL_AU0140_STS_REC WHERE EMPLOYEE_ID = @VAR_INTERNALID

	INSERT INTO #TBL_OTO
		SELECT 	C.EMPLOYEE_ID
				, C.TEST_DATE_TIME
				, LEFT_LOW_LOSS_TAG
				, RIGHT_LOW_LOSS_TAG
				, CASE	WHEN LEFT_LOW_LOSS_TAG = 'SLIGHT'		THEN 10 
						WHEN LEFT_LOW_LOSS_TAG = 'MILD'			THEN 20 
						WHEN LEFT_LOW_LOSS_TAG = 'MODERATE'		THEN 30
						WHEN LEFT_LOW_LOSS_TAG = 'SEVERE'		THEN 40
						WHEN LEFT_LOW_LOSS_TAG = 'PROFOUND'		THEN 50 ELSE 0 END AS LEFT_HIGH_LOSS_RATE
				, CASE	WHEN RIGHT_LOW_LOSS_TAG = 'SLIGHT'		THEN 10 
						WHEN RIGHT_LOW_LOSS_TAG = 'MILD'		THEN 20 
						WHEN RIGHT_LOW_LOSS_TAG = 'MODERATE'	THEN 30
						WHEN RIGHT_LOW_LOSS_TAG = 'SEVERE'		THEN 40
						WHEN RIGHT_LOW_LOSS_TAG = 'PROFOUND'	THEN 50 ELSE 0 END AS RIGHT_HIGH_LOSS_RATE
				, LEFT_HIGH_LOSS_TAG
				, RIGHT_HIGH_LOSS_TAG
				, CASE	WHEN LEFT_HIGH_LOSS_TAG = 'SLIGHT'		THEN 10 
						WHEN LEFT_HIGH_LOSS_TAG = 'MILD'		THEN 20 
						WHEN LEFT_HIGH_LOSS_TAG = 'MODERATE'	THEN 30
						WHEN LEFT_HIGH_LOSS_TAG = 'SEVERE'		THEN 40
						WHEN LEFT_HIGH_LOSS_TAG = 'PROFOUND'	THEN 50 ELSE 0 END AS LEFT_HIGH_LOSS_RATE
				, CASE	WHEN RIGHT_HIGH_LOSS_TAG = 'SLIGHT'		THEN 10 
						WHEN RIGHT_HIGH_LOSS_TAG = 'MILD'		THEN 20 
						WHEN RIGHT_HIGH_LOSS_TAG = 'MODERATE'	THEN 30
						WHEN RIGHT_HIGH_LOSS_TAG = 'SEVERE'		THEN 40
						WHEN RIGHT_HIGH_LOSS_TAG = 'PROFOUND'	THEN 50 ELSE 0 END AS RIGHT_HIGH_LOSS_RATE
				, LEFT_OSCOPE_RATE
				, RIGHT_OSCOPE_RATE
				, LEFT_OSCOPE_TRANS
				, RIGHT_OSCOPE_TRANS
		FROM
		(
			-- Hearing Lost Rate Information
			SELECT	T.EMPLOYEE_ID
					, T.TEST_DATE_TIME
					, CASE	WHEN T.LEFT_LOW_LOSS < 27 AND (COALESCE(T.LEFT_500HZ, 0) >= 40 OR COALESCE(T.LEFT_1KHZ, 0) >= 40 OR COALESCE(T.LEFT_2KHZ, 0) >= 40 OR COALESCE(T.LEFT_3KHZ, 0) >= 40) THEN 'Slight'
							WHEN T.LEFT_LOW_LOSS < 27	THEN 'Normal'
							WHEN T.LEFT_LOW_LOSS < 41	THEN 'Mild'
							WHEN T.LEFT_LOW_LOSS < 71	THEN 'Moderate'
							WHEN T.LEFT_LOW_LOSS <= 90	THEN 'Severe' ELSE 'Profound'	END AS LEFT_LOW_LOSS_TAG
					, CASE	WHEN T.RIGHT_LOW_LOSS < 27 AND (COALESCE(T.RIGHT_500HZ, 0) >= 40 OR COALESCE(T.RIGHT_1KHZ, 0) >= 40 OR COALESCE(T.RIGHT_2KHZ, 0) >= 40 OR COALESCE(T.RIGHT_3KHZ, 0) >= 40) THEN 'Slight'
							WHEN T.RIGHT_LOW_LOSS < 27	THEN 'Normal'
							WHEN T.RIGHT_LOW_LOSS < 41	THEN 'Mild'
							WHEN T.RIGHT_LOW_LOSS < 71	THEN 'Moderate'
							WHEN T.RIGHT_LOW_LOSS <= 90	THEN 'Severe' ELSE 'Profound'	END AS RIGHT_LOW_LOSS_TAG

					, CASE	WHEN T.LEFT_HIGH_LOSS < 27 AND (COALESCE(T.LEFT_3KHZ, 0) >= 40 OR COALESCE(T.LEFT_4KHZ, 0) >= 40 OR COALESCE(T.LEFT_6KHZ, 0) >= 40) THEN 'Slight'
							WHEN T.LEFT_HIGH_LOSS < 27	THEN 'Normal'
							WHEN T.LEFT_HIGH_LOSS < 41	THEN 'Mild'
							WHEN T.LEFT_HIGH_LOSS < 71	THEN 'Moderate'
							WHEN T.LEFT_HIGH_LOSS <= 90	THEN 'Severe' ELSE 'Profound'	END AS LEFT_HIGH_LOSS_TAG
					, CASE	WHEN T.RIGHT_HIGH_LOSS < 27 AND (COALESCE(T.RIGHT_3KHZ, 0) >= 40 OR COALESCE(T.RIGHT_4KHZ, 0) >= 40 OR COALESCE(T.RIGHT_6KHZ, 0) >= 40) THEN 'Slight'
							WHEN T.RIGHT_HIGH_LOSS < 27	THEN 'Normal'
							WHEN T.RIGHT_HIGH_LOSS < 41 THEN 'Mild'
							WHEN T.RIGHT_HIGH_LOSS < 71 THEN 'Moderate'
							WHEN T.RIGHT_HIGH_LOSS <= 90 THEN 'Severe' ELSE 'Profound'	END AS RIGHT_HIGH_LOSS_TAG
					-- OSCOPE Information
					, T.LEFT_OSCOPE_RATE
					, T.RIGHT_OSCOPE_RATE
					, T.LEFT_OSCOPE_TRANS
					, T.RIGHT_OSCOPE_TRANS
			FROM
			(
				SELECT	H.EMPLOYEE_ID
						, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
						, H.LEFT_500HZ
						, H.LEFT_1KHZ
						, H.LEFT_2KHZ
						, H.LEFT_3KHZ
						, H.LEFT_4KHZ
						, H.LEFT_6KHZ
						, H.RIGHT_500HZ
						, H.RIGHT_1KHZ
						, H.RIGHT_2KHZ
						, H.RIGHT_3KHZ
						, H.RIGHT_4KHZ
						, H.RIGHT_6KHZ
						, (COALESCE(H.LEFT_500HZ, 0) + COALESCE(H.LEFT_1KHZ, 0) + COALESCE(H.LEFT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0))/4 AS LEFT_LOW_LOSS
						, (COALESCE(H.RIGHT_500HZ, 0) + COALESCE(H.RIGHT_1KHZ, 0) + COALESCE(H.RIGHT_2KHZ, 0) + COALESCE(H.LEFT_3KHZ, 0))/4 AS RIGHT_LOW_LOSS
						, (COALESCE(H.LEFT_3KHZ, 0) + COALESCE(H.LEFT_4KHZ, 0) + COALESCE(H.LEFT_6KHZ, 0))/3 AS LEFT_HIGH_LOSS
						, (COALESCE(H.RIGHT_3KHZ, 0) + COALESCE(H.RIGHT_4KHZ, 0) + COALESCE(H.RIGHT_6KHZ, 0))/3 AS RIGHT_HIGH_LOSS
						, LTL.TEXT1 AS LEFT_OSCOPE_TRANS
						, LTR.TEXT1 AS RIGHT_OSCOPE_TRANS
						, CASE WHEN H.LEFT_OSCOPE = 'P' THEN 10 ELSE CASE WHEN H.LEFT_OSCOPE = 'B' THEN 20 ELSE 0 END END AS LEFT_OSCOPE_RATE
						, CASE WHEN H.RIGHT_OSCOPE = 'P' THEN 10 ELSE CASE WHEN H.RIGHT_OSCOPE = 'B' THEN 20 ELSE 0 END END AS RIGHT_OSCOPE_RATE
				FROM	dbo.HEARING H
						INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
														AND	EX.TEST_DATE = H.TEST_DATE
														AND EX.TEST_TIME = H.TEST_TIME
						LEFT OUTER JOIN dbo.EXM_LanguageTranslations LTL ON LTL.TABLE_NAME = 'OTOSCOPE_RESULT'
																		AND LTL.KEY1 = H.LEFT_OSCOPE
																		AND LTL.LANGUAGE_ID = 'eng'
						LEFT OUTER JOIN dbo.EXM_LanguageTranslations LTR ON LTR.TABLE_NAME = 'OTOSCOPE_RESULT'
																		AND LTR.KEY1 = H.RIGHT_OSCOPE
																		AND LTR.LANGUAGE_ID = 'eng'
				WHERE	H.TEST_TYPE IN ('B','P','A','H','T','O', 'R', 'V')
			) T
		) C
			INNER JOIN								
			(
				SELECT	V.EMPLOYEE_ID
						, V.TEST_DATE + V.TEST_TIME AS TEST_DATE_TIME
				FROM #TBL_AU0140_FINAL V
				WHERE V.ROWNO = 1
			) M ON M.EMPLOYEE_ID = C.EMPLOYEE_ID
				AND M.TEST_DATE_TIME = C.TEST_DATE_TIME

	--SELECT * FROM #TBL_OTO

	--======================================================================================================
	--  Combine table information
	INSERT INTO #TMP_STATS_SUMMARY
		SELECT	DISTINCT CT.EMPLOYEE_ID
				, CT.EID
				, CT.LNF_NAME
				, CT.ORG9_NAME
				, CT.TEST_TYPE
				, CT.TEST_DATE_TIME
				, CASE WHEN LEFT_OSCOPE_RATE > RIGHT_OSCOPE_RATE THEN LEFT_OSCOPE_TRANS ELSE RIGHT_OSCOPE_TRANS END FINAL_OSCOPE_TRANS
				, CASE WHEN LEFT_LOW_LOSS_RATE > RIGHT_LOW_LOSS_RATE THEN LEFT_LOW_LOSS_TAG ELSE RIGHT_LOW_LOSS_TAG END AS FINAL_LOW_LOSS_TRANS
				, CASE WHEN LEFT_HIGH_LOSS_RATE > RIGHT_HIGH_LOSS_RATE THEN LEFT_HIGH_LOSS_TAG ELSE RIGHT_HIGH_LOSS_TAG END AS FINAL_HIGH_LOSS_TRANS
				, CASE WHEN CT.TEST_TYPE NOT IN ('V', 'R') THEN
					CASE WHEN COALESCE(LEFT_STS_BEFORE, Left_STS) > 0 AND COALESCE(RIGHT_STS_BEFORE, Right_STS) > 0 THEN 'B STS' 
					WHEN COALESCE(LEFT_STS_BEFORE, Left_STS) > 0 THEN 'L STS'
					WHEN COALESCE(RIGHT_STS_BEFORE, Right_STS) > 0 THEN 'R STS'
					ELSE '' END 
					+ ' ' 
					+ CASE WHEN REVIEW_ISSUES > 0 THEN '' ELSE
						CASE WHEN COALESCE(LEFT_REC_BEFORE, Left_PR) > 0 AND COALESCE(RIGHT_REC_BEFORE, Right_PR) > 0 THEN 'B REC' 
							WHEN COALESCE(LEFT_REC_BEFORE, Left_PR) > 0 THEN 'L REC'
							WHEN COALESCE(RIGHT_REC_BEFORE, Right_PR) > 0 THEN 'R REC'
							ELSE '' END	END END AS CONCAT_STSREC

				, CASE WHEN CT.TEST_TYPE IN ('V') THEN
					CASE WHEN COALESCE(LEFT_STS_AFTER, Left_STS) > 0 AND COALESCE(RIGHT_STS_AFTER, Right_STS) > 0 THEN 'Conf B STS' 
						WHEN COALESCE(LEFT_STS_AFTER, Left_STS) > 0 THEN 'Conf L STS'
						WHEN COALESCE(RIGHT_STS_AFTER, Right_STS) > 0 THEN 'Conf R STS'
						ELSE '' END
					ELSE
				CASE WHEN CT.TEST_TYPE IN ('R', 'O') THEN		
					CASE WHEN COALESCE(LEFT_STS_AFTER, Left_STS) > 0 AND COALESCE(RIGHT_STS_AFTER, Right_STS) > 0 THEN 'B STS' 
						WHEN COALESCE(LEFT_STS_AFTER, Left_STS) > 0 THEN 'L STS'
						WHEN COALESCE(RIGHT_STS_AFTER, Right_STS) > 0 THEN 'R STS'
						ELSE '' END END END
				 + ' ' 
				+ CASE WHEN REVIEW_ISSUES > 0 THEN '' ELSE
					CASE WHEN CT.TEST_TYPE IN ('V') THEN
						CASE WHEN COALESCE(LEFT_REC_AFTER, Left_PR) > 0 AND COALESCE(RIGHT_REC_AFTER, Right_PR) > 0 THEN 'Conf B REC' 
							WHEN COALESCE(LEFT_REC_AFTER, Left_PR) > 0 THEN 'Conf L REC'
							WHEN COALESCE(RIGHT_REC_AFTER, Right_PR) > 0 THEN 'Conf R REC'
							ELSE '' END
						ELSE
					CASE WHEN CT.TEST_TYPE IN ('R', 'O') THEN
						CASE WHEN COALESCE(LEFT_REC_AFTER, Left_PR) > 0 AND COALESCE(RIGHT_REC_AFTER, Right_PR) > 0 THEN 'B REC' 
							WHEN COALESCE(LEFT_REC_AFTER, Left_PR) > 0 THEN 'L REC'
							WHEN COALESCE(RIGHT_REC_AFTER, Right_PR) > 0 THEN 'R REC'
						ELSE '' END END END END AS CONCAT_STSREC_AFTER
				, TECHNICIAN
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, P.SECOND_ID AS EID
					, LAST_NAME + COALESCE(' ' + NICKNAME, '') + ', ' + FIRST_NAME AS LNF_NAME
					, H.TEST_TYPE
					, O9.ORG_NAME AS ORG9_NAME
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, EX.Left_STS
					, EX.Right_STS
					, EX.Left_PR
					, EX.Right_PR
					, H.T1	AS TECHNICIAN
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EX.TEST_DATE = H.TEST_DATE
												AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_AU0140_FINAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND V.TEST_DATE = H.TEST_DATE
											AND V.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		) CT
			LEFT OUTER JOIN
				(
					SELECT MRI.EMPLOYEE_ID
						, MRI.TEST_DATE + MRI.TEST_TIME AS MR_TEST_DATE_TIME
						, COUNT(ISSUE_ID) AS REVIEW_ISSUES 
					FROM EXM_MedicalReviewIssues MRI
						INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
					WHERE MRI.REVIEW_CATEGORY_ID = 15
						AND Type_ID IN (32, 34, 39, 47)
						AND REVIEW_ACTION = 2
					GROUP BY MRI.EMPLOYEE_ID
							, MRI.TEST_DATE + MRI.TEST_TIME
				) R ON R.EMPLOYEE_ID = CT.EMPLOYEE_ID
					AND R.MR_TEST_DATE_TIME = CT.TEST_DATE_TIME

			-- Combined STS and REC tests during and after
			LEFT OUTER JOIN #TBL_AU0140_STS_REC TF ON TF.EMPLOYEE_ID = CT.EMPLOYEE_ID
												AND TF.TEST_DATE_TIME = CT.TEST_DATE_TIME

			-- OTO Information
			LEFT OUTER JOIN #TBL_OTO RF ON RF.EMPLOYEE_ID = CT.EMPLOYEE_ID
									AND RF.TEST_DATE_TIME = CT.TEST_DATE_TIME
		ORDER BY LNF_NAME, TEST_DATE_TIME

	--=========================================================================================================================================================================
	-- Create temp table #DataToExport_STATS_SUMMARY with header for exporting to file
	--=========================================================================================================================================================================
	INSERT INTO #DataToExport_STATS_SUMMARY (Line)
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',TEST_TYPE'
				+ ',TEST_DATE_TIME'
				+ ',FINAL_OSCOPE_TRANS'	
				+ ',FINAL_LOW_LOSS_TRANS'
				+ ',FINAL_HIGH_LOSS_TRANS'
				+ ',CONCAT_STSREC'
				+ ',CONCAT_STSREC_AFTER'
				+ ',TECHNICIAN' AS LINE
		UNION ALL

		SELECT	COALESCE('"' + EXM_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + CO_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + TEST_TYPE + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TEST_DATE_TIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TEST_DATE_TIME)) + '"', '""') + ','
				+ COALESCE('"' + FINAL_OSCOPE_TRANS + '"', '""') + ','
				+ COALESCE('"' + FINAL_LOW_LOSS_TRANS + '"', '""') + ','
				+ COALESCE('"' + FINAL_HIGH_LOSS_TRANS + '"', '""') + ','
				+ COALESCE('"' + CONCAT_STSREC + '"', '""') + ','
				+ COALESCE('"' + CONCAT_STSREC_AFTER + '"', '""') + ','
				+ COALESCE('"' + TECHNICIAN + '"', '""') AS LINE
		FROM #TMP_STATS_SUMMARY

	--SELECT * FROM #DataToExport_STATS_SUMMARY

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
		FROM #DataToExport_STATS_SUMMARY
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


	--======================================================================================================================================================================================================
	--  AU0020 Shift Followup
	--======================================================================================================================================================================================================
	--DECLARE @ReportName	VARCHAR(50)
	SET @ReportName = 'SHIFT_FOLLOWUP'

	IF OBJECT_ID('tempdb..#TBL_INITIAL') IS NOT NULL
		DROP TABLE #TBL_INITIAL

	CREATE TABLE #TBL_INITIAL
	(
		MARKER			VARCHAR(5)
		, EMPLOYEE_ID	VARCHAR(25)
		, ORG2_ID		VARCHAR(12)
		, ORG9_ID		VARCHAR(12)
		, REG_AGENCY	VARCHAR(20)
		, TEST_DATE		DATETIME
		, INT_TEST_DT	DATETIME
		, INT_TEST_TYPE	VARCHAR(10)
		, INT_L_STS		BIT
		, INT_R_STS		BIT
		, INT_L_PR		BIT
		, INT_R_PR		BIT
		, INT_SOURCE	VARCHAR(20)
		, TWA			DEC(5, 1)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		BIT
	)

	IF OBJECT_ID('tempdb..#TBL_ANNUALS') IS NOT NULL
		DROP TABLE #TBL_ANNUALS

	CREATE TABLE #TBL_ANNUALS
	(
		EMPLOYEE_ID		VARCHAR(25)
		, ORG2_ID		VARCHAR(12)
		, ORG9_ID		VARCHAR(12)
		, REG_AGENCY	VARCHAR(20)
		, TEST_DATE		DATETIME
		, INT_TEST_DT	DATETIME
		, INT_TEST_TYPE	VARCHAR(10)
		, INT_L_STS		BIT
		, INT_R_STS		BIT
		, INT_L_PR		BIT
		, INT_R_PR		BIT
		, INT_SOURCE	VARCHAR(20)
		, TWA			DEC(5, 1)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		BIT
	)

	IF OBJECT_ID('tempdb..#TBL_VAL') IS NOT NULL
		DROP TABLE #TBL_VAL

	CREATE TABLE #TBL_VAL
	(
		EMPLOYEE_ID		VARCHAR(25)
		, REG_AGENCY	VARCHAR(20)
		, INT_TEST_DT	DATETIME
		, VT_TEST_DT	DATETIME  
		, VT_TEST_TYPE	VARCHAR(10)
		, VT_L_STS		BIT
		, VT_R_STS		BIT
		, VT_L_PR		BIT
		, VT_R_PR		BIT
		, VT_SOURCE		VARCHAR(20)
		, TWA			DEC(5, 1)
		, L_10dB		VARCHAR(10)
		, L_10dB_Age	VARCHAR(10)
		, L_25dB		VARCHAR(10)
		, L_25dB_Age	VARCHAR(10)
		, R_10dB		VARCHAR(10)
		, R_10dB_Age	VARCHAR(10)
		, R_25dB		VARCHAR(10)
		, R_25dB_Age	VARCHAR(10)
		, Age_Corr		BIT
	)

	IF OBJECT_ID('tempdb..#TBL_RETEST') IS NOT NULL
		DROP TABLE #TBL_RETEST

	CREATE TABLE #TBL_RETEST
	(
		EMPLOYEE_ID		VARCHAR(25)
		, INT_TEST_DT	DATETIME
		, RT_TEST_DT	DATETIME  
		, RT_TEST_TYPE	VARCHAR(10)
		, RT_L_STS		BIT
		, RT_R_STS		BIT
		, RT_L_PR		BIT
		, RT_R_PR		BIT
		, RT_SOURCE		VARCHAR(20)
		, TWA			DEC(5, 1)
	)

	IF OBJECT_ID('tempdb..#TBL_FINDINGS') IS NOT NULL
		DROP TABLE #TBL_FINDINGS

	CREATE TABLE #TBL_FINDINGS
	(
		EMPLOYEE_ID				VARCHAR(25)
		, INT_TEST_DT			DATETIME
		, MRI_TEST_DT			DATETIME
		, Type_ID				INT
		, Review_Name			VARCHAR(100)
		, Hearing_Ears_Affected	VARCHAR(5)
	)
	IF OBJECT_ID('tempdb..#TBL_REVIEWDATE') IS NOT NULL
		DROP TABLE #TBL_REVIEWDATE

	CREATE TABLE #TBL_REVIEWDATE
	(
		EMPLOYEE_ID			VARCHAR(25)
		, MAX_TEST_DT		DATETIME
		, Last_Review_Date	DATETIME
	)

	IF OBJECT_ID('tempdb..#TBL_RB_FLAG') IS NOT NULL
		DROP TABLE #TBL_RB_FLAG

	CREATE TABLE #TBL_RB_FLAG
	(
		EMPLOYEE_ID	VARCHAR(25)
		, RB_FLAG		INT
		, RB_FLAG_BOTH	INT
		, RB_FLAG_LEFT	INT
		, RB_FLAG_RIGHT	INT
	)

	IF OBJECT_ID('tempdb..#TMP_SHIFT_FOLLOWUP') IS NOT NULL
		DROP TABLE #TMP_SHIFT_FOLLOWUP

	CREATE TABLE #TMP_SHIFT_FOLLOWUP
	(
		EXM_EMPLOYEE_ID		VARCHAR(25)
		, CO_EMPLOYEE_ID	VARCHAR(25)
		, LNF_NAME			VARCHAR(200)
		, ORG9_NAME			VARCHAR(50)
		, TEST_DATE_TIME	DATETIME
		, VT_RESULT			VARCHAR(800)
		, RT_TEST_DT		VARCHAR(10)
		, RT_RESULT			VARCHAR(800)
		, QUEST_DATE		VARCHAR(10)
		, TWA				DEC(5, 1)
		, LAST_REVIEW_DATE	DATETIME
		, Status_Next_Steps	VARCHAR(800)
	)

	IF OBJECT_ID('tempdb..#DataToExport_SHIFT_FOLLOWUP') IS NOT NULL
			DROP TABLE #DataToExport_SHIFT_FOLLOWUP

	CREATE TABLE #DataToExport_SHIFT_FOLLOWUP
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	DECLARE @MAX_DATE DATETIME

	--=============================================================================================================================================================================================
	-- Get employee tests based on @VAR_START and @VAR_STOP dates
	INSERT INTO #TBL_INITIAL 
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, TWA
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME) AS ROWNO
					, H.ORG2_ID				
					, H.ORG9_ID				
					, COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') AS REG_AGENCY
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, COALESCE(EH.Left_STS, 0)	AS INT_L_STS		
					, COALESCE(EH.Right_STS, 0) AS INT_R_STS		
					, COALESCE(EH.Left_PR, 0)	AS INT_L_PR		
					, COALESCE(EH.Right_PR, 0)	AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, NOISE_EXPOSURE AS TWA
					, Left_10dB_Baseline
					, Left_10dB_Baseline_Age_Corr		
					, Left_25dB_Baseline
					, Left_25dB_Baseline_Age_Corr
					, Right_10dB_Baseline
					, Right_10dB_Baseline_Age_Corr
					, Right_25dB_Baseline
					, Right_25dB_Baseline_Age_Corr
					, Age_Correction_Applied
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
								AND B.Historical = 0
			INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = H.ORG2_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = @VAR_CLIENTID
			AND H.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP
			AND (((Left_STS = 1 OR Right_STS = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') <> 'MSHA')
				OR ((Left_PR = 1 OR Right_PR = 1) AND COALESCE(O9.REGULATORY_AGENCY, O2.REGULATORY_AGENCY, 'OSHA') = 'MSHA'))
			AND TEST_TYPE IN ('B','P','A','H','T','O','R')
		) T
		WHERE ROWNO = 1

	SET @MAX_DATE = (
		SELECT MAX(TEST_DATE)
		FROM	dbo.HEARING H
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
								AND B.Historical = 0
		WHERE H.ORG2_ID = @VAR_CLIENTID
			AND TEST_DATE BETWEEN @VAR_START AND @VAR_STOP)

	--SELECT @MAX_DATE

	--SELECT * FROM #TBL_INITIAL --WHERE employee_id = @VAR_INTERNALID

	--=============================================================================================================================================================================================
	-- If there are any TEST_TYPE = 'R' in the Initial Tests, delete any future tests within the date range where TEST_TYPE IN (B, P, A, H, T, O) that show NO STS
	DELETE 
	FROM #TBL_INITIAL
	WHERE EMPLOYEE_ID IN (
		SELECT	DISTINCT EMPLOYEE_ID
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND V.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_DATE + H.TEST_TIME > V.INT_TEST_DT AND H.TEST_DATE + H.TEST_TIME < @MAX_DATE
				AND H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND (Left_STS = 0 AND Right_STS = 0)
		) T
		WHERE ROWNO = 1)

 		--SELECT * FROM #TBL_INITIAL WHERE employee_id = '14736478'

	-- If any TEST_TYPE = 'R' in #TBL_INITIAL, then look backward to find the next annual test date to insert into #TBL_INITIAL.
	INSERT INTO #TBL_ANNUALS
		SELECT	EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, TWA
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.ORG2_ID				
					, H.ORG9_ID				
					, I.REG_AGENCY
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, Left_STS AS INT_L_STS		
					, Right_STS AS INT_R_STS		
					, Left_PR AS INT_L_PR		
					, Right_PR AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, NOISE_EXPOSURE AS TWA
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND I.INT_TEST_TYPE IN ('R')
			WHERE H.TEST_TYPE IN ('B','P','A','H','T','O')
				AND H.TEST_DATE + H.TEST_TIME < I.INT_TEST_DT
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_ANNUALS WHERE employee_id = '1061035'

	INSERT INTO #TBL_RETEST
		SELECT	I.EMPLOYEE_ID
				, A.INT_TEST_DT	
				, I.INT_TEST_DT		AS RT_TEST_DT
				, I.INT_TEST_TYPE	AS RT_TEST_TYPE
				, I.INT_L_STS		AS RT_L_STS
				, I.INT_R_STS		AS RT_R_STS
				, I.INT_L_PR		AS RT_L_PR
				, I.INT_R_PR		AS RT_R_PR
				, I.INT_SOURCE		AS RT_SOURCE
				, I.TWA
		FROM #TBL_INITIAL I
			INNER JOIN #TBL_ANNUALS A ON A.EMPLOYEE_ID = I.EMPLOYEE_ID
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = I.EMPLOYEE_ID
		WHERE I.INT_TEST_TYPE = 'R'
			AND YEAR(A.INT_TEST_DT) = YEAR(DATEADD(y, -1, @VAR_START))
			AND H.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP
			AND H.TEST_TYPE IN ('B','P','A','H','T','O')

	DELETE FROM #TBL_INITIAL WHERE INT_TEST_TYPE = 'R'

	INSERT INTO #TBL_INITIAL
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, TWA
				, L_10dB
				, L_10dB_Age
				, L_25dB
				, L_25dB_Age
				, R_10dB
				, R_10dB_Age
				, R_25dB
				, R_25dB_Age
				, Age_Corr
		FROM #TBL_ANNUALS

	--	Ticket 64392 
	--	If any TEST_TYPE = 'R' in #TBL_INITIAL, then look foreward to find the next annual test date to insert into #TBL_INITIAL.
	--	In the case there is another SHIFT in future testing within that date range 
	--	This may cause multiple line entries for the individual.
	INSERT INTO #TBL_INITIAL
		SELECT	NULL AS MARKER
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, REG_AGENCY
				, TEST_DATE
				, INT_TEST_DT
				, INT_TEST_TYPE
				, INT_L_STS
				, INT_R_STS
				, INT_L_PR
				, INT_R_PR
				, INT_SOURCE
				, TWA
				, Left_10dB_Baseline
				, Left_10dB_Baseline_Age_Corr
				, Left_25dB_Baseline
				, Left_25dB_Baseline_Age_Corr
				, Right_10dB_Baseline
				, Right_10dB_Baseline_Age_Corr
				, Right_25dB_Baseline
				, Right_25dB_Baseline_Age_Corr
				, Age_Correction_Applied
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.ORG2_ID				
					, H.ORG9_ID				
					, I.REG_AGENCY
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS INT_TEST_DT
					, H.TEST_TYPE AS INT_TEST_TYPE
					, Left_STS AS INT_L_STS		
					, Right_STS AS INT_R_STS		
					, Left_PR AS INT_L_PR		
					, Right_PR AS INT_R_PR		
					, B.Source_Type AS INT_SOURCE	
					, NOISE_EXPOSURE AS TWA
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr		
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EH	ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EH.TEST_DATE = H.TEST_DATE
												AND EH.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
										AND YEAR(I.INT_TEST_DT) = YEAR(DATEADD(y, -1, @VAR_START))
			WHERE H.TEST_DATE + H.TEST_TIME BETWEEN @VAR_START AND @VAR_STOP
				AND (Left_STS = 1 OR Right_STS = 1)
				AND TEST_TYPE IN ('B','P','A','H','T','O')
		) T
		WHERE ROWNO = 1

	-- Update record to show it already has a Retest associated with it and will not need to find one later
	UPDATE I
	SET MARKER = '*'
	FROM #TBL_INITIAL I
		INNER JOIN #TBL_RETEST R ON R.EMPLOYEE_ID = I.EMPLOYEE_ID
							AND R.INT_TEST_DT = I.INT_TEST_DT

	--SELECT * FROM #TBL_INITIAL WHERE EMPLOYEE_ID = @VAR_INTERNALID

	--=============================================================================================================================================================================================
	-- Get Validation test after the initial test
	-- Validation Test are only counted if within 24 hrs of the Initial Test
	INSERT INTO #TBL_VAL
		SELECT	EMPLOYEE_ID
				, REG_AGENCY
				, INT_TEST_DT
				, VT_TEST_DT
				, VT_TEST_TYPE
				, VT_L_STS
				, VT_R_STS
				, VT_L_PR
				, VT_R_PR
				, VT_SOURCE
				, TWA
				, L_10dB	
				, L_10dB_Age
				, L_25dB	
				, L_25dB_Age
				, R_10dB	
				, R_10dB_Age
				, R_25dB	
				, R_25dB_Age
				, Age_Corr	
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, I.REG_AGENCY
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT						AS INT_TEST_DT
					, H.TEST_DATE + H.TEST_TIME			AS VT_TEST_DT
					, H.TEST_TYPE						AS VT_TEST_TYPE
					, EXM.Left_STS						AS VT_L_STS
					, EXM.Right_STS						AS VT_R_STS
					, EXM.Left_PR						AS VT_L_PR
					, EXM.Right_PR						AS VT_R_PR
					, B.Source_Type						AS VT_SOURCE
					, H.NOISE_EXPOSURE					AS TWA
					, EXM.Left_10dB_Baseline			AS L_10dB
					, EXM.Left_10dB_Baseline_Age_Corr	AS L_10dB_Age
					, EXM.Left_25dB_Baseline			AS L_25dB
					, EXM.Left_25dB_Baseline_Age_Corr	AS L_25dB_Age
					, EXM.Right_10dB_Baseline			AS R_10dB
					, EXM.Right_10dB_Baseline_Age_Corr	AS R_10dB_Age
					, EXM.Right_25dB_Baseline			AS R_25dB
					, EXM.Right_25dB_Baseline_Age_Corr	AS R_25dB_Age
					, EXM.Age_Correction_Applied		AS Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE	H.TEST_TYPE IN ('V')
				AND H.TEST_DATE + H.TEST_TIME BETWEEN I.INT_TEST_DT AND DATEADD(HH, 24, I.INT_TEST_DT)
		) T
		WHERE ROWNO = 1

	--SELECT * FROM #TBL_VAL WHERE employee_id = '14736478'

	--=============================================================================================================================================================================================
	-- If Test Type = 'R' does not exist
	-- Get Retest after the Validation test, even if the TEST_TYPE <> 'R' but as least 13 months out
	-- Always look at the last test in the date range (other than B or X) 
	INSERT INTO #TBL_RETEST
		SELECT	EMPLOYEE_ID
				, INT_TEST_DT
				, RT_TEST_DT
				, RT_TEST_TYPE
				, RT_L_STS
				, RT_R_STS
				, RT_L_PR
				, RT_R_PR
				, RT_SOURCE
				, TWA
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT
					, V.VT_TEST_DT
					, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
					, H.TEST_TYPE AS RT_TEST_TYPE
					, EXM.Left_STS AS RT_L_STS
					, EXM.Right_STS AS RT_R_STS
					, EXM.Left_PR AS RT_L_PR
					, EXM.Right_PR AS RT_R_PR
					, B.Source_Type AS RT_SOURCE
					, H.NOISE_EXPOSURE AS TWA
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID
				LEFT OUTER JOIN #TBL_VAL V ON V.EMPLOYEE_ID = I.EMPLOYEE_ID
										AND V.INT_TEST_DT = I.INT_TEST_DT
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
				AND H.TEST_DATE <= @VAR_STOP
	--			AND TEST_TYPE = 'R'  --  3/18/2013 - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE IN ('V','R')  --  5/20/2013 - A change in the original criteria to - Look for test types R subsequent to the initial test date.  If there are test types R, use the last test type R OR TEST TYPE V in the date range to determine the Retest Date and Retest Results. 
	--			AND TEST_TYPE NOT IN ('X') -- 5/23/2013 - A change NOW to include any test type as a retest with the exception of "X"
	--			AND TEST_TYPE NOT IN ('A', 'B', 'X') -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X) per Cindy
	--			AND ((VT_L_STS = 1 OR VT_R_STS = 1 OR VT_L_PR = 1 OR VT_R_PR = 1) OR VT_TEST_DT IS NULL) -- 6/26/2013 - Always look at the last test in the date range (other than A,B, or X)
				AND H.TEST_TYPE NOT IN ('B', 'X') -- 10/14/2013 - Change back to look at the last test in the date range (other than B, or X) per ticket 11295
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1

	-- select * from #TBL_RETEST where EMPLOYEE_ID = @VAR_INTERNALID

	-- If there is no other test in the date range after the initial and/or validation test, get the Retest after the Validation test, 
	-- even if the TEST_TYPE <> R (but not TEST_TYPE = X) that is as least 13 months out from the Validation or Initial test dates
	INSERT INTO #TBL_RETEST
		SELECT	EMPLOYEE_ID
				, INT_TEST_DT
				, RT_TEST_DT
				, RT_TEST_TYPE
				, RT_L_STS
				, RT_R_STS
				, RT_L_PR
				, RT_R_PR
				, RT_SOURCE
				, TWA
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, I.INT_TEST_DT
					, INT_RB_FLAG
					, VT_RB_FLAG
					, H.TEST_DATE + H.TEST_TIME AS RT_TEST_DT
					, H.TEST_TYPE AS RT_TEST_TYPE
					, Left_STS AS RT_L_STS
					, Right_STS AS RT_R_STS
					, Left_PR AS RT_L_PR
					, Right_PR AS RT_R_PR
					, Source_Type AS RT_SOURCE
					, NOISE_EXPOSURE AS TWA

			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EXM	ON EXM.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND	EXM.TEST_DATE = H.TEST_DATE
												AND EXM.TEST_TIME = H.TEST_TIME
				INNER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, INT_TEST_DT
								, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY = 'OSHA') OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY = 'OSHA') OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
										OR (((L_10dB_Age = 'RB' AND REG_AGENCY = 'OSHA') OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY = 'OSHA') OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
									THEN 1 END AS INT_RB_FLAG
								, MARKER
						FROM #TBL_INITIAL
					) I ON I.EMPLOYEE_ID = H.EMPLOYEE_ID	
				LEFT OUTER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, VT_TEST_DT
								, VT_L_STS
								, VT_R_STS
								, VT_L_PR
								, VT_R_PR
								, CASE WHEN (((L_10dB = 'RB' AND REG_AGENCY = 'OSHA') OR (L_25dB = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB = 'RB' AND REG_AGENCY = 'OSHA') OR (R_25dB = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 0)
										OR (((L_10dB_Age = 'RB' AND REG_AGENCY = 'OSHA') OR (L_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA') OR (R_10dB_Age = 'RB' AND REG_AGENCY = 'OSHA') OR (R_25dB_Age = 'RB' AND REG_AGENCY = 'MSHA')) AND Age_Corr = 1) 
									THEN 1 END AS VT_RB_FLAG
						FROM #TBL_VAL
					) V ON V.EMPLOYEE_ID = H.EMPLOYEE_ID
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.TEST_DATE + H.TEST_TIME > COALESCE(V.VT_TEST_DT, I.INT_TEST_DT)
				AND H.TEST_DATE + H.TEST_TIME <= COALESCE(DATEADD(MONTH, 13, V.VT_TEST_DT), DATEADD(MONTH, 13, I.INT_TEST_DT))
				AND H.TEST_TYPE NOT IN ('X') -- 3/18/2013 - If there are no test types R subsequent to the initial test date, look for the last test 13 months out from the initial test date – this date will be the Retest Date
				AND (((V.VT_L_STS = 1 OR V.VT_R_STS = 1 OR V.VT_L_PR = 1 OR V.VT_R_PR = 1) OR V.VT_TEST_DT IS NULL) 
					OR COALESCE(VT_RB_FLAG, INT_RB_FLAG) = 1)	-- 2/23/2016 - Per Cassie - If the employee does have a Validation test but there are no Shifts look for RB's in the Initial and Validation tests 
																-- to query for other tests up to 13 months out from the COALESCE(Validation, Initial) dates
				AND I.MARKER IS NULL
		) T
		WHERE ROWNO = 1
			AND EMPLOYEE_ID NOT IN (SELECT DISTINCT EMPLOYEE_ID FROM #TBL_RETEST)

	 --select * from #TBL_RETEST WHERE employee_id = @VAR_INTERNALID

	--=============================================================================================================================================================================================
	-- Get MAX Medical Review Findings
	INSERT INTO #TBL_FINDINGS
		SELECT  MR.EMPLOYEE_ID
				, RF.INT_TEST_DT
				, MAX(MR.TEST_DATE + MR.TEST_TIME) AS TEST_DATETIME
				, MR.Type_ID
				, MRT.Review_Type_Name
				, MR.Hearing_Ears_Affected
		FROM dbo.EXM_MedicalReviewIssues MR
			INNER JOIN dbo.EXM_MedicalReviewFindings MF ON MF.REVIEW_ISSUE_ID = MR.ISSUE_ID
			INNER JOIN dbo.EXM_MedicalReviewIssueTypes MRT ON MRT.Review_Type_Id = MR.Type_ID
			INNER JOIN
				(
					SELECT	 EMPLOYEE_ID	
							, INT_TEST_DT
							, MIN(TEST_DT) AS MIN_TEST_DT
							, MAX(TEST_DT) AS MAX_TEST_DT
					FROM
					(
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, INT_TEST_DT AS TEST_DT
						FROM #TBL_INITIAL
						UNION ALL
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, VT_TEST_DT AS TEST_DT
						FROM #TBL_VAL
						UNION ALL
						SELECT	EMPLOYEE_ID, INT_TEST_DT AS INT_TEST_DT, RT_TEST_DT AS TEST_DT
						FROM #TBL_RETEST
					) T
					GROUP BY EMPLOYEE_ID
							, INT_TEST_DT
				) RF ON MR.EMPLOYEE_ID = RF.EMPLOYEE_ID
					AND MR.TEST_DATE + MR.TEST_TIME >= RF.MIN_TEST_DT
					AND MR.TEST_DATE + MR.TEST_TIME <= RF.MAX_TEST_DT
		WHERE MR.review_category_id = 15
			AND MR.Type_ID IN (32, 34, 39, 47, 48, 49, 53) 
			AND MF.REVIEW_ACTION = 2 
			AND MF.REVIEW_STATUS = 2
		GROUP BY MR.EMPLOYEE_ID
				, RF.INT_TEST_DT
				, MR.Type_ID
				, MRT.Review_Type_Name
				, MR.Hearing_Ears_Affected

	--SELECT * FROM #TBL_FINDINGS WHERE employee_id = '3695982'

	--===========================================================================================================================
	-- RKF - 11/16/2015 - Get the latest Review Date per WHD Ticket 62774
	--===========================================================================================================================
	INSERT INTO #TBL_REVIEWDATE
		SELECT	X.EMPLOYEE_ID
				, X.MAX_TEST_DT
				, CONVERT(DATE, MAX(MRF.Review_Date)) AS Last_Review_Date
		FROM
		(
			SELECT	 EMPLOYEE_ID	
					, MAX(TEST_DT) AS MAX_TEST_DT
			FROM
			(
				SELECT	EMPLOYEE_ID, INT_TEST_DT AS TEST_DT
				FROM #TBL_INITIAL
				UNION ALL
				SELECT	EMPLOYEE_ID, VT_TEST_DT AS TEST_DT
				FROM #TBL_VAL
				UNION ALL
				SELECT	EMPLOYEE_ID, RT_TEST_DT AS TEST_DT
				FROM #TBL_RETEST
			) T
			GROUP BY EMPLOYEE_ID
		) X
			LEFT OUTER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Employee_ID = X.EMPLOYEE_ID
															AND MRF.Test_Date + MRF.Test_Time = X.MAX_TEST_DT
															AND MRF.Review_Category_ID = 15
															AND MRF.REVIEW_ACTION = 2 
															AND MRF.REVIEW_STATUS = 2
		GROUP BY X.EMPLOYEE_ID
				, X.MAX_TEST_DT

	-- If there are any tests where Medical Review_Type_ID IN (54, 55) on the same ear as the shift, delete tests and not show on report
	DELETE 
	FROM #TBL_INITIAL
	WHERE EMPLOYEE_ID IN 
		(
			SELECT T.EMPLOYEE_ID
			FROM #TBL_FINDINGS T
				INNER JOIN dbo.EXM_MedicalReviewIssues MRI ON MRI.EMPLOYEE_ID = T.EMPLOYEE_ID
															AND MRI.TEST_DATE + MRI.TEST_TIME = T.MRI_TEST_DT
															AND MRI.Hearing_Ears_Affected = T.Hearing_Ears_Affected
				INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
			WHERE MRI.Review_Category_ID = 15
				AND MRI.TYPE_ID IN (54, 55)
				AND MRF.REVIEW_ACTION = 2 
				AND MRF.REVIEW_STATUS = 2
		)

	--=============================================================================================================================================================================================
	-- Create a Revised Baseline table to get all the Revised Baselines for all the participants.  Used later in the main query, below.
	INSERT INTO #TBL_RB_FLAG
		SELECT	RB.EMPLOYEE_ID
				, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA') 
								OR (RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA') 
								OR (RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG
				, SUM(CASE WHEN ((((RB.Left_10dB_Baseline = 'RB'  AND I.REG_AGENCY = 'OSHA') OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
							OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
						AND ((((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA'))	AND RB.Age_Correction_Applied = 0)
							OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1))
					THEN 1 ELSE 0 END) AS RB_FLAG_BOTH
				, SUM(CASE WHEN (((RB.Left_10dB_Baseline = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Left_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Left_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Left_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG_LEFT
				, SUM(CASE WHEN (((RB.Right_10dB_Baseline = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Right_25dB_Baseline = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 0)
						OR (((RB.Right_10dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'OSHA') OR (RB.Right_25dB_Baseline_Age_Corr = 'RB' AND I.REG_AGENCY = 'MSHA')) AND RB.Age_Correction_Applied = 1) 
					THEN 1 ELSE 0 END) AS RB_FLAG_RIGHT
		FROM
		(
			SELECT	EH.EMPLOYEE_ID
					, EH.TEST_DATE + EH.TEST_TIME AS TEST_DATE_TIME
					, EH.Left_10dB_Baseline
					, EH.Left_10dB_Baseline_Age_Corr
					, EH.Left_25dB_Baseline
					, EH.Left_25dB_Baseline_Age_Corr
					, EH.Right_10dB_Baseline
					, EH.Right_10dB_Baseline_Age_Corr
					, EH.Right_25dB_Baseline
					, EH.Right_25dB_Baseline_Age_Corr
					, EH.Age_Correction_Applied
					, S.MIN_TEST_DATE_TIME
					, S.MAX_TEST_DATE_TIME
			FROM dbo.EXM_HEARING EH
				INNER JOIN
					(
						SELECT	EMPLOYEE_ID
								, MIN(TEST_DATE_TIME) AS MIN_TEST_DATE_TIME
								, MAX(TEST_DATE_TIME) AS MAX_TEST_DATE_TIME
						FROM
						(
							SELECT	EMPLOYEE_ID		
									, INT_TEST_DT AS TEST_DATE_TIME
							FROM #TBL_INITIAL
							UNION ALL 
							SELECT	EMPLOYEE_ID		
									, VT_TEST_DT  AS TEST_DATE_TIME
							FROM #TBL_VAL
							UNION ALL 
							SELECT	EMPLOYEE_ID		
									, RT_TEST_DT AS TEST_DATE_TIME
							FROM #TBL_RETEST
						) T
						GROUP BY EMPLOYEE_ID
					) S ON S.EMPLOYEE_ID = EH.EMPLOYEE_ID
			WHERE (EH.TEST_DATE + EH.TEST_TIME >= S.MIN_TEST_DATE_TIME
				AND EH.TEST_DATE + EH.TEST_TIME <=S.MAX_TEST_DATE_TIME)
		) RB
			INNER JOIN #TBL_INITIAL I ON I.EMPLOYEE_ID = RB.EMPLOYEE_ID
		GROUP BY RB.EMPLOYEE_ID

	--SELECT * FROM #TBL_RB_FLAG where EMPLOYEE_ID = @VAR_INTERNALID

	--=============================================================================================================================================================================================
	-- Build data for report
	--=============================================================================================================================================================================================

	INSERT INTO #TMP_SHIFT_FOLLOWUP
		SELECT	EXM_EMPLOYEE_ID
				, CO_EMPLOYEE_ID
				, LNF_NAME
				, ORG9_NAME
				, TEST_DATE_TIME
				, VT_RESULT
				, RT_TEST_DT
				, RT_RESULT
				, QUEST_DATE
				, TWA
				, Last_Review_Date
				, CASE WHEN Type_ID > 0 THEN REVIEW_STATUS ELSE
						CASE WHEN RT_TEST_DT IS NULL OR RT_TEST_DT = 'N/A' THEN VT_STATUS ELSE RETEST_STATUS END END AS Status_Next_Steps
		FROM
		(
			SELECT	DISTINCT EXM_EMPLOYEE_ID
					, CO_EMPLOYEE_ID
					, LNF_NAME
					, ORG9_NAME
					, INT_TEST_DT AS TEST_DATE_TIME
					, VT_RESULT
					, CASE WHEN RT_RESULT = 'Not Needed' THEN 'N/A' ELSE CONVERT(VARCHAR, RT_TEST_DT, 101) END AS RT_TEST_DT
					, RT_RESULT
					, CASE WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL AND RT_TEST_DT IS NULL)
							OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND RT_TEST_DT IS NULL)
							OR (((VT_L_PR = 0 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)) AND RT_TEST_DT IS NULL)
							OR (RT_L_PR = 1 OR RT_R_PR = 1)
							OR ((RT_L_PR = 0 AND RT_R_PR = 0 AND RB_FLAG > 0) AND RT_RESULT NOT IN ('STS Only - Repealed By Retest', 'STS Only - Confirmed By Retest', 'Recordable - Repealed By Retest'))
							THEN CONVERT(VARCHAR, QUEST_DATE, 101)
							ELSE 'Not Needed' END AS QUEST_DATE
					, TWA
					, Last_Review_Date
					, CASE WHEN RT_RESULT = 'Recordable - Repealed By Retest' THEN 0 ELSE COALESCE(Type_ID, 0) END AS Type_ID
					--=========================================================================================================================
					-- Validation Tests
					--=========================================================================================================================
					-- STS Only
					, CASE	WHEN VT_RESULT = 'STS Only - Repealed By Validation'	-- New Simplify Shift Followup Verbiage
							THEN 'STS Only Repealed By Validation' + CHAR(10) + CHAR(13) + '*All Actions Completed'	
			
						WHEN VT_RESULT = 'STS Only - Confirmed By Validation' OR VT_RESULT = 'STS Only - Validation Not Conducted' OR VT_RESULT = 'STS Only - Test Not Done By Examinetics' -- New Simplify Shift Followup Verbiage
							THEN 'Retest Needed - STS Only - ' +
								CASE WHEN (VT_L_STS = 1 AND VT_L_PR = 0 AND VT_R_STS = 1 AND VT_R_PR = 0) 
										OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL)
										OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND INT_R_STS = 1 AND INT_R_PR = 0) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
										THEN 'Both Ears'
									WHEN (VT_L_STS = 1 AND VT_L_PR = 0) 
										OR (INT_L_STS = 1 AND INT_L_PR = 0 AND VT_TEST_DT IS NULL) 
										OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0))
										THEN 'Left Ear' 
									WHEN (VT_R_STS = 1 AND VT_R_PR = 0) 
										OR (INT_R_STS = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL) 
										OR ((INT_L_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
										THEN 'Right Ear' 
								END
							+ Char(13) + Char(10) + '*Retest Using Form - Retest and Makeup Card' 
							+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'

					-- Recordable
						WHEN VT_RESULT = 'Recordable - Repealed By Validation' THEN	-- New Simplify Shift Followup Verbiage
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN 'Repealed Reportable Shift' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
								ELSE 'Line-out - Repealed Recordable Shift' + CHAR(10) + CHAR(13) + '*All Actions Completed' END

						WHEN VT_RESULT = 'Recordable - Confirmed By Validation' OR VT_RESULT = 'Recordable - Validation Not Conducted' OR VT_RESULT = 'Recordable - Test Not Done By Examinetics' THEN -- New Simplify Shift Followup Verbiage
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN 'Retest Needed - Reportable - ' 
								ELSE 'Enter/Keep On OSHA Log - Recordable Pending Retest - ' END +

								CASE WHEN (VT_L_PR = 1 AND VT_R_PR = 1)
										OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL) 
										OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND RB_FLAG_LEFT > 0) AND (VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
										OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND RB_FLAG_LEFT > 0) AND (VT_R_PR = 0 AND RB_FLAG_RIGHT = 0)))
										OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_PR = 0  AND RB_FLAG_LEFT = 0) AND (VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
									THEN 'Both Ears'
									WHEN VT_L_PR = 1
										OR (INT_L_PR = 1 AND VT_TEST_DT IS NULL) 
										OR (INT_L_PR = 1 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) 
									THEN 'Left Ear' 
									WHEN VT_R_PR = 1
										OR (INT_R_PR = 1 AND VT_TEST_DT IS NULL) 
										OR (INT_R_PR = 1 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0) 
									THEN 'Right Ear' 
								END
							+ Char(13) + Char(10) + '*Retest using Form - Retest and Makeup Card' 
							+ Char(13) + Char(10) + '*Submit to Examinetics with Data To Be Processed form'
						END AS VT_STATUS

					--=========================================================================================================================
					-- Retest Tests
					--=========================================================================================================================
					-- STS Only
					, CASE	WHEN RT_RESULT = 'STS Only - Repealed By Retest'	-- New Simplify Shift Followup Verbiage
							THEN 'STS Only Repealed By Retest  *All Actions Completed' 

						WHEN RT_RESULT = 'STS Only - Confirmed By Retest'	-- New Simplify Shift Followup Verbiage
							THEN 'STS Only - Confirmed By Retest - ' +
								CASE WHEN ((RT_L_STS = 1 AND RT_L_PR = 0) AND (RT_R_STS = 1 AND RT_R_PR = 0))
										OR (((VT_L_STS = 1 AND VT_L_PR = 0) AND (VT_R_STS = 1 AND VT_R_PR = 0)) AND ((RT_L_STS = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0)))
										OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0)))
										OR (((INT_L_STS = 1 AND INT_L_PR = 0) AND (INT_R_STS = 1 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0)))
									THEN 'Both Ears' 
									WHEN (RT_L_STS = 1 AND RT_L_PR = 0)
										OR ((VT_L_STS = 1 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND RB_FLAG_LEFT > 0))
										OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND RB_FLAG_LEFT > 0))
										OR ((INT_L_STS = 1 AND INT_L_PR = 0) AND (VT_L_STS = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0))
									THEN 'Left Ear' 
									WHEN (RT_R_STS = 1 AND RT_R_PR = 0)
										OR ((VT_R_STS = 1 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
										OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
										OR ((INT_R_STS = 1 AND INT_R_PR = 0) AND (VT_R_STS = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
									THEN 'Right Ear' 
								END 
							+ '  *All Actions Completed'

					-- Recordable
						WHEN RT_RESULT = 'Recordable - Repealed By Retest' THEN	-- New Simplify Shift Followup Verbiage
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN 'Repealed Reportable Shift  *All Actions Completed' 
								ELSE 'Line-out - Repealed Recordable Shift  *All Actions Completed' END

						WHEN RT_RESULT = 'Recordable - Confirmed By Retest' THEN	-- New Simplify Shift Followup Verbiage
							CASE WHEN REG_AGENCY = 'MSHA' 
								THEN 'Work Relatedness Evaluation Needed - Reportable Confirmed By Retest - ' 
								ELSE 'Enter/Keep On OSHA Log - Recordable Confirmed By Retest - Pending Work Relateness Evaluation - ' END + 			
							CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
									OR ((RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND RT_R_PR = 1)
									OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND RT_TEST_DT IS NULL)
									OR ((VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
									OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND VT_TEST_DT IS NULL AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0)))
									OR ((INT_L_PR = 1 AND INT_R_PR = 1) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0)) AND RT_TEST_DT IS NULL)
									OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
									OR (INT_L_PR = 1 AND INT_R_PR = 1) AND (VT_L_PR = 1 AND VT_R_PR = 1) AND ((RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
								THEN 'Both Ears' 
								WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
									OR (RT_L_PR = 0 AND RB_FLAG_LEFT > 0)
									OR ((VT_L_PR = 1  ) AND RT_TEST_DT IS NULL)
									OR ((VT_L_PR = 1  ) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
									OR ((INT_L_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
									OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) AND RT_TEST_DT IS NULL)
									OR ((INT_L_PR = 1 ) AND (VT_L_STS = 0 AND VT_L_PR = 0) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
									OR ((INT_L_PR = 1 ) AND VT_L_PR = 1 AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RB_FLAG_LEFT > 0))
								THEN 'Left Ear' 
								WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
									OR (RT_R_PR = 0 AND RB_FLAG_RIGHT > 0)
									OR ((VT_R_PR = 1  ) AND RT_TEST_DT IS NULL)
									OR ((VT_R_PR = 1  ) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
									OR ((INT_R_PR = 1 ) AND VT_TEST_DT IS NULL AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
									OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL)
									OR ((INT_R_PR = 1 ) AND (VT_R_STS = 0 AND VT_R_PR = 0) AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
									OR ((INT_R_PR = 1 ) AND VT_R_PR = 1 AND (RT_R_STS = 0 AND RT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
								THEN 'Right Ear' 
							END 
						+ Char(13) + Char(10) + '*Complete Recordable Shift Questionnaire (Both Employer And Employee Portion) And Submit To Examinetics'
						+ Char(13) + Char(10) + '*Submit both to Examinetics' 
						END AS RETEST_STATUS

					, CASE	WHEN Review_Name IS NOT NULL THEN
						CASE WHEN Type_ID IN (32, 39, 47)	THEN	-- New Simplify Shift Followup Verbiage
								CASE WHEN REG_AGENCY = 'MSHA' 
									THEN 'Not Work Related - Reportable Shift Determined By Examinetics' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
									ELSE 'Line-out - Recordable Shift Determined Not Work Related By Examinetics' + CHAR(10) + CHAR(13) + '*All Actions Completed' END	
				
							WHEN Type_ID IN (34) THEN	-- New Simplify Shift Followup Verbiage
								CASE WHEN REG_AGENCY = 'MSHA' 
									THEN 'Not Work Related - Reportable Shift Determined By Outside Source' + CHAR(10) + CHAR(13) + '*All Actions Completed' 
									ELSE 'Line-out - Recordable Shift Determined Not Work Related By Outside Source' + CHAR(10) + CHAR(13) + '*All Actions Completed' END

							WHEN Type_ID IN (48, 53) THEN	-- New Simplify Shift Followup Verbiage
								CASE WHEN REG_AGENCY = 'MSHA' 
									THEN 'Complete MSHA Form 7000-1 - Work Relatedness Could Not Be Ruled Out - ' 
									ELSE 'Enter/Keep On OSHA Log - Work Relatedness Could Not Be Ruled Out - ' END + 
								CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 1 AND VT_R_PR = 1))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
										OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1))
										OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
										OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 1))
									THEN 'Both Ears' 
									WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
										OR (((RT_L_STS = 0 AND RT_L_PR = 0) AND RB_FLAG_LEFT > 0) AND (VT_L_PR = 1 AND VT_R_PR = 0))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0) AND RB_FLAG_LEFT > 0) AND (INT_L_PR = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL))
										OR (((VT_L_STS = 0 AND VT_L_PR = 0) AND RB_FLAG_LEFT > 0 AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
										OR ((RT_L_STS = 0 AND RT_L_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0) AND RB_FLAG_LEFT > 0 AND (INT_L_PR = 1 AND INT_R_PR = 0))
										OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
										OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 0))
									THEN 'Left Ear' 
									WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
										OR ((RT_R_STS = 0 AND RT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND (VT_L_PR = 0 AND VT_R_PR = 1))
										OR ((RT_R_STS = 0 AND RT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND (INT_L_PR = 0 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
										OR (((VT_R_STS = 0 AND VT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND RT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
										OR ((RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_R_STS = 0 AND VT_R_PR = 0) AND RB_FLAG_RIGHT > 0 AND (INT_L_PR = 0 AND INT_R_PR = 1))
										OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
										OR (RT_TEST_DT IS NULL AND (VT_L_PR = 0 AND VT_R_PR = 1))
									THEN 'Right Ear' 
								END
							+ CHAR(10) + CHAR(13) + '*All action completed'	

						WHEN Type_ID IN (49) THEN 
							CASE WHEN REG_AGENCY = 'MSHA' THEN 'Recordable - Pending Additional Information - ' ELSE 'Enter/Keep On OSHA Log - Recordable Pending Additional Information - ' END +
								CASE WHEN (RT_L_PR = 1 AND RT_R_PR = 1)
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 1 AND VT_R_PR = 1))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
										OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 1))
										OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 1))
										OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 1))
									THEN 'Both Ears' 
									WHEN (RT_L_PR = 1 AND RT_R_PR = 0)
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 1 AND VT_R_PR = 0))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 0 AND VT_TEST_DT IS NULL))
										OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 1 AND INT_R_PR = 0))
										OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 1 AND INT_R_PR = 0))
										OR (RT_TEST_DT IS NULL AND (VT_L_PR = 1 AND VT_R_PR = 0))
									THEN 'Left Ear' 
									WHEN (RT_L_PR = 0 AND RT_R_PR = 1)
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (VT_L_PR = 0 AND VT_R_PR = 1))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 1 AND VT_TEST_DT IS NULL))
										OR (((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0) AND RT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
										OR (((RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0) AND (VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) AND (RB_FLAG_LEFT > 0 OR  RB_FLAG_RIGHT > 0)) AND (INT_L_PR = 0 AND INT_R_PR = 1))
										OR ((RT_TEST_DT IS NULL AND VT_TEST_DT IS NULL) AND (INT_L_PR = 0 AND INT_R_PR = 1))
										OR (RT_TEST_DT IS NULL AND (VT_L_PR = 0 AND VT_R_PR = 1))
									THEN 'Right Ear' 
								END 
							+ CHAR(10) + CHAR(13) 
							+ '*Review audiologist review report to determine additional information needed' + CHAR(10) + CHAR(13) 
							+ '*Submit required information to Examinetics'
						END END AS REVIEW_STATUS
			FROM
			(
				SELECT	O9.ORG_NAME AS ORG9_NAME
						, IT.EMPLOYEE_ID AS EXM_EMPLOYEE_ID
						, P.SECOND_ID AS CO_EMPLOYEE_ID
						, LEFT(P.LAST_NAME, 1) + LOWER(RIGHT(P.LAST_NAME, LEN(LAST_NAME)-1)) + COALESCE(' ' + P.NICKNAME, '') + ', ' + LEFT(P.FIRST_NAME, 1) + LOWER(RIGHT(P.FIRST_NAME, LEN(P.FIRST_NAME)-1))  AS LNF_NAME
						, COALESCE(RT.TWA, VT.TWA, IT.TWA) AS TWA -- Per Cassie on 7/11/2013 - Use TWA from last test date
						, IT.REG_AGENCY
						, IT.INT_SOURCE
						, IT.INT_TEST_TYPE
						, IT.INT_TEST_DT	
						, IT.INT_L_STS
						, IT.INT_R_STS
						, IT.INT_L_PR
						, IT.INT_R_PR
						, VT.VT_SOURCE
						, VT.VT_TEST_TYPE
						, VT.VT_TEST_DT
						, VT.VT_L_STS
						, VT.VT_R_STS
						, VT.VT_L_PR
						, VT.VT_R_PR
						, RT.RT_SOURCE
						, RT.RT_TEST_TYPE
						, RT.RT_TEST_DT
						, RT.RT_L_STS
						, RT.RT_R_STS
						, RT.RT_L_PR
						, RT.RT_R_PR
						, F.Type_ID
						, F.Review_Name
						, EVAL.QUEST_DATE
						, RB.RB_FLAG
						, RB.RB_FLAG_BOTH
						, RB.RB_FLAG_LEFT
						, RB.RB_FLAG_RIGHT

						, CASE --'STS Only - Repealed By Validation'
							WHEN (INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0) AND (VT_L_STS = 0 AND RB_FLAG_LEFT = 0) AND (VT_R_STS = 0 AND RB_FLAG_RIGHT = 0)
								THEN 'STS Only - Repealed By Validation'

							-- 'STS Only - Confirmed By Validation'
							WHEN ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0 AND RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
								OR (((INT_L_STS = 1 AND RB_FLAG_LEFT <> 0) OR (INT_R_STS = 1 AND RB_FLAG_RIGHT <> 0)) AND (INT_L_PR = 0 AND INT_R_PR = 0 AND VT_L_STS = 0 AND VT_R_STS = 0))
								THEN 'STS Only - Confirmed By Validation'

							--'STS Only - Test Not Done By Examinetics'
							WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT') 
								THEN 'STS Only - Test Not Done By Examinetics'

							-- 'STS Only - Validation Not Conducted'
							WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') 
								THEN 'STS Only - Validation Not Conducted'

							-- 'Recordable - Repealed By Validation'
							WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND (VT_L_STS = 0 AND VT_R_STS = 0 AND VT_L_PR = 0 AND VT_R_PR = 0 AND RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
								THEN 'Recordable - Repealed By Validation'
				
							-- 'Recordable - Confirmed By Validation'
							WHEN (VT_L_PR = 1 OR VT_R_PR = 1)
								OR ((INT_L_PR = 1 AND VT_L_PR = 0 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND VT_R_PR = 0 AND RB_FLAG_RIGHT > 0))
								THEN 'Recordable - Confirmed By Validation'

							-- 'Recordable - Test Not Done By Examinetics'
							WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE NOT IN ('UNIT') 
								THEN 'Recordable - Test Not Done By Examinetics'
	
							-- 'Recordable - Validation Not Conducted'
							WHEN ((INT_L_PR = 1 OR INT_R_PR = 1) AND VT_TEST_DT IS NULL) AND INT_SOURCE IN ('UNIT') 
								THEN 'Recordable - Validation Not Conducted' 
							END AS VT_RESULT
			
						, CASE -- 'STS Only - Repealed By Retest'
							WHEN (((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) OR ((VT_L_STS = 1 OR VT_R_STS = 1) AND (VT_L_PR = 0 AND VT_R_PR = 0))) AND (RT_L_STS = 0 AND RT_R_STS = 0 AND RT_L_PR = 0 AND RT_R_PR = 0 AND RB_FLAG = 0)
									OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND VT_TEST_DT IS NULL) AND ((RT_L_STS = 0 AND RT_R_STS = 0) AND (RT_L_PR = 0 AND RT_R_PR = 0)) AND RB_FLAG = 0)
								THEN 'STS Only - Repealed By Retest' 

							-- 'STS Only - Confirmed By Retest'
							WHEN ((RT_L_STS = 1 OR RT_R_STS = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0))
								OR ((VT_L_STS = 1 AND VT_L_PR = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) OR (VT_R_STS = 1 AND VT_R_PR = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0))
								OR ((INT_L_STS = 1 AND INT_L_PR = 0 AND RT_L_STS = 0 AND RB_FLAG_LEFT > 0) OR (INT_R_STS = 1 AND INT_R_PR = 0 AND RT_R_STS = 0 AND RB_FLAG_RIGHT > 0) AND VT_TEST_DT IS NULL)
								THEN 'STS Only - Confirmed By Retest' 
					
							-- 'Recordable - Repealed By Retest'
							WHEN ((RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
								OR ((VT_L_PR = 1 OR VT_R_PR = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0))
								OR ((INT_L_PR = 1 OR INT_R_PR = 1) AND (RT_L_PR = 0 AND RT_R_PR = 0) AND (RB_FLAG_LEFT = 0 AND RB_FLAG_RIGHT = 0) AND VT_TEST_DT IS NULL)
								THEN 'Recordable - Repealed By Retest'
		
							-- 'Recordable - Confirmed By Retest'
							WHEN (RT_L_PR = 1 OR RT_R_PR = 1)
								OR (((VT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (VT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0))
								OR ((INT_L_PR = 1 AND RB_FLAG_LEFT > 0) OR (INT_R_PR = 1 AND RB_FLAG_RIGHT > 0)) AND ((VT_L_STS = 0 AND VT_L_PR = 0 AND VT_R_STS = 0 AND VT_R_PR = 0) OR VT_TEST_DT IS NULL)
									AND (RT_L_STS = 0 AND RT_L_PR = 0 AND RT_R_STS = 0 AND RT_R_PR = 0)
								THEN 'Recordable - Confirmed By Retest'

							-- 'Not Needed'
							WHEN   ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 0 AND INT_R_PR = 0)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND RB_FLAG = 0)
								OR ((((INT_L_STS = 1 OR INT_R_STS = 1) AND (INT_L_PR = 1 OR INT_R_PR = 1)) AND ((VT_L_STS = 0 AND VT_R_STS = 0) AND (VT_L_PR = 0 AND VT_R_PR = 0)) AND RT_TEST_DT IS NULL) AND RB_FLAG = 0)
								THEN 'Not Needed'
							END AS RT_RESULT

						--, F.MRI_TEST_DT
						, RD.Last_Review_Date
				FROM #TBL_INITIAL IT
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = IT.EMPLOYEE_ID
					LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = IT.ORG9_ID
					INNER JOIN #TBL_REVIEWDATE RD ON RD.EMPLOYEE_ID = IT.EMPLOYEE_ID
					INNER JOIN #TBL_RB_FLAG RB ON RB.EMPLOYEE_ID = IT.EMPLOYEE_ID
					LEFT OUTER JOIN #TBL_VAL VT ON VT.EMPLOYEE_ID = IT.EMPLOYEE_ID 
												AND VT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_RETEST RT ON RT.EMPLOYEE_ID = IT.EMPLOYEE_ID
												AND RT.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN #TBL_FINDINGS F ON F.EMPLOYEE_ID = IT.EMPLOYEE_ID
												AND F.INT_TEST_DT = IT.INT_TEST_DT
					LEFT OUTER JOIN
					(	
						SELECT EX.EMPLOYEE_ID
						, MAX(Date_Work_Relatedness_Evaluation_Received) AS QUEST_DATE
						FROM dbo.EXM_Hearing EX
							INNER JOIN #TBL_INITIAL V ON V.EMPLOYEE_ID = EX.EMPLOYEE_ID
						WHERE EX.TEST_DATE + EX.TEST_TIME >= V.INT_TEST_DT
						GROUP BY EX.EMPLOYEE_ID
					) EVAL ON EVAL.EMPLOYEE_ID = IT.EMPLOYEE_ID
			) X
		) FINAL
		ORDER BY ORG9_NAME
				, LNF_NAME

	--SELECT * FROM #TMP_SHIFT_FOLLOWUP

	--=========================================================================================================================================================================
	-- Create temp table #DataToExport_STATS_SUMMARY with header for exporting to file
	--=========================================================================================================================================================================
	INSERT INTO #DataToExport_SHIFT_FOLLOWUP (Line)
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',TEST_DATE_TIME'
				+ ',VT_RESULT'
				+ ',RT_TEST_DT'
				+ ',RT_RESULT'
				+ ',QUEST_DATE'
				+ ',TWA'
				+ ',LAST_REVIEW_DATE'
				+ ',Status_Next_Steps' AS LINE
		UNION ALL

		SELECT	COALESCE('"' + EXM_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + CO_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TEST_DATE_TIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TEST_DATE_TIME)) + '"', '""') + ','
				+ COALESCE('"' + VT_RESULT + '"', '""') + ','
				+ COALESCE('"' + RT_TEST_DT + '"', '""') + ','
				+ COALESCE('"' + RT_RESULT + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), QUEST_DATE, 121) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TWA) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), LAST_REVIEW_DATE, 121) + '"', '""') + ','
				+ COALESCE('"' + Status_Next_Steps + '"', '""') AS LINE
		FROM #TMP_SHIFT_FOLLOWUP

	--SELECT * FROM #DataToExport_SHIFT_FOLLOWUP

	--=========================================================================================================================================================================
	-- Create @Path + '\' + @FileName = @PathAndFilename
	--=========================================================================================================================================================================
		SET @Path = (SELECT path FROM dbo.EXMCDF_Destination WHERE ID = (SELECT Destination_ID
																		FROM dbo.EXMCDF_Control
																		WHERE ID = @ControlID))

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
		FROM #DataToExport_SHIFT_FOLLOWUP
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


	--======================================================================================================================================================================================================
	--  AU0135 Recordable Shift
	--======================================================================================================================================================================================================
	SET @ReportName = 'RECORDABLE_SHIFT'

	IF OBJECT_ID('tempdb..#TBL_AU0135_TEMP') IS NOT NULL
		DROP TABLE #TBL_AU0135_TEMP

	CREATE TABLE #TBL_AU0135_TEMP
	(
		EMPLOYEE_ID					VARCHAR(25)
		, TEST_DATE					DATETIME
		, TEST_DATE_TIME			DATETIME
		, LEFT_REC_Test_DateTime	DATETIME
		, L_BL_DATE_TIME			DATETIME
		, Left_PR					BIT
		, RIGHT_REC_Test_DateTime	DATETIME
		, R_BL_DATE_TIME			DATETIME
		, Right_PR					BIT
	)

	IF OBJECT_ID('tempdb..#tblRECTests') IS NOT NULL
		DROP TABLE #tblRECTests

	CREATE TABLE #tblRECTests
	(
		EXM_EMPLOYEE_ID				VARCHAR(25)
		, CO_EMPLOYEE_ID			VARCHAR(25)
		, LNF_NAME					VARCHAR(250)
		, ORG9_NAME					VARCHAR(50)
		, TASK_DESCRIPTION			VARCHAR(50)
		, TEST_DATE_TIME			DATETIME
		, New_Recurring				INT
		, LEFT_REC_Test_DateTime	DATETIME
		, RIGHT_REC_Test_DateTime	DATETIME
	)

	IF OBJECT_ID('tempdb..#DataToExport_RECORDABLE_SHIFT') IS NOT NULL
			DROP TABLE #DataToExport_RECORDABLE_SHIFT

	CREATE TABLE #DataToExport_RECORDABLE_SHIFT
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_AU0135_TEMP 
		SELECT	EMPLOYEE_ID
				, TEST_DATE
				, TEST_DATE_TIME
				, CASE WHEN Left_PR = 1 THEN TEST_DATE_TIME END AS LEFT_REC_Test_DateTime
				, CASE WHEN Left_PR = 1 THEN L_BL_DATE_TIME END AS L_BL_DATE_TIME
				, CASE WHEN Left_PR = 1 THEN Left_PR END AS Left_PR
				, CASE WHEN Right_PR = 1 THEN TEST_DATE_TIME END AS RIGHT_REC_Test_DateTime
				, CASE WHEN Right_PR = 1 THEN R_BL_DATE_TIME END AS R_BL_DATE_TIME
				, CASE WHEN Right_PR = 1 THEN Right_PR END AS Right_PR
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.TEST_DATE
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, EH.Left_25dB_BL_DateTime AS L_BL_DATE_TIME
					, EH.Left_PR
					, EH.Right_25dB_BL_DateTime AS R_BL_DATE_TIME
					, EH.Right_PR
					, M.Hearing_Ears_Affected
					, M.REVIEW_ISSUES
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_HEARING EH ON EH.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND EH.TEST_DATE = H.TEST_DATE
											AND EH.TEST_TIME = H.TEST_TIME
				LEFT OUTER JOIN
					(
						SELECT	MRI.EMPLOYEE_ID
								, MRI.TEST_DATE + MRI.TEST_TIME AS TEST_DATE_TIME
								, UPPER(MRI.Hearing_Ears_Affected) AS Hearing_Ears_Affected
								, COUNT(MRI.ISSUE_ID) AS REVIEW_ISSUES 
							FROM EXM_MedicalReviewIssues MRI
								INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.REVIEW_ISSUE_ID = MRI.ISSUE_ID
							WHERE MRI.REVIEW_CATEGORY_ID = 15
								AND MRI.Type_ID IN (32, 34, 39, 47)
								AND MRF.REVIEW_ACTION = 2
							GROUP BY MRI.EMPLOYEE_ID
									, MRI.TEST_DATE
									, MRI.TEST_TIME
									, MRI.Hearing_Ears_Affected
					) M ON M.EMPLOYEE_ID = H.EMPLOYEE_ID
						AND M.TEST_DATE_TIME = H.TEST_DATE + H.TEST_TIME
			WHERE H.ORG2_ID = @VAR_CLIENTID
				AND H.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP
				AND H.Test_Type NOT IN ('X','W','BC','BCM','ACM','HA')
		) X
		WHERE ROWNO = 1
			AND (Left_PR = 1 OR Right_PR = 1)
			AND (REVIEW_ISSUES IS NULL
				OR Left_PR = 1 AND Hearing_Ears_Affected NOT IN ('LEFT', 'BOTH')
				OR Right_PR = 1 AND Hearing_Ears_Affected NOT IN ('RIGHT', 'BOTH'))

	--select * from @TBL_FINAL

	INSERT INTO #tblRECTests
		SELECT	R.EXM_EMPLOYEE_ID
				, R.CO_EMPLOYEE_ID
				, R.LNF_NAME
				, R.ORG9_NAME
				, PT.DESCRIPTION AS TASK_DESCRIPTION
				, R.TEST_DATE_TIME
				, R.New_Recurring
				, R.LEFT_REC_Test_DateTime
				, R.RIGHT_REC_Test_DateTime
		FROM
		(
			SELECT	T.EMPLOYEE_ID AS EXM_EMPLOYEE_ID
					, P.SECOND_ID AS CO_EMPLOYEE_ID
					, P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') + ', ' + P.FIRST_NAME + COALESCE(' ' + P.MIDDLE_NAME, '') AS LNF_NAME
					, O9.ORG_NAME AS ORG9_NAME
					, T.TEST_DATE_TIME
					, (SELECT TASK_ID FROM dbo.uf_EXM_ParticipantDepartment(T.EMPLOYEE_ID, GETDATE())) AS DEPT_ID
					, 0 AS New_Recurring
					, CASE WHEN T.Left_PR = 1 AND EX.Left_PR = 1 AND H.TEST_DATE + H.TEST_TIME <= T.LEFT_REC_Test_DateTime AND H.TEST_DATE + H.TEST_TIME > T.L_BL_DATE_TIME 
							THEN H.TEST_DATE + H.TEST_TIME 
							ELSE NULL END AS LEFT_REC_Test_DateTime
					, CASE WHEN T.Right_PR = 1 AND EX.Right_PR = 1 AND H.TEST_DATE + H.TEST_TIME <= T.RIGHT_REC_Test_DateTime AND H.TEST_DATE + H.TEST_TIME > T.R_BL_DATE_TIME
							THEN H.TEST_DATE + H.TEST_TIME 
							ELSE NULL END AS RIGHT_REC_Test_DateTime
				FROM #TBL_AU0135_TEMP T
					INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
					INNER JOIN dbo.EXM_HEARING EX ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND EX.TEST_DATE = H.TEST_DATE
												AND EX.TEST_TIME = H.TEST_TIME
					INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
					LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
				WHERE (EX.Left_PR = 1 AND H.TEST_DATE + H.TEST_TIME <= T.LEFT_REC_Test_DateTime AND H.TEST_DATE + H.TEST_TIME > T.L_BL_DATE_TIME)
					OR (EX.Right_PR = 1 AND H.TEST_DATE + H.TEST_TIME <= T.RIGHT_REC_Test_DateTime AND H.TEST_DATE + H.TEST_TIME > T.R_BL_DATE_TIME)
			) R
				LEFT OUTER JOIN dbo.TASKDEF AS PT ON PT.TASK_ID = R.DEPT_ID

	--SELECT * FROM @tblRECTests --WHERE EMPLOYEE_ID = @VAR_INTERNALID

	UPDATE T
	SET T.New_Recurring = A.New_Recurring
	FROM #tblRECTests T
		INNER JOIN
			(
				SELECT	EXM_EMPLOYEE_ID
						, CASE WHEN X.L_CT <=1 AND X.R_CT <= 1 THEN 1 ELSE 2 END AS New_Recurring
				FROM
				(
					SELECT	EXM_EMPLOYEE_ID
							, COUNT(DISTINCT YEAR(LEFT_REC_Test_DateTime)) AS L_CT
							, COUNT(DISTINCT YEAR(RIGHT_REC_Test_DateTime)) AS R_CT
					FROM #tblRECTests
					GROUP BY EXM_EMPLOYEE_ID
				) X
			) A ON A.EXM_EMPLOYEE_ID = T.EXM_EMPLOYEE_ID

	--=========================================================================================================================================================================
	-- Create temp table #DataToExport_RECORDABLE_SHIFT with header for exporting to file
	--=========================================================================================================================================================================
	INSERT INTO #DataToExport_RECORDABLE_SHIFT (Line)
		SELECT	'EXM_EMPLOYEE_ID'			
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',TASK_DESCRIPTION'
				+ ',TEST_DATE_TIME'
				+ ',New_Recurring'
				+ ',LEFT_REC_Test_DateTime'
				+ ',RIGHT_REC_Test_DateTime' AS LINE
		UNION ALL

		SELECT	COALESCE('"' + EXM_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + CO_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + TASK_DESCRIPTION + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TEST_DATE_TIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TEST_DATE_TIME)) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(5), New_Recurring) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), LEFT_REC_Test_DateTime, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, LEFT_REC_Test_DateTime)) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), RIGHT_REC_Test_DateTime, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, RIGHT_REC_Test_DateTime)) + '"', '""')  AS LINE
		FROM #tblRECTests

	-- SELECT * FROM #DataToExport_RECORDABLE_SHIFT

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
		FROM #DataToExport_RECORDABLE_SHIFT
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


	--=========================================================================================================================================================================
	--  AU0130 Near Shifts
	--=========================================================================================================================================================================
	SET @ReportName = 'NEAR_SHIFTS'

	IF OBJECT_ID('tempdb..#TBL_AU0130_FINAL') IS NOT NULL
		DROP TABLE #TBL_AU0130_FINAL

	CREATE TABLE #TBL_AU0130_FINAL
	(
		EXM_EMPLOYEE_ID		VARCHAR(25)
		, CO_EMPLOYEE_ID	VARCHAR(25)
		, LNF_NAME			VARCHAR(200)
		, ORG9_NAME			VARCHAR(50)
		, Profile_State		VARCHAR(10)
		, DEPT_DESCRIPTION	VARCHAR(50)
		, RIGHT_EAR			DATETIME
		, LEFT_EAR			DATETIME
		, RESULTS			VARCHAR(10)
	)

	IF OBJECT_ID('tempdb..#DataToExport_NEAR_SHIFTS') IS NOT NULL
			DROP TABLE #DataToExport_NEAR_SHIFTS

	CREATE TABLE #DataToExport_NEAR_SHIFTS
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_AU0130_FINAL
		SELECT	T.EMPLOYEE_ID AS EXM_EMPLOYEE_ID
				, T.SECOND_ID	AS CO_EMPLOYEE_ID
				, T.LNF_NAME
				, T.ORG9_NAME
				, T.Profile_State
				, PT.DESCRIPTION AS DEPT_DESCRIPTION
				, CASE	WHEN (ROUND(Right_10dB_Change, 2) BETWEEN 7 AND 9.99 AND Profile_State IN ('OR', 'WA')) 
								OR (ROUND(Right_10dB_Change_Age_Corr, 2) BETWEEN 7 AND 9.99 AND Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL) 
						THEN T.TEST_DATE_TIME END AS RIGHT_EAR
				, CASE	WHEN (ROUND(Left_10dB_Change, 2) BETWEEN 7 AND 9.99 AND Profile_State IN ('OR', 'WA')) 
								OR (ROUND(Left_10dB_Change_Age_Corr, 2) BETWEEN 7 AND 9.99 AND Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL) 
						THEN T.TEST_DATE_TIME END AS LEFT_EAR

				, CASE WHEN ((((Left_Mid_Range_Avg >= 25 AND ROUND(Left_10dB_Change_Age_Corr, 2) BETWEEN 7 AND 9.99)
									OR (Right_Mid_Range_Avg >= 25 AND ROUND(Right_10dB_Change_Age_Corr, 2) BETWEEN 7 AND 9.99))
									AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))

								OR (((Left_Mid_Range_Avg >= 25 AND ROUND(Left_10dB_Change, 2) BETWEEN 7 AND 9.99)
									OR (Right_Mid_Range_Avg >= 25 AND ROUND(Right_10dB_Change, 2) BETWEEN 7 AND 9.99)) 
									AND Profile_State IN ('OR', 'WA'))) THEN 'Near_REC' ELSE 'Near_STS' END AS RF
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, P.SECOND_ID
					, P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') + ', ' + P.FIRST_NAME AS LNF_NAME
					, O9.ORG_NAME AS ORG9_NAME
					, EX.Profile_State
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, (SELECT TASK_ID FROM dbo.uf_EXM_ParticipantDepartment(H.EMPLOYEE_ID, H.TEST_DATE))	AS DEPT_ID
					, EX.Right_Mid_Range_Avg
					, EX.Left_Mid_Range_Avg
					, EX.Right_10dB_Change
					, EX.Right_10dB_Change_Age_Corr
					, EX.Left_10dB_Change
					, EX.Left_10dB_Change_Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_HEARING EX ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND EX.TEST_DATE = H.TEST_DATE
											AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
			WHERE H.ORG2_ID = @VAR_CLIENTID
				AND H.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP
		) T
			LEFT OUTER JOIN dbo.TASKDEF PT ON PT.TASK_ID = T.DEPT_ID
		WHERE ROWNO = 1
			AND ((Left_Mid_Range_Avg >= 0 AND ROUND(Left_10dB_Change_Age_Corr, 2) BETWEEN 7 AND 9.99)
				OR (Right_Mid_Range_Avg >= 0 AND ROUND(Right_10dB_Change_Age_Corr, 2) BETWEEN 7 AND 9.99))
	ORDER BY LNF_NAME

	--SELECT * FROM #TBL_AU0130_FINAL

	--=========================================================================================================================================================================
	-- Create temp table #DataToExport_RECORDABLE_SHIFT with header for exporting to file
	--=========================================================================================================================================================================
	INSERT INTO #DataToExport_NEAR_SHIFTS (Line)
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',Profile_State'
				+ ',DEPT_DESCRIPTION'
				+ ',RIGHT_EAR'
				+ ',LEFT_EAR' 
				+ ',RESULTS' AS LINE
		UNION ALL

		SELECT	COALESCE('"' + EXM_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + CO_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + Profile_State + '"', '""') + ','
				+ COALESCE('"' + DEPT_DESCRIPTION + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), RIGHT_EAR, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, RIGHT_EAR)) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), LEFT_EAR, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, LEFT_EAR)) + '"', '""') + ','
				+ COALESCE('"' + RESULTS + '"', '""') AS LINE
		FROM #TBL_AU0130_FINAL

	--SELECT * FROM #DataToExport_NEAR_SHIFTS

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
		FROM #DataToExport_NEAR_SHIFTS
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


	--======================================================================================================================================================================================================
	--  AU0145 STS Retest
	--======================================================================================================================================================================================================

	SET @ReportName = 'STS_RETEST'

	IF OBJECT_ID('tempdb..#TBL_AU0145_TEMP') IS NOT NULL
		DROP TABLE #TBL_AU0145_TEMP

	CREATE TABLE #TBL_AU0145_TEMP
	(
		ROWNO				INT
		, EMPLOYEE_ID		VARCHAR(25)
		, SECOND_ID			VARCHAR(25)
		, LNF_NAME			VARCHAR(200)
		, ORG9_NAME			VARCHAR(50)
		, PROFILE_STATE		VARCHAR(10)
		, TEST_TYPE			VARCHAR(10)
		, TEST_DATE_TIME	DATETIME
	)

	IF OBJECT_ID('tempdb..#TBL_AU0145_FINAL') IS NOT NULL
		DROP TABLE #TBL_AU0145_FINAL

	CREATE TABLE #TBL_AU0145_FINAL
	(
		pk						INT
		, CATEGORY				VARCHAR(50)
		, ROWNO					INT
		, EXM_EMPLOYEE_ID		VARCHAR(25)
		, CO_EMPLOYEE_ID		VARCHAR(25)
		, LNF_NAME				VARCHAR(150)
		, ORG9_NAME				VARCHAR(50)
		, TEST_TYPE				VARCHAR(10)
		, TEST_DATE_TIME		DATETIME
		, LEFT_STS_BEFORE		INT
		, RIGHT_STS_BEFORE		INT
		, STS_BEFORE			INT
		, LEFT_STS_AFTER		INT
		, RIGHT_STS_AFTER		INT
		, STS_AFTER				INT
		, MIN_TEST_DATE_TIME	DATETIME
		, RE_TEST_DATE_TIME		DATETIME
	)

	IF OBJECT_ID('tempdb..#TBL_AU0145_STS_REC') IS NOT NULL
		DROP TABLE #TBL_AU0145_STS_REC

	CREATE TABLE #TBL_AU0145_STS_REC
	(	EMPLOYEE_ID			VARCHAR(25)
		, ROWNO				INT
		, TEST_DATE_TIME	DATETIME
		, TEST_TYPE			VARCHAR(11)
		, LEFT_STS_BEFORE	INT
		, RIGHT_STS_BEFORE	INT
		, STS_BEFORE		INT
		, LEFT_STS_AFTER	INT
		, RIGHT_STS_AFTER	INT
		, STS_AFTER			INT
	)


	IF OBJECT_ID('tempdb..#DataToExport_STS_RETEST') IS NOT NULL
			DROP TABLE #DataToExport_STS_RETEST

	CREATE TABLE #DataToExport_STS_RETEST
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_AU0145_TEMP 
		SELECT  ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
				, H.EMPLOYEE_ID
				, P.SECOND_ID
				, LEFT(LAST_NAME, 1) + LOWER(RIGHT(LAST_NAME, LEN(LAST_NAME) -1)) + COALESCE(' ' + NICKNAME, '') + ', ' +  Left(FIRST_NAME, 1) + LOWER(RIGHT(FIRST_NAME, LEN(FIRST_NAME) -1)) + COALESCE(' ' + UPPER(LEFT(MIDDLE_NAME, 1)), '') AS LNF_NAME
				, O9.ORG_NAME AS ORG9_NAME
				, EX.PROFILE_STATE
				, TEST_TYPE
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
		FROM dbo.HEARING H
			INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND EX.TEST_DATE = H.TEST_DATE
											AND EX.TEST_TIME = H.TEST_TIME
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
		WHERE H.ORG2_ID = @VAR_CLIENTID
			AND H.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP

	 --SELECT * FROM #TBL_AU0145_TEMP

	 --======================================================================================================
	--  Get initial and final test STS_REC information
	INSERT INTO #TBL_AU0145_STS_REC
		SELECT	H.EMPLOYEE_ID
				, T.ROWNO
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
				, H.TEST_TYPE
				, CASE WHEN COALESCE(EX.Left_STS, 0) <> 0					THEN 1 ELSE 0 END AS LEFT_STS_BEFORE
				, CASE WHEN COALESCE(EX.Right_STS, 0) <> 0					THEN 1 ELSE 0 END AS RIGHT_STS_BEFORE
				, CASE WHEN COALESCE(EX.Left_STS, 0) + COALESCE(EX.Right_STS, 0) <> 0  THEN 1 ELSE 0 END AS STS_BEFORE
				, CASE WHEN COALESCE(EX.Left_STS, 0) <> 0	AND T.ROWNO = 1	THEN 1 ELSE 0 END AS LEFT_STS_AFTER
				, CASE WHEN COALESCE(EX.Right_STS, 0) <> 0	AND T.ROWNO = 1	THEN 1 ELSE 0 END AS RIGHT_STS_AFTER
				, CASE WHEN COALESCE(EX.Left_STS, 0) + COALESCE(EX.Right_STS, 0) <> 0 AND T.ROWNO = 1 THEN 1 ELSE 0 END AS STS_AFTER
		FROM #TBL_AU0145_TEMP T
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
									AND H.TEST_DATE + H.TEST_TIME = T.TEST_DATE_TIME
			INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EX.TEST_DATE = H.TEST_DATE
											AND EX.TEST_TIME = H.TEST_TIME
			INNER JOIN 
				(
					SELECT EMPLOYEE_ID
							, MAX(ROWNO) AS ROWNO
					FROM #TBL_AU0145_TEMP
					GROUP BY EMPLOYEE_ID
				) M ON M.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND M.ROWNO = T.ROWNO

	INSERT INTO #TBL_AU0145_STS_REC
		SELECT	H.EMPLOYEE_ID
				, T.ROWNO
				, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
				, H.TEST_TYPE
				, NULL AS LEFT_STS_BEFORE
				, NULL AS RIGHT_STS_BEFORE
				, NULL AS STS_BEFORE
				, CASE WHEN COALESCE(EX.Left_STS, 0) <> 0	THEN 1 ELSE 0 END AS LEFT_STS_AFTER
				, CASE WHEN COALESCE(EX.Right_STS, 0) <> 0	THEN 1 ELSE 0 END AS RIGHT_STS_AFTER
				, CASE WHEN COALESCE(EX.Left_STS, 0) + COALESCE(EX.Right_STS, 0) <> 0  THEN 1 ELSE 0 END AS STS_AFTER
		FROM #TBL_AU0145_TEMP T
			INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID
									AND H.TEST_DATE + H.TEST_TIME = T.TEST_DATE_TIME
			INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND	EX.TEST_DATE = H.TEST_DATE
											AND EX.TEST_TIME = H.TEST_TIME
			INNER JOIN 
				(
					SELECT EMPLOYEE_ID
							, MIN(ROWNO) AS ROWNO
					FROM #TBL_AU0145_TEMP
					WHERE TEST_TYPE <> 'X'
					GROUP BY EMPLOYEE_ID
				) M ON M.EMPLOYEE_ID = T.EMPLOYEE_ID
					AND M.ROWNO = T.ROWNO
			INNER JOIN #TBL_AU0145_STS_REC STS ON STS.EMPLOYEE_ID = T.EMPLOYEE_ID
											AND STS.ROWNO NOT IN (1)

	INSERT INTO #TBL_AU0145_FINAL
		SELECT	0 AS pk						
				, NULL AS CATEGORY				
				, T.ROWNO					
				, T.EMPLOYEE_ID	AS EXM_EMPLOYEE_ID
				, T.SECOND_ID AS CO_EMPLOYEE_ID
				, T.LNF_NAME				
				, T.ORG9_NAME				
				, T.TEST_TYPE				
				, T.TEST_DATE_TIME		
				, TF.LEFT_STS_BEFORE		
				, TF.RIGHT_STS_BEFORE		
				, TF.STS_BEFORE			
				, TF.LEFT_STS_AFTER		
				, TF.RIGHT_STS_AFTER		
				, TF.STS_AFTER				
				, NULL AS MIN_TEST_DATE_TIME	
				, NULL AS RE_TEST_DATE_TIME		
		FROM #TBL_AU0145_TEMP T
			LEFT OUTER JOIN
				(
					SELECT 	EMPLOYEE_ID
							, TEST_DATE_TIME
							, LEFT_STS_BEFORE
							, RIGHT_STS_BEFORE
							, STS_BEFORE
							, LEFT_STS_AFTER
							, RIGHT_STS_AFTER
							, STS_AFTER
					FROM #TBL_AU0145_STS_REC
				) TF ON TF.EMPLOYEE_ID = T.EMPLOYEE_ID
						AND TF.TEST_DATE_TIME = T.TEST_DATE_TIME

	-- Get MIN_TEST_DATETIME
	UPDATE F
	SET F.MIN_TEST_DATE_TIME = T.MIN_TEST_DATETIME
	FROM #TBL_AU0145_FINAL F
		INNER JOIN 
			(
				SELECT	EXM_EMPLOYEE_ID
						, MIN(ROWNO) AS ROWNO
				FROM #TBL_AU0145_FINAL
				WHERE  TEST_TYPE NOT IN ('A', 'X')
				GROUP BY EXM_EMPLOYEE_ID
			) R ON R.EXM_EMPLOYEE_ID = F.EXM_EMPLOYEE_ID
				AND R.ROWNO = F.ROWNO
			INNER JOIN
				(
					SELECT	EXM_EMPLOYEE_ID
							, MIN(TEST_DATE_TIME) AS MIN_TEST_DATETIME
					FROM #TBL_AU0145_FINAL
					WHERE STS_BEFORE = 1
					GROUP BY EXM_EMPLOYEE_ID
				) T ON T.EXM_EMPLOYEE_ID = R.EXM_EMPLOYEE_ID

	--  Get RE_TEST_DATE_TIME
	UPDATE F
	SET F.RE_TEST_DATE_TIME = R.RE_TEST_DATETIME
	FROM #TBL_AU0145_FINAL F
		INNER JOIN
			(
				SELECT	EXM_EMPLOYEE_ID
						, MAX(TEST_DATE_TIME) AS RE_TEST_DATETIME
						, MIN(ROWNO) AS ROWNO
				FROM #TBL_AU0145_FINAL
				WHERE  TEST_TYPE NOT IN ('A', 'X')
				GROUP BY EXM_EMPLOYEE_ID
			) R ON R.EXM_EMPLOYEE_ID = F.EXM_EMPLOYEE_ID
				AND R.ROWNO = F.ROWNO

	UPDATE #TBL_AU0145_FINAL
	SET Category = 'STS Not Retested', pk = 1
	WHERE (MIN_TEST_DATE_TIME IS NOT NULL AND RE_TEST_DATE_TIME IS NULL)
		OR (MIN_TEST_DATE_TIME IS NULL AND RE_TEST_DATE_TIME IS NULL AND ROWNO = 1 AND (STS_BEFORE = 1 OR STS_AFTER = 1))

	UPDATE #TBL_AU0145_FINAL
	SET Category = 'STS Confirmed by Retest', pk = 2
	WHERE (MIN_TEST_DATE_TIME IS NOT NULL AND RE_TEST_DATE_TIME IS NOT NULL AND STS_AFTER = 1)
		OR (COALESCE(STS_BEFORE, 0) = 0 AND RE_TEST_DATE_TIME IS NOT NULL AND STS_AFTER = 1)

	UPDATE #TBL_AU0145_FINAL
	SET Category = 'Retested, STS Not Confirmed', pk = 3
	WHERE (MIN_TEST_DATE_TIME IS NOT NULL AND RE_TEST_DATE_TIME IS NOT NULL)
		AND STS_AFTER = 0

	INSERT INTO #DataToExport_STS_RETEST
		SELECT	'pk'					
				+ ',CATEGORY'
				+ ',EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',DEPT'
				+ ',MIN_TEST_DATE_TIME'
				+ ',RE_TEST_DATE_TIME'

	INSERT INTO #DataToExport_STS_RETEST
		SELECT	COALESCE('"' + CONVERT(VARCHAR(5), pk) + '"', '""') + ','
				+ COALESCE('"' + CATEGORY + '"', '""') + ','			
				+ COALESCE('"' + EXM_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + CO_EMPLOYEE_ID + '"', '""') + ','			
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','			
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','			
				+ COALESCE('"' + DEPT + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), MIN_TEST_DATE_TIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, MIN_TEST_DATE_TIME)) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), RE_TEST_DATE_TIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, RE_TEST_DATE_TIME)) + '"', '""') AS LINE
		FROM
		(
			SELECT	pk					
					, CATEGORY			
					, EXM_EMPLOYEE_ID
					, CO_EMPLOYEE_ID			
					, LNF_NAME			
					, ORG9_NAME			
					, (SELECT Description FROM dbo.uf_EXM_ParticipantDepartment(EXM_EMPLOYEE_ID, MIN_TEST_DATE_TIME) ) AS DEPT
					, MIN_TEST_DATE_TIME
					, RE_TEST_DATE_TIME	
			FROM #TBL_AU0145_FINAL
			WHERE pk > 0
		) X
		ORDER BY PK, LNF_NAME

	-- SELECT * FROM #DataToExport_STS_RETEST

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
		FROM #DataToExport_STS_RETEST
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


	--======================================================================================================================================================================================================
	--  AU0150 Non-Age Adjusted Shifts
	--======================================================================================================================================================================================================
	SET @ReportName = 'NON_AGE_ADJUSTED_SHIFTS'

	IF OBJECT_ID('tempdb..#TBL_AU0150_FINAL') IS NOT NULL
		DROP TABLE #TBL_AU0150_FINAL

	CREATE TABLE #TBL_AU0150_FINAL
	(
		EMPLOYEE_ID						VARCHAR(25)
		, SECOND_ID						VARCHAR(25)
		, LNF_NAME						VARCHAR(200)
		, ORG9_NAME						VARCHAR(50)
		, DEPT							VARCHAR(50)
		, TEST_DATE_TIME				DATETIME
		, Right_10dB_Change				DEC(7,2)
		, Left_10dB_Change				DEC(7,2)
		, Right_10dB_Change_Age_Corr	DEC(7,2)
		, Left_10dB_Change_Age_Corr		DEC(7,2)
	)

	IF OBJECT_ID('tempdb..#DataToExport_NON_AGE_ADJUSTED_SHIFTS') IS NOT NULL
			DROP TABLE #DataToExport_NON_AGE_ADJUSTED_SHIFTS

	CREATE TABLE #DataToExport_NON_AGE_ADJUSTED_SHIFTS
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_AU0150_FINAL
		SELECT  T.EMPLOYEE_ID
				, T.SECOND_ID
				, T.LNF_NAME
				, T.ORG9_NAME
				, PT.DESCRIPTION AS DEPT
				, T.TEST_DATE_TIME
				, T.Right_10dB_Change
				, T.Left_10dB_Change
				, T.Right_10dB_Change_Age_Corr
				, T.Left_10dB_Change_Age_Corr
		FROM
		(
			SELECT  ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.EMPLOYEE_ID
					, P.SECOND_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + LEFT(P.MIDDLE_NAME, 1), '') + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
					, O9.ORG_NAME AS ORG9_NAME
					, (SELECT TASK_ID FROM dbo.uf_EXM_ParticipantDepartment(H.EMPLOYEE_ID, GETDATE())) AS DEPT_ID
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, EX.Right_10dB_Change
					, EX.Left_10dB_Change
					, EX.Right_10dB_Change_Age_Corr
					, EX.Left_10dB_Change_Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND EX.TEST_DATE = H.TEST_DATE
												AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = H.EMPLOYEE_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
			WHERE H.ORG2_ID = @VAR_CLIENTID
				AND H.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP
		) T
			LEFT OUTER JOIN dbo.TASKDEF AS PT ON PT.TASK_ID = T.DEPT_ID
		WHERE ROWNO = 1
			AND Left_10dB_Change_Age_Corr < 10 
			AND Right_10dB_Change_Age_Corr < 10
			AND (Left_10dB_Change > 10 OR Right_10dB_Change > 10)
	ORDER BY LNF_NAME

	--SELECT * FROM #TBL_AU0150_FINAL

	INSERT INTO #DataToExport_NON_AGE_ADJUSTED_SHIFTS
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',DEPT'
				+ ',TEST_DATE_TIME'
				+ ',Right_10dB_Change'
				+ ',Left_10dB_Change'
				+ ',Right_10dB_Change_Age_Corr'
				+ ',Left_10dB_Change_Age_Corr' AS LINE
		UNION ALL
		SELECT	COALESCE('"' + EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + SECOND_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + DEPT + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TEST_DATE_TIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TEST_DATE_TIME)) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), Right_10dB_Change) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), Left_10dB_Change) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), Right_10dB_Change_Age_Corr) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), Left_10dB_Change_Age_Corr) + '"', '""') AS LINE
		FROM #TBL_AU0150_FINAL

	--SELECT * FROM #DataToExport_NON_AGE_ADJUSTED_SHIFTS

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
		FROM #DataToExport_NON_AGE_ADJUSTED_SHIFTS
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


	--======================================================================================================================================================================================================
	--  AU0090 Employees Not Tested
	--======================================================================================================================================================================================================
	SET @ReportName = 'NOT_TESTED'

	IF OBJECT_ID('tempdb..#TBL_AU0090_TEMP') IS NOT NULL
		DROP TABLE #TBL_AU0090_TEMP

	CREATE TABLE #TBL_AU0090_TEMP
	(
		EXM_EMPLOYEE_ID		VARCHAR(25)
		, CO_EMPLOYEE_ID	VARCHAR(25)
		, LNF_NAME			VARCHAR(200)
		, ORG9_NAME			VARCHAR(50)
		, POS_DESCRIPTION	VARCHAR(50)
		, BIRTH_DATE		DATETIME
		, HIRE_DATE			DATETIME
		, GENDER			VARCHAR(6)
		, TEST_DATE_TIME	DATETIME
	)

	IF OBJECT_ID('tempdb..#DataToExport_NOT_TESTED') IS NOT NULL
		DROP TABLE #DataToExport_NOT_TESTED

	CREATE TABLE #DataToExport_NOT_TESTED
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_AU0090_TEMP
		SELECT	EMPLOYEE_ID AS EXM_EMPLOYEE_ID
				, SECOND_ID	AS CO_EMPLOYEE_ID
				, LNF_NAME
				, ORG9_NAME
				, PP.DESCRIPTION AS POS_DESCRIPTION
				, BIRTH_DATE
				, HIRE_DATE
				, GENDER
				, TEST_DATE_TIME
		FROM
		(
			SELECT	P.EMPLOYEE_ID
					, P.SECOND_ID
					, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
					, O9.ORG_NAME AS ORG9_NAME
					, (SELECT POSITION_ID FROM dbo.uf_EXM_ParticipantPosition(P.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME)) AS POS_ID
					, P.BIRTH_DATE
					, P.CURRENT_START_DATE AS HIRE_DATE
					, P.GENDER
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
			FROM	dbo.PERSONNEL P
				INNER JOIN dbo.HEARING H ON H.EMPLOYEE_ID = P.EMPLOYEE_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = H.ORG9_ID
			WHERE P.ORG2_ID = @VAR_CLIENTID
				AND P.EMPLOYMENT_STATUS = 'Active'
				AND P.MARITAL_STATUS = 'Yes'
		) T
			LEFT OUTER JOIN dbo.POSITIONDEF AS PP ON PP.POSITION_ID = T.POS_ID
		WHERE ROWNO = 1
			AND TEST_DATE_TIME BETWEEN DATEADD(YEAR, DATEDIFF(YEAR, 0, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) - 1, 0)
									AND DATEADD(YEAR, DATEDIFF(YEAR, 0, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), -1)
	ORDER BY LNF_NAME

	INSERT INTO #DataToExport_NOT_TESTED
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',POS_DESCRIPTION'
				+ ',BIRTH_DATE'
				+ ',HIRE_DATE'
				+ ',GENDER'
				+ ',TEST_DATE_TIME' AS LINE

		UNION ALL
		SELECT	COALESCE('"' + EXM_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + CO_EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + POS_DESCRIPTION + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), BIRTH_DATE, 121) + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), HIRE_DATE, 121) + '"', '""') + ','
				+ COALESCE('"' + GENDER + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TEST_DATE_TIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TEST_DATE_TIME)) + '"', '""') AS LINE
		FROM #TBL_AU0090_TEMP

	--SELECT * FROM #DataToExport_NOT_TESTED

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
		FROM #DataToExport_NOT_TESTED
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

	--======================================================================================================================================================================================================
	--  MP3570 Medical Clearance Listing
	--======================================================================================================================================================================================================
	SET @ReportName = 'MED_CLEARANCE_LISTING'

	IF OBJECT_ID('tempdb..#TBL_MP_3570_FINAL') IS NOT NULL
		DROP TABLE #TBL_MP_3570_FINAL

	CREATE TABLE #TBL_MP_3570_FINAL
	(
		EMPLOYEE_ID					VARCHAR(25)
		, SECOND_ID					VARCHAR(25)
		, LNF_NAME					VARCHAR(255)
		, ORG9_NAME					VARCHAR(50)
		, ITEMTYPE					VARCHAR(50)
		, TESTDATETIME				DATETIME
		, ClearanceLevelTitle		VARCHAR(100)
	)

	IF OBJECT_ID('tempdb..#DataToExport_MED_CLEARANCE') IS NOT NULL
		DROP TABLE #DataToExport_MED_CLEARANCE

	CREATE TABLE #DataToExport_MED_CLEARANCE
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	--	1.	Collect all the clearance results for the candidate exams
	INSERT INTO #TBL_MP_3570_FINAL
		SELECT	C.EMPLOYEE_ID				AS EMPLOYEE_ID
				, P.SECOND_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
				, O9.ORG_NAME				AS ORG9_NAME				
				, CASE WHEN C.Level_ID = 8 THEN 'No Clearance' ELSE 'Clearance' END AS ItemType
				, C.TEST_DATE + C.TEST_TIME AS TestDateTime
				, CASE	WHEN C.Status IN ('NEW','INIT') OR C.Status IS NULL THEN 'Pending'
						WHEN C.Status IN ('RULES','PLHCP','PHYS') THEN 'Pending Review'
						ELSE CL.TITLE END	AS ClearanceLevelTitle
			FROM dbo.EXM_Clearance C
				INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Level_ID = C.Level_ID
													AND CL.Review_Category_ID = C.Review_Category_ID
				INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
				INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = C.ORG2_ID
				LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = C.ORG9_ID
				LEFT OUTER JOIN 
					(
						SELECT	EMPLOYEE_ID
								, TEST_DATE + TEST_TIME AS TEST_DATETIME
								, MAX(Review_Date) AS Date_Completed
						FROM dbo.EXM_MedicalReviewFindings
						WHERE Review_Category_ID = 2
						GROUP BY EMPLOYEE_ID
								, TEST_DATE + TEST_TIME
					) MRF ON MRF.EMPLOYEE_ID = C.EMPLOYEE_ID
						AND MRF.TEST_DATETIME = C.Test_Date + C.Test_Time
			WHERE C.ORG2_ID = @VAR_CLIENTID
				AND C.TEST_DATE BETWEEN @VAR_START AND @VAR_STOP
				AND	C.Review_Category_ID = 2
		ORDER BY P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '')

	INSERT INTO #DataToExport_MED_CLEARANCE
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',ORG9_NAME'
				+ ',ITEMTYPE'
				+ ',TESTDATETIME'
				+ ',ClearanceLevelTitle'  AS LINE

		UNION ALL

		SELECT	COALESCE('"' + EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + SECOND_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + ITEMTYPE + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TESTDATETIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TESTDATETIME)) + '"', '""') + ','
				+ COALESCE('"' + ClearanceLevelTitle + '"', '""') AS LINE
		FROM #TBL_MP_3570_FINAL

	-- SELECT * FROM #DataToExport_MED_CLEARANCE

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
		FROM #DataToExport_MED_CLEARANCE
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


	--======================================================================================================================================================================================================
	--  MP3010 Medical Clearance Alpha
	--======================================================================================================================================================================================================
	SET @ReportName = 'MED_CLEARANCE_ALPHA'

	IF OBJECT_ID('tempdb..#TBL_MP3010_FINAL') IS NOT NULL
		DROP TABLE #TBL_MP3010_FINAL

	CREATE TABLE #TBL_MP3010_FINAL
	(
		EMPLOYEE_ID			VARCHAR(25)
		, SECOND_ID			VARCHAR(25)
		, LNF_NAME			VARCHAR(200)
		, GENDER			VARCHAR(6)
		, TESTDATETIME		DATETIME
		, ORG9_NAME			VARCHAR(50)
		, DESCRIPTION		VARCHAR(25)
		, CLEARANCE_TITLE	VARCHAR(25)
		, SOURCE_NAME		VARCHAR(25)
		, Clearance_Text	VARCHAR(8000)
	)

	IF OBJECT_ID('tempdb..#DataToExport_MED_CLEARANCE_ALPHA') IS NOT NULL
		DROP TABLE #DataToExport_MED_CLEARANCE_ALPHA

	CREATE TABLE #DataToExport_MED_CLEARANCE_ALPHA
	(
		Sort	INT IDENTITY
		, Line	VARCHAR(MAX)
	)

	INSERT INTO #TBL_MP3010_FINAL
		SELECT	C.EMPLOYEE_ID
				, P.SECOND_ID
				, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
				, P.GENDER
				, C.TEST_DATE + C.Test_Time AS TESTDATETIME
				, O9.ORG_NAME AS ORG9_NAME
				, EO.DESCRIPTION
				, CASE WHEN C.Status <> 'COMPL' THEN 'Pending' ELSE CL.Title END AS CLEARANCE_TITLE
				, CASE	WHEN B.SOURCE_TYPE  = '3RD_PARTY' THEN '3rd Party'
						WHEN B.SOURCE_TYPE = 'CLIENT' THEN 'Client'
						WHEN B.SOURCE_TYPE = 'CLINIC' THEN 'Clinic'
						WHEN B.SOURCE_TYPE IN ('LAB', 'OTHER', 'UNIT', 'ONLINE') THEN 'Examinetics'
						ELSE NULL END AS SOURCE_NAME
				, CL.Clearance_Text
		FROM dbo.EXM_CLEARANCE C
			INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.LEVEL_ID = C.LEVEL_ID
												AND CL.Review_Category_ID = C.Review_Category_ID
			INNER JOIN dbo.EXM_Options EO ON EO.option_id = C.Review_Category_ID
										AND EO.option_type = 'MED_RVW_CATEGORIES'
			INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.EMPLOYEE_ID
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
			LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = C.ORG9_ID
		WHERE C.Org2_ID = @VAR_CLIENTID
			AND C.Test_Date BETWEEN @VAR_START AND @VAR_STOP
		ORDER BY	LNF_NAME

	--SELECT * FROM #TBL_MP3010_FINAL

	INSERT INTO #DataToExport_MED_CLEARANCE_ALPHA
		SELECT	'EXM_EMPLOYEE_ID'
				+ ',CO_EMPLOYEE_ID'
				+ ',LNF_NAME'
				+ ',GENDER'
				+ ',TESTDATETIME'
				+ ',ORG9_NAME'
				+ ',DESCRIPTION'
				+ ',CLEARANCE_TITLE'
				+ ',SOURCE_NAME'
				+ ',Clearance_Text'  AS LINE
		UNION ALL

		SELECT	COALESCE('"' + EMPLOYEE_ID + '"', '""') + ','
				+ COALESCE('"' + SECOND_ID + '"', '""') + ','
				+ COALESCE('"' + LNF_NAME + '"', '""') + ','
				+ COALESCE('"' + GENDER + '"', '""') + ','
				+ COALESCE('"' + CONVERT(VARCHAR(10), TESTDATETIME, 121) + ' ' + CONVERT(VARCHAR(5), CONVERT(TIME, TESTDATETIME)) + '"', '""') + ','
				+ COALESCE('"' + ORG9_NAME + '"', '""') + ','
				+ COALESCE('"' + DESCRIPTION + '"', '""') + ','
				+ COALESCE('"' + CLEARANCE_TITLE + '"', '""') + ','
				+ COALESCE('"' + SOURCE_NAME + '"', '""') + ','
				+ COALESCE('"' + Clearance_Text + '"', '""') AS LINE
		FROM #TBL_MP3010_FINAL

	-- SELECT * FROM #DataToExport_MED_CLEARANCE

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
		FROM #DataToExport_MED_CLEARANCE_ALPHA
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


