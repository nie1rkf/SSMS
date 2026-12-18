DECLARE @PARM_CLIENTID			VARCHAR(12)
DECLARE @PARM_FACILITYID		VARCHAR(8000)
DECLARE @PARM_ONE_FACILITY		VARCHAR(12)
DECLARE @PARM_EVENTID			VARCHAR(20)
DECLARE @PARM_BATCHID			VARCHAR(20)
DECLARE @PARM_START				DATETIME
DECLARE @PARM_STOP				DATETIME

SET @PARM_CLIENTID = '100001'
--SET @PARM_FACILITYID = '218314'
SET @PARM_ONE_FACILITY = '9999'
SET @PARM_START = '1/1/2015'
SET @PARM_STOP = '12/31/2015'
--SET @PARM_BATCHID = '235141'
--SET @PARM_EVENTID = '300519'

DECLARE @TBL_EVENTID TABLE 
(
	ROWNO							INT
	, EMPLOYEE_ID					VARCHAR(25)
	, ORG2_ID						VARCHAR(12)
	, ORG9_ID						VARCHAR(12)	
	, EVENT_ID						VARCHAR(20) 
	, BATCH_ID						VARCHAR(20)
	, TEST_DATE						DATETIME
	, TEST_TIME						DATETIME
	, TEST_DATE_TIME				DATETIME
	, TEST_TYPE						VARCHAR(10)
	, Left_10dB_Change				DEC(7,3)
	, Left_10dB_Change_Age_Corr		DEC(7,3)
	, Right_10dB_Change				DEC(7,3)
	, Right_10dB_Change_Age_Corr	DEC(7,3)
)

DECLARE @TBL_BATCHID TABLE 
(
	ROWNO							INT
	, EMPLOYEE_ID					VARCHAR(25)
	, ORG2_ID						VARCHAR(12)
	, ORG9_ID						VARCHAR(12)	
	, EVENT_ID						VARCHAR(20) 
	, BATCH_ID						VARCHAR(20)
	, TEST_DATE						DATETIME
	, TEST_TIME						DATETIME
	, TEST_DATE_TIME				DATETIME
	, TEST_TYPE						VARCHAR(10)
	, Left_10dB_Change				DEC(7,3)
	, Left_10dB_Change_Age_Corr		DEC(7,3)
	, Right_10dB_Change				DEC(7,3)
	, Right_10dB_Change_Age_Corr	DEC(7,3)
)

DECLARE @TBL_FINAL TABLE 
(
	ROWNO							INT
	, EMPLOYEE_ID					VARCHAR(25)
	, ORG2_ID						VARCHAR(12)
	, ORG9_ID						VARCHAR(12)	
	, EVENT_ID						VARCHAR(20) 
	, BATCH_ID						VARCHAR(20)
	, TEST_DATE						DATETIME
	, TEST_TIME						DATETIME
	, TEST_DATE_TIME				DATETIME
	, TEST_TYPE						VARCHAR(10)
	, Left_10dB_Change				DEC(7,3)
	, Left_10dB_Change_Age_Corr		DEC(7,3)
	, Right_10dB_Change				DEC(7,3)
	, Right_10dB_Change_Age_Corr	DEC(7,3)
)


