DECLARE @PARM_CLIENTID	VARCHAR(12)
DECLARE @PARM_START		DATETIME
DECLARE @PARM_STOP		DATETIME

SET @PARM_CLIENTID	= '111225'
SET @PARM_START		= '1/1/2015'
SET @PARM_STOP		= '12/31/2015'

IF OBJECT_ID('tempdb..#TBL_START') IS NOT NULL
    DROP TABLE #TBL_START

CREATE TABLE #TBL_START
(
	WO_No						VARCHAR(20)
	, BATCH_ID					VARCHAR(20)
	, AE						VARCHAR(65)
	, Company_No				VARCHAR(30)
	, Company_Name				VARCHAR(30)
	, Customer_No				VARCHAR(30)
	, Customer_Name				VARCHAR(30)
	, Service_Start_Date		DATETIME
	, Service_End_Date			DATETIME
	, WO_Status					VARCHAR(20)
	, Date_Received_DCP			DATETIME
	, WOL_Scheduled				INT
	, Total_Participants		INT
	, Min_Mailroom_Recvd_Date	DATETIME
	, Max_Mailroom_Recvd_Date	DATETIME
	, Mailroom_Recvd_Date		VARCHAR(50)
)

INSERT INTO #TBL_START
	SELECT	WO_No
			, BATCH_ID
			, AE
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, Service_Start_Date
			, Service_End_Date
			, WO_Status
			, Date_Received_DCP
			, WOL_Scheduled
			, Total_Participants
			, MIN_MAILROOM_RECVD_DATE
			, MAX_MAILROOM_RECVD_DATE
			, CASE	WHEN MIN_MAILROOM_RECVD_DATE = MAX_MAILROOM_RECVD_DATE
					THEN CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101)
					ELSE CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101) + ' - ' + CONVERT(VARCHAR(10), MAX_MAILROOM_RECVD_DATE, 101) END AS Mailroom_Recvd_Date
	FROM
	(
		SELECT	WOH.No_							AS WO_No
				, B.BATCH_ID					AS BATCH_ID
				, WOH.[Account Administrator]	AS AE
				, S.Service_Start_Date			AS Service_Start_Date
				, S.Service_End_Date			AS Service_End_Date
				, C.[Company No_]				AS Company_No
				, C.[Company Name]				AS Company_Name
				, C.No_							AS Customer_No
				, C.Name						AS Customer_Name
				, S.WO_Status
				, B.Date_Received_DCP
				, WOL.[No_ Scheduled]			AS WOL_Scheduled
				, COALESCE(B.MMP_Total_Participants, B.Hearing_Total_Participants) AS Total_Participants
				, WMN.MIN_MAILROOM_RECVD_DATE
				, WMX.MAX_MAILROOM_RECVD_DATE
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																	AND WOL.Type IN ('PANEL', 'TEST')
																	AND WOL.No_ <> '00200'
			INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MIN(received_date) AS MIN_MAILROOM_RECVD_DATE
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMN ON WMN.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(received_date) AS MAX_MAILROOM_RECVD_DATE
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMX ON WMX.WO_No = WOH.No_
		WHERE C.[Company No_] = @PARM_CLIENTID
			AND S.Service_Start_Date >= @PARM_START AND S.Service_End_Date <= @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND (B.SOURCE_DETAIL NOT LIKE ('OnClear%') OR B.SOURCE_DETAIL IS NULL)
	) R

