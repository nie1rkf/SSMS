USE [DataPipe_PROD]
GO

/****** Object:  StoredProcedure [dbo].[up_EXM_OnClear_WO_Processing]    Script Date: 2/13/2026 8:06:52 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/*

-- ======================================================================================================================
-- Author:		Randy Frain
-- Create date: 2/13/2026
-- Description:	Stored procedure to process OnClear WOs and Inform CINTAS WOs each week send email to Accounts Receivable
-- ======================================================================================================================
CREATE PROCEDURE [dbo].[up_EXM_OnClear_WO_Processing_CINTAS]
AS
BEGIN
	SET NOCOUNT ON;
*/

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TEMP'))
	DROP TABLE #TBL_TEMP;

	CREATE TABLE #TBL_TEMP
	(
		ORG2_ID					VARCHAR(12)
		, ORG9_ID				VARCHAR(12)
		, WO_No					VARCHAR(20)
		, WO_Status				VARCHAR(20)
		, NAV_StartDate			DATETIME
		, NAV_EndDate			DATETIME
		, Service_Order			INT
		, SO_StartDate			DATETIME
		, SO_EndDate			DATETIME
		, MAX_SO_EndDate		DATETIME
		, BATCH_ID				VARCHAR(20)
		, Source_Type			VARCHAR(20)
		, Source_Detail			VARCHAR(100)
		, Batch_StartDate		DATETIME
		, Batch_EndDate			DATETIME
		, QUEST_CT				INT
		, WOL_Price				DEC(10,2)
		, TerminateThisMonth	INT
		, TerminateNextMonth	INT
		, Credit_Hold			INT
	)

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_NOCONTRACTPRICING'))
	DROP TABLE #TBL_NOCONTRACTPRICING;

	CREATE TABLE #TBL_NOCONTRACTPRICING
	(
		WO_No			VARCHAR(20)
		, WOContract	VARCHAR(20)
	)

	DECLARE @VAR_CurrentUser	VARCHAR(20)
	DECLARE @VAR_CurrentDate	DATETIME
	DECLARE @VAR_NAVServiceStart	DATETIME
	DECLARE @VAR_NAVServiceEnd		DATETIME
	DECLARE @VAR_NAVServiceStartLastMonth	DATETIME
	DECLARE @VAR_NAVServiceEndLastMonth		DATETIME
	DECLARE @VAR_ServiceType	VARCHAR(20)
	DECLARE @VAR_Current_WO		VARCHAR(20)
	DECLARE @VAR_ORG9			VARCHAR(12)
	DECLARE @TerminateThisMonth	INT
	DECLARE @Credit_Hold		INT
	DECLARE @VAR_CT				INT
	DECLARE @VAR_New_WO			VARCHAR(20)
	DECLARE @VAR_RegionNo		VARCHAR(20)

	SET @VAR_CurrentUser	= 'RHOLLEY'
	SET @VAR_CurrentDate	= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
	SET @VAR_ServiceType	= 'PROSVCS'

	SET @VAR_NAVServiceStart	= DATEADD(DAY, 1, CONVERT(DATETIME, EOMONTH(@VAR_CurrentDate, -1)))
	SET @VAR_NAVServiceEnd		= CONVERT(DATETIME, EOMONTH(@VAR_CurrentDate))	
	SET @VAR_NAVServiceStartLastMonth	= DATEADD(MONTH, -1, @VAR_NAVServiceStart)
	SET @VAR_NAVServiceEndLastMonth		= CONVERT(DATETIME, EOMONTH(@VAR_CurrentDate, -1))	

	--SELECT @VAR_NAVServiceStart as VAR_NAVServiceStart, @VAR_NAVServiceEnd as VAR_NAVServiceEnd
	--		, @VAR_NAVServiceStartLastMonth as VAR_NAVServiceStartLastMonth, @VAR_NAVServiceEndLastMonth as VAR_NAVServiceEndLastMonth

	--INSERT INTO #TBL_TEMP
		SELECT	QO.OrgID				AS ORG2_ID
				, WOH.[Customer No_]	AS ORG9_ID
				, QO.WorkorderID		AS WO_No
				, S.WO_Status			AS WO_Status
				, WOH.[Service Start Date]	AS NAV_StartDate
				, WOH.[Service End Date]	AS NAV_EndDate
				, WOH.service_type		AS Service_Type
				, QO.QOrderID			AS Service_Order
				, QO.StartDate			AS SO_StartDate
				, QO.EndDate			AS SO_EndDate
				, M.MAX_SO_EndDate		AS MAX_SO_EndDate
				, B.BATCH_ID			AS BATCH_ID
				, B.Source_Type			AS Source_Type
				, B.Source_Detail		AS Source_Detail
				, B.Start				AS Batch_StartDate
				, B.Stop				AS Batch_EndDate
				, COALESCE(Q.QUEST_CT, 0) AS QUEST_CT
				, CONVERT(DEC(10,2), COALESCE(WOL.Price, 0)) AS WOL_Price
				, CASE WHEN M.MAX_SO_EndDate < @VAR_NAVServiceStart THEN 1 ELSE 0 END AS TerminateThisMonth
				, CASE WHEN M.MAX_SO_EndDate >= @VAR_NAVServiceStart and M.MAX_SO_EndDate <= @VAR_NAVServiceEnd THEN 1 ELSE 0 END AS TerminateNextMonth
				, CASE WHEN CUS.[Credit Limit (LCY)] <> 0 THEN 1 ELSE 0 END AS Credit_Hold
		FROM OnClear_Prod.dbo.QOrders QO
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUS ON CUS.No_ = WOH.[Customer No_]
					LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																				AND ((WOL.Type = 'PANEL' AND WOL.No_ = '00024')
																					OR (WOL.Type = 'TEST' AND WOL.No_ = '1720'))
				ON WOH.No_ = QO.WorkorderID COLLATE Latin1_General_100_CI_AS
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
		WHERE WOH.Source = 'CINTAS'
			AND WOH.service_type = 'PROSVCS'
			AND (@VAR_NAVServiceStartLastMonth BETWEEN QO.StartDate AND M.MAX_SO_EndDate 
				OR @VAR_NAVServiceEndLastMonth BETWEEN QO.StartDate AND M.MAX_SO_EndDate)
			--AND (WOH.[Service Start Date] = @VAR_NAVServiceStartLastMonth 
			--AND WOH.[Service End Date] = @VAR_NAVServiceEndLastMonth)
		--	AND QO.OrgID NOT IN ('100000', '100010', '239097', '249349') 
		--	------ Finishing Trade & Int’l Union of Allied Trades (They are billed ahead, Russ will deal with them)
			AND QO.Status = 'Submitted'
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
			AND CASE WHEN WOH.Reported = 1 AND WOH.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END <> 'REPORTED'
		--	AND (QO.OrgID = @PARM_CLIENTID OR (QO.OrgID NOT IN ('163082', '163642', '163882') AND @PARM_CLIENTID = 'STANDARD'))

			--select * FROM #TBL_TEMP
