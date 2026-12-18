USE ReportServer$ALPHA

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	 ReportZone				INT
	, id					uniqueidentifier
	, Report_Name			VARCHAR(425)
	, OwnerSid				uniqueidentifier
	, OwnerName				VARCHAR(260)
	, OwnerAuthType			INT
	, Locale				VARCHAR(128)
	, DeliveryExtension		VARCHAR(260)
	, InactiveFlags			INT
	, ModifiedBySid			uniqueidentifier
	, ModifiedByName		VARCHAR(260)
	, ModifiedByAuthType	INT
	, ModifiedDate			DATETIME
	, Description			VARCHAR(512)
	, LastStatus			VARCHAR(260)
	, EventType				VARCHAR(260)
	, ExtensionSettings		VARCHAR(MAX)
	, MatchData				VARCHAR(MAX)
	, [Parameters]			VARCHAR(MAX)
	, DataSettings			VARCHAR(MAX)
	, Version				INT
)

DECLARE @ReportZone			INT
DECLARE @id					uniqueidentifier
DECLARE @Report_Name		VARCHAR(425)
DECLARE @OwnerSid			VARBINARY(85)
DECLARE @OwnerName			VARCHAR(260)
DECLARE @OwnerAuthType		INT
DECLARE @Locale				VARCHAR(128)
DECLARE @DeliveryExtension	VARCHAR(260)
DECLARE @InactiveFlags		INT
DECLARE @ModifiedBySid		VARBINARY(85)
DECLARE @ModifiedByName		VARCHAR(260)
DECLARE @ModifiedByAuthType	INT
DECLARE @ModifiedDate		DATETIME
DECLARE @Description		VARCHAR(512)
DECLARE @LastStatus			VARCHAR(260)
DECLARE @EventType			VARCHAR(260)
DECLARE @ExtensionSettings	VARCHAR(MAX)
DECLARE @MatchData			VARCHAR(MAX)
DECLARE @Parameters			VARCHAR(MAX)
DECLARE @DataSettings		VARCHAR(MAX)
DECLARE @Version			INT


INSERT INTO #TBL_TEMP
VALUES


