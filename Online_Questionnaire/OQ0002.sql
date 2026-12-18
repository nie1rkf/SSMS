DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @PARM_QOrder_ID		VARCHAR(20)
DECLARE @PARM_QWorkOrder_ID VARCHAR(20)
DECLARE @PARM_START			DATETIME
DECLARE @PARM_STOP			DATETIME
DECLARE @PARM_Status		VARCHAR(25)

SET @PARM_CLIENTID = '111225'
--SET @PARM_QOrder_ID = '1055'
--SET @PARM_QWorkOrder_ID = '327829'
SET @PARM_START = '1/1/2016'
SET @PARM_STOP = '12/31/2016'
SET @PARM_Status = 'COMPL'

DECLARE @TBL_ORDERID TABLE 
(
	QOrderID		VARCHAR(20)
	, WorkorderID	VARCHAR(20)
)

IF @PARM_QWorkOrder_ID IS NOT NULL
BEGIN
	
	INSERT INTO @TBL_ORDERID 
		SELECT QOrderID, WorkorderID
		FROM dbo.QOrders
		WHERE OrgID = @PARM_CLIENTID
			AND WorkorderID = @PARM_QWorkOrder_ID
END
ELSE
IF @PARM_QOrder_ID IS NOT NULL
BEGIN
	INSERT INTO @TBL_ORDERID 
		SELECT QOrderID, WorkorderID
		FROM dbo.QOrders
		WHERE OrgID = @PARM_CLIENTID
			AND QOrderID = @PARM_QOrder_ID
END
ELSE
BEGIN
	INSERT INTO @TBL_ORDERID 
		SELECT QOrderID, WorkorderID
		FROM dbo.QOrders
		WHERE OrgID = @PARM_CLIENTID
			AND EndDate BETWEEN @PARM_START AND @PARM_STOP
END

--select * from @TBL_ORDERID

SELECT	X.XID
		, X.EID
		, X.LNF_NAME
		, X.WORK_EMAIL
		, X.ORG2_ID
		, X.ORG2_NAME
		, X.ORG9_ID
		, X.ORG9_NAME
		, X.Ques_Status
		, X.OrderID 
		, X.WO_No
		, X.StartDate
		, X.EndDate
		, X.ParticipantID
		, X.Token
		, X.QuestionnaireId
		, X.Title
		, X.[Description]
		, X.Clearance_Status
		, X.Questionnaire_Status
FROM
(
	SELECT	C.EMPLOYEE_ID AS XID
			, CASE WHEN O2.USE_ID = 'EID' THEN SECOND_ID
				WHEN O2.USE_ID = 'GID' THEN SOCIAL_ID	
				WHEN O2.USE_ID = 'NONE' THEN ''
				ELSE P.EMPLOYEE_ID END AS EID
			, P.LAST_NAME + COALESCE(' ' + P.NICKNAME, '') + ', ' + P.FIRST_NAME + COALESCE(' ' + P.MIDDLE_NAME, '') As LNF_NAME
			, CASE WHEN P.WORK_EMAIL IS NULL THEN P.HOME_EMAIL ELSE P.WORK_EMAIL END AS WORK_EMAIL
			, P.ORG2_ID
			, O2.ORG_NAME AS ORG2_NAME
			, P.ORG9_ID
			, O9.ORG_NAME AS ORG9_NAME
			, CASE WHEN C.Status = 'COMPL' THEN 'Completed' ELSE PQ.Status END As Ques_Status
			, QPAR.QOrderID As OrderID 
			, QORD.WorkorderID As WO_No
			, QORD.StartDate
			, QORD.EndDate
			, QPAR.ParticipantID
			, QPAR.Token
			, PQ.QuestionnaireId
			, CL.Title
			, QORD.[Description]
			, C.Status	AS Clearance_Status
			, PQ.Status	AS Questionnaire_Status
			, ROW_NUMBER() OVER (PARTITION BY QPAR.ParticipantID ORDER BY C.TEST_DATE + C.TEST_TIME DESC) AS ROWNO
	FROM QOrders QORD
		INNER JOIN @TBL_ORDERID T ON T.QOrderID = QORD.QOrderID
		LEFT JOIN QOrderParticipants QPAR ON QPAR.QOrderID = QORD.QOrderID
		LEFT JOIN ParticipantQues PQ ON PQ.ParticipantID = QPAR.ParticipantID 
										AND PQ.QOrderID = QPAR.QOrderID
		LEFT JOIN Datapipe_PROD.dbo.EXM_Clearance C	ON C.Employee_ID = PQ.ParticipantID 
													AND C.Questionnaire_Date_Time = PQ.APPLY_DATE + PQ.APPLY_TIME
													AND C.Questionnaire_ID = PQ.QuestionnaireID
		LEFT JOIN Datapipe_PROD.dbo.EXM_ClearanceLevels CL ON CL.Level_ID = C.Level_ID
		LEFT JOIN Datapipe_PROD.dbo.PERSONNEL P ON P.Employee_ID = QPAR.ParticipantID 
		LEFT JOIN Datapipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = P.ORG2_ID
		LEFT JOIN Datapipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = P.ORG9_ID
) X
WHERE ROWNO = 1
	AND (X.Clearance_Status = @PARM_Status  
		OR X.Questionnaire_Status = @PARM_Status AND X.Clearance_Status <> 'COMPL'
		OR @PARM_Status IS NULL)
ORDER BY LNF_NAME

/*
SELECT	NULL As Ques_Status
		, 'ALL' As Status_Label
UNION
SELECT	DISTINCT
		CASE WHEN C.Status = 'COMPL' THEN C.Status ELSE PQ.Status END As Ques_Status 
		, CASE WHEN C.Status = 'COMPL' THEN 'Completed' ELSE PQ.Status END As Status_Label
FROM dbo.ParticipantQues PQ
	LEFT JOIN Datapipe_PROD.dbo.EXM_Clearance C ON C.Employee_ID = PQ.ParticipantID 
ORDER BY Ques_Status
*/