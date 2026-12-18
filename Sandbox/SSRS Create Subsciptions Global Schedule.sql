USE [ReportServer$ALPHA]

DECLARE @Report_Name	NVARCHAR(425)
DECLARE @Report_id		uniqueidentifier
DECLARE @OwnerSid		VARBINARY(85)
DECLARE @OwnerName		NVARCHAR(260)
DECLARE @now			DATETIME
DECLARE @schedule		NVARCHAR(1000)
DECLARE @Description	VARCHAR(800)

SET @Report_Name	= '/Internal/Navision/AA_Corporate_Summary'
SET @Report_id		= (Select ItemID From ReportServer$ALPHA.dbo.Catalog where [Path] = @Report_Name)
SET @OwnerSid		= (Select [SID] From ReportServer$ALPHA.dbo.Users Where UserName = suser_name())
SET @OwnerName		= SUSER_NAME()
SET @now			= GETDATE()
SET @schedule		= '30954951-EE0A-47C1-9715-DF9CDD278B71' -- AA Corporate Summary


exec CreateSubscription @Report_Name= @Report_Name
,@ReportZone=0
,@id= @Report_id
,@OwnerSid= @OwnerSid
,@OwnerName= @OwnerName
,@OwnerAuthType=1
,@Locale=N'en-US'
,@DeliveryExtension=N'Report Server Email'
,@InactiveFlags=0
,@ModifiedBySid= @OwnerSid
,@ModifiedByName= @OwnerName
,@ModifiedByAuthType=1
,@ModifiedDate= @now
,@Description=N'AA Corporate Summary Test'
,@LastStatus=N'New Subscription'
,@EventType=N'TimedSubscription'
,@ExtensionSettings=N'<ParameterValues>
					<ParameterValue><Name>TO</Name>
					<Value>randy.frain@examinetics.com</Value></ParameterValue>
					<ParameterValue><Name>IncludeReport</Name><Value>True</Value></ParameterValue>
					<ParameterValue><Name>RenderFormat</Name><Value>EXCELOPENXML</Value></ParameterValue>
					<ParameterValue><Name>Priority</Name><Value>NORMAL</Value></ParameterValue>
					<ParameterValue><Name>Subject</Name>
					<Value>AA Corporate Summary Test</Value></ParameterValue>
					<ParameterValue><Name>IncludeLink</Name><Value>False</Value></ParameterValue>
					</ParameterValues>'
,@MatchData= @schedule
,@Parameters=N'<ParameterValues>
				<ParameterValue><Name>PARM_CLIENTID</Name>
				<Value>111225</Value></ParameterValue>
				<ParameterValue><Name>PARM_IsScheduled</Name><Field>IsScheduled</Field></ParameterValue>
				</ParameterValues>'
,@DataSettings=N'<DataSet>
				<Fields><Field><Alias>IsScheduled</Alias><Name>IsScheduled</Name></Field></Fields>
				<Query><CommandType>Text</CommandType><CommandText>SELECT 1 AS IsScheduled</CommandText><Timeout>30</Timeout></Query>
				<CaseSensitivity>False</CaseSensitivity>
				<AccentSensitivity>False</AccentSensitivity>
				<KanatypeSensitivity>False</KanatypeSensitivity>
				<WidthSensitivity>False</WidthSensitivity>
				</DataSet>'
,@Version=3
*/