INSERT INTO #TBL_START
	SELECT	WO_No
			, NULL AS BATCH_ID
			, AE
			, Company_No
			, Company_Name
			, Customer_No
			, Customer_Name
			, Service_Start_Date
			, Service_End_Date
			, WO_Status
			, NULL AS Date_Received_DCP
			, WOL_Scheduled
			, 0  AS Total_Participants
			, MIN_MAILROOM_RECVD_DATE
			, MAX_MAILROOM_RECVD_DATE
			, CASE	WHEN MIN_MAILROOM_RECVD_DATE = MAX_MAILROOM_RECVD_DATE
					THEN CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101)
					ELSE CONVERT(VARCHAR(10), MIN_MAILROOM_RECVD_DATE, 101) + ' - ' + CONVERT(VARCHAR(10), MAX_MAILROOM_RECVD_DATE, 101) END AS Mailroom_Recvd_Date
	FROM
	(
		SELECT	WOH.No_							AS WO_No
				, WOH.[Account Administrator]	AS AE
				, S.Service_Start_Date			AS Service_Start_Date
				, S.Service_End_Date			AS Service_End_Date
				, C.[Company No_]				AS Company_No
				, C.[Company Name]				AS Company_Name
				, C.No_							AS Customer_No
				, C.Name						AS Customer_Name
				, S.WO_Status
				, WOL.[No_ Scheduled]			AS WOL_Scheduled
				, WMN.MIN_MAILROOM_RECVD_DATE
				, WMX.MAX_MAILROOM_RECVD_DATE
		FROM EXAM_PROD.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXAM_PROD.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			INNER JOIN EXAM_PROD.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXAM_PROD.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																	AND WOL.Type IN ('PANEL', 'TEST')
																	AND WOL.No_ <> '00200'
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MIN(received_date) AS MIN_MAILROOM_RECVD_DATE
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMN ON WMN.WO_No = WOH.No_
			LEFT OUTER JOIN
				(
					SELECT	[Work Order No_] AS WO_No
							, MAX(received_date) AS MAX_MAILROOM_RECVD_DATE
					FROM EXAM_PROD.dbo.[Examinetics$Work Order Line]
					WHERE NULLIF(received_date, '1/1/1753') IS NOT NULL
					GROUP BY [Work Order No_]
				) WMX ON WMX.WO_No = WOH.No_
		WHERE C.[Company No_] = @PARM_CLIENTID
			AND S.Service_Start_Date >= @PARM_START AND S.Service_End_Date <= @PARM_STOP
			AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED')
			AND WOH.No_ COLLATE SQL_Latin1_General_CP1_CI_AS NOT IN (SELECT DISTINCT WO_No FROM #TBL_START) 
	) R

--SELECT * FROM #TBL_START

--========================================================================================
-- Gather MAIL_DATE
--========================================================================================
	--INSERT INTO #TBL_MAIL_EMPLOYEES
		SELECT DISTINCT T.EMPLOYEE_ID, 'Hearing'		AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.HEARING T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Hearing'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'CVisit'		AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.CVISIT T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'CVisit'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Blood'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.BLOODSAMPLE T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'BloodSample'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Urine'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.URINESAMPLE T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'UrineSample'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Spiro'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.SPIROMETRY T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Spirometry'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Vision'		AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.VISION T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Vision'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'ECG'			AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.ECG T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'ECG'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'ILOX'			AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.ILOX T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'ILOX'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'XRay'			AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.XRAY T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'XRay'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'RespFit'		AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.RESPFIT T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'RespFit'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Clear'	AS TABLE_REF, T.BATCH_ID, W.WO_No, MAIL_DATE
		FROM dbo.EXM_Clearance T
			INNER JOIN dbo.BATCH B ON B.BATCH_ID = T.BATCH_ID
			INNER JOIN #TBL_START W ON W.BATCH_ID = B.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE (QC.TABLE_REF LIKE '%Clearance')
		--  3/3/2015 - RKF - Don't remember why the below criteria was in place but it eliminated any of the other
		--					 17 different clearance Table Ref from the dbo.EXM_QCRulesLastRun table
			--AND B.SOURCE_TYPE IN ('ONLINE'))
			--OR QC.TABLE_REF = 'RespiratorClearance'

		UNION ALL
		SELECT DISTINCT T.EMPLOYEE_ID, 'Questionnaire'	AS TABLE_REF, T.BATCH_ID, B.WO_No, MAIL_DATE
		FROM dbo.QUESTIONNAIRE T
			INNER JOIN #TBL_START B ON B.BATCH_ID = T.BATCH_ID
			LEFT OUTER JOIN dbo.EXM_QCRulesLastRun QC ON QC.EMPLOYEE_ID = T.EMPLOYEE_ID
													AND QC.EVENT_ID = B.WO_No
													AND (QC.BATCH_ID = B.BATCH_ID OR QC.BATCH_ID = 'DEFAULT')
		WHERE QC.TABLE_REF = 'Questionnaire'

DROP TABLE #TBL_START