/*
	--======================================================================================================================================
	-- Place the WO status to COMMUNICATED
	--======================================================================================================================================
	UPDATE WOH
	SET [Open] = 0
		, Requested = 1
		, date_requested	= COALESCE(NULLIF(date_requested, '17530101'), CONVERT(DATE, GETDATE())) 
		, Verbal			= 1
		, date_verbal		= COALESCE(NULLIF(date_verbal, '17530101'), CONVERT(DATE, GETDATE())) 
		, Booked			= 1
		, date_booked		= COALESCE(NULLIF(date_booked, '17530101'), CONVERT(DATE, GETDATE())) 
		, Communicated		= 1
		, date_communicated = COALESCE(NULLIF(date_communicated, '17530101'), CONVERT(DATE, GETDATE())) 
		, Status			= 'COMMUNICATED'
		, Status_Date		= CONVERT(DATE, GETDATE()) 
		, Modified_By		= 'AutoOnClear'
		, Modified_Date		= CONVERT(DATE, GETDATE()) 
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
		INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
	WHERE WOH.No_ IN (SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS FROM #TBL_TEMP)
		AND S.WO_Status <> 'SCHEDULED'

	--===============================================================================================================================================
	-- CLOSE Navision WOs if they Terminate this month and have zero Questionnaires.  
	UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
	SET [Open] = 0
		, Requested = 1
		, date_requested	= COALESCE(NULLIF(date_requested, '17530101'), CONVERT(DATE, GETDATE())) 
		, Verbal			= 1
		, date_verbal		= COALESCE(NULLIF(date_verbal, '17530101'), CONVERT(DATE, GETDATE())) 
		, Booked			= 1
		, date_booked		= COALESCE(NULLIF(date_booked, '17530101'), CONVERT(DATE, GETDATE())) 
		, Communicated		= 1
		, date_communicated = COALESCE(NULLIF(date_communicated, '17530101'), CONVERT(DATE, GETDATE())) 
		, Serviced			= 1
		, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
		, Reported			= 1
		, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
		, Closed			= 1
		, date_closed		= COALESCE(NULLIF(date_closed, '17530101'), CONVERT(DATE, GETDATE())) 
		, Status			= 'CLOSED'
		, Status_Date		= CONVERT(DATE, GETDATE()) 
		, Modified_By		= 'AutoOnClear'
		, Modified_Date		= CONVERT(DATE, GETDATE()) 
	WHERE No_ IN (	SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS 
					FROM #TBL_TEMP 
					WHERE TerminateThisMonth = 1 AND QUEST_CT = 0)

	--===============================================================================================================================================
	-- Roll the Navision WO Service Dates to the next month for any WO's if they are NOT Terminated this month with zero Questionnaires and are not in Credit Hold
	UPDATE WOH
	SET [Service Start Date] = @VAR_NAVServiceStart
		, [Service End Date] = @VAR_NAVServiceEnd
		, Modified_By		= 'AutoOnClear'
		, Modified_Date		= CONVERT(DATE, GETDATE()) 
	FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
		INNER JOIN
			(
				SELECT	WO_No
				FROM #TBL_TEMP
				WHERE TerminateThisMonth = 0 
					AND Credit_Hold = 0
				GROUP BY WO_No
				HAVING SUM(QUEST_CT) = 0
			) T ON T.WO_No = WOH.No_ COLLATE Latin1_General_100_CI_AS
		WHERE ([Service Start Date] <> @VAR_NAVServiceStart
			OR  [Service End Date] <> @VAR_NAVServiceEnd)

	--======================================================================================================================================
	-- Update the service date in the Navision WO to the correct start and end service dates if not correct
	--======================================================================================================================================
	UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
	SET [Service Start Date] = @VAR_NAVServiceStartLastMonth
		, [Service End Date] = @VAR_NAVServiceEndLastMonth
		, Modified_By		= 'AutoOnClear'
		, Modified_Date		= CONVERT(DATE, GETDATE()) 
	WHERE No_ IN (	SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS 
					FROM #TBL_TEMP 
					WHERE QUEST_CT > 0 
						AND (NAV_StartDate <> @VAR_NAVServiceStartLastMonth 
							OR NAV_EndDate <> @VAR_NAVServiceEndLastMonth))

	UPDATE #TBL_TEMP 
	SET NAV_StartDate = @VAR_NAVServiceStartLastMonth
		, NAV_EndDate = @VAR_NAVServiceEndLastMonth
	WHERE QUEST_CT > 0 
		AND (NAV_StartDate <> @VAR_NAVServiceStartLastMonth 
			OR NAV_EndDate <> @VAR_NAVServiceEndLastMonth)

	--======================================================================================================================================
	-- For Navision WO's with Questionnaires for the current month, update counts and place the WO as REPORTED
	--======================================================================================================================================
	DECLARE Cursor_WO cursor FOR
		SELECT	WO_No
				, ORG9_ID
				, TerminateThisMonth
				, Credit_Hold
				, SUM(QUEST_CT) AS QUEST_CT
		FROM #TBL_TEMP
		GROUP BY WO_No
				, ORG9_ID
				, TerminateThisMonth
				, Credit_Hold
		HAVING SUM(QUEST_CT) > 0

		OPEN Cursor_WO
		FETCH NEXT
		FROM Cursor_WO
		INTO @VAR_Current_WO, @VAR_ORG9, @TerminateThisMonth, @Credit_Hold, @VAR_CT

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN

			--========================================================================================================================================
			-- UPDATE Current WO
			--========================================================================================================================================
			UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
			SET	[No_ Scheduled]		= @VAR_CT
				, [No_ Serviced]	= @VAR_CT
				, invoice_ready		= @VAR_CT
				, [No_ Completed]	= @VAR_CT
				, Amount			= Price * @VAR_CT
			WHERE [Work Order No_]	= @VAR_Current_WO

			UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
			SET [Open]				= 0
				, Requested			= 1
				, date_requested	= COALESCE(NULLIF(date_requested, '17530101'), CONVERT(DATE, GETDATE())) 
				, Verbal			= 1
				, date_verbal		= COALESCE(NULLIF(date_verbal, '17530101'), CONVERT(DATE, GETDATE())) 
				, Booked			= 1
				, date_booked		= COALESCE(NULLIF(date_booked, '17530101'), CONVERT(DATE, GETDATE())) 
				, Communicated		= 1
				, date_communicated	= COALESCE(NULLIF(date_communicated, '17530101'), CONVERT(DATE, GETDATE())) 
				, Serviced			= 1
				, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
				, Reported			= 1
				, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
				, Status			= 'REPORTED'
				, Status_Date		= CONVERT(DATE, GETDATE()) 
				, Modified_By		= 'AutoOnClear'
				, Modified_Date		= CONVERT(DATE, GETDATE()) 
			WHERE No_ = @VAR_Current_WO

			--========================================================================================================================================
			-- UPDATE Current Batches
			--========================================================================================================================================
			UPDATE B
			SET B.MOD_USR_NAME								= @VAR_CurrentUser
				, B.MOD_DATE_TIME							= GETDATE()
				, B.Date_Received_DCP						= CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -1, @VAR_NAVServiceEnd)))
				, B.Resp_Clearance_Tests_Imported			= T.QUEST_CT
				, B.Resp_Clearance_Date_Imported			= CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -1, @VAR_NAVServiceEnd)))
				, B.Resp_Clearance_Name_Importer			= 'ClearRvwTeam'
				, B.Resp_Clearance_Tests_Marked_For_Review	= T.QUEST_CT
				, B.Resp_Clearance_Date_Marked_For_Review	= CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -1, @VAR_NAVServiceEnd)))
				, B.Resp_Clearance_Tests_Review_Completed	= T.QUEST_CT
				, B.Resp_Clearance_Date_Review_Completed	= CONVERT(DATETIME, EOMONTH(DATEADD(MONTH, -1, @VAR_NAVServiceEnd)))
				, B.Resp_Clearance_Tests_Completed			= T.QUEST_CT
			FROM dbo.BATCH B
				INNER JOIN #TBL_TEMP T ON T.BATCH_ID = B.BATCH_ID
			WHERE B.WO_No = @VAR_Current_WO
	
			IF @TerminateThisMonth = 0 AND @Credit_Hold = 0
			BEGIN
				--========================================================================================================================================
				-- Create new WO
				--========================================================================================================================================
				SET @VAR_RegionNo		= (SELECT region_no FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WHERE No_ = @VAR_Current_WO)

				-- dbo.[Examinetics$Work Order Header]
				PRINT 'Create WO in [Examinetics$Work Order Header] ' + CONVERT(VARCHAR(27), GETDATE()) 
				-- Parameters Customer No, Account Administrator, Service Start Date, Service End Date, Service Type, Region No
				EXEC dbo.up_EXM_WorkorderInsert @VAR_ORG9, @VAR_CurrentUser, @VAR_NAVServiceStart, @VAR_NAVServiceEnd, @VAR_ServiceType, @VAR_RegionNo, @WO_No = @VAR_New_WO OUTPUT

				-- dbo.[Examinetics$Work Order Customers]
				-- Parameters WO_No, Customer No
				EXEC dbo.up_EXM_WorkorkorderCustomerInsert @VAR_New_WO, @VAR_ORG9 

				-- dbo.[Examinetics$Work Order Line]
				-- Parameters WO_No, Customer No, Product_Type, Product_No, Count 
				EXEC dbo.up_EXM_WorkorderLineInsert @VAR_New_WO, @VAR_ORG9, 'PANEL', '00024', 1

				-- Update # Serviced and Invoice Ready to 0
				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
				SET	[No_ Serviced]	= 0
					, invoice_ready	= 0
				WHERE [Work Order No_] = @VAR_New_WO

				-- Place the WO status to COMMUNICATED
				UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
				SET [Open] = 0
					, Requested = 1
					, date_requested = CONVERT(DATE, GETDATE()) 
					, Verbal = 1
					, date_verbal = CONVERT(DATE, GETDATE()) 
					, Booked = 1
					, date_booked = CONVERT(DATE, GETDATE()) 
					, Communicated = 1
					, date_communicated = CONVERT(DATE, GETDATE()) 
					, Status = 'COMMUNICATED'
					, Status_Date = CONVERT(DATE, GETDATE()) 
					, Modified_By = 'AutoOnClear'
					, Modified_Date = CONVERT(DATE, GETDATE()) 
				WHERE No_ =	@VAR_New_WO

				-- UPDATE the WO # in the OnClear_Prod.dbo.QOrders table
				UPDATE OnClear_Prod.dbo.QOrders
				SET WorkorderID = @VAR_New_WO
				WHERE WorkorderID = @VAR_Current_WO

				PRINT @VAR_New_WO
			END

			-- fetch next record
			FETCH NEXT
			FROM Cursor_WO
			INTO @VAR_Current_WO, @VAR_ORG9, @TerminateThisMonth, @Credit_Hold, @VAR_CT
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

	IF EXISTS (SELECT DISTINCT 1 FROM #TBL_TEMP WHERE QUEST_CT > 0)
		AND 
		EXISTS	(	SELECT	* 
					FROM dbo.EXM_QC_DESTINATION 
					WHERE Output_Server = @@SERVERNAME 
						AND Output_Name = @Output_Name 
						AND Output_Type = 'Email'
						AND GETDATE() BETWEEN Start_Date AND End_Date 
						AND Deleted = 0)
	BEGIN
		SELECT	@EmailSubject = CASE	WHEN @PARM_CLIENTID = '163082' THEN DATENAME(MONTH, GETDATE()) + '''s ' + EmailSubject + ' (Walmart)'
										WHEN @PARM_CLIENTID = '163642' THEN DATENAME(MONTH, GETDATE()) + '''s ' + EmailSubject + ' (Prince William School)'
										WHEN @PARM_CLIENTID = '163882' THEN DATENAME(MONTH, GETDATE()) + '''s ' + EmailSubject + ' (Asbury Communities)'
										ELSE DATENAME(MONTH, DATEADD(MONTH, -1, GETDATE())) + '''s ' + EmailSubject END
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

		--============================================================================================================================================
		-- HTML to create email for Accounts Receivable
		--============================================================================================================================================
		SET @tableHTML =
			+ N'<style>table'
			+ N'H4 {font-family: Arial; font-size: 100%;}'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<H4>Below are ' + CASE WHEN DAY(GETDATE()) IN (19, 27) THEN DATENAME(MONTH, GETDATE()) ELSE DATENAME(MONTH, DATEADD(MONTH, -1, GETDATE())) END + '''s OnClear Workorder billing.</H4>'
			+ N'<p><b>Total # Work Orders = ' + (SELECT CONVERT(VARCHAR(20), COUNT(DISTINCT WO_No)) FROM (SELECT WO_No FROM #TBL_TEMP GROUP BY WO_No HAVING SUM(QUEST_CT) > 0) X) + '<br>'
			+ N'Total # Questionnaires = ' + (SELECT CONVERT(VARCHAR(20), SUM(QUEST_CT)) FROM (SELECT WO_No, SUM(QUEST_CT) AS QUEST_CT FROM #TBL_TEMP GROUP BY WO_No HAVING SUM(QUEST_CT) > 0) X) + '<br>'
			+ N'Total OnClear Revenue = $' + (SELECT CONVERT(VARCHAR(20), CONVERT(INT, SUM(OnClear_Rev))) FROM (SELECT WO_No, ROUND(SUM(QUEST_CT) * WOL_Price, 0) AS OnClear_Rev FROM #TBL_TEMP GROUP BY WO_No, WOL_Price	HAVING SUM(QUEST_CT) > 0) X) + '</b></p>'
			+ N'<table>'
			+ N'<tr>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Click on the WO # for the detailed reporting</th>'
			+ N'</tr>'
			+ N'</table>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>Service Order</b></td>'
			+ N'<td><b>Facility</b></td>'
			+ N'<td><b># Tests</b></td>'
			+ N'<td><b>Revenue</b></td>'
			+ N'<td><b>WO #</b></th>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
								Service_Order		AS "td"	, '',
								ORG_NAME			AS "td"	, '',
								QUEST_CT			AS "td"	, '',
								OnClear_Rev			AS "td"	, '',
								'<td><a href="http://mercator/ReportServer_ALPHA/Pages/ReportViewer.aspx?%2fPortal%2fMultiphasic%2fMP5010_Questionnarie_Billing_Summary&rs:Command=Render&PARM_EVENTID='+ T.WO_No + '">' + T.WO_No + '</a></td>'
					FROM 
					(
						SELECT  DISTINCT
								STUFF((	SELECT DISTINCT ', ' + CONVERT(VARCHAR(10), Service_Order)
										FROM #TBL_TEMP 
										WHERE WO_No = T.WO_No FOR XML PATH('')),1,1,'') AS Service_Order
								, O9.ORG_NAME
								, T.WO_No
								, C.QUEST_CT
								, '$' + CONVERT(VARCHAR(20), C.OnClear_Rev) AS OnClear_Rev
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.ORG9_ID
							INNER JOIN
								(
									SELECT	WO_No
											, SUM(QUEST_CT) AS QUEST_CT
											, ROUND(SUM(QUEST_CT) * WOL_Price, 0) AS OnClear_Rev
									FROM #TBL_TEMP
									GROUP BY WO_No
											, WOL_Price
									HAVING SUM(QUEST_CT) > 0
								) C ON C.WO_No = T.WO_No
					)T	
					ORDER BY WO_No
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
	END
	--============================================================================================================================================
	-- HTML to create email for Service Orders that have expired the month or set to expire next month
	--============================================================================================================================================
	IF EXISTS (SELECT DISTINCT 1 FROM #TBL_TEMP WHERE TerminateThisMonth = 1)
	BEGIN
		SET @tableHTML =
			+ N'<style>table'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<p style="font-family:Arial;font-size: 90%;"><b>Below are Service Orders that have expired this month or set to expire next month.</b></p>'
			+ N'<table>'
			+ N'<tr>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Service Orders that expired last month</th>'
			+ N'</tr>'
			+ N'</table>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>Client</b></td>'
			+ N'<td><b>Facility</b></td>'
			+ N'<td><b>WO #</b></td>'
			+ N'<td><b>Service Order</b></td>'
			+ N'<td><b>Start Date</b></th>'
			+ N'<td><b>End Date</b></th>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
								ORG2_NAME			AS "td"	, '',
								ORG9_NAME			AS "td"	, '',
								WO_No				AS "td"	, '',
								Service_Order		AS "td"	, '',
								SO_StartDate		AS "td"	, '',
								SO_EndDate			AS "td"	, ''
					FROM 
					(
						SELECT DISTINCT 1 AS PK
								, O.COMPANY_NAME AS ORG2_NAME
								, O.ORG_NAME AS ORG9_NAME
								, T.WO_No
								, T.Service_Order
								, CONVERT(VARCHAR(10), T.SO_StartDate, 101) AS SO_StartDate
								, CONVERT(VARCHAR(10), T.SO_EndDate, 101)  AS SO_EndDate
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG9_ID
						WHERE TerminateThisMonth = 1
					)T	
					ORDER BY ORG2_NAME, ORG9_NAME
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'
			+ N'<table>'
			+ N'<p>&nbsp</p>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Service Orders that are set to expire next month</th>'
			+ N'</tr>'
			+ N'</table>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>Client</b></td>'
			+ N'<td><b>Facility</b></td>'
			+ N'<td><b>WO #</b></td>'
			+ N'<td><b>Service Order</b></td>'
			+ N'<td><b>Start Date</b></th>'
			+ N'<td><b>End Date</b></th>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
								ORG2_NAME			AS "td"	, '',
								ORG9_NAME			AS "td"	, '',
								WO_No				AS "td"	, '',
								Service_Order		AS "td"	, '',
								SO_StartDate		AS "td"	, '',
								SO_EndDate			AS "td"	, ''
					FROM 
					(
						SELECT DISTINCT 1 AS PK
								, O.COMPANY_NAME AS ORG2_NAME
								, O.ORG_NAME AS ORG9_NAME
								, T.WO_No
								, T.Service_Order
								, CONVERT(VARCHAR(10), T.SO_StartDate, 101) AS SO_StartDate
								, CONVERT(VARCHAR(10), T.SO_EndDate, 101)  AS SO_EndDate
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG9_ID
						WHERE TerminateNextMonth = 1
					)T	
					ORDER BY ORG2_NAME, ORG9_NAME
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'

			SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				--, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = 'OnClear Service Orders Set To Expire'
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END 

	--==========================================================================================================================================================
	-- Check for panel 00024 in the contract and send email
	--==========================================================================================================================================================
	INSERT INTO #TBL_NOCONTRACTPRICING
		SELECT DISTINCT WOH.No_ AS WO_No
				, MIS_Reports.dbo.uf_NAV_Contract_ForDate(QO.OrgID, GETDATE()) AS WOContract
		FROM OnClear_Prod.dbo.QOrders QO
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH 
					INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_No = WOH.No_
					LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																				AND WOL.Type = 'PANEL'
																				AND WOL.No_ = '00024'
				ON WOH.No_ = QO.WorkorderID COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN EXM_NAVISION.dbo.Examinetics$Pricing P ON P.contract_no = WOH.Contract_No
																	AND P.type = WOL.Type
																	AND P.product_no = WOL.No_
			LEFT OUTER JOIN
				(
					SELECT	WorkorderID
							, MAX(EndDate) AS MAX_SO_EndDate
					FROM OnClear_Prod.dbo.QOrders
					GROUP BY WorkorderID
				) M ON M.WorkorderID = QO.WorkorderID
		WHERE CONVERT(DATETIME, CONVERT(DATE, GETDATE())) BETWEEN QO.StartDate AND M.MAX_SO_EndDate
			AND QO.OrgID NOT IN ('100000', '100010', '239097', '249349') 
			-- Walmart, Prince William, Finishing Trade & Int’l Union of Allied Trades (They are billed ahead, Russ will deal with them)
			AND QO.Status = 'Submitted'
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
			AND CASE WHEN WOH.Reported = 1 AND WOH.Closed = 0 THEN 'REPORTED' ELSE S.WO_Status END <> 'REPORTED'
			AND WOL.Price = 0

	IF EXISTS (SELECT DISTINCT 1 FROM #TBL_NOCONTRACTPRICING)
	BEGIN
		SET @tableHTML =
			+ N'<style>table'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<p style="font-family:Arial;font-size: 90%;"><b>Below are Workorders that do not have a pricing or PANEL 00024 is not in the customer''s contract.</b></p>'
			+ N'<table>'
			+ N'<tr>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Workorders With No Pricing</th>'
			+ N'</tr>'
			+ N'</table>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>WO #</b></td>'
			+ N'<td><b>Contract #</b></td>'
			+ N'</tr>'
			+ CAST ((	SELECT	'vertical-align:top'	AS "@style",
								WO_No					AS "td"	, '',
								WOContract				 AS "td"	, ''
						FROM #TBL_NOCONTRACTPRICING
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'

			SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')
	
			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				--, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = 'Workorders With No PANEL 00024 Pricing'
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END
	--============================================================================================================================================
	-- HTML to create email for Customers with active Service Orders that have been placed on Credit Hold this month
	--============================================================================================================================================
	IF EXISTS (SELECT DISTINCT 1 FROM #TBL_TEMP WHERE Credit_Hold = 1)
	BEGIN
		SET @tableHTML =
			+ N'<style>table'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<p style="font-family:Arial;font-size: 90%;"><b>Below are Customers with active Service Orders that have been placed on Credit Hold this month.</b><br>'
			+ N'These customers need to have their Service Order end date adjusted so no WOs will be created in the future.</p>'
			+ N'<table>'
			+ N'<tr>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Customers That Have Been Placed On Credit Hold</th>'
			+ N'</tr>'
			+ N'</table>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>Client</b></td>'
			+ N'<td><b>Facility</b></td>'
			+ N'<td><b>WO #</b></td>'
			+ N'<td><b>Service Order</b></td>'
			+ N'<td><b>Start Date</b></th>'
			+ N'<td><b>End Date</b></th>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
								ORG2_NAME			AS "td"	, '',
								ORG9_NAME			AS "td"	, '',
								WO_No				AS "td"	, '',
								Service_Order		AS "td"	, '',
								SO_StartDate		AS "td"	, '',
								SO_EndDate			AS "td"	, ''
					FROM 
					(
						SELECT DISTINCT 1 AS PK
								, O.COMPANY_NAME AS ORG2_NAME
								, O.ORG_NAME AS ORG9_NAME
								, T.WO_No
								, T.Service_Order
								, CONVERT(VARCHAR(10), T.SO_StartDate, 101) AS SO_StartDate
								, CONVERT(VARCHAR(10), T.SO_EndDate, 101)  AS SO_EndDate
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.ORG9_ID
						WHERE Credit_Hold = 1
					)T	
					ORDER BY ORG2_NAME, ORG9_NAME
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'

			SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				--, @recipients =  'randy.frain@examinetics.com'
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = 'OnClear Customers Placed On Credit Hold'
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END 
*/
--END
--GO


