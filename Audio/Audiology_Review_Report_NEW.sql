SELECT	M.WorkOrder						AS WO_No
		, CONVERT(VARCHAR(12), M.ClientID)	AS ORG2_ID
		, O2.ORG_NAME					AS ORG2_NAME
		--, COALESCE(D.FacilityID, WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS) AS ORG9_ID
		--, COALESCE(O9.ORG_NAME, WOH.[Customer Name] COLLATE Latin1_General_100_CI_AS) AS ORG9_NAME
		, COALESCE(O9.REGULATORY_AGENCY, WOH9.REGULATORY_AGENCY COLLATE Latin1_General_100_CI_AS, 'N/A') AS REGULATORY_AGENCY
		, COUNT(H.TestType)				AS TEST_TYPE_CT
		, SUM(CASE WHEN H.TestType = 'B' THEN 1 ELSE 0 END) AS B_TEST_TYPE_CT
		, CASE WHEN COUNT(H.TestType) = SUM(CASE WHEN H.TestType = 'B' THEN 1 ELSE 0 END) THEN 'Yes' ELSE 'No' END AS ALL_BASELINES
		, SUM(CASE WHEN H.TestType = 'B' AND FDI.TEST_TYPE <> 'B' THEN 1 ELSE 0 END) AS B_TEST_TYPE_DIFF_CT
		, CASE WHEN SUM(COALESCE(H.LeftEarSTS, 0)) + SUM(COALESCE(H.RightEarSTS, 0)) > 0 THEN 'Yes' ELSE 'No' END	AS STS
		, CASE WHEN SUM(COALESCE(H.LeftEarPR, 0)) + SUM(COALESCE(H.RightEarPR, 0)) > 0 THEN 'Yes' ELSE 'No' END	AS REC
		, CASE WHEN SUM(CASE WHEN H.TestType = 'X' THEN 1 ELSE 0 END) > 0 THEN 'Yes' ELSE 'No' END AS X_TEST_TYPE_CT
		, CASE WHEN COALESCE(O9.REGULATORY_AGENCY, WOH9.REGULATORY_AGENCY COLLATE Latin1_General_100_CI_AS, 'N/A') = 'MSHA' THEN 'Yes' ELSE 'No' END	AS REG_AGENCY
FROM DataTransferAccumulator.dbo.Manifest M
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
			INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO WOH9 ON WOH9.ORG_ID = WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS
		ON WOH.No_ = M.WorkOrder COLLATE Latin1_General_100_CI_AS
	INNER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O2 ON O2.ORG_ID = M.ClientID
	INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
												AND P.ProcessedName = 'HearingConservationCompleted'
	INNER JOIN DataTransferAccumulator.dbo.HearingTestResults H 
			INNER JOIN DataTransferAccumulator.dbo.Demographics D 
					LEFT OUTER JOIN DataPipe_PROD.dbo.EXM_ORGINFO O9 ON O9.ORG_ID = D.FacilityID
				ON D.PayloadID = H.PayloadID
		ON H.PayloadID = M.PayloadID
	LEFT OUTER JOIN 	
		(
			SELECT	I.WorkOrder AS WO_No
					, P.Employee_ID AS P_Employee_ID
					, FDIH.Employee_ID AS FDIHEmployee_ID
					, P.Current_XID
					, H.TEST_TYPE
			FROM EXM_Staging.dbo.EXM_FDI_Import I
				INNER JOIN EXM_Staging.dbo.EXM_FDI_Personnel P ON P.ImportId = I.ImportId
				INNER JOIN EXM_Staging.dbo.EXM_FDI_Hearing FDIH ON FDIH.ImportId = P.ImportId
													AND FDIH.Employee_ID = P.Employee_ID
				INNER JOIN DataPipe_PROD.dbo.HEARING H  ON H.EMPLOYEE_ID = P.Current_XID
													AND H.TEST_DATE + H.TEST_TIME = FDIH.Test_Date + FDIH.Test_Time
		) FDI ON FDI.WO_No = M.WorkOrder						
			AND FDI.P_Employee_ID = D.EmployeeID
	INNER JOIN 
		(
			SELECT	DISTINCT B.WO_No
			FROM dbo.EXMFLW_Entities E 
				INNER JOIN dbo.BATCH B ON B.BATCH_ID = E.BATCH_ID
			WHERE E.CurrentBaseStateID = 19 -- Pending Initial Assignment (Audio Review)
		) HY ON HY.WO_No = M.WorkOrder
GROUP BY M.WorkOrder
		, M.ClientID
		, O2.ORG_NAME
		--, COALESCE(D.FacilityID, WOH.[Customer No_] COLLATE Latin1_General_100_CI_AS)
		--, COALESCE(O9.ORG_NAME, WOH.[Customer Name] COLLATE Latin1_General_100_CI_AS)
		, COALESCE(O9.REGULATORY_AGENCY, WOH9.REGULATORY_AGENCY COLLATE Latin1_General_100_CI_AS, 'N/A')
