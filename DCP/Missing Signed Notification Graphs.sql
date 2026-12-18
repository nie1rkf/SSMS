SELECT T.*
		, WOH.service_type
		, WOL.Type
		, WOL.No_
		, WOL.Description
FROM
(
	select	M.WorkOrder AS WO_No
			, M.eCaptureUser
			, M.HostComputerName
			--, FDI.FDI_EMPLOYEE_ID
			, CASE WHEN CHARINDEX('EC', D.EmployeeID) = 0 AND FDI.XID IS NULL THEN D.EmployeeID ELSE FDI.XID END AS EMPLOYEE_ID
			--, FDI.XID
			, H.TestDateTime
 			, H.TestType
	FROM DataTransferAccumulator.dbo.Manifest M
		INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
							AND P.ProcessedName = 'HearingConservationCompleted'
							AND P.Status <> 'Duplicate'
		INNER JOIN DataTransferAccumulator.dbo.HearingTestResults H 
				INNER JOIN DataTransferAccumulator.dbo.Demographics D 
					ON D.PayloadID = H.PayloadID
			ON H.PayloadID = M.PayloadID
		LEFT OUTER JOIN
			(
				SELECT DISTINCT I.WorkOrder	AS WO_NO
						, I.Tech
						, I.Unit
						, LEFT(P.Employee_ID, 9) AS FDI_EMPLOYEE_ID
						, P.Current_XID			AS XID
						, CASE WHEN P.ImportStatus = 'Exception' THEN 'FDI' END AS Exception
						, FDIH.Test_Date + FDIH.Test_Time AS FDI_TestDateTime
						--, I.OriginalImportDate
						, FDIH.ImportStatus
				FROM EXM_Staging.dbo.EXM_FDI_Import I
					INNER JOIN EXM_Staging.dbo.EXM_FDI_PERSONNEL P ON P.ImportId = I.ImportId
					LEFT OUTER JOIN EXM_Staging.dbo.EXM_FDI_Hearing FDIH ON FDIH.ImportId = P.ImportId
									AND FDIH.Employee_ID = P.Employee_ID
				WHERE I.OriginalImportDate > '2024-07-27 07:11:38.040'
					AND FDIH.ImportStatus <> 'Complete_Not_Imported'
					AND P.ImportStatus <> 'Exception'
			) FDI ON FDI.WO_NO = M.WorkOrder
				AND FDI.Tech = M.eCaptureUser
				AND FDI.Unit = M.TestSpace
				AND D.EmployeeID LIKE FDI.FDI_EMPLOYEE_ID + '%'
				AND FDI.FDI_TestDateTime = H.TestDateTime
	WHERE P.CreatedDateTime BETWEEN '9/1/2024' AND '11/15/2024'
		AND H.TestType <> 'X'
		--AND FDI.XID IS NULL
		AND CASE WHEN CHARINDEX('EC', D.EmployeeID) = 0 AND FDI.XID IS NULL THEN D.EmployeeID ELSE FDI.XID END IS NOT NULL
) T
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = T.WO_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.[No_ Scheduled] > 0
													AND WOL.Type = 'PANEL'
													AND CHARINDEX('Audio', WOL.Description) > 0		
													AND WOL.No_ IN ('00001', '00002', '00003', '00004', '00005', '00006') 
	LEFT OUTER JOIN dbo.HEARATTCH HA ON HA.EMPLOYEE_ID = T.EMPLOYEE_ID
						AND HA.TEST_DATE + HA.TEST_TIME = T.TestDateTime
WHERE T.WO_No NOT IN ('324647', '224219')
	AND HA.EMPLOYEE_ID IS NULL
ORDER BY T.WO_No
		, T.EMPLOYEE_ID
		, T.TestDateTime
