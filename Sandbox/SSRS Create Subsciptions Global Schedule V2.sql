USE [ReportServer$ALPHA]
GO

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Report_Name				VARCHAR(50)
	, Report_Description	VARCHAR(250)
	, Report_GUI			uniqueidentifier
	, [TO]					VARCHAR(MAX)
	, [CC]					VARCHAR(MAX)
	, [Subject]				VARCHAR(MAX)
	, [Comment]				VARCHAR(MAX)
	, [PARM_CLIENTID]		VARCHAR(12)
	, [CommandText]			VARCHAR(MAX)
)

;WITH CTE
AS
(
	SELECT	Report_Name
			, Report_Description
			, Report_GUI
			, x_Parameters
			, Extension.Ext.query('.').value('(/ParameterValue/Name)[1]', 'varchar(max)') Ext_Name
			, Extension.Ext.query('.').value('(/ParameterValue/Value)[1]', 'varchar(max)') Ext_Value
			, Parms.Parm.query('.').value('(/ParameterValue/Name)[1]', 'varchar(max)') Client_Name
			, Parms.Parm.query('.').value('(/ParameterValue/Value)[1]', 'varchar(max)') Client_Value
			, DAT.Dt.query('.').value('(/Query/CommandType)[1]', 'varchar(max)') Data_Name
			, DAT.Dt.query('.').value('(/Query/CommandText)[1]', 'varchar(max)') Data_Value
	FROM
	(
		SELECT	REPLACE(CAT.Path, '/' + CAT.Name, '') AS Report_Path
				, CAT.Name				AS Report_Name
				, SUB.Description		AS Report_Description
				, CAT.ItemID			AS Report_GUI
				, SUB.ExtensionSettings
				, SUB.MatchData
				, CONVERT(XML, [Parameters])		AS x_Parameters
				, CONVERT(XML, ExtensionSettings)	AS x_ExtensionSettings      
				, CONVERT(XML, SUB.DataSettings)	AS x_DataSettings
		FROM dbo.Subscriptions SUB
			LEFT OUTER JOIN ReportServer$ALPHA.dbo.ReportSchedule RS ON RS.SubscriptionID = SUB.SubscriptionID
			LEFT OUTER JOIN dbo.Schedule SCHED ON SUB.subscriptionid = SCHED.EventData
			LEFT OUTER JOIN dbo.Catalog CAT ON CAT.ItemID = SUB.Report_OID
			LEFT OUTER JOIN msdb.dbo.sysjobs JOB ON JOB.[name] = CONVERT(VARCHAR(36), RS.ScheduleID)
			LEFT OUTER JOIN msdb.dbo.sysjobschedules SCH ON SCH.job_id = JOB.job_id 
		WHERE CAT.Name = 'AA_Corporate_Summary'
			AND CONVERT(VARCHAR(MAX), MatchData) = '4ce7198d-3f7d-4208-987e-0edef4dcc77c'
			and charindex('IsSchedule' ,[Parameters]) > 0
	) T  
	CROSS APPLY x_ExtensionSettings.nodes('/ParameterValues/ParameterValue/.') Extension (Ext)
	CROSS APPLY x_Parameters.nodes('/ParameterValues/ParameterValue/.') Parms (Parm)
	CROSS APPLY x_DataSettings.nodes('/DataSet/Query/.') DAT (Dt)
) 

