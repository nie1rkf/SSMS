DECLARE @VAR_CurrentDate	DATETIME
DECLARE @VAR_PeriodNo		INT
DECLARE @VAR_PeriodStart	DATETIME
DECLARE @VAR_PeriodStop		DATETIME
DECLARE @VAR_CurrentPeriodName	VARCHAR(31)
DECLARE @VAR_NAVServiceStart	DATETIME
DECLARE @VAR_NAVServiceEnd		DATETIME

SET @VAR_CurrentDate		= DATEADD(WEEK, -1, CONVERT(DATETIME, CONVERT(DATE, GETDATE())))
SET @VAR_PeriodNo			= (SELECT DISTINCT AccountingPeriodNumber FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_PeriodStart		= (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_PeriodStop			= (SELECT DISTINCT AccountingPeriodStopDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_CurrentPeriodName	= (SELECT DISTINCT AccountingPeriodName FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_NAVServiceStart	= (SELECT DISTINCT CONVERT(VARCHAR(2), AccountingPeriodNumber) + '/1/' + CONVERT(VARCHAR(4), AccountingPeriodYear) FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = @VAR_CurrentDate)
SET @VAR_NAVServiceEnd		= CONVERT(DATETIME, EOMONTH(@VAR_NAVServiceStart))

IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	Sort		INT				
	, Source	VARCHAR(20)
	, WeekOf	VARCHAR(10)
	, Revenue	INT
	, Lost		INT
	, Cancelled	INT
)

INSERT INTO #TBL_TEMP
	SELECT	1 AS Sort
			, 'Van WOs' AS Source
			, CONVERT(VARCHAR(10), WeekOf, 101) AS WeekOf
			, SUM(CASE WHEN WO_Status NOT IN ('LOST', 'CANCELLED') THEN Revenue ELSE 0 END) AS Revenue
			, SUM(CASE WHEN WO_Status = 'LOST' THEN Revenue ELSE 0 END) AS Lost
			, SUM(CASE WHEN WO_Status = 'CANCELLED' THEN Revenue ELSE 0 END) AS Cancelled
	FROM
	(
		SELECT	'Van WOs' AS Source
				, WOH.No_ AS WO_No
				, DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_End_Date) + 1,  S.Service_End_Date) AS WeekOf
				, S.Service_End_Date
				, S.WO_Status
				, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0)) AS Revenue
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE (S.Service_Date BETWEEN @VAR_PeriodStart AND @VAR_PeriodStop
				AND (WOH.date_cancelled BETWEEN @VAR_PeriodStart AND @VAR_PeriodStop OR WOH.date_cancelled = '17530101')
				AND (WOH.date_lost BETWEEN @VAR_PeriodStart AND @VAR_PeriodStop OR WOH.date_lost = '17530101'))
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED')
			AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')
	) X
	WHERE X.Revenue > 0
	GROUP BY WeekOf

	UNION ALL
	SELECT 2 AS Sort
			, 'DATASVCS' AS Source
			, CONVERT(VARCHAR(10), WeekOf, 101) AS WeekOf
			, SUM(CASE WHEN WO_Status NOT IN ('LOST', 'CANCELLED') THEN Revenue ELSE 0 END) AS Revenue
			, SUM(CASE WHEN WO_Status = 'LOST' THEN Revenue ELSE 0 END) AS Lost
			, SUM(CASE WHEN WO_Status = 'CANCELLED' THEN Revenue ELSE 0 END) AS Cancelled
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, DATEADD(DAY, -DATEPART(WEEKDAY, S.Service_Start_Date) + 1,  S.Service_Start_Date) AS WeekOf
				, S.WO_Status
				, CONVERT(DEC(10,2), COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0)) AS Revenue
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
		WHERE (S.Service_Date BETWEEN @VAR_NAVServiceStart AND @VAR_NAVServiceEnd
				AND (WOH.date_cancelled BETWEEN @VAR_NAVServiceStart AND @VAR_NAVServiceEnd OR WOH.date_cancelled = '17530101')
				AND (WOH.date_lost BETWEEN @VAR_NAVServiceStart AND @VAR_NAVServiceEnd OR WOH.date_lost = '17530101'))
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED')
			AND WOH.service_type IN ('NESS','DATASVCS','OTHER')
	) X
	WHERE X.Revenue > 0
	GROUP BY WeekOf

	UNION ALL
	SELECT	3 AS Sort
			, 'OnLine' AS Source
			, CONVERT(VARCHAR(10), WeekOf, 101) AS WeekOf
			, SUM(CASE WHEN WO_Status NOT IN ('LOST', 'CANCELLED') THEN Revenue ELSE 0 END) AS Revenue
			, SUM(CASE WHEN WO_Status = 'LOST' THEN Revenue ELSE 0 END) AS Lost
			, SUM(CASE WHEN WO_Status = 'CANCELLED' THEN Revenue ELSE 0 END) AS Cancelled
	FROM
	(
		SELECT	WOH.No_ AS WO_No
				, WOH.[Service Start Date]
				, WOH.[Service End Date]
				, S.WO_Status
				, B1.WeekOf
				, B1.Clearance_CT
				, CONVERT(DEC(10,2), B1.Clearance_CT * WOL.Price) AS Revenue
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																		AND WOL.Type = 'PANEL'
																		AND WOL.No_ = '00024'
			INNER JOIN
				(
					SELECT	B.WO_No
							, CASE WHEN DATEADD(DAY, -DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) + 1, CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) < DATEADD(DAY, -DATEPART(WEEKDAY, @VAR_NAVServiceStart) + 1, @VAR_NAVServiceStart)
									THEN DATEADD(DAY, -DATEPART(WEEKDAY, @VAR_NAVServiceStart) + 1, @VAR_NAVServiceStart)
									ELSE DATEADD(DAY, -DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) + 1, CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) END AS WeekOf
							, SUM(C.Clearance_CT) AS Clearance_CT
					FROM dbo.BATCH B
						INNER JOIN
							(
								SELECT	Batch_ID
										, COUNT(*) Clearance_CT
								FROM dbo.EXM_Clearance
								GROUP BY Batch_ID
							) C ON C.Batch_ID = B.BATCH_ID
					GROUP BY B.WO_No
							, DATEADD(DAY, -DATEPART(WEEKDAY, CONVERT(DATETIME, CONVERT(DATE, B.Date_Created))) + 1, CONVERT(DATETIME, CONVERT(DATE, B.Date_Created)))
				) B1 ON B1.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		WHERE (S.Service_Date BETWEEN @VAR_NAVServiceStart AND @VAR_NAVServiceEnd
				AND (WOH.date_cancelled BETWEEN @VAR_NAVServiceStart AND @VAR_NAVServiceEnd OR WOH.date_cancelled = '17530101')
				AND (WOH.date_lost BETWEEN @VAR_NAVServiceStart AND @VAR_NAVServiceEnd OR WOH.date_lost = '17530101'))
			AND S.WO_Status NOT IN ('OPEN', 'VERBAL', 'REQUESTED')
			AND WOH.service_type IN ('PROSVCS')
	) X
	GROUP BY WeekOf

