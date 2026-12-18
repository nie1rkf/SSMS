USE [DataPipe_PROD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

--=======================================================================================================================================================
-- Author:		Randy Frain
-- Create date: 02/05/2026
-- Description:	NEW Stored procedure to process INFORM WOs each month
--=======================================================================================================================================================

alter PROCEDURE [dbo].[up_EXM_INFORM_WO_Processing]

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @VAR_CurrentDate		DATETIME
	DECLARE @VAR_Current_WO			VARCHAR(20)
	DECLARE @VAR_Current_Batch		VARCHAR(20)
	DECLARE @VAR_ORG9				VARCHAR(20)
	DECLARE @VAR_WOC_CustomerNo		VARCHAR(20)
	DECLARE @TerminateThisMonth		INT
	DECLARE @Credit_Hold			INT
	DECLARE @VAR_CT					INT
	DECLARE @VAR_LastMonthStartDate	DATETIME
	DECLARE @VAR_LastMonthEndDate	DATETIME
	DECLARE @VAR_ThisMonthStartDate	DATETIME
	DECLARE @VAR_ThisMonthEndDate	DATETIME

	SET @VAR_CurrentDate		= CONVERT(DATETIME, CONVERT(DATE, GETDATE()))

	SET @VAR_LastMonthStartDate	= DATEADD(MONTH, DATEDIFF(MONTH, 0, @VAR_CurrentDate) - 1, 0)
	SET @VAR_LastMonthEndDate	= CONVERT(DATETIME, EOMONTH(@VAR_CurrentDate, -1))
	SET @VAR_ThisMonthStartDate	= DATEADD(MONTH, DATEDIFF(MONTH, 0, @VAR_CurrentDate), 0)
	SET @VAR_ThisMonthEndDate	= CONVERT(DATETIME, EOMONTH(@VAR_CurrentDate))

	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_EXCLUDE'))
	DROP TABLE #TBL_EXCLUDE;

	CREATE TABLE #TBL_EXCLUDE
	(
		WO_No				VARCHAR(20)
		, WOL_CustomerNo	VARCHAR(20)
		, WOL_CustomerName	VARCHAR(50)
	)
	
	IF EXISTS (	SELECT  * FROM tempdb.dbo.sysobjects O
				WHERE O.xtype IN ('U')  
					AND O.id = object_id(N'tempdb..#TBL_TEMP'))
	DROP TABLE #TBL_TEMP;

	CREATE TABLE #TBL_TEMP
	(
		 WO_No					VARCHAR(20)
		, BATCH_ID				VARCHAR(20)
		, WOH_CustomerNo		VARCHAR(20)
		, WOH_CustomerName		VARCHAR(50)
		, NAV_StartDate			DATETIME
		, NAV_EndDate			DATETIME
		, WO_Status				VARCHAR(20)
		, WOC_CustomerNo		VARCHAR(20)
		, WOC_CustomerName		VARCHAR(50)
		, WO_ContractNo			VARCHAR(20)
		, WOL_Type				VARCHAR(20)
		, WOL_No				VARCHAR(20)
		, WOL_Description		VARCHAR(200)
		, QUEST_ORG9_ID			VARCHAR(20)
		, QUEST_ORG_NAME		VARCHAR(50)
		, QUEST_CT				INT
		, WOL_Price				DEC(10,2)
		, TerminateThisMonth	INT
		, TerminateNextMonth	INT
		, Credit_Hold			INT
	)

	--======================================================================================================================================
	-- Exclude WOs that have already been Invoiced for last month
	--======================================================================================================================================
	Print 'Exclude WOs that have already been Invoiced for last month ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TBL_EXCLUDE
		SELECT	DISTINCT WOH.No_			AS WO_No
					, WOC.[Customer No_]		AS WOL_CustomerNo
					, WOC.[Customer Name]		AS WOL_CustomerName
			FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
				INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_NO = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
															AND C.[Company No_] NOT IN ('100030', '100000', '100001')
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = WOH.No_
				INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Description = 'RespCLR - Inform ' + FORMAT(@VAR_LastMonthEndDate, 'MMM') + ' ' + CONVERT(VARCHAR(4), YEAR(@VAR_LastMonthEndDate))
			WHERE WOH.service_type = 'MEDREVIEW'
				AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')

		--select * from #TBL_EXCLUDE
	--======================================================================================================================================
	-- Retrieve INFORM candidates
	--======================================================================================================================================
	Print 'Retrieve INFORM candidates ' + CONVERT(VARCHAR(27), GETDATE()) 
	INSERT INTO #TBL_TEMP
		SELECT	DISTINCT WOH.No_			AS WO_No
				, Q.BATCH_ID				AS BATCH_ID
				, WOH.[Customer No_]		AS WOH_CustomerNo
				, WOH.[Customer Name]		AS WOH_CustomerName
				, WOH.[Service Start Date]	AS NAV_StartDate
				, WOH.[Service End Date]	AS NAV_EndDate
				, S.WO_Status				AS WO_Status
				, WOC.[Customer No_]		AS WOC_CustomerNo
				, WOC.[Customer Name]		AS WOC_CustomerName
				, WOH.contract_no			AS WO_ContractNo
				, WOL.Type					AS WOL_Type
				, WOL.No_					AS WOL_No
				, WOL.Description			AS WOL_Description
				, Q.QUEST_ORG9_ID			AS QUEST_ORG9_ID
				, Q.QUEST_ORG_NAME			AS QUEST_ORG_NAME
				, COALESCE(Q.QUEST_CT, 0)	AS QUEST_CT
				, CONVERT(DEC(10,2), COALESCE(WOL.Price, 0)) AS WOL_Price
				, CASE WHEN WOH.[Service End Date] <= @VAR_LastMonthEndDate THEN 1 ELSE 0 END AS TerminateThisMonth
				, CASE WHEN WOH.[Service End Date] BETWEEN @VAR_ThisMonthStartDate AND  @VAR_ThisMonthEndDate THEN 1 ELSE 0 END AS TerminateNextMonth
				, CASE WHEN CUS.[Credit Limit (LCY)] <> 0 THEN 1 ELSE 0 END AS Credit_Hold
		FROM EXM_NAVISION.dbo.[Examinetics$Work Order Header] WOH
			INNER JOIN EXM_NAVISION.dbo.uv_WO_Status S ON S.WO_NO = WOH.No_
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Customer] CUS ON CUS.No_ = WOH.[Customer No_]
			INNER JOIN EXM_NAVISION.dbo.Examinetics$Contact C ON C.No_ = WOH.[Customer No_]
														AND C.[Company No_] NOT IN ('100030', '100000', '100001')
			INNER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Line] WOL ON WOL.[Work Order No_] = WOH.No_
																AND WOL.Type = 'PANEL'
																AND WOL.No_ = '00024'
																AND CHARINDEX('INFORM', WOL.Description) = 0
																--and WOL.Description = 'RespCLR - Inform Jan 2026'
			LEFT OUTER JOIN
				(
					SELECT	B.WO_No
							, Q.BATCH_ID
							, Q.ORG9_ID		AS QUEST_ORG9_ID 
							, O9.ORG_NAME	AS QUEST_ORG_NAME 
							, COUNT(EMPLOYEE_ID) AS QUEST_CT
					FROM dbo.QUESTIONNAIRE Q
						INNER JOIN dbo.BATCH B ON B.BATCH_ID = Q.BATCH_ID
						INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = Q.ORG9_ID
					WHERE APPLY_DATE BETWEEN @VAR_LastMonthStartDate AND @VAR_LastMonthEndDate
					GROUP BY B.WO_No
							, Q.BATCH_ID
							, Q.ORG9_ID
							, O9.ORG_NAME
				) Q ON Q.WO_No =  WOH.No_ COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN EXM_NAVISION.dbo.[Examinetics$Work Order Customers] WOC ON WOC.[Work Order No_] = Q.WO_No COLLATE Latin1_General_100_CI_AS
																				AND WOC.[Customer No_] = Q.QUEST_ORG9_ID COLLATE Latin1_General_100_CI_AS
			LEFT OUTER JOIN #TBL_EXCLUDE E ON E.WO_No = WOC.[Work Order No_] COLLATE Latin1_General_100_CI_AS
									AND E.WOL_CustomerNo = WOC.[Customer No_] COLLATE Latin1_General_100_CI_AS
		WHERE WOH.service_type = 'MEDREVIEW'
			AND S.WO_Status NOT IN ('LOST', 'CANCELLED', 'CLOSED')
			AND E.WO_No IS NULL

				--SELECT * FROM #TBL_TEMP --where WO_NO = '755870' order by wo_no

	--======================================================================================================================================
	-- Place the WO status to COMMUNICATED if not already
	--======================================================================================================================================
	Print 'Place the WO status to COMMUNICATED if not already ' + CONVERT(VARCHAR(27), GETDATE()) 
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
	-- UPDATE Navision WOLs if they Terminate this month and have zero Questionnaires.  
	Print 'UPDATE Navision WOLs if they Terminate this month and have zero Questionnaires ' + CONVERT(VARCHAR(27), GETDATE()) 
	UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Line]
	SET [No_ Scheduled] = 0
		, [Billing Option] = 'CANCELLED'
	WHERE [Work Order No_] IN (	SELECT DISTINCT WO_No COLLATE Latin1_General_100_CI_AS 
								FROM #TBL_TEMP 
								WHERE TerminateThisMonth = 1 AND QUEST_CT = 0)
		AND Description = 'RespCLR - Online Questionnaire'

	--===============================================================================================================================================
	-- CLOSE Navision WOs if they Terminate this month and have zero Questionnaires.  
	Print 'CLOSE Navision WOs if they Terminate this month and have zero Questionnaires ' + CONVERT(VARCHAR(27), GETDATE()) 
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

	--======================================================================================================================================
	-- Loop through each WO
	--======================================================================================================================================
	Print 'Cursor_WO ' + CONVERT(VARCHAR(27), GETDATE()) 
	DECLARE Cursor_WO cursor FOR
		SELECT	WO_No
		FROM #TBL_TEMP
		GROUP BY WO_No
		HAVING SUM(QUEST_CT) > 0
		
		OPEN Cursor_WO
		FETCH NEXT
		FROM Cursor_WO
		INTO @VAR_Current_WO

		-- Loop until no more records fetched
		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			PRINT @VAR_Current_WO		
			--======================================================================================================================================
			-- For Navision WO's with Questionnaires for the current month, update counts in BATCH table
			--======================================================================================================================================

			Print 'Cursor_BATCH ' + CONVERT(VARCHAR(27), GETDATE()) 
			DECLARE Cursor_BATCH cursor FOR
				SELECT	BATCH_ID
						, SUM(QUEST_CT) AS QUEST_CT
				FROM #TBL_TEMP
				WHERE WO_No = @VAR_Current_WO
				GROUP BY BATCH_ID
				HAVING SUM(QUEST_CT) > 0

				OPEN Cursor_BATCH
				FETCH NEXT
				FROM Cursor_BATCH
				INTO @VAR_Current_Batch, @VAR_CT

				-- Loop until no more records fetched
				WHILE (@@FETCH_STATUS = 0)
				BEGIN
					--========================================================================================================================================
					-- UPDATE Current Batches
					--========================================================================================================================================
					UPDATE B
					SET B.MOD_USR_NAME								= SYSTEM_USER
						, B.MOD_DATE_TIME							= GETDATE()
						, B.Questionnaire_Tests_Expected			= COALESCE(B.Questionnaire_Tests_Expected, 0) + @VAR_CT
						, B.Questionnaire_Tests_Imported			= COALESCE(B.Questionnaire_Tests_Imported, 0) + @VAR_CT
						, B.Questionnaire_Date_Imported				= @VAR_LastMonthEndDate
						, B.Questionnaire_Name_Importer				= 'ClearRvwTeam'
						, B.Questionnaire_Date_QC_Completed			= @VAR_LastMonthEndDate
						, B.Resp_Clearance_Tests_Imported			= COALESCE(B.Resp_Clearance_Tests_Imported, 0) + @VAR_CT
						, B.Resp_Clearance_Date_Imported			= @VAR_LastMonthEndDate
						, B.Resp_Clearance_Name_Importer			= 'ClearRvwTeam'
						, B.Resp_Clearance_Tests_Marked_For_Review	= COALESCE(B.Resp_Clearance_Tests_Marked_For_Review, 0) + @VAR_CT
						, B.Resp_Clearance_Date_Marked_For_Review	= @VAR_LastMonthEndDate
						, B.Resp_Clearance_Tests_Review_Completed	= COALESCE(B.Resp_Clearance_Tests_Review_Completed, 0) + @VAR_CT
						, B.Resp_Clearance_Date_Review_Completed	= @VAR_LastMonthEndDate
						, B.Resp_Clearance_Tests_Completed			= COALESCE(B.Resp_Clearance_Tests_Completed, 0) + @VAR_CT
					FROM dbo.BATCH B
					WHERE B.BATCH_ID = @VAR_Current_Batch

					-- fetch next record
					FETCH NEXT
					FROM Cursor_BATCH
					INTO @VAR_Current_Batch, @VAR_CT
				END

			-- Release cursor
			CLOSE Cursor_BATCH
			DEALLOCATE Cursor_BATCH

		--======================================================================================================================================
		-- For Navision WO's with Questionnaires for the current month, update counts and place the WO as REPORTED
		--======================================================================================================================================
		DECLARE Cursor_WOL cursor FOR
			SELECT	WO_No
					, WOC_CustomerNo
					, QUEST_ORG9_ID
					, TerminateThisMonth
					, Credit_Hold
					, SUM(QUEST_CT) AS QUEST_CT
			FROM #TBL_TEMP
			WHERE WO_No = @VAR_Current_WO
			GROUP BY WO_No
					, WOC_CustomerNo
					, QUEST_ORG9_ID
					, TerminateThisMonth
					, Credit_Hold
			HAVING SUM(QUEST_CT) > 0
		
			OPEN Cursor_WOL
			FETCH NEXT
			FROM Cursor_WOL
			INTO @VAR_Current_WO, @VAR_WOC_CustomerNo, @VAR_ORG9, @TerminateThisMonth, @Credit_Hold, @VAR_CT

			-- Loop until no more records fetched
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				--========================================================================================================================================
				-- dbo.[Examinetics$Work Order Line]
				--========================================================================================================================================
				-- Create new WO line for to be invoice
				-- Parameters WO_No, Customer No, Product_Type, Product_No, Count 
				Print 'Create new WO line for to be invoiced ' + CONVERT(VARCHAR(27), GETDATE()) 
				EXEC dbo.up_EXM_WorkorderLineInsert_INFORM @VAR_Current_WO, @VAR_ORG9, 'PANEL', '00024', @VAR_CT, @VAR_LastMonthEndDate

				Print 'Update WO line to the correct description ' + CONVERT(VARCHAR(27), GETDATE()) 
				UPDATE A
				SET	A.[No_ Completed]	= @VAR_CT
					, A.Description = 'RespCLR - Inform ' + FORMAT(@VAR_LastMonthEndDate, 'MMM') + ' ' + CONVERT(VARCHAR(4), YEAR(@VAR_LastMonthEndDate))
				FROM  EXM_NAVISION.dbo.[Examinetics$Work Order Line] A
					INNER JOIN
						(
							SELECT [Work Order No_] AS WO_NO
									, MAX([Line No_]) AS MAX_LineNo
							FROM EXM_NAVISION.dbo.[Examinetics$Work Order Line]
							WHERE [Work Order No_] = @VAR_Current_WO
								AND Description = 'RespCLR - Online Questionnaire'
								AND [No_ Completed] = 0
							GROUP BY [Work Order No_]
						) ML ON ML.WO_NO = A.[Work Order No_]
							AND ML.MAX_LineNo = A.[Line No_]

				--========================================================================================================================================
				-- If WO is TerminateThisMonth = 1, place into REPORTED status
				--========================================================================================================================================
				IF @TerminateThisMonth = 1
				BEGIN
					UPDATE EXM_NAVISION.dbo.[Examinetics$Work Order Header]
					SET Serviced			= 1
						, date_serviced		= COALESCE(NULLIF(date_serviced, '17530101'), CONVERT(DATE, GETDATE())) 
						, Reported			= 1
						, date_reported		= COALESCE(NULLIF(date_reported, '17530101'), CONVERT(DATE, GETDATE())) 
						, Status = 'REPORTED'
						, Modified_Date = CONVERT(DATETIME, CONVERT(DATE, GETDATE()))
						, Modified_By = 'AutoOnClear'
					WHERE No_ = @VAR_Current_WO
				END

				-- fetch next record
				FETCH NEXT
				FROM Cursor_WOL
				INTO @VAR_Current_WO, @VAR_WOC_CustomerNo, @VAR_ORG9, @TerminateThisMonth, @Credit_Hold, @VAR_CT
			END

			-- Release cursor
			CLOSE Cursor_WOL
			DEALLOCATE Cursor_WOL

			-- fetch next record
			FETCH NEXT
			FROM Cursor_WO
			INTO @VAR_Current_WO
		END
		
		PRINT @VAR_Current_WO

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
		SELECT	@EmailSubject = 'INFORM ' + DATENAME(MONTH, DATEADD(MONTH, -1, GETDATE())) + ' ' + EmailSubject
				--, @EmailTO = 'rfrain@examinetics.com'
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
			+ N'<H4>Below are ' + DATENAME(MONTH, DATEADD(MONTH, -1, GETDATE())) + ' Inform Workorder billing.</H4>'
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
			+ N'<td><b>Facility</b></td>'
			+ N'<td><b># Tests</b></td>'
			+ N'<td><b>Revenue</b></td>'
			+ N'<td><b>WO #</b></th>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
								ORG_NAME			AS "td"	, '',
								QUEST_CT			AS "td"	, '',
								OnClear_Rev			AS "td"	, '',
								'<td><a href="http://mercator/ReportServer_ALPHA/Pages/ReportViewer.aspx?%2fPortal%2fMultiphasic%2fMP5010_Questionnarie_Billing_Summary&rs:Command=Render&PARM_EVENTID='+ T.WO_No + '">' + T.WO_No + '</a></td>'
					FROM 
					(
						SELECT  DISTINCT
								O9.ORG_NAME
								, T.WO_No
								, T.QUEST_ORG_NAME
								, C.QUEST_CT
								, '$' + CONVERT(VARCHAR(20), C.OnClear_Rev) AS OnClear_Rev
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O9 ON O9.ORG_ID = T.QUEST_ORG9_ID
							INNER JOIN
								(
									SELECT	WO_No
											, QUEST_ORG_NAME
											, SUM(QUEST_CT) AS QUEST_CT
											, ROUND(SUM(QUEST_CT) * WOL_Price, 0) AS OnClear_Rev
									FROM #TBL_TEMP
									GROUP BY WO_No
											, QUEST_ORG_NAME
											, WOL_Price
									HAVING SUM(QUEST_CT) > 0
								) C ON C.WO_No = T.WO_No
									AND C.QUEST_ORG_NAME = T.QUEST_ORG_NAME
					) T	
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
	IF EXISTS (SELECT DISTINCT 1 FROM #TBL_TEMP WHERE TerminateThisMonth = 1 OR TerminateNextMonth = 1)
	BEGIN
		SET @tableHTML =
			+ N'<style>table'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<p style="font-family:Arial;font-size: 90%;"><b>Below are Inform WOs that have expired this month or set to expire next month.</b></p>'
			+ N'<table>'
			+ N'<tr>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Inform WOs that expired last month</th>'
			+ N'</tr>'
			+ N'</table>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>Client</b></td>'
			+ N'<td><b>Facility</b></td>'
			+ N'<td><b>WO #</b></td>'
			+ N'<td><b>Start Date</b></th>'
			+ N'<td><b>End Date</b></th>'
			+ N'</tr>'
			+ COALESCE( CAST ((SELECT	'vertical-align:top'	AS "@style",
								ORG2_NAME			AS "td"	, '',
								ORG9_NAME			AS "td"	, '',
								WO_No				AS "td"	, '',
								NAV_StartDate		AS "td"	, '',
								NAV_EndDate			AS "td"	, ''
					FROM 
					(
						SELECT DISTINCT 1 AS PK
								, O.COMPANY_NAME AS ORG2_NAME
								, O.ORG_NAME AS ORG9_NAME
								, T.WO_No
								, CONVERT(VARCHAR(10), T.NAV_StartDate, 101) AS NAV_StartDate
								, CONVERT(VARCHAR(10), T.NAV_EndDate, 101)  AS NAV_EndDate
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.WOH_CustomerNo
						WHERE TerminateThisMonth = 1
					)T	
					ORDER BY ORG2_NAME, ORG9_NAME
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX)), '')
			+ N'</table>'
			+ N'<table>'
			+ N'<p>&nbsp</p>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Inform WOs that are set to expire next month</th>'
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
								NAV_StartDate		AS "td"	, '',
								NAV_EndDate			AS "td"	, ''
					FROM 
					(
						SELECT DISTINCT 1 AS PK
								, O.COMPANY_NAME AS ORG2_NAME
								, O.ORG_NAME AS ORG9_NAME
								, T.WO_No
								, CONVERT(VARCHAR(10), T.NAV_StartDate, 101) AS NAV_StartDate
								, CONVERT(VARCHAR(10), T.NAV_EndDate, 101)  AS NAV_EndDate
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.WOH_CustomerNo
						WHERE TerminateNextMonth = 1
					)T	
					ORDER BY ORG2_NAME, ORG9_NAME
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'

			SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = 'Inform WOs Set To Expire'
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END 

	--==========================================================================================================================================================
	-- Check for PANEL 00024 in the contract and send email
	--==========================================================================================================================================================
	IF EXISTS (SELECT DISTINCT 1 FROM #TBL_TEMP WHERE WOL_Type IS NULL)
	BEGIN
		SET @tableHTML =
			+ N'<style>table'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<p style="font-family:Arial;font-size: 90%;"><b>Below are Workorders that do not have PANEL 00024 list on the WO line.</b></p>'
			+ N'<table>'
			+ N'<tr>'
			+ N'<th style="font-family:Arial;font-size: 80%;">Workorders With No PANEL 00024</th>'
			+ N'</tr>'
			+ N'</table>'
			+ N'<table border="1">'
			+ N'<tr>'
			+ N'<td><b>WO #</b></td>'
			+ N'<td><b>Contract #</b></td>'
			+ N'</tr>'
			+ CAST ((	SELECT	'vertical-align:top'	AS "@style",
								WO_No					AS "td", ''
						FROM #TBL_TEMP
						WHERE WOL_Type IS NULL
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'

			SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')
	
			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = 'Workorders With No PANEL 00024'
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END

	--==========================================================================================================================================================
	-- Check for no Pricing for PANEL 00024 in the contract and send email
	--==========================================================================================================================================================
	IF EXISTS (SELECT DISTINCT 1 FROM #TBL_TEMP WHERE WOL_Price = 0)
	BEGIN
		SET @tableHTML =
			+ N'<style>table'
			+ N'p {font-family: Arial; font-size: 80%;}'
			+ N'td {padding: 3px; border: 1px solid black; border-collapse: collapse; font-family: Arial; font-size: 75%; text-align: center;}</style>'
			+ N'<p style="font-family:Arial;font-size: 90%;"><b>Below are Workorders that do not have a pricing for PANEL 00024 in the customer''s contract.</b></p>'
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
								WO_ContractNo			 AS "td"	, ''
						FROM #TBL_TEMP
						WHERE WOL_Price = 0
						FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'

			SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')
	
			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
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
			+ N'<p style="font-family:Arial;font-size: 90%;"><b>Below are Customers with active INFORM WOs that have been placed on Credit Hold this month.</b><br>'
			+ N'These customers need to have their WOs Service End date adjusted so no questionnaires will be created in the future.</p>'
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
			+ N'<td><b>Start Date</b></th>'
			+ N'<td><b>End Date</b></th>'
			+ N'</tr>'
			+ CAST ((SELECT	'vertical-align:top'	AS "@style",
								ORG2_NAME			AS "td"	, '',
								ORG9_NAME			AS "td"	, '',
								WO_No				AS "td"	, '',
								NAV_StartDate		AS "td"	, '',
								NAV_EndDate			AS "td"	, ''
					FROM 
					(
						SELECT DISTINCT 1 AS PK
								, O.COMPANY_NAME AS ORG2_NAME
								, O.ORG_NAME AS ORG9_NAME
								, T.WO_No
								, CONVERT(VARCHAR(10), T.NAV_StartDate, 101) AS NAV_StartDate
								, CONVERT(VARCHAR(10), T.NAV_EndDate, 101)	 AS NAV_EndDate
						FROM #TBL_TEMP T
							INNER JOIN dbo.EXM_ORGINFO O ON O.ORG_ID = T.WOH_CustomerNo
						WHERE Credit_Hold = 1
					)T	
					ORDER BY ORG2_NAME, ORG9_NAME
					FOR XML PATH('tr'), TYPE 
				) AS NVARCHAR(MAX))
			+ N'</table>'

			SET @tableHTML = REPLACE(REPLACE(@tableHTML, '&lt;', '<'), '&gt;', '>')

			EXEC msdb.dbo.sp_send_dbmail 
				@profile_name = @EmailProfileName 
				, @recipients =  @EmailTO
				, @copy_recipients = @EmailCC
				, @blind_copy_recipients = @EmailBC
				, @from_address = @EmailFrom 
				, @subject = 'Inform Customers Placed On Credit Hold'
				, @body = @tableHTML
				, @body_format = 'HTML' 
				, @importance = @EmailImportance
				, @sensitivity = @EmailSensitivity
	END
END
GO
