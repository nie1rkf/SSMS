
IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
			WHERE O.xtype IN ('U')  
				AND O.id = object_id(N'tempdb..#TBL_TEMP'))
DROP TABLE #TBL_TEMP;

CREATE TABLE #TBL_TEMP
(
	ORG2_ID					 VARCHAR(12)
	, ORG9_ID				 VARCHAR(12)
	, WO_No					 VARCHAR(20)
	, WO_Status				 VARCHAR(20)
	, NAV_StartDate			 DATETIME
	, NAV_EndDate			 DATETIME
	, Service_Order			 INT
	, SO_StartDate			 DATETIME
	, SO_EndDate			 DATETIME
	, BATCH_ID				 VARCHAR(20)
	, Source_Type			 VARCHAR(20)
	, Source_Detail			 VARCHAR(100)
	, Batch_StartDate		 DATETIME
	, Batch_EndDate			 DATETIME
	, QUEST_CT				 INT
)

DECLARE @VAR_CurrentUser	VARCHAR(20)
DECLARE @VAR_ServiceStart	DATETIME
DECLARE @VAR_ServiceEnd		DATETIME
DECLARE @VAR_ServiceType	VARCHAR(20)
DECLARE @VAR_Current_WO		VARCHAR(20)
DECLARE @VAR_ORG9			VARCHAR(12)
DECLARE @VAR_CT				INT
DECLARE @VAR_New_WO			VARCHAR(20)
DECLARE @VAR_RegionNo		VARCHAR(20)

SET @VAR_CurrentUser	= 'SVCDATA.ONCLEAR'
SET @VAR_ServiceStart	= CONVERT(DATETIME, DATEADD(DAY, 1, EOMONTH(CONVERT(DATETIME, CONVERT(DATE, GETDATE())), -1)))
SET @VAR_ServiceEnd		= CONVERT(DATETIME, EOMONTH(CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
SET @VAR_ServiceType	= 'PROSVCS'

--===============================================================================================================================
-- Walmart- Sams Club (163082)		- 19th of each month
-- Walmart – Corporate (281233)		- 19th of each month
-- Walmart – Vision (281501)		- 19th of each month
-- Walmart – Care Clinics (281683)	- 19th of each month
--===============================================================================================================================
IF DAY(GETDATE()) = 19
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	QO.OrgID				AS ORG2_ID
				, WOH.[Customer No_]	AS ORG9_ID
				, QO.WorkorderID		AS WO_No
				, CASE WHEN WOH.Reported = 1 AND WOH.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END AS WO_Status
				, WOH.[Service Start Date]	AS NAV_StartDate
				, WOH.[Service End Date]	AS NAV_EndDate
				, QO.QOrderID			AS Service_Order
				, QO.StartDate			AS SO_StartDate
				, QO.EndDate			AS SO_EndDate
				, B.BATCH_ID			AS BATCH_ID
				, B.Source_Type			AS Source_Type
				, B.Source_Detail		AS Source_Detail
				, B.Start				AS Batch_StartDate
				, B.Stop				AS Batch_EndDate
				, COALESCE(Q.QUEST_CT, 0) AS QUEST_CT
		FROM OnClear_Prod.dbo.QOrders QO
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.No_ = QO.WorkorderID COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.BATCH B
					INNER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(EMPLOYEE_ID) AS QUEST_CT
							FROM dbo.QUESTIONNAIRE
							GROUP BY BATCH_ID
						) Q ON Q.BATCH_ID = B.BATCH_ID
				ON B.WO_No = QO.WorkorderID
		WHERE CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN QO.StartDate AND QO.EndDate
			AND QO.Status = 'Submitted'
			AND S.WO_Status NOT IN ('LOST', 'CLOSED')
			AND QO.OrgID = '163082'
END
ELSE
--===============================================================================================================================
-- Prince William School (163642) - 27th of each month
--===============================================================================================================================
IF DAY(GETDATE()) = 27 
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	QO.OrgID				AS ORG2_ID
				, WOH.[Customer No_]	AS ORG9_ID
				, QO.WorkorderID		AS WO_No
				, CASE WHEN WOH.Reported = 1 AND WOH.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END AS WO_Status
				, WOH.[Service Start Date]	AS NAV_StartDate
				, WOH.[Service End Date]	AS NAV_EndDate
				, QO.QOrderID			AS Service_Order
				, QO.StartDate			AS SO_StartDate
				, QO.EndDate			AS SO_EndDate
				, B.BATCH_ID			AS BATCH_ID
				, B.Source_Type			AS Source_Type
				, B.Source_Detail		AS Source_Detail
				, B.Start				AS Batch_StartDate
				, B.Stop				AS Batch_EndDate
				, COALESCE(Q.QUEST_CT, 0) AS QUEST_CT
		FROM OnClear_Prod.dbo.QOrders QO
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.No_ = QO.WorkorderID COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.BATCH B
					INNER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(EMPLOYEE_ID) AS QUEST_CT
							FROM dbo.QUESTIONNAIRE
							GROUP BY BATCH_ID
						) Q ON Q.BATCH_ID = B.BATCH_ID
				ON B.WO_No = QO.WorkorderID
		WHERE CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN QO.StartDate AND QO.EndDate
			AND QO.Status = 'Submitted'
			AND S.WO_Status NOT IN ('LOST', 'CLOSED')
			AND QO.OrgID = '163642'
