
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_EVENTID		VARCHAR(20)
DECLARE @PARM_BATCHID		VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_GROUP			VARCHAR(20)

SET @PARM_CLIENTID = '161172'
--SET @PARM_FACILITYID = '233223'
SET @PARM_ONE_FACILITY = '9999'
SET @PARM_EVENTID = '714817'

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_EVENTID'))
DROP TABLE #TBL_EVENTID;

CREATE TABLE #TBL_EVENTID
(
	EMPLOYEE_ID				VARCHAR(25)
	, ORG2_ID				VARCHAR(12)
	, ORG9_ID				VARCHAR(12)
	, EVENT_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_NAME				VARCHAR(100)
	, TEST_RESULT_PRINT		VARCHAR(100)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	EMPLOYEE_ID				VARCHAR(25)
	, ORG2_ID				VARCHAR(12)
	, ORG9_ID				VARCHAR(12)
	, EVENT_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_NAME				VARCHAR(100)
	, TEST_RESULT_PRINT		VARCHAR(100)
)

IF OBJECT_ID('tempdb..#TBL_FINAL') IS NOT NULL
	DROP TABLE #TBL_FINAL

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID					VARCHAR(25)
	, ORG2_ID					VARCHAR(12)
	, ORG9_ID					VARCHAR(12)
	, EVENT_ID					VARCHAR(20)
	, TEST_DATE					DATETIME
	, [Color Discrimination]	VARCHAR(MAX)
	, [Corrected Far]			VARCHAR(MAX)
	, [Corrected Near]			VARCHAR(MAX)
	, [Corrective Lenses]		VARCHAR(MAX)
	, [Far Both Acuity]			VARCHAR(MAX)
	, [Far Lateral Phoria]		VARCHAR(MAX)
	, [Far Left Acuity]			VARCHAR(MAX)
	, [Far Right Acuity]		VARCHAR(MAX)
	, [Far Vertical Phoria]		VARCHAR(MAX)
	, [Jaeger Left Corr]		VARCHAR(MAX)
	, [Jaeger Left UnCor]		VARCHAR(MAX)
	, [Jaeger Right Corr]		VARCHAR(MAX)
	, [Jaeger Right UnCor]		VARCHAR(MAX)
	, [Near Both Acuity]		VARCHAR(MAX)
	, [Near Left Acuity]		VARCHAR(MAX)
	, [Near Right Acuity]		VARCHAR(MAX)
	, [Peripheral Both Eye]		VARCHAR(MAX)
	, [Peripheral Left Eye]		VARCHAR(MAX)
	, [Peripheral Right Eye]	VARCHAR(MAX)
	, [Stereo Depth]			VARCHAR(MAX)
	, [TISC Blue]				VARCHAR(MAX)
	, [TISC Green]				VARCHAR(MAX)
	, [TISC Red]				VARCHAR(MAX)
	, [TISC Yellow]				VARCHAR(MAX)
	, [Tonometry Left]			VARCHAR(MAX)
	, [Tonometry Right]			VARCHAR(MAX)
)

