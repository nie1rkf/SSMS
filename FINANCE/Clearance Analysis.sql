DECLARE @VAR_CurrentPeriodName	VARCHAR(31)
DECLARE @VAR_CurrentDate		DATETIME
DECLARE @VAR_PeriodServiceStart	DATETIME
DECLARE @VAR_NAVServiceStart	DATETIME
DECLARE @VAR_NAVServiceEnd		DATETIME

SET @VAR_CurrentDate		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
SET @VAR_CurrentPeriodName	= (SELECT DISTINCT AccountingPeriodName  FROM MIS_Reports.dbo.Tableau_DimDate WHERE FullDate = DATEADD(DAY, - DATEPART(WEEKDAY, @VAR_CurrentDate), @VAR_CurrentDate))
SET @VAR_PeriodServiceStart	= (SELECT DISTINCT AccountingPeriodStartDate FROM MIS_Reports.dbo.Tableau_DimDate WHERE AccountingPeriodName = @VAR_CurrentPeriodName)
SET @VAR_NAVServiceStart	= DATEADD(DAY, 1, CONVERT(DATETIME, EOMONTH(@VAR_CurrentDate, -1)))
SET @VAR_NAVServiceEnd		= CONVERT(DATETIME, EOMONTH(@VAR_CurrentDate))	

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
			+ N'<td><b>Clearance_Revenue</b></td>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
							Source		AS "td"	, '',
							Clearance_Revenue	AS "td"	, ''
					FROM 
					(
						SELECT	'Van WOs' AS Source
								, '$' + CONVERT(VARCHAR(20), CONVERT(DEC(10,2), SUM(COALESCE(MIS_Reports.dbo.uf_NAV_WO_RPRRevenue_Clearance(WOH.No_, 'OPEN', NULL, 'CLEAR'), 0)))) AS Clearance_Revenue
						FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
						WHERE S.Service_Date BETWEEN @VAR_PeriodServiceStart AND @VAR_CurrentDate
							AND S.WO_Status NOT IN ('OPEN', 'REQUESTED', 'VERBAL', 'LOST', 'CANCELLED')
							AND WOH.service_type IN ('AUDIO', 'MMP', 'XRAY')

						UNION ALL
						SELECT	'OnLine' AS Source
								, '$' + CONVERT(VARCHAR(20), SUM((COALESCE(Q.QUEST_CT, 0) * CONVERT(DEC(10,2), COALESCE(WOL.Price, 0))))) AS Clearance_Revenue
						FROM OnClear_Prod.dbo.QOrders QO
							INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = QO.WorkorderID COLLATE Latin1_General_100_CI_AS
							LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = QO.WorkorderID COLLATE Latin1_General_100_CI_AS
																						AND WOL.Type = 'PANEL'
																						AND WOL.No_ = '00024'
							LEFT OUTER JOIN
								(
									SELECT	WorkorderID
											, MAX(EndDate) AS MAX_SO_EndDate
									FROM OnClear_Prod.dbo.QOrders
									GROUP BY WorkorderID
								) M ON M.WorkorderID = QO.WorkorderID
							LEFT OUTER JOIN dbo.BATCH B
									INNER JOIN
										(
											SELECT	BATCH_ID
													, COUNT(EMPLOYEE_ID) AS QUEST_CT
											FROM dbo.QUESTIONNAIRE
											GROUP BY BATCH_ID
										) Q ON Q.BATCH_ID = B.BATCH_ID
								ON B.WO_No = QO.WorkorderID
									AND REPLACE(B.Source_Detail, 'OnClear SO: ', '') = CONVERT(VARCHAR(20), QO.QOrderID)
						WHERE (DATEADD(MONTH, -1, @VAR_NAVServiceStart) BETWEEN QO.StartDate AND M.MAX_SO_EndDate
								OR CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -1, @VAR_NAVServiceEnd))) BETWEEN QO.StartDate AND M.MAX_SO_EndDate)
							AND QO.OrgID NOT IN ('100000', '100010', '239097', '249349') 
							AND QO.Status = 'Submitted'
							AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
							AND COALESCE(Q.QUEST_CT, 0) > 0
					)T	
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