END
ELSE
BEGIN
	INSERT INTO #TBL_TEMP
		SELECT	QO.OrgID				AS ORG2_ID
				, WOH.[Customer No_]	AS ORG9_ID
				, QO.WorkorderID		AS WO_No
				, CASE WHEN WOH.Reported = 1 AND WOH.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END AS WO_Status
				, WOH.[Service Start Date]	AS NAV_StartDate
				, WOH.[Service End Date]	AS NAV_EndDate
				, QO.QOrderID			AS Service_Order
				, QO.StartDate			AS SO_StartDate
				, QO.EndDate			AS SO_EndDate
				, B.BATCH_ID			AS BATCH_ID
				, B.Source_Type			AS Source_Type
				, B.Source_Detail		AS Source_Detail
				, B.Start				AS Batch_StartDate
				, B.Stop				AS Batch_EndDate
				, COALESCE(Q.QUEST_CT, 0) AS QUEST_CT
		FROM OnClear_Prod.dbo.QOrders QO
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
				ON WOH.No_ = QO.WorkorderID COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN dbo.BATCH B
					INNER JOIN
						(
							SELECT	BATCH_ID
									, COUNT(EMPLOYEE_ID) AS QUEST_CT
							FROM dbo.QUESTIONNAIRE
							GROUP BY BATCH_ID
						) Q ON Q.BATCH_ID = B.BATCH_ID
				ON B.WO_No = QO.WorkorderID
		WHERE CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN QO.StartDate AND QO.EndDate
			AND QO.OrgID NOT IN ('100000', '100010', '163082', '163642')
			AND QO.Status = 'Submitted'
			AND S.WO_Status NOT IN ('LOST', 'CLOSED')
END

SELECT * FROM #TBL_TEMP

