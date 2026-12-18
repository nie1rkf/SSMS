	DECLARE	@VAR_CurrentUser	VARCHAR(25)	-- Default MOD_USER_NAME
	DECLARE	@VAR_ORG2_ID		VARCHAR(12)	-- Default ORG2_ID
	DECLARE	@VAR_ORG9_ID		VARCHAR(12)	-- Default ORG2_ID
	DECLARE @Date_DefaultTime	DATETIME
	DECLARE @VAR_ServiceStart	DATETIME	-- Service Start Date
	DECLARE @VAR_ServiceEnd		DATETIME	-- Service Stop Date
	DECLARE @VAR_ServiceType	VARCHAR(20)	-- Service Type
	DECLARE @VAR_WO_No			VARCHAR(20)	-- Work Order
	DECLARE @VAR_BATCH_ID		VARCHAR(20)	-- BATCH_ID

	SET @VAR_CurrentUser	= SYSTEM_USER	
	SET @Date_DefaultTime	= '1900-01-01 03:00:00.000'
	SET @VAR_ServiceStart	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceEnd		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'DATASVCS'

	DECLARE @ToolkitRulesRunAdministrator	VARCHAR(100)
	SET @ToolkitRulesRunAdministrator = 'AUdioBusinessRuleRunner'

	IF OBJECT_ID('tempdb..#TMP_Batch_Creation') IS NOT NULL
		DROP TABLE #TMP_Batch_Creation

	CREATE TABLE #TMP_Batch_Creation
	(
		ID								INT IDENTITY(1,1) NOT NULL
		, WO_No							VARCHAR(20) NOT NULL
		, FirstTestDate					DATETIME NULL
		, LastTestDate					DATETIME NULL
		, BATCH_ID						VARCHAR(20) NULL
		, Hearing_Total_Participants	INT NULL
		, Hearing_Tests_Expected		INT NULL
		, Hearing_Tests_Imported		INT NULL
	)

	--=======================================================================================================================================================
	-- Status Codes
	-- 0		= Processed successfully
	-- 2		= Any Date is that IS NULL
	-- 4		= Duplicate tests in the Feed Table with the same thresholds from the PREVIOUS LOG_ID
	-- 8		= Duplicate tests in the Feed Table with the same thresholds and LOG_ID
	-- 16		= Duplicate record in HEARING Table with the same thresholds, test times and test types
	-- 32		= Duplicate record in HEARING Table with different thresholds
	-- 64		= Duplicate record in HEARING Table with different Test Time
	-- 128		= Check for new HEARING records to be added into Hydra
	-- 256		= No ORG9_ID
	-- 512		= New Employee added to Personnel Table
	-- 1024		= Employee could not be matched - Re-process
	-- 2048		= Employee already processed.  Do not Re-process
	-- >= 16384	= Do not reuse - records manually set
	--=======================================================================================================================================================

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	[EMPLOYEE_ID]			VARCHAR(25)
	, [SECOND_ID]			VARCHAR(25)
	, [LAST_NAME]		VARCHAR(30)
	, [FIRST_NAME]		VARCHAR(30)
	, [ORG2_ID]			VARCHAR(12)
	, [ORG9_ID]			VARCHAR(12)
	, [BIRTH_DATE]		DATETIME
	, [TEST_DATE]		DATETIME
	, [TEST_TIME]		DATETIME
	, [TEST_TYPE]		VARCHAR(10)
	, [LEFT_500HZ]		INT
	, [LEFT_1KHZ]		INT
	, [LEFT_2KHZ]		INT
	, [LEFT_3KHZ]		INT
	, [LEFT_4KHZ]		INT
	, [LEFT_6KHZ]		INT
	, [LEFT_8KHZ]		INT
	, [RIGHT_500HZ]		INT
	, [RIGHT_1KHZ]		INT
	, [RIGHT_2KHZ]		INT
	, [RIGHT_3KHZ]		INT
	, [RIGHT_4KHZ]		INT
	, [RIGHT_6KHZ]		INT
	, [RIGHT_8KHZ]		INT
	, [RIGHT_1KHZRT]	INT
	, [LEFT_OSCOPE]		VARCHAR(8)
	, [RIGHT_OSCOPE]	VARCHAR(8)
	, [NOISE_EXPOSURE]	DEC(5,1)
	, [Make]			VARCHAR(200)
	, [Model]			VARCHAR(200)
	, [Serial_Number]	VARCHAR(200)
	, [Calibration_Date]DATETIME
	, [L10db_Age]		VARCHAR(5)
	, [L10db_Non]		VARCHAR(5)
	, [R10db_Age]		VARCHAR(5)
	, [R10db_Non]		VARCHAR(5)
	, [BATCH_ID]		VARCHAR(20)
	, ProcessedDate		DATETIME
	, ProcessedStatus	INT
)