IF @PARM_EVENTID IS NOT NULL
BEGIN
	INSERT INTO @TBL_EVENTID
		SELECT  ROWNO
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, EVENT_ID
				, BATCH_ID
				, TEST_DATE
				, TEST_TIME
				, TEST_DATE_TIME
				, TEST_TYPE
				, Left_10dB_Change
				, Left_10dB_Change_Age_Corr
				, Right_10dB_Change
				, Right_10dB_Change_Age_Corr
		FROM
		(
			SELECT  ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, COALESCE(B.WO_No, 'B' +  H.BATCH_ID) AS EVENT_ID
					, H.BATCH_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, EX.Left_10dB_Change
					, EX.Left_10dB_Change_Age_Corr
					, EX.Right_10dB_Change
					, EX.Right_10dB_Change_Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND EX.TEST_DATE = H.TEST_DATE
												AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				--AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) OR H.ORG9_ID IS NULL)
				AND B.WO_No = @PARM_EVENTID OR (LEFT(@PARM_EVENTID, 1) = 'B' AND H.BATCH_ID = REPLACE(@PARM_EVENTID, 'B', ''))
		) T
		WHERE ROWNO = 1
			AND Left_10dB_Change_Age_Corr < 10 
			AND Right_10dB_Change_Age_Corr < 10
			AND (Left_10dB_Change > 10 OR Right_10dB_Change > 10)

	IF @PARM_BATCHID IS NOT NULL
	BEGIN
		INSERT INTO @TBL_BATCHID
			SELECT  ROWNO
					, EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATE_TIME
					, TEST_TYPE
					, Left_10dB_Change
					, Left_10dB_Change_Age_Corr
					, Right_10dB_Change
					, Right_10dB_Change_Age_Corr
			FROM @TBL_EVENTID
			WHERE BATCH_ID = @PARM_BATCHID
	END
	ELSE
	BEGIN
		INSERT INTO @TBL_BATCHID
			SELECT  ROWNO
					, EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATE_TIME
					, TEST_TYPE
					, Left_10dB_Change
					, Left_10dB_Change_Age_Corr
					, Right_10dB_Change
					, Right_10dB_Change_Age_Corr
			FROM @TBL_EVENTID
	END

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT  ROWNO
					, EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATE_TIME
					, TEST_TYPE
					, Left_10dB_Change
					, Left_10dB_Change_Age_Corr
					, Right_10dB_Change
					, Right_10dB_Change_Age_Corr
			FROM @TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT  ROWNO
					, EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATE_TIME
					, TEST_TYPE
					, Left_10dB_Change
					, Left_10dB_Change_Age_Corr
					, Right_10dB_Change
					, Right_10dB_Change_Age_Corr
			FROM @TBL_BATCHID
	END
END
ELSE
IF @PARM_BATCHID IS NOT NULL
BEGIN
	INSERT INTO @TBL_BATCHID
		SELECT  ROWNO
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, EVENT_ID
				, BATCH_ID
				, TEST_DATE
				, TEST_TIME
				, TEST_DATE_TIME
				, TEST_TYPE
				, Left_10dB_Change
				, Left_10dB_Change_Age_Corr
				, Right_10dB_Change
				, Right_10dB_Change_Age_Corr
		FROM
		(
			SELECT  ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, COALESCE(B.WO_No, 'B' +  H.BATCH_ID) AS EVENT_ID
					, H.BATCH_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, EX.Left_10dB_Change
					, EX.Left_10dB_Change_Age_Corr
					, EX.Right_10dB_Change
					, EX.Right_10dB_Change_Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND EX.TEST_DATE = H.TEST_DATE
												AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				--AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) OR H.ORG9_ID IS NULL)
				AND B.BATCH_ID = @PARM_BATCHID 
		) T
		WHERE ROWNO = 1
			AND Left_10dB_Change_Age_Corr < 10 
			AND Right_10dB_Change_Age_Corr < 10
			AND (Left_10dB_Change > 10 OR Right_10dB_Change > 10)

	IF @PARM_START IS NOT NULL AND @PARM_STOP IS NOT NULL
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT  ROWNO
					, EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATE_TIME
					, TEST_TYPE
					, Left_10dB_Change
					, Left_10dB_Change_Age_Corr
					, Right_10dB_Change
					, Right_10dB_Change_Age_Corr
			FROM @TBL_BATCHID
			WHERE TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
	END
	ELSE
	BEGIN
		INSERT INTO @TBL_FINAL
			SELECT  ROWNO
					, EMPLOYEE_ID
					, ORG2_ID
					, ORG9_ID
					, EVENT_ID
					, BATCH_ID
					, TEST_DATE
					, TEST_TIME
					, TEST_DATE_TIME
					, TEST_TYPE
					, Left_10dB_Change
					, Left_10dB_Change_Age_Corr
					, Right_10dB_Change
					, Right_10dB_Change_Age_Corr
			FROM @TBL_BATCHID
	END