INSERT INTO #TBL_TEMP
	SELECT	Sort
			, 'Total' AS Source
			, 'Period ' + CONVERT(VARCHAR(2), @VAR_PeriodNo) AS WeekOf
			, SUM(Revenue)	AS Revenue
			, SUM(Lost)		AS Lost
			, SUM(Cancelled) AS Cancelled
	FROM #TBL_TEMP
	GROUP BY Sort


DECLARE @Output_Name		VARCHAR(50)
		, @EmailSubject		VARCHAR(255)
		, @EmailTO			VARCHAR(500)
		, @EmailCC			VARCHAR(500)
		, @EmailBC			VARCHAR(500)
		, @EmailProfileName	VARCHAR(255)
		, @EmailFrom		VARCHAR(255)
		, @EmailImportance	VARCHAR(40)
		, @EmailSensitivity VARCHAR(40)
		, @tableHTML		NVARCHAR(MAX)
		, @ReportCount		VARCHAR(40)

	SET @Output_Name = 'OnClear_Billing'
	SELECT	@EmailSubject = 'Clearance Revenue For ' + @VAR_CurrentPeriodName
			--, @EmailTO = 'randy.frain@examinetics.com'
			, @EmailTO = 'phillip.groves@examinetics.com'
			, @EmailCC = 'melinda.tiffany@examinetics.com;randy.frain@examinetics.com'
			, @EmailProfileName = EmailProfileName 
			, @EmailFrom = NULLIF(EmailFrom , 'Default')
			, @EmailImportance = EmailImportance 
			, @EmailSensitivity = EmailSensitivity 
	FROM dbo.EXM_QC_DESTINATION 
	WHERE Output_Server = @@SERVERNAME 
		AND Output_Name = @Output_Name
		AND Output_Type = 'Email'
		AND GETDATE() BETWEEN Start_Date AND End_Date 
		AND Deleted = 0  

		SET @tableHTML =
			+ N'<style>table'
			+ N'H4 {font-family: Arial; font-size: 100%;}'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<H4>Below is the current Clearance Revenue For ' + @VAR_CurrentPeriodName + '</H4>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>Source</b></td>'
			+ N'<td><b>WeekOf</b></td>'
			+ N'<td><b>Revenue</b></td>'
			+ N'<td><b>Lost</b></td>'
			+ N'<td><b>Cancelled</b></td>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
							WeekOf		AS "td"	, '',
							Source		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Revenue)		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Lost)		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Cancelled)	AS "td"	, ''
					FROM #TBL_TEMP
					WHERE Sort = 1
					ORDER BY Sort, WeekOf
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

			+ N'<tr>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
							WeekOf		AS "td"	, '',
							Source		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Revenue)		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Lost)		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Cancelled)	AS "td"	, ''
					FROM #TBL_TEMP
					WHERE Sort = 2
					ORDER BY Sort, WeekOf
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

			+ N'<tr>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'<td bgcolor= "Black"></td>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
							WeekOf		AS "td"	, '',
							Source		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Revenue)		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Lost)		AS "td"	, '',
							'$' + CONVERT(VARCHAR(20), Cancelled)	AS "td"	, ''
					FROM #TBL_TEMP
					WHERE Sort = 3
					ORDER BY Sort, WeekOf
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))

			+ N'</table>';
				
		SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')

		EXEC msdb.dbo.sp_send_dbmail 
			@profile_name = @EmailProfileName 
			, @recipients =  @EmailTO
			, @copy_recipients = @EmailCC
			, @blind_copy_recipients = @EmailBC
			, @from_address = @EmailFrom 
			, @subject = @EmailSubject
			, @body = @tableHTML
			, @body_format = 'HTML' 
			, @importance = @EmailImportance
			, @sensitivity = @EmailSensitivity
