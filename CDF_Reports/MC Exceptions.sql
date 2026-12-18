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
			, FI.TestingDate AS TestDate
			, COUNT(DISTINCT X.Employee_ID) AS EmpCount
			, NULL AS TestCount
	FROM dbo.EXM_FDI_Personnel X 
		INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
										AND FI.OriginalImportDate >= '20160601'
										AND FI.ImportType = 'MobileCapture' 
										AND FI.ImportStatus = 'PROCESSED'
	WHERE X.ImportStatus NOT IN ('CREATED', 'FOUND', 'PROCESSED', 'VERIFIED')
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
				, X.TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Certification X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_CVisit' AS TableName
				, X.ImportId
				, X.ImportStatus
				, X.TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_CVisit X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_Document' AS TableName
				, X.ImportId
				, X.ImportStatus
				, X.TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Document X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_Farnsworth' AS TableName
				, X.ImportId
				, X.ImportStatus
				, TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Farnsworth X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_Hearing' AS TableName
				, X.ImportId
				, X.ImportStatus
				, X.Test_Date AS TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_Hearing X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.Test_Date

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_QCS_Inbound' AS TableName
				, X.ImportId
				, X.ImportStatus
				, X.TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_QCS_Inbound X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_RespFit' AS TableName
				, X.ImportId
				, X.ImportStatus
				, X.TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_RespFit X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_VisionKeystone' AS TableName
				, X.ImportId
				, X.ImportStatus
				, X.TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_VisionKeystone X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

		UNION ALL	
		SELECT	2 AS Sort
				, 'FDI_VisionTitmus' AS TableName
				, X.ImportId
				, X.ImportStatus
				, X.TestDate
				, COUNT(DISTINCT X.Employee_ID) AS EmpCount
				, COUNT(X.Employee_ID) AS TestCount
		FROM dbo.EXM_FDI_VisionTitmus X
			INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
											AND FI.OriginalImportDate >= '20160601'
											AND FI.ImportType = 'MobileCapture' 
											AND FI.ImportStatus = 'PROCESSED'
		WHERE COALESCE(X.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
		GROUP BY X.ImportId
				, X.ImportStatus
				, X.TestDate

	----------------------------------------------------------------------------------
		UNION ALL
		SELECT	2 AS Sort
				, 'FDI_Qualfit' AS TableName
				, Q.ImportId
				, Q.ImportStatus
				, Q.TestDate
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
		WHERE COALESCE(Q.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE') 
			AND (FTQ.Employee_ID IS NULL OR PrdT.employee_id IS NULL)  -- only show if there is no qcs record or there is no prod test record.
		GROUP BY Q.ImportId
				, Q.ImportStatus
				, Q.TestDate

	----------------------------------------------------------------------------------
		UNION ALL
		SELECT	2 AS Sort
				, 'FDI_CVisVital' AS TableName
				, C.ImportId
				, CV.ImportStatus
				, C.TestDate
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
		WHERE COALESCE(C.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE') 
			AND COALESCE(CV.ImportStatus, '') NOT IN ('DUPLICATE', 'DELETE') 
		GROUP BY C.ImportId
				, CV.ImportStatus
				, C.TestDate

	----------------------------------------------------------------------------------
		UNION ALL
		SELECT	2 AS Sort
				, 'FDI_Spiro' AS TableName
				, S.ImportId
				, S.ImportStatus
				, S.TestDate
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
		WHERE COALESCE(S.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE') 
			AND (FTQ.Employee_ID IS NULL OR PrdT.EMPLOYEE_ID IS NULL)   -- only show if there is no qcs record or there is no prod test record.
		GROUP BY S.ImportId
				, S.ImportStatus
				, S.TestDate
	) TS
	WHERE ImportId NOT IN (	SELECT X.ImportId 
							FROM dbo.EXM_FDI_Personnel X 
								INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = X.ImportId
																AND FI.OriginalImportDate >= '20160601'
																AND FI.ImportType = 'MobileCapture' 
																AND FI.ImportStatus = 'PROCESSED'
							WHERE X.ImportStatus NOT IN ('CREATED', 'FOUND', 'PROCESSED', 'VERIFIED'))
) FT
	INNER JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId
	INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = FI.Org2_ID
ORDER BY FT.Sort
		, FT.TableName
		, FI.OriginalImportDate DESC
		, FT.TestDate DESC 
/*
--===============================================================================================================
DECLARE @ImportID	VARCHAR(256)
DECLARE @TableName	VARCHAR(128)
SET @ImportID	= 'B3ED6DA3-7069-43C4-83B5-4F5D56601B92'
SET @TableName	= 'FDI_Qualfit'

SELECT	TableName
		, ImportId
		, Tech
		, TestingDevice
		, org2_id
		, XID
		, Employee_ID
		, LNF_Name
		, TestDateTime
		, Exception
		, QCS_OptionType
		, QCS_OptionId
		, AppVersion
		, SchemaVersion
FROM
(

SELECT	'FDI_Personnel' AS TableName
		, FP.ImportId
		, FP.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FP.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FI.TestingDate AS TestDateTime
		, FP.Exception
		, NULL	AS QCS_OptionType
		, NULL	AS QCS_OptionId
		, FP.AppVersion
		, FP.SchemaVersion
FROM dbo.EXM_FDI_Personnel FP
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FP.ImportId 
WHERE COALESCE(FP.ImportStatus, '') NOT IN ('CREATED', 'FOUND', 'PROCESSED', 'VERIFIED')

UNION ALL
SELECT	'FDI_Certification' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, NULL	AS QCS_OptionType
		, NULL	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_Certification FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_CVisit' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, FTQ.OptionType AS QCS_OptionType
		, FTQ.OptionId	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_CVisit FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
	LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FTQ ON FTQ.ImportId = FT.ImportId
												AND FTQ.Employee_ID = FT.Employee_ID
												AND FTQ.TestDate = FT.TestDate
												AND COALESCE(FTQ.AltTestTime, FTQ.testtime) = FT.TestTime
												AND FTQ.TableRef IN ('CVISIT')
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_CVisVital' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, NULL	AS QCS_OptionType
		, NULL	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_CVisVital FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_Document' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, NULL	AS QCS_OptionType
		, NULL	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_Document FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_Farnsworth' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, NULL	AS QCS_OptionType
		, NULL	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_Farnsworth FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_Hearing' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.Test_Date + FT.Test_Time AS TestDateTime
		, FT.Exception
		, NULL	AS QCS_OptionType
		, NULL	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_Hearing FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_QCS_Inbound' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, FT.OptionType AS QCS_OptionType
		, FT.OptionId	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_QCS_Inbound FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_Qualfit' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, FTQ.OptionType AS QCS_OptionType
		, FTQ.OptionId	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_Qualfit FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
	LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FTQ ON FTQ.ImportId = FT.ImportId
												AND FTQ.Employee_ID = FT.Employee_ID
												AND FTQ.TestDate = FT.TestDate
												AND COALESCE(FTQ.AltTestTime, FTQ.testtime) = FT.TestTime
												AND FTQ.TableRef IN ('QLFT','QNFT','RESPFIT')
	LEFT OUTER JOIN dbo.RESPFIT PrdT on PrdT.EMPLOYEE_ID = FP.xid 
								AND PrdT.START_DATE = FT.TestDate
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_RespFit' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate AS TestDateTime
		, FT.Exception
		, FTQ.OptionType AS QCS_OptionType
		, FTQ.OptionId	AS QCS_OptionId
		, NULL AS AppVersion
		, NULL AS SchemaVersion
FROM dbo.EXM_FDI_RespFit FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
	LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FTQ ON FTQ.ImportId = FT.ImportId
												AND FTQ.Employee_ID = FT.Employee_ID
												AND FTQ.TestDate = FT.TestDate
												AND FTQ.TableRef IN ('RESPFIT')
	LEFT OUTER JOIN dbo.RESPFIT PrdT on PrdT.EMPLOYEE_ID = FP.xid 
								AND PrdT.START_DATE = FT.TestDate
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_Spiro' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, FTQ.OptionType AS QCS_OptionType
		, FTQ.OptionId	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_Spiro FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
	LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FTQ ON FTQ.ImportId = FT.ImportId
												AND FTQ.Employee_ID = FT.Employee_ID
												AND FTQ.TestDate = FT.TestDate
												AND COALESCE(FTQ.AltTestTime, FTQ.testtime) = FT.TestTime
												AND FTQ.TableRef IN ('SPIROMETRY')
	LEFT OUTER JOIN dbo.SPIROMETRY PrdT ON PrdT.EMPLOYEE_ID = FP.XID 
										AND PrdT.TEST_DATE = FT.TestDate
										AND PrdT.TEST_TIME = FT.TestTime
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_VisionKeystone' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, FTQ.OptionType AS QCS_OptionType
		, FTQ.OptionId	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_VisionKeystone FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
	LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FTQ ON FTQ.ImportId = FT.ImportId
												AND FTQ.Employee_ID = FT.Employee_ID
												AND FTQ.TestDate = FT.TestDate
												AND COALESCE(FTQ.AltTestTime, FTQ.testtime) = FT.TestTime
												AND FTQ.TableRef IN ('VISION')
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

UNION ALL
SELECT	'FDI_VisionTitmus' AS TableName
		, FI.ImportId
		, FT.ImportStatus
		, FI.Tech
		, FI.TestingDevice
		, FI.Org2_ID
		, FP.XID
		, FT.Employee_ID
		, FP.Last_Name + ',' + FP.First_Name AS LNF_Name
		, FT.TestDate + FT.TestTime AS TestDateTime
		, FT.Exception
		, FTQ.OptionType AS QCS_OptionType
		, FTQ.OptionId	AS QCS_OptionId
		, FT.AppVersion
		, FT.SchemaVersion
FROM dbo.EXM_FDI_VisionTitmus FT 
	JOIN dbo.EXM_FDI_Import FI ON FI.ImportId = FT.ImportId 
	JOIN dbo.EXM_FDI_Personnel FP ON FP.ImportId = FT.ImportId
									AND FP.Employee_ID = FT.Employee_ID
	LEFT OUTER JOIN dbo.EXM_FDI_QCS_Inbound FTQ ON FTQ.ImportId = FT.ImportId
												AND FTQ.Employee_ID = FT.Employee_ID
												AND FTQ.TestDate = FT.TestDate
												AND COALESCE(FTQ.AltTestTime, FTQ.testtime) = FT.TestTime
												AND FTQ.TableRef IN ('VISION')
WHERE COALESCE(FT.ImportStatus, '') NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
) X
WHERE X.ImportId = @ImportID
	AND X.TableName = @TableName
*/