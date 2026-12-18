DECLARE @PARM_WEEKOF	DATETIME
SET @PARM_WEEKOF = '5/25/2025'

	SELECT	DISTINCT C.Client_Code	AS [Site]
			, M.WorkOrder			AS WO_No
			, DATEADD(DAY, - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, H.TestDateTime))) + 1, CONVERT(DATETIME, CONVERT(DATE, H.TestDateTime))) AS WeekOf
			, M.eCaptureUser		AS Tech
			, DENSE_RANK() OVER (PARTITION BY M.WorkOrder, D.LastName + ', ' + D.FirstName, CASE WHEN YEAR(D.DateOfBirth) < 1900 THEN '19700101' ELSE D.DateOfBirth END ORDER BY H.TestDateTime) AS ROW_No
			, CASE WHEN D.EmployeeID <> FDI.XID AND FDI.XID IS NOT NULL THEN FDI.XID ELSE LEFT(D.EmployeeID, 9) END AS EMPLOYEE_ID
			, D.LastName + ', ' + D.FirstName	AS LNF_NAME
			, CONVERT(DATETIME, CONVERT(DATE, H.TestDateTime)) AS TEST_DATE
			, H.TestType					AS TEST_TYPE
			, COALESCE(H.LeftEarSTS, 0)		AS Left_STS
			, COALESCE(H.RightEarSTS, 0)	AS Right_STS
			, COALESCE(H.LeftEarPR, 0)		AS Left_PR
			, COALESCE(H.RightEarPR, 0)		AS Right_PR
	FROM DataTransferAccumulator.dbo.Manifest M
		INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
			ON WOH.No_ = M.WorkOrder COLLATE Latin1_General_100_CI_AS
		INNER JOIN DataTransferAccumulator.dbo.Payload P ON P.ID = M.PayloadID
							AND P.ProcessedName = 'HearingConservationCompleted'
							AND P.Status <> 'Duplicate'
		INNER JOIN DataTransferAccumulator.dbo.HearingTestResults H 
				INNER JOIN DataTransferAccumulator.dbo.Demographics D ON D.PayloadID = H.PayloadID
			ON H.PayloadID = M.PayloadID
		LEFT OUTER JOIN
			(
				SELECT DISTINCT I.WorkOrder	AS WO_NO
						, I.Tech
						, I.Unit
						, LEFT(P.Employee_ID, 9) AS FDI_EMPLOYEE_ID
						, P.Current_XID			AS XID
						, FDIH.Test_Date + FDIH.Test_Time AS FDI_TestDateTime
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
	WHERE M.ClientID = '113020'
		AND CONVERT(DATETIME, CONVERT(DATE, H.TestDateTime)) >= '1/1/2025'
		AND ((COALESCE(H.LeftEarSTS, 0)	+ COALESCE(H.RightEarSTS, 0) + COALESCE(H.LeftEarPR, 0) + COALESCE(H.RightEarPR, 0)	> 0 AND TestType = 'A')
			OR TestType = 'V')
			--AND M.WorkOrder = '721219'
		and DATEADD(DAY, - DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, H.TestDateTime))) + 1, CONVERT(DATETIME, CONVERT(DATE, H.TestDateTime))) = @PARM_WEEKOF
		and C.Client_Code = 'IGQ1'
	order by CONVERT(DATETIME, CONVERT(DATE, H.TestDateTime))