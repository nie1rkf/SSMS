	
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(8000)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_BATCHID		VARCHAR(12)
DECLARE @PARM_EVENTID		VARCHAR(12)
DECLARE @PARM_GROUP			VARCHAR(12)
DECLARE @PARM_EMPLOYSTATUS	VARCHAR(12)
DECLARE @PARM_TESTTYPE		INT  -- 0 = STS;, 25 = REC

SET @PARM_CLIENTID = '112936'
SET @PARM_FACILITYID = '224906'
SET @PARM_ONE_FACILITY = '9999'
--SET @PARM_EVENTID = '300519'
--SET @PARM_BATCHID = '396123'
SET @PARM_START = '11/1/2024'
SET @PARM_STOP = '11/30/2024'
SET @PARM_GROUP = 'POS'
SET @PARM_TESTTYPE = 0

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_EVENTID'))
DROP TABLE #TBL_EVENTID;

CREATE TABLE #TBL_EVENTID
(
	EMPLOYEE_ID				VARCHAR(25)
	, Profile_State			VARCHAR(10)
	, BATCH_ID				VARCHAR(20)
	, EVENT_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_TIME				DATETIME
	, Left_Mid_Range_Avg	DEC(7,3)
	, Left_10dB_Change		DEC(7,3)
	, Right_Mid_Range_Avg	DEC(7,3)
	, Right_10dB_Change		DEC(7,3)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_BATCHID'))
DROP TABLE #TBL_BATCHID;

CREATE TABLE #TBL_BATCHID
(
	EMPLOYEE_ID				VARCHAR(25)
	, Profile_State			VARCHAR(10)
	, BATCH_ID				VARCHAR(20)
	, EVENT_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_TIME				DATETIME
	, Left_Mid_Range_Avg	DEC(7,3)
	, Left_10dB_Change		DEC(7,3)
	, Right_Mid_Range_Avg	DEC(7,3)
	, Right_10dB_Change		DEC(7,3)
)

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_FINAL'))
DROP TABLE #TBL_FINAL;

CREATE TABLE #TBL_FINAL
(
	EMPLOYEE_ID				VARCHAR(25)
	, Profile_State			VARCHAR(10)
	, BATCH_ID				VARCHAR(20)
	, EVENT_ID				VARCHAR(20)
	, TEST_DATE				DATETIME
	, TEST_TIME				DATETIME
	, Left_Mid_Range_Avg	DEC(7,3)
	, Left_10dB_Change		DEC(7,3)
	, Right_Mid_Range_Avg	DEC(7,3)
	, Right_10dB_Change		DEC(7,3)
)

IF @PARM_EVENTID IS NOT NULL
BEGIN
	
	INSERT INTO #TBL_EVENTID 
		SELECT	EMPLOYEE_ID
				, Profile_State
				, BATCH_ID
				, EVENT_ID
				, TEST_DATE
				, TEST_TIME
				, Left_Mid_Range_Avg	
				, CASE WHEN Profile_State IN ('OR', 'WA') THEN Left_10dB_Change		ELSE Left_10dB_Change_Age_Corr		END AS Left_10dB_Change		
				, Right_Mid_Range_Avg	
				, CASE WHEN Profile_State IN ('OR', 'WA') THEN Right_10dB_Change	ELSE Right_10dB_Change_Age_Corr		END AS Right_10dB_Change	
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, EX.Profile_State
					, B.BATCH_ID
					, COALESCE(WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, EX.Left_Mid_Range_Avg
					, EX.Left_10dB_Change
					, EX.Right_Mid_Range_Avg
					, EX.Right_10dB_Change
					, EX.Left_Mid_Range_Avg_Age_Corr
					, EX.Left_10dB_Change_Age_Corr
					, EX.Right_Mid_Range_Avg_Age_Corr
					, EX.Right_10dB_Change_Age_Corr
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_HEARING EX ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND EX.TEST_DATE = H.TEST_DATE
											AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
					OR (COALESCE(H.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
				AND (WO_No = @PARM_EVENTID OR (LEFT(@PARM_EVENTID, 1) = 'B' AND B.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', '')))
		) T
		WHERE ROWNO = 1
			AND ((((Left_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
				OR (Right_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr ,2) < 10))
				AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))

			OR (((Left_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Left_10dB_Change, 2) >=7 AND ROUND(Left_10dB_Change, 2) < 10)
				OR (Right_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Right_10dB_Change, 2) >=7 AND ROUND(Right_10dB_Change ,2) < 10)) AND Profile_State IN ('OR', 'WA')))
				
	IF @PARM_BATCHID IS NOT NULL
	BEGIN
		INSERT INTO #TBL_BATCHID
			SELECT	EMPLOYEE_ID
					, Profile_State
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, TEST_TIME
					, Left_Mid_Range_Avg
					, Left_10dB_Change
					, Right_Mid_Range_Avg
					, Right_10dB_Change
			FROM #TBL_EVENTID
			WHERE BATCH_ID = @PARM_BATCHID
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_BATCHID
			SELECT	EMPLOYEE_ID
					, Profile_State
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, TEST_TIME
					, Left_Mid_Range_Avg
					, Left_10dB_Change
					, Right_Mid_Range_Avg
					, Right_10dB_Change
			FROM #TBL_EVENTID
	END
	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, Profile_State
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, TEST_TIME
					, Left_Mid_Range_Avg
					, Left_10dB_Change
					, Right_Mid_Range_Avg
					, Right_10dB_Change
			FROM #TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, Profile_State
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, TEST_TIME
					, Left_Mid_Range_Avg
					, Left_10dB_Change
					, Right_Mid_Range_Avg
					, Right_10dB_Change
			FROM #TBL_BATCHID
	END
END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO #TBL_BATCHID
		SELECT	EMPLOYEE_ID
				, Profile_State
				, BATCH_ID
				, EVENT_ID
				, TEST_DATE
				, TEST_TIME
				, Left_Mid_Range_Avg	
				, CASE WHEN Profile_State IN ('OR', 'WA') THEN Left_10dB_Change		ELSE Left_10dB_Change_Age_Corr		END AS Left_10dB_Change		
				, Right_Mid_Range_Avg	
				, CASE WHEN Profile_State IN ('OR', 'WA') THEN Right_10dB_Change	ELSE Right_10dB_Change_Age_Corr		END AS Right_10dB_Change	
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, EX.Profile_State
					, B.BATCH_ID
					, COALESCE(WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, EX.Left_Mid_Range_Avg
					, EX.Left_10dB_Change
					, EX.Right_Mid_Range_Avg
					, EX.Right_10dB_Change
					, EX.Left_Mid_Range_Avg_Age_Corr
					, EX.Left_10dB_Change_Age_Corr
					, EX.Right_Mid_Range_Avg_Age_Corr
					, EX.Right_10dB_Change_Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_HEARING EX ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND EX.TEST_DATE = H.TEST_DATE
											AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
					OR (COALESCE(H.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
				AND B.BATCH_ID = @PARM_BATCHID 
		) T
		WHERE ROWNO = 1
			AND ((((Left_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
				OR (Right_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr ,2) < 10))
				AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))

			OR (((Left_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Left_10dB_Change, 2) >=7 AND ROUND(Left_10dB_Change, 2) < 10)
				OR (Right_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Right_10dB_Change, 2) >=7 AND ROUND(Right_10dB_Change ,2) < 10)) AND Profile_State IN ('OR', 'WA')))

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, Profile_State
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, TEST_TIME
					, Left_Mid_Range_Avg
					, Left_10dB_Change
					, Right_Mid_Range_Avg
					, Right_10dB_Change
			FROM #TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO #TBL_FINAL
			SELECT	EMPLOYEE_ID
					, Profile_State
					, BATCH_ID
					, EVENT_ID
					, TEST_DATE
					, TEST_TIME
					, Left_Mid_Range_Avg
					, Left_10dB_Change
					, Right_Mid_Range_Avg
					, Right_10dB_Change
			FROM #TBL_BATCHID
	END
END
ELSE
BEGIN
	INSERT INTO #TBL_FINAL 
		SELECT	EMPLOYEE_ID
				, Profile_State
				, BATCH_ID
				, EVENT_ID
				, TEST_DATE
				, TEST_TIME
				, Left_Mid_Range_Avg	
				, CASE WHEN Profile_State IN ('OR', 'WA') THEN Left_10dB_Change		ELSE Left_10dB_Change_Age_Corr		END AS Left_10dB_Change		
				, Right_Mid_Range_Avg	
				, CASE WHEN Profile_State IN ('OR', 'WA') THEN Right_10dB_Change	ELSE Right_10dB_Change_Age_Corr		END AS Right_10dB_Change	
		FROM
		(
			SELECT	H.EMPLOYEE_ID
					, EX.Profile_State
					, B.BATCH_ID
					, COALESCE(WO_No, 'B' +  B.BATCH_ID) AS EVENT_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, EX.Left_Mid_Range_Avg
					, EX.Left_10dB_Change
					, EX.Right_Mid_Range_Avg
					, EX.Right_10dB_Change
					, EX.Left_Mid_Range_Avg_Age_Corr
					, EX.Left_10dB_Change_Age_Corr
					, EX.Right_Mid_Range_Avg_Age_Corr
					, EX.Right_10dB_Change_Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_HEARING EX ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
											AND EX.TEST_DATE = H.TEST_DATE
											AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
					OR (COALESCE(H.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
				AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE ROWNO = 1
			AND ((((Left_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Left_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Left_10dB_Change_Age_Corr, 2) < 10)
				OR (Right_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Right_10dB_Change_Age_Corr, 2) >=7 AND ROUND(Right_10dB_Change_Age_Corr ,2) < 10))
				AND (Profile_State NOT IN ('OR', 'WA') OR Profile_State IS NULL))

			OR (((Left_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Left_10dB_Change, 2) >=7 AND ROUND(Left_10dB_Change, 2) < 10)
				OR (Right_Mid_Range_Avg >= @PARM_TESTTYPE AND ROUND(Right_10dB_Change, 2) >=7 AND ROUND(Right_10dB_Change ,2) < 10)) AND Profile_State IN ('OR', 'WA')))

END
--SELECT * FROM #TBL_EVENTID
--SELECT * FROM #TBL_BATCHID
--SELECT * FROM #TBL_FINAL

--======================================================================================================
SELECT	EMPLOYEE_ID
		, USE_ID
		, USE_ID_VALUE
		, LNF_NAME
		, T.ORG2_ID
		, ORG2_NAME
		, T.ORG9_ID
		, ORG9_NAME
		, Profile_State
		, BATCH_ID
		, EVENT_ID
		, TEST_DATE
		, TEST_TIME
		, TEST_DATETIME
		, Left_Mid_Range_Avg
		, Left_10dB_Change
		, Right_Mid_Range_Avg
		, Right_10dB_Change
		, PP.DESCRIPTION AS POS_DESCRIPTION
		, PT.DESCRIPTION AS TASK_DESCRIPTION
		, PJ.DESCRIPTION AS JOB_DESCRIPTION
		, CASE WHEN @PARM_GROUP = 'FAC' THEN ORG9_NAME
			WHEN @PARM_GROUP = 'POS'	THEN COALESCE(PP.DESCRIPTION, POS_ID)
			WHEN @PARM_GROUP = 'DEPT'	THEN COALESCE(PT.DESCRIPTION, DEPT_ID)
			WHEN @PARM_GROUP = 'CRAFT'	THEN COALESCE(PJ.DESCRIPTION, CRAFT_ID) ELSE NULL END AS GROUP_OPTION
		, NearShiftRight
		, NearShiftLeft
FROM
(
	SELECT	T.EMPLOYEE_ID
			, O2.USE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID
				WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE T.EMPLOYEE_ID END AS USE_ID_VALUE
			, P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') + ', ' + P.FIRST_NAME AS LNF_NAME
			, ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, T.Profile_State
			, T.BATCH_ID
			, T.EVENT_ID
			, T.TEST_DATE
			, T.TEST_TIME
			, T.TEST_DATE + T.TEST_TIME AS TEST_DATETIME
			, T.Left_Mid_Range_Avg
			, T.Left_10dB_Change
			, T.Right_Mid_Range_Avg
			, T.Right_10dB_Change
			, (SELECT POSITION_ID FROM dbo.uf_EXM_ParticipantPosition(T.EMPLOYEE_ID, T.TEST_DATE))	AS POS_ID
			, (SELECT TASK_ID FROM dbo.uf_EXM_ParticipantDepartment(T.EMPLOYEE_ID, T.TEST_DATE))	AS DEPT_ID
			, (SELECT JOB_ID FROM dbo.uf_EXM_ParticipantCraft(T.EMPLOYEE_ID, T.TEST_DATE))	AS CRAFT_ID
			
			, CASE WHEN ROUND(Right_10dB_Change, 2) >= 7 AND ROUND(Right_10dB_Change, 2) < 10 THEN CONVERT(VARCHAR(10), T.TEST_DATE, 101) END AS NearShiftRight 
			, CASE WHEN ROUND(Left_10dB_Change, 2) >= 7 AND ROUND(Left_10dB_Change, 2) < 10 THEN CONVERT(VARCHAR(10), T.TEST_DATE, 101) END AS NearShiftLeft
	FROM #TBL_FINAL T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
	WHERE (P.EMPLOYMENT_STATUS IN (@PARM_EMPLOYSTATUS) OR @PARM_EMPLOYSTATUS IS NULL)
) T
	LEFT OUTER JOIN dbo.POSITIONDEF PP ON PP.POSITION_ID = T.POS_ID
	LEFT OUTER JOIN dbo.TASKDEF PT ON PT.TASK_ID = T.DEPT_ID
	LEFT OUTER JOIN dbo.JOBDEF PJ ON PJ.JOB_ID = T.CRAFT_ID
ORDER BY LNF_NAME