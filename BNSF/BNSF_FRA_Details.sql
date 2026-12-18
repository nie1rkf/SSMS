DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_FACILITYID	VARCHAR(12)
DECLARE @PARM_ONE_FACILITY	VARCHAR(12)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_SHOW			INT
DECLARE @PARM_INTERNALID	VARCHAR(12)
DECLARE @PARM_TESTDATETIME	DATETIME

SET @PARM_CLIENTID		= '102457'
SET @PARM_FACILITYID	= '228870'
SET @PARM_ONE_FACILITY	= '9999'
SET @PARM_START			= '1/1/2020'
SET @PARM_STOP			= '12/31/2020'
--SET @PARM_SHOW			= 2 -- 1 = Pass, 2 = Fail
--SET @PARM_INTERNALID	= '1751608'
--SET @PARM_TESTDATETIME	= '2015-01-12 00:00:00.000'

SELECT	EMPLOYEE_ID
		, USE_ID_VALUE
		, LNF_NAME
		, ORG2_ID
		, ORG2_NAME
		, ORG9_ID
		, ORG9_NAME
		, TEST_DATETIME
		, COLOR_NUMBER_CORRECT
		, COLOR_NUMBER_POSSIBLE
		, ColorResult
		, TestEye
		, Result
		, V1
		, V2
		, V3
		, V4
		, V5
		, V6
		, V7
		, V8
		, V9
		, V10
		, V11
		, V12
		, V13
		, V14
		, V15
FROM
(
	SELECT	V.EMPLOYEE_ID
			, CASE WHEN O2.USE_ID = 'EID' THEN P.SECOND_ID
				WHEN O2.USE_ID = 'GID' THEN P.SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE V.EMPLOYEE_ID END AS USE_ID_VALUE
			, LAST_NAME + ', ' + FIRST_NAME + COALESCE(' ' + NICKNAME, '') AS LNF_NAME
			, P.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, P.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, COALESCE(V1.TEST_DATE + V1.TEST_TIME, V.TEST_DATE + V.TEST_TIME) AS TEST_DATETIME
			, V.COLOR_NUMBER_CORRECT
			, V.COLOR_NUMBER_POSSIBLE
			, CASE	WHEN (V.COLOR_NUMBER_CORRECT = V.COLOR_NUMBER_POSSIBLE AND V.COLOR_NUMBER_POSSIBLE = 8) THEN 'P' ELSE 'F' END AS ColorTimus
			, CASE	WHEN (V.COLOR_NUMBER_CORRECT = V.COLOR_NUMBER_POSSIBLE AND V.COLOR_NUMBER_POSSIBLE = 8) OR COALESCE(V1.RESULT, '')  = 'PASS'		
					THEN 'P' ELSE 'F' END AS ColorResult
			, V1.TestEye
			, V1.Result
			, V1.V1
			, V1.V2
			, V1.V3
			, V1.V4
			, V1.V5
			, V1.V6
			, V1.V7
			, V1.V8
			, V1.V9
			, V1.V10
			, V1.V11
			, V1.V12
			, V1.V13
			, V1.V14
			, V1.V15
	FROM dbo.VISION V
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = V.EMPLOYEE_ID
		INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
		LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
		LEFT OUTER JOIN 
			(
				SELECT	T.EMPLOYEE_ID
						, T.TEST_DATE
						, T.TEST_TIME 
						, T.TestEye
						, T.Result 
						, TD.xTD.query('./v1').value('(.)', 'int') AS V1
						, TD.xTD.query('./v2').value('(.)', 'int') AS V2
						, TD.xTD.query('./v3').value('(.)', 'int') AS V3
						, TD.xTD.query('./v4').value('(.)', 'int') AS V4
						, TD.xTD.query('./v5').value('(.)', 'int') AS V5
						, TD.xTD.query('./v6').value('(.)', 'int') AS V6
						, TD.xTD.query('./v7').value('(.)', 'int') AS V7
						, TD.xTD.query('./v8').value('(.)', 'int') AS V8
						, TD.xTD.query('./v9').value('(.)', 'int') AS V9
						, TD.xTD.query('./v10').value('(.)', 'int') AS V10
						, TD.xTD.query('./v11').value('(.)', 'int') AS V11
						, TD.xTD.query('./v12').value('(.)', 'int') AS V12
						, TD.xTD.query('./v13').value('(.)', 'int') AS V13
						, TD.xTD.query('./v14').value('(.)', 'int') AS V14
						, TD.xTD.query('./v15').value('(.)', 'int') AS V15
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
				) T
					CROSS APPLY X_TESTDATA.nodes('/testdata') TD (xTD) 
			) V1 ON V1.EMPLOYEE_ID = V.EMPLOYEE_ID
				AND V1.TEST_DATE = V.TEST_DATE
				--AND V1.TEST_TIME = V.TEST_TIME
	WHERE (V.ORG2_ID = @PARM_CLIENTID
		--AND (COALESCE(V.ORG9_ID, @PARM_ONE_FACILITY) IN (@PARM_FACILITYID) 
		--	OR (COALESCE(V.ORG9_ID, '10000') IN (@PARM_FACILITYID)))
		AND V.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
		AND @PARM_INTERNALID IS NULL)
		OR (V.EMPLOYEE_ID = @PARM_INTERNALID
			AND V.TEST_DATE = @PARM_TESTDATETIME)
) T
WHERE (((Result IS NOT NULL OR ColorResult = 'F') AND @PARM_SHOW IS NULL)
	OR (Result IS NOT NULL AND ColorResult = 'P' AND @PARM_SHOW = 1)	-- Passed
	OR (ColorResult = 'F' AND @PARM_SHOW = 2))	-- Failed
ORDER BY ORG9_NAME, LNF_NAME