--SELECT DISTINCT B.WO_No
--FROM dbo.HEARING H
--	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
--	LEFT OUTER JOIN dbo.HEARATTCH HA ON HA.EMPLOYEE_ID = H.EMPLOYEE_ID
--							AND HA.TEST_DATE = H.TEST_DATE
--							AND HA.TEST_TIME = H.TEST_TIME
--WHERE H.TEST_DATE >= '9/1/2024'
--	AND H.TEST_TYPE <> 'X'
--	AND B.Company_No <> '100000'
--	AND B.Source_Type NOT IN ('SALUX ON-DEMAND', 'OTHER', 'CLIENT', 'ONLINE', '3RD_PARTY', 'CLINIC')
--	AND HA.EMPLOYEE_ID IS NULL
--	AND B.DESCRIPTION = 'FDT2-UnitAudioUpload'

	select	M.WorkOrder AS WO_No
			, M.eCaptureUser
			, M.HostComputerName
			, FDI.FDI_EMPLOYEE_ID
			, CASE WHEN CHARINDEX('EC', D.EmployeeID) = 0 AND FDI.XID IS NULL THEN D.EmployeeID ELSE FDI.XID END AS EMPLOYEE_ID
			, FDI.XID
			, H.TestDateTime
			, H.TestType
	FROM DataTransferAccumulator.dbo.Manifest M
		INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
							AND P.ProcessedName = 'HearingConservationCompleted'
							AND P.Status <> 'Duplicate'
		INNER JOIN DataTransferAccumulator.dbo.HearingTestResults H 
				INNER JOIN DataTransferAccumulator.dbo.Demographics D 
					ON D.PayloadID = H.PayloadID
			ON H.PayloadID = M.PayloadID
		LEFT OUTER JOIN
			(
				SELECT DISTINCT I.WorkOrder	AS WO_NO
						, I.Tech
						, I.Unit
						, LEFT(P.Employee_ID, 9) AS FDI_EMPLOYEE_ID
						, P.Current_XID			AS XID
						, CASE WHEN P.ImportStatus = 'Exception' THEN 'FDI' END AS Exception
						, FDIH.Test_Date + FDIH.Test_Time AS FDI_TestDateTime
						--, I.OriginalImportDate
						, FDIH.ImportStatus
				FROM EXM_Staging.dbo.EXM_FDI_Import I
					INNER JOIN EXM_Staging.dbo.EXM_FDI_PERSONNEL P ON P.ImportId = I.ImportId
					LEFT OUTER JOIN EXM_Staging.dbo.EXM_FDI_Hearing FDIH ON FDIH.ImportId = P.ImportId
									AND FDIH.Employee_ID = P.Employee_ID
				WHERE I.OriginalImportDate > '2024-07-27 07:11:38.040'
					AND FDIH.ImportStatus <> 'Complete_Not_Imported'
					AND P.ImportStatus <> 'Exception'
			) FDI ON FDI.WO_NO = M.WorkOrder
				AND FDI.Tech = M.eCaptureUser
				AND FDI.Unit = M.TestSpace
				AND D.EmployeeID LIKE FDI.FDI_EMPLOYEE_ID + '%'
				AND FDI.FDI_TestDateTime = H.TestDateTime
	WHERE P.CreatedDateTime BETWEEN '9/1/2024' AND '11/15/2024'
		AND H.TestType <> 'X'
		--AND FDI.XID IS NULL
		AND CASE WHEN CHARINDEX('EC', D.EmployeeID) = 0 AND FDI.XID IS NULL THEN D.EmployeeID ELSE FDI.XID END IS NULL
		AND M.WorkOrder <> '324647'
ORDER BY M.WorkOrder 
		, CASE WHEN CHARINDEX('EC', D.EmployeeID) = 0 AND FDI.XID IS NULL THEN D.EmployeeID ELSE FDI.XID END 
		, H.TestDateTime



SELECT	M.WO_No
		, M.eCaptureUser
		, M.HostComputerName
		, H.EMPLOYEE_ID
		, H.TEST_DATE + H.TEST_TIME AS TEST_DATETIME
		, H.TEST_TYPE
		, CASE WHEN HA.EMPLOYEE_ID IS NOT NULL THEN 'Yes' ELSE 'No' END AS Signed_Notification
		, WOH.Service_Type
		, WOL.Description
FROM dbo.HEARING H
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID
	INNER JOIN 
		(
			SELECT DISTINCT WorkOrder AS WO_No
					, STUFF((SELECT DISTINCT '|' + eCaptureUser
						FROM DataTransferAccumulator.dbo.Manifest 
						WHERE WorkOrder = A.WorkOrder
						FOR XML PATH('')),1,1,'') AS eCaptureUser
					, STUFF((SELECT DISTINCT'|' + HostComputerName
						FROM DataTransferAccumulator.dbo.Manifest 
						WHERE WorkOrder = A.WorkOrder
						FOR XML PATH('')),1,1,'') AS HostComputerName
			FROM DataTransferAccumulator.dbo.Manifest A
		) M ON M.WO_NO = B.WO_NO
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH ON WOH.No_ = B.WO_No COLLATE Latin1_General_100_CI_AS
	INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
													AND WOL.[No_ Scheduled] > 0
													AND WOL.Type = 'PANEL'
													AND CHARINDEX('Audio', WOL.Description) > 0		
													AND WOL.No_ IN ('00001', '00002', '00003', '00004', '00005', '00006') 
	LEFT OUTER JOIN dbo.HEARATTCH HA ON HA.EMPLOYEE_ID = H.EMPLOYEE_ID
							AND HA.TEST_DATE = H.TEST_DATE
							AND HA.TEST_TIME = H.TEST_TIME
WHERE H.TEST_DATE >= '9/1/2024'
	AND H.TEST_TYPE <> 'X'
	AND B.Company_No <> '100000'
	AND M.WO_No <> '324647'
	--AND HA.EMPLOYEE_ID IS NULL
ORDER BY M.WO_No
		, H.EMPLOYEE_ID
		, H.TEST_DATE + H.TEST_TIME