-- (0, newid(), '/Portal/Multiphasic/MP0007P_ParticipantComp', '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, 'en-US', 'Report Server Email', 0 , '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, GETDATE(), 'Duke Energy CompData Reports To Employees', 'New Subscription', 'TimedSubscription', '<ParameterValues><ParameterValue><Name>TO</Name><Field>EMAIL_TO</Field></ParameterValue><ParameterValue><Name>CC</Name><Field>CC_DUKE_EMAIL</Field></ParameterValue><ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue><ParameterValue><Name>RenderFormat</Name><Value>PDF</Value></ParameterValue><ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue><ParameterValue><Name>Subject</Name><Value>Duke Energy CompData Report</Value></ParameterValue><ParameterValue><Name>Comment</Name><Field>COMMENTS</Field></ParameterValue><ParameterValue><Name>IncludeLink</Name><Value>True</Value></ParameterValue></ParameterValues>', '<?xml version="1.0" encoding="utf-16" standalone="yes"?><ScheduleDefinition xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><StartDateTime xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2019-11-06T02:00:00.000-06:00</StartDateTime><EndDate xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2019-11-07</EndDate><WeeklyRecurrence xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer"><WeeksInterval>1</WeeksInterval><DaysOfWeek><Thursday>true</Thursday></DaysOfWeek></WeeklyRecurrence></ScheduleDefinition>', '<ParameterValues><ParameterValue><Name>PARM_EVENTID</Name><Field>EVENT_ID</Field></ParameterValue><ParameterValue><Name>PARM_INTERNALID</Name><Field>EMPLOYEE_ID</Field></ParameterValue></ParameterValues>', '<DataSet><Fields><Field><Alias>EMPLOYEE_ID</Alias><Name>EMPLOYEE_ID</Name></Field><Field><Alias>SECOND_ID</Alias><Name>SECOND_ID</Name></Field><Field><Alias>LAST_NAME</Alias><Name>LAST_NAME</Name></Field><Field><Alias>FIRST_NAME</Alias><Name>FIRST_NAME</Name></Field><Field><Alias>EMAIL_TO</Alias><Name>EMAIL_TO</Name></Field><Field><Alias>CC_DUKE_EMAIL</Alias><Name>CC_DUKE_EMAIL</Name></Field><Field><Alias>EVENT_ID</Alias><Name>EVENT_ID</Name></Field><Field><Alias>COMMENTS</Alias><Name>COMMENTS</Name></Field></Fields><Query><CommandType>Text</CommandType><CommandText> DECLARE @PARM_EVENTID VARCHAR(20)  SET @PARM_EVENTID = ''507427''   DECLARE @PARM_COMMENTS VARCHAR(800)  SET @PARM_COMMENTS = ''&lt;p style="font-family:arial,serif;font-size:14px;"&gt;'       + 'To Employee:&lt;br&gt;&lt;br&gt;'       + 'Attached is a summary report of your most recent on-site Examinetics medical screening.  '       + 'This will replace the hard copy information that you have received in the past.  '       + 'Please share this information with your physician if you desire. If you have any questions pertaining to this information please send an email to '       + 'DukeEnergyMedicalServices@duke-energy.com.&lt;br&gt;&lt;br&gt;'       + 'Thank you.'    SELECT DISTINCT T.EMPLOYEE_ID   , P.SECOND_ID   , P.LAST_NAME   , P.FIRST_NAME   , P.WORK_EMAIL AS EMAIL_TO   --, 'randy.frain@examinetics.com' AS EMAIL_TO    , 'DukeEnergyMedicalServices@duke-energy.com' AS CC_DUKE_EMAIL   , T.EVENT_ID   --,'&lt;p style="font-family:arial,serif;font-size:14px;"&gt;'   --    + 'To:  ' + P.FIRST_NAME + ' ' + P.LAST_NAME + '&lt;br&gt;&lt;br&gt;'   --    + 'Attached is a summary report of your most recent on-site Examinetics medical screening.  '   --    + 'This will replace the hard copy information that you have received in the past.  '   --    + 'Please share this information with your physician if you desire. If you have any questions pertaining to this information please send an email to '   --    + 'DukeEnergyMedicalServices@duke-energy.com.&lt;br&gt;&lt;br&gt;'   --    + 'Thank you.' as COMMENTS   , @PARM_COMMENTS AS COMMENTS  FROM  (   SELECT DISTINCT EMPLOYEE_ID, 'BLOODSAMPLE' AS TEST_CATEGORY , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.BLOODSAMPLE X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID    UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'CVISIT' AS TEST_CATEGORY   , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, VISIT_DATE AS TEST_DATE   FROM dbo.CVISIT X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID      UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'ECG' AS TEST_CATEGORY   , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.ECG X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID      UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'HEARING' AS TEST_CATEGORY  , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.HEARING X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID    UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'ILOX' AS TEST_CATEGORY   , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.ILOX X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID      UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'RESPFIT' AS TEST_CATEGORY  , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, START_DATE AS TEST_DATE   FROM dbo.RESPFIT X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID      UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'SPIROMETRY' AS TEST_CATEGORY  , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.SPIROMETRY X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID      UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'URINESAMPLE' AS TEST_CATEGORY , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.URINESAMPLE X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID      UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'VISION' AS TEST_CATEGORY   , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.VISION X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID      UNION ALL   SELECT DISTINCT EMPLOYEE_ID, 'XRAY' AS TEST_CATEGORY   , X.ORG2_ID, COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS EVENT_ID, TEST_DATE   FROM dbo.XRAY X    INNER JOIN dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID  ) T   INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID  WHERE T.ORG2_ID = '111016'   AND T.EVENT_ID = @PARM_EVENTID   AND CHARINDEX('@DUKE-ENERGY.COM', P.WORK_EMAIL) &gt; 0 </CommandText><Timeout>30</Timeout></Query><CaseSensitivity>False</CaseSensitivity><AccentSensitivity>False</AccentSensitivity><KanatypeSensitivity>False</KanatypeSensitivity><WidthSensitivity>False</WidthSensitivity></DataSet>', 3)
 --(0, newid(), '/Portal/Multiphasic/MP0007P_ParticipantComp', '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, 'en-US', 'Report Server Email', 0 , '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, GETDATE(), 'MP0007 All Reports For a Particular Employee', 'New Subscription', 'TimedSubscription', '<ParameterValues><ParameterValue><Name>TO</Name><Value>Ingrid.Sinclair@examinetics.com</Value></ParameterValue><ParameterValue><Name>CC</Name><Value>randy.frain@examinetics.com</Value></ParameterValue><ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue><ParameterValue><Name>RenderFormat</Name><Value>PDF</Value></ParameterValue><ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue><ParameterValue><Name>Subject</Name><Field>SUBJECT</Field></ParameterValue><ParameterValue><Name>IncludeLink</Name><Value>False</Value></ParameterValue></ParameterValues>', '<?xml version="1.0" encoding="utf-16" standalone="yes"?><ScheduleDefinition xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><StartDateTime xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2020-07-10T02:00:00.000-05:00</StartDateTime></ScheduleDefinition>', '<ParameterValues><ParameterValue><Name>PARM_EVENTID</Name><Field>WO_No</Field></ParameterValue><ParameterValue><Name>PARM_INTERNALID</Name><Field>EMPLOYEE_ID</Field></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>1</Value></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>2</Value></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>3</Value></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>4</Value></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>5</Value></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>6</Value></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>7</Value></ParameterValue><ParameterValue><Name>PARM_REPORTS</Name><Value>8</Value></ParameterValue><ParameterValue><Name>PARM', '<DataSet><Fields><Field><Alias>EMPLOYEE_ID</Alias><Name>EMPLOYEE_ID</Name></Field><Field><Alias>WO_No</Alias><Name>WO_No</Name></Field><Field><Alias>SUBJECT</Alias><Name>SUBJECT</Name></Field></Fields><Query><CommandType>Text</CommandType><CommandText>IF EXISTS ( SELECT  * FROM tempdb.dbo.sysobjects O    WHERE O.xtype IN ('U')       AND O.id = object_id(N'tempdb..#TBL_TEMP')) DROP TABLE #TBL_TEMP;  CREATE TABLE #TBL_TEMP (  EMPLOYEE_ID VARCHAR(25)  , WO_No  VARCHAR(20) )  INSERT INTO #TBL_TEMP VALUES  ('2922307', '303120') , ('2922307', '283611') , ('2922307', '264923') , ('2922307', '247079') , ('2922307', '230984') , ('2922307', '217355') , ('2922307', '206708') , ('2922307', 'B329584') , ('2922307', 'B329145') , ('2922307', 'B329594') , ('2922307', 'B328974') , ('2922307', 'B329401') , ('2922576', '484238') , ('2922576', '408285') , ('2922576', '365259') , ('2922576', '337677') , ('2922576', '311820') , ('2922576', '290482') , ('2922576', '272743') , ('2922576', '255798') , ('2922576', '239876') , ('2922576', '223906') , ('2922576', '208913') , ('2922576', '111248') , ('2922576', 'B329570') , ('2922576', 'B329207') , ('2922576', 'B329546') , ('2922576', 'B328919') , ('2922576', 'B329401')    SELECT T.*, P.LAST_NAME + ', ' + FIRST_NAME + ' (' + T.EMPLOYEE_ID + ') - WO: ' + T.WO_No AS SUBJECT FROM #TBL_TEMP T  INNER JOIN dbo.PERSONNEL P ON P.EMPLOYEE_ID = T.EMPLOYEE_ID order by P.LAST_NAME + ', ' + FIRST_NAME + ' (' + T.EMPLOYEE_ID + ') - WO: ' + T.WO_No </CommandText><Timeout>30</Timeout></Query><CaseSensitivity>False</CaseSensitivity><AccentSensitivity>False</AccentSensitivity><KanatypeSensitivity>False</KanatypeSensitivity><WidthSensitivity>False</WidthSensitivity></DataSet>', 3)
 --(0, newid(), '/Portal/Multiphasic/MP3570_Clearance_Listing', '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, 'en-US', 'Report Server Email', 0 , '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, GETDATE(), 'CSX Respirator Fit And Medical Clearance Report', 'New Subscription', 'TimedSubscription', '<ParameterValues><ParameterValue><Name>TO</Name><Value>Brooke_Martin@csx.com;Latonya_Edwards@csx.com</Value></ParameterValue><ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue><ParameterValue><Name>RenderFormat</Name><Value>EXCELOPENXML</Value></ParameterValue><ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue><ParameterValue><Name>Subject</Name><Field>SUBJECT</Field></ParameterValue><ParameterValue><Name>IncludeLink</Name><Value>False</Value></ParameterValue></ParameterValues>', '<ScheduleDefinition xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><StartDateTime xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2020-06-16T06:00:00.000-05:00</StartDateTime><WeeklyRecurrence xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer"><WeeksInterval>1</WeeksInterval><DaysOfWeek><Monday>true</Monday><Tuesday>true</Tuesday><Wednesday>true</Wednesday><Thursday>true</Thursday><Friday>true</Friday></DaysOfWeek></WeeklyRecurrence></ScheduleDefinition>', '<ParameterValues><ParameterValue><Name>PARM_CLIENTID</Name><Value>110390</Value></ParameterValue><ParameterValue><Name>PARM_EVENTID</Name></ParameterValue><ParameterValue><Name>PARM_START</Name><Field>DTE</Field></ParameterValue><ParameterValue><Name>PARM_CATEGORY</Name><Value>0</Value></ParameterValue><ParameterValue><Name>PARM_BATCHID</Name></ParameterValue><ParameterValue><Name>PARM_STOP</Name><Field>DTE</Field></ParameterValue></ParameterValues>', '<DataSet><Fields><Field><Alias>SUBJECT</Alias><Name>SUBJECT</Name></Field><Field><Alias>DTE</Alias><Name>DTE</Name></Field></Fields><Query><CommandType>Text</CommandType><CommandText>SELECT ''CSX Respirator Report for '' + CONVERT(VARCHAR(10), DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))), 101) AS SUBJECT   , CASE WHEN DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) = 2      THEN DATEADD(DAY, -3, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))      ELSE DATEADD(DAY, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE()))) END AS DTE</CommandText><Timeout>30</Timeout></Query><CaseSensitivity>False</CaseSensitivity><AccentSensitivity>False</AccentSensitivity><KanatypeSensitivity>False</KanatypeSensitivity><WidthSensitivity>False</WidthSensitivity></DataSet>', 3)
--(0, newid(), '/Portal/Multiphasic/MP3570_Clearance_Listing', '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, 'en-US', 'Report Server Email', 0 , '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, GETDATE(), 'Duke Energy Monthly Respirator Fit Report', 'New Subscription', 'TimedSubscription', '<ParameterValues><ParameterValue><Name>TO</Name><Value>Sonia.Gregory@duke-energy.com</Value></ParameterValue><ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue><ParameterValue><Name>RenderFormat</Name><Value>EXCELOPENXML</Value></ParameterValue><ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue><ParameterValue><Name>Subject</Name><Value>Duke Energy Monthly Respirator Fit Report</Value></ParameterValue><ParameterValue><Name>IncludeLink</Name><Value>False</Value></ParameterValue></ParameterValues>', '<?xml version="1.0" encoding="utf-16" standalone="yes"?><ScheduleDefinition xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><StartDateTime xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2017-09-28T02:00:00.000-05:00</StartDateTime><MonthlyRecurrence xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer"><Days>3</Days><MonthsOfYear><January>true</January><February>true</February><March>true</March><April>true</April><May>true</May><June>true</June><July>true</July><August>true</August><September>true</September><October>true</October><November>true</November><December>true</December></MonthsOfYear></MonthlyRecurrence></ScheduleDefinition>', '<ParameterValues><ParameterValue><Name>PARM_CLIENTID</Name><Value>111016</Value></ParameterValue><ParameterValue><Name>PARM_START</Name><Field>START_DATE</Field></ParameterValue><ParameterValue><Name>PARM_CATEGORY</Name><Value>2</Value></ParameterValue><ParameterValue><Name>PARM_STOP</Name><Field>STOP_DATE</Field></ParameterValue></ParameterValues>', '<DataSet><Fields><Field><Alias>ORG2_ID</Alias><Name>ORG2_ID</Name></Field><Field><Alias>START_DATE</Alias><Name>START_DATE</Name></Field><Field><Alias>STOP_DATE</Alias><Name>STOP_DATE</Name></Field></Fields><Query><CommandType>Text</CommandType><CommandText>SELECT ''111016'' AS ORG2_ID   , DATEADD(MONTH, DATEDIFF(MONTH, 0, GETDATE()) - 1, 0) AS START_DATE   , CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -1, GETDATE()))) AS STOP_DATE </CommandText><Timeout>30</Timeout></Query><CaseSensitivity>False</CaseSensitivity><AccentSensitivity>False</AccentSensitivity><KanatypeSensitivity>False</KanatypeSensitivity><WidthSensitivity>False</WidthSensitivity></DataSet>', 3)
--(0, newid(), '/Portal/Multiphasic/MP3570_Clearance_Listing', '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, 'en-US', 'Report Server Email', 0 , '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, GETDATE(), 'Duke Energy YTD Respirator Fit Report', 'New Subscription', 'TimedSubscription', '<ParameterValues><ParameterValue><Name>TO</Name><Value>Sonia.Gregory@duke-energy.com</Value></ParameterValue><ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue><ParameterValue><Name>RenderFormat</Name><Value>EXCELOPENXML</Value></ParameterValue><ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue><ParameterValue><Name>Subject</Name><Value>Duke Energy YTD Respirator Fit Report</Value></ParameterValue><ParameterValue><Name>IncludeLink</Name><Value>False</Value></ParameterValue></ParameterValues>', '<?xml version="1.0" encoding="utf-16" standalone="yes"?><ScheduleDefinition xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><StartDateTime xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2017-09-28T02:00:00.000-05:00</StartDateTime><MonthlyRecurrence xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer"><Days>3</Days><MonthsOfYear><January>true</January><February>true</February><March>true</March><April>true</April><May>true</May><June>true</June><July>true</July><August>true</August><September>true</September><October>true</October><November>true</November><December>true</December></MonthsOfYear></MonthlyRecurrence></ScheduleDefinition>', '<ParameterValues><ParameterValue><Name>PARM_CLIENTID</Name><Value>111016</Value></ParameterValue><ParameterValue><Name>PARM_START</Name><Field>START_DATE</Field></ParameterValue><ParameterValue><Name>PARM_CATEGORY</Name><Value>2</Value></ParameterValue><ParameterValue><Name>PARM_STOP</Name><Field>STOP_DATE</Field></ParameterValue></ParameterValues>', '<DataSet><Fields><Field><Alias>ORG2_ID</Alias><Name>ORG2_ID</Name></Field><Field><Alias>START_DATE</Alias><Name>START_DATE</Name></Field><Field><Alias>STOP_DATE</Alias><Name>STOP_DATE</Name></Field></Fields><Query><CommandType>Text</CommandType><CommandText>SELECT ''111016'' AS ORG2_ID  , CASE WHEN MONTH(GETDATE()) = 1    THEN DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()) - 1, 0)   ELSE DATEADD(YEAR, DATEDIFF(YEAR, 0, GETDATE()), 0) END AS START_DATE  , CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -1, GETDATE()))) AS STOP_DATE </CommandText><Timeout>30</Timeout></Query><CaseSensitivity>False</CaseSensitivity><AccentSensitivity>False</AccentSensitivity><KanatypeSensitivity>False</KanatypeSensitivity><WidthSensitivity>False</WidthSensitivity></DataSet>', 3)
-- (0, newid(), '/Internal/Operations/OHS_Missing_Data_Upload_Email', '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, 'en-US', 'Report Server Email', 0 , '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, GETDATE(), 'OHS Missing Data Upload Email', 'New Subscription', 'TimedSubscription', '<ParameterValues><ParameterValue><Name>TO</Name><Field>EMail</Field></ParameterValue><ParameterValue><Name>CC</Name><Field>CSC_EMail</Field></ParameterValue><ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue><ParameterValue><Name>RenderFormat</Name><Value>MHTML</Value></ParameterValue><ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue><ParameterValue><Name>Subject</Name><Field>EMail_Subject</Field></ParameterValue><ParameterValue><Name>IncludeLink</Name><Value>True</Value></ParameterValue></ParameterValues>', '<?xml version="1.0" encoding="utf-16" standalone="yes"?><ScheduleDefinition xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><StartDateTime xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2015-05-12T09:00:00.000-05:00</StartDateTime><WeeklyRecurrence xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer"><WeeksInterval>1</WeeksInterval><DaysOfWeek><Monday>true</Monday><Tuesday>true</Tuesday><Wednesday>true</Wednesday><Thursday>true</Thursday><Friday>true</Friday></DaysOfWeek></WeeklyRecurrence></ScheduleDefinition>', '<ParameterValues><ParameterValue><Name>PARM_OHS_ID</Name><Field>OHS_ID</Field></ParameterValue></ParameterValues>', '<DataSet><Fields><Field><Alias>OHS_ID</Alias><Name>OHS_ID</Name></Field><Field><Alias>OHS_NAME</Alias><Name>OHS_NAME</Name></Field><Field><Alias>EMail_Subject</Alias><Name>EMail_Subject</Name></Field><Field><Alias>CSC_EMail</Alias><Name>CSC_EMail</Name></Field><Field><Alias>EMail</Alias><Name>EMail</Name></Field></Fields><Query><CommandType>Text</CommandType><CommandText>DECLARE @PARM_START  DATETIME DECLARE @PARM_STOP  DATETIME  SET @PARM_START = CASE WHEN DATEPART(dw, GETDATE()) &lt;=2        THEN CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) - 6, GETDATE()))        ELSE CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()) + 1, GETDATE())) END -- Sunday or previous Sunday SET @PARM_STOP = CASE WHEN DATEPART(dw, GETDATE()) &lt;=2        THEN CONVERT(DATE, DATEADD(d, - DATEPART(dw, GETDATE()), GETDATE()))       ELSE CONVERT(DATE, DATEADD(d, - 1, GETDATE())) END -- Yesterday or previous Saturday  DECLARE @PARM_OPS_EMAIL VARCHAR(80) SET @PARM_OPS_EMAIL = ''Merle.Gardner@examinetics.com''  SELECT DISTINCT OHS_ID   , OHS_NAME   , OHS_NAME + '' - Missing Data Upload As Of '' + CONVERT(VARCHAR(10), GETDATE(), 101) AS EMail_Subject   , CSC_EMail   , EMail FROM (  SELECT WOH.No_   AS WO_No    , WOL.TEST_CATEGORY    , RSE.OHS_ID AS OHS_ID    , RSE.OHS_NAME AS OHS_NAME    , COALESCE(IF(CSC.CSC_EMail, ''), @PARM_OPS_EMAIL) AS CSC_EMail    , COALESCE(IF(RSE.OHS_EMail, ''), @PARM_OPS_EMAIL) AS EMail  FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH   INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_   INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]   INNER JOIN    (     SELECT DISTINCT WO_No       , TEST_CATEGORY     FROM     (      SELECT W.[Work Order No_] AS WO_No        , T.dp_table AS TEST_CATEGORY      FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W       INNER JOIN EXM_NAVISION.dbo.Examinetics$panel P ON P.panel_no = W.No_       INNER JOIN EXM_NAVISION.dbo.Examinetics$panel_line PL ON PL.panel_no = P.panel_no       INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = PL.test_no       WHERE W.[No_ Scheduled] &gt; 0         AND W.[No_ Serviced] = 0         AND W.TYPE = 'PANEL'        AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')       UNION ALL      SELECT W.[Work Order No_] AS WO_No        , T.dp_table AS TEST_CATEGORY      FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line] W       INNER JOIN EXM_NAVISION.dbo.Examinetics$test T ON T.test_no = W.No_       WHERE W.[No_ Scheduled] &gt; 0         AND W.[No_ Serviced] = 0         AND W.TYPE = 'TEST'        AND T.dp_table IN ('HEARING', 'CVISIT', 'SPIROMETRY', 'VISION', 'RESPFIT')     ) A    ) WOL ON WOL.WO_No = WOH.No_    INNER JOIN     (     SELECT DISTINCT R.[Work Order No_] AS WO_No       , R.No_      AS OHS_ID       , E.[First Name] + ' ' + E.[Last Name] AS OHS_NAME       , E.[Company E-Mail]   AS OHS_EMail           FROM EXM_NAVISION.dbo.[Examinetics$Resource Schedule Entry] R      LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.no_ = R.No_     WHERE R.TYPE = 1      AND R.No_ &lt;&gt; ''      AND R.PURPOSE = 'SHIFT'     -- Do not include Environmed OHS     -- Michael  Murray; Donald Griffin; Jameel Johnson; Vernon Mincey; Jeremy Spratley; Richard Brown      --AND R1.No_ NOT IN ('101508', '101511', '101515', '101512', '101510', '101514')     ) RSE ON RSE.WO_No = WOH.No_    INNER JOIN    (     SELECT U.[User ID] AS CSC_ID       , E.[Company E-Mail] AS CSC_EMail       , E.[First Name] + ' ' + E.[Last Name] AS CSC_Name     FROM EXM_NAVISION.[dbo].[Examinetics$User Setup] U      LEFT OUTER JOIN EXM_NAVISION.[dbo].[Examinetics$Employee] E ON E.No_ = U.employee_no     where u.role_primary = 'ACCT_ADMIN'      and e.Blocked = 0    ) CSC ON CSC.CSC_ID = WOH.[Account Administrator]  WHERE WOH.[Service End Date] BETWEEN @PARM_START AND @PARM_STOP   AND S.WO_Status NOT IN ('CLOSED', 'LOST', 'CANCELLED', 'OPEN')   AND WOH.service_type IN ('AUDIO', 'MMP')   --AND  WOL.TEST_CATEGORY IN ('HEARING', 'RESPFIT') ) T  LEFT OUTER JOIN   (     SELECT DISTINCT 'HEARING' AS TEST_CATEGORY      , COALESCE(B.WO_No, 'B' + H.BATCH_ID) AS WO_No      , H.TEST_DATE    FROM dbo.HEARING H     INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = H.BATCH_ID    WHERE H.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP     UNION ALL     SELECT DISTINCT 'RESPFIT' AS TEST_CATEGORY      , COALESCE(B.WO_No, 'B' + R.BATCH_ID) AS WO_No      , R.START_DATE    FROM dbo.RESPFIT R     INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = R.BATCH_ID    WHERE R.START_DATE BETWEEN @PARM_START AND @PARM_STOP     UNION ALL     SELECT DISTINCT 'CVISIT' AS TEST_CATEGORY      , COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS WO_No      , X.VISIT_DATE AS TEST_DATE    FROM dbo.CVISIT X     INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID    WHERE X.VISIT_DATE BETWEEN @PARM_START AND @PARM_STOP     UNION ALL     SELECT DISTINCT 'SPIROMETRY' AS TEST_CATEGORY      , COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS WO_No      , X.TEST_DATE    FROM dbo.SPIROMETRY X     INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID    WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP     UNION ALL     SELECT DISTINCT 'VISION' AS TEST_CATEGORY      , COALESCE(B.WO_No, 'B' + X.BATCH_ID) AS WO_No      , X.TEST_DATE    FROM dbo.VISION X     INNER JOIN DataPipe_PROD.dbo.BATCH B ON B.BATCH_ID = X.BATCH_ID    WHERE X.TEST_DATE BETWEEN @PARM_START AND @PARM_STOP    ) X ON X.WO_No = T.WO_No COLLATE SQL_Latin1_General_CP1_CI_AS    AND X.TEST_CATEGORY = T.TEST_CATEGORY WHERE X.WO_No IS  ORDER BY T.OHS_NAME</CommandText><Timeout>180</Timeout></Query><CaseSensitivity>False</CaseSensitivity><AccentSensitivity>False</AccentSensitivity><KanatypeSensitivity>False</KanatypeSensitivity><WidthSensitivity>False</WidthSensitivity></DataSet>', 3)
(0, newid(), '/Internal/Operations/OHS_MobileCapture_Data_Upload_Status', '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, 'en-US', 'Report Server Email', 0 , '4D00A371-B6C9-4051-9F15-DF7E8A552761', 'TPA\rfrain', 1, GETDATE(), 'EMail to CSC''s', 'New Subscription', 'TimedSubscription', '<ParameterValues><ParameterValue><Name>TO</Name><Field>EMail_List</Field></ParameterValue><ParameterValue><Name>CC</Name><Field>CC_Email_List</Field></ParameterValue><ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue><ParameterValue><Name>RenderFormat</Name><Value>EXCELOPENXML</Value></ParameterValue><ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue><ParameterValue><Name>Subject</Name><Value>@ReportName was executed at @ExecutionTime</Value></ParameterValue><ParameterValue><Name>IncludeLink</Name><Value>False</Value></ParameterValue></ParameterValues>', '<?xml version="1.0" encoding="utf-16" standalone="yes"?><ScheduleDefinition xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><StartDateTime xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer">2017-03-24T09:00:00.000-05:00</StartDateTime><WeeklyRecurrence xmlns="http://schemas.microsoft.com/sqlserver/reporting/2010/03/01/ReportServer"><WeeksInterval>1</WeeksInterval><DaysOfWeek><Monday>true</Monday><Tuesday>true</Tuesday><Wednesday>true</Wednesday><Thursday>true</Thursday><Friday>true</Friday></DaysOfWeek></WeeklyRecurrence></ScheduleDefinition>', '<ParameterValues />', '<DataSet><Fields><Field><Alias>EMail_List</Alias><Name>EMail_List</Name></Field><Field><Alias>CC_Email_List</Alias><Name>CC_Email_List</Name></Field></Fields><Query><CommandType>Text</CommandType><CommandText> SELECT STUFF(    (SELECT '';'' + LTRIM(RTRIM(E.[Company E-Mail]))     FROM dbo.[Examinetics$User Setup] U     INNER JOIN dbo.Examinetics$Employee E ON E.No_ = U.[EMPLOYEE_NO]     WHERE U.role_primary = ''ACCT_ADMIN''     AND U.default_service_type = ''AUDIO''     AND E.Blocked = 0      AND E.[Company E-Mail] &lt;&gt; '' FOR XML PATH ('''')) ,1,1,''''    ) AS EMail_List    , ''Merle.Gardner@examinetics.com;Richard.Leavitt@examinetics.com;Larry.Carron@examinetics.com;Donna.Vilinsky@examinetics.com;Troy.Grizzle@examinetics.com'' AS CC_Email_List</CommandText><Timeout>30</Timeout></Query><CaseSensitivity>False</CaseSensitivity><AccentSensitivity>False</AccentSensitivity><KanatypeSensitivity>False</KanatypeSensitivity><WidthSensitivity>False</WidthSensitivity></DataSet>', 3)


select * from #TBL_TEMP


DECLARE @RFID [uniqueidentifier]
DECLARE @ReportID	[uniqueidentifier]
DECLARE @ScheduleID	[uniqueidentifier]

DECLARE Cursor_SUBSCRIPTION cursor FOR
	SELECT	id
			, Locale
			, Report_Name
			, ReportZone
			, OwnerSid
			, OwnerName
			, OwnerAuthType
			, DeliveryExtension
			, InactiveFlags
			, ExtensionSettings
			, ModifiedBySid
			, ModifiedByName
			, ModifiedByAuthType
			, ModifiedDate
			, Description
			, LastStatus
			, EventType
			, MatchData
			, Parameters
			, DataSettings
			, Version
	FROM #TBL_TEMP

	OPEN Cursor_SUBSCRIPTION
	FETCH NEXT
	FROM Cursor_SUBSCRIPTION
	INTO 
		@id
		, @Locale
		, @Report_Name
		, @ReportZone
		, @OwnerSid
		, @OwnerName
		, @OwnerAuthType
		, @DeliveryExtension
		, @InactiveFlags
		, @ExtensionSettings
		, @ModifiedBySid
		, @ModifiedByName
		, @ModifiedByAuthType
		, @ModifiedDate
		, @Description
		, @LastStatus
		, @EventType
		, @MatchData
		, @Parameters
		, @DataSettings
		, @Version

	-- Loop until no more records fetched
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

	exec dbo.CreateSubscription  
		@id
		, @Locale
		, @Report_Name
		, @ReportZone
		, @OwnerSid
		, @OwnerName
		, @OwnerAuthType
		, @DeliveryExtension
		, @InactiveFlags
		, @ExtensionSettings
		, @ModifiedBySid
		, @ModifiedByName
		, @ModifiedByAuthType
		, @ModifiedDate
		, @Description
		, @LastStatus
		, @EventType
		, @MatchData
		, @Parameters
		, @DataSettings
		, @Version

		
	SET @RFID = (SELECT newid ())
	EXEC [dbo].[AddDataSource]
		@RFID
		, NULL
		, @id
		, NULL
		, NULL
		, NULL
		, '22FDE57C-58D9-4E33-9BB0-9D04831C1495'-- XM_DataPipe
		--, 'EA33F27B-38CF-4A82-B046-C99395328EEF'-- EXAM_PROD
		, NULL
		, 1
		, NULL
		, NULL
		, NULL
		, 0
		, NULL
		, NULL
		, 3
		, 1
		, 3

	--SET @ReportID = (select [ItemID] from [Catalog] where [Catalog].[Path] = @Report_Name and ([Catalog].[Type] = 2 or [Catalog].[Type] = 4 or [Catalog].[Type] = 8))
	--SET @ScheduleID = (SELECT newid())
	----@MatchData
	--EXEC [dbo].[AddReportSchedule] @ScheduleID, @ReportID, @id, 4

		-- fetch next record
		FETCH NEXT
		FROM Cursor_SUBSCRIPTION
		INTO 	 
			@id
			, @Locale
			, @Report_Name
			, @ReportZone
			, @OwnerSid
			, @OwnerName
			, @OwnerAuthType
			, @DeliveryExtension
			, @InactiveFlags
			, @ExtensionSettings
			, @ModifiedBySid
			, @ModifiedByName
			, @ModifiedByAuthType
			, @ModifiedDate
			, @Description
			, @LastStatus
			, @EventType
			, @MatchData
			, @Parameters
			, @DataSettings
			, @Version


	END
-- Release cursor
CLOSE Cursor_SUBSCRIPTION
DEALLOCATE Cursor_SUBSCRIPTION
