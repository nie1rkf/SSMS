/*
--===========================================================================================================================
-- AU0010_NotificationGraph subscription saving graphs under "\\mercator\CDF\OutGoing\UnionPacific\Acuity" folder
--===========================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 47

SELECT	DISTINCT S.ORG2_id		AS ORG2_ID
		, S.Employee_ID
		, B.WO_No
		, S.Record_Date AS TEST_DATE
		, S.Record_Time AS TEST_TIME
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, 'eng'		AS PARM_LANGUAGE
		, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Audio Notification Graph' AS FileName
		, D.[Path]	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport' AS UserName
		, 'R638Drs3aQ'		AS Password
FROM dbo.EXMCDF_START_STATUS S
	INNER JOIN dbo.EXMCDF_Control CDF 
			INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
		ON CDF.ID = S.CDF_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
	INNER JOIN dbo.HEARING H ON H.Employee_ID = S.Employee_ID
							AND H.Test_Date = S.Record_Date
							AND H.Test_Time = S.Record_Time
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.Batch_ID
	LEFT OUTER JOIN dbo.HEARATTCH HA ON HA.EMPLOYEE_ID = S.Employee_ID
								AND HA.TEST_DATE = S.Record_Date
								AND HA.TEST_TIME = S.Record_Time
								AND HA.DESCRIPTION IN ('Salux Signed Audio Notification', 'Audio Notification Graph')
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.isTerminal = 0
		AND S.Record_Date >= S.Start_Date
		AND B.WO_No IS NOT NULL
		--AND HA.EMPLOYEE_ID IS NULL
*/
/*
--===========================================================================================================================
-- Query HearAttach Unsigned Notification Graphs
--===========================================================================================================================
DECLARE @ControlID INT
DECLARE @RecordTypeID  INT
DECLARE @ZebiDestinationFolder VARCHAR(128)

SET @ControlID = 40
SET @RecordTypeID = 47
SET @ZebiDestinationFolder = '\\zebi\clients\100500_Union_Pacific\Attachments\Acuity'

SELECT	EMPLOYEE_ID
		, TEST_DATE
		, TEST_TIME
		, CASE	WHEN HEARATTCH_Exist IS NOT NULL
				THEN MAX_PAGE_ID
				ELSE COALESCE(MAX_PAGE_ID, 0) + 1 END AS PAGE_ID
		, CASE	WHEN HEARATTCH_Exist IS NOT NULL
				THEN HEARATTCH_Exist
				ELSE MercatorPath + '\' + PDF_FileName END AS MERCATOR_FileSource
		, ZebiPath AS ZEBI_FolderDestination
		, ZebiPath + '\' + PDF_FileName AS ZebiDestinationFolderFile
		, HEARATTCH_Exist
FROM
(
	SELECT	DISTINCT S.EMPLOYEE_ID AS EMPLOYEE_ID
			, S.Record_Date AS TEST_DATE
			, S.Record_Time AS TEST_TIME
			, MAX_PAGE_ID
			, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Audio Notification.pdf' AS PDF_FileName
			, @ZebiDestinationFolder AS ZebiPath
			, D.Path AS MercatorPath
			, HA.FILE_SOURCE AS HEARATTCH_Exist
			, B.WO_No
	FROM dbo.EXMCDF_START_STATUS S
		INNER JOIN dbo.EXMCDF_Control CDF 
				INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
			ON CDF.ID = S.CDF_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
		INNER JOIN dbo.HEARING H ON H.Employee_ID = S.Employee_ID
								AND H.Test_Date = S.Record_Date
								AND H.Test_Time = S.Record_Time
		INNER JOIN dbo.BATCH B ON B.BATCH_ID = H.Batch_ID
		LEFT OUTER JOIN
			(
				SELECT	EMPLOYEE_ID
						, TEST_DATE
						, TEST_TIME
						, FILE_SOURCE
						, MAX(PAGE_ID) AS MAX_PAGE_ID
				FROM dbo.HEARATTCH
				GROUP BY EMPLOYEE_ID
						, TEST_DATE
						, TEST_TIME
						, FILE_SOURCE
			) HA ON HA.EMPLOYEE_ID = S.Employee_ID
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
	--	AND HA.EMPLOYEE_ID IS NOT NULL -- Signed Notification Graphs
		AND HA.EMPLOYEE_ID IS NULL -- Unsigned Notification Graphs
		AND B.WO_No IS NOT NULL
) X
*/
/*
--===========================================================================================================================
--Insert HearAttach Audio Notification Graph Values
--===========================================================================================================================
DECLARE @EMPLOYEE_ID VARCHAR(25)
DECLARE @TEST_DATE	DATETIME
DECLARE @TEST_TIME	DATETIME
DECLARE @PAGE_ID	INT
DECLARE @ZebiDestinationFolderFile	VARCHAR(250)

SET @EMPLOYEE_ID = ?
SET @TEST_DATE = ?
SET @TEST_TIME = ?
SET @PAGE_ID = ?
SET @ZebiDestinationFolderFile = ?

DECLARE @TRIGGERMUTE VARBINARY(64)
SET @TRIGGERMUTE = (SELECT code 
			FROM dbo.EXM_TriggerControl
			WHERE UserName = 'TPA\RFRAIN'
				AND AffectedTriggerType = 'CDF'
				AND Expires > GETDATE())

SET CONTEXT_INFO @TRIGGERMUTE

INSERT INTO dbo.HEARATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION)
VALUES(@EMPLOYEE_ID, CONVERT(DATE, @TEST_DATE), CONVERT(TIME, @TEST_TIME), @PAGE_ID, SYSTEM_USER, GETDATE(), @ZebiDestinationFolderFile, 'Audio Notification Graph')
*/
/*
--===========================================================================================================================
-- AU0050_AudiologistReview subscription saving Audio Review under "\\mercator\CDF\OutGoing\UnionPacific\Acuity" folder
--===========================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 47


SELECT	DISTINCT S.ORG2_id		AS ORG2_ID
		, S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, 'eng'		AS PARM_LANGUAGE
		, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME	+ '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Audiology Review' AS FileName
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
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
	INNER JOIN dbo.EXM_MedicalReviewIssues MR 
			INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Review_Issue_ID = MR.Issue_ID
														AND MRF.EMPLOYEE_ID = MR.EMPLOYEE_ID 
														AND MRF.TEST_DATE = MR.TEST_DATE 
														AND MRF.TEST_TIME = MR.TEST_TIME
														AND MRF.Review_Action = 2 
														AND MRF.Review_Status = 2
		ON MR.EMPLOYEE_ID = H.EMPLOYEE_ID 
			AND MR.TEST_DATE = H.TEST_DATE 
			AND MR.TEST_TIME = H.TEST_TIME
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.isTerminal = 0
		AND S.Record_Date >= S.Start_Date
		AND B.WO_No IS NOT NULL

--exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='AA352963-5C6B-43D1-B82E-4F7A80F0231E'
*/
/*
--===========================================================================================================================
-- Query HearAttach Audiology Review Reports
--===========================================================================================================================
DECLARE @ControlID INT
DECLARE @RecordTypeID  INT
DECLARE @ZebiDestinationFolder VARCHAR(128)

SET @ControlID = 40
SET @RecordTypeID = 47
SET @ZebiDestinationFolder = '\\zebi\clients\100500_Union_Pacific\Attachments\Acuity'

SELECT EMPLOYEE_ID
	  , TEST_DATE
	  , TEST_TIME
	  , COALESCE(MAX_PAGE_ID, 0) + 1 AS PAGE_ID
	  , MercatorPath + '\' + PDF_FileName AS MERCATOR_FileSource
	  , ZebiPath AS ZEBI_FolderDestination
	  , ZebiPath + '\' + PDF_FileName AS ZebiDestinationFolderFile
FROM
(
	SELECT DISTINCT S.EMPLOYEE_ID AS EMPLOYEE_ID
		, S.Record_Date AS TEST_DATE
		, S.Record_Time AS TEST_TIME
		, MAX_PAGE_ID
		, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Audiology Review.pdf' AS PDF_FileName
		, @ZebiDestinationFolder AS ZebiPath
		, D.Path AS MercatorPath
	FROM dbo.EXMCDF_START_STATUS S
		INNER JOIN dbo.EXMCDF_Control CDF 
				INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
			ON CDF.ID = S.CDF_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
		INNER JOIN dbo.EXM_MedicalReviewIssues MR 
				INNER JOIN dbo.EXM_MedicalReviewFindings MRF ON MRF.Review_Issue_ID = MR.Issue_ID
															AND MRF.EMPLOYEE_ID = MR.EMPLOYEE_ID 
															AND MRF.TEST_DATE = MR.TEST_DATE 
															AND MRF.TEST_TIME = MR.TEST_TIME
															AND MRF.Review_Action = 2 
															AND MRF.Review_Status = 2
			ON MR.EMPLOYEE_ID = S.EMPLOYEE_ID 
				AND MR.TEST_DATE = S.Record_Date 
				AND MR.TEST_TIME = S.Record_Time
		LEFT OUTER JOIN
			(
				SELECT	EMPLOYEE_ID
						, TEST_DATE
						, TEST_TIME
						, MAX(PAGE_ID) AS MAX_PAGE_ID
				FROM dbo.HEARATTCH
				GROUP BY EMPLOYEE_ID
						, TEST_DATE
						, TEST_TIME
			) HA ON HA.EMPLOYEE_ID = S.Employee_ID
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
) X
*/
/*
--===========================================================================================================================
--Insert HearAttach Audiology Review Values
--===========================================================================================================================
DECLARE @EMPLOYEE_ID VARCHAR(25)
DECLARE @TEST_DATE	DATETIME
DECLARE @TEST_TIME	DATETIME
DECLARE @PAGE_ID	INT
DECLARE @ZebiDestinationFolderFile	VARCHAR(250)

SET @EMPLOYEE_ID = ?
SET @TEST_DATE = ?
SET @TEST_TIME = ?
SET @PAGE_ID = ?
SET @ZebiDestinationFolderFile = ?

DECLARE @TRIGGERMUTE VARBINARY(64)
SET @TRIGGERMUTE = (SELECT code 
			FROM dbo.EXM_TriggerControl
			WHERE UserName = 'TPA\RFRAIN'
				AND AffectedTriggerType = 'CDF'
				AND Expires > GETDATE())

SET CONTEXT_INFO @TRIGGERMUTE

INSERT INTO dbo.HEARATTCH (EMPLOYEE_ID, TEST_DATE, TEST_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION)
VALUES(@EMPLOYEE_ID, CONVERT(DATE, @TEST_DATE), CONVERT(TIME, @TEST_TIME), @PAGE_ID, SYSTEM_USER, GETDATE(), @ZebiDestinationFolderFile, 'Audiology Review')
*/
/*
--===========================================================================================================================
-- RF2025P_RespFitCard subscription saving RespFit Cards under "\\mercator\CDF\OutGoing\UnionPacific\Acuity" folder
--===========================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 95

SELECT	S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_RespFit Test Card' AS FileName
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
							AND R.START_TIME = S.Record_Time
	INNER JOIN dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID
	INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.Record_Date >= S.Start_Date

--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='CE792EF0-DC46-49B1-9579-EE54F15F7F39'
*/
/*
--===========================================================================================================================
-- Query RESPFITATTCH for RespFit Test Card Reports
--===========================================================================================================================
DECLARE @ControlID INT
DECLARE @RecordTypeID  INT
DECLARE @ZebiDestinationFolder VARCHAR(128)

SET @ControlID = 40
SET @RecordTypeID = 95
SET @ZebiDestinationFolder = '\\zebi\clients\100500_Union_Pacific\Attachments\Acuity'

SELECT EMPLOYEE_ID
	  , TEST_DATE
	  , TEST_TIME
	  , COALESCE(MAX_PAGE_ID, 0) + 1 AS PAGE_ID
	  , MercatorPath + '\' + PDF_FileName AS MERCATOR_FileSource
	  , ZebiPath AS ZEBI_FolderDestination
	  , ZebiPath + '\' + PDF_FileName AS ZebiDestinationFolderFile
FROM
(
	SELECT DISTINCT S.EMPLOYEE_ID AS EMPLOYEE_ID
		, S.Record_Date AS TEST_DATE
		, S.Record_Time AS TEST_TIME
		, MAX_PAGE_ID
		, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_RespFit Test Card.pdf' AS PDF_FileName
		, @ZebiDestinationFolder AS ZebiPath
		, D.Path AS MercatorPath
	FROM dbo.EXMCDF_START_STATUS S
		INNER JOIN dbo.EXMCDF_Control CDF 
				INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
			ON CDF.ID = S.CDF_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
		LEFT OUTER JOIN
			(
				SELECT	EMPLOYEE_ID
						, START_DATE
						, START_TIME
						, MAX(PAGE_ID) AS MAX_PAGE_ID
				FROM dbo.RESPFITATTCH
				GROUP BY EMPLOYEE_ID
						, START_DATE
						, START_TIME
			) HA ON HA.EMPLOYEE_ID = S.Employee_ID
				AND HA.START_DATE = S.Record_Date
				AND HA.START_TIME = S.Record_Time
	WHERE S.CDF_ID = @ControlID
		AND S.Record_Type_ID = @RecordTypeID
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.isTerminal = 0
		--AND S.Record_Date >= S.Start_Date
		AND HA.EMPLOYEE_ID IS NULL
		--===================================================
		and S.Employee_ID in ('1872730', '1895867', '1901175', '1929300')
		and S.Record_Date = '1/30/2014'
) X

select * FROM dbo.RESPFITATTCH where Employee_ID in ('1872730', '1895867', '1901175', '1929300')
*/
/*
--===========================================================================================================================
--Insert RESPFITATTCH RespFit Test Card Values
--===========================================================================================================================
DECLARE @EMPLOYEE_ID VARCHAR(25)
DECLARE @TEST_DATE DATETIME
DECLARE @TEST_TIME DATETIME
DECLARE @PAGE_ID INT
DECLARE @ZebiDestinationFolderFile VARCHAR(250)

SET @EMPLOYEE_ID = ?
SET @TEST_DATE = ?
SET @TEST_TIME = ?
SET @PAGE_ID = ?
SET @ZebiDestinationFolderFile = ?

DECLARE @TRIGGERMUTE VARBINARY(64)
SET @TRIGGERMUTE = (SELECT code 
   FROM dbo.EXM_TriggerControl
   WHERE UserName = 'TPA\RFRAIN'
    AND AffectedTriggerType = 'CDF'
    AND Expires > GETDATE())

SET CONTEXT_INFO @TRIGGERMUTE

INSERT INTO dbo.RESPFITATTCH(EMPLOYEE_ID, START_DATE, START_TIME, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION)
VALUES(@EMPLOYEE_ID, CONVERT(DATE, @TEST_DATE), CONVERT(TIME, @TEST_TIME), @PAGE_ID, SYSTEM_USER, GETDATE(), @ZebiDestinationFolderFile, 'RespFit Test Card')
*/
/*
--===========================================================================================================================
-- MP3200P_ClearanceLetter subscription saving RespFit Cards under "\\mercator\CDF\OutGoing\UnionPacific\Acuity" folder
--===========================================================================================================================
DECLARE @ControlID		INT
DECLARE @RecordTypeID	INT

SET @ControlID		= 40
SET @RecordTypeID	= 177

SELECT	DISTINCT S.Employee_ID
		, B.WO_No
		, S.Record_Date + S.Record_Time AS TEST_DATETIME
		, 'EMPLOYER' AS PARM_USAGE
		, 'eng'		AS PARM_LANGUAGE
		, 1			AS PARM_RUN
		, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Respirator Clearance Determination Letters' AS FileName
		, D.[Path]	AS [Path]
		, 'pdf'		AS RenderFormat
		, 'TPA\svcSSRS-ClientReport'	AS UserName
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
		AND S.isLiveStartRecord = 1
		AND S.isLastStartRecord = 1
		AND S.isDelayExpired = 1
		AND S.isPersDeleted = 0
		AND S.Record_Date >= S.Start_Date

--		exec ReportServer$ALPHA.dbo.AddEvent @EventType='TimedSubscription', @EventData='5DEE5332-C9C8-4A5B-A812-2BF0A8338623'
*/
/*
--===========================================================================================================================
-- Query EXM_ClearanceAttch for Employer Clearance Letters
--===========================================================================================================================
DECLARE @ControlID INT
DECLARE @RecordTypeID  INT
DECLARE @ZebiDestinationFolder VARCHAR(128)

SET @ControlID = 40
SET @RecordTypeID = 177
SET @ZebiDestinationFolder = '\\zebi\clients\100500_Union_Pacific\Attachments\Acuity'

SELECT EMPLOYEE_ID
		, TEST_DATE
		, TEST_TIME
		, COALESCE(MAX_PAGE_ID, 0) + 1 AS PAGE_ID
		, MercatorPath + '\' + PDF_FileName AS MERCATOR_FileSource
		, ZebiPath AS ZEBI_FolderDestination
		, ZebiPath + '\' + PDF_FileName AS ZebiDestinationFolderFile
FROM
(
	SELECT	DISTINCT S.EMPLOYEE_ID AS EMPLOYEE_ID
			, S.Record_Date AS TEST_DATE
			, S.Record_Time AS TEST_TIME
			, HA.Review_Category_ID 
			, MAX_PAGE_ID
			, REPLACE(REPLACE(P.LAST_NAME, ' ', ''), '.', '') + '_' + P.FIRST_NAME + '_' + COALESCE(P.SECOND_ID, P.EMPLOYEE_ID) + '_' + FORMAT(S.Record_Date + S.Record_Time, 'yyyyMMdd' + '_' + 'HHmmss') + '_Respirator Clearance Determination Letters.pdf' AS PDF_FileName
			, @ZebiDestinationFolder AS ZebiPath
			, D.Path AS MercatorPath
	FROM dbo.EXMCDF_START_STATUS S
		INNER JOIN dbo.EXMCDF_Control CDF 
				INNER JOIN dbo.EXMCDF_Destination D ON D.ID = CDF.Destination_ID
			ON CDF.ID = S.CDF_ID
		INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = S.Employee_ID
		LEFT OUTER JOIN
			(
				SELECT	EMPLOYEE_ID
						, TEST_DATE
						, TEST_TIME
						, Review_Category_ID
						, MAX(PAGE_ID) AS MAX_PAGE_ID
				FROM dbo.EXM_ClearanceAttch
				GROUP BY EMPLOYEE_ID
						, TEST_DATE
						, TEST_TIME
						, Review_Category_ID
			) HA ON HA.EMPLOYEE_ID = S.Employee_ID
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
	AND HA.EMPLOYEE_ID IS NULL
) X
*/
/*
--===========================================================================================================================
--Insert EXM_ClearanceAttch Employer Clearance Letters
--===========================================================================================================================

DECLARE @EMPLOYEE_ID VARCHAR(25)
DECLARE @TEST_DATE DATETIME
DECLARE @TEST_TIME DATETIME
DECLARE @PAGE_ID INT
DECLARE @ZebiDestinationFolderFile VARCHAR(250)

SET @EMPLOYEE_ID = ?
SET @TEST_DATE = ?
SET @TEST_TIME = ?
SET @PAGE_ID = ?
SET @ZebiDestinationFolderFile = ?

DECLARE @TRIGGERMUTE VARBINARY(64)
SET @TRIGGERMUTE = (SELECT code 
   FROM dbo.EXM_TriggerControl
   WHERE UserName = 'TPA\RFRAIN'
    AND AffectedTriggerType = 'CDF'
    AND Expires > GETDATE())

SET CONTEXT_INFO @TRIGGERMUTE

INSERT INTO dbo.EXM_ClearanceAttch(EMPLOYEE_ID, TEST_DATE, TEST_TIME, Review_Category_ID, PAGE_ID, MOD_USR_NAME, MOD_DATE_TIME, FILE_SOURCE, DESCRIPTION)
VALUES(@EMPLOYEE_ID, CONVERT(DATE, @TEST_DATE), CONVERT(TIME, @TEST_TIME), 2, @PAGE_ID, SYSTEM_USER, GETDATE(), @ZebiDestinationFolderFile, 'Respirator Clearance Determination')
*/

