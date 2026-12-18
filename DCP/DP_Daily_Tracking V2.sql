DECLARE @PARM_DCPName	VARCHAR(65)
SET @PARM_DCPName = 'ALL'

DECLARE @PARM_START DATETIME
DECLARE @PARM_STOP DATETIME
SET @PARM_START = DATEADD(MONTH, -8, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @PARM_STOP  = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

--select @PARM_START, @PARM_STOP

SELECT	DISTINCT UA.DisplayName
		, WOH.No_			AS WO_No
		, B.BATCH_ID		AS BATCH_ID
		, WOH.service_type
		, P.Name			AS [Priority]
		, CASE WHEN E.Table_Ref = 'EXM_CLEARANCE' THEN 'CLEARANCE' ELSE E.Table_Ref END AS Test_Category
		, C.[Company No_]	AS Company_No
		, C.[Company Name]	AS Company_Name
		, B.Source_Type + '-' + B.Source_Detail AS SourceInfo
		, WOH.[Service Start Date] AS Service_Start_Date
		, WOH.[Service End Date] AS Service_End_Date
		, S.WO_Status		AS WO_Status
		, E.CurrentBaseStateID
		, CASE WHEN Q.BATCH_ID IS NULL AND E.CurrentBaseStateID = 33 THEN 'Missing QC Date' ELSE BS.Name END AS StateName
		, CONVERT(DATETIME, CONVERT(DATE, E.CurrentFlowStateDateTime))	AS CurrentDate
		, COALESCE(B.MMP_Total_Participants, B.Hearing_Total_Participants, 0) AS Total_Participants
		, COALESCE(B.MMP_Total_Participants, 0)	AS MMP_Participants
		, COALESCE(B.Hearing_Total_Participants, 0) AS Hearing_Participants
		, COALESCE(B.Hearing_Tests_Expected, 0) AS Hearing_Tests
		, B.Multiphasic_Comments
		, CASE WHEN Q.BATCH_ID IS NULL AND E.CurrentBaseStateID = 33 THEN 0 ELSE 1 END AS DCP_Segment
		, Q.QC_DATE
FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
	INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Contact] C ON C.No_ = WOH.[Customer No_]
	INNER JOIN dbo.BATCH B ON B.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
	INNER JOIN dbo.EXMFLW_Entities E 
			INNER JOIN dbo.EXMFLW_EntityPriorities P ON P.ID = E.PriorityID
			INNER JOIN dbo.EXMFLW_BaseStates BS ON BS.ID = E.CurrentBaseStateID
			INNER JOIN dbo.EXMFLW_UserAccounts UA ON UA.ID = E.CurrentOwnerID
		ON E.Batch_ID = B.BATCH_ID
			AND E.EntityTypeID <> 1
	LEFT OUTER JOIN
		(
			SELECT	BATCH_ID
					, MAX(QC_DATE) AS QC_DATE
			FROM
			(
				SELECT	BATCH_ID
						, Blood_Sample_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Blood_Sample_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, Clinic_Visit_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Clinic_Visit_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, ECG_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE ECG_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, Hearing_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Hearing_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, ILOX_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE ILOX_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, Questionnaire_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Questionnaire_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, RespFit_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE RespFit_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, Spirometry_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Spirometry_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, Urine_Sample_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Urine_Sample_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, Vision_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Vision_Date_QC_Completed IS NOT NULL

				UNION ALL
				SELECT	BATCH_ID
						, XRay_Date_QC_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE XRay_Date_QC_Completed IS NOT NULL
				
				UNION ALL
				SELECT	BATCH_ID
						, Resp_Clearance_Date_Review_Completed AS QC_DATE
				FROM dbo.BATCH
				WHERE Resp_Clearance_Date_Review_Completed IS NOT NULL
			) B
			GROUP BY B.BATCH_ID
		) Q ON Q.BATCH_ID = B.BATCH_ID
WHERE S.Service_Date BETWEEN @PARM_START AND @PARM_STOP
	AND S.WO_Status NOT IN ('OPEN', 'LOST', 'CANCELLED', 'REQUESTED')
	AND WOH.service_type <> 'COVID'
	--AND NOT ((S.WO_Status = 'CLOSED' OR WOH.Reported = 1) AND E.CurrentBaseStateID IN (33, 34))
	AND C.[Company No_] NOT IN ('100000', '100001')
	AND (E.CurrentBaseStateID NOT IN (1, 2, 33, 34, 81) OR (E.CurrentBaseStateID = 33 AND Q.QC_DATE IS NULL AND  WOH.service_type <> 'PROSVCS'))
	AND UA.DisplayName NOT IN ('AMBER WALLACE', 'Audiology Review Team', 'Cindy Bloyer', 'Clearance Review Production Scheduling', 'Debbie Jonas', 'Diane Bachman', 'Marjorie Grantham')
	AND (UA.DisplayName IN (@PARM_DCPName) OR 'ALL' IN (@PARM_DCPName))
ORDER BY  UA.DisplayName
		, CASE WHEN Q.BATCH_ID IS NULL AND E.CurrentBaseStateID = 33 THEN 0 ELSE 1 END
		, WOH.[Service Start Date]
		, WOH.No_