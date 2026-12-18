DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME
DECLARE @PARM_CLOSED	VARCHAR(20)

SET @PARM_START = '12/22/2020'
SET @PARM_STOP = DATEADD(MONTH, 6, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
--SET @PARM_MAIL = 1
--SET @PARM_EVENTID = '441376'
--SET @PARM_BATCHID = '4308101'
SET @PARM_CLOSED = 'CLOSED'

SELECT	T.DCP_Processor
		, T.WO_No
		, T.PriorityName
		, T.Company_Name
		, B.Source_Detail
		, S.Service_Start_Date
		, S.Service_End_Date
		, T.StateName
		, CASE	WHEN B.Hearing_Comments IS NULL		AND B.Multiphasic_Comments IS NULL		THEN ''
				WHEN B.Hearing_Comments IS NULL		AND B.Multiphasic_Comments IS NOT NULL	THEN Multiphasic_Comments
				WHEN B.Hearing_Comments IS NOT NULL AND B.Multiphasic_Comments IS NULL		THEN Hearing_Comments
				WHEN B.Hearing_Comments IS NOT NULL AND B.Multiphasic_Comments IS NOT NULL	THEN 'AUDIO: ' + B.Hearing_Comments + CHAR(10) + CHAR(13) + 'MMP: ' + B.Multiphasic_Comments END AS COMMENTS
		, T.*
FROM dbo.uf_EXM_DCP_WO_Analysis (@PARM_START, @PARM_STOP) T
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = T.WO_No
	INNER JOIN dbo.BATCH B ON B.WO_No = T.WO_No COLLATE Latin1_General_100_CI_AS