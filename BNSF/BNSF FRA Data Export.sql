DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
SET @PARM_START			= '1/1/2019'
SET @PARM_STOP			= '12/31/2019'

SELECT	T.EMPLOYEE_ID AS EXM_EMPLOYEE_ID
		, P.SECOND_ID AS CO_EMPLOYEE_ID
		, T.TEST_DATE
		, T.TEST_TIME 
		, T.TestEye
		, T.Result 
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
		AND F.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP
) T
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID
	CROSS APPLY X_TESTDATA.nodes('/testdata') TD (xTD)
WHERE P.ORG2_ID = '102457'

