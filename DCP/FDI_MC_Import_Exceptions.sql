SELECT	FT.Sort
		, FT.TableName
		, FT.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, O.ORG_NAME
		, FI.WorkOrder
		, FT.TestDate
		, FI.ParticipantCount AS ImportCount
		, FT.EmpCount
		, FT.TestCount
		
FROM
(
	SELECT	1 AS Sort
			, 'FDI_Personnel' AS TableName
			, X.ImportId
			, X.ImportStatus
			, CONVERT(VARCHAR(10), FI.TestingDate, 101) AS TestDate
			, COUNT(DISTINCT X.Employee_ID) AS EmpCount
			, NULL AS TestCount
	FROM dbo.EXM_FDI_Personnel X 
		INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
										AND FI.OriginalImportDate >= '20160601'
										AND FI.ImportType = 'MobileCapture' 
										AND FI.ImportStatus = 'PROCESSED'
	WHERE X.ImportStatus NOT IN ('CREATED', 'FOUND', 'PROCESSED', 'VERIFIED', 'Created-NoDuplicateFound','Created-DuplicateResolved')
	GROUP BY X.ImportId
			, X.ImportStatus
			, FI.TestingDate

	UNION ALL
	SELECT	Sort
			, TableName
			, ImportId
			, ImportStatus
			, TestDate
			, EmpCount
			, TestCount
	FROM
	(
		SELECT	2 AS Sort
				, 'FDI_Certification' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_Certification WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Certification X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_CVisit' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_CVisit WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_CVisit X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_Document' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_Document WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Document X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_Farnsworth' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_Farnsworth WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Farnsworth X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_Hearing' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT Test_Date) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(Test_Date), 101) END
					FROM dbo.EXM_FDI_Hearing WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Hearing X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_QCS_Inbound' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_QCS_Inbound WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_QCS_Inbound X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_RespFit' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_RespFit WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_RespFit X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_VisionKeystone' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_VisionKeystone WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_VisionKeystone X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_VisionTitmus' AS TableName
				, X.ImportId
				, X.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_VisionTitmus WHERE ImportId = X.ImportId) AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_VisionTitmus X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus

	----------------------------------------------------------------------------------
		UNION ALL
		SELECT	2 AS Sort
				, 'FDI_Qualfit' AS TableName
				, Q.ImportId
				, Q.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_Qualfit WHERE ImportId = Q.ImportId) AS TestDate
				, COUNT(DISTINCT Q.Employee_ID) AS EmpCount
				, COUNT(Q.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Qualfit Q 
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = Q.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
			INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = Q.ImportId
											AND FP.Employee_ID = Q.Employee_ID
			LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FTQ ON FTQ.ImportId = Q.ImportId
														AND FTQ.Employee_ID = Q.Employee_ID
														AND FTQ.TestDate = Q.TestDate
														AND COALESCE(FTQ.AltTestTime, FTQ.testtime) = Q.TestTime
														AND FTQ.TableRef IN ('QLFT','QNFT','RESPFIT')
			LEFT OUTER JOIN dbo.RESPFIT PrdT on PrdT.EMPLOYEE_ID = FP.xid 
										AND PrdT.START_DATE = Q.TestDate
										AND PrdT.START_TIME = Q.TestTime
		WHERE COALESCE(Q.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE') 
			AND (FTQ.Employee_ID IS NULL OR PrdT.employee_id IS NULL)  -- only show if there is no qcs record or there is no prod test record.
		GROUP BY Q.ImportId
				, Q.ImportStatus

	----------------------------------------------------------------------------------
		UNION ALL
		SELECT	2 AS Sort
				, 'FDI_CVisVital' AS TableName
				, C.ImportId
				, CV.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_CVisVital WHERE ImportId = C.ImportId) AS TestDate
				, COUNT(DISTINCT C.Employee_ID) AS EmpCount
				, COUNT(C.Employee_ID)	AS TestCount
		FROM dbo.EXM_FDI_CVisVital C
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = C.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
			INNER JOIN dbo.EXM_FDI_CVisit CV ON CV.ImportId = C.ImportId 
											AND CV.Employee_ID = C.Employee_ID 
											AND CV.TestDate + CV.TestTime = C.TestDate + C.TestTime
		WHERE COALESCE(C.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE') 
			AND COALESCE(CV.ImportStatus, 0) NOT IN ('DUPLICATE', 'DELETE') 
		GROUP BY C.ImportId
				, CV.ImportStatus

	----------------------------------------------------------------------------------
		UNION ALL
		SELECT	2 AS Sort
				, 'FDI_Spiro' AS TableName
				, S.ImportId
				, S.ImportStatus
				, (SELECT CASE WHEN COUNT(DISTINCT TestDate) > 1 THEN '********' ELSE CONVERT(VARCHAR(10), MIN(TestDate), 101) END
					FROM dbo.EXM_FDI_Spiro WHERE ImportId = S.ImportId) AS TestDate
				, COUNT(DISTINCT S.Employee_ID) AS EmpCount
				, COUNT(S.Employee_ID)	AS TestCount
		FROM dbo.EXM_FDI_Spiro S 
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = S.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
			INNER JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = S.ImportId 
												AND FP.Employee_ID = S.Employee_ID
			LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FtQ ON FTQ.ImportId = S.ImportId
														AND FTQ.Employee_ID = S.Employee_ID
														AND FTQ.TestDate = S.TestDate
														AND COALESCE(FTQ.AltTestTime, FTQ.testtime) = S.TestTime
														AND FTQ.TableRef = 'SPIROMETRY'
			LEFT OUTER JOIN dbo.SPIROMETRY PrdT ON PrdT.EMPLOYEE_ID = FP.XID 
												AND PrdT.TEST_DATE = S.TestDate
												AND PrdT.TEST_TIME = S.TestTime
		WHERE COALESCE(S.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE') 
			AND (FTQ.Employee_ID IS NULL OR PrdT.EMPLOYEE_ID IS NULL)   -- only show if there is no qcs record or there is no prod test record.
		GROUP BY S.ImportId
				, S.ImportStatus

	) TS
	WHERE ImportId NOT IN (	SELECT X.ImportId 
							FROM dbo.EXM_FDI_Personnel X 
								INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
																AND FI.OriginalImportDate >= '20160601'
																AND FI.ImportType = 'MobileCapture' 
																AND FI.ImportStatus = 'PROCESSED'
							WHERE X.ImportStatus NOT IN ('CREATED', 'FOUND', 'PROCESSED', 'VERIFIED','Created-NoDuplicateFound','Created-DuplicateResolved'))
) FT
	INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = FI.Org2_ID
-- where ft.ImportId = '77ACC3A4-0EE6-404D-9310-B52315C80446'
ORDER BY FT.Sort
		, FT.TableName
		, FI.OriginalImportDate DESC
		, FT.TestDate DESC