INSERT INTO #TBL_TEMP
	SELECT	Report_Name
			, Report_Description
			, Report_GUI
			, COALESCE([TO], '')			AS [TO]
			, COALESCE([CC], '')			AS [CC]
			, COALESCE([Subject], '')		AS [Subject]
			, COALESCE([Comment], '')		AS [Comment]
			, COALESCE([PARM_CLIENTID], '')		AS [PARM_CLIENTID]
			, COALESCE([Text], '')			AS [CommandText]
	FROM
	(
		SELECT  Report_Name
				, Report_Description
				, Report_GUI
				, CONVERT(VARCHAR(MAX), x_Parameters) AS [Parameters]
				, Ext_Name
				, Ext_Value
				, Client_Name
				, Client_Value
				, Data_Name
				, CASE WHEN CHARINDEX('IsScheduled', Data_Value) > 0 THEN Data_Value ELSE REPLACE(Data_Value, 'IsSchedule', 'IsScheduled') END AS Data_Value
		FROM CTE

	) P
	PIVOT (MAX(Ext_Value) FOR Ext_Name IN ( [Subject], [TO], [CC], [Comment])) P
	PIVOT (MAX(Client_Value) FOR Client_Name IN ([PARM_CLIENTID])) P1
	PIVOT (MAX(Data_Value) FOR Data_Name IN ([Text])) P1

DECLARE @Description	VARCHAR(800)
DECLARE @TO				VARCHAR(MAX)
DECLARE @CC				VARCHAR(MAX)
DECLARE @Subject		VARCHAR(MAX)
DECLARE @Comment		VARCHAR(MAX)
DECLARE @ExtensionSettings	VARCHAR(MAX)
DECLARE @Parameters			VARCHAR(MAX)
DECLARE @PARM_CLIENTID		VARCHAR(12)
DECLARE @CommandText		VARCHAR(MAX)
DECLARE @DataSettings		VARCHAR(MAX)

DECLARE Cursor_SUBSCRIPTION cursor FOR

	SELECT Report_Description, [TO], [CC], [Subject], [PARM_CLIENTID], [CommandText]
	FROM #TBL_TEMP

	OPEN Cursor_SUBSCRIPTION
	FETCH NEXT
	FROM Cursor_SUBSCRIPTION
	INTO @Description, @TO, @CC, @Subject, @PARM_CLIENTID, @CommandText

	-- Loop until no more records fetched
	WHILE (@@FETCH_STATUS = 0)
	BEGIN

		SET @ExtensionSettings=N'<ParameterValues>
					<ParameterValue><Name>TO</Name>
					<Value>' + @TO + '</Value></ParameterValue>
					<ParameterValue><Name>CC</Name>
					<Value>' + @CC + '</Value></ParameterValue>
					<ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue>
					<ParameterValue><Name>RenderFormat</Name><Value>EXCELOPENXML</Value></ParameterValue>
					<ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue>
					<ParameterValue><Name>Subject</Name>
					<Value>' + @Subject+ '</Value></ParameterValue>
					<ParameterValue><Name>IncludeLink</Name><Value>False</Value></ParameterValue>
					</ParameterValues>'

		SET @Parameters=N'<ParameterValues>
				<ParameterValue><Name>PARM_CLIENTID</Name>
				<Value>' + @PARM_CLIENTID + '</Value></ParameterValue>
				<ParameterValue><Name>PARM_IsScheduled</Name><Field>IsScheduled</Field></ParameterValue>
				</ParameterValues>'

		SET @DataSettings=N'<DataSet>
				<Fields><Field><Alias>IsScheduled</Alias><Name>IsScheduled</Name></Field></Fields>
				<Query><CommandType>Text</CommandType><CommandText>' + @CommandText + '</CommandText><Timeout>30</Timeout></Query>
				<CaseSensitivity>False</CaseSensitivity>
				<AccentSensitivity>False</AccentSensitivity>
				<KanatypeSensitivity>False</KanatypeSensitivity>
				<WidthSensitivity>False</WidthSensitivity>
				</DataSet>'


		print @Description
		print @Subject
		print @ExtensionSettings
		print @Parameters
		print @DataSettings

		-- fetch next record
		FETCH NEXT
		FROM Cursor_SUBSCRIPTION
		INTO @Description, @TO, @CC, @Subject, @PARM_CLIENTID, @CommandText
	END

-- Release cursor
CLOSE Cursor_SUBSCRIPTION
DEALLOCATE Cursor_SUBSCRIPTION