INSERT INTO #TBL_TEMP ([EMPLOYEE_ID], [SECOND_ID], [LAST_NAME], [FIRST_NAME], [ORG2_ID], [ORG9_ID], [BIRTH_DATE], [TEST_DATE], [TEST_TIME], [TEST_TYPE]
					, [LEFT_500HZ], [LEFT_1KHZ], [LEFT_2KHZ], [LEFT_3KHZ], [LEFT_4KHZ], [LEFT_6KHZ], [LEFT_8KHZ]
					, [RIGHT_500HZ], [RIGHT_1KHZ], [RIGHT_2KHZ], [RIGHT_3KHZ], [RIGHT_4KHZ], [RIGHT_6KHZ], [RIGHT_8KHZ], [RIGHT_1KHZRT]
					, [LEFT_OSCOPE], [RIGHT_OSCOPE], [NOISE_EXPOSURE], [Make], [Model], [Serial_Number], [Calibration_Date], [L10db_Age], [L10db_Non], [R10db_Age], [R10db_Non])
VALUES
 ('24338262', 'BETALVAll2002', 'BETANCOURT', 'ALVARO', '166446', '338175', '02/20/1973', '08/26/2025', '13:34', 'A', 15, 15, 25, 65, 60, 55, 55, 30, 30, 25, 50, 40, 30, 40, 30, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338258', 'BIRANTAll1403', 'BIRDOW', 'ANTHONY', '166446', '338175', '03/14/1965', '08/26/2025', '14:16', 'A', 30, 25, 25, 20, 20, 10, 20, 15, 20, 15, 15, 15, 20, 20, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338261', 'BOOPERAll0805', 'BOOKMAN JR', 'PERVIS', '166446', '338175', '05/08/1956', '08/26/2025', '13:36', 'A', 15, 15, 10, 15, 15, 15, 25, 15, 10, 0, 20, 25, 15, 15, 10, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338260', 'BRIJAYAll2803', 'BRITTON', 'JAY', '166446', '338175', '03/28/1973', '08/26/2025', '14:12', 'A', 20, 20, 0, 15, 35, 5, 25, 20, 20, 5, 15, 20, 15, 20, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338263', 'BURMICAll1609', 'BURNETT', 'MICHAEL', '166446', '338175', '09/16/1951', '08/26/2025', '13:34', 'A', 20, 20, 10, 55, 55, 40, 45, 20, 20, 15, 30, 45, 25, 50, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338279', 'CASARTAll1008', 'CASTILLO', 'ARTURO', '166446', '338175', '08/10/1967', '08/26/2025', '11:47', 'A', 30, 20, 15, 15, 15, 15, 25, 25, 20, 15, 15, 20, 25, 30, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338269', 'COLMICAll1307', 'COLBERT', 'MICHELLE', '166446', '338175', '07/13/1971', '08/26/2025', '13:06', 'A', 15, 5, 10, 20, 30, 35, 30, 10, 10, 5, 15, 15, 25, 30, 10, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338259', 'COLROBAll2106', 'COLE', 'ROBERT', '166446', '338175', '06/21/1984', '08/26/2025', '14:12', 'A', 15, 10, 10, 15, 25, 20, 25, 10, 20, 15, 15, 20, 20, 25, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338256', 'DARCORAll0603', 'DARDEN', 'COREY', '166446', '338175', '03/06/2002', '08/26/2025', '14:33', 'A', 15, 15, 20, 20, 25, 15, 15, 20, 20, 20, 20, 15, 10, 15, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338286', 'DAVPHIAll0805', 'DAVIS', 'PHILLIP', '166446', '338175', '05/08/1989', '08/26/2025', '10:55', 'A', 15, 15, 10, 15, 15, 10, 5, 15, 15, 5, 15, 10, 0, 15, 15, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338275', 'DUQJASAll2503', 'DUQUE', 'JASON', '166446', '338175', '03/25/1983', '08/26/2025', '12:15', 'A', 25, 20, 20, 20, 15, 10, 25, 20, 20, 15, 20, 20, 10, 25, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338285', '', 'Franklin', 'Gerald', '166446', '338175', '03/07/1992', '08/26/2025', '11:01', 'A', 20, 20, 20, 10, 20, 15, 5, 20, 15, 10, 10, 10, 15, 5, 15, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338272', 'GARDANAll1806', 'GARCIA III', 'DANIEL', '166446', '338175', '06/18/1993', '08/26/2025', '12:34', 'A', 20, 15, 10, 25, 25, 25, 30, 10, 15, 20, 30, 30, 25, 20, 15, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338280', 'GONERIAll2105', 'GONZALEZ', 'ERIC', '166446', '338175', '05/21/2003', '08/26/2025', '11:37', 'A', 20, 15, 20, 30, 35, 30, 35, 15, 20, 15, 30, 25, 20, 25, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '607039', '01/30/2025', 'F', 'F', 'F', 'F')
, ('24338277', 'GONJUAAll2806', 'GONZALEZ', 'JUAN', '166446', '338175', '06/28/2004', '08/26/2025', '12:11', 'A', 25, 25, 20, 30, 30, 30, 35, 25, 30, 20, 30, 35, 35, 30, 30, 'U', 'U', 999, 'PureTest', 'MicW i437L', '607039', '01/30/2025', 'F', 'F', 'F', 'F')
, ('24338255', 'HERFRAAll1607', 'HERRERA JR', 'FRANCISCO', '166446', '338175', '07/16/1981', '08/26/2025', '14:34', 'A', 20, 5, 10, 55, 50, 10, 15, 15, 30, 5, 30, 25, 10, 15, 30, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338282', 'KASRICAll0702', 'KASSAHN', 'RICKY', '166446', '338175', '02/07/1966', '08/26/2025', '11:22', 'A', 10, 20, 50, 90, 90, 90, 90, 15, 20, 30, 45, 45, 45, 50, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338278', 'LACANTAll3112', 'LACY', 'ANTHONY', '166446', '338175', '12/31/1972', '08/26/2025', '11:56', 'A', 0, 10, 25, 20, 15, 15, 5, 10, 10, 15, 20, 30, 25, 25, 10, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338271', 'LAYJONAll2606', 'LAYNE', 'JONATHAN', '166446', '338175', '06/26/1968', '08/26/2025', '12:35', 'A', 25, 15, 35, 70, 70, 70, 75, 20, 20, 25, 45, 65, 65, 75, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338276', 'LOYCHAAll1301', 'LOYD', 'CHARLES', '166446', '338175', '01/13/1967', '08/26/2025', '12:14', 'A', 20, 15, 15, 35, 35, 30, 30, 15, 15, 10, 25, 25, 20, 35, 15, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338274', 'MARBRIAll2501', 'MARSHALL', 'BRIAN', '166446', '338175', '01/25/1972', '08/26/2025', '12:22', 'A', 20, 20, 30, 65, 60, 55, 55, 20, 20, 25, 60, 70, 55, 75, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338253', 'MEATONAll0203', 'MEARS', 'TONY', '166446', '338175', '03/02/1963', '08/26/2025', '15:03', 'A', 15, 15, 20, 45, 50, 55, 55, 20, 10, 15, 25, 30, 20, 25, 10, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338273', 'MORCRAAll1607', 'MORTENSEN', 'CRAIG', '166446', '338175', '07/16/1991', '08/26/2025', '12:32', 'A', 10, 10, 5, 10, 10, 15, 15, 10, 5, 0, 5, 10, 10, 20, 5, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338267', 'NGUTUAAll2402', 'NGUYEN', 'TUAN', '166446', '338175', '02/24/1984', '08/26/2025', '13:15', 'A', 30, 30, 45, 60, 60, 50, 70, 15, 25, 30, 30, 30, 35, 55, 25, 'U', 'U', 999, 'PureTest', 'MicW i437L', '607039', '01/30/2025', 'F', 'F', 'F', 'F')
, ('24338270', 'OLMOMAAll2707', 'OLMOS', 'OMAR', '166446', '338175', '07/27/1982', '08/26/2025', '12:38', 'A', 15, 15, 15, 35, 25, 40, 40, 15, 15, 10, 25, 25, 15, 20, 15, 'U', 'U', 999, 'PureTest', 'MicW i437L', '607039', '01/30/2025', 'F', 'F', 'F', 'F')
, ('24338268', 'PERSOFAll1909', 'PEREZ', 'SOFIA', '166446', '338175', '09/19/1969', '08/26/2025', '13:08', 'A', 25, 15, 15, 20, 20, 25, 30, 20, 20, 15, 25, 20, 5, 25, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338266', 'RAMJOAAll1401', 'RAMIREZ', 'JOAHNA', '166446', '338175', '01/14/1973', '08/26/2025', '13:15', 'A', 30, 25, 35, 50, 50, 50, 55, 25, 25, 30, 55, 45, 50, 45, 25, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')
, ('24338281', 'RODPAUAll1409', 'RODRIGUEZ', 'PAUL', '166446', '338175', '09/14/1966', '08/26/2025', '11:36', 'A', 5, 20, 35, 55, 55, 55, 70, 15, 25, 45, 60, 55, 60, 60, 25, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338254', 'SENTOMAll0403', 'SENGALOUNE', 'TOM', '166446', '338175', '03/04/1971', '08/26/2025', '14:37', 'A', 25, 20, 10, 25, 40, 25, 50, 20, 10, 10, 15, 25, 20, 25, 10, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338265', 'SOTADEAll0506', 'SOTO', 'ADELA', '166446', '338175', '06/05/1956', '08/26/2025', '13:20', 'A', 30, 30, 10, 35, 40, 30, 45, 70, 75, 70, 90, 90, 85, 85, 75, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626973', '05/12/2025', 'F', 'F', 'F', 'F')
, ('24338264', 'TOTJAMAll2012', 'TOTTRESS II', 'JAMES', '166446', '338175', '12/20/1976', '08/26/2025', '13:29', 'A', 20, 20, 15, 35, 25, 20, 30, 15, 15, 15, 20, 15, 5, 15, 15, 'U', 'U', 999, 'PureTest', 'MicW i437L', '607039', '01/30/2025', 'F', 'F', 'F', 'F')
, ('24338284', 'UMOXAVAll0112', 'UMOJA', 'XAVIER', '166446', '338175', '12/01/1992', '08/26/2025', '11:12', 'A', 20, 15, 20, 25, 25, 20, 15, 20, 25, 20, 30, 15, 15, 10, 25, 'U', 'U', 999, 'PureTest', 'MicW i437L', '607039', '01/30/2025', 'F', 'F', 'F', 'F')
, ('24338257', 'VANWILAll0207', 'VAN DEVENDER', 'WILLIAM', '166446', '338175', '07/02/1965', '08/26/2025', '14:30', 'A', 25, 35, 45, 50, 60, 50, 50, 25, 20, 35, 50, 60, 60, 55, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '607039', '01/30/2025', 'F', 'F', 'F', 'F')
, ('24338287', 'WILCARAll2104', 'WILSON', 'CARNEIL', '166446', '338175', '04/21/1994', '08/26/2025', '10:53', 'A', 25, 20, 20, 20, 20, 15, 20, 25, 20, 15, 15, 10, 0, 10, 20, 'U', 'U', 999, 'PureTest', 'MicW i437L', '627128', '05/29/2025', 'F', 'F', 'F', 'F')
, ('24338283', 'ZUNMARAll2403', 'ZUNIGA', 'MARIA', '166446', '338175', '03/24/1980', '08/26/2025', '11:16', 'A', 15, 10, 15, 25, 5, 20, 10, 15, 10, 15, 15, 5, 10, 20, 10, 'U', 'U', 999, 'PureTest', 'MicW i437L', '626816', '05/15/2025', 'F', 'F', 'F', 'F')

--	SELECT * FROM #TBL_TEMP

	--=======================================================================================================================================================
	-- 8 = Check for Duplicate tests in the Feed Table with the same thresholds, error is dup exists
	PRINT 'Start 8 = Check for Duplicate tests in the Feed Table with the same thresholds, error is dup exists ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, ProcessedStatus = COALESCE(ProcessedStatus, 0) + 8
	FROM #TBL_TEMP T
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID, TEST_TYPE, TEST_DATE, TEST_TIME
						, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
						, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ
				FROM #TBL_TEMP
				GROUP BY EMPLOYEE_ID, TEST_TYPE, TEST_DATE, TEST_TIME
						, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
						, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ
				HAVING COUNT(EMPLOYEE_ID) > 1
			) G ON G.EMPLOYEE_ID = T.EMPLOYEE_ID
				AND G.TEST_DATE = T.TEST_DATE
				AND G.TEST_TIME = T.TEST_TIME

	--=======================================================================================================================================================
	-- 16 = Check for Duplicate in Hearing table with the same thresholds, test date and test time
	PRINT '16 = Check for Duplicate in Hearing table with the same thresholds, test date and test time - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(ProcessedStatus, 0) + 16
	FROM #TBL_TEMP T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE
							AND	H.TEST_TIME = T.TEST_TIME
							--AND	H.TEST_TYPE = T.TEST_TYPE
							AND H.LEFT_500HZ = T.LEFT_500HZ
							AND H.LEFT_1KHZ = T.LEFT_1KHZ
							AND H.LEFT_2KHZ = T.LEFT_2KHZ
							AND H.LEFT_3KHZ = T.LEFT_3KHZ
							AND H.LEFT_4KHZ = T.LEFT_4KHZ
							AND H.LEFT_6KHZ = T.LEFT_6KHZ
							AND H.LEFT_8KHZ = T.LEFT_8KHZ
							AND H.RIGHT_500HZ = T.RIGHT_500HZ
							AND H.RIGHT_1KHZ = T.RIGHT_1KHZ
							AND H.RIGHT_2KHZ = T.RIGHT_2KHZ
							AND H.RIGHT_3KHZ = T.RIGHT_3KHZ
							AND H.RIGHT_4KHZ = T.RIGHT_4KHZ
							AND H.RIGHT_6KHZ = T.RIGHT_6KHZ
							AND H.RIGHT_8KHZ = T.RIGHT_8KHZ

	--=======================================================================================================================================================
	-- 32 = Check for Duplicate in Hearing table with different thresholds
	PRINT 'Start 32 = Check for duplicate record in HEARING Table with different thresholds ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	T.ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 32
	FROM #TBL_TEMP T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE
							AND	H.TEST_TIME = T.TEST_TIME
							AND	H.TEST_TYPE = T.TEST_TYPE
							AND (H.LEFT_500HZ <> T.LEFT_500HZ
							OR H.LEFT_1KHZ <> T.LEFT_1KHZ
							OR H.LEFT_2KHZ <> T.LEFT_2KHZ
							OR H.LEFT_3KHZ <> T.LEFT_3KHZ
							OR H.LEFT_4KHZ <> T.LEFT_4KHZ
							OR H.LEFT_6KHZ <> T.LEFT_6KHZ
							OR H.LEFT_8KHZ <> T.LEFT_8KHZ
							OR H.RIGHT_500HZ <> T.RIGHT_500HZ
							OR H.RIGHT_1KHZ <> T.RIGHT_1KHZ
							OR H.RIGHT_2KHZ <> T.RIGHT_2KHZ
							OR H.RIGHT_3KHZ <> T.RIGHT_3KHZ
							OR H.RIGHT_4KHZ <> T.RIGHT_4KHZ
							OR H.RIGHT_6KHZ <> T.RIGHT_6KHZ
							OR H.RIGHT_8KHZ <> T.RIGHT_8KHZ)

	--=======================================================================================================================================================
	-- 64 = Check for Duplicate in Hearing table with different Test Time
	PRINT '64 = Check for Duplicate in Hearing table with different Test Time - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 64
	FROM #TBL_TEMP T
		INNER JOIN dbo.Hearing H ON	H.EMPLOYEE_ID = T.EMPLOYEE_ID 
							AND	H.TEST_DATE = T.TEST_DATE
							AND	H.TEST_TIME <> T.TEST_TIME

	--=======================================================================================================================================================
	-- 128 = Check for new HEARING records to be added into Hydra
	PRINT '128 = Check for new HEARING records to be added into Hydra - ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET	ProcessedDate = GETDATE()
		, T.ProcessedStatus = COALESCE(T.ProcessedStatus, 0) + 128
	FROM #TBL_TEMP T
		LEFT OUTER JOIN dbo.Hearing H ON H.EMPLOYEE_ID = T.EMPLOYEE_ID 
										AND	H.TEST_DATE = T.TEST_DATE
										AND	H.TEST_TIME = T.TEST_TIME
										AND	H.TEST_TYPE = T.TEST_TYPE
										AND H.LEFT_500HZ = T.LEFT_500HZ
										AND H.LEFT_1KHZ = T.LEFT_1KHZ
										AND H.LEFT_2KHZ = T.LEFT_2KHZ
										AND H.LEFT_3KHZ = T.LEFT_3KHZ
										AND H.LEFT_4KHZ = T.LEFT_4KHZ
										AND H.LEFT_6KHZ = T.LEFT_6KHZ
										AND H.LEFT_8KHZ = T.LEFT_8KHZ
										AND H.RIGHT_500HZ = T.RIGHT_500HZ
										AND H.RIGHT_1KHZ = T.RIGHT_1KHZ
										AND H.RIGHT_2KHZ = T.RIGHT_2KHZ
										AND H.RIGHT_3KHZ = T.RIGHT_3KHZ
										AND H.RIGHT_4KHZ = T.RIGHT_4KHZ
										AND H.RIGHT_6KHZ = T.RIGHT_6KHZ
										AND H.RIGHT_8KHZ = T.RIGHT_8KHZ
	WHERE COALESCE(T.ProcessedStatus, 0) & 56 = 0 -- Do not include 8, 16, 32
		AND H.EMPLOYEE_ID IS NULL

	-- Update Test Times if there are multiple tests for the same employee on the same date
	PRINT 'Start Update Test Times if there are multiple tests for the same employee on the same date ' + CONVERT(VARCHAR(27), GETDATE())
	UPDATE T
	SET T.TEST_TIME = B.TEST_TIME
	FROM #TBL_TEMP T
		INNER JOIN
			(
				SELECT	EMPLOYEE_ID
						, DATEADD(MINUTE, ROW_NO, TEST_TIME) AS TEST_TIME
				FROM
				(
					SELECT	EMPLOYEE_ID
							, TEST_TIME
							, ROW_NUMBER() OVER (PARTITION BY EMPLOYEE_ID, TEST_DATE, TEST_TIME ORDER BY ID) - 1 AS ROW_NO
					FROM #TBL_TEMP 
					WHERE COALESCE(ProcessedStatus, 0) & 128 = 128
						AND COALESCE(ProcessedStatus, 0) & 8 <> 8
				) A 
				WHERE ROW_NO > 0
			) B ON B.EMPLOYEE_ID = T.EMPLOYEE_ID
	
	--=========================================================================================================
	-- Insert new HEARING records
	--=========================================================================================================

	SET @VAR_ORG2_ID = (SELECT TOP 1 ORG2_ID FROM #TBL_TEMP)
	SET @VAR_ORG9_ID = (SELECT TOP 1 ORG9_ID FROM #TBL_TEMP)

	--=========================================================================================================
	-- Create WO in Navision
	--=========================================================================================================
	PRINT 'Start Create WO in Navision ' + CONVERT(VARCHAR(27), GETDATE())
	DECLARE @VAR_CT AS INT
	SET @VAR_CT = (	SELECT COUNT(*) FROM #TBL_TEMP WHERE COALESCE(ProcessedStatus, 0) & 128 = 128) -- Include only ProcessedStatus of 0 and 128

	IF @VAR_CT > 0
	BEGIN
		-- dbo.[Examinetics$Work Order Header]
		Print 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9_ID, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, '', @WO_No = @VAR_WO_No OUTPUT

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Customers]
		Print 'Create entry in [Examinetics$Work Order Customers] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_WO_No, @VAR_ORG9_ID 

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WHERE [Work Order No_] = @VAR_WO_No

		-- dbo.[Examinetics$Work Order Line]
		Print 'Create entry in [Examinetics$Work Order Line] ' + CONVERT(VARCHAR(27), GETDATE()) 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_WO_No, @VAR_ORG9_ID, 'TEST', '5031', 1

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line] SET [No_ Completed] = 1 WHERE [Work Order No_] = @VAR_WO_No

		--SELECT * FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] WHERE [Work Order No_] = @VAR_WO_No
		--=========================================================================================================
		-- END Create WO in Navision
		--=========================================================================================================
		--=======================================================================================================================================================
		-- Batch Creation
		--=======================================================================================================================================================
		PRINT 'Start Batch Creation ' + CONVERT(VARCHAR(27), GETDATE())
		INSERT INTO #TMP_Batch_Creation (WO_No, FirstTestDate, LastTestDate, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported)
			SELECT	@VAR_WO_No			AS WO_No
					, MIN(TEST_DATE)	AS FirstTestDate
					, MAX(TEST_DATE)	AS LastTestDate
					, COUNT(DISTINCT EMPLOYEE_ID)	AS Hearing_Total_Participants
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Expected	
					, COUNT(EMPLOYEE_ID)			AS Hearing_Tests_Imported	
			FROM #TBL_TEMP
			WHERE ProcessedStatus & 128 = 128

		IF EXISTS (SELECT TOP 1 ID FROM #TMP_Batch_Creation)
		BEGIN
			BEGIN TRANSACTION
		
			DECLARE @BatchCount				INT 
			DECLARE @BatchCurrentNumberOUT	INT
			DECLARE @BatchNewSerialNumberLow INT
			SET @BatchCount = (SELECT COUNT(*) from #TMP_Batch_Creation)

			EXEC dbo.up_EXM_GetSerialNumber 'BATCH', @BatchCount, @BatchCurrentNumberOUT OUTPUT

			IF @BatchCurrentNumberOUT <= 0 
			BEGIN
				PRINT 'ERROR: Could not acquire new IDs for new batch.' 
				RETURN
			END

			SET @BatchNewSerialNumberLow = @BatchCurrentNumberOUT - (@BatchCount - 1)

			UPDATE #TMP_Batch_Creation
			SET BATCH_ID = @BatchNewSerialNumberLow + (ID-1)

			INSERT INTO dbo.BATCH (BATCH_ID, MOD_USR_NAME, MOD_DATE_TIME, DESCRIPTION, WO_No, Source_Type, Source_Detail, Company_No, Start, Stop, Historical, Date_Received_DCP
									, Hearing_Total_Participants, Hearing_Tests_Expected, Hearing_Tests_Imported, Hearing_Date_Imported, Hearing_Name_Importer, Hearing_Date_QC_Completed, Name_Owner)
				SELECT	BATCH_ID						AS BATCH_ID
						, @VAR_CurrentUser				AS MOD_USR_NAME
						, GETDATE()						AS MOD_DATE_TIME
						, 'Historical'					 AS DESCRIPTION
						, WO_No							AS WO_No
						,'CLIENT'						AS Source_Type
						, 'CLIENT SUBMITTED'			AS Source_Detail
						, @VAR_ORG2_ID					AS Company_No
						, FirstTestDate					AS Start
						, LastTestDate					AS Stop
						, 0								AS Historical
						, CONVERT(DATETIME, CONVERT(DATE, GETDATE())) AS Date_Received_DCP
						, Hearing_Total_Participants	AS Hearing_Total_Participants
						, Hearing_Tests_Expected		AS Hearing_Tests_Expected	
						, Hearing_Tests_Imported		AS Hearing_Tests_Imported	
						, GETDATE()						AS Hearing_Date_Imported		
						, @VAR_CurrentUser				AS Hearing_Name_Importer		
						, GETDATE()						AS Hearing_Date_QC_Completed
						, @VAR_CurrentUser				AS Name_Owner
				FROM #TMP_Batch_Creation
			COMMIT
		END

		--select * FROM #TMP_Batch_Creation

		UPDATE #TBL_TEMP
		SET	BATCH_ID = (SELECT DISTINCT BATCH_ID FROM #TMP_Batch_Creation)
		WHERE ProcessedStatus & 128 = 128
		--=======================================================================================================================================================
		-- End Batch Creation
		--=======================================================================================================================================================
		-- Insert into Hearing table
		--=======================================================================================================================================================
		PRINT 'Start Insert into Hearing table ' + CONVERT(VARCHAR(27), GETDATE())

		BEGIN TRANSACTION
		INSERT INTO dbo.HEARING (EMPLOYEE_ID, TEST_DATE, TEST_TIME, MOD_USR_NAME, MOD_DATE_TIME, ORG1_ID, ORG2_ID, ORG9_ID, TEST_TYPE, NOISE_EXPOSURE
									, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
									, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT, BATCH_ID, T0, D1)
			SELECT	EMPLOYEE_ID
					, TEST_DATE
					, TEST_TIME
					, @VAR_CurrentUser	AS MOD_USR_NAME
					, GETDATE() AS MOD_DATE_TIME
					, 'EXAMINETICS' AS ORG1_ID
					, ORG2_ID
					, ORG9_ID
					, TEST_TYPE
					, NOISE_EXPOSURE
					, LEFT_500HZ, LEFT_1KHZ, LEFT_2KHZ, LEFT_3KHZ, LEFT_4KHZ, LEFT_6KHZ, LEFT_8KHZ
					, RIGHT_500HZ, RIGHT_1KHZ, RIGHT_2KHZ, RIGHT_3KHZ, RIGHT_4KHZ, RIGHT_6KHZ, RIGHT_8KHZ, RIGHT_1KHZRT
					, BATCH_ID
					, Make + '|' + Model + '|' + Serial_Number AS T0
					, Calibration_Date AS D1
			FROM #TBL_TEMP	
		COMMIT

		--=======================================================================================================================================================
		-- End inserting into Hearing table
		--=======================================================================================================================================================
		--=======================================================================================================================================================
		-- Inserting into EXMDTK_BusinessRuleBatchLog table for rules to be ran
		--=======================================================================================================================================================
		INSERT INTO dbo.EXMDTK_BusinessRuleBatchLog (Employee_ID, Table_Ref, Batch_ID, User_ID, Status_Code)
			SELECT DISTINCT EMPLOYEE_ID, 'HEARING', BATCH_ID, @ToolkitRulesRunAdministrator, 'PENDING'
			FROM #TBL_TEMP
	END