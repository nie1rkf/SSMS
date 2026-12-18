DECLARE @PARM_INTERNALID	VARCHAR(25)
DECLARE @PARM_EVENTID		VARCHAR(20)

SET @PARM_INTERNALID = '14684304'
SET @PARM_EVENTID = 'B4282707'


SELECT	EVENT_ID
		, WO_No
		, TEST_DATETIME
		, Label
FROM
(
	SELECT	COALESCE(B.WO_No, 'B' + C.BATCH_ID) AS EVENT_ID
			, B.WO_No
			, C.Test_Date + C.Test_Time AS TEST_DATETIME
			, CONVERT(VARCHAR(10), C.Test_Date, 101) + ' Event: ' + COALESCE(B.WO_No, 'B' + C.BATCH_ID) AS Label
	FROM dbo.EXM_Clearance C
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
	WHERE C.Employee_ID = @PARM_INTERNALID
		AND C.Review_Category_ID = 2

	UNION ALL
	SELECT	NULL, NULL, '1/1/2900', 'Current Exam'
) X
ORDER BY TEST_DATETIME DESC


DECLARE @PARM_TESTDATETIME	DATETIME
IF @PARM_EVENTID IS NULL
BEGIN
	SET @PARM_TESTDATETIME = (
								SELECT	TOP 1 C.Test_Date + C.Test_Time
								FROM dbo.EXM_Clearance C
									INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
								WHERE C.Employee_ID = @PARM_INTERNALID
									AND C.Review_Category_ID = 2
								ORDER BY C.Test_Date + C.Test_Time DESC
							)
END
ELSE
BEGIN
	SET @PARM_TESTDATETIME = (
								SELECT	C.Test_Date + C.Test_Time
								FROM dbo.EXM_Clearance C
									INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
								WHERE C.Employee_ID = @PARM_INTERNALID
									AND COALESCE(B.WO_No, 'B' + C.BATCH_ID) = @PARM_EVENTID
									AND C.Review_Category_ID = 2
							)
END

SELECT	C.Employee_ID
		, CASE WHEN O2.USE_ID = 'EID' THEN P.SECOND_ID
			WHEN O2.USE_ID = 'GID' THEN P.SOCIAL_ID	
			WHEN O2.USE_ID = 'NONE' THEN ''
			ELSE C.EMPLOYEE_ID END AS USE_ID_VALUE
		, P.LAST_NAME + ', ' + P.FIRST_NAME + COALESCE(' ' + P.NICKNAME, 0) AS LNF_NAME
		, C.Org2_ID
		, O2.ORG_NAME AS ORG2_NAME
		, C.Org9_ID
		, O9.ORG_NAME AS ORG9_NAME
		, COALESCE(B.WO_No, 'B' + C.BATCH_ID) AS WO_No
		, C.BATCH_ID
		, C.Test_Date + C.Test_Time AS TEST_DATETIME
		, C.Target_Minimum_Level_ID
		, CL1.Title	AS TARGET_LEVEL
		, C.Level_ID
		, CL.Title	AS ACHIEVED_LEVEL
FROM dbo.EXM_Clearance C
	INNER JOIN dbo.EXM_ClearanceLevels CL ON CL.Review_Category_ID = C.Review_Category_ID
										AND CL.Level_ID = C.Level_ID
	INNER JOIN dbo.EXM_ClearanceLevels CL1 ON CL1.Review_Category_ID = C.Review_Category_ID
										AND CL1.Level_ID = C.Target_Minimum_Level_ID
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = C.Employee_ID
	INNER JOIN dbo.EXM_ORGINFO O2 ON O2.ORG_ID = C.Org2_ID
	LEFT OUTER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = C.Org9_ID
WHERE C.Employee_ID = @PARM_INTERNALID
	AND C.Test_Date + C.Test_Time = @PARM_TESTDATETIME
	AND C.Review_Category_ID = 2