/*
--======================================================================================================================================
-- Roll the Navision WO Service Dates to the next month for any WO's with zero Questionnaires
--======================================================================================================================================
UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
SET [Service Start Date] = @VAR_ServiceStart
	, [Service End Date] = @VAR_ServiceEnd
WHERE No_ IN (SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP WHERE QUEST_CT = 0)

--	SELECT * FROM #TBL_TEMP WHERE WO_No = '468283'
--======================================================================================================================================
-- For Navision WO's with Questionnaires for the current month, update counts and place the WO as REPORTED
--======================================================================================================================================
DECLARE Cursor_WO cursor FOR
	SELECT	WO_No
			, ORG9_ID
			, SUM(QUEST_CT) AS QUEST_CT
	FROM #TBL_TEMP
	WHERE QUEST_CT > 0
		AND NAV_EndDate < CONVERT(DATETIME, EOMONTH(CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
		AND WO_Status <> 'REPORTED'
	GROUP BY WO_No
			, ORG9_ID

	OPEN Cursor_WO
	FETCH NEXT
	FROM Cursor_WO
	INTO @VAR_Current_WO, @VAR_ORG9, @VAR_CT

	-- Loop until no more records fetched
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		--========================================================================================================================================
		-- UPDATE Current WO
		--========================================================================================================================================
		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
		SET [No_ Serviced]		= @VAR_CT
			, invoice_ready		= @VAR_CT
			, [No_ Completed]	= @VAR_CT
		WHERE [Work Order No_]	= @VAR_Current_WO

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
		SET Requested = 1
			, date_requested = CONVERT(DATE, GETDATE()) 
			, Verbal = 1
			, date_verbal = CONVERT(DATE, GETDATE()) 
			, Booked = 1
			, date_booked = CONVERT(DATE, GETDATE()) 
			, Communicated = 1
			, date_communicated = CONVERT(DATE, GETDATE()) 
			, Serviced = 1
			, date_serviced = CONVERT(DATE, GETDATE()) 
			, Reported = 1
			, date_reported = CONVERT(DATE, GETDATE()) 
			, Status = 'REPORTED'
			, Status_Date = CONVERT(DATE, GETDATE()) 
			, Modified_By = 'v'
			, Modified_Date = CONVERT(DATE, GETDATE()) 
			, [Service End Date] = '12/31/2020'
		WHERE No_ = @VAR_Current_WO

		--========================================================================================================================================
		-- UPDATE Current Batches
		--========================================================================================================================================
		UPDATE B
		SET MOD_USR_NAME				= @VAR_CurrentUser
			, MOD_DATE_TIME				= GETDATE()
			, Resp_Clearance_Tests_Imported				= @VAR_CT
			, Resp_Clearance_Date_Imported				= @VAR_ServiceEnd
			, Resp_Clearance_Name_Importer				= 'ClearRvwTeam'
			, Resp_Clearance_Tests_Marked_For_Review	= @VAR_CT
			, Resp_Clearance_Date_Marked_For_Review		= @VAR_ServiceEnd
			, Resp_Clearance_Tests_Review_Completed		= @VAR_CT
			, Resp_Clearance_Date_Review_Completed		= @VAR_ServiceEnd
			, Resp_Clearance_Tests_Completed			= @VAR_CT
		FROM dbo.BATCH B
			INNER JOIN #TBL_TEMP T ON T.BATCH_ID = B.BATCH_ID
		WHERE B.WO_No = @VAR_Current_WO
			AND COALESCE(B.Resp_Clearance_Tests_Imported, 0) = 0
		
		--========================================================================================================================================
		-- Create new WO
		--========================================================================================================================================
		SET @VAR_RegionNo		= (SELECT region_no FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_Current_WO)

		-- dbo.[Examinetics$Work Order Header]
		PRINT 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
		-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
		EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9, @VAR_CurrentUser, @VAR_ServiceStart, @VAR_ServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_New_WO OUTPUT

		-- dbo.[Examinetics$Work Order Customers]
		-- Parameters WO_No, Customer No
		EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_New_WO, @VAR_ORG9 

		-- dbo.[Examinetics$Work Order Line]
		-- Parameters WO_No, Customer No, Product_Type, Product_No, Count 
		EXEC dbo.up_EXM_WorkorderLineInsert @VAR_New_WO, @VAR_ORG9, 'PANEL', '00024', 1

		UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
		SET	[No_ Serviced]	= 0
			, invoice_ready	= 0
		WHERE [Work Order No_] = @VAR_New_WO

		UPDATE OnClear_Prod.dbo.QOrders
		SET WorkorderID = @VAR_New_WO
		WHERE WorkorderID = @VAR_Current_WO

		PRINT @VAR_New_WO

		-- fetch next record
		FETCH NEXT
		FROM Cursor_WO
		INTO @VAR_Current_WO, @VAR_ORG9, @VAR_CT
	END

-- Release cursor
CLOSE Cursor_WO
DEALLOCATE Cursor_WO

--===================================================================================================================
--  Email to AR all WO's that are to be Invoiced along with a link to the report by WO #
--===================================================================================================================
--  DECLARE and set variables for email parameters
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

IF (SELECT DISTINCT 1 FROM #TBL_TEMP) > 0
	AND 
	EXISTS	(	SELECT	* 
				FROM dbo.EXM_QC_DESTINATION 
				WHERE Output_Server = @@SERVERNAME 
					AND Output_Name = @Output_Name 
					AND Output_Type = 'Email'
					AND GETDATE() BETWEEN Start_Date AND End_Date 
					AND Deleted = 0)
BEGIN
	SELECT	@EmailSubject = EmailSubject
			, @EmailTO = EmailTo
			, @EmailCC = EmailCC
			, @EmailBC = EmailBC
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
		+ N'<style>table,th,'
		+ N'td {padding: 5px; border: 1px solid black; border-collapse: collapse; font-family: Arial; text-align: center;}</style>'
		+ N'<H4>Below are ' + DATENAME(MONTH, DATEADD(MONTH, -1, GETDATE())) + '''s OnClear Workorder billing.</H4>'
		+ N'Click on the WO # for the detailed reporting'
		+ N'<table border="1">'
		+ N'<tr>'
		+ N'<th>Service Order</th>'
		+ N'<th>Facility</th>'
		+ N'<th>WO #</th>'
		+ N'</tr>'
		+ CAST ((SELECT	'vertical-align:top'	AS "@style",
							Service_Order		AS "td"	, '',
							ORG_NAME			AS "td"	, '',
							'<td><a href="http://mercator/ReportServer_ALPHA/Pages/ReportViewer.aspx?%2fPortal%2fMultiphasic%2fMP5010_Questionnarie_Billing_Summary&rs:Command=Render&PARM_EVENTID='+ T.WO_No + '">' + T.WO_No + '</a></td>'
				FROM 
				(
					SELECT DISTINCT T.Service_Order
							, O9.ORG_NAME
							, T.WO_No
					FROM #TBL_TEMP T
						INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
					WHERE QUEST_CT > 0
						AND NAV_EndDate < CONVERT(DATETIME, EOMONTH(CONVERT(DATETIME, CONVERT(DATE, GETDATE()))))
				)T	
				ORDER BY Service_Order
				FOR XML PATH('tr'), TYPE 
			) AS NVARCHAR(MAX))
		+ N'</table>';
		
		SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')

		--select @tableHTML
--END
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
END 
*/