IF @PARM_EVENTID IS NOT NULL
BEGIN
	INSERT INTO #TBL_EVENTID 
		SELECT	EMPLOYEE_ID
				, ORG2_ID	
				, ORG9_ID
				, EVENT_ID				
				, TEST_DATE
				, TEST_NAME
				, TEST_RESULT_PRINT
		FROM
		(
			SELECT	EMPLOYEE_ID
					, ORG2_ID	
					, ORG9_ID
					, EVENT_ID				
					, TEST_DATE
					, TEST_NAME
					, CASE	WHEN CHARINDEX('Jaeger', TEST_NAME) > 0
							THEN CASE WHEN TEST_RESULT_PRINT = '0.0'  THEN TEST_RESULT_PRINT + '|Fail' ELSE TEST_RESULT_PRINT + '|Pass' END
							ELSE TEST_RESULT_PRINT + COALESCE(' ' + UNIT_ID, '') + COALESCE('|' + TEST_RANGE_CODE, '') END AS TEST_RESULT_PRINT
			FROM dbo.EXM_VISIONTESTS 

			UNION ALL
			SELECT	EMPLOYEE_ID
					, ORG2_ID	
					, ORG9_ID
					, EVENT_ID				
					, TEST_DATE
					, TEST_NAME
					, MIN(TEST_RESULT_PRINT) AS TEST_RESULT_PRINT
			FROM
			(
				SELECT	DISTINCT EMPLOYEE_ID
						, ORG2_ID	
						, ORG9_ID
						, EVENT_ID				
						, TEST_DATE
						, CASE WHEN TEST_GROUP LIKE 'Far Vision%' THEN 'Corrected Far' 
								WHEN TEST_GROUP LIKE 'Near Vision%' THEN 'Corrected Near' END AS TEST_NAME
						, CASE WHEN TEST_GROUP LIKE 'Far Vision%' AND CHARINDEX('Uncorrected', TEST_GROUP) > 0 THEN 'Uncorrected' 
								WHEN TEST_GROUP LIKE 'Near Vision%' AND CHARINDEX('Uncorrected', TEST_GROUP) > 0 THEN 'Uncorrected'
								WHEN TEST_GROUP LIKE 'Far Vision%' AND CHARINDEX('Corrected', TEST_GROUP) > 0 THEN 'Corrected' 
								WHEN TEST_GROUP LIKE 'Near Vision%' AND CHARINDEX('Corrected', TEST_GROUP) > 0 THEN 'Corrected' END AS TEST_RESULT_PRINT
				FROM dbo.EXM_VISIONTESTS 
				WHERE (TEST_GROUP LIKE 'Far Vision%' OR TEST_GROUP LIKE 'Near Vision%')
			) C
			GROUP BY EMPLOYEE_ID
					, ORG2_ID	
					, ORG9_ID
					, EVENT_ID				
					, TEST_DATE
					, TEST_NAME
	) X
	WHERE ORG2_ID = @PARM_CLIENTID
		--AND (((COALESCE(ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) OR (COALESCE(ORG9_ID, '10000') IN (@PARM_FACILITYID))) AND @PARM_CLIENTID <> '102433')
		--	OR @PARM_CLIENTID = '102433') --REPUBLIC SERVICES-INJURY MGT
		AND EVENT_ID = @PARM_EVENTID

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO #TBL_TEMP
			SELECT EMPLOYEE_ID, ORG2_ID, ORG9_ID, EVENT_ID, TEST_DATE, TEST_NAME, TEST_RESULT_PRINT
			FROM #TBL_EVENTID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_TEMP
			SELECT EMPLOYEE_ID, ORG2_ID, ORG9_ID, EVENT_ID, TEST_DATE, TEST_NAME, TEST_RESULT_PRINT
			FROM #TBL_EVENTID
	END
