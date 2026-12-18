DECLARE @PARM_STATUS INT
SET @PARM_STATUS = 0

DECLARE @PARM_EMAIL_TO_START	NVARCHAR(800)
DECLARE @PARM_EMAIL_CC_START	NVARCHAR(800)
DECLARE @PARM_IncludeReport		NVARCHAR(800)
DECLARE @PARM_RenderFormat		NVARCHAR(800)
DECLARE @PARM_Subject			NVARCHAR(800)
DECLARE @PARM_PATH				NVARCHAR(800)
DECLARE @PARM_FILENAME			NVARCHAR(800)
DECLARE @PARM_RENDER_FORMAT		NVARCHAR(800)

SET @PARM_EMAIL_TO_START	= '<Name>TO</Name><Value>'
SET @PARM_EMAIL_CC_START	= '<Name>CC</Name><Value>'
SET @PARM_IncludeReport		= '<Name>IncludeReport</Name><Value>'
SET @PARM_RenderFormat		= '<Name>RenderFormat</Name><Value>'
SET @PARM_Subject			= '<Name>Subject</Name><Value>'
SET @PARM_PATH				= '<Name>PATH</Name><Value>'
SET @PARM_FILENAME			= '<Name>FILENAME</Name><Value>'
SET @PARM_RENDER_FORMAT		= '<Name>RENDER_FORMAT</Name><Value>'

SELECT	REPORT_NAME
		, REPORT_SERVER_PATH
		, REPORT_DESCRIPTION
		, CASE	WHEN DeliveryExtension = 'EMAIL' 
				THEN 'To: ' + EMAIL_TO + CHAR(10) 
				+ CASE WHEN EMAIL_CC <>'' THEN 'CC: ' + EMAIL_CC ELSE '' END
				ELSE PATH + CHAR(10) + FILENAME END AS COL1 
		, CASE	WHEN DeliveryExtension = 'EMAIL'		THEN CASE WHEN EMAIL_RenderFormat = 'EXCELOPENXML' THEN 'EXCEL' ELSE EMAIL_RenderFormat END 
				WHEN DeliveryExtension = 'FileShare'	THEN CASE WHEN FILE_RENDER_FORMAT = 'EXCELOPENXML' THEN 'EXCEL' ELSE FILE_RENDER_FORMAT END 
				END AS RenderFormat
		, ScheduleDetails
		, LastRunDateTime
		, NextRunDateTime
		, LastStatus
