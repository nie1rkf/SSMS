
DECLARE @PARM_Extension	NVARCHAR(50)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_Direction	VARCHAR(10)

SET @PARM_Extension = '2116'
SET @PARM_START		= '1/1/2012'
SET	@PARM_STOP		= '12/31/2014'
SET @PARM_Direction	= 'ALL'


SELECT	Start_Time
		, Direction
		, Answered
		, Caller_ID
		, Telephone_No
		, Ans_On
		, User_Ans_On
		, Finished_On
		, Call_Time
		, Call_Secs
		, Call_Type
FROM
(
	SELECT	Start_Time
			, Direction
			, Answered
			, Caller_ID
			, Telephone_No
			, Ans_On
			, User_Ans_On
			, Finished_On
			, Call_Time
			, Call_Times AS Call_Secs
			, CASE WHEN LEN(Telephone_No) < 10
						OR LEFT(Telephone_No, 3) = '913' 
						OR LEFT(Telephone_No, 3) = '816'
						OR LEFT(Telephone_No, 3) = '785' THEN 'Local' ELSE 'Long' END AS Call_Type
	FROM dbo.Phone_Log
	WHERE Answered = 'Yes'
) T
WHERE Ans_On = @PARM_Extension
	AND CONVERT(DATETIME, CONVERT(VARCHAR(10), Start_Time, 101)) BETWEEN @PARM_START AND @PARM_STOP
	AND (Direction = @PARM_Direction OR @PARM_Direction = 'ALL')
ORDER BY Start_Time
		, Ans_On

SELECT MAX(START_TIME)
FROM dbo.Phone_Log