END
ELSE
BEGIN
	SELECT	EMPLOYEE_ID
			, ORG2_ID	
			, ORG9_ID
			, EVENT_ID				
			, TEST_DATE
			, TEST_NAME
			, TEST_RESULT_PRINT
	FROM
	(
		SELECT	EMPLOYEE_ID
				, ORG2_ID	
				, ORG9_ID
				, EVENT_ID				
				, TEST_DATE
				, TEST_NAME
				, CASE	WHEN CHARINDEX('Jaeger', TEST_NAME) > 0
						THEN CASE WHEN TEST_RESULT_PRINT = '0.0'  THEN TEST_RESULT_PRINT + '|Fail' ELSE TEST_RESULT_PRINT + '|Pass' END
						ELSE TEST_RESULT_PRINT + COALESCE(' ' + UNIT_ID, '') + COALESCE('|' + TEST_RANGE_CODE, '') END AS TEST_RESULT_PRINT
		FROM dbo.EXM_VISIONTESTS 

		UNION ALL
		SELECT	EMPLOYEE_ID
				, ORG2_ID	
				, ORG9_ID
				, EVENT_ID				
				, TEST_DATE
				, TEST_NAME
				, MIN(TEST_RESULT_PRINT) AS TEST_RESULT_PRINT
		FROM
		(
			SELECT	DISTINCT EMPLOYEE_ID
					, ORG2_ID	
					, ORG9_ID
					, EVENT_ID				
					, TEST_DATE
					, CASE WHEN TEST_GROUP LIKE 'Far Vision%' THEN 'Corrected Far' 
							WHEN TEST_GROUP LIKE 'Near Vision%' THEN 'Corrected Near' END AS TEST_NAME
					, CASE WHEN TEST_GROUP LIKE 'Far Vision%' AND CHARINDEX('Uncorrected', TEST_GROUP) > 0 THEN 'Uncorrected' 
							WHEN TEST_GROUP LIKE 'Near Vision%' AND CHARINDEX('Uncorrected', TEST_GROUP) > 0 THEN 'Uncorrected'
							WHEN TEST_GROUP LIKE 'Far Vision%' AND CHARINDEX('Corrected', TEST_GROUP) > 0 THEN 'Corrected' 
							WHEN TEST_GROUP LIKE 'Near Vision%' AND CHARINDEX('Corrected', TEST_GROUP) > 0 THEN 'Corrected' END AS TEST_RESULT_PRINT
			FROM dbo.EXM_VISIONTESTS 
			WHERE (TEST_GROUP LIKE 'Far Vision%' OR TEST_GROUP LIKE 'Near Vision%')
		) C
		GROUP BY EMPLOYEE_ID
				, ORG2_ID	
				, ORG9_ID
				, EVENT_ID				
				, TEST_DATE
				, TEST_NAME
	) X
	WHERE ORG2_ID = @PARM_CLIENTID
		--AND (((COALESCE(ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) OR (COALESCE(ORG9_ID, '10000') IN (@PARM_FACILITYID))) AND @PARM_CLIENTID <> '102433')
		--	OR @PARM_CLIENTID = '102433') --REPUBLIC SERVICES-INJURY MGT
		AND TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
END

--select * from #TBL_TEMP
INSERT INTO #TBL_FINAL
	SELECT	EMPLOYEE_ID
			, ORG2_ID	
			, ORG9_ID
			, EVENT_ID				
			, TEST_DATE
			, [Color Discrimination]
			, [Corrected Far]
			, [Corrected Near]
			, CASE WHEN [Corrected Far] = 'Corrected' AND [Corrected Near] = 'Corrected' THEN 'Corrected' ELSE 'Uncorrected' END AS [Corrective Lenses]
			, [Far Both Acuity]
			, [Far Lateral Phoria]
			, [Far Left Acuity]
			, [Far Right Acuity]
			, [Far Vertical Phoria]
			, [Jaeger Left Corr]
			, [Jaeger Left UnCor]
			, [Jaeger Right Corr]
			, [Jaeger Right UnCor]
			, [Near Both Acuity]
			, [Near Left Acuity]
			, [Near Right Acuity]
			, [Peripheral Both Eye]
			, [Peripheral Left Eye]
			, [Peripheral Right Eye]
			, [Stereo Depth]
			, [TISC Blue]
			, [TISC Green]
			, [TISC Red]
			, [TISC Yellow]
			, [Tonometry Left]
			, [Tonometry Right]
	FROM
	(
		SELECT	EMPLOYEE_ID
				, ORG2_ID	
				, ORG9_ID
				, EVENT_ID				
				, TEST_DATE
				, TEST_NAME
				, TEST_RESULT_PRINT
		FROM #TBL_TEMP
	)T1
	PIVOT (MAX(TEST_RESULT_PRINT) FOR TEST_NAME IN ([Color Discrimination]
													, [Corrected Far]
													, [Corrected Near]
													, [Corrective Lenses]
													, [Far Both Acuity]
													, [Far Lateral Phoria]
													, [Far Left Acuity]
													, [Far Right Acuity]
													, [Far Vertical Phoria]
													, [Jaeger Left Corr]
													, [Jaeger Left UnCor]
													, [Jaeger Right Corr]
													, [Jaeger Right UnCor]
													, [Near Both Acuity]
													, [Near Left Acuity]
													, [Near Right Acuity]
													, [Peripheral Both Eye]
													, [Peripheral Left Eye]
													, [Peripheral Right Eye]
													, [Stereo Depth]
													, [TISC Blue]
													, [TISC Green]
													, [TISC Red]
													, [TISC Yellow]
													, [Tonometry Left]
													, [Tonometry Right])) AS T2	
