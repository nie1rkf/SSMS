/*
--=========================================================================================================================================================================
-- MP3200P_ClearanceLetter Subscription
--=========================================================================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 177

SELECT	S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, 'Employer' AS PARM_USAGE
		, 'eng'		AS PARM_LANGUAGE
		, P.LAST_NAME + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_Respirator Clearance Determination Letters' AS FileName
		, D.[Path]	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
FROM dbo.EXMCDF_START_STATUS S
	INNER JOIN dbo.EXMCDF_Control CDF 
			INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
		ON CDF.ID = S.CDF_ID
	INNER JOIN dbo.EXM_Clearance C ON C.Employee_ID = S.Employee_ID
							AND C.Test_Date = S.Record_Date
							AND C.Test_Time = S.Record_Time
							AND C.Review_Category_ID = 2
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = C.Batch_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		--AND S.isLiveStartRecord = 1
		--AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
*/
/*
--=========================================================================================================================================================================
-- RF2025P_RespFitCard Subscription
--=========================================================================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 95

SELECT	S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, P.LAST_NAME + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_RespFit Test Card' AS FileName
		, D.[Path]	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport'	AS UserName
		, 'R638Drs3aQ'		AS Password
FROM dbo.EXMCDF_START_STATUS S
	INNER JOIN dbo.EXMCDF_Control CDF 
			INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
		ON CDF.ID = S.CDF_ID
	INNER JOIN dbo.RESPFIT R ON R.Employee_ID = S.Employee_ID
							AND R.START_DATE = S.Record_Date
							AND R.START_DATE = S.Record_Time
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
*/
/*
--=========================================================================================================================================================================
-- MP2030P_Single_TestType_CompData Spirometry Subscription
--=========================================================================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 104

SELECT	S.ORG2_id		AS ORG2_ID
		, S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, 'SPIRO' AS PARM_TESTTYPE 
		, P.LAST_NAME + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_Spirometry CompData Results' AS FileName
		, D.[Path]	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
FROM dbo.EXMCDF_START_STATUS S
	INNER JOIN dbo.EXMCDF_Control CDF 
			INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
		ON CDF.ID = S.CDF_ID
	INNER JOIN dbo.SPIROMETRY SP ON SP.Employee_ID = S.Employee_ID
							AND SP.Test_Date = S.Record_Date
							AND SP.Test_Time = S.Record_Time
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = SP.Batch_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
*/
/*
--=========================================================================================================================================================================
-- MP2030P_Single_TestType_CompData Vision Subscription
--=========================================================================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 118

SELECT	S.ORG2_id		AS ORG2_ID
		, S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, 'VISION' AS PARM_TESTTYPE 
		, P.LAST_NAME + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_Vision CompData Results' AS FileName
		, D.[Path]	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
FROM dbo.EXMCDF_START_STATUS S
	INNER JOIN dbo.EXMCDF_Control CDF 
			INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
		ON CDF.ID = S.CDF_ID
	INNER JOIN dbo.VISION V ON V.Employee_ID = S.Employee_ID
							AND V.Test_Date = S.Record_Date
							AND V.Test_Time = S.Record_Time
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = V.Batch_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
*/
/*
--=========================================================================================================================================================================
-- Audio Notifications Graphs - Unsigned - BA8337E8-606B-45A3-BDB3-3792B5C39F0E
--=========================================================================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 47

SELECT	S.ORG2_id		AS ORG2_ID
		, S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, 'eng'		AS PARM_LANGUAGE
		, P.LAST_NAME + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Audio Notification Graph' AS FileName
		, D.[Path]	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
FROM dbo.EXMCDF_START_STATUS S
	INNER JOIN dbo.EXMCDF_Control CDF 
			INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
		ON CDF.ID = S.CDF_ID
	INNER JOIN dbo.HEARING H ON H.Employee_ID = S.Employee_ID
							AND H.Test_Date = S.Record_Date
							AND H.Test_Time = S.Record_Time
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.Batch_ID
	LEFT OUTER JOIN dbo.BATCHATTCH BA ON BA.BATCH_ID = H.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.isTerminal = 0
		AND S.Record_Date >= S.Start_Date
		AND B.WO_No IS NOT NULL
		AND BA.BATCH_ID IS NULL
*/
/*
--=========================================================================================================================================================================
-- Audio Notifications Graphs - Signed
--=========================================================================================================================================================================
DECLARE @ControlID INT
DECLARE @RecordTypeID  INT
SET @ControlID = 40
SET @RecordTypeID = 47

SELECT HA_FileSource
		, MercatorPath + '\' + PDF_FileName AS HA_FileDestination
FROM
(
	SELECT	DISTINCT HA.EMPLOYEE_ID AS XID
			, HA.TEST_DATE + HA.TEST_TIME AS TEST_DATETIME
			, P.LAST_NAME + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(HA.TEST_DATE + HA.TEST_TIME, 'yyyyMMdd' + '_' + 'HHmmss') + '_Salux Signed Audio Notification.pdf' AS PDF_FileName
			, HA.FILE_SOURCE AS HA_FileSource
			, D.Path AS MercatorPath
	FROM dbo.EXMCDF_START_STATUS S
		INNER JOIN dbo.EXMCDF_Control CDF 
				INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
			ON CDF.ID = S.CDF_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
		INNER JOIN dbo.HEARATTCH HA ON HA.EMPLOYEE_ID = S.EMPLOYEE_ID
								AND HA.TEST_DATE = S.Record_Date
								AND HA.TEST_TIME = S.Record_Time
	WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.isTerminal = 0
		AND S.Record_Date >= S.Start_Date
		AND HA.EMPLOYEE_ID IS NOT NULL
) X


DECLARE @Execute_Log_ID INT
DECLARE @ControlID INT
DECLARE @RecordTypeID  INT

SET @Execute_Log_ID = ?
SET @ControlID = ?
SET @RecordTypeID = ?

IF EXISTS (SELECT  * FROM tempdb.dbo.sysobjects O
 WHERE O.xtype IN ('U')  
 AND O.id = object_id(N'tempdb..##tmp_Record_Log'))
DROP TABLE ##tmp_Record_Log;

CREATE TABLE ##tmp_Record_Log 
(
 	Execute_Log_ID INT
 	, Record_id INT
 	, Record_Execute_Status INT
	, PDF_FileName varchar(250)
 	, [FileName] varchar(250)
)

INSERT INTO ##tmp_Record_Log
	SELECT DISTINCT @Execute_Log_ID  AS Execute_Log_ID
		  , S.START_RECORD_ID AS Record_id
		  , 0     AS Record_Execute_Status
		  , P.LAST_NAME + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Salux Signed Audio Notification' AS PDF_FileName
		  , HA.DESCRIPTION AS [FileName]
	FROM dbo.EXMCDF_START_STATUS S
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
		INNER JOIN dbo.HEARATTCH HA ON HA.EMPLOYEE_ID = S.EMPLOYEE_ID
								AND HA.TEST_DATE = S.Record_Date
								AND HA.TEST_TIME = S.Record_Time
	WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.Record_Date >= S.Start_Date
		AND HA.EMPLOYEE_ID IS NOT NULL
*/

/*
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..##tmp_Record_Log'))
DROP TABLE ##tmp_Record_Log;

CREATE TABLE ##tmp_Record_Log 
(
	Execute_Log_ID	INT
	, Record_id	INT
	, Record_Execute_Status	INT
	, PDF_FileName	varchar(250)
	, [FileName]	varchar(250)
)
*/

