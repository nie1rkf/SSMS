DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_START = '1/1/2014'
SET @PARM_STOP = '3/31/2014'

DECLARE @TBL_FINAL TABLE
(
	WO_No					VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, Source_Type			VARCHAR(20)
	, Source_Detail			VARCHAR(100)
	, WOH_SERVICE_TYPE		VARCHAR(20)
	, SERVICE_TYPE			VARCHAR(20)
	, WO_Status				VARCHAR(20)
	, START					DATETIME
	, STOP					DATETIME
	, Date_Received_DCP		DATETIME
	, Date_QC_Completed		DATETIME
	, Total_Participants	INT
	, MAIL_DATE				DATETIME
	, PARTIAL_MAILED		INT
)

INSERT INTO @TBL_FINAL
	SELECT	WO_No				
			, BATCH_ID			
			, Source_Type		
			, Source_Detail		
			, WOH_SERVICE_TYPE	
			, SERVICE_TYPE		
			, WO_Status			
			, START				
			, STOP				
			, Date_Received_DCP	
			, Date_QC_Completed	
			, Total_Participants
			, MAIL_DATE			
			, PARTIAL_MAILED	

	FROM
	(
		SELECT	B.WO_No
				, B.BATCH_ID
				, B.Source_Type
				, B.Source_Detail
				, WOH.SERVICE_TYPE AS WOH_SERVICE_TYPE
				, CASE WHEN WOH.Lost <> 0 THEN 'LOST'
					WHEN WOH.Closed <> 0 THEN 'CLOSED'
					WHEN WOH.Invoiced <> 0 THEN 'SERVICED'
					WHEN WOH.Cancelled <> 0 THEN 'CANCELLED'
					WHEN WOH.Verbal <> 0 AND WOH.Requested = 0 AND WOH.Booked = 0 THEN 'VERBAL'
					WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked = 0 THEN 'REQUESTED'
				/*	WHEN WOH.Communicated <> 0 THEN 'COMMUNICATED' */
					WHEN WOH.Serviced <> 0 OR WOH.Reported <> 0 OR WOH.CDT_done <> 0 THEN 'SERVICED'
					WHEN WOH.Verbal <> 0 AND WOH.Requested <> 0 AND WOH.Booked <> 0 THEN 'SCHEDULED' ELSE 'OPEN' END AS WO_Status
				, CASE WHEN  B.Hearing_Total_Participants > 0 THEN 'AUDIO'
					WHEN B.MMP_Total_Participants > 0 THEN 'MMP'
					WHEN B.Date_Received_DCP IS NULL
						OR COALESCE(B.MMP_Total_Participants + B.Hearing_Total_Participants, 0) = 0 
						OR B.Name_Owner IS NULL THEN 'N/A' 
						END AS SERVICE_TYPE
				, CONVERT(DATETIME, CONVERT(VARCHAR(8), B.START, 112)) AS START
				, CONVERT(DATETIME, CONVERT(VARCHAR(8), B.STOP, 112)) AS STOP
				, B.Date_Received_DCP AS Date_Received_DCP
				, COALESCE(B.Blood_Sample_Date_QC_Completed, B.Clinic_Visit_Date_QC_Completed, B.ECG_Date_QC_Completed
							, B.ILOX_Date_QC_Completed, B.Questionnaire_Date_QC_Completed, B.RespFit_Date_QC_Completed
							, B.Spirometry_Date_QC_Completed, B.Urine_Sample_Date_QC_Completed, B.Vision_Date_QC_Completed, B.XRay_Date_QC_Completed, B.Hearing_Date_QC_Completed) AS Date_QC_Completed
				, COALESCE(B.MMP_Total_Participants, 0) + COALESCE(B.Hearing_Total_Participants, 0) AS Total_Participants
				, NULL AS MAIL_DATE
				, 0 AS PARTIAL_MAILED
		FROM dbo.BATCH B
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
		WHERE B.STOP BETWEEN @PARM_START AND @PARM_STOP
			--AND B.Source_Type NOT IN ('ONLINE')
			AND B.Historical <> 1
			AND WOH.Cancelled = 0
	) T
	WHERE WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')

UPDATE T
SET T.MAIL_DATE = QC.MAIL_DATE
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT DISTINCT EVENT_ID				
							, BATCH_ID			
							, MAX(MAIL_DATE) AS MAIL_DATE
			FROM dbo.EXM_QCRulesLastRun
			GROUP BY EVENT_ID				
					, BATCH_ID
			HAVING MAX(MAIL_DATE) IS NOT NULL	
		) QC ON QC.EVENT_ID = T.WO_No
			AND QC.BATCH_ID = T.BATCH_ID

UPDATE T
SET T.PARTIAL_MAILED = 1
FROM @TBL_FINAL T
	INNER JOIN
		(
			SELECT	DISTINCT EVENT_ID				
					, BATCH_ID			
			FROM dbo.EXM_QCRulesLastRun
			WHERE MAIL_DATE IS NULL
		) QC ON QC.EVENT_ID = T.WO_No
			AND QC.BATCH_ID = T.BATCH_ID
WHERE T.MAIL_DATE IS NOT NULL

SELECT *
FROM @TBL_FINAL
WHERE MAIL_DATE IS NULL
 	AND DATEADD(D, 30, STOP) <= GETDATE()
--and BATCH_ID = '4254839'

ORDER BY STOP

--SELECT * FROM BATCH WHERE WO_No = '343256'