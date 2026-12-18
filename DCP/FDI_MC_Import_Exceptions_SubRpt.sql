/*
DECLARE @ImportID	VARCHAR(256)
DECLARE @TableName	VARCHAR(128)
SET @ImportID	= '8876FAF7-161C-4C31-A793-1B7245C78AD9'
SET @TableName	= 'FDI_Qualfit'
*/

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
WHERE COALESCE(FP.ImportStatus, 0) NOT IN ('CREATED', 'FOUND', 'PROCESSED', 'VERIFIED')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
			AND FI.OriginalImportDate >= '20160601'
			AND FI.ImportType = 'MobileCapture' 
			AND FI.ImportStatus = 'PROCESSED'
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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
AND (FTQ.Employee_ID IS NULL OR PrdT.employee_id IS NULL)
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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')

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
WHERE COALESCE(FT.ImportStatus, 0) NOT IN ('PROCESSED', 'DUPLICATE', 'DELETE')
) X
WHERE X.ImportId = @ImportID
	AND X.TableName = @TableName