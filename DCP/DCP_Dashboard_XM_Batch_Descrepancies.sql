DECLARE @PARM_START AS DATETIME
DECLARE @PARM_STOP AS DATETIME

SET @PARM_START = '11/1/2013'
SET @PARM_STOP = '1/20/2014'

DECLARE @TBL_FINAL TABLE
(
	WO_No					VARCHAR(20)
	, BATCH_ID				VARCHAR(20)
	, Source_Type			VARCHAR(20)
	, Source_Detail			VARCHAR(100)
	, SERVICE_TYPE			VARCHAR(20)
	, START					DATETIME
	, STOP					DATETIME
	, Date_Received_DCP		DATETIME
	, Date_QC_Completed		DATETIME
	, Total_Participants	INT
	, MAIL_DATE				DATETIME
)

INSERT INTO @TBL_FINAL
	SELECT	B.WO_No
			, B.BATCH_ID
			, B.Source_Type
			, B.Source_Detail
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
	FROM dbo.BATCH B
		INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS
	WHERE B.STOP BETWEEN @PARM_START AND @PARM_STOP
		--AND B.Source_Type NOT IN ('ONLINE')
		AND B.Historical <> 1
		AND WOH.Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'CLOSED')
		AND WOH.Cancelled = 0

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

--SELECT * 
--FROM
--(
--WHERE Date_Received_DCP is null and Date_QC_Completed is not null
SELECT	1 AS PK
		, 'No DCP Received Date' AS CATEGORY
		, WO_No				
		, BATCH_ID			
		, Source_Type		
		, Source_Detail		
		, SERVICE_TYPE		
		, START				
		, STOP				
		, Date_Received_DCP	
		, Date_QC_Completed	
		, Total_Participants
		, MAIL_DATE
FROM @TBL_FINAL
WHERE Date_Received_DCP IS NULL
	AND Date_QC_Completed IS NOT NULL

-- WHERE Total_Participants = 0 AND Date_QC_Completed is not null
UNION ALL
SELECT	2 AS PK
		, 'No Total Participants Entered' AS CATEGORY
		, WO_No				
		, BATCH_ID			
		, Source_Type		
		, Source_Detail		
		, SERVICE_TYPE		
		, START				
		, STOP				
		, Date_Received_DCP	
		, Date_QC_Completed	
		, Total_Participants
		, MAIL_DATE
FROM @TBL_FINAL
WHERE Total_Participants = 0 
	AND Date_QC_Completed IS NOT NULL

-- WHERE Date_QC_Completed < Date_Received_DCP
UNION ALL
SELECT	3 AS PK
		, 'QC Date < DCP Received Date' AS CATEGORY
		, WO_No				
		, BATCH_ID			
		, Source_Type		
		, Source_Detail		
		, SERVICE_TYPE		
		, START				
		, STOP				
		, Date_Received_DCP	
		, Date_QC_Completed	
		, Total_Participants
		, MAIL_DATE
FROM @TBL_FINAL
WHERE Date_QC_Completed < Date_Received_DCP

-- WHERE MAIL_DATE < Date_QC_Completed OR MAIL_DATE < Date_Received_DCP
UNION ALL
SELECT	4 AS PK
		, 'Mail Date < DCP Received Date OR QC Date' AS CATEGORY
		, WO_No				
		, BATCH_ID			
		, Source_Type		
		, Source_Detail		
		, SERVICE_TYPE		
		, START				
		, STOP				
		, Date_Received_DCP	
		, Date_QC_Completed	
		, Total_Participants
		, MAIL_DATE
FROM @TBL_FINAL
WHERE MAIL_DATE < Date_QC_Completed 
	OR MAIL_DATE < Date_Received_DCP
	OR (MAIL_DATE IS NOT NULL AND Date_Received_DCP IS NULL)
	OR (MAIL_DATE IS NOT NULL AND Date_QC_Completed IS NULL)

--) T
--WHERE PK = 4
--WHERE Date_Received_DCP IS NULL
--WHERE BATCH_ID = '4253843'