FROM
(
	SELECT 	T.REPORT_NAME
			, T.REPORT_SERVER_PATH
			, T.Description	AS REPORT_DESCRIPTION
			, CASE WHEN EMAIL_TO_START = 0 THEN '' 
				ELSE SUBSTRING(T.ExtensionSettings, EMAIL_TO_START + LEN(@PARM_EMAIL_TO_START), CHARINDEX('</Value>', T.ExtensionSettings, EMAIL_TO_START) - EMAIL_TO_START - LEN(@PARM_EMAIL_TO_START)) END AS EMAIL_TO
			, CASE WHEN EMAIL_CC_START = 0 THEN '' 
				ELSE SUBSTRING(T.ExtensionSettings, EMAIL_CC_START + LEN(@PARM_EMAIL_CC_START), CHARINDEX('</Value>', T.ExtensionSettings, EMAIL_CC_START) - EMAIL_CC_START - LEN(@PARM_EMAIL_TO_START)) END AS EMAIL_CC
			, CASE WHEN IncludeReport_START = 0 THEN '' 
				ELSE SUBSTRING(T.ExtensionSettings, IncludeReport_START + LEN(@PARM_IncludeReport), CHARINDEX('</Value>', T.ExtensionSettings, IncludeReport_START) - IncludeReport_START - LEN(@PARM_IncludeReport)) END AS IncludeReport
			, CASE WHEN RenderFormat_START = 0 THEN '' 
				ELSE SUBSTRING(T.ExtensionSettings, RenderFormat_START + LEN(@PARM_RenderFormat), CHARINDEX('</Value>', T.ExtensionSettings, RenderFormat_START) - RenderFormat_START - LEN(@PARM_RenderFormat)) END AS EMAIL_RenderFormat
			--, CASE WHEN SUBJECT_START = 0 THEN '' 
			--	ELSE SUBSTRING(T.ExtensionSettings, SUBJECT_START + LEN(@PARM_Subject), CHARINDEX('</Value>', T.ExtensionSettings, SUBJECT_START) - SUBJECT_START - LEN(@PARM_Subject)) END AS 'SUBJECT'
			, CASE WHEN PATH_START = 0 THEN '' 
				ELSE SUBSTRING(T.ExtensionSettings, PATH_START + LEN(@PARM_PATH), CHARINDEX('</Value>', T.ExtensionSettings, PATH_START) - PATH_START - LEN(@PARM_PATH)) END AS 'PATH'
			, CASE WHEN FILENAME_START = 0 THEN '' 
				ELSE SUBSTRING(T.ExtensionSettings, FILENAME_START + LEN(@PARM_FILENAME), CHARINDEX('</Value>', T.ExtensionSettings, FILENAME_START) - FILENAME_START - LEN(@PARM_FILENAME)) END AS 'FILENAME'
			, CASE WHEN RENDER_FORMAT_START = 0 THEN '' 
				ELSE SUBSTRING(T.ExtensionSettings, RENDER_FORMAT_START + LEN(@PARM_RENDER_FORMAT), CHARINDEX('</Value>', T.ExtensionSettings, RENDER_FORMAT_START) - RENDER_FORMAT_START - LEN(@PARM_RENDER_FORMAT)) END AS FILE_RENDER_FORMAT
			, T.ScheduleDetails
			, T.LastRunDateTime
			, T.NextRunDateTime
			, T.LastStatus
			, T.DeliveryExtension
	FROM
	(
		SELECT	CAT.name	AS REPORT_NAME
				, CAT.Path	AS REPORT_SERVER_PATH
				, S.Description
				, CASE SCHED.recurrencetype 
					WHEN 1 THEN 'Once' 
					WHEN 3 THEN 
						CASE SCHED.daysinterval 
							WHEN 1 THEN 'Every day' 
							ELSE 'Every other ' + CAST(SCHED.daysinterval AS varchar) + ' day.' END 
					WHEN 4 THEN 
						CASE SCHED.daysofweek 
							WHEN 1		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Sunday' 
							WHEN 2		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Monday' 
							WHEN 4		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Tuesday' 
							WHEN 8		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Wednesday' 
							WHEN 16		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Thursday' 
							WHEN 32		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Friday' 
							WHEN 64		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Saturday' 
							WHEN 18	 	THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Monday, Thursday'
							WHEN 42		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Monday, Wednesday, and Friday' 
							WHEN 62		THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on Monday, Tuesday, Wednesday, Thursday and Friday' 
							WHEN 126	THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week from Monday to Saturday' 
							WHEN 127	THEN 'Every ' + CONVERT(VARCHAR(5), SCHED.weeksinterval) + ' week on every day' END 
					WHEN 5 THEN 
						CASE SCHED.daysofmonth 
							WHEN 1			THEN 'Day ' + '1'	+ ' of each month' 
							WHEN 2			THEN 'Day ' + '2'	+ ' of each month'
							WHEN 4			THEN 'Day ' + '3'	+ ' of each month' 
							WHEN 8			THEN 'Day ' + '4'	+ ' of each month' 
							WHEN 16			THEN 'Day ' + '5'	+ ' of each month' 
							WHEN 32			THEN 'Day ' + '6'	+ ' of each month' 
							WHEN 64			THEN 'Day ' + '7'	+ ' of each month' 
							WHEN 128		THEN 'Day ' + '8'	+ ' of each month' 
							WHEN 256		THEN 'Day ' + '9'	+ ' of each month' 
							WHEN 512		THEN 'Day ' + '10'	+ ' of each month' 
							WHEN 1024		THEN 'Day ' + '11'	+ ' of each month' 
							WHEN 2048		THEN 'Day ' + '12'	+ ' of each month' 
							WHEN 4096		THEN 'Day ' + '13'	+ ' of each month' 
							WHEN 8192		THEN 'Day ' + '14'	+ ' of each month' 
							WHEN 16384		THEN 'Day ' + '15'	+ ' of each month' 
							WHEN 32768		THEN 'Day ' + '16'	+ ' of each month' 
							WHEN 65536		THEN 'Day ' + '17'	+ ' of each month' 
							WHEN 131072		THEN 'Day ' + '18'	+ ' of each month' 
							WHEN 262144		THEN 'Day ' + '19'	+ ' of each month' 
							WHEN 524288		THEN 'Day ' + '20'	+ ' of each month' 
							WHEN 1048576	THEN 'Day ' + '21'	+ ' of each month'
							WHEN 2097152	THEN 'Day ' + '22'	+ ' of each month' 
							WHEN 4194304	THEN 'Day ' + '23'	+ ' of each month' 
							WHEN 8388608	THEN 'Day ' + '24'	+ ' of each month'
							WHEN 16777216	THEN 'Day ' + '25'	+ ' of each month' 
							WHEN 33554432	THEN 'Day ' + '26'	+ ' of each month' 
							WHEN 67108864	THEN 'Day ' + '27'	+ ' of each month'
							WHEN 134217728	THEN 'Day ' + '28'	+ ' of each month'
							WHEN 268435456	THEN 'Day ' + '29'	+ ' of each month' 
							WHEN 536870912	THEN 'Day ' + '30'	+' of each month' 
							WHEN 1073741824	THEN 'Day ' + '31'	+ ' of each month' END 
					WHEN 6 THEN 'The ' + 
						CASE SCHED.monthlyweek 
							WHEN 1 THEN 'first' 
							WHEN 2 THEN 'second' 
							WHEN 3 THEN 'third' 
							WHEN 4 THEN 'fourth' 
							WHEN 5 THEN 'last' 
							ELSE 'UNKNOWN' END 
						+ ' week of each month on ' 
						+ CASE SCHED.daysofweek
							WHEN 2 THEN 'Monday' 
							WHEN 4 THEN 'Tuesday' ELSE 'Unknown' END 
					ELSE 'Unknown' END
						+ ' at ' + LTRIM(RIGHT(CONVERT(varchar, SCHED.StartDate, 100), 7)) AS ScheduleDetails
				, CONVERT(DATETIME, CONVERT(VARCHAR, S.LastRunTime, 120)) AS LastRunDateTime
				, CONVERT(DATETIME, CONVERT(VARCHAR(8), SCH.next_run_date))
					+ CONVERT(DATETIME, LEFT(REPLICATE('0', 6 - LEN(SCH.next_run_time)) + CONVERT(VARCHAR, SCH.next_run_time), 2)  + ':' 
						+ SUBSTRING(REPLICATE('0', 6 - LEN(SCH.next_run_time)) + CONVERT(VARCHAR, SCH.next_run_time), 3, 2)) AS NextRunDateTime
				--, SCHED.NextRunTime AS NextRunDateTime
				, CASE WHEN CHARINDEX(@PARM_EMAIL_TO_START, S.ExtensionSettings, 1) = 0 THEN 0 ELSE CHARINDEX(@PARM_EMAIL_TO_START, S.ExtensionSettings, 1) END AS EMAIL_TO_START
				, CASE WHEN CHARINDEX(@PARM_EMAIL_CC_START, S.ExtensionSettings, 1) = 0 THEN 0 ELSE CHARINDEX(@PARM_EMAIL_CC_START, S.ExtensionSettings, 1) END AS EMAIL_CC_START
				, CASE WHEN CHARINDEX(@PARM_IncludeReport, S.ExtensionSettings, 1) = 0	THEN 0 ELSE CHARINDEX(@PARM_IncludeReport, S.ExtensionSettings, 1)	END AS IncludeReport_START
				, CASE WHEN CHARINDEX(@PARM_RenderFormat, S.ExtensionSettings, 1) = 0	THEN 0 ELSE CHARINDEX(@PARM_RenderFormat, S.ExtensionSettings, 1)	END AS RenderFormat_START
				, CASE WHEN CHARINDEX(@PARM_Subject, S.ExtensionSettings, 1) = 0		THEN 0 ELSE CHARINDEX(@PARM_Subject, S.ExtensionSettings, 1)		END AS SUBJECT_START
				, CASE WHEN CHARINDEX(@PARM_PATH, S.ExtensionSettings, 1) = 0			THEN 0 ELSE CHARINDEX(@PARM_PATH, S.ExtensionSettings, 1)			END AS PATH_START
				, CASE WHEN CHARINDEX(@PARM_FILENAME, S.ExtensionSettings, 1) = 0		THEN 0 ELSE CHARINDEX(@PARM_FILENAME, S.ExtensionSettings, 1)		END AS FILENAME_START
				, CASE WHEN CHARINDEX(@PARM_RENDER_FORMAT, S.ExtensionSettings, 1) = 0	THEN 0 ELSE CHARINDEX(@PARM_RENDER_FORMAT, S.ExtensionSettings, 1)	END AS RENDER_FORMAT_START
				, S.LastStatus
				, REPLACE(S.DeliveryExtension, 'Report Server ', '') AS DeliveryExtension
				, S.ExtensionSettings
		FROM ReportServer$ALPHA.dbo.subscriptions S
			INNER JOIN ReportServer$ALPHA.dbo.catalog CAT on CAT.ItemID = S.Report_OID
			INNER JOIN ReportServer$ALPHA.dbo.ReportSchedule RS ON RS.SubscriptionID = S.SubscriptionID
			INNER JOIN ReportServer$ALPHA.dbo.Schedule SCHED on SCHED.ScheduleID = RS.ScheduleID
			INNER JOIN msdb.dbo.sysjobs JOB ON JOB.[name] = CONVERT(VARCHAR(36), RS.ScheduleID)
			INNER JOIN msdb.dbo.sysjobschedules SCH ON SCH.job_id = JOB.job_id 
		WHERE NULLIF(SCHED.NextRunTime, 0) IS NOT NULL
	) T
) X
--WHERE (@PARM_STATUS = 0
--	OR ((LastStatus LIKE 'FAIL%' OR LastStatus LIKE '%not valid%')
--		AND @PARM_STATUS = 1))
--order by NextRunDateTime
ORDER BY X.REPORT_NAME
--	, X.REPORT_DESCRIPTION