END
ELSE
BEGIN
	INSERT INTO @TBL_FINAL
		SELECT  ROWNO
				, EMPLOYEE_ID
				, ORG2_ID
				, ORG9_ID
				, EVENT_ID
				, BATCH_ID
				, TEST_DATE
				, TEST_TIME
				, TEST_DATE_TIME
				, TEST_TYPE
				, Left_10dB_Change
				, Left_10dB_Change_Age_Corr
				, Right_10dB_Change
				, Right_10dB_Change_Age_Corr
		FROM
		(
			SELECT  ROW_NUMBER() OVER (PARTITION BY H.EMPLOYEE_ID ORDER BY H.EMPLOYEE_ID, H.TEST_DATE + H.TEST_TIME DESC) AS ROWNO
					, H.EMPLOYEE_ID
					, H.ORG2_ID
					, H.ORG9_ID
					, COALESCE(B.WO_No, 'B' +  H.BATCH_ID) AS EVENT_ID
					, H.BATCH_ID
					, H.TEST_DATE
					, H.TEST_TIME
					, H.TEST_DATE + H.TEST_TIME AS TEST_DATE_TIME
					, H.TEST_TYPE
					, EX.Left_10dB_Change
					, EX.Left_10dB_Change_Age_Corr
					, EX.Right_10dB_Change
					, EX.Right_10dB_Change_Age_Corr
			FROM dbo.HEARING H
				INNER JOIN dbo.EXM_Hearing EX	ON EX.EMPLOYEE_ID = H.EMPLOYEE_ID
												AND EX.TEST_DATE = H.TEST_DATE
												AND EX.TEST_TIME = H.TEST_TIME
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
			WHERE H.ORG2_ID = @PARM_CLIENTID
				--AND (COALESCE(H.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) OR H.ORG9_ID IS NULL)
				AND H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		) T
		WHERE ROWNO = 1
			AND Left_10dB_Change_Age_Corr < 10 
			AND Right_10dB_Change_Age_Corr < 10
			AND (Left_10dB_Change > 10 OR Right_10dB_Change > 10)
END

--SELECT * FROM @TBL_EVENTID
--SELECT * FROM @TBL_BATCHID
SELECT * FROM @TBL_FINAL

SELECT	T.EMPLOYEE_ID				
		, O2.USE_ID
		, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID
			WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID	
			WHEN O2.USE_ID = 'NONE' THEN ''
			ELSE P.EMPLOYEE_ID END AS USE_ID_VALUE
		, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + LEFT(P.MIDDLE_NAME, 1), '') + COALESCE(' ' + P.NICKNAME, '') AS LNF_NAME
		, T.ORG2_ID					
		, O2.ORG_NAME AS ORG2_NAME
		, T.ORG9_ID					
		, O9.ORG_NAME AS ORG9_NAME
		, TD.DESCRIPTION AS DEPT
		, T.EVENT_ID					
		, T.BATCH_ID					
		, T.TEST_DATE					
		, T.TEST_TIME					
		, T.TEST_DATE_TIME			
		, T.TEST_TYPE					
		, T.Left_10dB_Change			
		, T.Left_10dB_Change_Age_Corr	
		, T.Right_10dB_Change			
		, T.Right_10dB_Change_Age_Corr
FROM @TBL_FINAL T
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = T.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
		LEFT JOIN dbo.PERSTASK PT 
			INNER JOIN dbo.TASKDEF TD ON TD.TASK_ID = PT.TASK_ID
				ON PT.EMPLOYEE_ID = P.EMPLOYEE_ID
					AND (T.TEST_DATE BETWEEN PT.FROM_DATE AND PT.TO_DATE
						OR T.TEST_DATE >= PT.FROM_DATE AND PT.TO_DATE IS NULL)	
ORDER BY P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + LEFT(P.MIDDLE_NAME, 1), '') + COALESCE(' ' + P.NICKNAME, '')