--select * from #TBL_FINAL

SELECT	T.EMPLOYEE_ID
		, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
		, O2.USE_ID
		, CASE WHEN O2.USE_ID = 'EID' THEN  REPLICATE('0', 9-Len(SECOND_ID)) + SECOND_ID
			WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID	
			WHEN O2.USE_ID = 'NONE' THEN ''
			ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
		, T.ORG2_ID	
		, O2.ORG_NAME AS ORG2_NAME
		, T.ORG9_ID
		, O9.ORG_NAME AS ORG9_NAME
		, EVENT_ID				
		, TEST_DATE
		, CASE WHEN CHARINDEX('|', [Color Discrimination]) = 0 THEN [Color Discrimination]
			WHEN SUBSTRING([Color Discrimination], CHARINDEX('|', [Color Discrimination]) + 1, LEN([Color Discrimination]) - CHARINDEX('|', [Color Discrimination])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Color Discrimination], 1, CHARINDEX('|', [Color Discrimination]) - 1) + ')' END AS [Color Discrimination]
		, CASE WHEN [Corrected Far] = 'Corrected' THEN 'Yes' ELSE 'No' END AS [Corrected Far]
		, CASE WHEN [Corrected Near] = 'Corrected' THEN 'Yes' ELSE 'No' END AS [Corrected Near]
		, CASE WHEN [Corrective Lenses] = 'Corrected' THEN 'Yes' ELSE 'No' END AS [Corrective Lenses]
		, CASE WHEN CHARINDEX('|', [Far Both Acuity]) = 0 THEN [Far Both Acuity]
			WHEN SUBSTRING([Far Both Acuity], CHARINDEX('|', [Far Both Acuity]) + 1, LEN([Far Both Acuity]) - CHARINDEX('|', [Far Both Acuity])) IN ('WithinRange', 'Undetermined')
			THEN SUBSTRING([Far Both Acuity], 1, CHARINDEX('|', [Far Both Acuity]) - 1) ELSE 'Fail (' + SUBSTRING([Far Both Acuity], 1, CHARINDEX('|', [Far Both Acuity]) - 1) + ')' END AS [Far Both Acuity]
		, CASE WHEN CHARINDEX('|', [Far Left Acuity]) = 0 THEN [Far Left Acuity]
			WHEN SUBSTRING([Far Left Acuity], CHARINDEX('|', [Far Left Acuity]) + 1, LEN([Far Left Acuity]) - CHARINDEX('|', [Far Left Acuity])) IN ('WithinRange', 'Undetermined')
			THEN SUBSTRING([Far Left Acuity], 1, CHARINDEX('|', [Far Left Acuity]) - 1) ELSE 'Fail (' + SUBSTRING([Far Left Acuity], 1, CHARINDEX('|', [Far Left Acuity]) - 1) + ')' END AS [Far Left Acuity]
		, CASE WHEN CHARINDEX('|', [Far Right Acuity]) = 0 THEN [Far Right Acuity]
			WHEN SUBSTRING([Far Right Acuity], CHARINDEX('|', [Far Right Acuity]) + 1, LEN([Far Right Acuity]) - CHARINDEX('|', [Far Right Acuity])) IN ('WithinRange', 'Undetermined')
			THEN SUBSTRING([Far Right Acuity], 1, CHARINDEX('|', [Far Right Acuity]) - 1) ELSE 'Fail (' + SUBSTRING([Far Right Acuity], 1, CHARINDEX('|', [Far Right Acuity]) - 1) + ')' END AS [Far Right Acuity]
		, CASE WHEN CHARINDEX('|', [Near Both Acuity]) = 0 THEN [Near Both Acuity]
			WHEN SUBSTRING([Near Both Acuity], CHARINDEX('|', [Near Both Acuity]) + 1, LEN([Near Both Acuity]) - CHARINDEX('|', [Near Both Acuity])) IN ('WithinRange', 'Undetermined')
			THEN SUBSTRING([Near Both Acuity], 1, CHARINDEX('|', [Near Both Acuity]) - 1) ELSE 'Fail (' + SUBSTRING([Near Both Acuity], 1, CHARINDEX('|', [Near Both Acuity]) - 1) + ')' END AS [Near Both Acuity]
		, CASE WHEN CHARINDEX('|', [Near Left Acuity]) = 0 THEN [Near Left Acuity]
			WHEN SUBSTRING([Near Left Acuity], CHARINDEX('|', [Near Left Acuity]) + 1, LEN([Near Left Acuity]) - CHARINDEX('|', [Near Left Acuity])) IN ('WithinRange', 'Undetermined')
			THEN SUBSTRING([Near Left Acuity], 1, CHARINDEX('|', [Near Left Acuity]) - 1) ELSE 'Fail (' + SUBSTRING([Near Left Acuity], 1, CHARINDEX('|', [Near Left Acuity]) - 1) + ')' END AS [Near Left Acuity]
		, CASE WHEN CHARINDEX('|', [Near Right Acuity]) = 0 THEN [Near Right Acuity]
			WHEN SUBSTRING([Near Right Acuity], CHARINDEX('|', [Near Right Acuity]) + 1, LEN([Near Right Acuity]) - CHARINDEX('|', [Near Right Acuity])) IN ('WithinRange', 'Undetermined')
			THEN SUBSTRING([Near Right Acuity], 1, CHARINDEX('|', [Near Right Acuity]) - 1) ELSE 'Fail (' + SUBSTRING([Near Right Acuity], 1, CHARINDEX('|', [Near Right Acuity]) - 1) + ')' END AS [Near Right Acuity]
		, CASE WHEN CHARINDEX('|', [Far Lateral Phoria]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Far Lateral Phoria], CHARINDEX('|', [Far Lateral Phoria]) + 1, LEN([Far Lateral Phoria]) - CHARINDEX('|', [Far Lateral Phoria])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Far Lateral Phoria], 1, CHARINDEX('|', [Far Lateral Phoria]) - 1) + ')' END AS [Far Lateral Phoria]
		, CASE WHEN CHARINDEX('|', [Far Vertical Phoria]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Far Vertical Phoria], CHARINDEX('|', [Far Vertical Phoria]) + 1, LEN([Far Vertical Phoria]) - CHARINDEX('|', [Far Vertical Phoria])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Far Vertical Phoria], 1, CHARINDEX('|', [Far Vertical Phoria]) - 1) + ')' END AS [Far Vertical Phoria]

		, CASE	WHEN [Jaeger Left Corr] IS NULL THEN ''
				WHEN SUBSTRING([Jaeger Left Corr], CHARINDEX('|', [Jaeger Left Corr]) + 1, LEN([Jaeger Left Corr]) - CHARINDEX('|', [Jaeger Left Corr])) = 'Pass'
				THEN 'Passed (' + LEFT([Jaeger Left Corr], CHARINDEX('|', [Jaeger Left Corr]) - 1) + ')'
				ELSE 'Fail' END AS [Jaeger Left Corr]
		, CASE	WHEN [Jaeger Left UnCor] IS NULL THEN ''
				WHEN SUBSTRING([Jaeger Left UnCor], CHARINDEX('|', [Jaeger Left UnCor]) + 1, LEN([Jaeger Left UnCor]) - CHARINDEX('|', [Jaeger Left UnCor])) = 'Pass'
				THEN 'Passed (' + LEFT([Jaeger Left UnCor], CHARINDEX('|', [Jaeger Left UnCor]) - 1) + ')'
				ELSE 'Fail' END AS [Jaeger Left UnCor]
		, CASE	WHEN [Jaeger Right Corr] IS NULL THEN ''
				WHEN SUBSTRING([Jaeger Right Corr], CHARINDEX('|', [Jaeger Right Corr]) + 1, LEN([Jaeger Right Corr]) - CHARINDEX('|', [Jaeger Right Corr])) = 'Pass'
				THEN 'Passed (' +  LEFT([Jaeger Right Corr], CHARINDEX('|', [Jaeger Right Corr]) - 1) + ')'
				ELSE 'Fail' END AS [Jaeger Right Corr]
		, CASE	WHEN [Jaeger Right UnCor] IS NULL THEN ''
				WHEN SUBSTRING([Jaeger Right UnCor], CHARINDEX('|', [Jaeger Right UnCor]) + 1, LEN([Jaeger Right UnCor]) - CHARINDEX('|', [Jaeger Right UnCor])) = 'Pass'
				THEN 'Passed (' +  LEFT([Jaeger Right UnCor], CHARINDEX('|', [Jaeger Right UnCor]) - 1) + ')'
				ELSE 'Fail' END AS [Jaeger Right UnCor]

		, CASE WHEN CHARINDEX('|', [Peripheral Both Eye]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Peripheral Both Eye], CHARINDEX('|', [Peripheral Both Eye]) + 1, LEN([Peripheral Both Eye]) - CHARINDEX('|', [Peripheral Both Eye])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Peripheral Both Eye], 1, CHARINDEX('|', [Peripheral Both Eye]) - 1) + ')' END AS [Peripheral Both Eye]
		, CASE WHEN CHARINDEX('|', [Peripheral Left Eye]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Peripheral Left Eye], CHARINDEX('|', [Peripheral Left Eye]) + 1, LEN([Peripheral Left Eye]) - CHARINDEX('|', [Peripheral Left Eye])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Peripheral Left Eye], 1, CHARINDEX('|', [Peripheral Left Eye]) - 1) + ')' END AS [Peripheral Left Eye]
		, CASE WHEN CHARINDEX('|', [Peripheral Right Eye]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Peripheral Right Eye], CHARINDEX('|', [Peripheral Right Eye]) + 1, LEN([Peripheral Right Eye]) - CHARINDEX('|', [Peripheral Right Eye])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Peripheral Right Eye], 1, CHARINDEX('|', [Peripheral Right Eye]) - 1) + ')' END AS [Peripheral Right Eye]
		, CASE WHEN CHARINDEX('|', [Stereo Depth]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Stereo Depth], CHARINDEX('|', [Stereo Depth]) + 1, LEN([Stereo Depth]) - CHARINDEX('|', [Stereo Depth])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Stereo Depth], 1, CHARINDEX('|', [Stereo Depth]) - 1) + ')' END AS [Stereo Depth]
		, [TISC Blue]
		, [TISC Green]
		, [TISC Red]
		, [TISC Yellow]
		, CASE WHEN CHARINDEX('|', [Tonometry Left]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Tonometry Left], CHARINDEX('|', [Tonometry Left]) + 1, LEN([Tonometry Left]) - CHARINDEX('|', [Tonometry Left])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Tonometry Left], 1, CHARINDEX('|', [Tonometry Left]) - 1) + ')' END AS [Tonometry Left]
		, CASE WHEN CHARINDEX('|', [Tonometry Right]) = 0 THEN 'Passed'
			WHEN SUBSTRING([Tonometry Right], CHARINDEX('|', [Tonometry Right]) + 1, LEN([Tonometry Right]) - CHARINDEX('|', [Tonometry Right])) IN ('WithinRange', 'Undetermined')
			THEN 'Passed' ELSE 'Fail (' + SUBSTRING([Tonometry Right], 1, CHARINDEX('|', [Tonometry Right]) - 1) + ')' END AS [Tonometry Right]
 FROM #TBL_FINAL T
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
ORDER BY LAST_NAME, FIRST_NAME
